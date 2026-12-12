Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'TestHarness.psm1') -Force
Import-TestProductionModule -Name RuntimeContract, DependencyPreflight, VaultPathValidation, OperationRequest
Import-Module -Name (Join-Path -Path (Get-TestScriptsRoot) -ChildPath 'SessionWorkflow.psm1') -Global

Describe 'Session preparation operation registration' {
    It 'protects session.prepare from replacement or removal' {
        $operation = Get-DmOperation -Name 'session.prepare'
        $operation.builtIn | Should -BeTrue
        { Unregister-DmOperation -Name 'session.prepare' } | Should -Throw
    }
}
