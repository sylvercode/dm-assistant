Set-StrictMode -Version Latest

$script:DmPlayerSafetyKinds = @('handout', 'read-aloud')
$script:DmPlayerKnowledgeStatuses = @('known', 'rumor', 'mistaken-belief')
$script:DmPlayerSafetyDecisions = @('retain', 'exclude', 'block')

function Get-DmPlayerSafetyFieldNames {
    <#
    .SYNOPSIS
    Lists exact field names from a player-safety record.
    .PARAMETER Value
    Record whose field names are inspected.
    #>
    param([AllowNull()]$Value)
    if ($Value -is [System.Collections.IDictionary]) { return @($Value.Keys) }
    if ($Value -is [System.Management.Automation.PSCustomObject]) { return @($Value.PSObject.Properties.Name) }
    @()
}

function Get-DmPlayerSafetyField {
    <#
    .SYNOPSIS
    Reads an exact field from a player-safety record.
    .PARAMETER Value
    Record containing the field.
    .PARAMETER Name
    Exact case-sensitive field name.
    #>
    param([AllowNull()]$Value, [Parameter(Mandatory)][string]$Name)
    if ($Value -is [System.Collections.IDictionary]) {
        foreach ($key in $Value.Keys) {
            if ($key -is [string] -and [string]::Equals($key, $Name, [System.StringComparison]::Ordinal)) {
                return [pscustomobject]@{ present = $true; value = $Value[$key] }
            }
        }
    }
    elseif ($Value -is [System.Management.Automation.PSCustomObject]) {
        foreach ($property in $Value.PSObject.Properties) {
            if ([string]::Equals($property.Name, $Name, [System.StringComparison]::Ordinal)) {
                return [pscustomobject]@{ present = $true; value = $property.Value }
            }
        }
    }
    [pscustomobject]@{ present = $false; value = $null }
}

function Test-DmPlayerSafetyRecord {
    <#
    .SYNOPSIS
    Validates exact player-safety record fields.
    .PARAMETER Value
    Record to validate.
    .PARAMETER Required
    Exact required field names.
    .PARAMETER Label
    Diagnostic label for the record.
    .PARAMETER Errors
    Ordered collection receiving diagnostics.
    #>
    param(
        [AllowNull()]$Value,
        [Parameter(Mandatory)][string[]]$Required,
        [Parameter(Mandatory)][string]$Label,
        [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors
    )
    $names = @(Get-DmPlayerSafetyFieldNames $Value)
    if ($Value -isnot [System.Collections.IDictionary] -and $Value -isnot [System.Management.Automation.PSCustomObject]) {
        $Errors.Add("$Label must be an object.")
        return $false
    }
    $valid = $true
    foreach ($name in $names) {
        if ($name -isnot [string] -or $name -cnotin $Required) {
            $Errors.Add("$Label contains an unsupported field.")
            $valid = $false
        }
    }
    foreach ($name in $Required) {
        if (-not (Get-DmPlayerSafetyField $Value $name).present) {
            $Errors.Add("$Label is missing a required field.")
            $valid = $false
        }
    }
    $valid
}

function Test-DmPlayerSafetyIdentity {
    <#
    .SYNOPSIS
    Tests a non-empty player-safety identity.
    .PARAMETER Value
    Identity value to validate.
    #>
    param([AllowNull()]$Value)
    $Value -is [string] -and
    -not [string]::IsNullOrWhiteSpace($Value) -and
    $Value -notmatch '[\x00-\x1f\x7f]'
}

function Test-DmPlayerSafetyPath {
    <#
    .SYNOPSIS
    Tests an explicit vault-relative source path.
    .PARAMETER Value
    Path value to validate.
    #>
    param([AllowNull()]$Value)
    if ($Value -isnot [string] -or [string]::IsNullOrWhiteSpace($Value) -or
        $Value.StartsWith('/') -or $Value.Contains('\') -or
        $Value -match '^[A-Za-z]:' -or $Value -match '^[A-Za-z][A-Za-z0-9+.-]*:' -or
        $Value -match '[\x00-\x1f\x7f*?\[\]]') {
        return $false
    }
    foreach ($component in $Value.Split('/')) {
        if ([string]::IsNullOrEmpty($component) -or $component -ceq '.' -or $component -ceq '..') {
            return $false
        }
    }
    return $true
}

function Test-DmPlayerSafetyVersionedSources {
    <#
    .SYNOPSIS
    Checks that versioned source records exactly match request source refs.
    .PARAMETER Request
    Closed player-delivery request.
    .PARAMETER VersionedSourceRefs
    Ordered versioned source records.
    #>
    param(
        [Parameter(Mandatory)]$Request,
        [AllowNull()][AllowEmptyCollection()][object[]]$VersionedSourceRefs
    )
    $requestRefs = (Get-DmPlayerSafetyField $Request 'sourceRefs').value
    if ($VersionedSourceRefs -isnot [array] -or $VersionedSourceRefs.Count -ne $requestRefs.Count) {
        return $false
    }
    for ($index = 0; $index -lt $requestRefs.Count; $index++) {
        $source = $VersionedSourceRefs[$index]
        $errors = [System.Collections.Generic.List[string]]::new()
        if (-not (Test-DmPlayerSafetyRecord $source @('identity', 'path', 'version') 'versioned sourceRef' $errors)) {
            return $false
        }
        $requested = $requestRefs[$index]
        $identity = (Get-DmPlayerSafetyField $source 'identity').value
        $path = (Get-DmPlayerSafetyField $source 'path').value
        $version = (Get-DmPlayerSafetyField $source 'version').value
        if (-not [string]::Equals($identity, (Get-DmPlayerSafetyField $requested 'identity').value, [System.StringComparison]::Ordinal) -or
            -not [string]::Equals($path, (Get-DmPlayerSafetyField $requested 'path').value, [System.StringComparison]::Ordinal) -or
            $version -isnot [string] -or $version -cnotmatch '\Asha256:[0-9a-f]{64}\z') {
            return $false
        }
    }
    return $true
}

function Test-DmPlayerDeliveryRequest {
    <#
    .SYNOPSIS
    Validates the closed, read-only player.delivery request payload.
    .PARAMETER Request
    Request object containing audience, intendedBoundary, sourceRefs, and
    optional knowledgeBasis. Paths must be explicitly supplied vault-relative
    paths; this function never derives or resolves campaign paths.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][AllowNull()]$Request)

    $errors = [System.Collections.Generic.List[string]]::new()
    $required = @('audience', 'intendedBoundary', 'sourceRefs')
    $allowed = @('audience', 'intendedBoundary', 'sourceRefs', 'knowledgeBasis')
    $fields = @(Get-DmPlayerSafetyFieldNames $Request)
    $valid = $Request -is [System.Collections.IDictionary] -or $Request -is [System.Management.Automation.PSCustomObject]
    if (-not $valid) {
        $errors.Add('request must be an object.')
    }
    else {
        foreach ($field in $fields) {
            if ($field -isnot [string] -or $field -cnotin $allowed) {
                $errors.Add('request contains an unsupported field.')
                $valid = $false
            }
        }
        foreach ($field in $required) {
            if (-not (Get-DmPlayerSafetyField $Request $field).present) {
                $errors.Add('request is missing a required field.')
                $valid = $false
            }
        }
    }
    if (-not $valid) {
        return [pscustomobject][ordered]@{ isValid = $false; errors = [string[]]$errors.ToArray() }
    }

    foreach ($field in @('audience', 'intendedBoundary')) {
        $value = (Get-DmPlayerSafetyField $Request $field).value
        if (-not (Test-DmPlayerSafetyIdentity $value)) {
            $errors.Add("$field must be an explicit non-empty identity without control characters.")
        }
    }

    $sourceRefs = (Get-DmPlayerSafetyField $Request 'sourceRefs').value
    if ($sourceRefs -isnot [array] -or $sourceRefs.Count -eq 0) {
        $errors.Add('sourceRefs must be a non-empty ordered array.')
    }
    else {
        $identities = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
        foreach ($sourceRef in $sourceRefs) {
            if (-not (Test-DmPlayerSafetyRecord $sourceRef @('identity', 'path') 'sourceRef' $errors)) { continue }
            $identity = (Get-DmPlayerSafetyField $sourceRef 'identity').value
            $path = (Get-DmPlayerSafetyField $sourceRef 'path').value
            if (-not (Test-DmPlayerSafetyIdentity $identity) -or -not $identities.Add([string]$identity)) {
                $errors.Add('sourceRef identities must be unique explicit identities.')
            }
            if (-not (Test-DmPlayerSafetyPath $path)) {
                $errors.Add('sourceRef path must be an explicit vault-relative path.')
            }
        }
    }

    $knowledgeField = Get-DmPlayerSafetyField $Request 'knowledgeBasis'
    if ($knowledgeField.present) {
        $basis = $knowledgeField.value
        if ($basis -isnot [array] -or $basis.Count -eq 0) {
            $errors.Add('knowledgeBasis must be a non-empty ordered array when provided.')
        }
        else {
            foreach ($entry in $basis) {
                if (-not (Test-DmPlayerSafetyRecord $entry @('subjectId', 'contentIdentity', 'status') 'knowledgeBasis entry' $errors)) { continue }
                $subject = (Get-DmPlayerSafetyField $entry 'subjectId').value
                $contentIdentity = (Get-DmPlayerSafetyField $entry 'contentIdentity').value
                $status = (Get-DmPlayerSafetyField $entry 'status').value
                if (-not (Test-DmPlayerSafetyIdentity $subject) -or
                    -not (Test-DmPlayerSafetyIdentity $contentIdentity) -or
                    $status -isnot [string] -or $status -cnotin $script:DmPlayerKnowledgeStatuses) {
                    $errors.Add('knowledgeBasis contains an invalid subject, content identity, or status.')
                }
            }
        }
    }
    [pscustomobject][ordered]@{ isValid = ($errors.Count -eq 0); errors = [string[]]$errors.ToArray() }
}

function Get-DmPlayerSafetyDecision {
    <#
    .SYNOPSIS
    Makes a deterministic final-byte safety decision for a complete candidate.
    .DESCRIPTION
    CandidateSegments must partition FinalBytes exactly, in order. Each segment
    records one or more classifier decisions plus explicit boundary, audience,
    knowledge, and safe-exclusion assertions. Any unprovable classification
    blocks the entire delivery; blocked candidates never return candidate
    fragments. CandidateComplete distinguishes an unevaluable draft from a
    complete candidate that failed safety.
    .PARAMETER Request
    Closed player.delivery request payload.
    .PARAMETER Kind
    Exact handout or read-aloud delivery kind.
    .PARAMETER FinalBytes
    Complete candidate text exactly partitioned by CandidateSegments.
    .PARAMETER CandidateSegments
    Ordered exact records with content, decisions, withinBoundary,
    audienceAuthorized, knowledgeAuthorized, and exclusionSafe fields.
    .PARAMETER CandidateComplete
    True only when the complete candidate is available for evaluation.
    .PARAMETER VersionedSourceRefs
    Explicit ordered source records with matching identity/path and a
    sha256 version for each request source.
    .PARAMETER BoundaryComplete
    True only when retained segments comprise the complete intended boundary.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][AllowNull()]$Request,
        [Parameter(Mandatory)][AllowNull()][string]$Kind,
        [Parameter(Mandatory)][AllowNull()][Alias('FinalContent')]$FinalBytes,
        [Parameter(Mandatory)][AllowNull()][AllowEmptyCollection()][Alias('Segments')][object[]]$CandidateSegments,
        [Parameter(Mandatory)][AllowNull()][AllowEmptyCollection()][object[]]$VersionedSourceRefs,
        [Parameter(Mandatory)][AllowNull()]$CandidateComplete,
        [Parameter(Mandatory)][AllowNull()]$BoundaryComplete
    )

    $requestCheck = Test-DmPlayerDeliveryRequest -Request $Request
    if (-not $requestCheck.isValid -or $Kind -cnotin $script:DmPlayerSafetyKinds) {
        return [pscustomobject][ordered]@{
            status = 'blocked'
            safeContent = $null
            completionCode = 'INVALID_REQUEST'
        }
    }
    if (-not (Test-DmPlayerSafetyVersionedSources -Request $Request -VersionedSourceRefs $VersionedSourceRefs)) {
        return [pscustomobject][ordered]@{
            status = 'blocked'
            safeContent = $null
            completionCode = 'AMBIGUOUS_CONTEXT'
        }
    }

    if ($CandidateComplete -isnot [bool] -or -not $CandidateComplete -or
        $FinalBytes -isnot [string] -or [string]::IsNullOrEmpty($FinalBytes) -or
        $null -eq $CandidateSegments -or $CandidateSegments.Count -eq 0) {
        return [pscustomobject][ordered]@{
            status = 'blocked'
            audience = (Get-DmPlayerSafetyField $Request 'audience').value
            intendedBoundary = (Get-DmPlayerSafetyField $Request 'intendedBoundary').value
            sourceRefs = $VersionedSourceRefs
            safeContent = $null
            completionCode = 'AMBIGUOUS_CONTEXT'
        }
    }
    if ($BoundaryComplete -isnot [bool]) {
        return [pscustomobject][ordered]@{
            status = 'blocked'
            audience = (Get-DmPlayerSafetyField $Request 'audience').value
            intendedBoundary = (Get-DmPlayerSafetyField $Request 'intendedBoundary').value
            sourceRefs = $VersionedSourceRefs
            safeContent = $null
            completionCode = 'AMBIGUOUS_CONTEXT'
        }
    }

    $segmentsText = [System.Text.StringBuilder]::new()
    $segmentsValid = $true
    $normalizedSegments = [System.Collections.Generic.List[object]]::new()
    foreach ($segment in $CandidateSegments) {
        $segmentErrors = [System.Collections.Generic.List[string]]::new()
        $segmentFields = @('content', 'decisions', 'withinBoundary', 'audienceAuthorized', 'knowledgeAuthorized', 'exclusionSafe')
        if (-not (Test-DmPlayerSafetyRecord $segment $segmentFields 'candidate segment' $segmentErrors)) {
            $segmentsValid = $false
            continue
        }
        $content = (Get-DmPlayerSafetyField $segment 'content').value
        $decisions = (Get-DmPlayerSafetyField $segment 'decisions').value
        $withinBoundary = (Get-DmPlayerSafetyField $segment 'withinBoundary').value
        $audienceAuthorized = (Get-DmPlayerSafetyField $segment 'audienceAuthorized').value
        $knowledgeAuthorized = (Get-DmPlayerSafetyField $segment 'knowledgeAuthorized').value
        $exclusionSafe = (Get-DmPlayerSafetyField $segment 'exclusionSafe').value
        if ($content -isnot [string] -or [string]::IsNullOrEmpty($content) -or
            $decisions -isnot [array] -or $decisions.Count -eq 0 -or
            $withinBoundary -isnot [bool] -or $audienceAuthorized -isnot [bool] -or
            $knowledgeAuthorized -isnot [bool] -or $exclusionSafe -isnot [bool]) {
            $segmentsValid = $false
            continue
        }
        foreach ($decision in $decisions) {
            if ($decision -isnot [string] -or $decision -cnotin $script:DmPlayerSafetyDecisions) {
                $segmentsValid = $false
            }
        }
        [void]$segmentsText.Append($content)
        $normalizedSegments.Add([pscustomobject][ordered]@{
            content = $content
            decisions = [string[]]$decisions
            withinBoundary = $withinBoundary
            audienceAuthorized = $audienceAuthorized
            knowledgeAuthorized = $knowledgeAuthorized
            exclusionSafe = $exclusionSafe
        })
    }

    if (-not $segmentsValid -or -not [string]::Equals($segmentsText.ToString(), $FinalBytes, [System.StringComparison]::Ordinal)) {
        return [pscustomobject][ordered]@{
            status = 'blocked'
            audience = (Get-DmPlayerSafetyField $Request 'audience').value
            intendedBoundary = (Get-DmPlayerSafetyField $Request 'intendedBoundary').value
            sourceRefs = $VersionedSourceRefs
            safeContent = $null
            completionCode = 'AMBIGUOUS_CONTEXT'
        }
    }

    $retained = [System.Text.StringBuilder]::new()
    $evaluatedDecisions = [System.Collections.Generic.List[string]]::new()
    $blocked = -not $BoundaryComplete
    foreach ($segment in $normalizedSegments) {
        $decision = if ($segment.decisions -ccontains 'block') { 'block' }
        elseif ($segment.decisions -ccontains 'exclude') { 'exclude' }
        else { 'retain' }

        if ($decision -ceq 'retain' -and
            (-not $segment.withinBoundary -or -not $segment.audienceAuthorized -or -not $segment.knowledgeAuthorized)) {
            $decision = 'block'
        }
        elseif ($decision -ceq 'exclude' -and
            ($segment.withinBoundary -or -not $segment.exclusionSafe)) {
            $decision = 'block'
        }

        $evaluatedDecisions.Add($decision)
        if ($decision -ceq 'block') {
            $blocked = $true
        }
        elseif ($decision -ceq 'retain') {
            [void]$retained.Append($segment.content)
        }
    }

    $safeContent = $retained.ToString()
    if ([string]::IsNullOrEmpty($safeContent)) { $blocked = $true }

    $knowledge = Get-DmPlayerSafetyField $Request 'knowledgeBasis'
    $hashPayload = [ordered]@{
        kind = $Kind
        audience = (Get-DmPlayerSafetyField $Request 'audience').value
        intendedBoundary = (Get-DmPlayerSafetyField $Request 'intendedBoundary').value
        sourceRefs = $VersionedSourceRefs
        finalBytes = $FinalBytes
        boundaryComplete = $BoundaryComplete
        segments = [object[]]$normalizedSegments.ToArray()
        decisions = [string[]]$evaluatedDecisions.ToArray()
    }
    if ($knowledge.present) { $hashPayload.knowledgeBasis = $knowledge.value }

    try {
        $json = ConvertTo-Json -InputObject $hashPayload -Depth 30 -Compress -ErrorAction Stop
        $utf8 = [System.Text.UTF8Encoding]::new($false, $true)
        $digest = [System.Security.Cryptography.SHA256]::HashData($utf8.GetBytes($json))
        $safetyVersion = 'sha256:' + [System.Convert]::ToHexString($digest).ToLowerInvariant()
    }
    catch {
        return [pscustomobject][ordered]@{
            status = 'blocked'
            audience = $hashPayload.audience
            intendedBoundary = $hashPayload.intendedBoundary
            sourceRefs = $hashPayload.sourceRefs
            safeContent = $null
            completionCode = 'AMBIGUOUS_CONTEXT'
        }
    }

    $result = [ordered]@{
        status = if ($blocked) { 'blocked' } else { 'available' }
        audience = $hashPayload.audience
        intendedBoundary = $hashPayload.intendedBoundary
        sourceRefs = $hashPayload.sourceRefs
    }
    if ($knowledge.present) { $result.knowledgeBasis = $knowledge.value }
    $result.safeContent = if ($blocked) { $null } else { $safeContent }
    $result.safetyVersion = $safetyVersion
    $result.playerSafety = [ordered]@{
        kind = $Kind
        sourceBoundary = $hashPayload.intendedBoundary
        checkedVersion = $safetyVersion
        passed = (-not $blocked)
    }
    $result.completionCode = if ($blocked) { 'AMBIGUOUS_CONTEXT' } else { 'OK' }
    [pscustomobject]$result
}

Export-ModuleMember -Function Test-DmPlayerDeliveryRequest, Get-DmPlayerSafetyDecision
