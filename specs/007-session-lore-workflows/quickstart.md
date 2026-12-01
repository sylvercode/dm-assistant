# Quickstart: Validate Session and Lore Workflows

Use this guide to validate the planned end-to-end session-preparation, session-recap, and knowledge/lore-evolution workflows. The contracts describe intended behavior; they are not implemented runtime capabilities until the corresponding feature work is delivered and passing.

## Evidence boundary

Keep these evidence classes separate:

- **Local synthetic evidence** proves only what the PowerShell acceptance suite exercises with disposable vaults and the test-only authorization provider. It does not prove production authorization, Resolver authorization, installed-client discovery, or end-to-end installed-client support.
- **Installed-client qualification** is separate evidence gathered in a named client and version. Record platform, client version, plugin version, vault identity, dependency versions, and each observed result.
- **Production qualification** requires real exact-vault authorization and live dependencies. Do not infer it from local tests or treat plugin, profile, Resolver, or filesystem readiness as authorization.

Windows PowerShell is the supported local target for this feature. Other platforms and installed clients remain unqualified unless the qualification steps below are completed.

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

## Staged validation sequence

Each command reads one UTF-8 JSON request at a time and selects the transport action with `-Action prepare`, `-Action preview`, or `-Action apply`. The actions below refer to contract stages, not shell command construction. Use the exact public allowlists, operation fields, and result shapes in the linked contracts.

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
3. Obtain explicit DM approval in a later decision boundary.
4. `apply` with the regenerated exact `previewId` and matching `approvedPreviewId`.
5. Expect only the approved `preparation-note` target to change.

The single-note, clearly requested, preparation-only page-local exception may
omit redundant preview approval only when it has no actual-play,
established-lore, knowledge, multi-note, destructive, restructuring, or other
continuity impact. The `prepare` stage is still read-only; the exception applies
only at `apply`. A request involving several notes is represented as separate
explicit operations, not as a multi-target `session.prepare` request.

Never validate preparation by observing a history, knowledge, lore, or adventure-plan change; those are all invalid outcomes.

### 2. Session recap

Contract: [Session Recap Workflow Contract](contracts/recap-workflow-contract.md)

1. `prepare` `session.recap` from explicit DM-confirmed outcomes, selected preparation/session references, and one `session-record` target.
2. Verify the draft includes only `dm-confirmed` outcomes. Preparation items are classified `used`, `unused`, or `superseded`; unused items remain visibly non-historical.
3. `preview` the exact proposed session-record content. Confirm the review identifies changed target, actual-play outcomes, retained/unused preparation, unchanged adventure plans, and uncertainty.
4. Obtain explicit DM approval later.
5. `apply` with matching `preparationId`, `proposedContent`, `previewId`, and `approvedPreviewId`.
6. Expect the one reviewed `session-record` target to be `applied` or `unchanged`; recaps always require approval.

A recap operation cannot carry knowledge or lore consequences into the write. Those require separate `knowledge.judgment` or `lore.evolution` operations.

### 3. DM knowledge judgment

Contract: [Knowledge and Lore Evolution Workflow Contract](contracts/knowledge-lore-contract.md)

1. `prepare` `knowledge.judgment` with explicit character/group IDs, scope, named exceptions, status, and intended targets. Do not require session provenance or an evidence log.
2. Resolve every person/character and group-membership ambiguity to character IDs before preview.
3. `preview` exact group, character, and exception updates.
4. Obtain explicit later DM approval.
5. `apply` with the exact approved preview.
6. Verify only named subjects changed, exceptions remained explicit, and any underlying truth reference stayed DM-facing.

For rumor or mistaken belief, the player-safe view may contain the belief but must not expose the underlying truth, revealing link, or DM explanation.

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

## Synthetic scenario matrix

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
| Page-local preparation edit | Clearly request a single-note, preparation-only local edit | May complete without redundant approval; target remains preparation-only |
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
| Runtime target/result | `applied`, `unchanged`, `failed`, `remaining` / not attempted |
| Runtime completion | `complete`, `not completed`, `partially completed` |
| Workflow aggregate | `complete`, `partially completed`, `blocked` |
| Deliverable | `available`, `applied`, `unchanged`, `blocked`, `failed`, `not-attempted` |

Important distinctions:

- `available` means a safe in-memory draft/result, not a persisted campaign change.
- `applied` means the exact approved target changed.
- `unchanged` means the reviewed resulting state was already correct.
- A blocked deliverable can never be reported as applied.
- Workflow-level `partially completed` means at least one safe deliverable is available while another requested deliverable is blocked.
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
4. later targets are `remaining` / `not-attempted`;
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

1. Establish the exact audience and intended source boundary.
2. Build the candidate output.
3. Immediately before delivery, inspect the complete final bytes.
4. Require a current safety digest bound to that exact output.
5. Exclude or block:
   - DM-only facts;
   - revealing links and secret embeds;
   - hidden/collapsed DM content;
   - DM-only metadata;
   - surrounding DM commentary;
   - underlying truth for rumors or mistaken beliefs.
6. Deliver a read-aloud result containing only the approved passage.
7. If final content changes at any point, invalidate the old safety result and repeat the check.

Use these fixtures:

| Player-safety scenario | Expected evidence |
| --- | --- |
| Handout derived from mixed DM/player prose | Only safe prose and explicitly approved rumor/belief boundary appears |
| Secret link, embed, callout, or HTML-hidden content | Nothing hidden by formatting is exposed; hiding is not access control |
| Read-aloud passage surrounded by DM notes | Output contains only the approved passage |
| Rumor with DM-only truth reference | Rumor may appear; truth, link, metadata, and explanation do not |
| Knowledge says truth is not established for the characters | Truth remains blocked even if it is present in a DM source |
| Separate DM judgment later reveals the truth | Requires its own approved knowledge operation plus a new bounded delivery check |
| Any output edit after safety check | Previous `safety_version` invalid; output blocked until rechecked |

Safety passes only with `playerSafety.checkedVersion` bound to the exact safe bytes. Passing source-note or collapsed-section formatting checks does not qualify final delivery.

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
- [ ] Installed-client and production claims are made only after their separate qualification.
