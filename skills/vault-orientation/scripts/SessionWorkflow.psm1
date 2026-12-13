Set-StrictMode -Version Latest

foreach ($module in @(
    'RuntimeContract',
    'VaultPathValidation',
    'VaultBoundary',
    'DependencyPreflight',
    'RuntimePreflight',
    'PluginResources',
    'VaultConfiguration',
    'OperationRequest',
    'ChangePreview',
    'ApplyNoteChanges'
)) {
    Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath "$module.psm1") -ErrorAction Stop
}

$script:DmWorkflowOperationIds = @(
    'session.prepare',
    'session.recap',
    'knowledge.judgment',
    'lore.evolution',
    'player.delivery'
)
$script:DmWorkflowPreparationSectionRoles = @('context', 'possible-event', 'reminder', 'possible-discovery', 'unused-preparation')
$script:DmWorkflowPreparationStates = @('draft', 'ready-for-use', 'archived')
$script:DmWorkflowPreparationItemStates = @('tentative', 'used', 'unused', 'superseded')
$script:DmWorkflowPreparationAudiences = @('dm', 'player-facing')
$script:DmWorkflowPlayerKinds = @('handout', 'read-aloud')
$script:DmWorkflowSourceRoles = @{
    'session.prepare' = @('adventure', 'lore', 'rule', 'group-knowledge', 'character-knowledge', 'existing-preparation', 'session-record')
    'session.recap' = @('session-preparation', 'session-record', 'adventure-plan', 'outcome-reference')
    'knowledge.judgment' = @('character-knowledge', 'group-knowledge', 'dm-facing-truth')
    'lore.evolution' = @('existing-lore', 'session-record', 'dm-facing-context')
}
$script:DmWorkflowTargetIdentityPatterns = @{
    'session.prepare' = '\Apreparation-note\z'
    'session.recap' = '\Asession-record\z'
    'knowledge.judgment' = '\A(character|group):[^:\x00-\x1f]+\z'
    'lore.evolution' = '\Alore:[^:\x00-\x1f]+\z'
}
$script:DmWorkflowContentModes = @('preparation-only', 'actual-play', 'established-lore', 'knowledge-judgment', 'player-facing', 'proposal')
$script:DmWorkflowStatuses = @('available', 'applied', 'unchanged', 'blocked', 'failed', 'not-attempted')
$script:DmWorkflowTargetStates = @('applied', 'unchanged', 'failed', 'remaining')
$script:DmWorkflowAggregateStatuses = @('complete', 'partially completed', 'blocked')
$script:DmWorkflowHashPattern = '\Asha256:[0-9a-f]{64}\z'

function Get-DmWorkflowFieldNames {
    <#
    .SYNOPSIS
    Returns the field names exposed by a workflow record.
    .PARAMETER Value
    Record whose exact field names are inspected.
    #>
    param([AllowNull()]$Value)
    if ($Value -is [System.Collections.IDictionary]) { return @($Value.Keys) }
    if ($Value -is [System.Management.Automation.PSCustomObject]) { return @($Value.PSObject.Properties.Name) }
    @()
}

function Get-DmWorkflowField {
    <#
    .SYNOPSIS
    Reads one exact field from a workflow record.
    .PARAMETER Value
    Record to inspect.
    .PARAMETER Name
    Exact field name to retrieve.
    #>
    param([AllowNull()]$Value, [Parameter(Mandatory)][string]$Name)
    if ($Value -is [System.Collections.IDictionary]) {
        foreach ($key in $Value.Keys) {
            if ($key -is [string] -and $key -ceq $Name) {
                return [pscustomobject]@{ present = $true; value = $Value[$key] }
            }
        }
    }
    elseif ($Value -is [System.Management.Automation.PSCustomObject]) {
        foreach ($property in $Value.PSObject.Properties) {
            if ($property.Name -ceq $Name) {
                return [pscustomobject]@{ present = $true; value = $property.Value }
            }
        }
    }
    [pscustomobject]@{ present = $false; value = $null }
}

function Test-DmWorkflowObject {
    <#
    .SYNOPSIS
    Tests whether a value is a supported workflow record.
    .PARAMETER Value
    Value to test.
    #>
    param([AllowNull()]$Value)
    $Value -is [System.Collections.IDictionary] -or $Value -is [System.Management.Automation.PSCustomObject]
}

function Test-DmWorkflowArray {
    <#
    .SYNOPSIS
    Tests whether a value is an ordered workflow array.
    .PARAMETER Value
    Value to test.
    #>
    param([AllowNull()]$Value)
    $Value -is [array] -or
    ($null -ne $Value -and $Value -is [System.Collections.IList] -and
        $Value -isnot [string] -and $Value -isnot [System.Collections.IDictionary])
}

function Test-DmWorkflowText {
    <#
    .SYNOPSIS
    Validates non-empty workflow text and its maximum length.
    .PARAMETER Value
    Text value to validate.
    .PARAMETER MaximumLength
    Maximum permitted number of characters.
    #>
    param([AllowNull()]$Value, [int]$MaximumLength = 4096)
    if ($Value -isnot [string] -or [string]::IsNullOrWhiteSpace($Value) -or $Value.Length -gt $MaximumLength) {
        return $false
    }
    foreach ($character in $Value.ToCharArray()) {
        if ([char]::IsControl($character)) { return $false }
    }
    $true
}

function Add-DmWorkflowValidationError {
    <#
    .SYNOPSIS
    Adds a validation diagnostic to the current request result.
    .PARAMETER Errors
    Ordered collection receiving the diagnostic.
    .PARAMETER Message
    Safe diagnostic message to append.
    #>
    param([Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors, [Parameter(Mandatory)][string]$Message)
    $Errors.Add($Message)
}

function Test-DmWorkflowExactRecord {
    <#
    .SYNOPSIS
    Validates a closed record against its required and allowed fields.
    .PARAMETER Value
    Record to validate.
    .PARAMETER Allowed
    Exact field names permitted in the record.
    .PARAMETER Required
    Exact field names required in the record.
    .PARAMETER Label
    Diagnostic label for the record.
    .PARAMETER Errors
    Ordered collection receiving validation diagnostics.
    #>
    param(
        [AllowNull()]$Value,
        [Parameter(Mandatory)][string[]]$Allowed,
        [Parameter(Mandatory)][string[]]$Required,
        [Parameter(Mandatory)][string]$Label,
        [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors
    )
    if (-not (Test-DmWorkflowObject -Value $Value)) {
        Add-DmWorkflowValidationError -Errors $Errors -Message "$Label must be an object."
        return $false
    }
    $valid = $true
    foreach ($name in (Get-DmWorkflowFieldNames -Value $Value)) {
        if ($name -isnot [string] -or $name -cnotin $Allowed) {
            Add-DmWorkflowValidationError -Errors $Errors -Message "$Label contains an unknown field."
            $valid = $false
            break
        }
    }
    foreach ($name in $Required) {
        if (-not (Get-DmWorkflowField -Value $Value -Name $name).present) {
            Add-DmWorkflowValidationError -Errors $Errors -Message "$Label.$name is required."
            $valid = $false
        }
    }
    $valid
}

function Test-DmWorkflowPath {
    <#
    .SYNOPSIS
    Validates a vault-relative workflow path.
    .PARAMETER Value
    Path value to validate.
    .PARAMETER Label
    Diagnostic label for the path.
    .PARAMETER Errors
    Ordered collection receiving validation diagnostics.
    #>
    param([AllowNull()]$Value, [string]$Label, [AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors)
    if ($Value -isnot [string] -or -not (Test-DmVaultRelativePath -Path $Value).isValid) {
        Add-DmWorkflowValidationError -Errors $Errors -Message "$Label must be a safe vault-relative path."
        return $false
    }
    $true
}

function Test-DmWorkflowIdentity {
    <#
    .SYNOPSIS
    Validates a non-empty workflow identity.
    .PARAMETER Value
    Identity value to validate.
    .PARAMETER Label
    Diagnostic label for the identity.
    .PARAMETER Errors
    Ordered collection receiving validation diagnostics.
    #>
    param([AllowNull()]$Value, [string]$Label, [AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors)
    if (-not (Test-DmWorkflowText -Value $Value)) {
        Add-DmWorkflowValidationError -Errors $Errors -Message "$Label must be non-empty text without control characters."
        return $false
    }
    $true
}

function Test-DmWorkflowContent {
    <#
    .SYNOPSIS
    Validates non-empty text while allowing normal multiline Markdown.
    .PARAMETER Value
    Content to validate.
    .PARAMETER Label
    Diagnostic label for the content.
    .PARAMETER Errors
    Ordered collection receiving validation diagnostics.
    #>
    param([AllowNull()]$Value, [string]$Label, [AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors)
    if ($Value -isnot [string] -or [string]::IsNullOrWhiteSpace($Value) -or $Value -cmatch '[\x00-\x08\x0b\x0c\x0e-\x1f\x7f]') {
        Add-DmWorkflowValidationError -Errors $Errors -Message "$Label must be non-empty text without unsupported control characters."
        return $false
    }
    $true
}

function Test-DmWorkflowSourceRecords {
    <#
    .SYNOPSIS
    Validates ordered source records and their permitted roles.
    .PARAMETER Sources
    Ordered source records to validate.
    .PARAMETER AllowedRoles
    Exact roles permitted for this operation.
    .PARAMETER Label
    Diagnostic label for the source collection.
    .PARAMETER Errors
    Ordered collection receiving validation diagnostics.
    #>
    param(
        [AllowNull()]$Sources,
        [Parameter(Mandatory)][string[]]$AllowedRoles,
        [Parameter(Mandatory)][string]$Label,
        [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors
    )
    if (-not (Test-DmWorkflowArray -Value $Sources)) {
        Add-DmWorkflowValidationError -Errors $Errors -Message "$Label must be an ordered array."
        return $false
    }
    $valid = $true
    $identities = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    foreach ($source in $Sources) {
        if (-not (Test-DmWorkflowExactRecord -Value $source -Allowed @('identity', 'path', 'role') `
                -Required @('identity', 'path', 'role') -Label "$Label item" -Errors $Errors)) {
            $valid = $false
            continue
        }
        $identity = (Get-DmWorkflowField -Value $source -Name 'identity').value
        $path = (Get-DmWorkflowField -Value $source -Name 'path').value
        $role = (Get-DmWorkflowField -Value $source -Name 'role').value
        if (-not (Test-DmWorkflowIdentity -Value $identity -Label "$Label identity" -Errors $Errors) -or
            -not (Test-DmWorkflowPath -Value $path -Label "$Label path" -Errors $Errors)) {
            $valid = $false
        }
        if (-not $identities.Add([string]$identity)) {
            Add-DmWorkflowValidationError -Errors $Errors -Message "$Label identities must be unique."
            $valid = $false
        }
        if ($role -isnot [string] -or $role -cnotin $AllowedRoles) {
            Add-DmWorkflowValidationError -Errors $Errors -Message "$Label role is not allowed for this operation."
            $valid = $false
        }
    }
    $valid
}

function Test-DmWorkflowTargetRecords {
    <#
    .SYNOPSIS
    Validates ordered target records and their count bounds.
    .PARAMETER Targets
    Ordered target records to validate.
    .PARAMETER Label
    Diagnostic label for the target collection.
    .PARAMETER Errors
    Ordered collection receiving validation diagnostics.
    .PARAMETER Minimum
    Minimum permitted number of targets.
    .PARAMETER Maximum
    Maximum permitted number of targets.
    #>
    param(
        [AllowNull()]$Targets,
        [Parameter(Mandatory)][string]$Label,
        [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors,
        [int]$Minimum = 0,
        [int]$Maximum = 64
    )
    if (-not (Test-DmWorkflowArray -Value $Targets)) {
        Add-DmWorkflowValidationError -Errors $Errors -Message "$Label must be an ordered array."
        return $false
    }
    $valid = $true
    if ($Targets.Count -lt $Minimum -or $Targets.Count -gt $Maximum) {
        Add-DmWorkflowValidationError -Errors $Errors -Message "$Label must contain between $Minimum and $Maximum targets."
        $valid = $false
    }
    $identities = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    foreach ($target in $Targets) {
        if (-not (Test-DmWorkflowExactRecord -Value $target -Allowed @('identity', 'path') `
                -Required @('identity', 'path') -Label "$Label item" -Errors $Errors)) {
            $valid = $false
            continue
        }
        $identity = (Get-DmWorkflowField -Value $target -Name 'identity').value
        $path = (Get-DmWorkflowField -Value $target -Name 'path').value
        if (-not (Test-DmWorkflowIdentity -Value $identity -Label "$Label identity" -Errors $Errors) -or
            -not (Test-DmWorkflowPath -Value $path -Label "$Label path" -Errors $Errors)) {
            $valid = $false
        }
        if (-not $identities.Add([string]$identity)) {
            Add-DmWorkflowValidationError -Errors $Errors -Message "$Label identities must be unique."
            $valid = $false
        }
    }
    $valid
}

function Test-DmWorkflowSessionRecord {
    <#
    .SYNOPSIS
    Validates an explicit session identity and label record.
    .PARAMETER Value
    Session record to validate.
    .PARAMETER Label
    Diagnostic label for the record.
    .PARAMETER Errors
    Ordered collection receiving validation diagnostics.
    #>
    param([AllowNull()]$Value, [string]$Label, [AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors)
    $valid = Test-DmWorkflowExactRecord -Value $Value -Allowed @('identity', 'label') -Required @('identity', 'label') -Label $Label -Errors $Errors
    if ($valid) {
        foreach ($field in @('identity', 'label')) {
            if (-not (Test-DmWorkflowIdentity -Value (Get-DmWorkflowField -Value $Value -Name $field).value `
                    -Label "$Label.$field" -Errors $Errors)) { $valid = $false }
        }
    }
    $valid
}

function Test-DmWorkflowPreparationContent {
    <#
    .SYNOPSIS
    Validates a tentative preparation proposal.
    .PARAMETER Value
    Preparation content to validate.
    .PARAMETER Label
    Diagnostic label for the proposal.
    .PARAMETER Errors
    Ordered collection receiving validation diagnostics.
    #>
    param([AllowNull()]$Value, [string]$Label, [AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors)
    $valid = Test-DmWorkflowExactRecord -Value $Value `
        -Allowed @('title', 'status', 'sections', 'characterKnowledge', 'playerBoundary') `
        -Required @('title', 'status', 'sections', 'characterKnowledge', 'playerBoundary') -Label $Label -Errors $Errors
    if (-not $valid) { return $false }
    if (-not (Test-DmWorkflowIdentity (Get-DmWorkflowField $Value 'title').value "$Label.title" $Errors)) { $valid = $false }
    if ((Get-DmWorkflowField $Value 'status').value -cne 'tentative') {
        Add-DmWorkflowValidationError $Errors "$Label.status must be tentative."
        $valid = $false
    }
    $sections = (Get-DmWorkflowField $Value 'sections').value
    if (-not (Test-DmWorkflowArray $sections)) {
        Add-DmWorkflowValidationError $Errors "$Label.sections must be an ordered array."
        $valid = $false
    }
    else {
        foreach ($section in $sections) {
            if (-not (Test-DmWorkflowExactRecord $section @('heading', 'role', 'text') @('heading', 'role', 'text') "$Label section" $Errors)) {
                $valid = $false
                continue
            }
            if (-not (Test-DmWorkflowIdentity (Get-DmWorkflowField $section 'heading').value "$Label section heading" $Errors) -or
                (Get-DmWorkflowField $section 'role').value -cnotin $script:DmWorkflowPreparationSectionRoles -or
                -not (Test-DmWorkflowContent (Get-DmWorkflowField $section 'text').value "$Label section text" $Errors)) {
                Add-DmWorkflowValidationError $Errors "$Label contains an invalid section."
                $valid = $false
            }
        }
    }
    $knowledge = (Get-DmWorkflowField $Value 'characterKnowledge').value
    if (-not (Test-DmWorkflowArray $knowledge)) {
        Add-DmWorkflowValidationError $Errors "$Label.characterKnowledge must be an ordered array."
        $valid = $false
    }
    else {
        foreach ($entry in $knowledge) {
            if (-not (Test-DmWorkflowExactRecord $entry @('subjectId', 'knownFacts', 'exceptions') @('subjectId', 'knownFacts', 'exceptions') "$Label character knowledge" $Errors)) {
                $valid = $false
                continue
            }
            if (-not (Test-DmWorkflowIdentity (Get-DmWorkflowField $entry 'subjectId').value "$Label subjectId" $Errors)) {
                $valid = $false
            }
            foreach ($field in @('knownFacts', 'exceptions')) {
                $items = (Get-DmWorkflowField $entry $field).value
                if (-not (Test-DmWorkflowArray $items) -or @($items | Where-Object { -not (Test-DmWorkflowText $_) }).Count -gt 0) {
                    Add-DmWorkflowValidationError $Errors "$Label.$field must be an array of non-empty strings."
                    $valid = $false
                }
            }
        }
    }
    $boundary = (Get-DmWorkflowField $Value 'playerBoundary').value
    if ($null -ne $boundary) {
        if (-not (Test-DmWorkflowExactRecord $boundary @('kind', 'boundaryIdentity') @('kind', 'boundaryIdentity') "$Label.playerBoundary" $Errors) -or
            (Get-DmWorkflowField $boundary 'kind').value -cnotin $script:DmWorkflowPlayerKinds -or
            -not (Test-DmWorkflowIdentity (Get-DmWorkflowField $boundary 'boundaryIdentity').value "$Label boundary identity" $Errors)) {
            Add-DmWorkflowValidationError $Errors "$Label.playerBoundary is invalid."
            $valid = $false
        }
    }
    $valid
}

function Test-DmWorkflowStringArray {
    <#
    .SYNOPSIS
    Validates an ordered array of unique-shape workflow text values.
    .PARAMETER Value
    Array to validate.
    .PARAMETER Label
    Diagnostic label for the array.
    .PARAMETER Errors
    Ordered collection receiving validation diagnostics.
    .PARAMETER Minimum
    Minimum permitted number of values.
    #>
    param([AllowNull()]$Value, [string]$Label, [AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors, [int]$Minimum = 0)
    if (-not (Test-DmWorkflowArray -Value $Value) -or $Value.Count -lt $Minimum) {
        Add-DmWorkflowValidationError $Errors "$Label must be an ordered string array."
        return $false
    }
    $valid = $true
    foreach ($item in $Value) {
        if (-not (Test-DmWorkflowIdentity $item "$Label item" $Errors)) { $valid = $false }
    }
    $valid
}

function Test-DmWorkflowConfirmation {
    <#
    .SYNOPSIS
    Validates an explicit DM-confirmation record.
    .PARAMETER Value
    Confirmation record to validate.
    .PARAMETER Label
    Diagnostic label for the record.
    .PARAMETER Errors
    Ordered collection receiving validation diagnostics.
    #>
    param([AllowNull()]$Value, [string]$Label, [AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors)
    $valid = Test-DmWorkflowExactRecord $Value @('kind', 'sourceIdentity', 'recordedBasis') `
        @('kind', 'sourceIdentity', 'recordedBasis') $Label $Errors
    if (-not $valid) { return $false }
    if ((Get-DmWorkflowField $Value 'kind').value -cne 'dm-confirmed' -or
        -not (Test-DmWorkflowIdentity (Get-DmWorkflowField $Value 'sourceIdentity').value "$Label.sourceIdentity" $Errors) -or
        -not (Test-DmWorkflowIdentity (Get-DmWorkflowField $Value 'recordedBasis').value "$Label.recordedBasis" $Errors)) {
        Add-DmWorkflowValidationError $Errors "$Label must contain explicit DM confirmation."
        return $false
    }
    $true
}

function Test-DmWorkflowKnowledgeJudgment {
    <#
    .SYNOPSIS
    Validates a closed knowledge judgment and its explicit exceptions.
    .PARAMETER Value
    Knowledge judgment to validate.
    .PARAMETER Label
    Diagnostic label for the judgment.
    .PARAMETER Errors
    Ordered collection receiving validation diagnostics.
    #>
    param([AllowNull()]$Value, [string]$Label, [AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors)
    $valid = Test-DmWorkflowExactRecord $Value `
        @('kind', 'scope', 'subjects', 'exceptions', 'content', 'status', 'truthReference') `
        @('kind', 'scope', 'subjects', 'exceptions', 'content', 'status', 'truthReference') $Label $Errors
    if (-not $valid) { return $false }
    $scope = (Get-DmWorkflowField $Value 'scope').value
    $kind = (Get-DmWorkflowField $Value 'kind').value
    $subjects = (Get-DmWorkflowField $Value 'subjects').value
    $status = (Get-DmWorkflowField $Value 'status').value
    $content = (Get-DmWorkflowField $Value 'content').value
    if ($kind -cne 'dm-judgment' -or $scope -cnotin @('individual', 'subset', 'group') -or
        $status -cnotin @('known', 'rumor', 'mistaken-belief', 'does-not-know')) {
        Add-DmWorkflowValidationError $Errors "$Label has an unsupported judgment kind, scope, or status."
        $valid = $false
    }
    if (-not (Test-DmWorkflowStringArray $subjects "$Label.subjects" $Errors 1)) { $valid = $false }
    else {
        if ($scope -ceq 'individual' -and $subjects.Count -ne 1) {
            Add-DmWorkflowValidationError $Errors "$Label individual scope requires exactly one subject."
            $valid = $false
        }
        $uniqueSubjects = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
        foreach ($subject in $subjects) {
            if (-not $uniqueSubjects.Add($subject)) {
                Add-DmWorkflowValidationError $Errors "$Label.subjects must be unique."
                $valid = $false
            }
        }
    }
    if (-not (Test-DmWorkflowIdentity $content "$Label.content" $Errors)) { $valid = $false }
    $exceptions = (Get-DmWorkflowField $Value 'exceptions').value
    if (-not (Test-DmWorkflowArray $exceptions)) {
        Add-DmWorkflowValidationError $Errors "$Label.exceptions must be an ordered array."
        $valid = $false
    }
    else {
        $exceptionScopes = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
        foreach ($exception in $exceptions) {
            if (-not (Test-DmWorkflowExactRecord $exception @('scope', 'kind', 'replacementStatus') `
                    @('scope', 'kind', 'replacementStatus') "$Label exception" $Errors)) {
                $valid = $false
                continue
            }
            $exceptionScope = (Get-DmWorkflowField $exception 'scope').value
            $exceptionKind = (Get-DmWorkflowField $exception 'kind').value
            $replacementStatus = (Get-DmWorkflowField $exception 'replacementStatus').value
            if ($exceptionScope -isnot [string] -or $exceptionScope -cnotmatch '\A(character|group):[^:\x00-\x1f]+\z' -or
                -not $exceptionScopes.Add([string]$exceptionScope)) {
                Add-DmWorkflowValidationError $Errors "$Label exception scope must be a unique explicit character or group identity."
                $valid = $false
            }
            if ($exceptionKind -cnotin @('excluded', 'uninformed', 'different-status') -or
                ($exceptionKind -cin @('excluded', 'uninformed') -and $null -ne $replacementStatus) -or
                ($exceptionKind -ceq 'different-status' -and $replacementStatus -cnotin @('known', 'rumor', 'mistaken-belief', 'does-not-know'))) {
                Add-DmWorkflowValidationError $Errors "$Label exception kind and replacementStatus do not match."
                $valid = $false
            }
        }
    }
    $truthReference = (Get-DmWorkflowField $Value 'truthReference').value
    if ($null -ne $truthReference -and
        -not (Test-DmWorkflowExactRecord $truthReference @('identity', 'path') @('identity', 'path') "$Label.truthReference" $Errors)) {
        $valid = $false
    }
    elseif ($null -ne $truthReference) {
        if (-not (Test-DmWorkflowIdentity (Get-DmWorkflowField $truthReference 'identity').value "$Label.truthReference.identity" $Errors) -or
            -not (Test-DmWorkflowPath (Get-DmWorkflowField $truthReference 'path').value "$Label.truthReference.path" $Errors)) { $valid = $false }
    }
    $valid
}

function Test-DmWorkflowPlayerDeliveryRequest {
    <#
    .SYNOPSIS
    Validates an independent read-only player-delivery request.
    .PARAMETER Value
    Delivery request to validate.
    .PARAMETER Label
    Diagnostic label for the request.
    .PARAMETER Errors
    Ordered collection receiving validation diagnostics.
    #>
    param([AllowNull()]$Value, [string]$Label, [AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors)
    $valid = Test-DmWorkflowExactRecord $Value @('audience', 'intendedBoundary', 'sourceRefs', 'knowledgeBasis') `
        @('audience', 'intendedBoundary', 'sourceRefs') $Label $Errors
    if (-not $valid) { return $false }
    foreach ($field in @('audience', 'intendedBoundary')) {
        if (-not (Test-DmWorkflowIdentity (Get-DmWorkflowField $Value $field).value "$Label.$field" $Errors)) { $valid = $false }
    }
    $refs = (Get-DmWorkflowField $Value 'sourceRefs').value
    if (-not (Test-DmWorkflowArray $refs) -or $refs.Count -eq 0) {
        Add-DmWorkflowValidationError $Errors "$Label.sourceRefs must be a non-empty ordered array."
        $valid = $false
    }
    else {
        $identities = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
        foreach ($ref in $refs) {
            if (-not (Test-DmWorkflowExactRecord $ref @('identity', 'path') @('identity', 'path') "$Label source ref" $Errors)) {
                $valid = $false
                continue
            }
            $identity = (Get-DmWorkflowField $ref 'identity').value
            if (-not (Test-DmWorkflowIdentity $identity "$Label source identity" $Errors) -or
                -not (Test-DmWorkflowPath (Get-DmWorkflowField $ref 'path').value "$Label source path" $Errors) -or
                -not $identities.Add([string]$identity)) {
                Add-DmWorkflowValidationError $Errors "$Label source identities must be unique and valid."
                $valid = $false
            }
        }
    }
    $basisField = Get-DmWorkflowField $Value 'knowledgeBasis'
    if ($basisField.present) {
        $basis = $basisField.value
        if (-not (Test-DmWorkflowArray $basis) -or $basis.Count -eq 0) {
            Add-DmWorkflowValidationError $Errors "$Label.knowledgeBasis must be a non-empty ordered array when provided."
            $valid = $false
        }
        else {
            foreach ($entry in $basis) {
                if (-not (Test-DmWorkflowExactRecord $entry @('subjectId', 'contentIdentity', 'status') `
                        @('subjectId', 'contentIdentity', 'status') "$Label knowledge basis" $Errors)) {
                    $valid = $false
                    continue
                }
                $subject = (Get-DmWorkflowField $entry 'subjectId').value
                if (-not (Test-DmWorkflowIdentity $subject "$Label knowledge subject" $Errors) -or
                    -not (Test-DmWorkflowIdentity (Get-DmWorkflowField $entry 'contentIdentity').value "$Label knowledge identity" $Errors) -or
                    (Get-DmWorkflowField $entry 'status').value -cnotin @('known', 'rumor', 'mistaken-belief')) {
                    Add-DmWorkflowValidationError $Errors "$Label knowledge basis contains an invalid entry."
                    $valid = $false
                }
            }
        }
    }
    $valid
}

function Test-DmWorkflowProposal {
    <#
    .SYNOPSIS
    Validates the closed proposal fields for a non-preparation operation.
    .PARAMETER Value
    Proposed content to validate.
    .PARAMETER Operation
    Fixed operation identifier.
    .PARAMETER Request
    Original operation request supplying the expected targets.
    .PARAMETER Errors
    Ordered collection receiving validation diagnostics.
    #>
    param(
        [AllowNull()]$Value,
        [Parameter(Mandatory)][string]$Operation,
        [AllowNull()]$Request,
        [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors
    )
    $label = "$Operation proposedContent"
    $fields = switch -CaseSensitive ($Operation) {
        'session.recap' { @('title', 'actualPlay', 'preparationClassifications', 'unusedPreparation', 'supersededPreparation', 'divergences') }
        'knowledge.judgment' { @('kind', 'judgment', 'targetUpdates') }
        'lore.evolution' { @('kind', 'factId', 'preservedPriorContext', 'newState', 'provenance', 'targetUpdates') }
    }
    if (-not (Test-DmWorkflowExactRecord $Value $fields $fields $label $Errors)) { return $false }
    $valid = $true
    if ($Operation -ceq 'session.recap') {
        if (-not (Test-DmWorkflowIdentity (Get-DmWorkflowField $Value 'title').value "$label.title" $Errors)) { $valid = $false }
        $confirmedIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
        $outcomes = (Get-DmWorkflowField $Request 'confirmedOutcomes').value
        if (Test-DmWorkflowArray $outcomes) {
            foreach ($outcome in $outcomes) { [void]$confirmedIds.Add([string](Get-DmWorkflowField $outcome 'outcomeId').value) }
        }
        $actualIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
        $actualIndex = 0
        foreach ($field in @('actualPlay', 'preparationClassifications', 'unusedPreparation', 'supersededPreparation', 'divergences')) {
            $items = (Get-DmWorkflowField $Value $field).value
            if (-not (Test-DmWorkflowArray $items)) {
                Add-DmWorkflowValidationError $Errors "$label.$field must be an ordered array."
                $valid = $false
                continue
            }
            foreach ($item in $items) {
                $allowed = switch ($field) {
                    'actualPlay' { @('outcomeId', 'text') }
                    'preparationClassifications' { @('preparationItemId', 'status', 'outcomeIds') }
                    'divergences' { @('preparationItemId', 'outcomeIds', 'explanation') }
                    default { @('preparationItemId', 'text', 'status') }
                }
                $required = if ($field -ceq 'divergences') { @('preparationItemId', 'outcomeIds') } else { $allowed }
                if (-not (Test-DmWorkflowExactRecord $item $allowed $required "$label.$field item" $Errors)) {
                    $valid = $false
                    continue
                }
                foreach ($name in $required) {
                    if ($name -ceq 'outcomeIds') {
                        if (-not (Test-DmWorkflowStringArray (Get-DmWorkflowField $item $name).value "$label.$field.$name" $Errors)) { $valid = $false }
                    }
                    elseif ($name -ceq 'text') {
                        if (-not (Test-DmWorkflowContent (Get-DmWorkflowField $item $name).value "$label.$field.$name" $Errors)) { $valid = $false }
                    }
                    elseif (-not (Test-DmWorkflowIdentity (Get-DmWorkflowField $item $name).value "$label.$field.$name" $Errors)) {
                        $valid = $false
                    }
                }
                if ((Get-DmWorkflowField $item 'explanation').present -and
                    -not (Test-DmWorkflowIdentity (Get-DmWorkflowField $item 'explanation').value "$label.divergences.explanation" $Errors)) { $valid = $false }
                if ($field -ceq 'actualPlay') {
                    $outcomeId = (Get-DmWorkflowField $item 'outcomeId').value
                    if ($outcomeId -isnot [string] -or -not $confirmedIds.Contains($outcomeId) -or -not $actualIds.Add($outcomeId) -or
                        -not (Test-DmWorkflowArray $outcomes) -or $actualIndex -ge $outcomes.Count -or
                        $outcomeId -cne (Get-DmWorkflowField $outcomes[$actualIndex] 'outcomeId').value) {
                        Add-DmWorkflowValidationError $Errors "$label.actualPlay must reference each confirmed outcome exactly once in request order."
                        $valid = $false
                    }
                    $actualIndex++
                }
                if ($field -cin @('preparationClassifications', 'divergences')) {
                    $outcomeIds = (Get-DmWorkflowField $item 'outcomeIds').value
                    if (Test-DmWorkflowArray $outcomeIds) {
                        foreach ($outcomeId in $outcomeIds) {
                            if ($outcomeId -isnot [string] -or -not $confirmedIds.Contains($outcomeId)) {
                                Add-DmWorkflowValidationError $Errors "$label.$field must reference confirmed outcomes."
                                $valid = $false
                            }
                        }
                    }
                }
                if ($field -ceq 'preparationClassifications') {
                    $status = (Get-DmWorkflowField $item 'status').value
                    $outcomeIds = (Get-DmWorkflowField $item 'outcomeIds').value
                    if ($status -cnotin @('used', 'unused', 'superseded') -or
                        ((Test-DmWorkflowArray $outcomeIds) -and (($status -ceq 'used' -and $outcomeIds.Count -eq 0) -or
                            ($status -cin @('unused', 'superseded') -and $outcomeIds.Count -ne 0)))) {
                        Add-DmWorkflowValidationError $Errors "$label classification status and outcomes do not match."
                        $valid = $false
                    }
                }
                if (($field -ceq 'unusedPreparation' -and (Get-DmWorkflowField $item 'status').value -cne 'unused') -or
                    ($field -ceq 'supersededPreparation' -and (Get-DmWorkflowField $item 'status').value -cne 'superseded')) {
                    Add-DmWorkflowValidationError $Errors "$label preparation status does not match its collection."
                    $valid = $false
                }
            }
        }
        if ($actualIds.Count -ne $confirmedIds.Count) {
            Add-DmWorkflowValidationError $Errors "$label.actualPlay must reference each confirmed outcome exactly once."
            $valid = $false
        }
        return $valid
    }

    $expectedKind = if ($Operation -ceq 'knowledge.judgment') { 'knowledge-judgment' } else { 'lore-evolution' }
    if ((Get-DmWorkflowField $Value 'kind').value -cne $expectedKind) {
        Add-DmWorkflowValidationError $Errors "$label.kind does not match its operation."
        $valid = $false
    }
    if ($Operation -ceq 'knowledge.judgment') {
        $judgment = (Get-DmWorkflowField $Value 'judgment').value
        $original = (Get-DmWorkflowField $Request 'judgment').value
        $judgmentValid = Test-DmWorkflowKnowledgeJudgment $judgment "$label.judgment" $Errors
        if (-not $judgmentValid) { $valid = $false }
        if ($judgmentValid -and (Test-DmWorkflowObject $original) -and
            (ConvertTo-DmJcsJson $judgment) -cne (ConvertTo-DmJcsJson $original)) {
            Add-DmWorkflowValidationError $Errors "$label.judgment must match the request."
            $valid = $false
        }
    }
    else {
        foreach ($name in @('factId', 'preservedPriorContext', 'newState')) {
            if (-not (Test-DmWorkflowIdentity (Get-DmWorkflowField $Value $name).value "$label.$name" $Errors)) { $valid = $false }
        }
        $evolution = (Get-DmWorkflowField $Request 'evolution').value
        foreach ($pair in @(
                @('factId', 'factId'),
                @('newState', 'newState')
            )) {
            if ((Get-DmWorkflowField $Value $pair[0]).value -cne (Get-DmWorkflowField $evolution $pair[1]).value) {
                Add-DmWorkflowValidationError $Errors "$label.$($pair[0]) must match the request."
                $valid = $false
            }
        }
        $provenance = (Get-DmWorkflowField $Value 'provenance').value
        $original = (Get-DmWorkflowField $evolution 'provenance').value
        $provenanceFields = if ((Get-DmWorkflowField $original 'kind').value -ceq 'none') {
            @('kind', 'reason')
        }
        else {
            @('kind', 'sessionIdentity', 'sessionPath', 'sourceScope', 'selectionBasis')
        }
        if (-not (Test-DmWorkflowExactRecord $provenance $provenanceFields $provenanceFields "$label.provenance" $Errors)) {
            $valid = $false
        }
        else {
            foreach ($name in $provenanceFields) {
                if ((Get-DmWorkflowField $provenance $name).value -isnot [string] -or
                    (Get-DmWorkflowField $provenance $name).value -cne (Get-DmWorkflowField $original $name).value) {
                    Add-DmWorkflowValidationError $Errors "$label.provenance must match the request."
                    $valid = $false
                    break
                }
            }
        }
    }
    $updates = (Get-DmWorkflowField $Value 'targetUpdates').value
    $targets = (Get-DmWorkflowField $Request 'targets').value
    if (-not (Test-DmWorkflowArray $updates) -or -not (Test-DmWorkflowArray $targets) -or $updates.Count -ne $targets.Count) {
        Add-DmWorkflowValidationError $Errors "$label.targetUpdates must match the requested targets."
        return $false
    }
    $targetIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    foreach ($target in $targets) { [void]$targetIds.Add([string](Get-DmWorkflowField $target 'identity').value) }
    foreach ($update in $updates) {
        $updateFields = if ($Operation -ceq 'knowledge.judgment') { @('targetIdentity', 'content', 'includedExceptionIds') } else { @('targetIdentity', 'content') }
        if (-not (Test-DmWorkflowExactRecord $update $updateFields $updateFields "$label.targetUpdates item" $Errors)) {
            $valid = $false
            continue
        }
        $targetId = (Get-DmWorkflowField $update 'targetIdentity').value
        if (-not (Test-DmWorkflowIdentity $targetId "$label.targetIdentity" $Errors)) { $valid = $false }
        elseif (-not $targetIds.Remove([string]$targetId)) {
            Add-DmWorkflowValidationError $Errors "$label.targetUpdates must contain each requested target exactly once."
            $valid = $false
        }
        if (-not (Test-DmWorkflowContent (Get-DmWorkflowField $update 'content').value "$label.content" $Errors)) { $valid = $false }
        if ($Operation -ceq 'knowledge.judgment' -and
            -not (Test-DmWorkflowStringArray (Get-DmWorkflowField $update 'includedExceptionIds').value "$label.includedExceptionIds" $Errors)) { $valid = $false }
    }
    $valid
}

function Test-DmWorkflowOperationRequest {
    <#
    .SYNOPSIS
    Validates an operation-specific workflow request.
    .PARAMETER Value
    Operation request to validate.
    .PARAMETER Operation
    Fixed registered operation identifier.
    .PARAMETER Action
    Requested workflow stage.
    .PARAMETER Errors
    Ordered collection receiving validation diagnostics.
    #>
    param(
        [AllowNull()]$Value,
        [Parameter(Mandatory)][string]$Operation,
        [Parameter(Mandatory)][string]$Action,
        [AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors
    )
    $valid = $true
    if ($Operation -ceq 'player.delivery') {
        return (Test-DmWorkflowPlayerDeliveryRequest $Value "$Operation request" $Errors)
    }
    $sources = (Get-DmWorkflowField $Value 'sources').value
    $targets = (Get-DmWorkflowField $Value 'targets').value
    switch -CaseSensitive ($Operation) {
        'session.prepare' {
            if (-not (Test-DmWorkflowSessionRecord (Get-DmWorkflowField $Value 'session').value "$Operation session" $Errors)) { $valid = $false }
            if (-not (Test-DmWorkflowSourceRecords $sources $script:DmWorkflowSourceRoles[$Operation] "$Operation sources" $Errors)) { $valid = $false }
            if (-not (Test-DmWorkflowTargetRecords $targets "$Operation targets" $Errors 0 1)) { $valid = $false }
            foreach ($target in @($targets)) {
                if ((Get-DmWorkflowField $target 'identity').value -cnotmatch $script:DmWorkflowTargetIdentityPatterns[$Operation]) {
                    Add-DmWorkflowValidationError $Errors 'session.prepare target identity must be preparation-note.'
                    $valid = $false
                }
            }
            if ((Get-DmWorkflowField $Value 'audience').value -cnotin $script:DmWorkflowPreparationAudiences) {
                Add-DmWorkflowValidationError $Errors 'session.prepare audience must be dm or player-facing.'
                $valid = $false
            }
            if ($Action -in @('preview', 'apply')) {
                $audience = (Get-DmWorkflowField $Value 'audience').value
                $boundary = (Get-DmWorkflowField (Get-DmWorkflowField $Value 'proposedContent').value 'playerBoundary').value
                if ($audience -ceq 'player-facing' -and $null -eq $boundary) {
                    Add-DmWorkflowValidationError $Errors 'Player-facing preparation requires an explicit player boundary.'
                    $valid = $false
                }
                elseif ($audience -ceq 'dm' -and $null -ne $boundary) {
                    Add-DmWorkflowValidationError $Errors 'DM-only preparation cannot include a player boundary.'
                    $valid = $false
                }
            }
        }
        'session.recap' {
            if (-not (Test-DmWorkflowSessionRecord (Get-DmWorkflowField $Value 'session').value "$Operation session" $Errors)) { $valid = $false }
            if (-not (Test-DmWorkflowSourceRecords $sources $script:DmWorkflowSourceRoles[$Operation] "$Operation sources" $Errors)) { $valid = $false }
            if (-not (Test-DmWorkflowTargetRecords $targets "$Operation targets" $Errors 1 1)) { $valid = $false }
            elseif ((Get-DmWorkflowField $targets[0] 'identity').value -cnotmatch $script:DmWorkflowTargetIdentityPatterns[$Operation]) {
                Add-DmWorkflowValidationError $Errors 'session.recap target identity must be session-record.'
                $valid = $false
            }
            $outcomes = (Get-DmWorkflowField $Value 'confirmedOutcomes').value
            if (-not (Test-DmWorkflowArray $outcomes)) {
                Add-DmWorkflowValidationError $Errors 'session.recap confirmedOutcomes must be an ordered array.'
                $valid = $false
            }
            else {
                $outcomeIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
                foreach ($outcome in $outcomes) {
                    if (-not (Test-DmWorkflowExactRecord $outcome @('outcomeId', 'summary', 'confirmation') `
                            @('outcomeId', 'summary', 'confirmation') "$Operation outcome" $Errors) -or
                        -not (Test-DmWorkflowIdentity (Get-DmWorkflowField $outcome 'outcomeId').value "$Operation outcomeId" $Errors) -or
                        -not (Test-DmWorkflowIdentity (Get-DmWorkflowField $outcome 'summary').value "$Operation outcome summary" $Errors) -or
                        -not (Test-DmWorkflowConfirmation (Get-DmWorkflowField $outcome 'confirmation').value "$Operation confirmation" $Errors)) {
                        $valid = $false
                    }
                    else {
                        $outcomeId = (Get-DmWorkflowField $outcome 'outcomeId').value
                        if (-not $outcomeIds.Add($outcomeId)) {
                            Add-DmWorkflowValidationError $Errors "$Operation outcomeId values must be unique."
                            $valid = $false
                        }
                    }
                }
            }
            $dispositions = (Get-DmWorkflowField $Value 'preparationDisposition').value
            if (-not (Test-DmWorkflowArray $dispositions)) {
                Add-DmWorkflowValidationError $Errors 'session.recap preparationDisposition must be an ordered array.'
                $valid = $false
            }
            else {
                foreach ($entry in $dispositions) {
                    if (-not (Test-DmWorkflowExactRecord $entry @('preparationItemId', 'status') `
                            @('preparationItemId', 'status') "$Operation preparation disposition" $Errors) -or
                        -not (Test-DmWorkflowIdentity (Get-DmWorkflowField $entry 'preparationItemId').value "$Operation preparationItemId" $Errors) -or
                        (Get-DmWorkflowField $entry 'status').value -cnotin $script:DmWorkflowPreparationItemStates[1..3]) {
                        Add-DmWorkflowValidationError $Errors 'session.recap preparation disposition is invalid.'
                        $valid = $false
                    }
                }
            }
        }
        'knowledge.judgment' {
            if (-not (Test-DmWorkflowKnowledgeJudgment (Get-DmWorkflowField $Value 'judgment').value "$Operation judgment" $Errors)) { $valid = $false }
            if (-not (Test-DmWorkflowSourceRecords $sources $script:DmWorkflowSourceRoles[$Operation] "$Operation sources" $Errors)) { $valid = $false }
            if (-not (Test-DmWorkflowTargetRecords $targets "$Operation targets" $Errors 1 64)) { $valid = $false }
            else {
                foreach ($target in $targets) {
                    $identity = (Get-DmWorkflowField $target 'identity').value
                    if ($identity -isnot [string] -or $identity -cnotmatch $script:DmWorkflowTargetIdentityPatterns[$Operation]) {
                        Add-DmWorkflowValidationError $Errors 'knowledge.judgment targets must use explicit character:<id> or group:<id> identities.'
                        $valid = $false
                    }
                }
            }
        }
        'lore.evolution' {
            $evolution = (Get-DmWorkflowField $Value 'evolution').value
            if (-not (Test-DmWorkflowExactRecord $evolution @('factId', 'priorState', 'newState', 'provenance', 'basis') `
                    @('factId', 'priorState', 'newState', 'provenance', 'basis') "$Operation evolution" $Errors)) {
                $valid = $false
            }
            else {
                $factId = (Get-DmWorkflowField $evolution 'factId').value
                foreach ($field in @('factId', 'priorState', 'newState')) {
                    if (-not (Test-DmWorkflowIdentity (Get-DmWorkflowField $evolution $field).value "$Operation evolution.$field" $Errors)) { $valid = $false }
                }
                if ($factId -is [string] -and (Test-DmWorkflowArray $targets) -and $targets.Count -eq 1 -and
                    (Get-DmWorkflowField $targets[0] 'identity').value -cne "lore:$factId") {
                    Add-DmWorkflowValidationError $Errors 'lore.evolution target identity must exactly match lore:<factId>.'
                    $valid = $false
                }
                $provenance = (Get-DmWorkflowField $evolution 'provenance').value
                $provenanceKind = (Get-DmWorkflowField $provenance 'kind').value
                if ($provenanceKind -ceq 'session') {
                    if (-not (Test-DmWorkflowExactRecord $provenance @('kind', 'sessionIdentity', 'sessionPath', 'sourceScope', 'selectionBasis') `
                            @('kind', 'sessionIdentity', 'sessionPath', 'sourceScope', 'selectionBasis') "$Operation session provenance" $Errors)) { $valid = $false }
                    foreach ($field in @('sessionIdentity', 'sourceScope', 'selectionBasis')) {
                        if (-not (Test-DmWorkflowIdentity (Get-DmWorkflowField $provenance $field).value "$Operation provenance.$field" $Errors)) { $valid = $false }
                    }
                    if (-not (Test-DmWorkflowPath (Get-DmWorkflowField $provenance 'sessionPath').value "$Operation provenance.sessionPath" $Errors)) { $valid = $false }
                }
                elseif ($provenanceKind -ceq 'none') {
                    if (-not (Test-DmWorkflowExactRecord $provenance @('kind', 'reason') @('kind', 'reason') "$Operation none provenance" $Errors) -or
                        -not (Test-DmWorkflowIdentity (Get-DmWorkflowField $provenance 'reason').value "$Operation provenance.reason" $Errors)) { $valid = $false }
                }
                else {
                    Add-DmWorkflowValidationError $Errors 'lore.evolution provenance must explicitly identify one session or none.'
                    $valid = $false
                }
                if (-not (Test-DmWorkflowConfirmation (Get-DmWorkflowField $evolution 'basis').value "$Operation basis" $Errors)) { $valid = $false }
            }
            if (-not (Test-DmWorkflowSourceRecords $sources $script:DmWorkflowSourceRoles[$Operation] "$Operation sources" $Errors)) { $valid = $false }
            if (-not (Test-DmWorkflowTargetRecords $targets "$Operation targets" $Errors 1 1)) { $valid = $false }
            if ((Test-DmWorkflowArray $targets) -and $targets.Count -eq 1 -and ((Get-DmWorkflowField $targets[0] 'identity').value -isnot [string] -or
                    (Get-DmWorkflowField $targets[0] 'identity').value -cnotmatch $script:DmWorkflowTargetIdentityPatterns[$Operation])) {
                Add-DmWorkflowValidationError $Errors 'lore.evolution requires exactly one lore:<factId> target.'
                $valid = $false
            }
        }
    }
    $valid
}

function Test-DmWorkflowStageFields {
    <#
    .SYNOPSIS
    Validates stage-specific fields for one operation request.
    .PARAMETER Request
    Operation request to validate.
    .PARAMETER Operation
    Fixed registered operation identifier.
    .PARAMETER Action
    Requested workflow stage.
    .PARAMETER Errors
    Ordered collection receiving validation diagnostics.
    #>
    param(
        [AllowNull()]$Request,
        [Parameter(Mandatory)][string]$Operation,
        [Parameter(Mandatory)][string]$Action,
        [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors
    )
    $fieldSpec = switch -CaseSensitive ($Operation) {
        'session.prepare' { @{ base = @('session', 'sources', 'targets', 'audience'); proposal = 'preparation' } }
        'session.recap' { @{ base = @('session', 'sources', 'targets', 'confirmedOutcomes', 'preparationDisposition'); proposal = 'recap' } }
        'knowledge.judgment' { @{ base = @('judgment', 'sources', 'targets'); proposal = 'knowledge' } }
        'lore.evolution' { @{ base = @('evolution', 'sources', 'targets'); proposal = 'lore' } }
        'player.delivery' { @{ base = @('audience', 'intendedBoundary', 'sourceRefs'); proposal = $null } }
        default { return $false }
    }
    $allowed = [System.Collections.Generic.List[string]]::new()
    $required = [System.Collections.Generic.List[string]]::new()
    foreach ($field in $fieldSpec.base) { $allowed.Add($field); $required.Add($field) }
    if ($Operation -ceq 'player.delivery') { $allowed.Add('knowledgeBasis') }
    if ($fieldSpec.proposal -and $Action -in @('preview', 'apply')) {
        foreach ($field in @('preparationId', 'proposedContent')) { $allowed.Add($field); $required.Add($field) }
    }
    if ($Action -ceq 'apply' -and $fieldSpec.proposal) {
        foreach ($field in @('previewId', 'approvedPreviewId', 'approvalEvidence', 'declinedReviewId')) { $allowed.Add($field) }
        $required.Add('previewId')
    }
    $valid = Test-DmWorkflowExactRecord -Value $Request -Allowed $allowed.ToArray() -Required $required.ToArray() `
        -Label "$Operation request" -Errors $Errors
    if (-not $valid) { return $false }
    if (-not (Test-DmWorkflowOperationRequest -Value $Request -Operation $Operation -Action $Action -Errors $Errors)) { return $false }
    if ($Operation -ceq 'session.prepare' -and $Action -cin @('preview', 'apply')) {
        $targets = (Get-DmWorkflowField $Request 'targets').value
        if ((Test-DmWorkflowArray $targets) -and $targets.Count -ne 1) {
            Add-DmWorkflowValidationError $Errors 'session.prepare preview and apply require exactly one target.'
            $valid = $false
        }
    }

    if ($fieldSpec.proposal -and $Action -in @('preview', 'apply')) {
        $preparationId = (Get-DmWorkflowField $Request 'preparationId').value
        if ($preparationId -isnot [string] -or $preparationId -cnotmatch $script:DmWorkflowHashPattern) {
            Add-DmWorkflowValidationError $Errors "$Operation preparationId must be a sha256 identifier."
            $valid = $false
        }
        $proposed = (Get-DmWorkflowField $Request 'proposedContent').value
        if ($fieldSpec.proposal -ceq 'preparation') {
            if (-not (Test-DmWorkflowPreparationContent $proposed "$Operation proposedContent" $Errors)) { $valid = $false }
        }
        elseif (-not (Test-DmWorkflowProposal -Value $proposed -Operation $Operation -Request $Request -Errors $Errors)) { $valid = $false }
    }
    if ($Action -ceq 'apply' -and $fieldSpec.proposal) {
        $previewId = (Get-DmWorkflowField $Request 'previewId').value
        $approvedField = Get-DmWorkflowField $Request 'approvedPreviewId'
        $approvalField = Get-DmWorkflowField $Request 'approvalEvidence'
        $declinedField = Get-DmWorkflowField $Request 'declinedReviewId'
        $approvedId = $approvedField.value
        $approval = $approvalField.value
        $declinedId = $declinedField.value
        if ($previewId -isnot [string] -or $previewId -cnotmatch $script:DmWorkflowHashPattern) {
            Add-DmWorkflowValidationError $Errors "$Operation previewId must be a sha256 identifier."
            $valid = $false
        }
        if ($approvedField.present) {
            if ($approvedId -isnot [string] -or $approvedId -cne $previewId -or
                -not (Test-DmWorkflowExactRecord $approval @('actor', 'approvedAt') @('actor', 'approvedAt') "$Operation approvalEvidence" $Errors)) {
                Add-DmWorkflowValidationError $Errors "$Operation approval must match its exact preview."
                $valid = $false
            }
            else {
                $actor = (Get-DmWorkflowField $approval 'actor').value
                $approvedAt = (Get-DmWorkflowField $approval 'approvedAt').value
                $parsed = [datetimeoffset]::MinValue
                if (-not (Test-DmWorkflowIdentity $actor "$Operation approval actor" $Errors) -or
                    $approvedAt -isnot [string] -or
                    $approvedAt -cnotmatch '\A\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?Z\z' -or
                    -not [datetimeoffset]::TryParse($approvedAt, [Globalization.CultureInfo]::InvariantCulture,
                        [Globalization.DateTimeStyles]::AssumeUniversal, [ref]$parsed)) {
                    Add-DmWorkflowValidationError $Errors "$Operation approvalEvidence must identify a DM and a UTC approval time."
                    $valid = $false
                }
            }
        }
        elseif ($approvalField.present) {
            Add-DmWorkflowValidationError $Errors "$Operation approvalEvidence requires approvedPreviewId."
            $valid = $false
        }
        if ($declinedField.present) {
            if ($declinedId -isnot [string] -or $declinedId -cne $previewId -or $approvedField.present -or $approvalField.present) {
                Add-DmWorkflowValidationError $Errors "$Operation declinedReviewId must be the sole review decision for previewId."
                $valid = $false
            }
        }
        if ($Operation -cne 'session.prepare' -and -not $approvedField.present -and -not $declinedField.present) {
            Add-DmWorkflowValidationError $Errors "$Operation requires explicit approval or an exact declinedReviewId."
            $valid = $false
        }
        if ($approvedField.present -and $declinedField.present) {
            Add-DmWorkflowValidationError $Errors "$Operation approval and declinedReviewId are mutually exclusive."
            $valid = $false
        }
    }
    $valid
}

function Test-DmWorkflowRequest {
    <#
    .SYNOPSIS
    Validates a closed aggregate workflow request.
    .PARAMETER Owner
    Entry-point owner for the aggregate.
    .PARAMETER Action
    Requested workflow stage.
    .PARAMETER Request
    Complete aggregate request to validate.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][ValidateSet('session-preparation', 'session-recap', 'knowledge-lore-evolution')][string]$Owner,
        [Parameter(Mandatory)][ValidateSet('prepare', 'preview', 'apply')][string]$Action,
        [Parameter(Mandatory)][AllowNull()][AllowEmptyString()]$Request
    )
    $Action = $Action.ToLowerInvariant()
    $errors = [System.Collections.Generic.List[string]]::new()
    $finish = {
        param([bool]$Valid)
        [pscustomobject][ordered]@{
            isValid = $Valid
            code = $(if ($Valid) { $null } else { 'INVALID_REQUEST' })
            errors = [string[]]$errors.ToArray()
            request = $(if ($Valid) { $Request } else { $null })
        }
    }
    if (-not (Test-DmWorkflowExactRecord -Value $Request `
            -Allowed @('workflowRequestId', 'vaultRoot', 'callerPreflight', 'campaignGroup', 'deliverables') `
            -Required @('workflowRequestId', 'vaultRoot', 'callerPreflight', 'campaignGroup', 'deliverables') `
            -Label 'WorkflowRequest' -Errors $errors)) {
        return (& $finish $false)
    }
    $requestId = (Get-DmWorkflowField $Request 'workflowRequestId').value
    if (-not (Test-DmWorkflowIdentity $requestId 'workflowRequestId' $errors)) { }
    $vaultRoot = (Get-DmWorkflowField $Request 'vaultRoot').value
    if ($vaultRoot -isnot [string] -or -not [System.IO.Path]::IsPathFullyQualified($vaultRoot)) {
        Add-DmWorkflowValidationError $errors 'vaultRoot must be an explicit absolute path.'
    }
    $preflight = (Get-DmWorkflowField $Request 'callerPreflight').value
    if (Test-DmWorkflowExactRecord $preflight @('vaultRoot', 'dependenciesReady', 'vaultAuthorized') `
            @('vaultRoot', 'dependenciesReady', 'vaultAuthorized') 'callerPreflight' $errors) {
        $preflightRoot = (Get-DmWorkflowField $preflight 'vaultRoot').value
        if ($preflightRoot -isnot [string] -or -not [System.IO.Path]::IsPathFullyQualified($preflightRoot) -or
            (Get-DmWorkflowField $preflight 'dependenciesReady').value -isnot [bool] -or
            (Get-DmWorkflowField $preflight 'vaultAuthorized').value -isnot [bool]) {
            Add-DmWorkflowValidationError $errors 'callerPreflight must contain an absolute vaultRoot and Boolean confirmations.'
        }
        elseif ($vaultRoot -is [string]) {
            $comparison = if ($IsWindows) { [System.StringComparison]::OrdinalIgnoreCase } else { [System.StringComparison]::Ordinal }
            try {
                $requestCanonical = [System.IO.Path]::GetFullPath($vaultRoot).TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
                $preflightCanonical = [System.IO.Path]::GetFullPath($preflightRoot).TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
                if (-not [string]::Equals($requestCanonical, $preflightCanonical, $comparison)) {
                    Add-DmWorkflowValidationError $errors 'callerPreflight.vaultRoot must match vaultRoot exactly.'
                }
            }
            catch {
                Add-DmWorkflowValidationError $errors 'vaultRoot and callerPreflight.vaultRoot must be valid absolute paths.'
            }
        }
    }
    $campaignGroup = (Get-DmWorkflowField $Request 'campaignGroup').value
    if (Test-DmWorkflowExactRecord $campaignGroup @('campaign', 'group') @('campaign', 'group') 'campaignGroup' $errors) {
        foreach ($field in @('campaign', 'group')) {
            if (-not (Test-DmWorkflowIdentity (Get-DmWorkflowField $campaignGroup $field).value "campaignGroup.$field" $errors)) { }
        }
    }
    $deliverables = (Get-DmWorkflowField $Request 'deliverables').value
    if (-not (Test-DmWorkflowArray $deliverables) -or $deliverables.Count -eq 0) {
        Add-DmWorkflowValidationError $errors 'deliverables must be a non-empty ordered array.'
        return (& $finish $false)
    }

    $ids = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    $operationNames = [System.Collections.Generic.List[string]]::new()
    $dependencyMap = [System.Collections.Generic.Dictionary[string, string[]]]::new([System.StringComparer]::Ordinal)
    foreach ($deliverable in $deliverables) {
        if (-not (Test-DmWorkflowExactRecord $deliverable `
                @('deliverableId', 'kind', 'dependencies', 'requiresCampaignWrite', 'operation', 'request') `
                @('deliverableId', 'kind', 'dependencies', 'requiresCampaignWrite', 'operation', 'request') `
                'deliverable' $errors)) { continue }
        $id = (Get-DmWorkflowField $deliverable 'deliverableId').value
        $kind = (Get-DmWorkflowField $deliverable 'kind').value
        $operation = (Get-DmWorkflowField $deliverable 'operation').value
        $dependencies = (Get-DmWorkflowField $deliverable 'dependencies').value
        $writes = (Get-DmWorkflowField $deliverable 'requiresCampaignWrite').value
        if (-not (Test-DmWorkflowIdentity $id 'deliverableId' $errors)) { continue }
        if (-not $ids.Add($id)) { Add-DmWorkflowValidationError $errors 'deliverableId values must be unique.' }
        if ($operation -isnot [string] -or $operation -cnotin $script:DmWorkflowOperationIds) {
            Add-DmWorkflowValidationError $errors 'deliverable operation is not registered.'
            continue
        }
        $operationNames.Add($operation)
        if (-not (Test-DmWorkflowArray $dependencies)) {
            Add-DmWorkflowValidationError $errors 'deliverable dependencies must be an ordered array.'
            $dependencies = @()
        }
        $dependencySeen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
        foreach ($dependency in $dependencies) {
            if (-not (Test-DmWorkflowIdentity $dependency 'dependencyId' $errors) -or
                [string]$dependency -ceq $id -or -not $dependencySeen.Add([string]$dependency)) {
                Add-DmWorkflowValidationError $errors 'deliverable dependency references must be unique and cannot reference itself.'
            }
        }
        $dependencyMap[$id] = [string[]]@($dependencies)
        if ($writes -isnot [bool]) { Add-DmWorkflowValidationError $errors 'requiresCampaignWrite must be Boolean.' }
        $expectedKind = switch -CaseSensitive ($operation) {
            'session.prepare' { 'preparation' }
            'session.recap' { 'session-record-change' }
            'knowledge.judgment' { 'knowledge-judgment' }
            'lore.evolution' { 'lore-evolution' }
            'player.delivery' { $kind }
        }
        if ($operation -ceq 'player.delivery') {
            if ($kind -cnotin $script:DmWorkflowPlayerKinds -or $writes -cne $false) {
                Add-DmWorkflowValidationError $errors 'player.delivery requires kind handout/read-aloud and requiresCampaignWrite false.'
            }
        }
        elseif ($operation -ceq 'session.prepare') {
            $preparationRequest = (Get-DmWorkflowField $deliverable 'request').value
            $preparationTargets = (Get-DmWorkflowField $preparationRequest 'targets').value
            $expectedWrite = (Test-DmWorkflowArray $preparationTargets) -and $preparationTargets.Count -gt 0
            if ($kind -cne $expectedKind -or $writes -isnot [bool] -or $writes -ne $expectedWrite) {
                Add-DmWorkflowValidationError $errors 'session.prepare requires kind preparation and a write flag matching its explicit target.'
            }
        }
        elseif ($kind -cne $expectedKind -or $writes -cne $true) {
            Add-DmWorkflowValidationError $errors "$operation requires its fixed kind and requiresCampaignWrite true."
        }
        if (-not (Test-DmWorkflowStageFields -Request (Get-DmWorkflowField $deliverable 'request').value `
                -Operation $operation -Action $Action -Errors $errors)) { }
    }

    switch ($Owner) {
        'session-preparation' {
            if (@($operationNames | Where-Object { $_ -ceq 'session.prepare' }).Count -ne 1 -or
                @($operationNames | Where-Object { $_ -cnotin @('session.prepare', 'player.delivery') }).Count -gt 0) {
                Add-DmWorkflowValidationError $errors 'session-preparation requires one session.prepare and only independent player.delivery deliverables.'
            }
        }
        'session-recap' {
            if (@($operationNames | Where-Object { $_ -ceq 'session.recap' }).Count -ne 1 -or
                @($operationNames | Where-Object { $_ -cnotin @('session.recap', 'lore.evolution', 'knowledge.judgment', 'player.delivery') }).Count -gt 0) {
                Add-DmWorkflowValidationError $errors 'session-recap requires one session.recap and only independent lore, knowledge, or player.delivery deliverables.'
            }
        }
        'knowledge-lore-evolution' {
            if (@($operationNames | Where-Object { $_ -cin @('knowledge.judgment', 'lore.evolution') }).Count -eq 0 -or
                @($operationNames | Where-Object { $_ -cnotin @('knowledge.judgment', 'lore.evolution', 'player.delivery') }).Count -gt 0) {
                Add-DmWorkflowValidationError $errors 'knowledge-lore-evolution requires at least one knowledge or lore operation and no preparation or recap deliverables.'
            }
        }
    }

    foreach ($id in $dependencyMap.Keys) {
        foreach ($dependency in $dependencyMap[$id]) {
            if (-not $ids.Contains($dependency)) { Add-DmWorkflowValidationError $errors 'deliverable dependency references an unknown deliverableId.' }
        }
    }
    $dependents = [System.Collections.Generic.Dictionary[string, System.Collections.Generic.List[string]]]::new([System.StringComparer]::Ordinal)
    $remainingDependencies = [System.Collections.Generic.Dictionary[string, int]]::new([System.StringComparer]::Ordinal)
    foreach ($id in $dependencyMap.Keys) {
        $dependents[$id] = [System.Collections.Generic.List[string]]::new()
        $remainingDependencies[$id] = 0
    }
    foreach ($id in $dependencyMap.Keys) {
        foreach ($dependency in $dependencyMap[$id]) {
            if ($dependencyMap.ContainsKey($dependency)) {
                $remainingDependencies[$id]++
                $dependents[$dependency].Add($id)
            }
        }
    }
    $ready = [System.Collections.Generic.Queue[string]]::new()
    foreach ($id in $remainingDependencies.Keys) {
        if ($remainingDependencies[$id] -eq 0) { $ready.Enqueue($id) }
    }
    $processed = 0
    while ($ready.Count -gt 0) {
        $id = $ready.Dequeue()
        $processed++
        foreach ($dependent in $dependents[$id]) {
            $remainingDependencies[$dependent]--
            if ($remainingDependencies[$dependent] -eq 0) { $ready.Enqueue($dependent) }
        }
    }
    if ($processed -lt $dependencyMap.Count) {
        Add-DmWorkflowValidationError $errors 'deliverable dependency references must be acyclic.'
    }
    & $finish ($errors.Count -eq 0)
}

function Test-DmWorkflowResult {
    <#
    .SYNOPSIS
    Validates the outer shape of an aggregate workflow result.
    .PARAMETER WorkflowResult
    Result record to validate.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][AllowNull()]$WorkflowResult)
    $errors = [System.Collections.Generic.List[string]]::new()
    $valid = Test-DmWorkflowExactRecord -Value $WorkflowResult `
        -Allowed @('workflowRequestId', 'stage', 'overallStatus', 'deliverables', 'operationResults', 'blockedItems', 'conflicts') `
        -Required @('workflowRequestId', 'stage', 'overallStatus', 'deliverables', 'operationResults', 'blockedItems', 'conflicts') `
        -Label 'WorkflowResult' -Errors $errors
    if (-not $valid) { return [pscustomobject]@{ isValid = $false; errors = $errors.ToArray() } }
    $status = (Get-DmWorkflowField $WorkflowResult 'overallStatus').value
    $stage = (Get-DmWorkflowField $WorkflowResult 'stage').value
    foreach ($field in @('workflowRequestId')) {
        if (-not (Test-DmWorkflowIdentity (Get-DmWorkflowField $WorkflowResult $field).value $field $errors)) { $valid = $false }
    }
    if ($status -cnotin $script:DmWorkflowAggregateStatuses -or $stage -cnotin @('prepare', 'preview', 'apply')) {
        Add-DmWorkflowValidationError $errors 'WorkflowResult contains an unknown stage or aggregate status.'
        $valid = $false
    }
    foreach ($field in @('deliverables', 'operationResults', 'blockedItems', 'conflicts')) {
        if (-not (Test-DmWorkflowArray (Get-DmWorkflowField $WorkflowResult $field).value)) {
            Add-DmWorkflowValidationError $errors "WorkflowResult.$field must be an ordered array."
            $valid = $false
        }
    }
    [pscustomobject][ordered]@{ isValid = ($valid -and $errors.Count -eq 0); errors = [string[]]$errors.ToArray() }
}

function New-DmWorkflowResult {
    <#
    .SYNOPSIS
    Creates a closed aggregate workflow result envelope.
    .PARAMETER WorkflowRequestId
    Stable aggregate request identity.
    .PARAMETER Stage
    Completed workflow stage.
    .PARAMETER OverallStatus
    Aggregate completion status.
    .PARAMETER Deliverables
    Ordered deliverable results.
    .PARAMETER OperationResults
    Ordered independent runtime operation results.
    .PARAMETER BlockedItems
    Ordered blocking diagnostics.
    .PARAMETER Conflicts
    Ordered conflict diagnostics.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$WorkflowRequestId,
        [Parameter(Mandatory)][ValidateSet('prepare', 'preview', 'apply')][string]$Stage,
        [Parameter(Mandatory)][ValidateSet('complete', 'partially completed', 'blocked')][string]$OverallStatus,
        [AllowEmptyCollection()][object[]]$Deliverables = @(),
        [AllowEmptyCollection()][object[]]$OperationResults = @(),
        [AllowEmptyCollection()][object[]]$BlockedItems = @(),
        [AllowEmptyCollection()][object[]]$Conflicts = @()
    )
    $result = [pscustomobject][ordered]@{
        workflowRequestId = $WorkflowRequestId
        stage = $Stage
        overallStatus = $OverallStatus
        deliverables = [object[]]$Deliverables
        operationResults = [object[]]$OperationResults
        blockedItems = [object[]]$BlockedItems
        conflicts = [object[]]$Conflicts
    }
    $check = Test-DmWorkflowResult -WorkflowResult $result
    if (-not $check.isValid) {
        throw [System.InvalidOperationException]::new('Invalid workflow result envelope: ' + ($check.errors -join '; '))
    }
    [pscustomobject][ordered]@{ workflowResult = $result }
}

$script:DmSessionWorkflowBuilder = {
    param($CurrentText, $Arguments, $TargetPath)
    $null = $CurrentText
    if ($Arguments.Contains('targetContent') -and $Arguments['targetContent'].Contains([string]$TargetPath)) {
        return [string]$Arguments['targetContent'][[string]$TargetPath]
    }
    [string]$Arguments['content']
}

if ($null -eq (Get-DmOperation -Name 'session.prepare')) {
    $null = Register-DmOperation -Name 'session.prepare' -Modes @('preview', 'apply') -FactChanging $false `
        -AllowedArguments ([ordered]@{
            content = @{ type = 'string'; required = $true; allowEmpty = $true }
            targetContent = @{ type = 'stringMap'; required = $false; allowEmpty = $true }
        }) `
        -Builder $script:DmSessionWorkflowBuilder -ChangeKind edit -MinTargets 0 -MaxTargets 1 `
        -RequiresCampaignGroup -Description 'Prepares tentative session material without establishing campaign facts.'
}
if ($null -eq (Get-DmOperation -Name 'session.recap')) {
    $null = Register-DmOperation -Name 'session.recap' -Modes @('preview', 'apply') -FactChanging $true `
        -AllowedArguments ([ordered]@{
            content = @{ type = 'string'; required = $true; allowEmpty = $false }
            targetContent = @{ type = 'stringMap'; required = $false; allowEmpty = $true }
        }) `
        -Builder $script:DmSessionWorkflowBuilder -ChangeKind edit -MinTargets 1 -MaxTargets 1 `
        -RequiresCampaignGroup -Description 'Records confirmed actual play as a separately approved session recap.'
}
if ($null -eq (Get-DmOperation -Name 'knowledge.judgment')) {
    $null = Register-DmOperation -Name 'knowledge.judgment' -Modes @('preview', 'apply') -FactChanging $true `
        -AllowedArguments ([ordered]@{
            content = @{ type = 'string'; required = $true; allowEmpty = $false }
            targetContent = @{ type = 'stringMap'; required = $false; allowEmpty = $true }
        }) `
        -Builder $script:DmSessionWorkflowBuilder -ChangeKind edit -MinTargets 1 -MaxTargets 64 `
        -RequiresCampaignGroup -Description 'Applies an explicit, separately approved DM knowledge judgment.'
}
if ($null -eq (Get-DmOperation -Name 'lore.evolution')) {
    $null = Register-DmOperation -Name 'lore.evolution' -Modes @('preview', 'apply') -FactChanging $true `
        -AllowedArguments ([ordered]@{
            content = @{ type = 'string'; required = $true; allowEmpty = $false }
            targetContent = @{ type = 'stringMap'; required = $false; allowEmpty = $true }
        }) `
        -Builder $script:DmSessionWorkflowBuilder -ChangeKind edit -MinTargets 1 -MaxTargets 1 `
        -RequiresCampaignGroup -Description 'Records established lore evolution while preserving prior context.'
}
if ($null -eq (Get-DmOperation -Name 'player.delivery')) {
    $null = Register-DmOperation -Name 'player.delivery' -Modes @('inspect') -FactChanging $false `
        -AllowedArguments @{} -ChangeKind read -MinTargets 0 -MaxTargets 0 `
        -RequiresCampaignGroup -Description 'Evaluates a bounded, read-only player-facing deliverable.'
}

Export-ModuleMember -Function Test-DmWorkflowRequest, Test-DmWorkflowResult, New-DmWorkflowResult
