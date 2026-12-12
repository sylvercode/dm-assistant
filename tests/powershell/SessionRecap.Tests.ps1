Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'TestHarness.psm1') -Force
Import-TestProductionModule -Name RuntimeContract, DependencyPreflight, VaultPathValidation, OperationRequest
Import-Module -Name (Join-Path -Path (Get-TestScriptsRoot) -ChildPath 'SessionWorkflow.psm1') -Global

Describe 'Session recap operation registration' {
    It 'protects session.recap as a continuity-changing operation' {
        $operation = Get-DmOperation -Name 'session.recap'
        $operation.builtIn | Should -BeTrue
        $operation.factChanging | Should -BeTrue
        { Unregister-DmOperation -Name 'session.recap' } | Should -Throw
    }
}
