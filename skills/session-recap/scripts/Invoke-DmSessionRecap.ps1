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

function New-RecapBlock([string]$RequestId, [string]$Code, [string]$Message) {
    New-DmWorkflowResult -WorkflowRequestId $(if ($RequestId) { $RequestId } else { 'unknown' }) -Stage $Action -OverallStatus blocked `
        -Deliverables @([ordered]@{ deliverableId = 'recap'; kind = 'session-record-change'; status = 'blocked'; message = $Message; isPartialCompletion = $false }) `
        -BlockedItems @([ordered]@{ kind = 'deliverable'; deliverableId = 'recap'; completionCode = $Code; message = $Message })
}

if ([string]::IsNullOrWhiteSpace($RequestJson)) {
    New-RecapBlock 'unknown' 'INVALID_REQUEST' 'Supply one UTF-8 JSON WorkflowRequest.'
    exit
}
try { $workflow = ConvertFrom-Json -InputObject $RequestJson -AsHashtable -NoEnumerate -Depth 100 }
catch {
    New-RecapBlock 'unknown' 'INVALID_REQUEST' 'The supplied JSON is invalid.'
    exit
}
$check = Test-DmWorkflowRequest -Owner session-recap -Action $Action -Request $workflow
if (-not $check.isValid) {
    New-RecapBlock ([string]$workflow.workflowRequestId) 'INVALID_REQUEST' 'The recap aggregate request is invalid.'
    exit
}

$recap = $workflow.deliverables | Where-Object { $_.operation -ceq 'session.recap' } | Select-Object -First 1
$request = $recap.request
$targets = @($request.targets | ForEach-Object { [string]$_.path })
$featureRequest = [ordered]@{
    contractVersion = Get-DmContractVersion
    requestId = [guid]::NewGuid().ToString()
    operation = 'session.recap'
    vaultRoot = [string]$workflow.vaultRoot
    callerPreflight = $workflow.callerPreflight
    campaignGroup = $workflow.campaignGroup
    mode = $(if ($Action -ceq 'prepare') { 'inspect' } elseif ($Action -ceq 'preview') { 'preview' } else { 'apply' })
    arguments = [ordered]@{
        content = $(if ($Action -ceq 'prepare') {
            'Preparation only'
        } elseif ((Get-DmWorkflowField $request 'proposedContent').present) {
            ConvertTo-DmJcsJson -Value (Get-DmWorkflowField $request 'proposedContent').value
        } else {
            ConvertTo-DmJcsJson -Value ([ordered]@{ title = 'Session recap'; actualPlay = $request.confirmedOutcomes })
        })
    }
    targets = [string[]]$targets
}

$preflight = Invoke-DmPreflight -Request $featureRequest
if (-not $preflight.passed) {
    New-RecapBlock ([string]$workflow.workflowRequestId) ([string]$preflight.result.completionCode) 'Recap preflight blocked campaign-note access.'
    exit
}

$contextInputs = [System.Collections.Generic.List[object]]::new()
$adventurePaths = [System.Collections.Generic.List[string]]::new()
foreach ($source in $request.sources) {
    $resolution = Resolve-DmVaultTarget -Boundary $preflight.boundary -Path ([string]$source.path)
    if ($null -ne $resolution.code -or -not $resolution.exists -or $resolution.itemType -cne 'file') {
        New-RecapBlock ([string]$workflow.workflowRequestId) 'AMBIGUOUS_CONTEXT' 'A selected recap source could not be resolved.'
        exit
    }
    $bytes = Read-DmVaultTargetBytes -Boundary $preflight.boundary -Resolution $resolution
    if (-not $bytes.ok) {
        New-RecapBlock ([string]$workflow.workflowRequestId) ([string]$bytes.code) 'A selected recap source could not be read safely.'
        exit
    }
    $contextInputs.Add([ordered]@{ identity = [string]$source.identity; path = [string]$source.path; version = [string]$bytes.version })
    if ([string]$source.role -ceq 'adventure-plan') { $adventurePaths.Add([string]$source.path) }
}

$actualPlayDraft = [System.Collections.Generic.List[object]]::new()
$unusedPreparation = [System.Collections.Generic.List[object]]::new()
foreach ($outcome in $request.confirmedOutcomes) {
    $actualPlayDraft.Add([ordered]@{ outcomeId = [string]$outcome.outcomeId; summary = [string]$outcome.summary })
}
foreach ($disposition in $request.preparationDisposition) {
    if ([string]$disposition.status -ceq 'unused') {
        $unusedPreparation.Add([ordered]@{ preparationItemId = [string]$disposition.preparationItemId; status = 'unused' })
    }
}

$deliverables = [System.Collections.Generic.List[object]]::new()
$operationResults = [System.Collections.Generic.List[object]]::new()
$blockedItems = [System.Collections.Generic.List[object]]::new()

if ($Action -ceq 'prepare') {
    $runtimeVersion = Get-DmRuntimeVersion
    $preparationId = Get-DmWorkflowPreparationId -Operation 'session.recap' -Vault ([string]$workflow.vaultRoot) `
        -Campaign ([string]$workflow.campaignGroup.campaign) -Group ([string]$workflow.campaignGroup.group) `
        -ContextInputs $contextInputs.ToArray() -Targets @($request.targets) -Arguments ([ordered]@{ outcomes = [object[]]$actualPlayDraft.ToArray() }) `
        -Runtime @([ordered]@{ identity = 'session-workflow-runtime'; version = [string]$runtimeVersion })
    $deliverables.Add([ordered]@{
        deliverableId = [string]$recap.deliverableId
        kind = 'session-record-change'
        status = 'available'
        message = 'Confirmed recap draft is available; unused preparation and plans remain distinct.'
        isPartialCompletion = $false
        preparation = [ordered]@{
            preparationId = $preparationId
            contextInputs = [object[]]$contextInputs.ToArray()
            session = $request.session
            actualPlayDraft = [object[]]$actualPlayDraft.ToArray()
            unusedPreparation = [object[]]$unusedPreparation.ToArray()
            divergences = @()
            ambiguities = @()
            readOnlyAdventurePaths = [string[]]$adventurePaths.ToArray()
        }
    })
}
elseif ($Action -ceq 'preview') {
    $preview = Invoke-DmPreview -Request $featureRequest
    if ($null -eq $preview.preview) {
        $deliverables.Add([ordered]@{ deliverableId = [string]$recap.deliverableId; kind = 'session-record-change'; status = 'blocked'; message = 'The recap preview could not be generated.'; isPartialCompletion = $false })
        $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$recap.deliverableId; completionCode = [string]$preview.result.completionCode; message = 'Review state or recap proposal is not unambiguous.' })
    }
    else {
        $deliverables.Add([ordered]@{
            deliverableId = [string]$recap.deliverableId
            kind = 'session-record-change'
            status = 'available'
            message = 'Exact recap preview is available.'
            isPartialCompletion = $false
            preview = [ordered]@{
                previewId = [string]$preview.preview.previewId
                requiresApproval = $true
                targets = [object[]]$preview.preview.targets
                reviewedVersions = [object[]]$preview.preview.reviewedVersions
                reviewedDependencyVersions = [object[]]$preview.preview.reviewedDependencyVersions
                proposal = [ordered]@{
                    operation = 'session.recap'
                    scope = 'One confirmed session record.'
                    sourceOrReason = [object[]]$contextInputs.ToArray()
                    uncertainty = @()
                    conflicts = @()
                    proposedContent = $(if ((Get-DmWorkflowField $request 'proposedContent').present) { (Get-DmWorkflowField $request 'proposedContent').value } else { [ordered]@{ title = 'Session recap'; actualPlay = [object[]]$actualPlayDraft.ToArray(); preparationClassifications = @(); unusedPreparation = [object[]]$unusedPreparation.ToArray(); supersededPreparation = @(); divergences = @() } })
                }
            }
        })
    }
}
else {
    if (-not (Get-DmWorkflowField $request 'preparationId').present -or -not (Get-DmWorkflowField $request 'previewId').present -or
        -not (Get-DmWorkflowField $request 'approvedPreviewId').present) {
        $deliverables.Add([ordered]@{ deliverableId = [string]$recap.deliverableId; kind = 'session-record-change'; status = 'blocked'; message = 'Recap apply requires exact preview and later DM approval.'; isPartialCompletion = $false })
        $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$recap.deliverableId; completionCode = 'CONFIRMATION_REQUIRED'; message = 'Recap apply requires explicit later DM approval.' })
    }
    else {
        $featureRequest.previewId = [string]$request.previewId
        $featureRequest.approvedPreviewId = [string]$request.approvedPreviewId
        $featureRequest.reviewedVersions = @([ordered]@{ path = [string]$targets[0]; observedVersion = 'absent'; replacementVersion = 'sha256:' + ('0' * 64); conversionDecision = 'preserve' })
        $featureRequest.reviewedDependencyVersions = @()
        $apply = Invoke-DmApply -Request $featureRequest
        $status = if ($apply.result.completionCode -ceq 'NO_CHANGES') { 'unchanged' } elseif ($apply.result.completionStatus -ceq 'complete') { 'applied' } else { 'failed' }
        $deliverables.Add([ordered]@{ deliverableId = [string]$recap.deliverableId; kind = 'session-record-change'; status = $status; message = 'Recap apply result is complete.'; isPartialCompletion = $false })
        $operationResults.Add((New-DmWorkflowOperationRecord -DeliverableId ([string]$recap.deliverableId) -Operation 'session.recap' -Result $apply.result -TargetStates @()))
    }
}

foreach ($deliverable in @($workflow.deliverables | Where-Object { $_.operation -cin @('lore.evolution', 'knowledge.judgment', 'player.delivery') })) {
    if ([string]$deliverable.operation -ceq 'player.delivery') {
        $playerCheck = Test-DmPlayerDeliveryRequest -Request $deliverable.request
        $deliverables.Add([ordered]@{
            deliverableId = [string]$deliverable.deliverableId
            kind = [string]$deliverable.kind
            status = $(if ($playerCheck.isValid) { 'blocked' } else { 'blocked' })
            message = 'No complete final-byte player candidate was supplied.'
            isPartialCompletion = $false
            safeContent = $null
        })
        $blockedItems.Add([ordered]@{ kind = 'deliverable'; deliverableId = [string]$deliverable.deliverableId; completionCode = $(if ($playerCheck.isValid) { 'AMBIGUOUS_CONTEXT' } else { 'INVALID_REQUEST' }); message = 'Player delivery is independent and never inherits recap approval or campaign-write state.' })
    }
    else {
        $deliverables.Add([ordered]@{ deliverableId = [string]$deliverable.deliverableId; kind = [string]$deliverable.kind; status = 'available'; message = 'Independent lore or knowledge deliverable remains outside recap proposal state.'; isPartialCompletion = $false })
    }
}

$overall = Get-DmWorkflowAggregateStatus -Deliverables ([object[]]$deliverables.ToArray())
New-DmWorkflowResult -WorkflowRequestId ([string]$workflow.workflowRequestId) -Stage $Action -OverallStatus $overall `
    -Deliverables ([object[]]$deliverables.ToArray()) -OperationResults ([object[]]$operationResults.ToArray()) `
    -BlockedItems ([object[]]$blockedItems.ToArray()) -Conflicts @()
