[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$runtime = Join-Path (Split-Path (Split-Path $PSScriptRoot)) 'vault-orientation\scripts'
Import-Module (Join-Path $runtime 'RuntimeContract.psm1')

@{
    result = New-DmBlockedResult -Operation 'session.recap' -CompletionCode 'OPERATION_FAILED' `
        -Targets @() -Message 'The session-recap workflow is a scaffold and is not implemented.' `
        -RemainingWork @('Implement the session-recap workflow before use.')
} | ConvertTo-Json -Depth 20 -Compress
