[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$runtime = Join-Path (Split-Path (Split-Path $PSScriptRoot)) 'vault-orientation\scripts'
Import-Module (Join-Path $runtime 'RuntimeContract.psm1')

@{
    result = New-DmBlockedResult -Operation 'session.prepare' -CompletionCode 'OPERATION_FAILED' `
        -Targets @() -Message 'The session-preparation workflow is a scaffold and is not implemented.' `
        -RemainingWork @('Implement the session-preparation workflow before use.')
} | ConvertTo-Json -Depth 20 -Compress
