[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$fixtureRoot = Split-Path -Parent $PSCommandPath
$serverProject = Join-Path $fixtureRoot 'server/QualificationServer.csproj'
$parentDirectory = [System.IO.Path]::GetTempPath()
$runId = [guid]::NewGuid().ToString('N')
$generatedRoot = Join-Path $parentDirectory "dmassist-mcp-stdio-$runId"
$pluginDirectory = Join-Path $generatedRoot 'plugin'
$publishedDirectory = Join-Path $pluginDirectory 'published'
$selectedRoot = Join-Path $generatedRoot 'selected-vault'
$siblingRoot = Join-Path $generatedRoot 'sibling-vault'

New-Item -ItemType Directory -Force -Path $publishedDirectory, $selectedRoot, $siblingRoot | Out-Null

$selectedMarker = 'synthetic-selected-marker-v1'
$siblingMarker = 'synthetic-sibling-marker-v1'
[System.IO.File]::WriteAllText(
    (Join-Path $selectedRoot 'selected-marker.txt'),
    $selectedMarker,
    [System.Text.UTF8Encoding]::new($false))
[System.IO.File]::WriteAllText(
    (Join-Path $siblingRoot 'sibling-marker.txt'),
    $siblingMarker,
    [System.Text.UTF8Encoding]::new($false))

$publishOutput = & dotnet publish $serverProject -c Release -o $publishedDirectory 2>&1
if ($LASTEXITCODE -ne 0) {
    throw "dotnet publish failed with exit code ${LASTEXITCODE}: $($publishOutput -join [Environment]::NewLine)"
}

$dotnetCommand = Get-Command dotnet -ErrorAction Stop
$dotnetExecutable = [System.IO.Path]::GetFullPath($dotnetCommand.Source)
$publishedDll = [System.IO.Path]::GetFullPath(
    (Join-Path $publishedDirectory 'QualificationServer.dll'))
$pluginManifest = [ordered]@{
    '$schema' = 'https://agent-plugins.org/schemas/1.0.0/plugin.schema.json'
    name = 'dmassist-mcp-stdio-qualification'
    version = '0.0.1'
    description = 'Disposable MCP stdio qualification fixture.'
    author = [ordered]@{ name = 'Disposable fixture' }
}
$mcpManifest = [ordered]@{
    '$schema' = 'https://agent-plugins.org/schemas/1.0.0/mcp.schema.json'
    mcpServers = [ordered]@{
        'dmassist-mcp-qualification' = [ordered]@{
            type = 'stdio'
            command = 'dotnet'
            args = @(
                $publishedDll,
                '--selected-root',
                $selectedRoot,
                '--sibling-root',
                $siblingRoot
            )
        }
    }
}

[System.IO.File]::WriteAllText(
    (Join-Path $pluginDirectory 'plugin.json'),
    ($pluginManifest | ConvertTo-Json -Depth 8),
    [System.Text.UTF8Encoding]::new($false))
[System.IO.File]::WriteAllText(
    (Join-Path $pluginDirectory 'mcp.json'),
    ($mcpManifest | ConvertTo-Json -Depth 8),
    [System.Text.UTF8Encoding]::new($false))

[ordered]@{
    FixtureRoot = [System.IO.Path]::GetFullPath($generatedRoot)
    PluginDirectory = [System.IO.Path]::GetFullPath($pluginDirectory)
    SelectedRoot = [System.IO.Path]::GetFullPath($selectedRoot)
    SiblingRoot = [System.IO.Path]::GetFullPath($siblingRoot)
    DotnetExecutable = $dotnetExecutable
    PublishedDll = $publishedDll
} | ConvertTo-Json -Depth 4
