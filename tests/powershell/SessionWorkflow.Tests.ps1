Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'TestHarness.psm1') -Force
Import-TestProductionModule -Name RuntimeContract, DependencyPreflight, VaultPathValidation, OperationRequest, ChangePreview
Import-Module -Name (Join-Path -Path (Get-TestScriptsRoot) -ChildPath 'SessionWorkflow.psm1') -Global
Import-Module -Name (Join-Path -Path (Get-TestScriptsRoot) -ChildPath 'PlayerSafety.psm1') -Global
Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'TestHelpers.psm1') -Global

BeforeAll {
    $script:Us5Fixture = New-TestVaultFixture -Name 'us5' -ProfileText "version: 1`nguidance:`n  path: .dmassist-guidance.md`n" -Notes ([ordered]@{
        '.dmassist-guidance.md' = 'Synthetic designated guidance.'
        'Sessions/Source.md' = 'Synthetic source.'
        'Lore/Gate.md' = 'The gate is closed.'
    })
    Enable-TestAuthorizationProvider -VaultRoot $script:Us5Fixture.Root
}

AfterAll { Remove-TestVaultFixture -Fixture $script:Us5Fixture }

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
    It 'freezes the 34 exact synthetic acceptance scenarios' {
        $inventory = Get-DmSyntheticScenarioInventory
        $inventory.revision | Should -BeExactly 'synthesized-fixed-007-v1'
        $inventory.scenarios.Count | Should -Be 34
        $inventory.scenarios | Should -Contain 'SYN-SC006-05'
        $inventory.scenarios | Should -Contain 'SYN-SC011-03'
        (New-DmSyntheticRunId) | Should -Match '^syn-run-[0-9a-f-]{36}$'
    }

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

    It 'builds workflow write plans without bypassing Feature 003 target and dependency checks' {
        Mock -ModuleName ChangePreview -CommandName Get-DmCurrentChangeDependencyVersions -MockWith {
            , @([pscustomobject]@{ identity = 'profile'; version = 'sha256:' + ('a' * 64) })
        }
        Mock -ModuleName ChangePreview -CommandName Get-DmDependencyInventoryVersion -MockWith {
            [pscustomobject]@{ identity = 'inventory'; version = 'sha256:' + ('b' * 64) }
        }
        Mock -ModuleName ChangePreview -CommandName Get-DmSharedReferenceResource -MockWith {
            [pscustomobject]@{ passed = $true; resource = [pscustomobject]@{ identity = 'shared'; version = 'sha256:' + ('c' * 64) } }
        }
        Mock -ModuleName ChangePreview -CommandName Test-DmChangeDependencyVersions -MockWith { [pscustomobject]@{ matches = $true } }
        Mock -ModuleName ChangePreview -CommandName Resolve-DmVaultTarget -MockWith {
            [pscustomobject]@{ code = $null; status = 'resolved'; exists = $true; itemType = 'file'; path = [string]$Path }
        }
        Mock -ModuleName ChangePreview -CommandName Test-DmUniqueResolvedTargets -MockWith { [pscustomobject]@{ isUnique = $true } }
        Mock -ModuleName ChangePreview -CommandName Read-DmVaultTargetBytes -MockWith {
            [pscustomobject]@{ ok = $true; version = 'sha256:' + ('d' * 64); bytes = [System.Text.UTF8Encoding]::new($false).GetBytes('old') }
        }
        Mock -ModuleName ChangePreview -CommandName Get-DmRuntimeVersion -MockWith { 'synthetic-runtime' }
        foreach ($name in @('session.prepare', 'session.recap', 'knowledge.judgment', 'lore.evolution')) {
            $preflight = @{
                request = @{
                    operation = $name
                    targets = @('Synthetic.md')
                    arguments = [ordered]@{ content = 'new' }
                }
                boundary = @{}
            }
            $plan = Get-DmChangePlan -Preflight $preflight -Context @{ profile = @(); dependencyVersions = @() }
            $plan.ok | Should -BeTrue -Because "$name should pass through normal preview planning"
            $plan.plan.Count | Should -Be 1
            $plan.plan[0].observedVersion | Should -BeExactly ('sha256:' + ('d' * 64))
            [System.Text.UTF8Encoding]::new($false).GetString($plan.plan[0].replacementBytes) | Should -BeExactly 'new'
        }
    }
}

Describe 'Workflow preview and immediate revalidation' {
    It 'requires approval unless every preparation-note exemption predicate is met' {
        $qualifying = Test-DmPreparationApprovalExemption -Operation 'session.prepare' `
            -Targets @([ordered]@{ identity = 'preparation-note'; path = 'Sessions/Preparation.md' }) `
            -ExistingTarget $true -ProposedContent ([ordered]@{ status = 'tentative' }) `
            -ContinuityChanging $false -StructuralEffect $false
        $qualifying.qualifies | Should -BeTrue
        $qualifying.requiresApproval | Should -BeFalse

        foreach ($negative in @(
            @{ ExistingTarget = $false; ContinuityChanging = $false; StructuralEffect = $false; Status = 'tentative' },
            @{ ExistingTarget = $true; ContinuityChanging = $true; StructuralEffect = $false; Status = 'tentative' },
            @{ ExistingTarget = $true; ContinuityChanging = $false; StructuralEffect = $true; Status = 'tentative' },
            @{ ExistingTarget = $true; ContinuityChanging = $false; StructuralEffect = $false; Status = 'ready-for-use' }
        )) {
            $check = Test-DmPreparationApprovalExemption -Operation 'session.prepare' `
                -Targets @([ordered]@{ identity = 'preparation-note'; path = 'Sessions/Preparation.md' }) `
                -ExistingTarget $negative.ExistingTarget -ProposedContent ([ordered]@{ status = $negative.Status }) `
                -ContinuityChanging $negative.ContinuityChanging -StructuralEffect $negative.StructuralEffect
            $check.qualifies | Should -BeFalse
            $check.requiresApproval | Should -BeTrue
        }
    }

    BeforeAll {
        function New-TestWorkflowPreviewArguments {
            [ordered]@{
                Operation = 'lore.evolution'
                Context = [ordered]@{ vault = 'synthetic-vault'; campaign = 'Synthetic Campaign'; group = 'Synthetic Group' }
                Targets = @([ordered]@{ identity = 'lore:gate'; path = 'Lore/Gate.md'; proposedOperation = 'edit' })
                ProposedContent = [ordered]@{ prior = 'Closed'; current = 'Open' }
                SourceOrReason = @([ordered]@{ kind = 'dm-confirmed'; reason = 'Explicit decision' })
                Scope = 'One explicit lore fact.'
                Uncertainty = @()
                Conflicts = @()
                ReviewedVersions = @([ordered]@{ path = 'Lore/Gate.md'; observedVersion = 'sha256:' + ('a' * 64); replacementVersion = 'sha256:' + ('b' * 64); conversionDecision = 'preserve' })
                ReviewedDependencyVersions = @([ordered]@{ identity = 'runtime-resource'; version = 'sha256:' + ('c' * 64) })
                Inputs = @([ordered]@{ identity = 'session'; path = 'Sessions/Session.md'; version = 'sha256:' + ('d' * 64) })
                RuntimeVersion = 'runtime-v1'
                Provenance = [ordered]@{ kind = 'none'; reason = 'Established outside play' }
                Boundary = [ordered]@{ kind = 'dm'; identity = 'campaign-notes' }
                RequiresApproval = $true
            }
        }
    }

    It 'deterministically binds all review-critical preview fields and returns a detached snapshot' {
        $arguments = New-TestWorkflowPreviewArguments
        $preview = New-DmWorkflowChangePreview @arguments
        $again = New-DmWorkflowChangePreview @arguments
        $preview.previewId | Should -BeExactly $again.previewId
        $preview.proposal.operation | Should -BeExactly 'lore.evolution'
        $preview.proposal.proposedContent.current | Should -BeExactly 'Open'

        $arguments.ProposedContent.current = 'Changed after preview'
        $preview.proposal.proposedContent.current | Should -BeExactly 'Open'

        foreach ($field in @('Operation', 'Context', 'Targets', 'ProposedContent', 'SourceOrReason', 'Inputs', 'RuntimeVersion', 'Provenance', 'Boundary', 'ReviewedVersions', 'ReviewedDependencyVersions', 'RequiresApproval')) {
            $changed = New-TestWorkflowPreviewArguments
            switch ($field) {
                'Operation' { $changed.Operation = 'knowledge.judgment' }
                'Context' { $changed.Context.group = 'Other Group' }
                'Targets' { $changed.Targets[0].identity = 'lore:other' }
                'ProposedContent' { $changed.ProposedContent.current = 'Different state' }
                'SourceOrReason' { $changed.SourceOrReason[0].reason = 'Different reason' }
                'Inputs' { $changed.Inputs[0].version = 'sha256:' + ('e' * 64) }
                'RuntimeVersion' { $changed.RuntimeVersion = 'runtime-v2' }
                'Provenance' { $changed.Provenance.reason = 'Different provenance' }
                'Boundary' { $changed.Boundary.identity = 'other-boundary' }
                'ReviewedVersions' { $changed.ReviewedVersions[0].replacementVersion = 'sha256:' + ('e' * 64) }
                'ReviewedDependencyVersions' { $changed.ReviewedDependencyVersions[0].version = 'sha256:' + ('e' * 64) }
                'RequiresApproval' { $changed.RequiresApproval = $false }
            }
            $baseline = New-TestWorkflowPreviewArguments
            $baselinePreview = New-DmWorkflowChangePreview @baseline
            (New-DmWorkflowChangePreview @changed).previewId | Should -Not -BeExactly $baselinePreview.previewId
        }
    }

    It 'accepts approval only for the exact regenerated preview and rejects tampering or stale context' {
        $arguments = New-TestWorkflowPreviewArguments
        $preview = New-DmWorkflowChangePreview @arguments
        $approval = [ordered]@{
            previewId = $preview.previewId
            approvedPreviewId = $preview.previewId
            approvalEvidence = [ordered]@{ actor = 'synthetic-dm'; approvedAt = '2026-01-02T03:04:05Z' }
        }
        $check = Test-DmWorkflowApprovalBinding -Preview $preview -Approval $approval @arguments
        $check.valid | Should -BeTrue -Because $check.message

        $tampered = New-DmWorkflowChangePreview @arguments
        $tampered.proposal.proposedContent.current = 'Tampered'
        (Test-DmWorkflowApprovalBinding -Preview $tampered -Approval $approval @arguments).valid | Should -BeFalse
        $changed = New-TestWorkflowPreviewArguments
        $changed.Boundary.identity = 'new-boundary'
        (Test-DmWorkflowApprovalBinding -Preview $preview -Approval $approval @changed).valid | Should -BeFalse
        $approval.approvedPreviewId = $preview.previewId
        $approval.approvalEvidence.actor = "synthetic-dm`nforged"
        (Test-DmWorkflowApprovalBinding -Preview $preview -Approval $approval @arguments).valid | Should -BeFalse
        $approval.approvalEvidence.actor = 'synthetic-dm'
        $approval.approvedPreviewId = 'sha256:' + ('0' * 64)
        (Test-DmWorkflowApprovalBinding -Preview $preview -Approval $approval @arguments).valid | Should -BeFalse
    }

    It 'revalidates every versioned input and requires approval at apply checkpoints' {
        $snapshot = [ordered]@{
            operation = 'lore.evolution'
            vault = 'synthetic-vault'
            campaign = 'Synthetic Campaign'
            group = 'Synthetic Group'
            context = [ordered]@{ campaign = 'Synthetic Campaign'; group = 'Synthetic Group' }
            contextInputs = @([ordered]@{ identity = 'source'; path = 'Sessions/Session.md'; version = 'sha256:' + ('a' * 64) })
            sources = @([ordered]@{ identity = 'session'; path = 'Sessions/Session.md'; version = 'sha256:' + ('a' * 64) })
            targets = @([ordered]@{ identity = 'lore:gate'; path = 'Lore/Gate.md'; version = 'sha256:' + ('b' * 64) })
            dependencies = @([ordered]@{ identity = 'profile'; version = 'sha256:' + ('c' * 64) })
            runtime = @([ordered]@{ identity = 'runtime'; version = 'sha256:' + ('d' * 64) })
            provenance = [ordered]@{ kind = 'none'; reason = 'outside play' }
            boundary = [ordered]@{ kind = 'dm'; identity = 'campaign-notes' }
        }
        $fresh = [ordered]@{}
        foreach ($key in $snapshot.Keys) { $fresh[$key] = $snapshot[$key] }
        $check = Invoke-DmWorkflowRevalidation -Before $snapshot -Observed $fresh -Checkpoint access
        $check.valid | Should -BeTrue -Because $check.message
        $missingApproval = Invoke-DmWorkflowRevalidation -Before $snapshot -Observed $fresh -Checkpoint apply
        $missingApproval.valid | Should -BeFalse
        $missingApproval.code | Should -BeExactly 'CONFIRMATION_REQUIRED'

        $preview = [ordered]@{ previewId = 'sha256:' + ('f' * 64); requiresApproval = $true }
        $approval = [ordered]@{
            previewId = $preview.previewId
            approvedPreviewId = $preview.previewId
            approvalEvidence = [ordered]@{ actor = 'synthetic-dm'; approvedAt = '2026-01-02T03:04:05Z' }
        }
        $approved = Invoke-DmWorkflowRevalidation -Before $snapshot -Observed $fresh -Checkpoint apply `
            -Approval $approval -Preview $preview
        $approved.valid | Should -BeTrue -Because $approved.message

        foreach ($key in @('contextInputs', 'sources', 'targets', 'dependencies', 'runtime', 'provenance', 'boundary')) {
            $fresh = [ordered]@{}
            foreach ($snapshotKey in $snapshot.Keys) { $fresh[$snapshotKey] = $snapshot[$snapshotKey] }
            if ($fresh[$key] -is [System.Collections.IList]) {
                $fresh[$key] = @([ordered]@{ identity = 'changed'; path = 'Changed.md'; version = 'sha256:' + ('e' * 64) })
            }
            else {
                $fresh[$key] = [ordered]@{ kind = 'changed'; identity = 'changed'; version = 'sha256:' + ('e' * 64) }
            }
            $stale = Invoke-DmWorkflowRevalidation -Before $snapshot -Observed $fresh
            $stale.valid | Should -BeFalse -Because "changed $key must block the affected workflow operation"
            $stale.code | Should -BeExactly 'TARGET_CONFLICT'
        }

        $fresh = [ordered]@{}
        foreach ($key in $snapshot.Keys) { $fresh[$key] = $snapshot[$key] }
        $approval.approvedPreviewId = 'sha256:' + ('0' * 64)
        $invalidApproval = Invoke-DmWorkflowRevalidation -Before $snapshot -Observed $fresh -Checkpoint apply `
            -Approval $approval -Preview $preview
        $invalidApproval.valid | Should -BeFalse
        $invalidApproval.code | Should -BeExactly 'CONFIRMATION_REQUIRED'
        $failedObserver = Invoke-DmWorkflowRevalidation -Before $snapshot -Observed @{} -Checkpoint access
        $failedObserver.valid | Should -BeFalse
        $failedObserver.code | Should -BeExactly 'TARGET_CONFLICT'
    }
}

Describe 'WorkflowRequest closed schema and dependency validation' {
    It 'returns one independent end-to-end synthetic cross-workflow result set' {
        $runId = New-DmSyntheticRunId
        $preparation = [ordered]@{ deliverableId = 'preparation'; kind = 'preparation'; status = 'available'; message = 'Tentative preparation.'; isPartialCompletion = $false }
        $recap = [ordered]@{ deliverableId = 'recap'; kind = 'session-record-change'; status = 'blocked'; message = 'Stale recap approval.'; isPartialCompletion = $false }
        $lore = [ordered]@{ deliverableId = 'lore'; kind = 'lore-evolution'; status = 'unchanged'; message = 'Lore already matched.'; isPartialCompletion = $false }
        $knowledge = [ordered]@{ deliverableId = 'knowledge'; kind = 'knowledge-judgment'; status = 'available'; message = 'Knowledge proposal remains independent.'; isPartialCompletion = $false }
        $delivery = [ordered]@{ deliverableId = 'delivery'; kind = 'handout'; status = 'available'; message = 'Final bytes passed safety.'; isPartialCompletion = $false }
        $status = Get-DmWorkflowAggregateStatus -Deliverables @($preparation, $recap, $lore, $knowledge, $delivery)
        $status | Should -BeExactly 'partially completed'
        $completion = Get-DmWorkflowAggregateCompletion -Deliverables @($preparation, $recap, $lore, $knowledge, $delivery)
        $completion.safeDeliverables.Count | Should -Be 4
        $completion.blockedDeliverables.Count | Should -Be 1
        $runId | Should -Match '^syn-run-[0-9a-f-]{36}$'
    }

    It 'blocks every entry point before note access when dependencies are unavailable' {
        $before = Get-TestVaultSnapshot -Path $script:Us5Fixture.Root
        $entries = @(
            @{ script = 'session-preparation\scripts\Invoke-DmSessionPreparation.ps1'; owner = 'session-preparation'; deliverable = [ordered]@{
                deliverableId='preparation'; kind='preparation'; dependencies=@(); requiresCampaignWrite=$false; operation='session.prepare'
                request=[ordered]@{ session=[ordered]@{identity='SYN-SC007-01';label='Synthetic'}; sources=@([ordered]@{identity='source';path='Sessions/Source.md';role='session-record'}); targets=@(); audience='dm' }
            } },
            @{ script = 'session-recap\scripts\Invoke-DmSessionRecap.ps1'; owner = 'session-recap'; deliverable = [ordered]@{
                deliverableId='recap'; kind='session-record-change'; dependencies=@(); requiresCampaignWrite=$true; operation='session.recap'
                request=[ordered]@{ session=[ordered]@{identity='SYN-SC007-02';label='Synthetic'}; sources=@([ordered]@{identity='source';path='Sessions/Source.md';role='session-record'}); targets=@([ordered]@{identity='session-record';path='Sessions/Source.md'}); confirmedOutcomes=@(); preparationDisposition=@() }
            } },
            @{ script = 'knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1'; owner = 'knowledge-lore'; deliverable = [ordered]@{
                deliverableId='lore'; kind='lore-evolution'; dependencies=@(); requiresCampaignWrite=$true; operation='lore.evolution'
                request=[ordered]@{ evolution=[ordered]@{factId='gate';priorState='Closed';newState='Open';provenance=[ordered]@{kind='none';reason='DM established outside play.'};basis=[ordered]@{kind='dm-confirmed';sourceIdentity='dm';recordedBasis='Explicit DM basis.'}}; sources=@([ordered]@{identity='lore';path='Lore/Gate.md';role='existing-lore'}); targets=@([ordered]@{identity='lore:gate';path='Lore/Gate.md'}) }
            } }
        )
        foreach ($entry in $entries) {
            $request = [ordered]@{
                workflowRequestId = 'synthetic-us5'
                vaultRoot = $script:Us5Fixture.Root
                callerPreflight = [ordered]@{ vaultRoot = $script:Us5Fixture.Root; dependenciesReady = $false; vaultAuthorized = $true }
                campaignGroup = [ordered]@{ campaign = 'Synthetic Campaign'; group = 'Synthetic Group' }
                deliverables = @($entry.deliverable)
            }
            $scriptPath = Join-Path -Path (Get-TestRepositoryRoot) -ChildPath ('skills\' + $entry.script)
            $output = & $scriptPath -Action prepare -RequestJson (ConvertTo-Json -InputObject $request -Depth 20 -Compress)
            $output.workflowResult.overallStatus | Should -BeExactly 'blocked'
            $output.workflowResult.blockedItems.Count | Should -BeGreaterThan 0
        }
        $after = Get-TestVaultSnapshot -Path $script:Us5Fixture.Root
        (ConvertTo-DmJcsJson $before) | Should -BeExactly (ConvertTo-DmJcsJson $after)
    }

    It 'accepts an explicitly sourced, draft-only preparation request' {
        $check = Test-DmWorkflowRequest -Owner session-preparation -Action prepare -Request (New-TestPreparationWorkflowRequest)
        $check.isValid | Should -BeTrue -Because ($check.errors -join '; ')
        $check.request.workflowRequestId | Should -BeExactly 'synthetic-request'
    }

    Describe 'WorkflowResult closed schema and aggregation validation' {
        It 'binds preparation identity and emits exact source relevance records' {
            $inputs = @([ordered]@{ identity = 'adventure'; path = 'Adventures/Synthetic.md'; version = 'sha256:' + ('a' * 64) })
            $targets = @([ordered]@{ identity = 'preparation-note'; path = 'Sessions/Preparation.md'; version = 'absent' })
            $id = Get-DmWorkflowPreparationId -Operation 'session.prepare' -Vault 'C:\synthetic-vault' `
                -Campaign 'Synthetic Campaign' -Group 'Synthetic Group' -ContextInputs $inputs -Targets $targets `
                -Arguments ([ordered]@{ audience = 'dm' }) -Runtime @([ordered]@{ identity = 'runtime'; version = 'sha256:' + ('b' * 64) })
            $id | Should -Match '^sha256:[0-9a-f]{64}$'
            $same = Get-DmWorkflowPreparationId -Operation 'session.prepare' -Vault 'C:\synthetic-vault' `
                -Campaign 'Synthetic Campaign' -Group 'Synthetic Group' -ContextInputs $inputs -Targets $targets `
                -Arguments ([ordered]@{ audience = 'dm' }) -Runtime @([ordered]@{ identity = 'runtime'; version = 'sha256:' + ('b' * 64) })
            $id | Should -BeExactly $same

            $relevance = Get-DmWorkflowSourceRelevance -OperationId 'session.prepare' -CandidateRef 'Adventures/Synthetic.md' `
                -SelectionBasis 'explicit-dm-path' -RequestOrder 0 -BasisEvidence 'DM selected this source.'
            $relevance.classification | Should -BeExactly 'established'
            $relevance.request_order | Should -Be 0

            $unknown = Get-DmWorkflowSourceRelevance -OperationId 'session.prepare' -CandidateRef 'Unclear.md' `
                -SelectionBasis 'folder-neighborhood' -RequestOrder 1
            $unknown.classification | Should -BeExactly 'unestablished'
            $unknown.blocking | Should -BeTrue
            $unknown.diagnostic_code | Should -BeExactly 'AMBIGUOUS_CONTEXT'
        }

        It 'preserves safe aggregate deliverables and defers contradictions neutrally' {
            $completion = Get-DmWorkflowAggregateCompletion -Deliverables @(
                [ordered]@{ status = 'applied' },
                [ordered]@{ status = 'blocked' },
                [ordered]@{ status = 'available' }
            )
            $completion.overallStatus | Should -BeExactly 'partially completed'
            $completion.safeDeliverables.Count | Should -Be 2
            $completion.blockedDeliverables.Count | Should -Be 1

            $contradiction = New-DmWorkflowContradiction -Identity 'gate-account' -Accounts @(
                [ordered]@{ identity = 'session-one'; path = 'Sessions/One.md'; version = 'sha256:' + ('c' * 64) },
                [ordered]@{ identity = 'session-two'; path = 'Sessions/Two.md'; version = 'sha256:' + ('d' * 64) }
            )
            $contradiction.relation | Should -BeExactly 'unresolved'
            $contradiction.state | Should -BeExactly 'deferred'
            $contradiction.sourcesUnchanged | Should -BeTrue
        }

        It 'computes aggregate status and emits only direct dependency blockers' {
            $statuses = [ordered]@{
                'preparation' = 'blocked'
                'delivery' = 'available'
            }
            Get-DmWorkflowAggregateStatus -Deliverables @(
                [ordered]@{ status = 'blocked' },
                [ordered]@{ status = 'available' }
            ) | Should -BeExactly 'partially completed'
            Get-DmWorkflowAggregateStatus -Deliverables @([ordered]@{ status = 'blocked' }) | Should -BeExactly 'blocked'

            $direct = Get-DmWorkflowDependencyDiagnostics -DeliverableId 'delivery' `
                -Dependencies @('preparation') -DependencyStatus ([ordered]@{ preparation = 'blocked' })
            $direct.Count | Should -Be 1
            $direct[0].kind | Should -BeExactly 'dependency'
            $direct[0].dependencyId | Should -BeExactly 'preparation'
            $direct[0].dependencyStatus | Should -BeExactly 'blocked'

            $delivery = New-DmWorkflowBlockedItem -Kind deliverable -DeliverableId 'delivery' `
                -CompletionCode 'AMBIGUOUS_CONTEXT' -Message 'The source relationship is ambiguous.'
            $delivery.kind | Should -BeExactly 'deliverable'
            $delivery.completionCode | Should -BeExactly 'AMBIGUOUS_CONTEXT'
        }

        It 'validates operation-specific preparation and preview payload envelopes' {
            $context = @([ordered]@{
                identity = 'adventure'
                path = 'Adventures/Synthetic.md'
                version = 'sha256:' + ('a' * 64)
            })
            $preparation = [ordered]@{
                preparationId = 'sha256:' + ('b' * 64)
                contextInputs = $context
                session = [ordered]@{ identity = 'synthetic-session'; label = 'Synthetic Session' }
                sourceSummary = @([ordered]@{
                    identity = 'adventure'
                    path = 'Adventures/Synthetic.md'
                    role = 'adventure'
                    version = 'sha256:' + ('a' * 64)
                })
                uncertainty = @()
                suggestedDraft = [ordered]@{ status = 'tentative'; sections = @() }
            }
            $result = [ordered]@{
                workflowRequestId = 'synthetic-request'
                stage = 'prepare'
                overallStatus = 'complete'
                deliverables = @([ordered]@{
                    deliverableId = 'preparation'
                    kind = 'preparation'
                    status = 'available'
                    message = 'Tentative draft prepared.'
                    isPartialCompletion = $false
                    preparation = $preparation
                })
                operationResults = @()
                blockedItems = @()
                conflicts = @()
            }
            (Test-DmWorkflowResult -WorkflowResult $result).isValid | Should -BeTrue
            $preparation['unreviewed'] = $true
            (Test-DmWorkflowResult -WorkflowResult $result).isValid | Should -BeFalse

            $preview = [ordered]@{
                previewId = 'sha256:' + ('c' * 64)
                requiresApproval = $true
                targets = @([ordered]@{ identity = 'session-record'; path = 'Sessions/Synthetic.md'; observedVersion = 'sha256:' + ('d' * 64); replacementVersion = 'sha256:' + ('e' * 64); conversionDecision = 'preserve' })
                reviewedVersions = @([ordered]@{ path = 'Sessions/Synthetic.md'; observedVersion = 'sha256:' + ('d' * 64); replacementVersion = 'sha256:' + ('e' * 64); conversionDecision = 'preserve' })
                reviewedDependencyVersions = @()
                proposal = [ordered]@{
                    operation = 'session.recap'
                    scope = 'One explicit session record.'
                    sourceOrReason = @()
                    uncertainty = @()
                    conflicts = @()
                    proposedContent = [ordered]@{ title = 'Synthetic recap' }
                }
            }

            $result.stage = 'preview'
            $result.deliverables[0] = [ordered]@{
                deliverableId = 'recap'
                kind = 'session-record-change'
                status = 'available'
                message = 'Exact preview prepared.'
                isPartialCompletion = $false
                preview = $preview
            }
            (Test-DmWorkflowResult -WorkflowResult $result).isValid | Should -BeTrue
            $preview.proposal['unreviewed'] = 'not in contract'
            (Test-DmWorkflowResult -WorkflowResult $result).isValid | Should -BeFalse
        }

        It 'accepts a complete read-only aggregate result with exact deliverable fields' {
            $result = [ordered]@{
                workflowRequestId = 'synthetic-request'
                stage = 'prepare'
                overallStatus = 'complete'
                deliverables = @([ordered]@{
                    deliverableId = 'delivery'
                    kind = 'handout'
                    status = 'available'
                    message = 'Delivery is ready.'
                    isPartialCompletion = $false
                    audience = 'Synthetic Group'
                    intendedBoundary = 'opening'
                    sourceRefs = @([ordered]@{ identity = 'handout-source'; path = 'Handouts/Opening.md'; version = 'sha256:' + ('a' * 64) })
                    safeContent = 'Safe synthetic content.'
                    safetyVersion = 'sha256:' + ('b' * 64)
                    playerSafety = [ordered]@{
                        kind = 'handout'
                        sourceBoundary = 'opening'
                        checkedVersion = 'sha256:' + ('b' * 64)
                        passed = $true
                    }
                })
                operationResults = @()
                blockedItems = @()
                conflicts = @()
            }
            (Test-DmWorkflowResult -WorkflowResult $result).isValid | Should -BeTrue
        }

        It 'rejects inconsistent aggregate state, partial flags, unsafe player bytes, and merged blocked variants' {
            $result = [ordered]@{
                workflowRequestId = 'synthetic-request'
                stage = 'prepare'
                overallStatus = 'complete'
                deliverables = @([ordered]@{
                    deliverableId = 'preparation'
                    kind = 'preparation'
                    status = 'blocked'
                    message = 'Explicit source required.'
                    isPartialCompletion = $false
                })
                operationResults = @()
                blockedItems = @()
                conflicts = @()
            }
            (Test-DmWorkflowResult -WorkflowResult $result).isValid | Should -BeFalse

            $result.overallStatus = 'blocked'
            $result.blockedItems = @([ordered]@{
                kind = 'dependency'
                deliverableId = 'preparation'
                dependencyId = 'source'
                dependencyStatus = 'blocked'
                completionCode = 'AMBIGUOUS_CONTEXT'
                message = 'Required dependency is blocked.'
            })
            (Test-DmWorkflowResult -WorkflowResult $result).isValid | Should -BeFalse
        }

        It 'requires safe-content bytes to match a passing final-byte safety decision' {
            $result = [ordered]@{
                workflowRequestId = 'synthetic-request'
                stage = 'prepare'
                overallStatus = 'blocked'
                deliverables = @([ordered]@{
                    deliverableId = 'delivery'
                    kind = 'handout'
                    status = 'blocked'
                    message = 'Candidate failed safety review.'
                    isPartialCompletion = $false
                    audience = 'Synthetic Group'
                    intendedBoundary = 'opening'
                    sourceRefs = @([ordered]@{ identity = 'handout-source'; path = 'Handouts/Opening.md'; version = 'sha256:' + ('a' * 64) })
                    safeContent = $null
                    safetyVersion = 'sha256:' + ('b' * 64)
                    playerSafety = [ordered]@{
                        kind = 'handout'
                        sourceBoundary = 'opening'
                        checkedVersion = 'sha256:' + ('b' * 64)
                        passed = $false
                    }
                })
                operationResults = @()
                blockedItems = @()
                conflicts = @()
            }
            (Test-DmWorkflowResult -WorkflowResult $result).isValid | Should -BeTrue
            $result.deliverables[0].safeContent = 'Unsafe partial bytes.'
            (Test-DmWorkflowResult -WorkflowResult $result).isValid | Should -BeFalse
        }

        It 'maps Feature 003 target outcomes to workflow states without mutating wire results' {
            $partial = New-DmResult -Operation 'lore.evolution' -CompletionStatus 'partially completed' `
                -CompletionCode 'WRITE_FAILED' -ChangedTargets @('Lore/Applied.md') `
                -UnchangedTargets @([pscustomobject][ordered]@{ path = 'Lore/Remaining.md'; outcome = 'not attempted' }) `
                -RemainingWork @('Start a fresh cycle.') -ErrorMessage 'A later target was not applied.'
            $before = ConvertTo-DmJcsJson $partial
            $states = ConvertTo-DmWorkflowTargetStates -Result $partial -TargetIdentities ([ordered]@{
                'Lore/Applied.md' = 'lore:applied'
                'Lore/Remaining.md' = 'lore:remaining'
            })
            $states.state | Should -Be @('applied', 'remaining')
            (ConvertTo-DmJcsJson $partial) | Should -BeExactly $before
            {
                ConvertTo-DmWorkflowTargetStates -Result $partial -TargetIdentities ([ordered]@{
                    'Lore/Applied.md' = 'same'
                    'Lore/Remaining.md' = 'same'
                })
            } | Should -Throw

            $unchanged = New-DmResult -Operation 'session.prepare' -CompletionStatus 'complete' `
                -CompletionCode 'NO_CHANGES' -UnchangedTargets @('Sessions/Current.md')
            $states = ConvertTo-DmWorkflowTargetStates -Result $unchanged -TargetIdentities ([ordered]@{
                'Sessions/Current.md' = 'preparation-note'
            })
            $states[0].state | Should -BeExactly 'unchanged'

            $failed = New-DmResult -Operation 'knowledge.judgment' -CompletionStatus 'not completed' `
                -CompletionCode 'WRITE_FAILED' -UnchangedTargets @([pscustomobject][ordered]@{ path = 'Characters/Scout.md'; outcome = 'failed' }) `
                -ErrorMessage 'Target write failed.'
            $states = ConvertTo-DmWorkflowTargetStates -Result $failed -TargetIdentities ([ordered]@{
                'Characters/Scout.md' = 'character:scout'
            })
            $states[0].state | Should -BeExactly 'failed'
        }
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

Describe 'Player delivery request and final-byte safety' {
                BeforeAll {
                    function New-TestPlayerDeliveryRequest {
                        [ordered]@{
                            audience = 'Synthetic Group'
                            intendedBoundary = 'opening-paragraph'
                            sourceRefs = @([ordered]@{
                                identity = 'handout-source'
                                path = 'Handouts/Opening.md'
                            })
                        }
                    }

                    function New-TestPlayerSegment {
                        param(
                            [Parameter(Mandatory)][string]$Content,
                            [Parameter(Mandatory)][string[]]$Decisions,
                            [Parameter(Mandatory)][bool]$WithinBoundary,
                            [bool]$AudienceAuthorized = $true,
                            [bool]$KnowledgeAuthorized = $true,
                            [bool]$ExclusionSafe = $false
                        )
                        [ordered]@{
                            content = $Content
                            decisions = $Decisions
                            withinBoundary = $WithinBoundary
                            audienceAuthorized = $AudienceAuthorized
                            knowledgeAuthorized = $KnowledgeAuthorized
                            exclusionSafe = $ExclusionSafe
                        }
                    }

                    function Get-TestPlayerSafetyDecision {
                        param(
                            [Parameter(Mandatory)]$Request,
                            [Parameter(Mandatory)][string]$Kind,
                            [Parameter(Mandatory)][string]$FinalBytes,
                            [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$CandidateSegments,
                            [Parameter(Mandatory)]$CandidateComplete,
                            [Parameter(Mandatory)]$BoundaryComplete,
                            [string]$SourceVersion
                        )
                        if ([string]::IsNullOrEmpty($SourceVersion)) { $SourceVersion = 'sha256:' + ('a' * 64) }
                        $versionedSourceRefs = @(
                            foreach ($sourceRef in $Request.sourceRefs) {
                                [ordered]@{
                                    identity = $sourceRef.identity
                                    path = $sourceRef.path
                                    version = $SourceVersion
                                }
                            }
                        )
                        Get-DmPlayerSafetyDecision -Request $Request -Kind $Kind -FinalBytes $FinalBytes `
                            -CandidateSegments $CandidateSegments -VersionedSourceRefs $versionedSourceRefs `
                            -CandidateComplete $CandidateComplete -BoundaryComplete $BoundaryComplete
                    }
                }

                It 'validates the exact request, optional knowledge basis, and explicit vault-relative sources' {
                    $request = New-TestPlayerDeliveryRequest
                    (Test-DmPlayerDeliveryRequest -Request $request).isValid | Should -BeTrue

                    $request.knowledgeBasis = @([ordered]@{
                        subjectId = 'character:scout'
                        contentIdentity = 'rumor-of-the-gate'
                        status = 'rumor'
                    })
                    (Test-DmPlayerDeliveryRequest -Request $request).isValid | Should -BeTrue

                    $request.knowledgeBasis[0].status = 'does-not-know'
                    (Test-DmPlayerDeliveryRequest -Request $request).isValid | Should -BeFalse
                    $request = New-TestPlayerDeliveryRequest
                    $request.sourceRefs[0].path = '../Secrets/Truth.md'
                    (Test-DmPlayerDeliveryRequest -Request $request).isValid | Should -BeFalse
                    $request = New-TestPlayerDeliveryRequest
                    $request['previewId'] = 'sha256:' + ('a' * 64)
                    (Test-DmPlayerDeliveryRequest -Request $request).isValid | Should -BeFalse
                }

                It 'excludes removable outside-boundary material and returns exact passing evidence' {
                    $request = New-TestPlayerDeliveryRequest
                    $segments = @(
                        (New-TestPlayerSegment -Content 'The gate opens.' -Decisions @('retain') -WithinBoundary $true),
                        (New-TestPlayerSegment -Content "`n<!-- DM note -->" -Decisions @('exclude') -WithinBoundary $false -ExclusionSafe $true)
                    )
                    $decision = Get-TestPlayerSafetyDecision -Request $request -Kind handout `
                        -FinalBytes "The gate opens.`n<!-- DM note -->" -CandidateSegments $segments `
                        -CandidateComplete $true -BoundaryComplete $true

                    $decision.status | Should -BeExactly 'available'
                    $decision.safeContent | Should -BeExactly 'The gate opens.'
                    $decision.safeContent | Should -Not -Match 'DM note'
                    $decision.sourceRefs[0].path | Should -BeExactly 'Handouts/Opening.md'
                    $decision.PSObject.Properties.Name | Should -Not -Contain 'knowledgeBasis'
                    $decision.playerSafety.Keys | Should -Be @('kind', 'sourceBoundary', 'checkedVersion', 'passed')
                    $decision.playerSafety.checkedVersion | Should -BeExactly $decision.safetyVersion
                    $decision.playerSafety.passed | Should -BeTrue
                    $decision.safetyVersion | Should -Match '^sha256:[0-9a-f]{64}$'
                    $decision.PSObject.Properties.Name | Should -Not -Contain 'targets'
                    $decision.PSObject.Properties.Name | Should -Not -Contain 'previewId'
                    $decision.PSObject.Properties.Name | Should -Not -Contain 'approvalEvidence'
                }

                It 'applies block-over-exclude-over-retain and never returns partial content' {
                    $request = New-TestPlayerDeliveryRequest
                    $segments = @(
                        (New-TestPlayerSegment -Content 'Safe prose.' -Decisions @('retain') -WithinBoundary $true),
                        (New-TestPlayerSegment -Content ' removable note ' -Decisions @('exclude') -WithinBoundary $false -ExclusionSafe $true),
                        (New-TestPlayerSegment -Content 'secret embed' -Decisions @('retain', 'exclude', 'block') -WithinBoundary $true)
                    )
                    $decision = Get-TestPlayerSafetyDecision -Request $request -Kind handout `
                        -FinalBytes 'Safe prose. removable note secret embed' -CandidateSegments $segments `
                        -CandidateComplete $true -BoundaryComplete $true

                    $decision.status | Should -BeExactly 'blocked'
                    $decision.safeContent | Should -BeNull
                    $decision.playerSafety.passed | Should -BeFalse
                    $decision.playerSafety.checkedVersion | Should -BeExactly $decision.safetyVersion
                    $decision.safetyVersion | Should -Match '^sha256:[0-9a-f]{64}$'
                }

                It 'blocks unauthorized or incomplete boundaries and omits evidence when no candidate is evaluable' {
                    $request = New-TestPlayerDeliveryRequest
                    $unauthorized = @(New-TestPlayerSegment -Content 'Unconfirmed secret.' -Decisions @('retain') `
                        -WithinBoundary $true -KnowledgeAuthorized $false)
                    $blocked = Get-TestPlayerSafetyDecision -Request $request -Kind read-aloud `
                        -FinalBytes 'Unconfirmed secret.' -CandidateSegments $unauthorized `
                        -CandidateComplete $true -BoundaryComplete $true
                    $blocked.status | Should -BeExactly 'blocked'
                    $blocked.safeContent | Should -BeNull
                    $blocked.playerSafety.passed | Should -BeFalse

                    $incomplete = Get-TestPlayerSafetyDecision -Request $request -Kind read-aloud `
                        -FinalBytes 'Draft only' -CandidateSegments @() -CandidateComplete $false -BoundaryComplete $false
                    $incomplete.status | Should -BeExactly 'blocked'
                    $incomplete.safeContent | Should -BeNull
                    $incomplete.PSObject.Properties.Name | Should -Not -Contain 'playerSafety'
                    $incomplete.PSObject.Properties.Name | Should -Not -Contain 'safetyVersion'

                    $unverified = Get-TestPlayerSafetyDecision -Request $request -Kind read-aloud `
                        -FinalBytes 'Draft only' -CandidateSegments @() -CandidateComplete 'true' -BoundaryComplete $true
                    $unverified.status | Should -BeExactly 'blocked'
                    $unverified.PSObject.Properties.Name | Should -Not -Contain 'playerSafety'
                }

                It 'binds each evaluated decision to final bytes, sources, boundary, audience, and knowledge basis' {
                    $request = New-TestPlayerDeliveryRequest
                    $segment = @(New-TestPlayerSegment -Content 'A known fact.' -Decisions @('retain') -WithinBoundary $true)
                    $base = Get-TestPlayerSafetyDecision -Request $request -Kind handout -FinalBytes 'A known fact.' `
                        -CandidateSegments $segment -CandidateComplete $true -BoundaryComplete $true

                    $changed = Get-TestPlayerSafetyDecision -Request $request -Kind handout -FinalBytes 'A changed fact.' `
                        -CandidateSegments @(New-TestPlayerSegment -Content 'A changed fact.' -Decisions @('retain') -WithinBoundary $true) `
                        -CandidateComplete $true -BoundaryComplete $true
                    $changed.safetyVersion | Should -Not -BeExactly $base.safetyVersion

                    $request.sourceRefs[0].path = 'Handouts/Changed.md'
                    $changedSource = Get-TestPlayerSafetyDecision -Request $request -Kind handout -FinalBytes 'A known fact.' `
                        -CandidateSegments $segment -CandidateComplete $true -BoundaryComplete $true
                    $changedSource.safetyVersion | Should -Not -BeExactly $base.safetyVersion
                    $changedSourceVersion = Get-TestPlayerSafetyDecision -Request $request -Kind handout -FinalBytes 'A known fact.' `
                        -CandidateSegments $segment -CandidateComplete $true -BoundaryComplete $true -SourceVersion ('sha256:' + ('b' * 64))
                    $changedSourceVersion.safetyVersion | Should -Not -BeExactly $base.safetyVersion

                    $boundaryRequest = New-TestPlayerDeliveryRequest
                    $boundaryRequest.intendedBoundary = 'different-boundary'
                    $changedBoundary = Get-TestPlayerSafetyDecision -Request $boundaryRequest -Kind handout -FinalBytes 'A known fact.' `
                        -CandidateSegments $segment -CandidateComplete $true -BoundaryComplete $true
                    $changedBoundary.safetyVersion | Should -Not -BeExactly $base.safetyVersion

                    $audienceRequest = New-TestPlayerDeliveryRequest
                    $audienceRequest.audience = 'Another Group'
                    $changedAudience = Get-TestPlayerSafetyDecision -Request $audienceRequest -Kind handout -FinalBytes 'A known fact.' `
                        -CandidateSegments $segment -CandidateComplete $true -BoundaryComplete $true
                    $changedAudience.safetyVersion | Should -Not -BeExactly $base.safetyVersion

                    $knowledgeRequest = New-TestPlayerDeliveryRequest
                    $knowledgeRequest.knowledgeBasis = @([ordered]@{
                        subjectId = 'character:scout'
                        contentIdentity = 'known-gate'
                        status = 'known'
                    })
                    $changedKnowledge = Get-TestPlayerSafetyDecision -Request $knowledgeRequest -Kind handout -FinalBytes 'A known fact.' `
                        -CandidateSegments $segment -CandidateComplete $true -BoundaryComplete $true
                    $changedKnowledge.safetyVersion | Should -Not -BeExactly $base.safetyVersion

                    $incompleteBoundary = Get-TestPlayerSafetyDecision -Request $request -Kind handout -FinalBytes 'A known fact.' `
                        -CandidateSegments $segment -CandidateComplete $true -BoundaryComplete $false
                    $incompleteBoundary.safetyVersion | Should -Not -BeExactly $base.safetyVersion

                    $mismatched = Get-TestPlayerSafetyDecision -Request $request -Kind handout -FinalBytes 'Unclassified extra.' `
                        -CandidateSegments $segment -CandidateComplete $true -BoundaryComplete $true
                    $mismatched.status | Should -BeExactly 'blocked'
                    $mismatched.safeContent | Should -BeNull
                    $mismatched.PSObject.Properties.Name | Should -Not -Contain 'playerSafety'
                }
            }
