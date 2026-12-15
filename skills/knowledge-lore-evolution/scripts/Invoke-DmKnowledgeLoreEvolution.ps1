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
if ($readStandardInput) {
    try {
        [Console]::InputEncoding = [System.Text.UTF8Encoding]::new($false, $true)
        $RequestJson = [Console]::In.ReadToEnd()
    }
    catch { $RequestJson = '' }
}
function New-LoreBlock([string]$RequestId, [string]$Id, [string]$Code, [string]$Kind, [string]$Message) {
    New-DmWorkflowResult -WorkflowRequestId $(if ($RequestId) { $RequestId } else { 'unknown' }) -Stage $Action -OverallStatus blocked `
        -Deliverables @([ordered]@{ deliverableId = $Id; kind = $Kind; status = 'blocked'; message = $Message; isPartialCompletion = $false }) `
        -BlockedItems @([ordered]@{ kind = 'deliverable'; deliverableId = $Id; completionCode = $Code; message = $Message })
}
if ([string]::IsNullOrWhiteSpace($RequestJson)) {
    New-LoreBlock 'unknown' 'knowledge-or-lore' 'INVALID_REQUEST' 'knowledge-judgment' 'Supply one UTF-8 JSON WorkflowRequest.'
    exit
}
try { $workflow = ConvertFrom-Json -InputObject $RequestJson -AsHashtable -NoEnumerate -Depth 100 }
catch {
    New-LoreBlock 'unknown' 'knowledge-or-lore' 'INVALID_REQUEST' 'knowledge-judgment' 'The supplied JSON is invalid.'
    exit
}
$check = Test-DmWorkflowRequest -Owner knowledge-lore-evolution -Action $Action -Request $workflow
if (-not $check.isValid) {
    New-LoreBlock ([string]$workflow.workflowRequestId) 'knowledge-or-lore' 'INVALID_REQUEST' 'knowledge-judgment' 'The knowledge/lore aggregate request is invalid.'
    exit
}

$deliverables = [System.Collections.Generic.List[object]]::new()
$operationResults = [System.Collections.Generic.List[object]]::new()
$blockedItems = [System.Collections.Generic.List[object]]::new()
$conflicts = [System.Collections.Generic.List[object]]::new()

foreach ($deliverable in $workflow.deliverables) {
    $operation = [string]$deliverable.operation
    if ($operation -ceq 'player.delivery') {
        $request = $deliverable.request
        $playerRequestCheck = Test-DmPlayerDeliveryRequest -Request $request
        if (-not $playerRequestCheck.isValid) {
            $deliverables.Add([ordered]@{ deliverableId = [string]$deliverable.deliverableId; kind = [string]$deliverable.kind; status = 'blocked'; message = 'The player delivery request is invalid.'; isPartialCompletion = $false })
            $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$deliverable.deliverableId; completionCode = 'INVALID_REQUEST'; message = 'Audience, boundary, and sources must match the closed delivery contract.' })
            continue
        }
        $safety = Get-DmPlayerSafetyDecision -Request $request -Kind ([string]$deliverable.kind) `
            -FinalBytes '' -CandidateSegments @() -VersionedSourceRefs @() `
            -CandidateComplete $false -BoundaryComplete $false
        $deliverables.Add([ordered]@{
            deliverableId = [string]$deliverable.deliverableId
            kind = [string]$deliverable.kind
            status = 'blocked'
            message = 'No complete final-byte player candidate was available.'
            isPartialCompletion = $false
            safeContent = $null
        })
        $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$deliverable.deliverableId; completionCode = [string]$safety.completionCode; message = 'No partial or unsafe player bytes were returned.' })
        continue
    }
    $request = $deliverable.request
    $targets = @($request.targets | ForEach-Object { [string]$_.path })
    $featureRequest = [ordered]@{
        contractVersion = Get-DmContractVersion
        requestId = [guid]::NewGuid().ToString()
        operation = $operation
        vaultRoot = [string]$workflow.vaultRoot
        callerPreflight = $workflow.callerPreflight
        campaignGroup = $workflow.campaignGroup
        mode = $(if ($Action -ceq 'prepare') { 'inspect' } elseif ($Action -ceq 'preview') { 'preview' } else { 'apply' })
        arguments = [ordered]@{
            content = $(if ($operation -ceq 'lore.evolution') { [string]$request.evolution.newState } else { [string]$request.judgment.content })
        }
        targets = [string[]]$targets
    }
    $preflight = Invoke-DmPreflight -Request $featureRequest
    if (-not $preflight.passed) {
        $deliverables.Add([ordered]@{ deliverableId = [string]$deliverable.deliverableId; kind = [string]$deliverable.kind; status = 'blocked'; message = 'Exact-vault preflight blocked the operation.'; isPartialCompletion = $false })
        $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$deliverable.deliverableId; completionCode = [string]$preflight.result.completionCode; message = 'No campaign note was accessed.' })
        continue
    }

    $contextInputs = [System.Collections.Generic.List[object]]::new()
    $blocked = $false
    foreach ($source in $request.sources) {
        $resolution = Resolve-DmVaultTarget -Boundary $preflight.boundary -Path ([string]$source.path)
        if ($null -ne $resolution.code -or -not $resolution.exists -or $resolution.itemType -cne 'file') {
            $blocked = $true
            break
        }
        $bytes = Read-DmVaultTargetBytes -Boundary $preflight.boundary -Resolution $resolution
        if (-not $bytes.ok) {
            $blocked = $true
            break
        }
        $contextInputs.Add([ordered]@{ identity = [string]$source.identity; path = [string]$source.path; version = [string]$bytes.version })
    }
    if ($blocked) {
        $deliverables.Add([ordered]@{ deliverableId = [string]$deliverable.deliverableId; kind = [string]$deliverable.kind; status = 'blocked'; message = 'A selected source could not be resolved safely.'; isPartialCompletion = $false })
        $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$deliverable.deliverableId; completionCode = 'AMBIGUOUS_CONTEXT'; message = 'The source relationship is not established.' })
        continue
    }

    if ($operation -ceq 'lore.evolution') {
        $evolution = $request.evolution
        $provenance = $evolution.provenance
        if ([string]$evolution.newState -match '(?i)\bfuture\b|\bwill\b|\bplan(ned)?\b') {
            $deliverables.Add([ordered]@{ deliverableId = [string]$deliverable.deliverableId; kind = 'lore-evolution'; status = 'blocked'; message = 'Future intent cannot establish lore.'; isPartialCompletion = $false })
            $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$deliverable.deliverableId; completionCode = 'AMBIGUOUS_CONTEXT'; message = 'Lore evolution requires established state, not future intent.' })
            continue
        }
        if ([string]$provenance.kind -ceq 'session') {
            $sessionResolution = Resolve-DmVaultTarget -Boundary $preflight.boundary -Path ([string]$provenance.sessionPath)
            if ($null -ne $sessionResolution.code -or -not $sessionResolution.exists -or $sessionResolution.itemType -cne 'file') {
                $deliverables.Add([ordered]@{ deliverableId = [string]$deliverable.deliverableId; kind = 'lore-evolution'; status = 'blocked'; message = 'The selected session provenance could not be resolved.'; isPartialCompletion = $false })
                $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$deliverable.deliverableId; completionCode = 'AMBIGUOUS_CONTEXT'; message = 'A single applicable session is required.' })
                continue
            }
        }
    }

    if ($Action -ceq 'prepare') {
        $runtimeVersion = Get-DmRuntimeVersion
        $preparationId = Get-DmWorkflowPreparationId -Operation $operation -Vault ([string]$workflow.vaultRoot) `
            -Campaign ([string]$workflow.campaignGroup.campaign) -Group ([string]$workflow.campaignGroup.group) `
            -ContextInputs $contextInputs.ToArray() -Targets @($request.targets) -Arguments ([ordered]@{ operationRequest = $request }) `
            -Runtime @([ordered]@{ identity = 'session-workflow-runtime'; version = [string]$runtimeVersion })
        if ($operation -ceq 'lore.evolution') {
            $deliverables.Add([ordered]@{
                deliverableId = [string]$deliverable.deliverableId
                kind = 'lore-evolution'
                status = 'available'
                message = 'Lore evolution draft preserves prior context and explicit provenance.'
                isPartialCompletion = $false
                preparation = [ordered]@{
                    preparationId = $preparationId
                    contextInputs = [object[]]$contextInputs.ToArray()
                    factId = [string]$request.evolution.factId
                    preservedPriorContext = [string]$request.evolution.priorState
                    proposedNewState = [string]$request.evolution.newState
                    provenance = $request.evolution.provenance
                    contradictions = @()
                    ambiguities = @()
                }
            })
        }
        else {
            $deliverables.Add([ordered]@{
                deliverableId = [string]$deliverable.deliverableId
                kind = 'knowledge-judgment'
                status = 'available'
                message = 'Knowledge judgment draft changes only named subjects.'
                isPartialCompletion = $false
                preparation = [ordered]@{
                    preparationId = $preparationId
                    contextInputs = [object[]]$contextInputs.ToArray()
                    subjects = [string[]]$request.judgment.subjects
                    exceptions = [object[]]$request.judgment.exceptions
                    status = [string]$request.judgment.status
                    truthExposureBoundary = $(if ($request.judgment.status -in @('rumor', 'mistaken-belief')) { 'dm-only' } else { 'unavailable' })
                    ambiguities = @()
                }
            })
        }
    }
    elseif ($Action -ceq 'preview') {
        $preview = Invoke-DmPreview -Request $featureRequest
        if ($null -eq $preview.preview) {
            $deliverables.Add([ordered]@{ deliverableId = [string]$deliverable.deliverableId; kind = [string]$deliverable.kind; status = 'blocked'; message = 'The exact lore/knowledge preview could not be generated.'; isPartialCompletion = $false })
            $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$deliverable.deliverableId; completionCode = [string]$preview.result.completionCode; message = 'Preview could not be generated safely.' })
        }
        else {
            $proposed = if ($operation -ceq 'lore.evolution') {
                [ordered]@{ kind = 'lore-evolution'; factId = [string]$request.evolution.factId; preservedPriorContext = [string]$request.evolution.priorState; newState = [string]$request.evolution.newState; provenance = $request.evolution.provenance; targetUpdates = @([ordered]@{ targetIdentity = [string]$request.targets[0].identity; content = [string]$request.evolution.newState }) }
            }
            else {
                $targetUpdates = [System.Collections.Generic.List[object]]::new()
                foreach ($target in $request.targets) {
                    $targetIdentity = [string]$target.identity
                    $included = [System.Collections.Generic.List[string]]::new()
                    foreach ($exception in $request.judgment.exceptions) {
                        if ([string]$exception.scope -ceq $targetIdentity) { $included.Add([string]$exception.scope) }
                    }
                    $content = [string]$request.judgment.content
                    $targetUpdates.Add([ordered]@{ targetIdentity = $targetIdentity; content = $content; includedExceptionIds = [string[]]$included.ToArray() })
                }
                [ordered]@{ kind = 'knowledge-judgment'; judgment = $request.judgment; targetUpdates = [object[]]$targetUpdates.ToArray() }
            }
            $deliverables.Add([ordered]@{
                deliverableId = [string]$deliverable.deliverableId
                kind = [string]$deliverable.kind
                status = 'available'
                message = 'Exact lore/knowledge preview is available.'
                isPartialCompletion = $false
                preview = [ordered]@{
                    previewId = [string]$preview.preview.previewId
                    requiresApproval = $true
                    targets = [object[]]$preview.preview.targets
                    reviewedVersions = [object[]]$preview.preview.reviewedVersions
                    reviewedDependencyVersions = [object[]]$preview.preview.reviewedDependencyVersions
                    proposal = [ordered]@{ operation = $operation; scope = 'One independently approved deliverable.'; sourceOrReason = [object[]]$contextInputs.ToArray(); uncertainty = @(); conflicts = @(); proposedContent = $proposed }
                }
            })
        }
    }
    else {
        if (-not (Get-DmWorkflowField $request 'approvedPreviewId').present -or -not (Get-DmWorkflowField $request 'previewId').present) {
            $deliverables.Add([ordered]@{ deliverableId = [string]$deliverable.deliverableId; kind = [string]$deliverable.kind; status = 'blocked'; message = 'Lore/knowledge apply requires exact preview and later DM approval.'; isPartialCompletion = $false })
            $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$deliverable.deliverableId; completionCode = 'CONFIRMATION_REQUIRED'; message = 'A separate later DM approval is required.' })
        }
        else {
            $featureRequest.previewId = [string]$request.previewId
            $featureRequest.approvedPreviewId = [string]$request.approvedPreviewId
            $previewRequest = [ordered]@{
                contractVersion = [string]$featureRequest.contractVersion
                requestId = [guid]::NewGuid().ToString()
                operation = [string]$featureRequest.operation
                vaultRoot = [string]$featureRequest.vaultRoot
                callerPreflight = $featureRequest.callerPreflight
                campaignGroup = $featureRequest.campaignGroup
                mode = 'preview'
                arguments = $featureRequest.arguments
                targets = [string[]]$featureRequest.targets
            }
            $preview = Invoke-DmPreview -Request $previewRequest
            if ($null -eq $preview.preview -or [string]$preview.preview.previewId -cne [string]$request.previewId -or
                [string]$preview.preview.previewId -cne [string]$request.approvedPreviewId) {
                $deliverables.Add([ordered]@{ deliverableId = [string]$deliverable.deliverableId; kind = [string]$deliverable.kind; status = 'blocked'; message = 'The knowledge/lore approval no longer matches the exact preview.'; isPartialCompletion = $false })
                $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$deliverable.deliverableId; completionCode = 'CONFIRMATION_REQUIRED'; message = 'A fresh preview and later DM approval are required.' })
                continue
            }
            $featureRequest.reviewedVersions = [object[]]$preview.preview.reviewedVersions
            $featureRequest.reviewedDependencyVersions = [object[]]$preview.preview.reviewedDependencyVersions
            $apply = Invoke-DmApply -Request $featureRequest
            $status = if ($apply.result.completionCode -ceq 'NO_CHANGES') { 'unchanged' } elseif ($apply.result.completionStatus -ceq 'complete') { 'applied' } else { 'failed' }
            $deliverables.Add([ordered]@{ deliverableId = [string]$deliverable.deliverableId; kind = [string]$deliverable.kind; status = $status; message = 'Lore/knowledge apply result is complete.'; isPartialCompletion = $false })
            $operationResults.Add((New-DmWorkflowOperationRecord -DeliverableId ([string]$deliverable.deliverableId) -Operation $operation -Result $apply.result -TargetStates @()))
        }
    }
}

$overall = Get-DmWorkflowAggregateStatus -Deliverables ([object[]]$deliverables.ToArray())
New-DmWorkflowResult -WorkflowRequestId ([string]$workflow.workflowRequestId) -Stage $Action -OverallStatus $overall `
    -Deliverables ([object[]]$deliverables.ToArray()) -OperationResults ([object[]]$operationResults.ToArray()) `
    -BlockedItems ([object[]]$blockedItems.ToArray()) -Conflicts ([object[]]$conflicts.ToArray())
