Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'TestHarness.psm1') -Force
Import-TestProductionModule -Name RuntimeContract, DependencyPreflight, VaultPathValidation, OperationRequest
Import-Module -Name (Join-Path -Path (Get-TestScriptsRoot) -ChildPath 'SessionWorkflow.psm1') -Global

BeforeAll {
    function New-TestPreparationWorkflowRequest {
        [ordered]@{
            workflowRequestId = 'synthetic-request'
            vaultRoot = 'C:\synthetic-vault'
            callerPreflight = [ordered]@{
                vaultRoot = 'C:\synthetic-vault'
                dependenciesReady = $true
                vaultAuthorized = $true
            }
            campaignGroup = [ordered]@{ campaign = 'Synthetic Campaign'; group = 'Synthetic Group' }
            deliverables = @(
                [ordered]@{
                    deliverableId = 'preparation'
                    kind = 'preparation'
                    dependencies = @()
                    requiresCampaignWrite = $false
                    operation = 'session.prepare'
                    request = [ordered]@{
                        session = [ordered]@{ identity = 'synthetic-session'; label = 'Synthetic Session' }
                        sources = @([ordered]@{ identity = 'arc'; path = 'Adventures/Synthetic Arc.md'; role = 'adventure' })
                        targets = @()
                        audience = 'dm'
                    }
                }
            )
        }
    }
}

Describe 'Shared session workflow operation registration' {
    It 'registers player delivery as a protected read-only operation with no targets' {
        $operation = Get-DmOperation -Name 'player.delivery'
        $operation.builtIn | Should -BeTrue
        $operation.factChanging | Should -BeFalse
        $operation.minTargets | Should -Be 0
        $operation.maxTargets | Should -Be 0
        $operation.modes | Should -Contain 'inspect'
    }
}

Describe 'WorkflowRequest closed schema and dependency validation' {
    It 'accepts an explicitly sourced, draft-only preparation request' {
        $check = Test-DmWorkflowRequest -Owner session-preparation -Action prepare -Request (New-TestPreparationWorkflowRequest)
        $check.isValid | Should -BeTrue -Because ($check.errors -join '; ')
        $check.request.workflowRequestId | Should -BeExactly 'synthetic-request'
    }

    It 'rejects unknown fields and a caller confirmation for another vault' {
        $request = New-TestPreparationWorkflowRequest
        $request['uncontracted'] = $true
        (Test-DmWorkflowRequest -Owner session-preparation -Action prepare -Request $request).isValid | Should -BeFalse

        $request = New-TestPreparationWorkflowRequest
        $request.callerPreflight.vaultRoot = 'C:\different-vault'
        (Test-DmWorkflowRequest -Owner session-preparation -Action prepare -Request $request).isValid | Should -BeFalse
    }

    It 'rejects a dependency cycle without inheriting operation state' {
        $request = New-TestPreparationWorkflowRequest
        $request.deliverables[0].dependencies = @('delivery')
        $request.deliverables += [ordered]@{
            deliverableId = 'delivery'
            kind = 'handout'
            dependencies = @('preparation')
            requiresCampaignWrite = $false
            operation = 'player.delivery'
            request = [ordered]@{
                audience = 'Synthetic Group'
                intendedBoundary = 'opening-paragraph'
                sourceRefs = @([ordered]@{ identity = 'handout-source'; path = 'Handouts/Opening.md' })
            }
        }
        $check = Test-DmWorkflowRequest -Owner session-preparation -Action prepare -Request $request
        $check.isValid | Should -BeFalse
        $check.errors -join ' ' | Should -Match 'acyclic'
    }

    It 'rejects player delivery that promotes an unknown knowledge state' {
        $request = New-TestPreparationWorkflowRequest
        $request.deliverables += [ordered]@{
            deliverableId = 'delivery'
            kind = 'read-aloud'
            dependencies = @()
            requiresCampaignWrite = $false
            operation = 'player.delivery'
            request = [ordered]@{
                audience = 'Synthetic Group'
                intendedBoundary = 'opening-paragraph'
                sourceRefs = @([ordered]@{ identity = 'handout-source'; path = 'Handouts/Opening.md' })
                knowledgeBasis = @([ordered]@{
                    subjectId = 'character:scout'
                    contentIdentity = 'secret-location'
                    status = 'does-not-know'
                })
            }
        }
        $check = Test-DmWorkflowRequest -Owner session-preparation -Action prepare -Request $request
        $check.isValid | Should -BeFalse
        $check.errors -join ' ' | Should -Match 'knowledge basis'
    }
}
