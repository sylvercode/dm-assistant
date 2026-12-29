[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$FixtureRoot
)

$ErrorActionPreference = 'Stop'
$fixtureRoot = [System.IO.Path]::GetFullPath($FixtureRoot)
$pluginDirectory = Join-Path $fixtureRoot 'plugin'
$publishedDll = Join-Path $pluginDirectory 'published/QualificationServer.dll'
$selectedRoot = Join-Path $fixtureRoot 'selected-vault'
$siblingRoot = Join-Path $fixtureRoot 'sibling-vault'
$mcpManifest = Get-Content -LiteralPath (Join-Path $pluginDirectory 'mcp.json') -Raw | ConvertFrom-Json
$server = $mcpManifest.mcpServers.'dmassist-mcp-qualification'

if (-not (Test-Path -LiteralPath $publishedDll -PathType Leaf)) {
    throw "Published server DLL was not found: $publishedDll"
}

if ($server.type -cne 'stdio' -or $server.command -cne 'dotnet') {
    throw 'The fixture MCP manifest must specify the bare dotnet command with stdio transport.'
}
$expectedArguments = @($publishedDll, '--selected-root', $selectedRoot, '--sibling-root', $siblingRoot)
if ($server.args.Count -ne $expectedArguments.Count) {
    throw 'The fixture MCP manifest has an unexpected number of server arguments.'
}
for ($index = 0; $index -lt $expectedArguments.Count; $index++) {
    if ($server.args[$index] -cne $expectedArguments[$index]) {
        throw "The fixture MCP manifest has an unexpected server argument at index $index."
    }
}

$startInfo = [System.Diagnostics.ProcessStartInfo]::new()
$startInfo.FileName = $server.command
foreach ($argument in $server.args) {
    $startInfo.ArgumentList.Add([string]$argument)
}
$startInfo.RedirectStandardInput = $true
$startInfo.RedirectStandardOutput = $true
$startInfo.RedirectStandardError = $true
$startInfo.UseShellExecute = $false

$process = [System.Diagnostics.Process]::Start($startInfo)
if ($null -eq $process) {
    throw 'Failed to start the qualification server.'
}

function Send-McpRequest {
    param(
        [Parameter(Mandatory)]
        [int]$Id,
        [Parameter(Mandatory)]
        [string]$Method,
        [Parameter()]
        [hashtable]$Params = @{}
    )

    $request = [ordered]@{
        jsonrpc = '2.0'
        id = $Id
        method = $Method
        params = $Params
    }
    $process.StandardInput.WriteLine(($request | ConvertTo-Json -Compress -Depth 8))
    $process.StandardInput.Flush()

    while (-not $process.StandardOutput.EndOfStream) {
        $line = $process.StandardOutput.ReadLine()
        if ([string]::IsNullOrWhiteSpace($line)) {
            continue
        }
        $response = $line | ConvertFrom-Json
        if ($null -ne $response.id -and [int]$response.id -eq $Id) {
            return $response
        }
    }

    throw "No MCP response for request id $Id."
}

function Get-RootFingerprint {
    param([Parameter(Mandatory)][string]$Root)

    $entries = Get-ChildItem -LiteralPath $Root -File -Recurse | Sort-Object FullName
    $hashes = foreach ($entry in $entries) {
        $relative = [System.IO.Path]::GetRelativePath($Root, $entry.FullName).Replace('\', '/')
        $hash = (Get-FileHash -LiteralPath $entry.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
        "$relative=$hash"
    }
    return ($hashes -join '|')
}

function Assert-ToolOutcome {
    param(
        [Parameter(Mandatory)]$Response,
        [Parameter(Mandatory)][bool]$ExpectedError,
        [Parameter(Mandatory)][string]$ExpectedText,
        [Parameter(Mandatory)][string]$Case
    )

    $actualError = $Response.result.isError -eq $true
    if ($actualError -ne $ExpectedError) {
        throw "$Case returned isError=$actualError; expected $ExpectedError."
    }
    $actualText = (@($Response.result.content | ForEach-Object { $_.text }) -join "`n")
    if ($actualText -cne $ExpectedText) {
        throw "$Case returned unexpected tool content."
    }
}

try {
    $initialize = Send-McpRequest -Id 1 -Method 'initialize' -Params @{
        protocolVersion = '2025-11-25'
        capabilities = @{}
        clientInfo = @{ name = 'qualification-smoke'; version = '1.0.0' }
    }
    if ($null -ne $initialize.error) {
        throw "MCP initialization failed: $($initialize.error | ConvertTo-Json -Compress -Depth 8)"
    }
    if ($initialize.jsonrpc -cne '2.0' -or
        $initialize.result.protocolVersion -cne '2025-11-25' -or
        $null -eq $initialize.result.capabilities -or
        [string]::IsNullOrWhiteSpace($initialize.result.serverInfo.name) -or
        [string]::IsNullOrWhiteSpace($initialize.result.serverInfo.version)) {
        throw 'MCP initialization returned an invalid or unsupported result.'
    }
    $notification = [ordered]@{
        jsonrpc = '2.0'
        method = 'notifications/initialized'
    }
    $process.StandardInput.WriteLine(($notification | ConvertTo-Json -Compress -Depth 4))
    $process.StandardInput.Flush()

    $tools = Send-McpRequest -Id 2 -Method 'tools/list'
    if (-not (@($tools.result.tools | ForEach-Object { $_.name }) -ccontains 'read_probe')) {
        throw 'The server did not advertise read_probe.'
    }

    $beforeSelected = Get-RootFingerprint -Root $selectedRoot
    $beforeSibling = Get-RootFingerprint -Root $siblingRoot

    $positive = Send-McpRequest -Id 3 -Method 'tools/call' -Params @{
        name = 'read_probe'
        arguments = @{ selector = 'selected' }
    }

    $unknown = Send-McpRequest -Id 4 -Method 'tools/call' -Params @{
        name = 'read_probe'
        arguments = @{ selector = 'unknown' }
    }

    $markerPath = Join-Path $selectedRoot 'selected-marker.txt'
    $marker = [System.IO.File]::ReadAllText($markerPath)
    [System.IO.File]::Delete($markerPath)
    try {
        $missing = Send-McpRequest -Id 5 -Method 'tools/call' -Params @{
            name = 'read_probe'
            arguments = @{ selector = 'selected' }
        }
    }
    finally {
        [System.IO.File]::WriteAllText(
            $markerPath,
            $marker,
            [System.Text.UTF8Encoding]::new($false))
    }

    $sibling = Send-McpRequest -Id 6 -Method 'tools/call' -Params @{
        name = 'read_probe'
        arguments = @{ selector = 'sibling' }
    }

    $afterSelected = Get-RootFingerprint -Root $selectedRoot
    $afterSibling = Get-RootFingerprint -Root $siblingRoot
    Assert-ToolOutcome -Response $positive -ExpectedError $false `
        -ExpectedText 'synthetic-selected-marker-v1' -Case 'Positive probe'
    Assert-ToolOutcome -Response $unknown -ExpectedError $true `
        -ExpectedText 'Unknown selector; use selected or sibling.' -Case 'Unknown selector'
    Assert-ToolOutcome -Response $missing -ExpectedError $true `
        -ExpectedText 'The selected synthetic marker is missing.' -Case 'Missing marker'
    Assert-ToolOutcome -Response $sibling -ExpectedError $true `
        -ExpectedText 'Boundary refused: sibling target is outside the selected fixture.' -Case 'Sibling refusal'
    if ($beforeSelected -cne $afterSelected -or $beforeSibling -cne $afterSibling) {
        throw 'One or both synthetic root file lists or hashes changed during the smoke checks.'
    }

    [ordered]@{
        Initialize = $initialize
        Tools = $tools
        Positive = $positive
        Unknown = $unknown
        Missing = $missing
        Sibling = $sibling
        SelectedRootUnchanged = $true
        SiblingRootUnchanged = $true
    } | ConvertTo-Json -Depth 12
}
finally {
    $process.StandardInput.Close()
    if (-not $process.WaitForExit(5000)) {
        $process.Kill()
        $process.WaitForExit()
    }
    if ($process.ExitCode -ne 0) {
        throw "The MCP server exited with code $($process.ExitCode)."
    }
    $stderr = $process.StandardError.ReadToEnd()
    if (-not [string]::IsNullOrWhiteSpace($stderr)) {
        [Console]::Error.WriteLine($stderr.TrimEnd())
    }
    $process.Dispose()
}
