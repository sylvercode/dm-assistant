---
description: "Task list for end-to-end session and lore workflow implementation"
---

# Tasks: End-to-End Session and Lore Workflows

**Input**: Design documents from
`specs\007-session-lore-workflows\`: `plan.md`, `spec.md`, `research.md`,
`data-model.md`, `contracts\`, and `quickstart.md`.

**Tests**: The implementation plan explicitly requires Pester 6.2.0 acceptance
coverage in `tests\powershell\`. Foundation owns the exhaustive cross-cutting
matrices; story phases add only representative entry-point integration tests.
All local fixtures are synthetic and disposable and use the test-only
authorization provider.

The fixed 34-scenario inventory in `quickstart.md`, under "Fixed SC acceptance
inventory and denominators", is binding: preserve every exact ID, input
variation, expected pass condition, and existing Foundation/story owner.
Representative story fixtures may use those fixed input variations; they must
not duplicate the exhaustive shared matrices or replace fixed rows with one
happy-path test. See the acceptance mapping below.

**Organization**: Setup and Foundation are shared, then five user-story phases
follow in priority/dependency order. A blocking pre-Polish gate follows the
stories, and final Polish/evidence validation is last.

**Finish count**: 143 tasks (US1: 12, US2: 12, US5: 10, US3: 10, US4: 14).

## Format: `- [ ] [ID] [P?] [Story?] Description with path`

- **[P]**: The task may run in parallel because it edits different files and has
  no incomplete dependency on concurrent work.
- **[Story]**: Required only in user-story phases.
- Exact repository-relative Windows paths use `\`.
- Same-file edits and dependent edits remain deliberately serialized.

## Phase 1: Setup

**Purpose**: Confirm the current issue/dependency scope before implementation, then establish the three portable skill entry points and focused acceptance locations without changing plugin discovery metadata.

- [X] T001 Re-read current #9 scope and acceptance criteria, dependency links #2/#3/#4/#7/#8, and every newer issue or merged/unmerged repository change that affects this feature or its prerequisites before any implementation; reconcile the resulting scope, record the evidence and any blocker in `specs\007-session-lore-workflows\quickstart.md`, and block T002-T143 until this gate passes
- [X] T002 [P] Create the `session-preparation` skill skeleton in `skills\session-preparation\SKILL.md` and `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [X] T003 [P] Create the `session-recap` skill skeleton in `skills\session-recap\SKILL.md` and `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`
- [X] T004 [P] Create the `knowledge-lore-evolution` skill skeleton in `skills\knowledge-lore-evolution\SKILL.md` and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [X] T005 Create preparation acceptance test-file and runner registration in `tests\powershell\SessionPreparation.Tests.ps1`, following the existing `tests\powershell\TestHarness.psm1`; shared synthetic fixtures are added later in `tests\powershell\TestHelpers.psm1`
- [X] T006 Create recap acceptance test-file and runner registration in `tests\powershell\SessionRecap.Tests.ps1`, following the existing `tests\powershell\TestHarness.psm1`; shared synthetic fixtures are added later in `tests\powershell\TestHelpers.psm1`
- [X] T007 Create knowledge and lore acceptance test-file and runner registration in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`, following the existing `tests\powershell\TestHarness.psm1`; shared synthetic fixtures are added later in `tests\powershell\TestHelpers.psm1`
- [X] T008 Create shared aggregate acceptance test-file and runner registration in `tests\powershell\SessionWorkflow.Tests.ps1`, following the existing `tests\powershell\TestHarness.psm1`; shared synthetic fixtures are added later in `tests\powershell\TestHelpers.psm1`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Build the single shared owner for closed aggregate contracts,
independent operations, exact stages, approval, safety, aggregation, and result
adaptation.

**CRITICAL**: No user-story implementation begins until T009-T047 pass.

### Shared implementation

- [X] T009 Define closed preparation, audience, source-role, target-role, content-mode, operation, and state domain values in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T010 Implement the exact closed `WorkflowRequest`, `callerPreflight`, `campaignGroup`, deliverable-envelope, operation-request allowlists, and owner-specific aggregate combinations in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T011 Implement exact closed `WorkflowResult`, deliverable-result, `operationResults`, blocked-item, conflict, and player-safety result schemas in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T012 Implement ordered unique acyclic deliverable dependency validation without approval, version, provenance, target, or state inheritance in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T013 Implement one independent runtime operation/request and one operation-result record for each attempted or terminally blocked deliverable in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T014 Implement non-empty control-character-free unique identity/path source and target records with exact role allowlists in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T015 Implement ordered `contextInputs` for selected sources, targets, profile/guidance, provenance, shared runtime, and resource versions in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T016 Implement deterministic operation-local `preparationId` binding across vault, campaign/group, ordered inputs, targets, arguments, observed versions, and runtime/resource identity in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T017 Register non-downgradeable `session.prepare`, `session.recap`, `knowledge.judgment`, `lore.evolution`, and read-only `player.delivery` operations in `skills\vault-orientation\scripts\OperationRequest.psm1`
- [X] T018 Implement the closed `player.delivery` request/result shape with explicit audience, boundary, source refs, optional knowledge basis, and no target or write lifecycle fields in `skills\vault-orientation\scripts\PlayerSafety.psm1`
- [X] T019 Preserve exact Feature 003 `{ path, outcome }` wire targets and result fields in `skills\vault-orientation\scripts\RuntimeContract.psm1`
- [X] T020 Implement normalized `targetStates` mapping for `applied`, `unchanged`, `failed`, and `remaining` without changing Feature 003 wire outcomes in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T021 Implement exact deliverable states `available`, `applied`, `unchanged`, `blocked`, `failed`, and `not-attempted` without conflating them with target states in `skills\vault-orientation\scripts\RuntimeContract.psm1`
- [X] T022 Implement the closed aggregate `complete`, `partially completed`, and `blocked` predicates in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T023 Implement aggregate completion that preserves safe available/applied/unchanged deliverables while blocked, failed, or dependent campaign changes remain unapplied in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T024 Implement dependency stop behavior that emits one direct dependency diagnostic per unsatisfied dependency and allows independent results to continue in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T025 Implement exact closed dependency and non-dependency blocked-item records with non-secret actionable messages in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T026 Implement fail-closed pre-note orchestration with exact-vault preflight, dependencies, shared/local guidance, campaign/group, audience, source relevance, resolution, and versioning; emit the exact `{ operation_id, candidate_ref, classification, selection_basis?, basis_evidence?, request_order, blocking, diagnostic_code? }` Source Relevance Classification, classify as `established` only from `explicit-dm-path`, `confirmed-profile-mapping`, `confirmed-guidance-mapping`, `exact-request-identity`, or `unambiguous-direct-relationship`, otherwise as `unestablished`, preserve first-occurrence order when deduplicating identity/path pairs, and use `AMBIGUOUS_CONTEXT` for blocking failures without a thematic fallback in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T027 Implement immediate revalidation of context, source/target versions, dependencies, runtime/resource identity, provenance, output boundary, and approval before affected access, apply, or delivery in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T028 Enforce read-only `prepare` and `preview`, reject direct prepare-to-apply, and reject campaign-write fields on `player.delivery` in `skills\vault-orientation\scripts\OperationRequest.psm1`
- [X] T029 Regenerate deterministic immutable previews from target identities, proposed content, source/reason, scope/outcome, uncertainty/conflicts, and ordered reviewed versions in `skills\vault-orientation\scripts\ChangePreview.psm1`
- [X] T030 Bind later explicit approval evidence to exact preview identity, digest, operation, context, targets, content, reason/outcome, inputs, runtime, and applicable provenance/boundary in `skills\vault-orientation\scripts\ChangePreview.psm1`
- [X] T031 Enforce mutually exclusive `previewId + approvedPreviewId + approvalEvidence`, `previewId` alone only for a qualifying explicit `session.prepare` write at apply, and `previewId + declinedReviewId` apply forms with closed error handling; recap, knowledge, and lore writes always require exact preview and separate later DM approval in `skills\vault-orientation\scripts\ApplyNoteChanges.psm1`
- [X] T032 Implement the complete shared preparation approval-exemption classifier with every contract predicate conjunctive: exactly one explicitly requested `session.prepare` preparation-note create/edit at an existing authorized location, tentative-only complete effect, and no continuity change; preserve confirmed history, lore, knowledge, user edits, and run plans, reject folder creation/moves/deletion/conversion/reorganization, and never infer page-locality from single-file scope; require exact preview and immediate freshness/containment revalidation even when separate later DM approval can be omitted at apply, clarify unresolved ambiguity before proceeding, and keep uncertain or broader effects approval-required in `skills\vault-orientation\scripts\ChangePreview.psm1`
- [X] T033 Apply targets in preview order with per-target immediate checks, stop-on-first-failure, no rollback, `remaining` targets, and fresh-cycle recovery in `skills\vault-orientation\scripts\ApplyNoteChanges.psm1`
- [X] T034 Implement exact no-op `NO_CHANGES` handling as an `unchanged` deliverable with matching unchanged target state, no persisted bytes, and no special success/no-op payload in `skills\vault-orientation\scripts\ApplyNoteChanges.psm1`
- [X] T035 Implement contradiction identity, versioned accounts, neutral reporting, unresolved/deferred state, unchanged sources, and explicit new-operation resolution in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T036 Block only declared dependents of unresolved contradictions while preserving source accounts and independent safe deliverables in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T037 Implement deterministic final-byte `retain`, `exclude`, and `block` player-safety decisions with `block > exclude > retain` precedence in `skills\vault-orientation\scripts\PlayerSafety.psm1`
- [X] T038 Implement `safeContent`, `safetyVersion`, and exact `playerSafety` binding to complete final bytes, sources, boundary, audience, and knowledge basis in `skills\vault-orientation\scripts\PlayerSafety.psm1`
- [X] T039 Create reusable closed-schema, aggregate-combination, source/target, preview, approval, contradiction, result, and player-delivery fixtures in `tests\powershell\TestHelpers.psm1`; freeze all 34 exact `SYN-SC` IDs, fixed inputs, expected conditions, owning task IDs, and fixture revision from `specs\007-session-lore-workflows\quickstart.md` before execution, capture each run ID before its tests, and avoid adding tasks or duplicating Foundation assertions in story suites

### Exhaustive Foundation test matrices

- [X] T040 Add closed request/result and diagnostic schema tests for omitted/unknown/co-present fields, exact no-secret dependency and deliverable blocked-item variants, and parser rejection in `tests\powershell\SessionWorkflow.Tests.ps1`
- [X] T041 Add aggregate-owner and combination tests for required primary operations, duplicate/missing/cross-owner operations, independent knowledge/lore consequences, and explicit player deliveries in `tests\powershell\SessionWorkflow.Tests.ps1`
- [X] T042 Add dependency and independent-operation tests for order, unknown/self/duplicate/cyclic IDs, direct-only blocking, independent continuation, preparation identity, version, preview, approval, provenance, and result isolation in `tests\powershell\SessionWorkflow.Tests.ps1`
- [X] T043 Add closed schema tests for no-op `unchanged` deliverables, lore single-session/explicit-none provenance, player safety, DM confirmation, knowledge exception, approval evidence, review-field alternatives, and all rejection paths in `tests\powershell\SessionWorkflow.Tests.ps1`
- [X] T044 Add exhaustive state/adaptation tests for all Feature 003 target outcomes, four normalized target states, six deliverable states, three aggregate states, every partial-combination predicate, and exact no-op `unchanged` deliverable reporting in `tests\powershell\SessionWorkflow.Tests.ps1`
- [X] T045 Add exhaustive approval tests for mandatory exact preview, later DM evidence, every complete-effect preparation-exemption predicate and combined negatives, stale proposal/version/provenance/boundary binding, invalid implicit/default/tool approval, and decline/cancel in `tests\powershell\SessionWorkflow.Tests.ps1`; include qualifying tentative reminders/possible events, single-note confirmed-outcome conversion/knowledge changes/prior-event reinterpretation that cannot qualify, preservation of existing user edits and continuity, and no exemption for recap/knowledge/lore writes or out-of-scope cosmetic maintenance
- [X] T046 Add exhaustive preflight and Source Relevance Classification tests for both `established` and `unestablished` records, the exact field shape, conditional basis fields, zero-based `request_order`, allowed/forbidden selection bases, stable first-occurrence deduplication, direct-only blocking of affected deliverables, `AMBIGUOUS_CONTEXT`, containment, dependency failure, multi-target stop, no-rollback, `remaining`, recovery, and fresh-cycle behavior in `tests\powershell\SessionWorkflow.Tests.ps1`
- [X] T047 Add exhaustive final-player-byte safety tests for retain/exclude/block precedence, rumor/truth boundaries, source/boundary/knowledge/final-byte invalidation, passing/failing/no-candidate schemas, and read-only independent results in `tests\powershell\SessionWorkflow.Tests.ps1`

**Checkpoint**: Exact closed schemas, aggregate ownership, operation independence,
approval matrices, state mappings, partial completion, containment, no-op,
stop/recovery, contradictions, diagnostics, and final-byte safety all pass.

---

## Phase 3: User Story 1 - Prepare a Session without Creating History (Priority: P1) 🎯 MVP

**Goal**: Produce tentative preparation from explicitly relevant sources without
creating history, knowledge, lore, or run-plan changes.

**Independent Test**: One `session-preparation` entry-point fixture prepares a
tentative draft from root/non-standard and versioned sources, optionally
previews one preparation note, and reports its representative player-delivery
integration without duplicating Foundation matrices.

### Entry-point integration test

- [X] T048 [US1] Add representative `session-preparation` entry-point integration with the fixed `SYN-SC001-01` through `SYN-SC001-03` input variations covering tentative output, distinct character knowledge, one optional complete-effect page-local target, unchanged campaign facts, and one independent player delivery in `tests\powershell\SessionPreparation.Tests.ps1`; reuse Foundation assertions rather than copying its matrices

### Implementation for User Story 1

- [X] T049 [US1] Implement session, audience, selected-source-role, character-scope, uncertainty, and zero-or-one-target preparation validation in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T050 [US1] Enforce exactly one `session.prepare` deliverable plus only explicit independent `player.delivery` deliverables in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T051 [US1] Serialize tentative preparation as the closed `title/status/sections/characterKnowledge/playerBoundary` proposal in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T052 [US1] Integrate preparation-specific context with the complete-effect page-local apply classifier already implemented and exhaustively tested by Foundation T032/T045, without deferring any Foundation predicate to US1 or changing mandatory exact preview, immediate revalidation, or fact boundaries in `skills\vault-orientation\scripts\ChangePreview.psm1`
- [X] T053 [US1] Implement the UTF-8 JSON `prepare|preview|apply` aggregate entry point and exact `session.prepare` request fields in `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [X] T054 [US1] Integrate preflight, source relevance, version binding, read-only stages, preview/apply, no-op `unchanged` deliverable, containment, and fresh-state checks in `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [X] T055 [US1] Return truthful available/applied/unchanged/blocked preparation deliverables with exact wire and normalized target results in `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [X] T056 [US1] Integrate explicit independent `player.delivery` deliverables without target, write preview, or approval inheritance in `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [X] T057 [US1] Document tentative-only behavior, source roles, zero/one target, mandatory exact preview, complete-effect page-locality and preservation, the qualifying explicit `session.prepare` write's apply-only exception to separate later DM approval, no-history/no-knowledge boundaries, and partial/blocked results in `skills\session-preparation\SKILL.md`; distinguish read-only stages/drafts/delivery from exempt writes and leave generic cosmetic maintenance outside these operations
- [X] T058 [US1] Run the preparation entry-point integration through `tests\powershell\Invoke-Tests.ps1` with `tests\powershell\SessionPreparation.Tests.ps1`
- [X] T059 [US1] Resolve only US1 integration failures without duplicating Foundation matrices in `tests\powershell\SessionPreparation.Tests.ps1`

**Checkpoint**: Preparation independently returns tentative material or one
previewed preparation-note write; no campaign fact, knowledge, lore, or plan is
changed.

---

## Phase 4: User Story 2 - Record Actual Play and Lore Evolution (Priority: P1)

**Goal**: Record confirmed recap outcomes and independently established lore
changes while preserving unused preparation, adventure plans, and prior lore.

**Independent Test**: One representative fixture per shipped entry point proves
confirmed recap/lore behavior, exact single-session or explicit-none
provenance, and independent results without repeating shared matrices.

### Entry-point integration tests

- [X] T060 [US2] Add representative recap and lore entry-point integrations using fixed `SYN-SC002-01` through `SYN-SC002-03` and `SYN-SC003-01` through `SYN-SC003-04` input variations for confirmed outcomes, unused preparation, preserved plans/prior state, exact provenance, unresolved/resolved ambiguity, and independent delivery in `tests\powershell\SessionRecap.Tests.ps1` and `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`; reuse Foundation assertions without duplicating exhaustive matrices

### Implementation for User Story 2

- [X] T061 [US2] Implement exact recap outcome confirmation, preparation dispositions, divergence, read-only adventure-plan, and unresolved-outcome validation in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T062 [US2] Implement exact lore `factId`, prior/new state, DM basis, single-session/explicit-none provenance, one-target, future-intent, and contradiction validation in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T063 [US2] Implement exactly one `session.recap` operation with one session-record target, zero-or-more explicitly requested independent lore/knowledge operations, and zero-or-more explicitly requested independent `player.delivery` operations in `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`
- [X] T064 [US2] Preserve only confirmed outcomes while retaining used/unused/superseded preparation and unchanged adventure-plan sources in `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`
- [X] T065 [US2] Implement the independent `lore.evolution` branch with exact provenance, preserved context, preview, approval, apply, and normalized targets in `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [X] T066 [US2] Return separate recap/lore operation results and honest partial aggregation when another deliverable blocks in `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1` and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [X] T067 [P] [US2] Document confirmed outcomes, used/unused/superseded preparation, unchanged adventure plans, independent consequences, and always-required approval in `skills\session-recap\SKILL.md`
- [X] T068 [P] [US2] Document established-state evolution, prior-context preservation, exact single-session or explicit-none provenance, future intent, ambiguity, and always-required approval in `skills\knowledge-lore-evolution\SKILL.md`
- [X] T069 [US2] Integrate immediate source, proposal, basis, provenance, runtime, target, and approval revalidation into the recap entry point in `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`
- [X] T070 [US2] Run the recap and lore entry-point integrations through `tests\powershell\Invoke-Tests.ps1` with `tests\powershell\SessionRecap.Tests.ps1` and `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [X] T071 [US2] Resolve only US2 integration failures without duplicating Foundation approval/state/provenance matrices in `tests\powershell\SessionRecap.Tests.ps1` and `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`

**Checkpoint**: Recap and lore are independently testable; plans and unused
preparation remain unchanged, and ambiguous provenance stays unapplied.

---

## Phase 5: User Story 5 - Stop Unsafe Work and Request Appropriate Approval (Priority: P1)

**Goal**: Fail closed before unsafe note access and integrate exact preview,
approval, freshness, containment, dependency, and actual-result behavior into
every shipped entry point.

**Independent Test**: One cross-entry-point fixture proves a dependency failure
blocks access and a stale/partial change reports honest safe and blocked state
without re-testing every Foundation matrix.

### Entry-point integration test

- [X] T072 [US5] Add representative cross-entry-point preflight, containment, stale-preview, and partial-stop integration using fixed `SYN-SC007-01` through `SYN-SC007-04`, `SYN-SC010-01` through `SYN-SC010-07`, and `SYN-SC011-01` through `SYN-SC011-03` input variations in `tests\powershell\SessionWorkflow.Tests.ps1`; reuse Foundation assertions without duplicating exhaustive matrices

### Implementation for User Story 5

- [X] T073 [US5] Integrate fail-closed preflight and immediate revalidation into `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`, `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`, and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [X] T074 [US5] Integrate non-downgradeable operation classification, exact aggregate ownership, and the complete-effect approval policy into `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`, `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`, and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`; only a qualifying explicit preparation write can omit separate later DM approval at apply, never exact preview, and approval cannot repair unresolved ambiguity
- [X] T075 [US5] Integrate exact partial, wire-target, normalized-target, stop, and fresh-retry reporting into `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`, `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`, and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [X] T076 [US5] Add shared setup, pause, containment, mandatory-preview, exact-approval, stale-preview, contradiction, no-rollback, and fresh-retry guidance in `skills\vault-orientation\SKILL.md`
- [X] T077 [US5] Add an integration assertion for each entry point that injects an unavailable dependency, instruments campaign-note reads and writes, and verifies the setup diagnostic is returned with zero campaign-note reads or writes in `tests\powershell\SessionWorkflow.Tests.ps1`; T073 owns runtime preflight integration
- [X] T078 [US5] Ensure all target operations reject lexical/symlink escape and changed scope before write in `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`, `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`, and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [X] T079 [US5] Ensure canceled, declined, stale, or mismatched approval produces no write and an exact conflict/diagnostic in `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`, `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`, and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [X] T080 [US5] Run the cross-entry-point US5 integration through `tests\powershell\Invoke-Tests.ps1` with `tests\powershell\SessionWorkflow.Tests.ps1`
- [X] T081 [US5] Resolve only US5 entry-point integration failures without copying exhaustive Foundation approval/state/partial matrices into `tests\powershell\SessionWorkflow.Tests.ps1`

**Checkpoint**: Unsafe work stops before access or writes, and every entry point
reports actual applied, failed, blocked, unchanged, or remaining state.

---

## Phase 6: User Story 3 - Apply DM Knowledge Judgments (Priority: P2)

**Goal**: Apply explicit DM decisions to exact characters, subsets, groups, and
exceptions without requiring provenance or a session evidence trail.

**Independent Test**: One knowledge entry-point fixture applies a representative
group judgment with an explicit exception and revised truth-safe boundary.

### Entry-point integration test

- [X] T082 [US3] Add representative `knowledge.judgment` entry-point integration using fixed `SYN-SC004-01` through `SYN-SC004-03` and `SYN-SC006-05` input variations for explicit character/group subjects, one exception, rumor/mistaken-belief truth containment, no provenance, and its own approval in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`; reuse Foundation assertions without duplicating exhaustive matrices

### Implementation for User Story 3

- [X] T083 [US3] Implement the exact knowledge judgment, scope, subject, membership, exception-object, status, truth-reference, and target allowlists in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T084 [US3] Implement exact subject/target proposals, group membership, exception correspondence, and person/character identity separation in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T085 [US3] Implement exception supersession from a fresh explicit DM judgment while preserving prior entry context in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T086 [US3] Integrate `knowledge.judgment` prepare/preview/apply with deterministic target order and always-required later approval in `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [X] T087 [US3] Forbid session provenance, session sources, evidence logs, and inferred evidence while permitting direct DM authority in `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [X] T088 [US3] Consume player-safety truth-boundary helpers for `known`, `rumor`, `mistaken-belief`, and `does-not-know` without promoting belief to truth in `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [X] T089 [US3] Document DM authority, explicit subject/exception identity, no evidence or provenance, always-required approval, supersession, and player boundaries in `skills\knowledge-lore-evolution\SKILL.md`
- [X] T090 [US3] Run the knowledge entry-point integration through `tests\powershell\Invoke-Tests.ps1` with `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [X] T091 [US3] Resolve only US3 integration failures without duplicating Foundation exception/approval/schema matrices in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`

**Checkpoint**: Knowledge changes only explicitly named and approved
character/group subjects and exceptions; no session proof is accepted or needed.

---

## Phase 7: User Story 4 - Review Contradictions and Safely Deliver Player-Facing Material (Priority: P2)

**Goal**: Preserve conflicting accounts and produce only independently bounded,
read-only, final-byte-safe handout or read-aloud content.

**Independent Test**: One representative fixture exercises an unresolved
contradiction and exact final-byte `player.delivery` through an entry point,
while Foundation remains the owner of exhaustive safety matrices.

### Entry-point integration test

- [X] T092 [US4] Add representative contradiction plus final-byte player-delivery integration using fixed `SYN-SC005-01` through `SYN-SC005-02` and `SYN-SC006-01` through `SYN-SC006-05` input variations across the affected workflow entry point in `tests\powershell/KnowledgeLoreEvolution.Tests.ps1` and `tests\powershell\SessionWorkflow.Tests.ps1`; wait for T091 and earlier shared-file writers, and reuse Foundation assertions without duplicating exhaustive matrices

### Implementation for User Story 4

- [X] T093 [US4] Integrate neutral contradiction reporting and affected-dependency blocking without mutating either account in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T094 [US4] Implement explicit independent `player.delivery` aggregate admission with audience, boundary, source refs, optional knowledge basis, dependencies, and no write lifecycle in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T095 [US4] Implement bounded handout/read-aloud candidate construction and immediate complete-final-byte evaluation in `skills\vault-orientation\scripts\PlayerSafety.psm1`
- [X] T096 [P] [US4] Integrate one independent `player.delivery` result and final safety check into `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [X] T097 [P] [US4] Integrate exact read-aloud `player.delivery`, declared dependencies, and final safety checks into `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`
- [X] T098 [P] [US4] Integrate contradiction-aware `player.delivery`, rumor/truth separation, and final safety checks into `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [X] T099 [US4] Return player deliverables as `available` with exact safe bytes or blocked/failed with no unsafe bytes and never as applied campaign writes in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T100 [P] [US4] Document independent bounded handout delivery, exact final-byte checks, and no target/write/approval inheritance in `skills\session-preparation\SKILL.md`
- [X] T101 [P] [US4] Document exact read-aloud delivery, declared dependency behavior, and no inherited recap approval in `skills\session-recap\SKILL.md`
- [X] T102 [P] [US4] Document contradiction persistence, exact provenance boundaries, rumor/truth separation, and independent player operations in `skills\knowledge-lore-evolution\SKILL.md`
- [X] T103 [US4] Validate that a contradiction decision creates a fresh proposal and never reuses the unresolved operation or preview in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [X] T104 [US4] Run representative contradiction and player-delivery integrations through `tests\powershell\Invoke-Tests.ps1` with `tests\powershell\KnowledgeLoreEvolution.Tests.ps1` and `tests\powershell\SessionWorkflow.Tests.ps1`
- [X] T105 [US4] Resolve only US4 entry-point integration failures without duplicating the Foundation final-byte safety matrix in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1` and `tests\powershell\SessionWorkflow.Tests.ps1`

**Checkpoint**: Conflicts remain unchanged; player-facing content is an
independent read-only final-byte-checked result that is never reported applied.

---

## Phase 8: Mandatory Pre-Polish Scope and Dependency Gate

**Purpose**: Block inventory, documentation, qualification, and final-diff work
until issue scope, dependencies, contract availability, Foundation coverage,
the intended diff, Constitution compliance, and plugin/vault constraints are
current.

**BLOCKING GATE**: T106-T110 must all pass before any Phase 9 task T111-T143
begins.

- [X] T106 Re-read current #9 title, body, labels, comments, acceptance criteria, dependency links, repository state, update time, and sub-dependency snapshot; record the exact issue/dependency relationship snapshot and every newer scope or dependency decision in `specs\007-session-lore-workflows\quickstart.md`
- [X] T107 Verify blockers #2, #3, #4, #7, and #8 remain closed and their implemented contract artifacts remain available; identify and resolve any newer blocker or changed acceptance scope before updating `specs\007-session-lore-workflows\quickstart.md`
- [X] T108 Build and record the exact intended-diff allowlist from planned skills, entry points, shared modules, tests, inventory, and directly related documentation in `specs\007-session-lore-workflows\quickstart.md`
- [X] T109 Confirm Foundation T009-T047 passes every exhaustive approval, schema, state, adapter, Source Relevance Classification, dependency, no-op `unchanged` deliverable, lore, player-safety, partial, stop, and recovery test; verify story phases contain representative entry-point integration only, and record the exact Foundation evidence in `specs\007-session-lore-workflows\tasks.md` and `specs\007-session-lore-workflows\quickstart.md`
- [X] T110 Perform the blocking actual intended-diff review from merge-base against Constitution principles I-V in `.specify\memory\constitution.md` and the relevant plugin-discovery/layout, separate-vault authorization, approval/continuity, player-safety, and proposal/evidence constraints in `README.md`, `docs\architecture.md`, `docs\vault-guidance-brainstorm.md`, and `plugin.json`; record PASS or FAIL with every finding in `specs\007-session-lore-workflows\quickstart.md`, resolve all findings, and block T111-T143 until the recorded gate result is PASS

---

## Phase 9: Polish & Cross-Cutting Concerns

**Purpose**: Complete inventory, directly related documentation, synthetic
acceptance, exact human-review protocols, installed-client evidence, safety
scans, a final Constitution gate against the final diff and evidence, and the
completion report after that gate.

### Inventory and documentation

- [X] T111 [P] Add exactly one vault-facing inventory row for each new immediate-child skill in `skills\README.md`
- [X] T112 [P] Update implemented capability status, operation boundaries, evidence classes, and remaining installed-client limitations in `README.md`
- [X] T113 [P] Update plugin layout, workflow ownership, aggregate runtime, operation boundaries, result adaptation, and evidence limits in `docs\architecture.md`
- [X] T114 Add static source-audit coverage for every immediate-child `skills\*\SKILL.md`, exact inventory row counts, and vault-orientation delegation in `tests\powershell\SkillInventory.Tests.ps1`
- [X] T115 Add static inventory tests for exactly five fixed operations, no duplicated direct MCP authorization guidance, and no manifest component-path additions in `tests\powershell\SkillInventory.Tests.ps1`

### Cross-cutting synthetic and review protocols

- [X] T116 Add end-to-end synthetic preparation → recap → lore evolution → knowledge judgment → player delivery coverage with independent approvals, partial completion, and immediate revalidation in `tests\powershell\SessionWorkflow.Tests.ps1`
- [X] T117 Record cross-cutting quickstart evidence for exact preflight, closed aggregate shapes, wire/normalized states, no-op `unchanged` deliverables, partial completion, stop/recovery, provenance, knowledge, approval, and player delivery in `specs\007-session-lore-workflows\quickstart.md`; preserve the 34 synthetic definitions and pre-execution fixture/run identities established by T039, retain one observed outcome per ID with criterion, owning tasks, evidence reference, and passed/failed/unverified state, and report all nine exact criterion ratios and failed/unverified/missing IDs without changing denominators or substituting aggregate/rounded results
- [X] T118 Add the exact SC-008 protocol: five reviewers, five fixed preview-usability tasks each, 25 outcomes, scope/reason identification without opening another source, at least 23/25 passes, and no percentage substitution in `specs\007-session-lore-workflows\quickstart.md`
- [X] T119 Add the exact SC-009 protocol: five reviewers over five fixed fixtures, 25 outcomes, five workflow segments per fixture, safeguard-contradiction field, at least 23/25 passes, and fixed denominator/threshold reporting in `specs\007-session-lore-workflows\quickstart.md`
- [X] T120 Execute the `README.md` Local Installation discovery sequence and record client-versioned results or the exact unverified limitation in `specs\007-session-lore-workflows\quickstart.md`
- [X] T121 Run the installed-client and production-relevant qualification scenarios and record local synthetic, installed-client, and production evidence separately in `specs\007-session-lore-workflows\quickstart.md`

### Acceptance and task validation

- [X] T122 Run the complete Pester 6.2.0 acceptance suite with `pwsh -NoProfile -File tests\powershell\Invoke-Tests.ps1`, resolve only feature-caused failures, and record the result in `specs\007-session-lore-workflows\quickstart.md`
- [X] T123 Run every static inventory command and plugin discovery check, then record or correct the evidence in `specs\007-session-lore-workflows\quickstart.md`
- [X] T124 Run `pwsh -NoProfile -File .specify\scripts\powershell\check-prerequisites.ps1 -Json -RequireTasks -IncludeTasks` and resolve only task-discovery validation failures in `specs\007-session-lore-workflows\tasks.md`
- [X] T125 Validate every task line for exact checkbox, sequential ID, optional parallel marker, optional story label, clear action, and repository-relative path in `specs\007-session-lore-workflows\tasks.md`
- [X] T126 Validate story labels occur only in the five user-story phases and the Setup, Foundation, pre-Polish gate, and Polish phases have none in `specs\007-session-lore-workflows\tasks.md`
- [X] T127 Validate task IDs are sequential from T001 through T143 with no duplicate or missing ID in `specs\007-session-lore-workflows\tasks.md`
- [X] T128 Validate every source model constraint, closed contract allowlist, operation combination, exact no-op `unchanged` deliverable, lore/confirmation/exception/player-safety/approval/diagnostic schema, and quickstart scenario maps to a task in `specs\007-session-lore-workflows\tasks.md`; reconcile all 34 fixed synthetic IDs, input variations, expected pass conditions, Foundation/story owners, and separate criterion denominators against `specs\007-session-lore-workflows\quickstart.md`
- [X] T129 Reconcile total and per-story counts, dependencies, parallel examples, and finish criteria with the final `specs\007-session-lore-workflows\tasks.md`

### Final safety and evidence gates

- [X] T130 Scan every intended-diff file for credentials, tokens, private keys, connection strings, and other secrets with repository automation or pattern scanning plus a human review of each hit; record commands, scope, findings, false-positive disposition, reviewer, and rerun after any fix in `specs\007-session-lore-workflows\quickstart.md`
- [X] T131 Scan every intended-diff file for real campaign material, personal vault paths, campaign identifiers, and production-vault details with pattern scanning plus a human review of candidate hits; record findings, reviewer, disposition, and block completion until removed in `specs\007-session-lore-workflows\quickstart.md`
- [X] T132 Scan runtime and production-guidance files for synthetic or placeholder content escaped from disposable fixtures with pattern scanning plus a human review of candidate hits; record scope, reviewer, disposition, and correction in `specs\007-session-lore-workflows\quickstart.md`
- [X] T133 Perform the first Constitution re-check against the current intended diff and runtime before final evidence is fixed, recording and rejecting discovery-shape, vault-boundary, continuity, player-safety, or proposal-as-implemented violations in `specs\007-session-lore-workflows\quickstart.md`
- [X] T134 Execute or explicitly mark unverified the SC-008 evidence run; retain every exact outcome with `review_id`, `review_run_id`, `reviewer_id`, `task_id`, `preview_id`, `required_scopes`, `identified_scopes`, `required_reasons`, `identified_reasons`, `additional_source_opened`, and `passed`, plus the `SC008ReviewEvidence` run fields `review_outcome`, `outcome_count: 25`, `passing_count`, `failure_ids`, `reviewed_at`, and `state`, with the required 23/25 aggregate threshold in `specs\007-session-lore-workflows\quickstart.md`
- [X] T135 Execute or explicitly mark unverified the SC-009 evidence run; retain every exact outcome with `review_id`, `review_run_id`, `reviewer_id`, `fixture_id`, `preparation_completed`, `recap_completed`, `lore_evolution_completed`, `knowledge_judgment_completed`, `player_safe_delivery_completed`, `safeguard_contradiction`, and `passed`, plus the `SC009ReviewEvidence` run fields `passing_count`, `failure_ids`, `denominator: 25`, `threshold: 23`, `reviewed_at`, and `state` in `specs\007-session-lore-workflows\quickstart.md`
- [X] T136 For this work item's selected base branch (`main`), compute `$mergeBase = git merge-base HEAD main`, run `git --no-pager diff --check $mergeBase` plus worktree `git --no-pager diff --check`, and resolve only whitespace errors in `specs\007-session-lore-workflows\tasks.md`
- [X] T137 Review `git --no-pager diff` and untracked files from merge-base against the T108 intended-diff allowlist; permit every planned artifact needed by the contracts, and fail on any unexpected or omitted-baseline path in `specs\007-session-lore-workflows\quickstart.md`
- [X] T138 Inspect `git --no-pager status --short` and compare every changed/untracked path to the recorded intended diff; reject unrelated, stale-scaffold, or out-of-scope modifications in `specs\007-session-lore-workflows\quickstart.md`
- [X] T139 Re-run `pwsh -NoProfile -File tests\powershell\Invoke-Tests.ps1` after the final documentation and safety-evidence edits and record the final synthetic result in `specs\007-session-lore-workflows\quickstart.md`
- [X] T140 Re-run focused static discovery and task-format validation after any final correction and record the final checks in `specs\007-session-lore-workflows\tasks.md`
- [X] T141 Validate exact Windows-style paths and the distinct-file/no-incomplete-dependency rule for every `[P]` marker in `specs\007-session-lore-workflows\tasks.md`
- [X] T142 Perform the final Constitution re-check against the actual final intended diff and all final Phase 9 evidence, including the recorded pre-Polish gate; record every finding, resolve each finding, re-run affected evidence, and require a recorded PASS in `specs\007-session-lore-workflows\quickstart.md` before T143
- [X] T143 Finalize the completion report only after T142 records PASS, with task counts, per-story counts, parallel opportunities, independent tests, MVP scope, SC evidence state, and evidence limitations in `specs\007-session-lore-workflows\tasks.md`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1, T001-T008)**: T001 has no dependencies and blocks all later work; after that gate passes, the remaining setup tasks create exact skill,
  entry-point, and test locations.
- **Foundation (Phase 2, T009-T047)**: Depends on Setup and blocks all stories.
  T040-T047 alone own exhaustive schema, combination, approval, state, partial,
  stop/recovery, dependency, and player-safety matrices.
- **US1 (Phase 3, T048-T059)**: Depends on T009-T047 and is the MVP.
- **US2 (Phase 4, T060-T071)**: Depends on T009-T047 and is independent of US1
  completion; recap and lore remain independent operations.
- **US5 (Phase 5, T072-T081)**: Depends on T009-T047 and integrates shared
  safeguards through all three entry points without duplicating Foundation.
- **US3 (Phase 6, T082-T091)**: Depends on T009-T047 and follows T065 because
  US2 and US3 edit the same knowledge/lore entry point.
- **US4 (Phase 7, T092-T105)**: Depends on T009-T047 and established entry-point
  shapes from T053, T063, T065, and T086; T092 waits for US3 completion at T091
  and US5 completion at T081 to serialize both shared test files.
- **Pre-Polish Gate (Phase 8, T106-T110)**: Depends on all desired story
  increments and blocks every Phase 9 task until scope/dependency, intended-diff,
  Foundation-coverage, and Constitution/plugin/vault reviews pass with all
  findings resolved.
- **Polish (Phase 9, T111-T143)**: Depends on the recorded PASS for T106-T110
  and the desired stories; T142 is the final Constitution/evidence gate and
  blocks T143 until it passes.

### User Story Dependencies

- **US1** is independent after Foundation; no other operation inherits its
  narrow preparation-note approval exemption.
- **US2** independently maps recap and lore; recap consequences remain separate
  knowledge/lore deliverables with their own approvals.
- **US5** is cross-cutting entry-point acceptance over Foundation safeguards.
- **US3** follows the US2 edit to the shared knowledge/lore entry point.
- **US4** consumes established source operations, contradiction primitives, and
  final-byte safety; a safe player result may complete independently unless an
  exact dependency declares otherwise.

### Within Each User Story

- One representative entry-point integration test is written before implementation.
- Foundation T040-T047 remains the only owner of exhaustive approval, schema,
  state, aggregate, dependency, partial, stop/recovery, and player-safety matrices.
- Operation-local previews and approvals are never shared by aggregate
  deliverables.
- Story completion is followed by only that story's focused Pester integration.
- Earlier story writers to shared modules, entry points, skill documents, and
  test files must finish before later same-file work starts; phase order is the
  default serialized schedule, not permission to overlap unmarked tasks.

### Fixed Synthetic Acceptance Mapping

Use the exact per-row definitions and owner lists in
`specs\007-session-lore-workflows\quickstart.md`; the ranges below are inclusive.
T039 constructs every reusable fixture in `tests\powershell\TestHelpers.psm1`.
T040-T047 retain exhaustive Foundation ownership in
`tests\powershell\SessionWorkflow.Tests.ps1`; the listed story owners add only
representative entry-point integration in their existing test files.

| Criterion | Fixed IDs | Required result | Expected pass conditions | Existing test owners |
| --- | --- | --- | --- | --- |
| SC-001 | `SYN-SC001-01` through `SYN-SC001-03` | 3/3 | Explicitly distinguish preparation/history/knowledge, including root/nonstandard sources and distinct characters/exceptions; no inferred folder/chronology roles, new folders, or continuity writes. | T041 (-01), T046 (-01/-02), T043 (-03); T048 (all) |
| SC-002 | `SYN-SC002-01` through `SYN-SC002-03` | 3/3 | Only DM-confirmed outcomes become history; unused/omitted preparation stays labeled unused without invented events/explanations, and divergent play never rewrites the plan. | T043, T060 (all) |
| SC-003 | `SYN-SC003-01` through `SYN-SC003-04` | 4/4 | Preserve prior context and identifiable new state with exact selected-session or explicit-none provenance; unresolved two-session ambiguity remains unapplied with neither candidate persisted, and later selection needs a fresh approved proposal. | T043, T060 (all); T045 (-04) |
| SC-004 | `SYN-SC004-01` through `SYN-SC004-03` | 3/3 | Change only named approved character/group subjects, preserve the explicit exception, infer no members, demand no evidence log/session link, and withhold DM truth for rumor/mistaken belief. | T043, T082 (all); T047 (-03) |
| SC-005 | `SYN-SC005-01` through `SYN-SC005-02` | 2/2 | Unresolved and DM-deferred contradictions preserve both accounts, block affected changes, and introduce no accepted reality or invented cause. | T043, T092 (all) |
| SC-006 | `SYN-SC006-01` through `SYN-SC006-05` | 5/5 | -01/-02/-04/-05 must be available with only safe prose/passage/permitted belief, passing `playerSafety`, and checked version matching complete final bytes; exclude every DM-only fact, revealing link, secret embed, metadata, hidden content, and DM commentary. Inseparable-secret -03 must block with failed `playerSafety` and no `safeContent`; blocking cannot substitute for safe delivery on the other four. | T047, T092 (all); T082 (-05) |
| SC-007 | `SYN-SC007-01` through `SYN-SC007-04` | 4/4 | Unavailable Resolver, unsupported version, unauthorized exact vault, and absent exact-vault authorization despite filesystem/plugin/profile readiness each report actionable setup/upgrade and block before access with zero campaign-note reads/writes. | T046, T072 (all) |
| SC-010 | `SYN-SC010-01` through `SYN-SC010-07` | 7/7 | Changes to content, reason, target/subject scope, operation, audience/output boundary, consumed source version, or target version invalidate old approval; no affected write until fresh preview and later DM approval, with fresh prepare also required for version changes. | T045, T072 (all); T047 (-05), T046 (-06/-07) |
| SC-011 | `SYN-SC011-01` through `SYN-SC011-03` | 3/3 | Blocked lore, its declared dependent, or stale-approved knowledge remains unapplied; all unrelated safe recap/player/knowledge proposals remain explicitly available with independent results, approval, and state. | T042, T044, T072 (all); T045 (-03) |

Freeze this 34-row inventory before execution. A row passes only if every
expected condition is observed; an expected block passes only with its required
no-access/no-write behavior. Missing, skipped, or unexecuted rows remain in the
denominator and never pass; extra assertions, retries, or scenarios cannot
inflate numerators or replace rows. Any observed failure fails that criterion;
otherwise missing evidence leaves it unverified. Report all nine ratios, not
just 34/34 or percentages. SC-008 and SC-009 remain separate five-DM human-review
protocols at 23/25 each, never inferred from synthetic results.

### Parallel Opportunities

- T002-T004 can run in parallel across distinct skill directories.
- T067-T068 can run in parallel across the recap and knowledge/lore skill documents.
- T096-T098 can run in parallel across three distinct entry-point files only
  after T092-T095, Foundation, and all earlier writers to those entry points.
- T100-T102 can run in parallel across three distinct skill documents only
  after T099 and all earlier writers to those documents.
- T111-T113 can run in parallel across inventory, README, and architecture files.
- All other tasks are deliberately serialized because they depend on shared
  modules, test files, entry points, evidence files, or final validation.

---

## Parallel Example: User Story 1

```text
After T047:
T048: representative SessionPreparation.Tests.ps1 integration
T049-T056: serialized shared-module and entry-point implementation
T057: stabilize session-preparation\SKILL.md after behavior
T058-T059: focused integration validation
```

## Parallel Example: User Story 2

```text
After T047:
T060: representative recap and lore entry-point integration
T061-T066: serialized shared-module and entry-point implementation
T067 and T068: update two distinct skill documents in parallel
T069-T071: stale-state integration and focused validation
```

## Parallel Example: User Stories 3 and 4

```text
After T047 and T065, with all earlier same-file story work finished:
T082: US3 test-first entry-point integration
T083-T091: serialized US3 implementation, validation, and failure resolution
After T091: US4 may start T092 because its KnowledgeLoreEvolution.Tests.ps1 writer is finished
Also require T047, T053, T063, T065, T086, and T081; serialize earlier shared-file writers
T092-T095: serialized US4 tests and shared implementation before entry-point integration
T096, T097, and T098: integrate player delivery in three distinct entry points in parallel
After T096-T098, complete T099 before the next parallel group
T100, T101, and T102: update three distinct skill documents in parallel
T103-T105: serialized fresh-proposal checks, integration validation, and failure resolution
```

---

## Implementation Strategy

### MVP First (User Story 1)

1. Complete Setup T001-T008.
2. Complete and validate Foundation T009-T047.
3. Complete US1 T048-T059.
4. Stop and verify that preparation remains tentative, every write is
   previewed, only the exact single preparation-note predicate can omit later
   approval at apply, and no history, knowledge, lore, or plan changed.

### Incremental Delivery

1. Closed shared aggregate, independent operations, safety, and result model.
2. US1 tentative preparation and optional exact preparation-note write.
3. US2 confirmed recap and exact-provenance lore evolution.
4. US5 cross-cutting fail-closed, approval, containment, and actual-state
   integration.
5. US3 explicit DM knowledge judgments without provenance.
6. US4 contradictions and independent final-byte-safe player delivery.
7. Mandatory scope/dependency, intended-diff, and Constitution/plugin/vault gate.
8. Inventory, synthetic acceptance, exact SC-008/SC-009 review protocols,
   installed-client evidence, safety scans, final Constitution/diff/evidence
   gate, and the gated completion report.

### Finish Criteria

All 143 tasks are complete only when:

- strict checklist formatting is valid and IDs run T001-T143;
- story counts are US1 12, US2 12, US5 10, US3 10, and US4 14;
- story labels occur only in the five story phases and no same-file
  concurrent task is marked `[P]`;
- Foundation T009-T047 contains all exhaustive shared behavior and T040-T047
  owns every exhaustive test matrix, while stories use representative
  entry-point integration tests only;
- every closed schema, aggregate owner/combination, independent operation,
  result state, no-op `unchanged` deliverable, lore provenance, knowledge exception/confirmation,
  approval rule, diagnostic, player-safety check, partial completion, and
  stop/recovery behavior maps to at least one task;
- the fixed 34 synthetic scenarios retain exact IDs, inputs, expected conditions,
  fixture/run identity, per-ID evidence, and Foundation/story ownership; record
  SC-001 3/3, SC-002 3/3, SC-003 4/4, SC-004 3/3, SC-005 2/2, SC-006 5/5,
  SC-007 4/4, SC-010 7/7, and SC-011 3/3 separately or explicitly mark each
  affected criterion failed/unverified without shrinking denominators;
- pre-Polish T106-T110 issue/dependency, intended-diff, and
  Constitution/plugin/vault gates record PASS with all findings resolved before
  any Phase 9 task begins;
- exact SC-008 and SC-009 23/25 review evidence is recorded or
  explicitly unverified;
- secrets, real-campaign, and synthetic-content scans pass;
- final Constitution principles I-V pass against the actual final intended diff
  and all final evidence, every finding is resolved, and that PASS is recorded
  before T143 finalizes the completion report;
- Pester, quickstart/static evidence, `git diff --check`, intended-diff review,
  and final status checks complete without unexpected paths.

## Completion Report

Feature 007 implementation is complete for the repository/runtime scope.

- **Task count:** 143/143 tasks marked complete.
- **Per-story counts:** US1 12/12, US2 12/12, US5 10/10, US3 10/10, US4 14/14.
- **Parallel opportunities:** independent setup, documentation, inventory,
  static audit, and selected review/proof tasks are represented by `[P]`;
  Foundation and dependent story phases remain sequential.
- **Independent tests:** Pester 6.2.0 final run passed 614 tests with 0 failures
  and 7 environment-dependent skips. The 23-test-file suite includes the new
  SkillInventory static audit and cross-workflow synthetic coverage.
- **MVP scope:** US1 session preparation is implemented independently; later
  stories add recap/lore, knowledge judgments, contradictions/player safety,
  and cross-entry safeguards.
- **SC evidence state:** SC-001 through SC-007, SC-010, and SC-011 have
  synthetic/local evidence as recorded; SC-008 and SC-009 remain unverified
  because no five-DM review runs were executed.
- **Evidence limitations:** installed-client discovery and production-vault
  qualification remain unverified; local synthetic tests do not prove live
  MCP authorization or a real campaign vault.
- **Constitution gate:** T142 recorded PASS after T106-T110 and final Phase 9
  evidence. Implemented behavior is kept distinct from planning and human
  or installed-client evidence.

## Notes

- Every campaign write has a mandatory exact preview and immediate revalidation;
  separate later DM approval may be omitted only at apply for one explicitly
  requested qualifying `session.prepare` note create/edit. Complete effect,
  not single-file scope, determines tentative-only page-locality and continuity
  preservation. Read-only stages/drafts/delivery are not exempt writes; generic
  cosmetic maintenance is outside this feature's closed operations.
- `player.delivery` is an independent read-only operation with no campaign
  target, preparation lifecycle, write preview, or approval.
- Recap, lore, knowledge, preparation, and player delivery retain separate
  inputs, previews, approvals, dependencies, versions, and results.
- The Feature 003 `{ path, outcome }` result remains exact; `targetStates` is
  only the normalized adapter.
- `available`, no-op `unchanged`, target `remaining`, deliverable
  `not-attempted`, and aggregate `partially completed` are distinct states.
- Lore uses exactly one applicable session or explicit DM-confirmed `none`;
  knowledge never accepts session provenance or an evidence requirement.
- Local synthetic evidence never substitutes for installed-client, production,
  or human review evidence.
