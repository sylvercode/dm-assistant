Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'TestHarness.psm1') -Force
Import-TestProductionModule -Name RuntimeContract, DependencyPreflight, VaultPathValidation, OperationRequest
Import-Module -Name (Join-Path -Path (Get-TestScriptsRoot) -ChildPath 'SessionWorkflow.psm1') -Global
Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'TestHelpers.psm1') -Global

BeforeAll {
    $script:RecapFixture = New-TestVaultFixture -Name 'recap' -ProfileText "version: 1`nguidance:`n  path: .dmassist-guidance.md`n" -Notes ([ordered]@{
        '.dmassist-guidance.md' = 'Synthetic designated guidance.'
        'Sessions/Synthetic Session.md' = 'Synthetic preparation context.'
        'Adventures/Synthetic Plan.md' = 'Synthetic unchanged adventure plan.'
        'Sessions/Preparation.md' = 'Synthetic preparation item.'
    })
    Enable-TestAuthorizationProvider -VaultRoot $script:RecapFixture.Root
}

AfterAll { Remove-TestVaultFixture -Fixture $script:RecapFixture }

Describe 'Session recap operation registration' {
    It 'protects session.recap as a continuity-changing operation' {
        $operation = Get-DmOperation -Name 'session.recap'
        $operation.builtIn | Should -BeTrue
        $operation.factChanging | Should -BeTrue
        { Unregister-DmOperation -Name 'session.recap' } | Should -Throw
    }

    Describe 'Session recap entry-point integration' {
        It 'returns confirmed actual play separately from unused preparation and lore remains independent' {
            $scriptPath = Join-Path -Path (Get-TestRepositoryRoot) -ChildPath 'skills\session-recap\scripts\Invoke-DmSessionRecap.ps1'
            $request = [ordered]@{
                workflowRequestId = 'synthetic-recap-002-01'
                vaultRoot = $script:RecapFixture.Root
                callerPreflight = [ordered]@{ vaultRoot = $script:RecapFixture.Root; dependenciesReady = $true; vaultAuthorized = $true }
                campaignGroup = [ordered]@{ campaign = 'Synthetic Campaign'; group = 'Synthetic Group' }
                deliverables = @([ordered]@{
                    deliverableId = 'recap'
                    kind = 'session-record-change'
                    dependencies = @()
                    requiresCampaignWrite = $true
                    operation = 'session.recap'
                    request = [ordered]@{
                        session = [ordered]@{ identity = 'SYN-SC002-01'; label = 'Synthetic Session' }
                        sources = @(
                            [ordered]@{ identity = 'outcome'; path = 'Sessions/Synthetic Session.md'; role = 'session-record' },
                            [ordered]@{ identity = 'plan'; path = 'Adventures/Synthetic Plan.md'; role = 'adventure-plan' }
                        )
                        targets = @([ordered]@{ identity = 'session-record'; path = 'Sessions/Synthetic Session.md' })
                        confirmedOutcomes = @([ordered]@{
                            outcomeId = 'gate-opened'
                            summary = 'The synthetic gate opened.'
                            confirmation = [ordered]@{ kind = 'dm-confirmed'; sourceIdentity = 'outcome'; recordedBasis = 'DM confirmed the outcome.' }
                        })
                        preparationDisposition = @([ordered]@{ preparationItemId = 'unused-encounter'; status = 'unused' })
                    }
                })
            }
            $output = & $scriptPath -Action prepare -RequestJson (ConvertTo-Json -InputObject $request -Depth 20 -Compress)
            $output.workflowResult.overallStatus | Should -BeExactly 'complete'
            $output.workflowResult.deliverables[0].status | Should -BeExactly 'available'
            $output.workflowResult.deliverables[0].preparation.actualPlayDraft[0].outcomeId | Should -BeExactly 'gate-opened'
            $output.workflowResult.deliverables[0].preparation.unusedPreparation.Count | Should -Be 1
            $output.workflowResult.deliverables[0].preparation.readOnlyAdventurePaths | Should -Contain 'Adventures/Synthetic Plan.md'
        }
    }
}
