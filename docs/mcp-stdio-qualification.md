# MCP stdio Qualification

This fixture qualifies MCP stdio discovery and permission behavior only. It
uses a disposable plugin and synthetic sibling directories. It does not access
a real vault, change shipped plugin files, or establish production authorization.

## Package

- Official package: `ModelContextProtocol`
- Pinned version: `2.5.0`
- Target framework: `.NET 11`
- Tool: `read_probe`
- Allowed target: `selected`
- Refused target: `sibling`
- Startup: the server receives fixed absolute selected and sibling roots. The
  tool accepts only the text selector and no filesystem paths.

The result of `read_probe(selected)` is `synthetic-selected-marker-v1`.
`read_probe(sibling)` must be rejected before filesystem access.
`read_probe(unknown)` and a missing selected marker are explicit tool errors.

## Dev Container prerequisites

Install:

- .NET 11 SDK
- PowerShell 7
- A current MCP test client for stdio initialization and tool calls

Run from the repository root:

```text
dotnet --version
dotnet build tests/fixtures/mcp-stdio-qualification/server/QualificationServer.csproj -c Release
pwsh -NoProfile -File tests/fixtures/mcp-stdio-qualification/New-QualificationFixture.ps1
git diff --check
```

The setup script:

- creates a fresh dedicated directory below the platform temp directory;
- publishes the server into `plugin/published`;
- creates sibling `selected-vault` and `sibling-vault` directories;
- writes distinct synthetic marker files;
- generates the plugin and MCP manifests in `plugin`;
- writes the bare `dotnet` command and absolute native arguments for the
  published DLL and synthetic roots. The client must resolve the intended
  .NET 11 executable from its own `PATH`.

Generated manifests and binaries stay outside the repository. Record the JSON
output paths. Tee the setup output only if the evidence log needs it.

The fixture is intentionally absent from the shipped root manifest and is
never registered through personal MCP configuration.

## MCP smoke checks

The repository includes a direct stdio JSON-RPC smoke client. Run it with the
generated fixture path printed by setup:

```powershell
pwsh -NoProfile -File tests\fixtures\mcp-stdio-qualification\Invoke-McpSmoke.ps1 `
  -FixtureRoot <generated-fixture-root>
```

It validates and launches the generated MCP manifest configuration, then
asserts initialization, `read_probe` discovery, selected marker content,
explicit errors for unknown/missing/sibling targets, and unchanged file lists
and SHA-256 hashes in both roots. Server start, invocation, and outcome markers
are printed to stderr. Do not substitute personal MCP registration.

The smoke client covers the following:

1. Initialize stdio and list tools.
2. Call `read_probe` with `selected`.
3. Call `read_probe` with an unknown selector.
4. Remove only the generated selected marker, then call `selected`.
5. Recreate the marker, then call `sibling`.
6. Capture stderr start, invocation and outcome markers.

Before and after the `sibling` call, compare file lists and hashes in both
synthetic roots. The server must emit the rejection before any filesystem
access. Repeat only if the first run was complete and no client denial or
cancellation changed the run.

Missing-DLL launch check:

Create a separate disposable copy, change its identifiers, and point its MCP
manifest at the DLL in the copy before removing that DLL. Otherwise the copied
manifest still points to the original, working DLL. In PowerShell 7, replace
`<generated-fixture-root>` with the root printed by setup:

```powershell
$ErrorActionPreference = 'Stop'
$fixtureRoot = '<generated-fixture-root>'
$plugin = Join-Path $fixtureRoot 'plugin'
$originalDll = Join-Path $plugin 'published/QualificationServer.dll'
if (-not (Test-Path -LiteralPath $originalDll -PathType Leaf)) {
    throw "Original fixture DLL not found: $originalDll"
}
$badPlugin = Join-Path ([System.IO.Path]::GetTempPath()) "dmassist-mcp-missing-$([guid]::NewGuid().ToString('N'))"
New-Item -ItemType Directory -Path $badPlugin -ErrorAction Stop | Out-Null
Copy-Item -Path (Join-Path $plugin '*') -Destination $badPlugin -Recurse
$pluginPath = Join-Path $badPlugin 'plugin.json'
$pluginManifest = Get-Content -LiteralPath $pluginPath -Raw | ConvertFrom-Json -AsHashtable
$pluginManifest.name = 'dmassist-mcp-stdio-qualification-missing-dll'
$pluginManifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $pluginPath -Encoding utf8NoBOM
$mcpPath = Join-Path $badPlugin 'mcp.json'
$mcpManifest = Get-Content -LiteralPath $mcpPath -Raw | ConvertFrom-Json -AsHashtable
$server = $mcpManifest.mcpServers['dmassist-mcp-qualification']
[void]$mcpManifest.mcpServers.Remove('dmassist-mcp-qualification')
$missingDll = Join-Path $badPlugin 'published/QualificationServer.dll'
$server.args[0] = $missingDll
$mcpManifest.mcpServers['dmassist-mcp-qualification-missing-dll'] = $server
$mcpManifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $mcpPath -Encoding utf8NoBOM
if (-not (Test-Path -LiteralPath $missingDll -PathType Leaf)) {
    throw "Copied fixture DLL not found: $missingDll"
}
Remove-Item -LiteralPath $missingDll
$badPlugin
```

Verify that the original DLL still exists and the copy's DLL is absent. Run
the copy using the same client mechanism and record the exact launch failure,
plugin discovery stage and tool state. Stop; do not replace the missing DLL or
bypass the launch mechanism. Remove the separate copy during cleanup.

## Windows setup

On Windows, run setup in PowerShell 7:

```powershell
pwsh -NoProfile -File tests\fixtures\mcp-stdio-qualification\New-QualificationFixture.ps1
```

Ensure `dotnet` resolves to the intended .NET 11 installation in the client's
environment. The script prints the executable found during setup for reference;
the generated manifest uses the bare command, not that absolute path. Never
register the fixture in the shipped plugin or personal MCP config.

## Target clients

Test separately in the standalone GitHub Copilot app and GitHub Copilot CLI.
Use only a supported plugin-loading mechanism shown by the tested client
version. A local plugin mount is separate from installed-plugin discovery.
Do not convert a successful mount into installed-discovery evidence.

For CLI installation:

```text
copilot plugin install <generated-plugin-dir>
copilot plugin list
```

For each app, document the supported plugin installation route for the exact
tested app version. If loading or policy blocks setup, record the exact stage
and stop that scenario.

Use a fresh interactive session, without tool-approval flags. Start clean
without prior fixture approval.

## T1: discovery and launch

Record separately for each client:

- exact app/plugin/Windows/.NET versions;
- installation or local-load mechanism;
- plugin discovery;
- server discovery;
- tool discovery;
- process start;
- positive invocation;
- missing-DLL launch failure and the surfaced message.

Use `blocked` or `not run` with the evidenced reason. Do not infer a pass.

## T2: permission behavior

For each client, make one cold invocation then repeat it twice. Record:

- prompts by operation and exact wording;
- setup prompts separately from server/tool permission prompts;
- available scopes;
- persistent server-only offers;
- cancellation and denial behavior;
- tool-entry stderr markers when available.

A server-only persistent option may be tested only in an isolated clean run.
Repeat once in a fresh session to verify actual persistence. In separate clean
runs, cancel or deny and stop that run; do not retry by another route.

## T3: target comparison

In a cold session, evaluate at most one server approval and permit zero
additional approvals for subsequent calls. Report server-scoped persistence as
an offer until verified across fresh sessions. Never enable global "Approve
all". Record the actual repeated-call behavior; report limitations rather than
guessing.

## T4: crossing and denial evidence

For each client, repeat the positive and sibling cases if the client is
available. Before and after a refusal or cancellation/denial, compare file
lists and hashes in both synthetic roots. Correlate observations with server
stderr markers:

- client gating means no server invocation marker;
- server rejection means invocation and sibling rejection markers;
- an OS constraint requires direct OS evidence and must not be inferred.

The plugin's fixture allowlist is not a general filesystem sandbox.

## T5: evidence review

Keep these facts separate:

- client MCP permission;
- fixture's own `selected`/`sibling` check;
- independently evidenced Windows/OS constraints;
- DM editorial approval;
- whether live evidence exists or the scenario was blocked/not run.

No evidence table may turn a Dev Container result into Windows client
qualification.

## Observed Windows client attempts

On 2026-12-28, the operator reported that GitHub Copilot CLI 1.0.130-12
installed the fixture directly from a local path but skipped its MCP server:
`command must be a bare executable name or a ./ plugin-relative path`.
The original generated manifest used an absolute executable path. The CLI
also warned that direct installation is deprecated. During this initial attempt,
server launch, tool invocation and permission behavior were not observed.

The fixture now uses the bare `dotnet` command. Its manifest-driven smoke test
passed on Linux. On Windows, the operator reported correcting both generated
manifests and reinstalling the healthy fixture: the CLI listed the plugin,
reported its server connected with `read_probe`, and returned
`synthetic-selected-marker-v1`. A separate missing-DLL fixture failed before
the MCP initialize handshake with exit code 1 and stderr `Could not execute
because the specified command or file was not found.`

The operator observed a tool permission prompt offering a per-tool,
per-repository "don't ask again" option. In an ordinary session, choosing
`Yes` once led to another prompt on the second call, which was cancelled.
In a separate test, denial stopped the operation. Inventories before and
after cancellation and denial showed no file or hash differences in either
synthetic root. Automatic acceptance was also reported in a separate
assisted-permission test. The operator later confirmed that the per-tool,
per-repository approval persisted in a new session at the same location,
without another permission prompt. This does not establish server-scoped
persistence or an OS filesystem sandbox.

On the same date, the operator reported that the installed fixture returned
`synthetic-selected-marker-v1` in the standalone Copilot app v1.8.0, and that
the missing-DLL server appeared as an error indicating a missing file in the
MCP server list. The exact error wording and intermediate discovery stages
were not reported. The plugin appeared automatically in the app after the
CLI's local `copilot plugin install <dir>` command; this observation does not
establish how the clients share plugin installations. For `read_probe`, the
operator observed options including `Use
this MCP tool`, `Always for session`, and `Always for location`. After
selecting `Always for location`, a call in a new session at the same location
returned the marker without a new prompt. This is observed tool-scoped
persistence, not evidence of approval for the entire server. An ordinary
one-time approval was followed by another prompt on the second call. The
operator reported separate refusal and cancellation, and no inventory changes
after either.

Both clients reported a boundary error for `read_probe(sibling)`, with file
lists and hashes unchanged. Server stderr markers were not provided for those
Windows runs, so the enforcement layer was not independently corroborated.
The fixture's source implements its own selected-target restriction; it is not
an OS sandbox.

## Evidence summary

| Client | Versions and mechanism | Discovery and launch | Permissions and persistence | Boundary |
|---|---|---|---|---|
| Standalone Copilot app | 1.8.0; plugin appeared after CLI local installation | Positive marker; missing-DLL server listed as error indicating a missing file, exact wording not reported | One-time approval prompted again; tool-scoped `Always for location` persisted across a new session at the same location | Sibling refused; inventories unchanged; stderr markers not retained |
| Copilot CLI | 1.0.130-12; direct local install, deprecated | Plugin listed, server connected, positive marker; missing-DLL launch failed | One-time approval prompted again; per-tool/repository approval persisted across a new session at the same location | Sibling refused; inventories unchanged; stderr markers not retained |

Both observations were reported on 2026-12-28 on Windows 11 26H2, OS build
26300.10253, with .NET SDK 11.0.101 and fixture plugin version 0.0.1. The
operator reported .NET runtime 11.0.1 installed; the runtime actually used by
each client was not independently verified. Neither client demonstrated a
single persistent server-wide approval. Client permissions and fixture checks
do not replace the DM's separate editorial approval.

## Cleanup

Delete only the generated directory printed by the setup script and the test
plugin/configuration created by the tested client. Do not remove unrelated MCP
configuration or plugin directories. If the client retains a test plugin entry,
remove only the fixture entry through the client's supported uninstall route.
Remove the fixture tool's `Always for location` approval through the
application's supported permission controls, without changing other approvals.
