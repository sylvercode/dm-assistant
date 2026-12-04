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

### Source relevance and uncertainty

- **Decision**: Select sources only through explicit DM-provided links/paths,
  confirmed profile mappings or guidance, exact names/terms from the request,
  or unambiguous direct relationships. Record which notes were consulted and
  their versions. When role or relevance depends on a folder convention or
  broad thematic inference, pause for DM selection rather than enumerate or
  guess.
- **Rationale**: The feature is safe only if relevant material is used without
  inferring note roles from layout. Versioned selected inputs also make later
  freshness checks possible.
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
