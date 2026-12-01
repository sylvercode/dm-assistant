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

### Shared preflight and skill activation

- **Decision**: Each skill requires activation of the existing
  `vault-orientation` skill, follows its ordered sequence, and loads the
  canonical `VAULT-REFERENCE.md` plus designated vault-local guidance before
  reading campaign notes. Script-backed operations consume a truthful
  `callerPreflight` supplied only after live dependency and exact-vault
  authorization checks.
- **Rationale**: Exact-vault authorization, dependency readiness, guidance
  loading, campaign/group establishment, and audience determination are
  shared controls. Duplicating them in workflow-specific skills would drift
  from the authoritative contract.
- **Alternatives considered**:
  - Let each skill perform its own MCP checks; this duplicates the shared
    owner contract and raises drift risk.
  - Let PowerShell authenticate MCP independently; this contradicts the
    established caller/runtime boundary.
  - Continue after unresolved preflight with best-effort read-only access;
    blocked dependencies must fail closed before note access.

### Staged operation and preview model

- **Decision**: Use the article-authoring precedent of separate `prepare`,
  `preview`, and `apply` calls. Every stage has an operation-scoped identifier;
  preview/apply consume immutable versions of every read input and exact target
  state. Fact-changing operations are registered so `requiresApproval` cannot
  be downgraded by request data.
- **Rationale**: The lifecycle creates a human-review boundary, binds approval
  to exact content and scope, and supports deterministic stale/conflict
  results. Preparation can remain read-only or create safe page-local material,
  while recap and world/knowledge changes require continuity approval.
- **Alternatives considered**:
  - A single combined command that also writes was rejected because it weakens
    review and approval.
  - A generic free-form operation was rejected because callers could
    misclassify fact changes and receive a non-approval result.
  - Refreshing automatically after a conflict was rejected because it could
    combine old DM decisions with changed notes.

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

### Player-facing delivery

- **Decision**: Centralize a final delivery-time safety evaluation in a shared
  `PlayerSafety` runtime helper. It classifies the explicitly bounded handout or
  read-aloud content and removes or blocks DM-only facts, revealing links,
  embeds, and metadata based on explicit DM decisions and authorized context.
  Any final content change invalidates the safety result.
- **Rationale**: A single final safety gate gives all three workflows the same
  boundary and allows focused test coverage for collapsed callouts, hidden
  content, secret links, and surrounding commentary.
- **Alternatives considered**:
  - Each skill performing its own ad hoc filtering increases leakage risk.
  - Treating callouts or hidden sections as access controls was rejected;
    only final content matters.
  - Automatically revealing truth after a knowledge judgment was rejected
    because knowledge and delivery intent are separate decisions.

### Approval and partial completion

- **Decision**: A preview is required for actual-play, established-lore,
  knowledge, multi-note, destructive, restructuring, or continuity changes.
  Clearly requested single-note preparation-only edits may use the existing
  page-local exception. Approval binds to a preview digest over operation,
  targets, content, consumed inputs, and runtime identity. A multi-deliverable
  request may return safe unblocked drafts as partial completion while every
  blocked campaign change remains unapplied.
- **Rationale**: This preserves user control without forcing safe drafts to wait
  on an unrelated blocked approval item.
- **Alternatives considered**:
  - Approve every operation, including one safe preparation edit, would add
    redundant friction.
  - Apply all or none for multi-deliverable requests would discard useful
    non-writing work and makes completion reporting less useful.

### Multi-target application and failure

- **Decision**: Apply one target at a time with the shared safe writer and stop
  on the first failure. Return deterministic `applied`, `unchanged`, `failed`,
  and `remaining` target lists. Do not claim transactional rollback for targets
  already applied. If the DM directs retry, prepare a new operation from fresh
  inputs and require a new approval.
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
