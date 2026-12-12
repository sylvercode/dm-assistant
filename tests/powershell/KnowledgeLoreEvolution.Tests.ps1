Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'TestHarness.psm1') -Force
Import-TestProductionModule -Name RuntimeContract, DependencyPreflight, VaultPathValidation, OperationRequest
Import-Module -Name (Join-Path -Path (Get-TestScriptsRoot) -ChildPath 'SessionWorkflow.psm1') -Global

Describe 'Knowledge and lore operation registration' {
    It 'protects both fact-changing operations' {
        foreach ($name in 'knowledge.judgment', 'lore.evolution') {
            $operation = Get-DmOperation -Name $name
            $operation.builtIn | Should -BeTrue
            $operation.factChanging | Should -BeTrue
            { Unregister-DmOperation -Name $name } | Should -Throw
        }
    }
}
