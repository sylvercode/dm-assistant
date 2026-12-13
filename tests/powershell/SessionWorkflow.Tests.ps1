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

    function New-TestLoreWorkflowRequest {
        $request = New-TestPreparationWorkflowRequest
        $request.deliverables = @([ordered]@{
            deliverableId = 'lore'
            kind = 'lore-evolution'
            dependencies = @()
            requiresCampaignWrite = $true
            operation = 'lore.evolution'
            request = [ordered]@{
                evolution = [ordered]@{
                    factId = 'gate'
                    priorState = 'Closed'
                    newState = 'Open'
                    provenance = [ordered]@{ kind = 'none'; reason = 'Established outside play' }
                    basis = [ordered]@{ kind = 'dm-confirmed'; sourceIdentity = 'dm'; recordedBasis = 'Explicit decision' }
                }
                sources = @()
                targets = @([ordered]@{ identity = 'lore:gate'; path = 'Lore/Gate.md' })
                preparationId = 'sha256:' + ('a' * 64)
                proposedContent = [ordered]@{
                    kind = 'lore-evolution'
                    factId = 'gate'
                    preservedPriorContext = 'Closed'
                    newState = 'Open'
                    provenance = [ordered]@{ kind = 'none'; reason = 'Established outside play' }
                    targetUpdates = @([ordered]@{ targetIdentity = 'lore:gate'; content = 'Closed, now open.' })
                }
            }
        })
        $request
    }

    function New-TestRecapWorkflowRequest {
        $request = New-TestPreparationWorkflowRequest
        $request.deliverables = @([ordered]@{
            deliverableId = 'recap'
            kind = 'session-record-change'
            dependencies = @()
            requiresCampaignWrite = $true
            operation = 'session.recap'
            request = [ordered]@{
                session = [ordered]@{ identity = 'synthetic-session'; label = 'Synthetic Session' }
                sources = @()
                targets = @([ordered]@{ identity = 'session-record'; path = 'Sessions/Session.md' })
                confirmedOutcomes = @([ordered]@{
                    outcomeId = 'outcome'
                    summary = 'The gate opened.'
                    confirmation = [ordered]@{ kind = 'dm-confirmed'; sourceIdentity = 'dm'; recordedBasis = 'Explicit confirmation' }
                })
                preparationDisposition = @([ordered]@{ preparationItemId = 'encounter'; status = 'unused' })
                preparationId = 'sha256:' + ('a' * 64)
                proposedContent = [ordered]@{
                    title = 'Session recap'
                    actualPlay = @([ordered]@{ outcomeId = 'outcome'; text = 'The gate opened.' })
                    preparationClassifications = @([ordered]@{ preparationItemId = 'encounter'; status = 'unused'; outcomeIds = @() })
                    unusedPreparation = @([ordered]@{ preparationItemId = 'encounter'; text = 'The encounter was not used.'; status = 'unused' })
                    supersededPreparation = @()
                    divergences = @()
                }
            }
        })
        $request
    }

    function New-TestKnowledgeWorkflowRequest {
        $request = New-TestPreparationWorkflowRequest
        $request.deliverables = @([ordered]@{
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
                    exceptions = @()
                    content = 'The gate is open.'
                    status = 'known'
                    truthReference = $null
                }
                sources = @()
                targets = @(
                    [ordered]@{ identity = 'character:scout'; path = 'Characters/Scout.md' }
                    [ordered]@{ identity = 'character:mage'; path = 'Characters/Mage.md' }
                )
            }
        })
        $request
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

    It 'requires approval for preparation until its complete effect can be classified' {
        Import-TestProductionModule -Name ChangePreview
        $operation = Get-DmOperation -Name 'session.prepare'
        (Get-DmChangeClassification -Registration $operation -TargetCount 1).requiresApproval | Should -BeTrue
    }

    It 'blocks unimplemented workflow writes before resolving any target' {
        Import-TestProductionModule -Name ChangePreview
        foreach ($name in @('session.prepare', 'session.recap', 'knowledge.judgment', 'lore.evolution')) {
            $preflight = @{ request = @{ operation = $name; targets = @('Synthetic.md') } }
            $plan = Get-DmChangePlan -Preflight $preflight -Context @{}
            $plan.ok | Should -BeFalse
            $plan.code | Should -BeExactly 'OPERATION_FAILED'
            $plan.plan.Count | Should -Be 0
        }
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

    It 'rejects preparation audience and source roles outside their case-sensitive domains' {
        $request = New-TestPreparationWorkflowRequest
        $request.deliverables[0].request.audience = 'DM'
        (Test-DmWorkflowRequest -Owner session-preparation -Action prepare -Request $request).isValid | Should -BeFalse

        $request = New-TestPreparationWorkflowRequest
        $request.deliverables[0].request.sources[0].role = 'outcome-reference'
        (Test-DmWorkflowRequest -Owner session-preparation -Action prepare -Request $request).isValid | Should -BeFalse
    }

    It 'rejects a target identity outside the preparation target domain' {
        $request = New-TestPreparationWorkflowRequest
        $request.deliverables[0].requiresCampaignWrite = $true
        $request.deliverables[0].request.targets = @([ordered]@{
            identity = 'session-record'
            path = 'Sessions/Preparation.md'
        })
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

    It 'accepts independent delivery without an optional knowledge basis' {
        $request = New-TestPreparationWorkflowRequest
        $request.deliverables += [ordered]@{
            deliverableId = 'delivery'
            kind = 'handout'
            dependencies = @()
            requiresCampaignWrite = $false
            operation = 'player.delivery'
            request = [ordered]@{
                audience = 'Synthetic Group'
                intendedBoundary = 'opening'
                sourceRefs = @([ordered]@{ identity = 'handout-source'; path = 'Handouts/Opening.md' })
            }
        }
        $check = Test-DmWorkflowRequest -Owner session-preparation -Action prepare -Request $request
        $check.isValid | Should -BeTrue -Because ($check.errors -join '; ')
    }

    It 'rejects a draft-only preparation at preview' {
        $request = New-TestPreparationWorkflowRequest
        $request.deliverables[0].request['preparationId'] = 'sha256:' + ('a' * 64)
        $request.deliverables[0].request['proposedContent'] = [ordered]@{
            title = 'Preparation'
            status = 'tentative'
            sections = @()
            characterKnowledge = @()
            playerBoundary = $null
        }
        $check = Test-DmWorkflowRequest -Owner session-preparation -Action preview -Request $request
        $check.isValid | Should -BeFalse
        $check.errors -join ' ' | Should -Match 'exactly one target'
    }

    It 'validates the exact lore proposal and binds its provenance and target' {
        $request = New-TestLoreWorkflowRequest
        $request.deliverables[0].request.proposedContent.targetUpdates[0].content = "Closed before.`nOpen now."
        $check = Test-DmWorkflowRequest -Owner knowledge-lore-evolution -Action preview -Request $request
        $check.isValid | Should -BeTrue -Because ($check.errors -join '; ')

        $request.deliverables[0].request.proposedContent['extra'] = 'unreviewed'
        (Test-DmWorkflowRequest -Owner knowledge-lore-evolution -Action preview -Request $request).isValid | Should -BeFalse

        $request = New-TestLoreWorkflowRequest
        $request.deliverables[0].request.proposedContent.provenance.reason = 'Different basis'
        (Test-DmWorkflowRequest -Owner knowledge-lore-evolution -Action preview -Request $request).isValid | Should -BeFalse

        $request = New-TestLoreWorkflowRequest
        $request.deliverables[0].request.proposedContent.targetUpdates[0].targetIdentity = 'lore:other'
        (Test-DmWorkflowRequest -Owner knowledge-lore-evolution -Action preview -Request $request).isValid | Should -BeFalse
    }

    It 'allows multiple knowledge facts for the same delivery subject' {
        $request = New-TestPreparationWorkflowRequest
        $request.deliverables += [ordered]@{
            deliverableId = 'delivery'
            kind = 'handout'
            dependencies = @()
            requiresCampaignWrite = $false
            operation = 'player.delivery'
            request = [ordered]@{
                audience = 'Synthetic Group'
                intendedBoundary = 'opening'
                sourceRefs = @([ordered]@{ identity = 'handout-source'; path = 'Handouts/Opening.md' })
                knowledgeBasis = @(
                    [ordered]@{ subjectId = 'character:scout'; contentIdentity = 'fact-one'; status = 'known' }
                    [ordered]@{ subjectId = 'character:scout'; contentIdentity = 'fact-two'; status = 'rumor' }
                )
            }
        }
        $check = Test-DmWorkflowRequest -Owner session-preparation -Action prepare -Request $request
        $check.isValid | Should -BeTrue -Because ($check.errors -join '; ')
        $request.deliverables[1].request.knowledgeBasis = @()
        (Test-DmWorkflowRequest -Owner session-preparation -Action prepare -Request $request).isValid | Should -BeFalse
    }

    It 'rejects a null lore target collection without throwing' {
        $request = New-TestLoreWorkflowRequest
        $request.deliverables[0].request.targets = $null
        $check = Test-DmWorkflowRequest -Owner knowledge-lore-evolution -Action preview -Request $request
        $check.isValid | Should -BeFalse
    }

    It 'rejects duplicate knowledge subjects while preserving case-sensitive identities' {
        $request = New-TestKnowledgeWorkflowRequest
        $check = Test-DmWorkflowRequest -Owner knowledge-lore-evolution -Action prepare -Request $request
        $check.isValid | Should -BeTrue -Because ($check.errors -join '; ')

        $request.deliverables[0].request.judgment.subjects = @('scout', 'scout')
        $check = Test-DmWorkflowRequest -Owner knowledge-lore-evolution -Action prepare -Request $request
        $check.isValid | Should -BeFalse
        $check.errors -join ' ' | Should -Match 'unique'

        $request.deliverables[0].request.judgment.subjects = @('scout', 'Scout')
        $check = Test-DmWorkflowRequest -Owner knowledge-lore-evolution -Action prepare -Request $request
        $check.isValid | Should -BeTrue -Because ($check.errors -join '; ')
    }

    It 'rejects uncontracted recap proposal fields and inconsistent classifications' {
        $request = New-TestRecapWorkflowRequest
        $check = Test-DmWorkflowRequest -Owner session-recap -Action preview -Request $request
        $check.isValid | Should -BeTrue -Because ($check.errors -join '; ')

        $request.deliverables[0].request.proposedContent.actualPlay[0]['extra'] = 'unreviewed'
        (Test-DmWorkflowRequest -Owner session-recap -Action preview -Request $request).isValid | Should -BeFalse

        $request = New-TestRecapWorkflowRequest
        $request.deliverables[0].request.proposedContent.preparationClassifications[0].outcomeIds = @('outcome')
        (Test-DmWorkflowRequest -Owner session-recap -Action preview -Request $request).isValid | Should -BeFalse

        $request = New-TestRecapWorkflowRequest
        $request.deliverables[0].request.proposedContent.actualPlay[0].outcomeId = 'unconfirmed'
        (Test-DmWorkflowRequest -Owner session-recap -Action preview -Request $request).isValid | Should -BeFalse
    }

    It 'rejects duplicate or reordered confirmed outcomes in recap proposals' {
        $request = New-TestRecapWorkflowRequest
        $detail = $request.deliverables[0].request
        $detail.confirmedOutcomes += [ordered]@{
            outcomeId = 'outcome-two'
            summary = 'The party left.'
            confirmation = [ordered]@{ kind = 'dm-confirmed'; sourceIdentity = 'dm'; recordedBasis = 'Explicit confirmation' }
        }
        $detail.proposedContent.actualPlay += [ordered]@{ outcomeId = 'outcome-two'; text = 'The party left.' }
        $check = Test-DmWorkflowRequest -Owner session-recap -Action preview -Request $request
        $check.isValid | Should -BeTrue -Because ($check.errors -join '; ')

        $detail.proposedContent.actualPlay = @($detail.proposedContent.actualPlay[1], $detail.proposedContent.actualPlay[0])
        (Test-DmWorkflowRequest -Owner session-recap -Action preview -Request $request).isValid | Should -BeFalse

        $request = New-TestRecapWorkflowRequest
        $request.deliverables[0].request.confirmedOutcomes += $request.deliverables[0].request.confirmedOutcomes[0]
        (Test-DmWorkflowRequest -Owner session-recap -Action preview -Request $request).isValid | Should -BeFalse
    }

    It 'requires a complete exclusive review decision while accepting fractional UTC approval times' {
        $request = New-TestLoreWorkflowRequest
        $detail = $request.deliverables[0].request
        $detail['previewId'] = 'sha256:' + ('b' * 64)
        $detail['approvedPreviewId'] = $detail.previewId
        $detail['approvalEvidence'] = [ordered]@{ actor = 'dm'; approvedAt = '2026-01-02T03:04:05.123Z' }
        $check = Test-DmWorkflowRequest -Owner knowledge-lore-evolution -Action apply -Request $request
        $check.isValid | Should -BeTrue -Because ($check.errors -join '; ')

        $detail['declinedReviewId'] = $null
        (Test-DmWorkflowRequest -Owner knowledge-lore-evolution -Action apply -Request $request).isValid | Should -BeFalse

        $detail.Remove('approvedPreviewId')
        $detail['declinedReviewId'] = $detail.previewId
        $detail['approvalEvidence'] = $null
        (Test-DmWorkflowRequest -Owner knowledge-lore-evolution -Action apply -Request $request).isValid | Should -BeFalse
    }

    It 'enforces apply review fields regardless of action parameter casing' {
        $request = New-TestLoreWorkflowRequest
        $check = Test-DmWorkflowRequest -Owner knowledge-lore-evolution -Action APPLY -Request $request
        $check.isValid | Should -BeFalse

        $detail = $request.deliverables[0].request
        $detail['previewId'] = 'sha256:' + ('b' * 64)
        $detail['approvedPreviewId'] = $detail.previewId
        $detail['approvalEvidence'] = [ordered]@{ actor = 'dm'; approvedAt = '2026-01-02T03:04:05Z' }
        $check = Test-DmWorkflowRequest -Owner knowledge-lore-evolution -Action APPLY -Request $request
        $check.isValid | Should -BeTrue -Because ($check.errors -join '; ')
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
