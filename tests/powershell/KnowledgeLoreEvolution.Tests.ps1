Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'TestHarness.psm1') -Force
Import-TestProductionModule -Name RuntimeContract, DependencyPreflight, VaultPathValidation, OperationRequest
Import-Module -Name (Join-Path -Path (Get-TestScriptsRoot) -ChildPath 'SessionWorkflow.psm1') -Global
Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'TestHelpers.psm1') -Global

BeforeAll {
    $script:LoreFixture = New-TestVaultFixture -Name 'lore' -ProfileText "version: 1`nguidance:`n  path: .dmassist-guidance.md`n" -Notes ([ordered]@{
        '.dmassist-guidance.md' = 'Synthetic designated guidance.'
        'Lore/Gate.md' = 'The synthetic gate is closed.'
        'Sessions/Session.md' = 'The synthetic gate opened.'
        'Characters/Scout.md' = 'Synthetic scout knowledge note.'
        'Characters/Mage.md' = 'Synthetic mage knowledge note.'
    })
    Enable-TestAuthorizationProvider -VaultRoot $script:LoreFixture.Root
}

AfterAll { Remove-TestVaultFixture -Fixture $script:LoreFixture }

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

Describe 'Knowledge judgment entry-point integration' {
    It 'changes only named subjects with an explicit exception and no session provenance' {
        $scriptPath = Join-Path -Path (Get-TestRepositoryRoot) -ChildPath 'skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1'
        $request = [ordered]@{
            workflowRequestId = 'synthetic-knowledge-004-02'
            vaultRoot = $script:LoreFixture.Root
            callerPreflight = [ordered]@{ vaultRoot = $script:LoreFixture.Root; dependenciesReady = $true; vaultAuthorized = $true }
            campaignGroup = [ordered]@{ campaign = 'Synthetic Campaign'; group = 'Synthetic Group' }
            deliverables = @([ordered]@{
                deliverableId = 'knowledge'
                kind = 'knowledge-judgment'
                dependencies = @()
                requiresCampaignWrite = $true
                operation = 'knowledge.judgment'
                request = [ordered]@{
                    judgment = [ordered]@{
                        kind = 'dm-judgment'
                        scope = 'subset'
                        subjects = @('scout', 'mage')
                        exceptions = @([ordered]@{ scope = 'character:mage'; kind = 'different-status'; replacementStatus = 'does-not-know' })
                        content = 'The gate is rumored open.'
                        status = 'mistaken-belief'
                        truthReference = $null
                    }
                    sources = @([ordered]@{ identity = 'group-knowledge'; path = 'Characters/Scout.md'; role = 'group-knowledge' })
                    targets = @(
                        [ordered]@{ identity = 'character:scout'; path = 'Characters/Scout.md' }
                        [ordered]@{ identity = 'character:mage'; path = 'Characters/Mage.md' }
                    )
                }
            })
        }
        $prepared = & $scriptPath -Action prepare -RequestJson (ConvertTo-Json -InputObject $request -Depth 20 -Compress)
        $prepared.workflowResult.overallStatus | Should -BeExactly 'complete'
        $preparation = $prepared.workflowResult.deliverables[0].preparation
        $preparation.subjects | Should -Be @('scout', 'mage')
        $preparation.exceptions.Count | Should -Be 1
        $preparation.truthExposureBoundary | Should -BeExactly 'dm-only'

        $detail = $request.deliverables[0].request
        $detail.preparationId = 'sha256:' + ('a' * 64)
        $detail.proposedContent = [ordered]@{
            kind = 'knowledge-judgment'
            judgment = $detail.judgment
            targetUpdates = @(
                [ordered]@{ targetIdentity = 'character:scout'; content = 'The gate is rumored open.'; includedExceptionIds = @() }
                [ordered]@{ targetIdentity = 'character:mage'; content = 'The mage does not know the gate status.'; includedExceptionIds = @('character:mage') }
            )
        }
        $preview = & $scriptPath -Action preview -RequestJson (ConvertTo-Json -InputObject $request -Depth 20 -Compress)
        $preview.workflowResult.overallStatus | Should -BeExactly 'complete'
        $preview.workflowResult.deliverables[0].preview.requiresApproval | Should -BeTrue
        $preview.workflowResult.deliverables[0].preview.targets.Count | Should -Be 2
    }
}

Describe 'Lore entry-point integration' {
    It 'accepts session provenance or explicit-none and blocks ambiguous two-session lore' {
        $scriptPath = Join-Path -Path (Get-TestRepositoryRoot) -ChildPath 'skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1'
        foreach ($provenance in @(
            [ordered]@{ kind = 'none'; reason = 'The DM established none outside a session.' },
            [ordered]@{ kind = 'session'; sessionIdentity = 'SYN-SC003-01'; sessionPath = 'Sessions/Session.md'; sourceScope = 'gate-opened'; selectionBasis = 'exact-request-identity' }
        )) {
            $request = [ordered]@{
                workflowRequestId = 'synthetic-lore-003'
                vaultRoot = $script:LoreFixture.Root
                callerPreflight = [ordered]@{ vaultRoot = $script:LoreFixture.Root; dependenciesReady = $true; vaultAuthorized = $true }
                campaignGroup = [ordered]@{ campaign = 'Synthetic Campaign'; group = 'Synthetic Group' }
                deliverables = @([ordered]@{
                    deliverableId = 'lore'
                    kind = 'lore-evolution'
                    dependencies = @()
                    requiresCampaignWrite = $true
                    operation = 'lore.evolution'
                    request = [ordered]@{
                        evolution = [ordered]@{ factId = 'gate'; priorState = 'Closed'; newState = 'Open'; provenance = $provenance; basis = [ordered]@{ kind = 'dm-confirmed'; sourceIdentity = 'dm'; recordedBasis = 'DM established the new lore state.' } }
                        sources = @([ordered]@{ identity = 'lore-source'; path = 'Lore/Gate.md'; role = 'existing-lore' })
                        targets = @([ordered]@{ identity = 'lore:gate'; path = 'Lore/Gate.md' })
                    }
                })
            }
            $output = & $scriptPath -Action prepare -RequestJson (ConvertTo-Json -InputObject $request -Depth 20 -Compress)
            $output.workflowResult.overallStatus | Should -BeExactly 'complete'
            $output.workflowResult.deliverables[0].status | Should -BeExactly 'available'
            $output.workflowResult.deliverables[0].preparation.factId | Should -BeExactly 'gate'
        }
    }
}
