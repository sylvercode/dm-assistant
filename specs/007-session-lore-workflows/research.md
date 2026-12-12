# Research: End-to-End Session and Lore Workflows

## Decisions

### Workflow decomposition

- **Decision**: Add three vault-facing skills: `session-preparation`,
  `session-recap`, and `knowledge-lore-evolution`. Each is an immediate child of
  `skills/`, owns its `SKILL.md` and shipped command, and activates
  `vault-orientation` for shared pre-note safeguards.
- **Rationale**: The candidate workflows have different authority and write
  semantics. Preparation must never become history; recap records actual play;
  knowledge/lore changes can originate from actual play or explicit DM judgment
  outside a session. Separate skill entry points make those boundaries
  independently discoverable and testable while allowing one DM request to move
  from preparation through recap and evolution.
- **Alternatives considered**:
  - One monolithic `session` skill reduces discovery entries but makes it easier
    to blur preparation and facts in shared action state.
  - Separate agents were rejected because instructions belong in portable
    skills and no specialized orchestration gap is demonstrated.
  - Inline skill guidance with only direct writes was rejected because it would
    bypass tested safe-operation safeguards.

### Foundation-owned shared runtime and ordering

- **Decision**: The Foundational phase owns the closed shared request/result
  parser, fixed operation registry, pre-note orchestration, version and preview
  binding, deterministic target application, result aggregation, and shared
  player-safety operation in the existing `vault-orientation` runtime
  modules. Workflow skills remain entry points and domain refinements. Before
  any story-specific implementation is enabled, the Foundation must pass the
  shared sequence: establish the exact vault; verify declared dependencies and
  exact-vault authorization; load shared and vault-local guidance; establish
  campaign/group and audience; select and version relevant sources; construct
  independent deliverable operations; evaluate explicit dependencies; aggregate
  terminal results; and only then permit targeted writes under the contracted
  preview/approval rules.
- **Rationale**: One Foundation owner prevents the three workflows from
  redefining authorization, operation identity, freshness, status semantics,
  or application order. A blocking foundational phase also makes the
  workflow-specific stories consume one qualified contract rather than
  compete to establish it.
- **Alternatives considered**:
  - Duplicating shared checks in each workflow was rejected because the
    implementations would drift.
  - Letting each story introduce only the runtime behavior it needs was
    rejected because envelope, approval, freshness, containment, and result
    semantics are cross-cutting prerequisites.
  - Letting PowerShell perform live MCP authorization or allowing unresolved
    preflight to continue with read-only access contradicts the established
    caller/runtime boundary and fail-closed requirement.

### One Foundation aggregate owner and exact operation combinations

- **Decision**: `SessionWorkflow` in the Foundation is the single owner of
  aggregate validation, dependency scheduling, lifecycle transitions, approval
  policy, result mapping, and partial/terminal aggregation. Skill entry points
  may refine operation-specific payloads but may not maintain independent
  aggregate engines. The only admitted aggregate combinations are:
  - `session-preparation`: exactly one `session.prepare` deliverable and zero
    or more independent `player.delivery` deliverables;
  - `session-recap`: exactly one `session.recap` deliverable, zero or more
    independent `knowledge.judgment` deliverables, zero or more independent
    `lore.evolution` deliverables, and zero or more `player.delivery`
    deliverables;
  - `knowledge-lore-evolution`: one or more total `knowledge.judgment` and/or
    `lore.evolution` deliverables plus zero or more `player.delivery`
    deliverables; and
  - no cross-entry-point operation substitution or implicit operation
    insertion is allowed: preparation does not acquire fact-changing
    operations, and recap's independently requested consequences do not become
    part of the recap operation.

  The Foundation lifecycle matrix is also closed: `prepare` and `preview`
  never write; `apply` accepts only a fresh exact preview; `session.recap`,
  `knowledge.judgment`, and `lore.evolution` always require later explicit DM
  approval; `session.prepare` may omit approval only for the exact one-target
  preparation-note create/edit exception; and `player.delivery` has no target,
  write preview, approval, or apply transition. Dependency failure blocks only
  declared dependents. Aggregate terminal status follows only the
  deliverable-success matrix, and operation `partially completed` is not reused
  as aggregate status.
- **Rationale**: One owner makes the same request, lifecycle, approval, stop,
  and partial-completion rules apply to every entry point. Exact operation
  combinations prevent a workflow from acquiring another workflow's authority
  through a superficially valid aggregate.
- **Alternatives considered**:
  - Skill-owned aggregate implementations were rejected because they would
    drift in dependency, approval, and result semantics.
  - Allowing arbitrary combinations of the five registered operations was
    rejected because each shipped entry point must retain its domain boundary.
  - Sharing one preparation, preview, or approval across deliverables was
    rejected because each operation has an independent state and binding.

### Aggregate multi-deliverable operations and exact statuses

- **Decision**: Each command accepts one closed `WorkflowRequest` envelope whose
  ordered `deliverables` may contain several requests. The envelope
  orchestrates but is not a Feature 003 runtime operation. Every deliverable
  maps to an independent registered runtime operation with its own inputs,
  `preparationId`, preview, approval when required, target order, and result.
  Declared deliverable dependencies control order only; they never share
  approval, versions, provenance, completion state, or target state. One
  `WorkflowResult` contains one ordered deliverable result and one independent
  runtime `operationResults` record per attempted or terminally blocked
  deliverable. Runtime target states are exactly `applied`, `unchanged`,
  `failed`, and `remaining`; runtime completion is exactly `complete`,
  `not completed`, or `partially completed`; deliverable states are exactly
  `available`, `applied`, `unchanged`, `blocked`, `failed`, and
  `not-attempted`; aggregate states are exactly `complete`,
  `partially completed`, and `blocked`. The aggregate is `complete` only when
  every deliverable is `available`, `applied`, or `unchanged`;
  `partially completed` when successful and non-successful deliverables both
  occur; and `blocked` when none succeeds. Runtime `partially completed` is
  reserved for apply behavior in which an earlier target changed before a
  later target failed.
- **Rationale**: Independent operations preserve the authority boundary of
  recap, lore, knowledge, preparation, and delivery while allowing one user
  request to report honest partial completion. Separate status domains prevent
  an applied target, a blocked deliverable, and a partial aggregate from being
  conflated into one success-shaped result.
- **Alternatives considered**:
  - One combined campaign operation was rejected because it would share
    versions, approval, provenance, and completion across unrelated effects.
  - Aggregate all-or-none behavior was rejected because it discards safe
    independent drafts and misrepresents actual partial state.
  - Reusing the aggregate request ID or one preparation/preview across
    deliverables was rejected because freshness and approval must remain
    operation-local.
  - Collapsing target, operation, deliverable, and aggregate status was
    rejected because each level has a different terminal meaning.

### Closed outcome, lore, safety, confirmation, exception, and approval shapes

- **Decision**: All schema-bearing workflow records are exact closed objects;
  optional means omitted, not present with an inferred value. There is no
  separate `no-op` payload. An exact no-op uses the unchanged Feature 003
  result: `completionStatus: "complete"`, `completionCode: "NO_CHANGES"`, empty
  `changedTargets`, the matching `{ path, outcome: "unchanged" }` wire target in
  `unchangedTargets`, empty `remainingWork`, and normalized `targetStates[].state:
  "unchanged"`; its deliverable is `unchanged`, never `available`.

  The lore request is exactly `{ factId, priorState, newState, provenance,
  basis }`; provenance is exactly either `{ kind: "session", sessionIdentity,
  sessionPath, sourceScope, selectionBasis }` or `{ kind: "none", reason }`.
  `playerSafety` is exactly `{ kind, sourceBoundary, checkedVersion, passed }`
  and `checkedVersion` must equal `safetyVersion`.

  Recap confirmations are exact objects with
  `{ kind: "dm-confirmed", sourceIdentity, recordedBasis }`; a default
  confirmation, absence, or inference is invalid. `sourceIdentity` is either a
  selected source or an explicit direct-DM authority identity. A knowledge
  exception is an exact object with `scope`, `kind`, and
  `replacementStatus`; every scope must identify an established member or
  group, the exception array is ordered and unique by scope, and no exception
  may be synthesized.

  Apply accepts the mutually exclusive exact review fields
  `previewId + approvedPreviewId` for approval-required operations,
  `previewId` alone only for the provably qualifying preparation exception,
  or `previewId + declinedReviewId` for withdrawal. Approval never appears in a
  `prepare`/`preview` request and binds exact preview identity, digest,
  operation, context, targets, content, reason/outcome, inputs, runtime, and
  applicable provenance/boundary. Unknown or co-present review fields are
  invalid. The apply object carries `approvedPreviewId` plus the exact evidence
  `{ actor, approvedAt }`; the actor is the authenticated DM/approval authority.
  The later-DM decision boundary is established by the approval flow.
- **Rationale**: Closed schemas make no-op, uncertainty, safety, withdrawal,
  exceptions, and approval observable without inventing aliases or fallback
  fields. They preserve the exact existing Feature 003 wire result while
  keeping workflow normalization distinct.
- **Alternatives considered**:
  - A `success`-shaped no-op field was rejected because `NO_CHANGES` and an
    unchanged target already encode the state exactly.
  - Nullable or candidate lore provenance was rejected because it can
    fabricate a session or turn ambiguity into data.
  - Passing or inferring a safety decision from source formatting was
    rejected because only complete final bytes qualify.
  - Treating silence, tool permission, defaults, or a prior preview as
    approval was rejected as authority substitution.

### Source relevance and uncertainty

- **Decision**: Classify source relevance deterministically in request order:
  accept an explicit DM-provided link/path, a confirmed profile or guidance
  mapping, an exact requested identity/name/term, or an unambiguous direct
  relationship. Preserve that explicit selection basis and the observed
  version for every consulted source. Canonicalize and deduplicate identity/path
  pairs without changing request order. A candidate without one of those four
  bases is `unestablished`; folder convention, proximity, name similarity, or
  broad thematic inference is never a tie-breaker. If the missing role can
  affect the result, block that deliverable with `AMBIGUOUS_CONTEXT` for DM
  selection rather than enumerate, rank, or scan by theme.
- **Rationale**: The feature is safe only if relevant material is used without
  inferring note roles from layout. Ordered explicit selection is reproducible,
  and versioned selected inputs make later freshness checks possible.
- **Alternatives considered**:
  - Broad folder scans are faster but violate the no-guidance uncertainty
    boundary and can mix campaigns.
  - Semantic theme similarity alone was rejected because it is not reliable
    evidence of note role.

### Domain state and provenance

- **Decision**: Model preparation, session records, lore evolutions, knowledge
  judgments, contradictions, player-facing deliverables, and approvals as
  operation-level concepts. They do not add `.dmassist.yaml` keys or imply a
  persistent database. Evolution has optional single-session provenance. If
  several sessions could apply, the operation remains blocked until the DM
  selects one or explicitly confirms none.
- **Rationale**: Existing Markdown remains the source of truth and the feature
  does not define a new storage schema. Explicit optional provenance preserves
  outside-session evolution without fabricated references.
- **Alternatives considered**:
  - Persisting workflow state in campaign notes would mix support metadata
    with campaign material and require a new configuration/metadata contract.
  - Recording all plausible session links as candidates was rejected because
    it treats unverified provenance as data.

### Knowledge audiences and contradictions

- **Decision**: A knowledge judgment names `individual`, `subset`, or `group`
  scope plus explicit character identities and exceptions. DM judgment is
  sufficient; no evidence log or session link is required. Rumors and mistaken
  beliefs retain a knowledge-status label and may link to DM-only truth only
  in DM-facing content. Contradictions remain unresolved and are never
  rewritten or inferred into evolution.
- **Rationale**: The DM is the authority, but the target set must be explicit
  enough to update only intended characters. The content model can represent
  both belief and truth without leaking the latter.
- **Alternatives considered**:
  - Treat all group members as sharing knowledge unless excluded; this is
    unsafe when membership or attendance is unclear.
  - Require actual-play evidence for knowledge; rejected by the specification
    and established repository guidance.
  - Chronology-based automatic reconciliation was rejected because conflicting
    chronology may itself be wrong.

### Separate read-only player-delivery contract

- **Decision**: Handouts and read-alouds are represented only as independent
  read-only `player.delivery` deliverables and runtime operations. Each requires
  an exact audience, intended boundary, versioned source references, and
  applicable knowledge basis, but has no campaign target, `preparationId`,
  write preview, or write approval. At the aggregate's requested stage, the
  shared `PlayerSafety` runtime evaluates the complete final bytes and returns
  either an `available` result with exact `playerSafety` evidence or a
  `blocked`/`failed` result with no `safeContent`. A changed final output or
  boundary invalidates the result and requires another safety evaluation.
- **Rationale**: A distinct operation makes delivery a projection of already
  established inputs, not a side effect of recap, knowledge, lore, or
  preparation writes. Independent read-only state also lets a safe delivery
  remain available when an unrelated campaign write blocks.
- **Alternatives considered**:
  - Sharing a write operation's preview or approval with delivery was rejected
    because delivery has different inputs, output boundaries, and no campaign
    target.
  - Ad hoc filtering in each skill was rejected because it would create
    inconsistent final-byte checks.
  - Treating a hidden section, callout style, or source-note visibility as an
    access control was rejected; only the checked final bytes may be delivered.
  - Automatically delivering truth after a knowledge judgment was rejected
    because knowledge state and delivery intent remain separate decisions.

### Deterministic final-byte player-safety classification

- **Decision**: PlayerSafety classifies every candidate final segment once,
  after construction, using the closed decisions `retain`, `exclude`, or
  `block`. `retain` requires membership in the explicit intended boundary and
  authorization by the applicable audience/knowledge basis; `exclude` applies
  to definitely identified surrounding, hidden, formatting-only, metadata, or
  DM commentary that is outside the boundary and can be removed without
  changing the authorized meaning; `block` applies when complete omission
  cannot be proven safe, the source or boundary is uncertain, a DM-only truth
  or revealing link would remain, the applicable knowledge status is
  unavailable/conflicting, or an unsafe fragment cannot be isolated. Decision
  precedence is `block` over `exclude` over `retain`. A pass exists only when
  no finding is `block`, the post-filter final bytes contain no DM-only fact,
  revealing link/embed, hidden content, or metadata, the resulting bytes are
  complete for the intended boundary, and the closed `playerSafety` record
  binds `checkedVersion` to those exact bytes. Any source, boundary, knowledge
  basis, classification, or final-byte change invalidates the result.
- **Rationale**: A deterministic precedence and final-byte classification
  distinguish safe omission from an unprovable or meaning-changing filter.
  It also prevents source-note visibility mechanisms or an earlier source
  scan from standing in for the delivery-time check.
- **Alternatives considered**:
  - Relying only on Markdown callout/HTML treatment was rejected because hidden
    text is not an authorization boundary.
  - Automatically redacting every uncertain segment was rejected because it
    can leave misleading or incomplete output rather than a safe bounded
    passage.
  - A successful source-level scan with no final-content binding was rejected
    because edits can introduce or expose unsafe bytes afterward.

### Mandatory preview and narrow apply-only approval exemption

- **Decision**: Every campaign-content write requires an immutable `preview`
  after read-only `prepare`; there is no direct prepare-to-apply transition.
  Actual play, established lore, knowledge, multi-note, deletion,
  reorganization, destructive, or continuity-changing work always requires an
  explicit later DM approval bound to that exact preview. The sole approval
  exemption is apply-only and applies only to one clearly requested
  `preparation-note` create or edit whose complete page-local effect is
  unambiguously preparation-only and has no continuity impact. That operation
  still requires preview and may never omit or relax preview, freshness,
  containment, identity, or write-result checks. A multi-deliverable request
  may return safe unblocked drafts as partial completion while every blocked
  campaign change remains unapplied.
- **Rationale**: Mandatory preview creates a reviewable exact-content boundary
  for all writes while the narrowly framed exception removes only redundant
  approval for a provably harmless local preparation edit. Binding remains
  operation-local and covers targets, content, reason/outcome, inputs, runtime,
  and output boundary.
- **Alternatives considered**:
  - Omitting preview for the preparation exception was rejected because
    approval-free must not mean review-free.
  - Extending the exception to uncertain, mixed, multi-target, destructive, or
    fact-changing work was rejected because request data could downgrade a
    registered operation's authority.
  - A single preview spanning several unrelated operations was rejected because
    approval and freshness must bind independently.
  - Apply-all-or-none across deliverables was rejected because it discards safe
    work and hides partial state.

### Approval applicability and fixed acceptance denominators (A1/A2)

- **Decision**: Interpret Constitution III by complete operation effect, not
  file count. Only one explicit tentative preparation-note create/edit can be
  page-local and non-continuity-changing within the feature's closed write
  operations. The common contract's Constitution III applicability table
  defines the mapping; recap/history, knowledge, and world-state writes retain
  later approval. Read-only stages/delivery are not exempt writes. Generic
  cosmetic maintenance is outside the exposed operations, not an additional
  exemption or a reason to amend the Constitution.
- **Rationale**: This reconciles US5/FR-020 with the Constitution while keeping
  every write's exact preview, freshness, containment, and user control.
  Single-note consequential writes remain consequential; unresolved ambiguity
  needs clarification rather than inferred authorization.
- **Alternatives considered**: Broadening the exemption to every one-note
  operation would silently permit continuity changes. Requiring redundant
  approval for clearly requested tentative local edits would discard the
  constitutional exemption. Neither is needed by the existing closed scope.
- **Decision**: Freeze the quickstart's 34 synthetic scenario IDs and expected
  outcomes, mapped to existing Foundation/story test owners. SC-001-SC-007 and
  SC-010-SC-011 require respectively 3/3, 3/3, 4/4, 3/3, 2/2, 5/5, 4/4, 7/7,
  and 3/3 passes. Missing/skipped evidence never shrinks a denominator;
  additional tests never replace fixed rows.
- **Rationale**: Fixed scenario-level counts make 100% reproducible without
  counting assertions or runner invocations. Planned fixtures remain separate
  from observed local evidence, installed-client/production qualification, and
  the unchanged SC-008/SC-009 human protocols requiring 23/25 each.
- **Alternatives considered**: A floating representative-fixture denominator
  makes failures disappear through selection. Rebuilding tasks or merging
  human and synthetic scores would change unrequested scope and evidence.

### Multi-target application and failure

- **Decision**: Apply one target at a time with the shared safe writer and stop
  on the first failure. Return targets in `changedTargets` only when their state
  is `applied`; return `unchanged`, `failed`, and `remaining` target records in
  `unchangedTargets`. Do not claim transactional rollback for targets already
  applied. If the DM directs retry, prepare a new operation from fresh inputs,
  obtain a new preview, and obtain approval when the operation requires it.
- **Rationale**: Existing safe-write behavior can guarantee per-target atomicity,
  not cross-file rollback. Explicit partial-state reporting prevents
  success-shaped results and supports recovery.
- **Alternatives considered**:
  - Vault-wide atomic transactions are not supported by the current filesystem
    runtime and would greatly expand scope.
  - Silent resume from partial writes could apply stale content.

### Plugin discovery and documentation

- **Decision**: Do not change `plugin.json`; discovery uses fixed skill
  locations. Add each new skill once to `skills/README.md`, classify all three
  as vault-facing, update the current component list in `README.md` and
  `docs/architecture.md`, and extend the static inventory audit.
- **Rationale**: Existing architecture forbids legacy component-path metadata
  and keeps the root plugin as the installable unit.
- **Alternatives considered**:
  - Adding explicit manifest fields or placeholder agents/hooks/MCP entries
    was rejected by the plugin architecture and provides no demonstrated
    capability.

### Blocking issue/dependency and final evidence gates

- **Decision**: Polish is a blocked phase, not an ordinary parallel phase.
  Before any   T111-T143 Polish work begins, the implementation must have no
  unresolved issue or declared dependency that blocks the implemented story
  scope, and Foundation plus all story checkpoints required by that Polish
  change must pass. "Depends on the desired story increments" therefore means
  the concrete prerequisite is satisfied and recorded, not merely listed.
  Final completion additionally requires, in order: a fresh constitution review
  with no violation or an explicitly approved complexity exception; a secret
  scan with no credential, token, real vault path, or non-redacted sensitive
  campaign material; and confirmation that every acceptance fixture, reviewed
  fragment, and generated output is synthetic and outside every real campaign
  vault. Local Pester, installed-client discovery, and production authorization
  remain separate evidence labels; no later label satisfies an earlier gate.
- **Rationale**: These gates prevent documentation or discovery validation from
  presenting a partially implemented story as complete, and they enforce the
  repository's distinction between proposals, synthetic local evidence, and
  unverified production behavior.
- **Alternatives considered**:
  - Allowing Polish to proceed with a blocking issue marked follow-up was
    rejected because the final inventory and evidence would describe
    unfinished behavior.
  - Treating a passing local suite as production or installed-client evidence
    was rejected by the repository support boundary.
  - Manual inspection without a secret/synthetic-content gate was rejected
    because campaign confidentiality and fixture provenance would remain
    implicit.

### Corrected expected-diff audit

- **Decision**: T137 must audit status against the expected complete feature
  diff, not assert that only `tasks.md` changed. That expected set includes the
  Feature 007 artifacts and every source, test, skill, inventory, architecture,
  README, and quickstart path authorized by completed tasks, with this
  research revision included. The audit must fail on an unexpected path or an
  omitted required path, distinguish expected pre-existing work from this
  feature, and report the matched and unmatched sets. It must not use a
  successful audit to bless unrelated changes.
- **Rationale**: Final implementation necessarily changes more than the task
  list. The "only tasks.md" assertion contradicts T111-T133 and cannot detect
  either missing implementation or unrelated edits.
- **Alternatives considered**:
  - Keeping the one-file assertion was rejected because it is false by design
    after implementation.
  - Accepting any non-clean status was rejected because that loses scope
    control.
  - Requiring a globally clean worktree was rejected because it could
    incorrectly reject documented pre-existing user work.

### Deterministic reviewer thresholds for SC-008 and SC-009

- **Decision**: SC-008 uses five reviewers and five fixed preview-usability
  tasks. Each reviewer must independently identify every required scope and
  reason without opening another source note; at least 23/25 aggregate
  attempts must pass. SC-009 uses five reviewers and five
  fixed end-to-end fixtures, producing 25 independent reviewer-fixture
  outcomes; at least 23/25 must complete the full fixture without a required
  step contradicting a campaign safeguard. Report failures and denominator
  explicitly; do not replace misses with a rounded percentage.
- **Rationale**: Fixed reviewers, tasks, fixtures, and exact counts turn the
  percentage-based criteria into reproducible acceptance decisions while
  preserving SC-009's intended 90%-class threshold as 23 of 25.
- **Alternatives considered**:
  - Ad hoc reviewer participation was rejected because sample size would
    change the standard.
  - Treating SC-009's percentage as 22/25 was rejected because 22/25 is 88%,
    below the stated at-least-90% requirement.
  - Letting a reviewer open sources for SC-008 was rejected because the
    criterion measures preview self-sufficiency.

## Validation approach

- Run `pwsh -NoProfile -File tests\powershell\Invoke-Tests.ps1`.
- Add synthetic tests for:
  - shared preflight, dependency, and exact-vault failures before reads;
  - relevance selection without assumed folders;
  - tentative preparation remaining separate from recap outcomes;
  - used/unused preparation transitions;
  - actual-play recap and unchanged adventure plans;
  - one valid/no-session/ambiguous lore provenance paths;
  - individual, subset, group, exception, rumor, and mistaken-belief knowledge;
  - contradictions left unchanged;
  - final handout and read-aloud filtering;
  - changed target/content/input/preview rejections;
  - outside-vault and symlink escape rejection;
  - multi-target stop-on-first-failure and explicit partial results;
  - partial completion for blocked multi-deliverable requests.
- Treat Foundation's operation, approval, target, and partial/aggregate tables
  as one authoritative matrix and reject skill-level variants.
- Validate the six closed schema categories above through unknown, omitted,
  mismatched, and co-present field cases, including the exact no-op
  `unchanged` deliverable and `NO_CHANGES` wire result.
- Validate SC-008 with five fixed reviewers and five tasks at 23/25 or better,
  and SC-009 with five fixed reviewers across five fixtures at 23/25 or better.
- Before Polish, verify there are no unresolved blockers in declared issues or
  dependencies. At final completion, run constitution, secret, and synthetic
  fixture gates and compare status with the expected Feature 007 path set,
  using the corrected intended-diff audit rather than an obsolete one-file
  assertion.
- Verify every immediate-child `skills/*/SKILL.md` has exactly one inventory
  row and each new vault-facing skill delegates to `vault-orientation`.
- Use `quickstart.md` for installed-client discovery and representative
  end-to-end scenarios. Report those separately from local Pester evidence.

## Key sources

- `README.md` — project status, vault structure, session/lore/knowledge and
  approval boundaries.
- `docs/architecture.md` — component layout, preflight model, evidence limits,
  and extension rules.
- `docs/vault-guidance-brainstorm.md` — candidate skills and future acceptance
  scenarios.
- `skills/vault-orientation/SKILL.md`, `VAULT-REFERENCE.md`, and runtime
  modules — ordered preflight, approval, containment, and safe-write behavior.
- `skills/article-authoring/SKILL.md` and
  `scripts/Invoke-DmArticleAuthoring.ps1` — shipped staged command precedent.
- `specs/003-powershell-runtime-safety/contracts/powershell-runtime-contract.md`
  — operation/result, preview, freshness, and atomic write contracts.
- `specs/004-link-resolver-integration/contracts/resolver-mcp-contract.md` —
  exact-vault Resolver requirements and evidence boundary.
- `tests/powershell/ArticleAuthoring.Tests.ps1`,
  `ChangeApproval.Tests.ps1`, and `AtomicBatchWrites.Tests.ps1` — focused
  synthetic test patterns.
