[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateSet('prepare', 'preview', 'apply')][string]$Action,
    [string]$RequestJson
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$readStandardInput = -not $PSBoundParameters.ContainsKey('RequestJson') -and [Console]::IsInputRedirected
$runtime = Join-Path (Split-Path (Split-Path $PSScriptRoot)) 'vault-orientation\scripts'
foreach ($module in @(
    'RuntimeContract', 'VaultPathValidation', 'VaultBoundary', 'DependencyPreflight',
    'RuntimePreflight', 'PluginResources', 'VaultConfiguration', 'OperationRequest',
    'ChangePreview', 'ApplyNoteChanges', 'SessionWorkflow', 'PlayerSafety'
)) {
    Import-Module (Join-Path $runtime "$module.psm1") -ErrorAction Stop
}

function Get-PreparationBlock([string]$Code, [string]$Message) {
    $workflowRequestId = 'unknown'
    [ordered]@{
        workflowRequestId = $workflowRequestId
        stage = $Action
        overallStatus = 'blocked'
        deliverables = @([ordered]@{
            deliverableId = 'preparation'
            kind = 'preparation'
            status = 'blocked'
            message = $Message
            isPartialCompletion = $false
        })
        operationResults = @()
        blockedItems = @([ordered]@{ kind = 'deliverable'; deliverableId = 'preparation'; completionCode = $Code; message = $Message })
        conflicts = @()
    }
}

if ($readStandardInput) {
    try {
        [Console]::InputEncoding = [System.Text.UTF8Encoding]::new($false, $true)
        $RequestJson = [Console]::In.ReadToEnd()
    }
    catch [System.Text.DecoderFallbackException] {
        New-DmWorkflowResult -WorkflowRequestId 'unknown' -Stage $Action -OverallStatus blocked `
            -BlockedItems @([ordered]@{ kind = 'deliverable'; deliverableId = 'preparation'; completionCode = 'INVALID_REQUEST'; message = 'Standard input must contain valid UTF-8 JSON.' }) `
            -Deliverables @([ordered]@{ deliverableId = 'preparation'; kind = 'preparation'; status = 'blocked'; message = 'Standard input must contain valid UTF-8 JSON.'; isPartialCompletion = $false })
        exit
    }
}
if ([string]::IsNullOrWhiteSpace($RequestJson)) {
    New-DmWorkflowResult -WorkflowRequestId 'unknown' -Stage $Action -OverallStatus blocked `
        -BlockedItems @([ordered]@{ kind = 'deliverable'; deliverableId = 'preparation'; completionCode = 'INVALID_REQUEST'; message = 'Supply one UTF-8 JSON WorkflowRequest.' }) `
        -Deliverables @([ordered]@{ deliverableId = 'preparation'; kind = 'preparation'; status = 'blocked'; message = 'Supply one UTF-8 JSON WorkflowRequest.'; isPartialCompletion = $false })
    exit
}
try { $workflowRequest = ConvertFrom-Json -InputObject $RequestJson -AsHashtable -NoEnumerate -Depth 100 }
catch {
    New-DmWorkflowResult -WorkflowRequestId 'unknown' -Stage $Action -OverallStatus blocked `
        -BlockedItems @([ordered]@{ kind = 'deliverable'; deliverableId = 'preparation'; completionCode = 'INVALID_REQUEST'; message = 'The supplied JSON is invalid.' }) `
        -Deliverables @([ordered]@{ deliverableId = 'preparation'; kind = 'preparation'; status = 'blocked'; message = 'The supplied JSON is invalid.'; isPartialCompletion = $false })
    exit
}

$check = Test-DmWorkflowRequest -Owner session-preparation -Action $Action -Request $workflowRequest
if (-not $check.isValid) {
    New-DmWorkflowResult -WorkflowRequestId ([string]$workflowRequest.workflowRequestId) -Stage $Action -OverallStatus blocked `
        -BlockedItems @([ordered]@{ kind = 'deliverable'; deliverableId = 'preparation'; completionCode = 'INVALID_REQUEST'; message = 'The aggregate request is invalid.' }) `
        -Deliverables @([ordered]@{ deliverableId = 'preparation'; kind = 'preparation'; status = 'blocked'; message = 'The aggregate request is invalid.'; isPartialCompletion = $false })
    exit
}

$deliverableResults = [System.Collections.Generic.List[object]]::new()
$operationResults = [System.Collections.Generic.List[object]]::new()
$blockedItems = [System.Collections.Generic.List[object]]::new()
$conflicts = [System.Collections.Generic.List[object]]::new()
$preparationDeliverable = $workflowRequest.deliverables | Where-Object { $_.operation -ceq 'session.prepare' } | Select-Object -First 1
$preparationRequest = $preparationDeliverable.request
$targets = @($preparationRequest.targets | ForEach-Object { [string]$_.path })

if ($Action -in @('prepare', 'preview')) {
    $featureRequest = [ordered]@{
        contractVersion = Get-DmContractVersion
        requestId = [guid]::NewGuid().ToString()
        operation = 'session.prepare'
        vaultRoot = [string]$workflowRequest.vaultRoot
        callerPreflight = $workflowRequest.callerPreflight
        campaignGroup = $workflowRequest.campaignGroup
        mode = $(if ($Action -ceq 'prepare') { 'inspect' } else { 'preview' })
        arguments = [ordered]@{
            content = $(if ($Action -ceq 'prepare') { 'Preparation only' } else { ConvertTo-DmJcsJson -Value $preparationRequest.proposedContent })
        }
        targets = [string[]]$targets
    }
    $preflight = Invoke-DmPreflight -Request $featureRequest
    if (-not $preflight.passed) {
        $deliverableResults.Add([ordered]@{ deliverableId = [string]$preparationDeliverable.deliverableId; kind = 'preparation'; status = 'blocked'; message = 'The exact-vault or runtime preflight blocked preparation.'; isPartialCompletion = $false })
        $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$preparationDeliverable.deliverableId; completionCode = [string]$preflight.result.completionCode; message = 'Preparation was blocked before campaign-note access.' })
    }
    else {
        $contextInputs = [System.Collections.Generic.List[object]]::new()
        $sourceSummary = [System.Collections.Generic.List[object]]::new()
        foreach ($source in $preparationRequest.sources) {
            $resolution = Resolve-DmVaultTarget -Boundary $preflight.boundary -Path ([string]$source.path)
            if ($null -ne $resolution.code -or -not $resolution.exists -or $resolution.itemType -cne 'file') {
                $deliverableResults.Clear()
                $deliverableResults.Add([ordered]@{ deliverableId = [string]$preparationDeliverable.deliverableId; kind = 'preparation'; status = 'blocked'; message = 'A selected source could not be resolved.'; isPartialCompletion = $false })
                $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$preparationDeliverable.deliverableId; completionCode = 'AMBIGUOUS_CONTEXT'; message = 'The selected source relationship could not be verified.' })
                break
            }
            $bytes = Read-DmVaultTargetBytes -Boundary $preflight.boundary -Resolution $resolution
            if (-not $bytes.ok) {
                $deliverableResults.Clear()
                $deliverableResults.Add([ordered]@{ deliverableId = [string]$preparationDeliverable.deliverableId; kind = 'preparation'; status = 'blocked'; message = 'A selected source could not be read safely.'; isPartialCompletion = $false })
                $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$preparationDeliverable.deliverableId; completionCode = [string]$bytes.code; message = 'The selected source could not be read safely.' })
                break
            }
            $sourceSummary.Add([ordered]@{ identity = [string]$source.identity; path = [string]$source.path; role = [string]$source.role; version = [string]$bytes.version })
            $contextInputs.Add([ordered]@{ identity = [string]$source.identity; path = [string]$source.path; version = [string]$bytes.version })
        }
        if ($deliverableResults.Count -eq 0) {
            if ($Action -ceq 'prepare') {
                $runtimeVersion = Get-DmRuntimeVersion
                $preparationId = Get-DmWorkflowPreparationId -Operation 'session.prepare' -Vault ([string]$workflowRequest.vaultRoot) `
                    -Campaign ([string]$workflowRequest.campaignGroup.campaign) -Group ([string]$workflowRequest.campaignGroup.group) `
                    -ContextInputs $contextInputs.ToArray() -Targets @($preparationRequest.targets) -Arguments ([ordered]@{ audience = [string]$preparationRequest.audience }) `
                    -Runtime @([ordered]@{ identity = 'session-workflow-runtime'; version = [string]$runtimeVersion })
                $deliverableResults.Add([ordered]@{
                    deliverableId = [string]$preparationDeliverable.deliverableId
                    kind = 'preparation'
                    status = 'available'
                    message = 'Tentative preparation is available; no campaign history or knowledge changed.'
                    isPartialCompletion = $false
                    preparation = [ordered]@{
                        preparationId = $preparationId
                        contextInputs = [object[]]$contextInputs.ToArray()
                        session = $preparationRequest.session
                        sourceSummary = [object[]]$sourceSummary.ToArray()
                        uncertainty = @()
                        suggestedDraft = [ordered]@{ status = 'tentative'; sections = @() }
                    }
                })
            }
            else {
                $preview = Invoke-DmPreview -Request $featureRequest
                if ($null -eq $preview.preview) {
                    $deliverableResults.Add([ordered]@{ deliverableId = [string]$preparationDeliverable.deliverableId; kind = 'preparation'; status = 'blocked'; message = 'The exact preparation preview could not be generated.'; isPartialCompletion = $false })
                    $previewMessage = 'Preparation preview generation was blocked.'
                    if ($null -ne $preview.result.errorDetails -and $preview.result.errorDetails.message) {
                        $previewMessage = [string]$preview.result.errorDetails.message
                    }
                    $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$preparationDeliverable.deliverableId; completionCode = [string]$preview.result.completionCode; message = $previewMessage })
                }
                else {
                    $existingTarget = $preview.preview.reviewedVersions.Count -eq 1 -and
                        [string]$preview.preview.reviewedVersions[0].observedVersion -cne 'absent'
                    $exemption = Test-DmPreparationApprovalExemption -Operation 'session.prepare' -Targets $preparationRequest.targets `
                        -ExistingTarget $existingTarget -ProposedContent $preparationRequest.proposedContent `
                        -ContinuityChanging $false -StructuralEffect $false
                    $deliverableResults.Add([ordered]@{
                        deliverableId = [string]$preparationDeliverable.deliverableId
                        kind = 'preparation'
                        status = 'available'
                        message = 'Exact preparation preview is available.'
                        isPartialCompletion = $false
                        preview = [ordered]@{
                            previewId = [string]$preview.preview.previewId
                            requiresApproval = [bool]$exemption.requiresApproval
                            targets = [object[]]$preview.preview.targets
                            reviewedVersions = [object[]]$preview.preview.reviewedVersions
                            reviewedDependencyVersions = [object[]]$preview.preview.reviewedDependencyVersions
                            proposal = [ordered]@{
                                operation = 'session.prepare'
                                scope = 'One explicit tentative preparation target.'
                                sourceOrReason = [object[]]$sourceSummary.ToArray()
                                uncertainty = @()
                                conflicts = @()
                                proposedContent = $preparationRequest.proposedContent
                            }
                        }
                    })
                }
            }
        }
    }
}

if ($Action -ceq 'apply') {
    $featureRequest = [ordered]@{
        contractVersion = Get-DmContractVersion
        requestId = [guid]::NewGuid().ToString()
        operation = 'session.prepare'
        vaultRoot = [string]$workflowRequest.vaultRoot
        callerPreflight = $workflowRequest.callerPreflight
        campaignGroup = $workflowRequest.campaignGroup
        mode = 'apply'
        arguments = [ordered]@{ content = ConvertTo-DmJcsJson -Value $preparationRequest.proposedContent }
        targets = [string[]]$targets
        previewId = [string]$preparationRequest.previewId
    }
    if ((Get-DmWorkflowField $preparationRequest 'approvedPreviewId').present) {
        $featureRequest.approvedPreviewId = [string]$preparationRequest.approvedPreviewId
    }
    $previewRequest = $featureRequest.Clone()
    $previewRequest.mode = 'preview'
    $previewRequest.Remove('previewId')
    $previewRequest.Remove('approvedPreviewId')
    $previewRequest.Remove('reviewedVersions')
    $previewRequest.Remove('reviewedDependencyVersions')
    $previewRequest.Remove('approvalEvidence')
    $preview = Invoke-DmPreview -Request $previewRequest
    if ($null -ne $preview.preview) {
        $featureRequest.reviewedVersions = [object[]]$preview.preview.reviewedVersions
        $featureRequest.reviewedDependencyVersions = [object[]]$preview.preview.reviewedDependencyVersions
        if ((Get-DmWorkflowField $preparationRequest 'approvedPreviewId').present) {
            $featureRequest.approvedPreviewId = [string]$preparationRequest.approvedPreviewId
        }
        $featureRequest.previewId = [string]$preview.preview.previewId
    }
    $apply = Invoke-DmApply -Request $featureRequest
    $runtimeResult = $apply.result
    $targetStates = if ($apply.applied.Count -gt 0) {
        ConvertTo-DmWorkflowTargetStates -Result $runtimeResult -TargetIdentities ([ordered]@{
            ([string]$targets[0]) = 'preparation-note'
        })
    }
    else {
        @()
    }
    $operationResults.Add((New-DmWorkflowOperationRecord -DeliverableId ([string]$preparationDeliverable.deliverableId) -Operation 'session.prepare' -Result $runtimeResult -TargetStates $targetStates))
    $status = if ($runtimeResult.completionCode -ceq 'NO_CHANGES') { 'unchanged' }
        elseif ($runtimeResult.completionStatus -ceq 'complete') { 'applied' }
        elseif ($runtimeResult.completionCode -cnotin @('CONFIRMATION_REQUIRED','USER_CANCELLED','TARGET_CONFLICT','OPERATION_FAILED','INVALID_REQUEST')) { 'failed' }
        else { 'blocked' }
    $deliverableResults.Add([ordered]@{
        deliverableId = [string]$preparationDeliverable.deliverableId
        kind = 'preparation'
        status = $status
        message = $(if ($status -ceq 'unchanged') { 'The preparation note already matches the proposal.' } elseif ($status -ceq 'applied') { 'The preparation note was applied.' } else { 'The preparation apply was blocked or failed.' })
        isPartialCompletion = $false
    })
}

foreach ($deliverable in $workflowRequest.deliverables | Where-Object { $_.operation -ceq 'player.delivery' }) {
    $playerRequest = $deliverable.request
    $candidate = Get-DmPlayerSafetyDecision -Request $playerRequest -Kind ([string]$deliverable.kind) `
        -FinalBytes '' -CandidateSegments @() -VersionedSourceRefs @() -CandidateComplete $false -BoundaryComplete $false
    $deliverableResults.Add([ordered]@{
        deliverableId = [string]$deliverable.deliverableId
        kind = [string]$deliverable.kind
        status = 'blocked'
        message = 'No complete player-facing candidate was supplied for final-byte safety evaluation.'
        isPartialCompletion = $false
    })
    $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$deliverable.deliverableId; completionCode = 'AMBIGUOUS_CONTEXT'; message = 'No complete player-facing candidate was available.' })
}

$aggregateStatus = Get-DmWorkflowAggregateStatus -Deliverables ([object[]]$deliverableResults.ToArray())
$resultDeliverables = [object[]]$deliverableResults.ToArray()
foreach ($deliverable in $resultDeliverables) {
    $safe = $deliverable.status -cin @('available', 'applied', 'unchanged')
    $deliverable.isPartialCompletion = $safe -and $aggregateStatus -ceq 'partially completed'
}

New-DmWorkflowResult -WorkflowRequestId ([string]$workflowRequest.workflowRequestId) -Stage $Action -OverallStatus $aggregateStatus `
    -Deliverables $resultDeliverables -OperationResults ([object[]]$operationResults.ToArray()) `
    -BlockedItems ([object[]]$blockedItems.ToArray()) -Conflicts ([object[]]$conflicts.ToArray())
