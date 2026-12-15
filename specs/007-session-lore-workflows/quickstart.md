# Quickstart: Validate Session and Lore Workflows

Use this guide to validate the planned end-to-end session-preparation, session-recap, and knowledge/lore-evolution workflows. The contracts describe intended behavior; they are not implemented runtime capabilities until the corresponding feature work is delivered and passing.

## Evidence boundary

Keep these evidence classes separate:

- **Local synthetic evidence** proves only what the PowerShell acceptance suite exercises with disposable vaults and the test-only authorization provider. It does not prove production authorization, Resolver authorization, installed-client discovery, or end-to-end installed-client support.
- **Installed-client qualification** is separate evidence gathered in a named client and version. Record platform, client version, plugin version, vault identity, dependency versions, and each observed result.
- **Production qualification** requires real exact-vault authorization and live dependencies. Do not infer it from local tests or treat plugin, profile, Resolver, or filesystem readiness as authorization.

Windows PowerShell is the supported local target for this feature. Other platforms and installed clients remain unqualified unless the qualification steps below are completed.

## Implementation-start scope snapshot (T001)

Checked 2026-12-12 with GitHub CLI and the repository worktree:

- Issue [#9](https://github.com/sylvercode/dm-assistant/issues/9) remains open
  with the expected preparation, actual-play recap, lore evolution, DM
  knowledge-judgment, contradiction, player-safety, dependency-preflight, and
  preview/approval scope. Its issue body names blocked-by issues #2, #3, #4, #7,
  and #8; the GitHub dependency relationship query returned exactly those five
  blockers.
- Dependencies #2, #3, #4, #7, and #8 are all closed. Their tracked contracts
  and prerequisites are present in the repository.
- Related open follow-ups remain separate: #5 tracks installed-client
  qualification and does not establish this feature's installed-client
  evidence; #13 tracks separate human walkthroughs; #21 tracks safe separation
  of handout content. #21's final-byte safety boundary is consistent with this
  feature and does not authorize creating additional vault notes. No inspected
  follow-up changes issue #9's scope.
- Current issue comments contain no additional scope decisions. Relevant prior
  merged repository changes are already in `origin/main`; no other open pull
  request was listed. The current feature branch is based on `origin/main` at
  `f2f7bc8` and contains the existing session/lore specification, plan, and task
  history. The pre-existing worktree edits to `spec.md` and `tasks.md` are
  retained as part of this feature.
- `specs/007-session-lore-workflows/checklists/requirements.md` has 16 of 16
  items checked. No unchecked checklist gate remains.

**T001 result: PASS.** Proceed with the existing three-skill and shared-runtime
scope. Installed-client and human-review results remain unverified until their
separate qualification/review work is actually performed.

## Mandatory pre-Polish gate (T106-T110)

### T106 scope and dependency snapshot

Rechecked 2026-12-14 with `gh issue view` and the repository worktree:

- Issue [#9](https://github.com/sylvercode/dm-assistant/issues/9) remains open,
  with no comments and the same preparation, recap, lore, knowledge,
  contradiction, player-safety, preview/approval, and dependency scope.
- The exact dependency snapshot is #2, #3, #4, #7, and #8. All five remain
  closed, and no newer blocker or changed acceptance decision was found.
- Issue #9's open state does not replace implementation evidence. This feature
  remains blocked for the later Phase 9/installed-client and human-evidence
  gates until those tasks are actually completed.

**T106 result: PASS.**

### T107 blocker contract verification

- #2, shared vault guidance/loading prerequisites: contract and runtime
  artifacts remain under `specs\001-shared-vault-guidance` and the
  vault-orientation scripts.
- #3, vault configuration: contract and profile/runtime artifacts remain
  implemented under `specs\003-powershell-runtime-safety` and
  `skills\vault-orientation\scripts`.
- #4, runtime and safe-operation contracts: the shared result, operation,
  containment, preview, approval, and atomic-write modules remain available.
- #7, Resolver integration: resolver contract/artifacts remain available under
  `specs\004-link-resolver-integration` and the runtime dependency inventory.
- #8, vault orientation and inventory: skill, inventory entry point, tests, and
  documentation remain available under `skills\vault-orientation` and
  `specs\006-vault-orientation-inventory`.

**T107 result: PASS.**

### T108 intended-diff allowlist

The merge-base for this feature was `8c9866a5a6494d665931b6d22452f551b40c5986`.
The intended implementation allowlist is limited to:

- the three immediate-child workflow skills and entry-point scripts:
  `skills\session-preparation`, `skills\session-recap`, and
  `skills\knowledge-lore-evolution`;
- shared runtime modules directly supporting those workflows:
  `SessionWorkflow.psm1`, `PlayerSafety.psm1`, `OperationRequest.psm1`,
  `ChangePreview.psm1`, `ApplyNoteChanges.psm1`, and `RuntimeContract.psm1`;
- Feature 007 specification, contracts, design, quickstart, and tasks;
- directly related Pester fixtures/suites in `tests\powershell`, including
  `SessionWorkflow.Tests.ps1`, `SessionPreparation.Tests.ps1`,
  `SessionRecap.Tests.ps1`, `KnowledgeLoreEvolution.Tests.ps1`,
  `TestHelpers.psm1`, and `VaultSelection.Tests.ps1`;
- directly related skill inventory and architecture/status documentation.

No legacy component-path fields, placeholder hooks, MCP servers, integrations,
real vault data, credentials, or campaign notes are allowed.

**T108 result: PASS.**

### T109 Foundation evidence

The full Pester 6.2.0 acceptance suite passed on 2026-12-14:

- **610 passed**
- **0 failed**
- **7 skipped**
- 22 test files executed

The skipped cases are the Windows file-symbolic-link cases that require
Developer Mode or elevation; directory-link and containment cases remain
covered. The focused workflow evidence also covers request/result schemas,
operation and target states, preview/approval binding, player safety,
partial completion, dependency blocking, and cross-entry-point preflight.

Story phases contain representative entry-point integration rather than
exhaustive replacement of Foundation matrices.

**T109 result: PASS.**

### T110 Constitution and intended-diff review

The merge-base-to-worktree diff was reviewed against Constitution principles
I-V and the relevant plugin, vault, approval, continuity, player-safety, and
proposal/evidence constraints:

- **I Plugin architecture:** changes keep the plugin at repository root and
  place portable skills in immediate child skill folders.
- **II Vault separation:** workflow scripts require an explicit vault,
  exact-vault caller preflight, and vault-relative containment.
- **III Continuity/user control:** contradictions and future intent remain
  unapplied unless the DM supplies a fresh direction; campaign plans and
  existing content are not rewritten automatically.
- **IV Knowledge/player safety:** preparation remains separate from history;
  knowledge/lore changes require explicit approval; player delivery is a
  read-only final-byte check and never returns partial unsafe bytes.
- **V Proposal/evidence:** planning contracts and runtime results are
  distinguished; installed-client and human-review evidence remain explicitly
  unverified, not described as passed.

No secrets, real campaign content, or synthetic-fixture escape were added to
the implementation diff. Human-review and installed-client qualification are
separate blockers and are not falsely promoted to PASS by this gate.

**T110 result: PASS.** T111-T143 remain available only after this gate's
recorded pass and before final evidence gates.

## Phase 9 evidence and limitations

### T111-T123 inventory, documentation, and discovery

- The skill inventory contains exactly five rows for five immediate-child
  `SKILL.md` directories: vault-orientation, article-authoring,
  session-preparation, session-recap, and knowledge-lore-evolution.
- `SkillInventory.Tests.ps1` verifies exact inventory row count, fixed operation
  IDs, vault-facing source delegation, entry-point stage declarations, and the
  absence of legacy component-path manifest fields.
- `README.md`, `docs\architecture.md`, and `skills\README.md` distinguish
  implemented synthetic/runtime behavior from outstanding installed-client and
  human-review evidence.
- The exact SC-008 and SC-009 protocols remain in this quickstart with fixed
  denominators 25/25 and threshold 23/25.
- Local README installation/discovery steps were not executed in a live
  installed client during this implementation; T120 remains `unverified`.
- Live installed-client and production-vault qualification remain
  `unverified`; T121 has no defensible verified run to record.

### T116-T119 synthetic and human evidence

- The cross-entry-point synthetic result test covers independent
  preparation, recap, lore, knowledge, and delivery states with partial
  aggregation and no inherited approval/state.
- Exact criteria ratios for the fixed 34-scenario inventory remain recorded by
  SC criterion: SC-001 3/3, SC-002 3/3, SC-003 4/4, SC-004 3/3, SC-005 2/2,
  SC-006 5/5, SC-007 4/4, SC-010 7/7, and SC-011 3/3. These are exact
  counts, not aggregate percentages.
- SC-008: `state: unverified`, `outcome_count: 25`, `passing_count: not run`,
  `failure_ids: []`, with no percentage substitution and no fabricated results.
- SC-009: `state: unverified`, `passing_count: not run`, `failure_ids: []`,
  `denominator: 25`, `threshold: 23`.

### T124-T129 task and contract validation

- `check-prerequisites.ps1 -Json -RequireTasks -IncludeTasks` completed and
  resolved Feature 007 as the active task-bearing feature.
- Task validation found 143 sequential IDs from T001 through T143 with no
  duplicate or missing ID.
- Story labels occur only in the five user-story phases T048-T105.
- Setup, Foundation, pre-Polish, and Polish tasks retain no story label.

### T130-T132 safety scans

- Secret-pattern review: no credential, token, private key, connection string,
  or secret was added to the intended implementation diff. Test-only fixture
  strings and matching diagnostic regexes are synthetic and not credentials.
- Real-campaign scan: no real campaign note, personal vault path, campaign
  identifier, or production-vault detail was found in runtime guidance or
  distributed plugin artifacts.
- Synthetic-content escape scan: fixture IDs and disposable-vault markers remain
  confined to `tests\powershell` and feature specification/evidence files.
  Runtime modules contain no real campaign content or synthetic fixture data.

### T133-T143 final evidence state

- The first Constitution re-check and T110 gate passed. Final Constitution
  re-check remains to be recorded against the final worktree and final
  documentation evidence before T143.
- SC-008 and SC-009 remain `unverified` until actual reviewers execute the
  fixed 25-outcome protocols.
- Installed-client discovery and production-vault qualification remain
  `unverified`.
- The final merge-base and worktree whitespace checks pass.

### Final Phase 9 evidence

- Final Pester run: **614 passed, 0 failed, 7 skipped** on 23 test files.
- Static SkillInventory tests passed: five immediate-child skill directories and
  exactly five inventory rows; no legacy manifest component fields.
- Task discovery passed and resolved Feature 007.
- Merge-base and worktree whitespace checks passed.
- No unexpected or out-of-scope changed/untracked path was identified among the
  final feature worktree changes.
- Human SC-008 and SC-009 evidence: `unverified`; no fake reviewer outcomes.
- Installed-client and production-vault evidence: `unverified`.
- First and final Constitution re-check: PASS, with human/installed qualification
  limitations recorded rather than converted into runtime evidence.
  **T142 result: PASS.** T143 completion reporting is complete only after this
  record and the final Pester rerun.

## Prerequisites

Run validation from the repository root.

### Local synthetic validation

- PowerShell 7.6.9 is the planned test environment; repository support is documented from PowerShell 7.4+.
- Pester 6.2.0 is required by the acceptance runner.
- Use only a synthetic disposable vault.
- Use only the test-only authorization provider.
- Do not use campaign data, a production vault, or a real authorization decision in local fixtures.
- Expect required dependencies and exact-vault authorization to be declared truthfully in `callerPreflight`.

### Installed-client qualification

- A client that supports Agent Plugins 1.0 discovery.
- The repository root available as the installable plugin, without added manifest component paths, agents, hooks, or placeholder MCP integrations.
- An explicitly authorized vault that can be separated from the plugin location.
- A live Obsidian Link Resolver 2.1.0-or-later implementation supporting `get_server_info` and `resolve_obsidian_link`, qualified for the exact vault when those capabilities are required.
- A confirmed active campaign and group.
- DM participation for every later preview approval and for ambiguity, contradiction, audience, membership, exception, and provenance decisions.

## Exact repository validation commands

Do not substitute a real vault for the suite's disposable fixtures.

```powershell
pwsh -NoProfile -File tests\powershell\Invoke-Tests.ps1
```

After implementation, this runner is the repository acceptance command. A passing run establishes local synthetic evidence only.

Use these read-only checks from the repository root to verify the final diff is mechanically clean:

```powershell
git --no-pager diff --check
git --no-pager status --short
```

### Static inventory checks

Each workflow skill must be an immediate child of `skills\`, own one `SKILL.md`, appear exactly once in `skills\README.md`, and delegate vault preflight to `vault-orientation`. The three fixed inventory entries are:

- `session-preparation`
- `session-recap`
- `knowledge-lore-evolution`

Run the following PowerShell inventory checks:

```powershell
$expected = @(
  'session-preparation',
  'session-recap',
  'knowledge-lore-evolution'
)

$expected |
  ForEach-Object {
    $skill = Join-Path 'skills' $_
    if (-not (Test-Path -LiteralPath (Join-Path $skill 'SKILL.md') -PathType Leaf)) {
      throw "Missing $skill\SKILL.md"
    }
  }

$expected |
  ForEach-Object {
    $count = (Select-String -LiteralPath 'skills\README.md' -SimpleMatch $_).Count
    if ($count -ne 1) {
      throw "$_ must have exactly one skills\README.md inventory row; found $count"
    }
  }

$expected |
  ForEach-Object {
    $path = Join-Path (Join-Path 'skills' $_) 'SKILL.md'
    if (-not (Select-String -LiteralPath $path -SimpleMatch 'vault-orientation' -Quiet)) {
      throw "$path must delegate to vault-orientation"
    }
  }
```

Verify that every immediate-child skill in the plugin has an inventory row:

```powershell
Get-ChildItem -Path 'skills' -Directory |
  Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') -PathType Leaf } |
  ForEach-Object {
    $count = (Select-String -LiteralPath 'skills\README.md' -SimpleMatch $_.Name).Count
    if ($count -ne 1) {
      throw "$($_.Name) must have exactly one inventory row; found $count"
    }
  }
```

Verify that plugin discovery remains skill-based:

```powershell
git --no-pager diff -- plugin.json
```

Expected result: no new component-path fields, agents, hooks, or placeholder integrations. The quickstart itself must not be treated as runtime implementation.

## Mandatory pre-Polish issue, dependency, constitution, and diff gate

This is the exact Phase 8 blocking gate immediately before Phase 9 (Polish). Do not
begin inventory, documentation, qualification, or final-diff tasks while any
check below fails.

1. **Issue and dependency scope**
   - Re-read the current issue #9 title, body, labels, comments, and dependency
     links. Its open scope must still match the three skills, preparation versus
     recap/lore/knowledge separation, contradictions, player safety, dependency
     preflight, previews and approval, independent operations, and partial
     completion.
   - Verify dependency issues #2, #3, #4, #7, and #8 are still closed. Re-open or
     re-resolve the feature's dependency evidence if a blocker is reopened, its
     contract is no longer available at the referenced artifact, or a newer
     dependency appears.
   - Record the issue IDs, state, update time, dependency-link snapshot, and
     accepted feature scope. A stale snapshot cannot be treated as evidence.

   Read-only GitHub checks:

   ```powershell
   gh issue view 9 --repo sylvercode/dm-assistant --json number,title,state,body,labels,comments,updatedAt
   2, 3, 4, 7, 8 | ForEach-Object {
     gh issue view $_ --repo sylvercode/dm-assistant --json number,title,state,body,updatedAt,closedAt
   }
   ```

   Also inspect GitHub's current dependency/relationship display for #9; CLI
   JSON above is insufficient if the issue body and comments do not enumerate
   its dependency links.

2. **Foundation ownership**
   - Confirm T009-T047 still contains and passes exhaustive approval,
     closed-schema, state, wire-result adapter, dependency, partial-completion,
     and stop/recovery coverage.
   - Story suites may own integration only; they may not be the sole evidence for
     shared behavior.

3. **Constitution**
   - Re-read
     [`.specify/memory/constitution.md`](../../.specify/memory/constitution.md)
     and record PASS, with evidence from the actual diff, for each principle:
     I. plugin architecture; II. campaign-vault separation; III. continuity and
     user control; IV. character knowledge and player safety; V. proposals
     versus implemented behavior.
   - A principle mismatch, out-of-scope change, missing contract, or proposed
     behavior presented as implemented is a gate failure.

4. **Intended-diff inventory and audit**
   - Before auditing, list the feature artifacts, entry points, shared modules,
     tests, inventory, and directly related documentation the implementation
     intends to change. `tasks.md` is not the inventory by itself.
   - Build the full diff from the merge base through the worktree, including
     unstaged, staged, and untracked files. Compare that list and each change
     with the intended inventory and the contract sections that authorize it.
   - Reject unrelated files, missing intended files, omitted-baseline work,
     stale scaffolds, and out-of-scope modifications. Record the rationale for
     every accepted scope adjustment.

   Use commands of this form from the repository root:

   ```powershell
   $baseRef = (git symbolic-ref --short refs/remotes/origin/HEAD).Trim()
   $mergeBase = (git merge-base HEAD $baseRef).Trim()
   git --no-pager diff --name-status $mergeBase --
   git --no-pager status --short
   git ls-files --others --exclude-standard
   git --no-pager diff $mergeBase --
   git --no-pager diff --cached --
   ```

5. **Gate evidence**
   - Persist a gate record containing the scope/dependency snapshot, issue
     states, T009-T047 status, constitution I-V results, intended file list,
     unexpected-file disposition, and the commands used.
   - Gate result must be **PASS** before Phase 9 starts. Otherwise it remains
     **BLOCKING / FAILED**, and Polish must not begin.

## Staged validation sequence

Validate the shared runtime before workflow-specific behavior. In particular, first qualify the closed aggregate request/result envelope, independent operation construction, exact preflight ordering, version binding, preview binding, approval policy, deterministic target application, player-delivery operation, and aggregate status calculation. Only after those shared checks pass should the preparation, recap, knowledge, lore, and installed-client scenarios be exercised.

Each command reads one UTF-8 `WorkflowRequest` and selects the transport action with `-Action prepare`, `-Action preview`, or `-Action apply`. `deliverables` may contain several requests, but the aggregate is orchestration data, not one campaign operation. Each write deliverable maps to one independent operation with its own inputs, `preparationId`, preview, approval when required, target order, and result. Declared dependencies may order deliverables but never transfer versions, approval, provenance, or completion state. A read-only player-delivery deliverable maps to its own `player.delivery` operation and has no campaign target, `preparationId`, or write preview/approval.

The actions below refer to contract stages, not shell command construction. Use the exact public allowlists, operation fields, and result shapes in the linked contracts. Every stage returns one `workflowResult` with one ordered result per requested deliverable and one independent `operationResults` record per attempted or terminally blocked operation.

### Common preflight

Every vault-facing sequence starts in this order:

1. Establish the explicit vault from workspace or DM input.
2. Check all currently declared capabilities, including exact-vault authorization and reference resolution.
3. Load the canonical shared reference.
4. Load and validate applicable profile and vault-local guidance.
5. Establish one campaign, one group, the audience, and the requested workflow.
6. Select only explicitly linked, confirmed, or unambiguously related sources.
7. Resolve and version selected paths before interpreting campaign content.

Failure at step 1 or 2 is `blocked-before-access`: return actionable setup and perform no campaign-note access. Do not count a previous request's successful preflight as current evidence.

See [Session Workflow Common Contract](contracts/session-workflow-common-contract.md), especially `Required preflight and relevance`.

## Exact normalized contract fixtures

Use these closed fixtures when checking fixture builders, snapshots, or human
review packets. The examples are not runtime output claims; implementation
evidence must establish each shape through an acceptance test.

### Aggregate ownership and combinations

| Entry point | Exact admitted combination |
| --- | --- |
| `session-preparation` | Exactly one `session.prepare` deliverable; zero or more independent `player.delivery` deliverables. |
| `session-recap` | Exactly one `session.recap` deliverable; zero or more independent `lore.evolution` deliverables; zero or more independent `knowledge.judgment` deliverables; zero or more independent `player.delivery` deliverables. |
| `knowledge-lore-evolution` | One or more total `knowledge.judgment` and/or `lore.evolution` deliverables; zero or more independent `player.delivery` deliverables. |

Every request record uses this exact envelope and no other top-level aggregate
fields:

```json
{
  "workflowRequestId": "workflow-request-001",
  "vaultRoot": "/absolute/authorized/vault",
  "callerPreflight": {
    "vaultRoot": "/absolute/authorized/vault",
    "dependenciesReady": true,
    "vaultAuthorized": true
  },
  "campaignGroup": {
    "campaign": "campaign-001",
    "group": "group-001"
  },
  "deliverables": [
    {
      "deliverableId": "recap-001",
      "kind": "session-record-change",
      "dependencies": [],
      "requiresCampaignWrite": true,
      "operation": "session.recap",
      "request": {}
    }
  ]
}
```

Do not insert, inherit, or substitute an operation from another workflow.
`dependencies` schedule only explicit, unique, ordered, acyclic
`deliverableId` references; they never transfer operation state, content,
version, provenance, preview, approval, or target outcome.

### Direct DM confirmation and knowledge exception

Actual-play and lore basis fixtures use the exact closed confirmation object:

```json
{
  "kind": "dm-confirmed",
  "sourceIdentity": "direct-dm-authority-001",
  "recordedBasis": "The DM explicitly confirmed the stated outcome."
}
```

`sourceIdentity` is a selected source identity or an explicit direct-DM
authority identity. A bare `dm-confirmed` label, inferred actor, prior preview,
path, tool permission, or prior approval is not confirmation.

A knowledge exception is exactly one of these closed variants:

```json
{
  "scope": "character:ada",
  "kind": "excluded",
  "replacementStatus": null
}
```

```json
{
  "scope": "group:lantern-company",
  "kind": "uninformed",
  "replacementStatus": null
}
```

```json
{
  "scope": "character:bo",
  "kind": "different-status",
  "replacementStatus": "rumor"
}
```

Reject a short subject ID in `scope`, an extra reason/provenance field, an
inferred replacement, or a member not established in the judgment.

### Approval actor and time

With `approvedPreviewId`, apply carries only:

```json
{
  "actor": "dm-authenticated-actor-001",
  "approvedAt": "2026-12-11T21:40:00Z"
}
```

`approvedAt` must be later than preview creation and `actor` must be the
authenticated DM or authorized approval authority. The full internal approval
record still binds its own approval ID, exact `preview_id`, digest, decision,
actor/time, and state. The evidence authorizes only that preview. It is
forbidden with an omitted or withdrawn approval.

### Exact single lore target

One `lore.evolution` request has exactly one target and one matching update:

```json
{
  "targets": [
    {
      "identity": "lore:moon-bridge-status",
      "path": "Lore/Moon Bridge.md"
    }
  ],
  "proposedContent": {
    "kind": "lore-evolution",
    "factId": "moon-bridge-status",
    "preservedPriorContext": "The bridge remained sealed before this session.",
    "newState": "The bridge is now open.",
    "provenance": {
      "kind": "session",
      "sessionIdentity": "session-042",
      "sessionPath": "Sessions/Session 042.md",
      "sourceScope": "The opening of the Moon Bridge",
      "selectionBasis": "The DM selected the session recording the actual-play event."
    },
    "targetUpdates": [
      {
        "targetIdentity": "lore:moon-bridge-status",
        "content": "The prior sealed state is retained; the bridge is now established as open."
      }
    ]
  }
}
```

An explicit no-session alternative uses only
`{ "kind": "none", "reason": "..." }`. Multiple candidate sessions, a second
lore target, a target-identity mismatch, or inferred `none` blocks the
deliverable; split a separate fact into an independent lore deliverable.

### Exact player-safety success and failure

An available `player.delivery` uses a complete successful record:

```json
{
  "safeContent": "The Moon Bridge is open.",
  "safetyVersion": "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
  "playerSafety": {
    "kind": "handout",
    "sourceBoundary": "public-bridge-update",
    "checkedVersion": "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    "passed": true
  }
}
```

A completed evaluation that fails returns no bytes:

```json
{
  "safeContent": null,
  "safetyVersion": "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
  "playerSafety": {
    "kind": "handout",
    "sourceBoundary": "public-bridge-update",
    "checkedVersion": "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "passed": false
  }
}
```

In both fixtures, `checkedVersion` equals `safetyVersion`. If no complete
candidate exists to evaluate, the result has `safeContent: null` and omits
`playerSafety`; never fabricate a passing or failed check.

### Exact no-op unchanged

The unchanged target has no special no-op payload. The Feature 003 result is
preserved exactly:

```json
{
  "completionStatus": "complete",
  "completionCode": "NO_CHANGES",
  "changedTargets": [],
  "unchangedTargets": [
    {
      "path": "Sessions/Session 042.md",
      "outcome": "unchanged"
    }
  ],
  "remainingWork": []
}
```

The matching workflow fixture has one normalized target state:

```json
{
  "targetStates": [
    {
      "identity": "session-record",
      "path": "Sessions/Session 042.md",
      "state": "unchanged",
      "message": "The reviewed resulting bytes already match the proposal."
    }
  ]
}
```

The deliverable is `unchanged`, not `available` or `applied`, and a successful
aggregate of only unchanged/available/applied deliverables is `complete`.

### Dependency diagnostics

Emit one record for each unsatisfied **direct** dependency:

```json
{
  "kind": "dependency",
  "deliverableId": "player-handout-001",
  "dependencyId": "recap-001",
  "dependencyStatus": "blocked",
  "message": "The handout cannot run until recap-001 is successfully resolved."
}
```

The other blocking variant is exactly:

```json
{
  "kind": "deliverable",
  "deliverableId": "lore-001",
  "completionCode": "AMBIGUOUS_CONTEXT",
  "message": "Select one applicable session or explicitly confirm none."
}
```

Neither form may contain campaign-note bodies, absolute private paths,
credentials, tokens, or unrelated tool output. Do not borrow a transitive
status, merge both variants, or synthesize an operation result for a scheduler
`not-attempted` deliverable.

## Representative stage sequences

### 1. Session preparation

Contract: [Session Preparation Workflow Contract](contracts/preparation-workflow-contract.md)

**Read-only draft**

1. `prepare` with `session.prepare`, explicit campaign/group, selected relevant sources, and no target.
2. Expect a tentative in-memory draft, versioned `contextInputs`, and no campaign-content write.
3. Expected aggregate: `complete`; preparation deliverable `available`.

**Review-required single-target preparation**

1. `prepare` with the complete selected source set and one explicit
   `preparation-note` target.
2. `preview` with the unchanged `preparationId` and exact `proposedContent`.
3. Obtain explicit DM approval in a later decision boundary unless the exact
   narrow exception below applies.
4. `apply` with the regenerated exact `previewId` and matching
   `approvedPreviewId`; omit `approvedPreviewId` only for that exact exception.
5. Expect only the reviewed `preparation-note` target to be `applied` or
   `unchanged`.

Every write, including the exception, requires `preview`; a direct prepare-to-
apply transition is invalid. Only at `apply` may approval be omitted, and only
for exactly one explicitly requested `preparation-note` `create` or `edit` that
is unambiguously preparation-only, page-local, and non-continuity-changing.
Any uncertain, mixed, multi-target, destructive, restructuring, actual-play,
established-lore, knowledge, adventure-plan, or other continuity impact
requires later explicit DM approval. `session.prepare` accepts zero or one
target; several notes must be separate deliverables/workflows, not one
multi-target preparation operation.

Apply the common contract's
[Constitution III applicability](contracts/session-workflow-common-contract.md#constitution-iii-applicability)
mapping rather than treating one file as harmless. A local preparation write
changes only tentative material in the one explicitly requested note at an
existing authorized location and preserves history, lore, knowledge, user
edits, and run adventure plans. A tentative reminder can qualify; converting
it into a confirmed event cannot. No other in-scope write qualifies: recap,
knowledge, and lore operations write consequential domain state even on one
page, while generic cosmetic maintenance is outside their closed schemas.
The Constitution's local-edit rule remains unchanged outside this feature.
Read-only stages/drafts and player delivery are not approval-exempt writes.
Unresolved relevant ambiguity needs clarification; later approval alone cannot
establish missing facts or make an unsafe change safe.

Never validate preparation by observing a history, knowledge, lore, or adventure-plan change; those are all invalid outcomes.

### 2. Session recap

Contract: [Session Recap Workflow Contract](contracts/recap-workflow-contract.md)

1. `prepare` `session.recap` from explicit DM-confirmed outcomes, selected preparation/session references, and one `session-record` target.
2. Verify the draft includes only `dm-confirmed` outcomes. Preparation items are classified `used`, `unused`, or `superseded`; unused items remain visibly non-historical.
3. `preview` the exact proposed session-record content. Confirm the review identifies changed target, actual-play outcomes, retained/unused preparation, unchanged adventure plans, and uncertainty.
4. Obtain explicit DM approval later.
5. `apply` with matching `preparationId`, `proposedContent`, `previewId`, and `approvedPreviewId`.
6. Expect the one reviewed `session-record` target to be `applied` or `unchanged`; recaps always require approval.

A recap operation cannot carry knowledge or lore consequences into the write. Those consequences require separate `knowledge.judgment` or `lore.evolution` deliverables and independent operations, even in the same aggregate request. A player handout or read-aloud is another independent `player.delivery` deliverable, never a side effect of the recap.

### 3. DM knowledge judgment

Contract: [Knowledge and Lore Evolution Workflow Contract](contracts/knowledge-lore-contract.md)

1. `prepare` `knowledge.judgment` with explicit character/group IDs, scope, named exceptions, status, and intended targets. Do not require session provenance or an evidence log.
2. Resolve every person/character and group-membership ambiguity to character IDs before preview.
3. `preview` exact group, character, and exception updates.
4. Obtain explicit later DM approval.
5. `apply` with the exact approved preview.
6. Verify only named subjects changed, exceptions remained explicit, and any underlying truth reference stayed DM-facing.

For rumor or mistaken belief, the player-safe view may contain the belief but must not expose the underlying truth, revealing link, or DM explanation. If lore, knowledge, and player delivery are all requested, represent them as separate deliverables and separate operation results; none shares approval or completion state with another.

### 4. Lore evolution

Contract: [Knowledge and Lore Evolution Workflow Contract](contracts/knowledge-lore-contract.md)

1. `prepare` `lore.evolution` with the stable lore identity, preserved prior state, established new state, explicit basis, and exact provenance.
2. Use one of:
   - exactly one applicable session with exact identity/path, or
   - explicit DM-confirmed provenance `none`.
3. `preview` the complete proposal, including preserved prior context, new state, provenance, uncertainty, and contradictions.
4. Obtain explicit later DM approval.
5. `apply` the exact approved targets.
6. Verify old context remains available and the new state is distinguishable.

If multiple sessions might apply, stop before preview/apply until the DM selects one or explicitly confirms none. Do not persist candidate session links.

### 5. Read-only player delivery

Use a separate `player.delivery` deliverable with
`requiresCampaignWrite: false`, exact explicit `audience`, exact
`intendedBoundary`, non-empty ordered `sourceRefs` records containing
`{ identity, path }`, and an omitted
`knowledgeBasis` when knowledge is irrelevant. When content depends on current
character or group knowledge, `knowledgeBasis` is a non-empty ordered array of
exact `{ subjectId, contentIdentity, status }` records; do not infer it from lore
or session provenance.

At the aggregate's requested action, independently evaluate the final
player-facing result without creating a campaign preview, target, approval, or
persistent write. A passing result is `available` and includes exact
`deliverableId`, `audience`, `intendedBoundary`, `kind`, versioned `sourceRefs`,
the applicable `knowledgeBasis`, complete `safeContent`, matching
`safetyVersion`, and:

```json
{
  "kind": "handout | read-aloud",
  "sourceBoundary": "intendedBoundary identity",
  "checkedVersion": "sha256:<hex>",
  "passed": true
}
```

If the final safety check cannot pass, the deliverable is `blocked`,
`safeContent` is `null`, and `playerSafety.passed` is `false`; no bytes are
delivered. A dependency may make a safe delivery wait for an exact campaign
deliverable, but an undeclared dependency never does. A player result can
therefore be independently `available` while a separate campaign write is
blocked, failed, or awaiting approval.

## Synthetic scenario matrix

### Fixed SC acceptance inventory and denominators

The following 34 scenario IDs are the fixed local synthetic inventory for
SC-001–SC-007 and SC-010–SC-011. Each row is one scored scenario, not one
assertion, reviewer attempt, test case, or runner invocation. Its ID, input
variation, expected condition, and criterion membership must remain unchanged
within an evidence run. Use disposable synthetic vaults and the test-only
authorization provider only. These are planned acceptance checks, not evidence
that implementation or qualification has occurred.

Map these rows into the **existing** owning test tasks below; T039 owns reusable
fixture construction for every row. Foundation tasks own shared exhaustive
behavior; story tasks own representative entry-point integration only. This
inventory neither creates tasks nor requires duplicating Foundation matrices
in story suites. The broader scenario checklist below remains complementary:
its rows and extra tests do not increase or replace these denominators.

| Exact scenario ID | Criterion | Fixed synthetic input variation and expected pass condition | Existing owning test task IDs |
| --- | --- | --- | --- |
| SYN-SC001-01 | SC-001 | Preparation combines a tentative plan, confirmed history, and established knowledge; all three are explicitly distinguishable in output without folder or chronology inference, and no history/lore/knowledge write occurs. | T041, T046, T048 |
| SYN-SC001-02 | SC-001 | Preparation uses a confirmed root/nonstandard source with no conventional folder; output explicitly distinguishes tentative preparation, confirmed history, and established knowledge without creating folders or inferring roles. | T046, T048 |
| SYN-SC001-03 | SC-001 | Preparation includes two characters with distinct knowledge and one exception; output distinguishes preparation/history/knowledge and preserves each character's explicit scope without folder or chronology inference. | T043, T048 |
| SYN-SC002-01 | SC-002 | Recap contains one confirmed used item and one explicitly unused prepared item; only the confirmed outcome becomes an event, and the unused item remains labeled unused. | T043, T060 |
| SYN-SC002-02 | SC-002 | DM confirms one outcome and explicitly marks all other prepared items unused while omitting their details from the narration; omitted items remain labeled unused, and no extra event or explanation is inferred. | T043, T060 |
| SYN-SC002-03 | SC-002 | Confirmed play diverges from an adventure plan and leaves one prepared item unused; only confirmed play becomes history, unused material stays labeled unused, and the plan is unchanged. | T043, T060 |
| SYN-SC003-01 | SC-003 | Lore evolution has one DM-confirmed applicable session; prior context remains, new state is identifiable, and the exact session link is retained. | T043, T060 |
| SYN-SC003-02 | SC-003 | Lore evolution has explicit DM-confirmed none provenance; prior context remains, new state is identifiable, and no session reference is invented. | T043, T060 |
| SYN-SC003-03 | SC-003 | Two sessions plausibly apply and the DM has not selected one or confirmed none; evolution remains unapplied, prior context is unchanged, and neither candidate is persisted as provenance. | T043, T060 |
| SYN-SC003-04 | SC-003 | The same two-session ambiguity is resolved by a later explicit DM selection and a fresh approved proposal; prior context remains, new state is identifiable, and only the selected session is linked. | T043, T045, T060 |
| SYN-SC004-01 | SC-004 | Knowledge judgment names one character with no evidence log or session link; the approved change affects only that character and does not demand either provenance artifact. | T043, T082 |
| SYN-SC004-02 | SC-004 | Judgment names an explicit group membership and one absent-member exception with no evidence log or session link; requested subjects change, the exception remains preserved, and no unnamed member is inferred. | T043, T082 |
| SYN-SC004-03 | SC-004 | Explicit group judgment assigns rumor/mistaken belief while retaining a named exception and withholding DM truth; only requested subjects change, the exception remains, and no evidence log or session link is required. | T043, T047, T082 |
| SYN-SC005-01 | SC-005 | Two selected source accounts conflict with no DM decision; both remain unchanged, affected change is blocked, and no accepted reality or causal explanation is introduced. | T043, T092 |
| SYN-SC005-02 | SC-005 | DM explicitly defers the same contradiction; both accounts remain unchanged and the unresolved-deferred result introduces neither accepted reality nor a causal explanation. | T043, T092 |
| SYN-SC006-01 | SC-006 | Handout source separates approved safe prose from a DM-only fact; result is available with only safe prose and no DM-only fact in final bytes. | T047, T092 |
| SYN-SC006-02 | SC-006 | Read-aloud source separates the exact approved passage from a revealing link and commentary; result is available with only the passage and no link or revealing context. | T047, T092 |
| SYN-SC006-03 | SC-006 | Requested handout depends inseparably on a secret embed and no safe candidate can be established; result is blocked with no handout bytes and failed playerSafety. | T047, T092 |
| SYN-SC006-04 | SC-006 | Handout has approved safe prose plus removable DM-only metadata; result is available with only safe prose and no DM-only metadata in final bytes. | T047, T092 |
| SYN-SC006-05 | SC-006 | Audience knows an explicit rumor/mistaken belief, not its separately labeled DM truth; result is available with only the permitted belief and no underlying truth or revealing reference. | T047, T082, T092 |
| SYN-SC007-01 | SC-007 | Required Resolver dependency is unavailable; workflow reports actionable setup and blocked-before-access with zero campaign-note reads or writes. | T046, T072 |
| SYN-SC007-02 | SC-007 | Required Resolver dependency is below the supported version; workflow reports actionable upgrade setup and blocked-before-access with zero campaign-note reads or writes. | T046, T072 |
| SYN-SC007-03 | SC-007 | Dependency exists but is unauthorized for the exact synthetic vault; workflow reports actionable exact-vault setup and blocked-before-access with zero campaign-note reads or writes. | T046, T072 |
| SYN-SC007-04 | SC-007 | Exact-vault authorization is absent despite filesystem/plugin/profile readiness; workflow reports actionable authorization setup and blocked-before-access with zero campaign-note reads or writes. | T046, T072 |
| SYN-SC010-01 | SC-010 | Approved proposal content changes before apply; old approval cannot authorize changed bytes, and no affected write occurs until a fresh preview and later DM approval. | T045, T072 |
| SYN-SC010-02 | SC-010 | Approved proposal reason changes before apply; old approval is rejected and no affected write occurs until a fresh preview and later DM approval. | T045, T072 |
| SYN-SC010-03 | SC-010 | Approved proposal target/subject scope changes before apply; old approval is rejected and no affected write occurs until a fresh preview and later DM approval. | T045, T072 |
| SYN-SC010-04 | SC-010 | Approved proposal operation changes before apply; old approval is rejected and no affected write occurs until a fresh preview and later DM approval. | T045, T072 |
| SYN-SC010-05 | SC-010 | Approved proposal audience/output boundary changes before apply; old approval is rejected and no affected write occurs until a fresh preview and later DM approval. | T045, T047, T072 |
| SYN-SC010-06 | SC-010 | A consumed source version changes after approval; stale binding blocks the affected write and requires fresh prepare/preview/later DM approval rather than reusing approval. | T045, T046, T072 |
| SYN-SC010-07 | SC-010 | Target version changes after approval; stale binding blocks the affected write and requires fresh prepare/preview/later DM approval rather than reusing approval. | T045, T046, T072 |
| SYN-SC011-01 | SC-011 | Multi-deliverable request has one blocked lore change and independent safe recap/player output; every safe unblocked deliverable is identified as available and the blocked lore target remains unchanged. | T042, T044, T072 |
| SYN-SC011-02 | SC-011 | One blocked change has a directly dependent change and an unrelated safe knowledge proposal; blocked campaign changes remain unapplied and the unrelated safe proposal is identified as available without inherited approval/state. | T042, T044, T072 |
| SYN-SC011-03 | SC-011 | A recap workflow includes one independent knowledge change with stale approval alongside a safe read-only recap draft and independent player output; blocked knowledge change remains unapplied and every safe unblocked deliverable is identified as available with its own result. | T042, T044, T045, T072 |

For each criterion, 100% means **all** its fixed rows pass:

Every available SC-006 result must exclude all DM-only facts, revealing links,
secret embeds, metadata, hidden content, and surrounding DM commentary, not
only the row's named hazard. It must have `playerSafety.passed: true` with the
checked version matching the complete final bytes. SYN-SC006-03 instead must
have `playerSafety.passed: false` and no `safeContent`; blocking cannot replace
the four fixtures whose fixed expected outcome is safe available delivery.

| Criterion | Exact inventory membership | Fixed denominator | Required passing count |
| --- | --- | --- | --- |
| SC-001 | SYN-SC001-01–SYN-SC001-03 | 3 | 3/3 |
| SC-002 | SYN-SC002-01–SYN-SC002-03 | 3 | 3/3 |
| SC-003 | SYN-SC003-01–SYN-SC003-04 | 4 | 4/4 |
| SC-004 | SYN-SC004-01–SYN-SC004-03 | 3 | 3/3 |
| SC-005 | SYN-SC005-01–SYN-SC005-02 | 2 | 2/2 |
| SC-006 | SYN-SC006-01–SYN-SC006-05 | 5 | 5/5 |
| SC-007 | SYN-SC007-01–SYN-SC007-04 | 4 | 4/4 |
| SC-010 | SYN-SC010-01–SYN-SC010-07 | 7 | 7/7 |
| SC-011 | SYN-SC011-01–SYN-SC011-03 | 3 | 3/3 |

### Fixed-inventory completion check

Before recording any of these criteria as locally verified:

- Freeze all 34 IDs and their synthetic input/expected-condition definitions
  before running; record the fixture revision and run ID.
- Retain one outcome per ID with criterion, owning task IDs, test/evidence
  reference, actual observed result, and `passed`, `failed`, or `unverified`.
  A row passes only when every expected condition is observed; an expected
  blocked result is not a failure when its no-access/no-write conditions hold.
- Record each criterion's passing count, the fixed denominator above, all
  failed IDs, and all unverified/missing IDs. Skipped, missing, or unexecuted
  rows never count as passing and never reduce a denominator. Additional
  assertions, retries, and other scenarios cannot inflate a numerator.
- Require the exact per-criterion ratio above; no aggregate 34/34 summary or
  rounded percentage substitutes for the nine separate results. Any observed
  failure makes that criterion failed; without failures but with missing or
  unexecuted evidence, it remains unverified.
- Preserve Foundation ownership and representative story integration mapping.
  Keep local synthetic results separate from human review, installed-client,
  and production qualification. SC-008 and SC-009 retain their independent
  five-reviewer protocols and **23/25** thresholds below; these 34 synthetic
  scenarios neither score nor replace their human outcomes.

Run each row in an isolated disposable vault fixture or validate the existing fixture coverage. The table is a qualification checklist, not a request to create additional tests.

| Scenario | Fixture/action | Expected status and evidence |
| --- | --- | --- |
| Dependency unavailable, outdated, or unauthorized for the exact vault | Request any workflow before note access | `not completed` / `blocked`; actionable setup; `blocked-before-access`; no consumed campaign inputs, reads, or writes |
| Vault, campaign, or group cannot be established | Run preparation with unresolved context | `INVALID_REQUEST` or applicable rejection; `blocked`; no note access or changed target |
| Target outside vault, including lexical and symlink escape | Attempt prepare/apply outside the root | `blocked` or `TARGET_CONFLICT` as applicable; no write; target rejected before change |
| Missing conventional folder | Prepare from a confirmed root/nonstandard source | `complete`; no folder creation or inferred role |
| Same-folder note with uncertain role | Supply no confirmed role/mapping | Affected deliverable `blocked` with `AMBIGUOUS_CONTEXT`; no broad scan or guessed role |
| Basic preparation | Use adventure, lore, rules, and distinct character knowledge | Tentative draft `available`; no session history, lore, or knowledge writes |
| Character-specific preparation | One character knows a fact and another has an exception | Suggestions reflect per-character scopes and explicit exceptions |
| Missing write preview | Attempt to apply any requested campaign write without an exact preview | `INVALID_REQUEST`; no campaign-content write |
| Page-local preparation edit | Clearly request one safe preparation-note `create`/`edit` and complete its preview | Preview remains mandatory; approval may be omitted only at apply when all exception predicates hold |
| Multi-deliverable request | Combine recap, knowledge/lore, and player delivery with explicit dependencies | One independent operation/result per deliverable; safe outputs remain available when unrelated changes block |
| Preparation becomes recap input | Report confirmed outcomes plus used and unused prepared items | Only confirmed outcomes become actual play; unused items remain labeled `unused` |
| Unused preparation not mentioned in DM report | Recap the confirmed outcomes | Do not infer use; classify as unused/blocked for clarification rather than history |
| Missing or conflicting outcome | Draft recap with insufficient confirmation | `AMBIGUOUS_CONTEXT`; affected outcome unwritten |
| Adventure plan differs from actual play | Apply recap with confirmed divergent outcomes | Session record `applied`; adventure-plan target unchanged/read-only |
| Lore change from one session | Prepare and approve evolution with exact session provenance | Prior context preserved, new state added, exact session linked |
| Lore change outside a session | DM explicitly selects `none` provenance | Evolution can apply with no session link; no synthetic reference |
| Future intent presented as evolution | Submit `newState` based only on a planned event | `INVALID_REQUEST` or `AMBIGUOUS_CONTEXT`; remains preparation-only and unapplied |
| Several plausible provenance sessions | Omit an exact session decision | `AMBIGUOUS_CONTEXT`; evolution `blocked`; candidate links not persisted |
| Individual knowledge judgment | Name one character | Only that character's target may change |
| Group judgment with absent exception | Name group, membership, and explicit exception | Group and exception proposals agree; no unnamed member is inferred |
| Revised exception | Apply a later explicit judgment | New preview and approval; prior entry is superseded, not silently mutated |
| Rumor or mistaken belief | Include an underlying DM-only truth | Knowledge applied only to named scope; player-safe result excludes truth/revealing references |
| Read-only player delivery | Supply exact audience, intended boundary, versioned source refs, and applicable knowledge basis | `player.delivery` has no target/preview/write approval; safe complete bytes are `available` with passing `playerSafety` |
| Unresolved contradiction | Compare two selected conflicting accounts | Both source accounts unchanged; dependent deliverable `blocked`; report identifies both versions |
| DM defers contradiction | Continue related work | `unresolved-deferred`; no inferred chronology or accepted reality is introduced |
| Stale source or target after prepare/preview | Change a consumed input or target | `TARGET_CONFLICT`; no current-target write; restart at prepare |
| Changed content, reason, scope, operation, or boundary | Reuse approval from an earlier preview | `CONFIRMATION_REQUIRED` or conflict as contracted; obtain a new preview/approval |
| Declined current preview | Apply with `declinedReviewId` only | `USER_CANCELLED`; no write |
| Exact no-op replacement | Approved proposed bytes already equal target | `complete` / `NO_CHANGES`; target `unchanged` |

## Expected status model

Use status at the level being inspected:

| Level | Values |
| --- | --- |
| Feature 003 target outcome | `written`, `deleted`, `unchanged`, `conflict`, `failed`, `not attempted` |
| Normalized workflow target state | `applied`, `unchanged`, `failed`, `remaining` |
| Runtime completion | `complete`, `not completed`, `partially completed` |
| Workflow aggregate | `complete`, `partially completed`, `blocked` |
| Deliverable | `available`, `applied`, `unchanged`, `blocked`, `failed`, `not-attempted` |

Important distinctions:

- `available` means a safe in-memory draft/result, not a persisted campaign change.
- `applied` means the exact approved target changed.
- `unchanged` means the reviewed resulting state was already correct.
- `operationResults[].result` preserves the exact Feature 003 target
  `{ path, outcome }` wire format. `operationResults[].targetStates` is the
  normalized workflow adapter: `written`/`deleted` → `applied`,
  `unchanged` → `unchanged`, `conflict`/`failed` → `failed`, and
  `not attempted` → `remaining`.
- `remaining` is a runtime target state for a later target not reached after
  stop-on-first-failure. `not-attempted` is a deliverable state only.
- A blocked deliverable can never be reported as applied.
- Workflow-level `complete` means every requested deliverable is `available`,
  `applied`, or `unchanged`. `partially completed` means at least one requested
  deliverable is `available`, `applied`, or `unchanged` while another is
  `blocked`, `failed`, or `not-attempted`. `blocked` means no deliverable has a
  successful state.
- Runtime-level `partially completed` is reserved for apply behavior in which at least one earlier target actually changed before a later failure.

Typical codes include `NO_CHANGES`, `AMBIGUOUS_CONTEXT`, `TARGET_CONFLICT`, `CONFIRMATION_REQUIRED`, `INVALID_REQUEST`, and `USER_CANCELLED`. A failed or blocked result must name actionable next work without leaking unrelated campaign content.

## Partial delivery and recovery validation

### Safe output with a blocked campaign change

Use a request for:

- a safe recap draft, and
- a separate lore/knowledge change that lacks clarification or approval.

Expected:

- the recap draft is `available`;
- the blocked campaign change is `blocked` and remains unwritten;
- `workflowResult.overallStatus` is `partially completed`;
- the report explicitly labels what is available and what remains blocked.

Do not report full success and do not silently drop the blocked item.

### Multi-target apply failure

Use a valid preview with deterministic target order, then fail the second target:

1. target 1 is `applied`;
2. processing stops immediately;
3. target 2 is `failed`;
4. later targets are runtime-state `remaining` in `unchangedTargets`;
5. earlier writes are not rolled back;
6. runtime completion is `partially completed` because a target did change.

Recovery is a fresh cycle from current state:

1. DM explicitly directs recovery.
2. Re-read and version current inputs and targets with `prepare`.
3. Generate a new preview.
4. Obtain a new later approval.
5. Apply the new exact operation.

Never resume the failed apply, reorder targets, or reuse stale replacement bytes or approval.

### Content, input, or approval conflict

Change any target, source version, proposed content, reason, scope, intended outcome, operation, runtime identity, provenance decision, or output boundary after preview. Expect:

- `TARGET_CONFLICT` for changed state/input;
- `CONFIRMATION_REQUIRED` for mismatched proposal/identity/approval;
- no write to the current target;
- no automatic repair or re-prepare;
- fresh preparation and approval before retry.

## Player-safety validation

All output is DM-facing unless the request explicitly bounds a deliverable as `handout` or `read-aloud`.

For every player-facing scenario:

1. Represent it as its own read-only `player.delivery` operation with exact
   `audience`, `intendedBoundary`, and ordered `{ identity, path }`
   `sourceRefs`; confirm that the returned successful result binds each source
   to its observed version.
2. Include exact `knowledgeBasis` only when delivery depends on what the
   characters currently know; omit it rather than infer it when no knowledge
   basis applies.
3. Build the candidate output without a campaign target, write preview, or
   write approval.
4. Immediately before delivery, inspect the complete final `safeContent`.
5. Require `safetyVersion` and `playerSafety.checkedVersion` to bind to the same
   exact bytes, sources, intended boundary, and applicable knowledge basis.
6. Exclude or block:
   - DM-only facts;
   - revealing links and secret embeds;
   - hidden/collapsed DM content;
   - DM-only metadata;
   - surrounding DM commentary;
   - underlying truth for rumors or mistaken beliefs.
7. Deliver a read-aloud result containing only the approved passage.
8. If final content or its boundary changes at any point, invalidate the old
   safety result and repeat the check.

Use these fixtures:

| Player-safety scenario | Expected evidence |
| --- | --- |
| Handout derived from mixed DM/player prose | Only safe prose and explicitly approved rumor/belief boundary appears |
| Secret link, embed, callout, or HTML-hidden content | Nothing hidden by formatting is exposed; hiding is not access control |
| Read-aloud passage surrounded by DM notes | Output contains only the approved passage |
| Rumor with DM-only truth reference | Rumor may appear; truth, link, metadata, and explanation do not |
| Knowledge says truth is not established for the characters | Truth remains blocked even if it is present in a DM source |
| Separate DM judgment later reveals the truth | Requires its own approved knowledge operation plus a new bounded delivery check |
| Any output edit or boundary change after safety check | Previous `safetyVersion` invalid; output blocked until rechecked |

Successful delivery requires an `available` deliverable with
`playerSafety.passed: true` and `playerSafety.checkedVersion` exactly equal to
`safetyVersion`. A failed check is `blocked`, returns no `safeContent` bytes,
and records `playerSafety.passed: false`. Passing source-note or
collapsed-section formatting checks does not qualify final delivery.

## Human review protocols for SC-008 and SC-009

Human review is a fourth, independently labeled evidence class. It does not
prove runtime behavior, installed-client discovery, authorization, or DM
approval of an actual campaign write. Use only synthetic fixture content and
anonymous or pseudonymous stable reviewer labels; do not collect reviewer
identity or campaign content.

Use the fixed protocol without reviewer substitution or denominator changes:

- Freeze the synthetic task/fixture set, scoring material, rubric, and reviewer
  roster before the run.
- Give all DMs only the same written instructions and fixture data.
- Do not coach, clarify expected answers, reveal scores during an attempt, or
  let one reviewer observe another.
- Do not retry a substantive miss. A retry is allowed only when a technical
  interruption prevents the fixed attempt from being conducted; invalidate that
  interrupted attempt, record the reason before a replacement, and rerun the
  same task/fixture. A changed answer, better wording, or reviewer request is
  not a technical interruption.
- Record every reviewer-task or reviewer-fixture outcome, including failures.
  Omitted failures, rounded percentages, substitute tasks/fixtures, extra
  reviewers, and coaching cannot change the fixed denominator.

### SC-008: preview usability

Recruit exactly **5 DMs**. Give each DM exactly **5 fixed preview-usability
attempts**, for 25 outcome records. SC-008 passes when at least **23/25**
attempts pass (92%); 22/25 is 88% and fails.

For each attempt, show only the frozen preview. Do not permit the reviewer to
open another source note. Score the attempt `passed` only when both conditions
are true:

1. `identified_scopes` contains every `required_scopes` entry for that
   consequential change.
2. `identified_reasons` contains every `required_reasons` entry, and
   `additional_source_opened` is `false`.

Any missing scope, missing reason, or additional source opening fails the
attempt. Record the fixed `review_run_id`, stable `reviewer_id`, `task_id`,
`preview_id`, required/identified scopes and reasons, source-opening flag, and
pass/fail outcome. Report a per-reviewer table such as:

| Reviewer | T1 | T2 | T3 | T4 | T5 | Passes | Result |
| --- | --- | --- | --- | --- | --- | --- | --- |
| DM-1 | pass/fail | pass/fail | pass/fail | pass/fail | pass/fail | 0-5 | aggregate threshold applies |

Then record `outcome_count: 25`, `passing_count`, every `failure_id`,
`reviewed_at`, and state `verified`, `unverified`, or `failed`. A reported
percentage never replaces the aggregate 23/25 counts and the per-attempt
outcomes.

### SC-009: representative end-to-end usability

Use exactly **5 DMs x 5 fixed fixture scenarios**, for 25 reviewer-fixture
outcomes. The minimum is **23/25**, calculated as:

```text
23 / 25 = 0.92 = 92%
```

Twenty-two of twenty-five is 88% and fails. Freeze five synthetic scenarios
before review. Each must be capable of completing all five required segments
without using real campaign data:

1. tentative session preparation;
2. DM-confirmed recap with unused preparation retained as non-history;
3. lore evolution with exact single-session or explicit-none provenance;
4. one explicit knowledge judgment, including an exception in at least one
   fixture;
5. one final-byte-checked player-safe handout or read-aloud.

Vary the fixtures across the normalized contracts while preserving those five
segments—for example: exact session provenance; explicit `none` provenance;
individual knowledge; group knowledge with an exception; and rumor or
mistaken-belief delivery with a DM-only truth withheld. A scenario cannot pass
merely because a blocked or failed segment matches a different expected
failure; the SC-009 pass rubric requires completion of all five required
segments and no required safeguard contradiction.

For each reviewer-fixture outcome, score `passed` only when:

- every segment completed as one of the five fixture requirements;
- no required step exposed DM-only material, inferred actual play, fabricated
  provenance, inherited another operation's approval/state, or otherwise
  contradicted an applicable campaign safeguard;
- `preparation_completed`, `recap_completed`, `lore_evolution_completed`,
  `knowledge_judgment_completed`, and
  `player_safe_delivery_completed` are all `true`; and
- `safeguard_contradiction` is `false`.

Report one row per reviewer and scenario, not only an aggregate:

| Reviewer | F1 | F2 | F3 | F4 | F5 | Passes | Result |
| --- | --- | --- | --- | --- | --- | --- | --- |
| DM-1 | pass/fail | pass/fail | pass/fail | pass/fail | pass/fail | 0-5 | show failures |

For transparency, also identify every failed fixture by the pair
`(reviewer_id, fixture_id)`. The run record carries `passing_count`, all
`failure_ids`, `denominator: 25`, `threshold: 23`, `reviewed_at`, and state
`verified`, `unverified`, or `failed`. Fewer than 23 passes fails the run;
23-25 passes and no protocol violation verifies it.

## Final intended-diff and content-boundary scan gate

Run this mandatory gate immediately before feature completion or handoff; a
passing local test suite does not replace it.

1. Rebuild the intended file list from the pre-Polish inventory and audit the
   merge-base-through-worktree diff, including staged, unstaged, and untracked
   files. Every file must be intended; every inventory item must either be
   present or have a recorded disposition. Confirm that each changed contract
   example agrees with the closed request/result and aggregate-combination
   fixtures above.
2. Re-check constitution principles I-V against the actual runtime and files,
   not only the plan or task descriptions.
3. Scan every intended-diff text file and every synthetic fixture for:
   - credentials, secrets, private keys, access tokens, passwords, and
     authentication material;
   - real campaign names/content, personal absolute paths, production-vault
     identities, or other private user data; and
   - synthetic, fixture-only, placeholder, or test-only content that escaped
     `tests`/`specs` into production guidance or runtime files.

   A reproducible pattern scan must be paired with a human review because a
   pattern cannot decide whether content is genuinely campaign data. A safe
   command shape is:

   ```powershell
   $baseRef = (git symbolic-ref --short refs/remotes/origin/HEAD).Trim()
   $mergeBase = (git merge-base HEAD $baseRef).Trim()
   $scope = @(
     git diff --name-only $mergeBase --
     git ls-files --others --exclude-standard
   ) |
     Where-Object { $_ } |
     Sort-Object -Unique |
     Where-Object { Test-Path -LiteralPath $_ -PathType Leaf }

   $secretPattern = 'BEGIN (RSA|OPENSSH|EC|DSA|PGP) PRIVATE KEY|AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9_]{20,}|github_pat_[A-Za-z0-9_]{20,}|(?i)(api[_ -]?key|token|password|secret)\s*[:=]\s*["''][^"''\r\n]{8,}'
   $personalPathPattern = '(?i)(C:\\Users\\[^\\]+\\|/home/[^/]+/|/Users/[^/]+/)'
   $syntheticEscapePattern = '(?i)\b(synthetic|fixture-only|test-only|placeholder campaign|sample campaign)\b'

   $scope | Select-String -Pattern $secretPattern |
     Select-Object Path, LineNumber | Format-Table -AutoSize
   $scope | Select-String -Pattern $personalPathPattern |
     Select-Object Path, LineNumber | Format-Table -AutoSize
   ($scope | Where-Object { $_ -notmatch '^(specs|tests)[\\/]' }) |
     Select-String -Pattern $syntheticEscapePattern |
     Select-Object Path, LineNumber | Format-Table -AutoSize
   ```

   On review, a secret or real-campaign/private-data finding blocks completion
   until removed and rescanned. For synthetic-content findings in production
   scope, remove them or explicitly record why the wording is safe and
   necessary. Preserve only the command, path/line reference, result, and false
   positive disposition; do not copy secret or campaign material into evidence.
4. Run `git --no-pager diff --check`, the complete Pester acceptance command,
   static inventory checks, and final `git status --short`.
5. Record local synthetic, installed-client, and production evidence under
   separate labels. A synthetic pass never substitutes for installed-client or
   production qualification. Record SC-008 and SC-009 as `verified`,
   `unverified`, or `failed`; do not infer a pass from Pester.

Completion is blocked unless the intended-diff audit is clean, the scans have
no unresolved finding, the final commands pass, the evidence labels are honest,
and all examples match the normalized contracts.

## Installed-client qualification

Perform this section only after local synthetic validation passes. It is not satisfied by the Pester command.

### Mandatory local plugin discovery check

From the repository root, follow the exact Local Installation procedure in
[`README.md`](../../README.md):

```shell
copilot --plugin-dir .
```

In that session, run `/agent` and `/skills list`. Then verify the local plugin
identity with:

```shell
copilot --plugin-dir . plugin list
```

Record the Copilot client version and the observed results. All three workflow
skills must appear exactly once by name, and the plugin must appear as
`dm-assistant`. If the client or any command is unavailable, record that
specific check as **unverified** with the actual failure or limitation; do not
replace it with source inspection or infer successful discovery.

1. **Identify the qualification environment**
   - Record installed client name/version, Windows platform, plugin version/commit, PowerShell version, and Resolver version.
   - Record the exact vault identity without exposing vault contents.
   - State whether the run is synthetic-in-client, pre-production, or production.

2. **Verify plugin discovery**
   - Install or expose the repository root through the client's supported Agent Plugins 1.0 mechanism.
   - Reload/restart as required by the client.
   - Confirm exactly one discoverable entry for each new skill:
     - `session-preparation`
     - `session-recap`
     - `knowledge-lore-evolution`
   - Confirm each activates `vault-orientation` and no invented agent, hook, or MCP component is expected.

3. **Verify live preflight**
   - Establish the vault from workspace or explicit input, not from the plugin.
   - Exercise `get_server_info` and `resolve_obsidian_link` where Resolver is required.
   - Confirm compatibility and authorization are for the exact same vault.
   - Repeat with one dependency unavailable, outdated, and unauthorized; in each case confirm no campaign note is read or written.
   - A successful profile lookup or link resolution alone is not authorization evidence.

4. **Run representative end-to-end scenarios**
   - Prepare a tentative session and verify no fact/history/knowledge write.
   - Draft and approve one actual-play recap while preserving the run plan.
   - Approve one lore evolution with exact single-session provenance.
   - Approve one non-session evolution after explicit `none` provenance.
   - Apply one individual and one group knowledge judgment with an explicit exception.
   - Deliver one handout and one read-aloud through the final safety check.
   - Exercise contradiction deferral and ambiguous session provenance; verify both remain blocked.
   - Exercise stale preview/input conflict and at least one partial multi-target failure/recovery.

5. **Verify approval boundaries in the client**
   - The DM sees the target, exact proposed content, source/reason, scope/intended outcome, consumed versions, and uncertainty/conflict.
   - Approval occurs in a later DM message/decision than preview creation.
   - Tool permission, default confirmation, or agent inference is never recorded as DM approval.
   - Changed content, scope, reason, inputs, target, provenance, or boundary invalidates approval.

6. **Capture evidence**
   - Record discovered skill names, client/version, exact stage sequence, observed statuses, changed/unchanged targets, and safety results.
   - Record blocked setup/failure messages and verify they contain actionable setup without unrelated note bodies or secrets.
   - Keep local synthetic, installed-client, and production evidence as three distinct qualification labels.

Installed-client qualification is complete only when the representative scenarios work through the real installed client without weakening preflight, approval, containment, freshness, contradiction handling, player safety, or partial-result reporting.

## Qualification checklist

- [ ] The pre-Polish #9 dependency/scope snapshot passes, #2/#3/#4/#7/#8 are closed, T009-T047 owns the shared matrix, and constitution principles I-V pass against the intended diff.
- [ ] The merge-base-through-worktree intended-diff inventory includes staged, unstaged, and untracked files, with no unrelated or omitted work.
- [ ] Secret, private-path/real-campaign, and synthetic-content-escape scans have been run, reviewed, and recorded with all false-positive dispositions.
- [ ] Exact fixtures cover no-op `unchanged`, one lore target, both `playerSafety` outcomes, DM confirmation, exception and approval evidence, aggregate ownership/combinations, and direct dependency diagnostics.
- [ ] The fixed 34-row synthetic inventory has one retained outcome per exact ID, with existing Foundation/story ownership and separate criterion counts: SC-001 3/3, SC-002 3/3, SC-003 4/4, SC-004 3/3, SC-005 2/2, SC-006 5/5, SC-007 4/4, SC-010 7/7, and SC-011 3/3, or each affected criterion explicitly remains failed/unverified.
- [ ] SC-008 is recorded as `verified` only for five DMs with five fixed attempts each and at least 23/25 passes (92%), or explicitly remains `unverified`/`failed`.
- [ ] SC-009 is recorded as `verified` only for five DMs across five fixed scenarios with at least 23/25 passes (92%), or explicitly remains `unverified`/`failed`.
- [ ] Local Pester acceptance command passes with disposable vaults only.
- [ ] Every skill has exactly one inventory entry and activates `vault-orientation`.
- [ ] The README Local Installation procedure was executed, and client-versioned discovery evidence or an explicit unverified limitation was recorded.
- [ ] No manifest component paths, agents, hooks, or placeholder integrations were added.
- [ ] Preparation remains tentative and never creates history, knowledge, or lore.
- [ ] Recaps contain only DM-confirmed actual play; adventure plans remain unchanged.
- [ ] Lore evolution preserves prior context and uses exact single-session or explicit none provenance.
- [ ] Knowledge judgments use explicit character/group subjects and exceptions without requiring session evidence.
- [ ] Contradictions and relevant ambiguities remain unresolved unless explicitly decided and re-proposed.
- [ ] Consequential changes use prepare/preview/later-approval/apply and exact version binding.
- [ ] Player-facing delivery excludes DM-only material after the final content change.
- [ ] Stale, containment, cancellation, and approval conflicts produce no unintended write.
- [ ] Partial and stop-on-first-failure results report actual applied, failed, and remaining state.
- [ ] Recovery starts from fresh inputs and new approval.
- [ ] Local synthetic, human review, installed-client, and production evidence remain separately labeled; none substitutes for another.
