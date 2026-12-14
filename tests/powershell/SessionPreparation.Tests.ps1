Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'TestHarness.psm1') -Force
Import-TestProductionModule -Name RuntimeContract, DependencyPreflight, VaultPathValidation, OperationRequest, ChangePreview
Import-Module -Name (Join-Path -Path (Get-TestScriptsRoot) -ChildPath 'SessionWorkflow.psm1') -Global

BeforeAll {
    $script:PreparationFixture = New-TestVaultFixture -Name 'preparation' -Notes ([ordered]@{
        'Synthetic Root.md' = 'Synthetic root source.'
        'Confirmed/Source.md' = 'Confirmed synthetic source.'
        'Characters/Scout.md' = 'Synthetic scout knowledge.'
        'Characters/Mage.md' = 'Synthetic mage knowledge.'
        '.dmassist-guidance.md' = 'Synthetic designated guidance.'
    }) -ProfileText "version: 1`nguidance:`n  path: .dmassist-guidance.md`n"
    Enable-TestAuthorizationProvider -VaultRoot $script:PreparationFixture.Root
}

AfterAll {
    Remove-TestVaultFixture -Fixture $script:PreparationFixture
}

Describe 'Session preparation operation registration' {
    It 'protects session.prepare from replacement or removal' {
        $operation = Get-DmOperation -Name 'session.prepare'
        $operation.builtIn | Should -BeTrue
        { Unregister-DmOperation -Name 'session.prepare' } | Should -Throw
    }
}

Describe 'Session preparation entry point integration' {
    It 'returns three fixed representative preparation fixtures without campaign writes' {
        $scriptPath = Join-Path -Path (Get-TestRepositoryRoot) -ChildPath 'skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1'
        foreach ($fixture in @(
                [ordered]@{
                    workflowRequestId = 'synthetic-request-001-01'
                    vaultRoot = $script:PreparationFixture.Root
                    callerPreflight = [ordered]@{ vaultRoot = $script:PreparationFixture.Root; dependenciesReady = $true; vaultAuthorized = $true }
                    campaignGroup = [ordered]@{ campaign = 'Synthetic Campaign'; group = 'Synthetic Group' }
                    deliverables = @([ordered]@{
                        deliverableId = 'preparation-001-01'
                        kind = 'preparation'
                        dependencies = @()
                        requiresCampaignWrite = $false
                        operation = 'session.prepare'
                        request = [ordered]@{
                            session = [ordered]@{ identity = 'SYN-SC001-01'; label = 'Synthetic Session' }
                            sources = @([ordered]@{ identity = 'synthetic-root-source'; path = 'Synthetic Root.md'; role = 'adventure' })
                            targets = @()
                            audience = 'dm'
                        }
                    })
                },
                [ordered]@{
                    workflowRequestId = 'synthetic-request-001-02'
                    vaultRoot = $script:PreparationFixture.Root
                    callerPreflight = [ordered]@{ vaultRoot = $script:PreparationFixture.Root; dependenciesReady = $true; vaultAuthorized = $true }
                    campaignGroup = [ordered]@{ campaign = 'Synthetic Campaign'; group = 'Synthetic Group' }
                    deliverables = @([ordered]@{
                        deliverableId = 'preparation-001-02'
                        kind = 'preparation'
                        dependencies = @()
                        requiresCampaignWrite = $false
                        operation = 'session.prepare'
                        request = [ordered]@{
                            session = [ordered]@{ identity = 'SYN-SC001-02'; label = 'Synthetic Session' }
                            sources = @([ordered]@{ identity = 'synthetic-confirmed-source'; path = 'Confirmed/Source.md'; role = 'session-record' })
                            targets = @()
                            audience = 'dm'
                        }
                    })
                },
                [ordered]@{
                    workflowRequestId = 'synthetic-request-001-03'
                    vaultRoot = $script:PreparationFixture.Root
                    callerPreflight = [ordered]@{ vaultRoot = $script:PreparationFixture.Root; dependenciesReady = $true; vaultAuthorized = $true }
                    campaignGroup = [ordered]@{ campaign = 'Synthetic Campaign'; group = 'Synthetic Group' }
                    deliverables = @([ordered]@{
                        deliverableId = 'preparation-001-03'
                        kind = 'preparation'
                        dependencies = @()
                        requiresCampaignWrite = $false
                        operation = 'session.prepare'
                        request = [ordered]@{
                            session = [ordered]@{ identity = 'SYN-SC001-03'; label = 'Synthetic Session' }
                            sources = @(
                                [ordered]@{ identity = 'synthetic-scout'; path = 'Characters/Scout.md'; role = 'character-knowledge' },
                                [ordered]@{ identity = 'synthetic-mage'; path = 'Characters/Mage.md'; role = 'character-knowledge' }
                            )
                            targets = @()
                            audience = 'dm'
                        }
                    })
                }
            )) {
            $json = ConvertTo-Json -InputObject $fixture -Depth 20 -Compress
            $output = & $scriptPath -Action prepare -RequestJson $json
            $output.workflowResult.overallStatus | Should -BeExactly 'complete'
            $output.workflowResult.deliverables[0].status | Should -BeExactly 'available'
            $output.workflowResult.deliverables[0].preparation.suggestedDraft.status | Should -BeExactly 'tentative'
        }
    }

    It 'previews exactly one preparation-note target with a tentative proposal' {
        $scriptPath = Join-Path -Path (Get-TestRepositoryRoot) -ChildPath 'skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1'
        $fixture = [ordered]@{
            workflowRequestId = 'synthetic-request-preview'
            vaultRoot = $script:PreparationFixture.Root
            callerPreflight = [ordered]@{ vaultRoot = $script:PreparationFixture.Root; dependenciesReady = $true; vaultAuthorized = $true }
            campaignGroup = [ordered]@{ campaign = 'Synthetic Campaign'; group = 'Synthetic Group' }
            deliverables = @([ordered]@{
                deliverableId = 'preparation-preview'
                kind = 'preparation'
                dependencies = @()
                requiresCampaignWrite = $true
                operation = 'session.prepare'
                request = [ordered]@{
                    session = [ordered]@{ identity = 'SYN-SC001-01'; label = 'Synthetic Session' }
                    sources = @([ordered]@{ identity = 'synthetic-root-source'; path = 'Synthetic Root.md'; role = 'adventure' })
                    targets = @([ordered]@{ identity = 'preparation-note'; path = 'Synthetic Preparation.md' })
                    audience = 'dm'
                    preparationId = 'sha256:' + ('a' * 64)
                    proposedContent = [ordered]@{
                        title = 'Synthetic Preparation'
                        status = 'tentative'
                        sections = @()
                        characterKnowledge = @()
                        playerBoundary = $null
                    }
                }
            })
        }
        $output = & $scriptPath -Action preview -RequestJson (ConvertTo-Json -InputObject $fixture -Depth 20 -Compress)
        $output.workflowResult.overallStatus | Should -BeExactly 'complete'
        $output.workflowResult.deliverables[0].status | Should -BeExactly 'available'
        $output.workflowResult.deliverables[0].preview.previewId | Should -Match '^sha256:[0-9a-f]{64}$'
        $output.workflowResult.deliverables[0].preview.requiresApproval | Should -BeTrue
    }
}
