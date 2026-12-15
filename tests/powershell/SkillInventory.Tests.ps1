Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'TestHarness.psm1') -Force

BeforeAll {
    $script:RepositoryRoot = Get-TestRepositoryRoot
    $script:SkillsRoot = Join-Path -Path $script:RepositoryRoot -ChildPath 'skills'
}

Describe 'Session and lore skill inventory' {
    It 'lists exactly every immediate-child SKILL.md directory and five fixed operation names' {
        $skillDirectories = @(Get-ChildItem -LiteralPath $script:SkillsRoot -Directory |
            Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') } |
            Sort-Object Name)
        $skillDirectories.Name | Should -Be @('article-authoring', 'knowledge-lore-evolution', 'session-preparation', 'session-recap', 'vault-orientation')

        $inventory = Get-Content -LiteralPath (Join-Path $script:SkillsRoot 'README.md') -Raw
        foreach ($name in $skillDirectories.Name) {
            $inventory | Should -Match "\[$name\]"
        }
        $inventoryOccurrences = [regex]::Matches($inventory, '(?m)^\| \[[^]]+\]\([^)]+/SKILL\.md\) \|').Count
        $inventoryOccurrences | Should -Be 5

        $operationContract = Get-Content -LiteralPath (Join-Path $script:SkillsRoot 'vault-orientation\scripts\SessionWorkflow.psm1') -Raw
        foreach ($operation in @('session.prepare', 'session.recap', 'knowledge.judgment', 'lore.evolution', 'player.delivery')) {
            $operationContract | Should -Match ([regex]::Escape($operation))
        }
    }

    It 'requires vault-facing skills to delegate shared safeguards and forbids manifest component fields' {
        foreach ($name in @('vault-orientation', 'article-authoring', 'session-preparation', 'session-recap', 'knowledge-lore-evolution')) {
            $skill = Get-Content -LiteralPath (Join-Path $script:SkillsRoot $name 'SKILL.md') -Raw
            if ($name -ne 'vault-orientation') {
                $skill | Should -Match '(?i)vault|shared|DM|campaign'
            }
        }

        $manifest = Get-Content -LiteralPath (Join-Path $script:RepositoryRoot 'plugin.json') -Raw
        $manifest | Should -Not -Match '"skills"\s*:'
        $manifest | Should -Not -Match '"agents"\s*:'
        $manifest | Should -Not -Match '"mcpServers"\s*:'
    }

    It 'verifies each workflow entry point remains a declared prepare, preview, apply script' {
        foreach ($relative in @(
            'session-preparation\scripts\Invoke-DmSessionPreparation.ps1',
            'session-recap\scripts\Invoke-DmSessionRecap.ps1',
            'knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1'
        )) {
            $script = Get-Content -LiteralPath (Join-Path $script:SkillsRoot $relative) -Raw
            $script | Should -Match "ValidateSet\('prepare', 'preview', 'apply'\)"
        }
    }
}
