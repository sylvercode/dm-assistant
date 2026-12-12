---
description: "Task list for end-to-end session and lore workflow implementation"
---

# Tasks: End-to-End Session and Lore Workflows

**Input**: Design documents from `/specs/007-session-lore-workflows/`

**Prerequisites**: `specs\007-session-lore-workflows\plan.md`,
`specs\007-session-lore-workflows\spec.md`,
`specs\007-session-lore-workflows\research.md`,
`specs\007-session-lore-workflows\data-model.md`,
`specs\007-session-lore-workflows\contracts\`, and
`specs\007-session-lore-workflows\quickstart.md`

**Tests**: Synthetic Pester 6.2.0 acceptance coverage is explicitly required by
the implementation plan and quickstart. Tests use only disposable vaults and
the test-only authorization provider.

**Organization**: Tasks are grouped by user story. Setup and Foundation are
shared first, five user-story phases follow, and Polish is last. Every task
names the exact repository-relative path it changes or validates.

**Finish count**: 148 tasks.

## Format: `- [ ] [ID] [P?] [Story?] Description with path`

- **[P]**: The task edits a different file and has no incomplete dependency on
  concurrent work.
- **[Story]**: Required only in user-story phases.
- Same-file edits and dependent edits remain deliberately serialized.

## Phase 1: Setup

**Purpose**: Establish the three portable entry points and focused acceptance
locations without changing plugin manifest structure.

- [ ] T001 [P] Create the `session-preparation` skill skeleton in `skills\session-preparation\SKILL.md` and `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [ ] T002 [P] Create the `session-recap` skill skeleton in `skills\session-recap\SKILL.md` and `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`
- [ ] T003 [P] Create the `knowledge-lore-evolution` skill skeleton in `skills\knowledge-lore-evolution\SKILL.md` and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T004 Create preparation acceptance coverage in `tests\powershell\SessionPreparation.Tests.ps1` following `tests\powershell\TestHarness.psm1`
- [ ] T005 Create recap acceptance coverage in `tests\powershell\SessionRecap.Tests.ps1` following `tests\powershell\TestHarness.psm1`
- [ ] T006 Create knowledge/lore acceptance coverage in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1` following `tests\powershell\TestHarness.psm1`
- [ ] T007 Create shared aggregate acceptance coverage in `tests\powershell\SessionWorkflow.Tests.ps1` following `tests\powershell\TestHarness.psm1`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Build the closed aggregate, independent operations, exact
prepare/preview/apply lifecycle, safety, aggregation, and result adapter
contracts consumed by every story.

**CRITICAL**: No user-story implementation begins until T008-T046 pass.

- [ ] T008 Define the closed preparation, audience, source-role, target-role, content-mode, and bounded-operation domain values in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T009 Implement the exact closed `WorkflowRequest`, `callerPreflight`, `campaignGroup`, deliverable-envelope, and operation-request allowlists in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T010 Implement the exact closed `WorkflowResult`, deliverable-result, `operationResults`, blocked-item, conflict, and player-safety result schemas in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T011 Implement ordered unique acyclic `deliverableId` dependency validation without state, approval, provenance, version, or target inheritance in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T012 Enforce one independent runtime operation/request and one operation result for each attempted or terminally blocked deliverable in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T013 Implement canonical non-empty unique source and target `{ identity, path }` records with role-specific closed allowlists and no control characters in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T014 Implement ordered `contextInputs` records for selected sources, targets, profile/guidance, provenance, shared runtime, and resource versions in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T015 Implement deterministic `preparationId` binding across operation, canonical vault, campaign/group, ordered sources/targets, arguments, observed versions, and runtime/resource identity in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T016 Register fixed non-downgradeable `session.prepare`, `session.recap`, `knowledge.judgment`, `lore.evolution`, and read-only `player.delivery` operation definitions in `skills\vault-orientation\scripts\OperationRequest.psm1`
- [ ] T017 Implement the exact closed `player.delivery` request/result schema, with explicit audience, boundary, source refs, optional knowledge basis, and no target or write preview/approval in `skills\vault-orientation\scripts\PlayerSafety.psm1`
- [ ] T018 Preserve exact Feature 003 `{ path, outcome }` wire targets in `skills\vault-orientation\scripts\RuntimeContract.psm1`
- [ ] T019 Implement normalized `targetStates` mapping from `written`/`deleted` to `applied`, `unchanged` to `unchanged`, `conflict`/`failed` to `failed`, and `not attempted` to `remaining` in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T020 Implement exact deliverable states `available`, `applied`, `unchanged`, `blocked`, `failed`, and `not-attempted` without conflating them with target states in `skills\vault-orientation\scripts\RuntimeContract.psm1`
- [ ] T021 Implement exact aggregate `complete`, `partially completed`, and `blocked` predicates over all deliverable terminal states in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T022 Implement partial aggregation that preserves safe available/applied/unchanged deliverables while blocked or failed changes remain unapplied in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T023 Implement dependency stop behavior that blocks only dependent deliverables and preserves independent safe results in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T024 Implement fail-closed ordered pre-note orchestration for exact-vault caller confirmation, dependencies, shared/local guidance, campaign/group, audience, relevance, and containment in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T025 Implement immediate revalidation of vault, campaign/group, source/target versions, dependencies, runtime/resource identity, provenance, output boundary, and approval before every affected read or write in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T026 Enforce read-only `prepare` and `preview` stages and reject direct prepare-to-apply, campaign write, or player-delivery write transitions in `skills\vault-orientation\scripts\OperationRequest.psm1`
- [ ] T027 Implement deterministic exact preview regeneration from target identities, proposed content, source/reason, scope/outcome, uncertainty/conflicts, and ordered reviewed versions in `skills\vault-orientation\scripts\ChangePreview.psm1`
- [ ] T028 Implement mandatory preview for every campaign write and exact later-DM approval binding to preview identity, digest, operation, context, targets, content, reason, runtime, and provenance/boundary where applicable in `skills\vault-orientation\scripts\ChangePreview.psm1`
- [ ] T029 Implement mutually exclusive exact `previewId`, `approvedPreviewId`, and `declinedReviewId` handling with `TARGET_CONFLICT`, `CONFIRMATION_REQUIRED`, and `USER_CANCELLED` in `skills\vault-orientation\scripts\ApplyNoteChanges.psm1`
- [ ] T030 Implement the shared narrow approval-exemption classifier with all required predicates evaluated conjunctively, uncertain classification closed, and preview still mandatory in `skills\vault-orientation\scripts\ChangePreview.psm1`
- [ ] T031 Implement preview-order multi-target application, immediate per-target pre-write checks, stop-on-first-failure, and no rollback in `skills\vault-orientation\scripts\ApplyNoteChanges.psm1`
- [ ] T032 Implement exact no-op distinction: persist no bytes and report `unchanged`/`NO_CHANGES` only when the reviewed resulting target state already equals the proposal in `skills\vault-orientation\scripts\ApplyNoteChanges.psm1`
- [ ] T033 Implement closed non-secret conflict and blocked-item records without unrelated note contents in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T034 Implement contradiction identity, at-least-two versioned account references, neutral descriptions, unresolved/deferred state, and explicit-new-operation resolution in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T035 Implement contradiction dependency blocking that affects only dependent deliverables and leaves all source accounts unchanged in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T036 Implement final-byte `exclude`/`block`/`retain` decisions for DM-only facts, revealing links, embeds, hidden content, metadata, and surrounding commentary in `skills\vault-orientation\scripts\PlayerSafety.psm1`
- [ ] T037 Implement exact `safeContent`/`safetyVersion`/`playerSafety` binding and invalidation after source, boundary, final-content, or knowledge-basis change in `skills\vault-orientation\scripts\PlayerSafety.psm1`
- [ ] T038 Add reusable aggregate, operation, source, target, profile, preview, contradiction, result, and player-delivery fixtures in `tests\powershell\TestHelpers.psm1`
- [ ] T039 Add closed aggregate request tests for unknown/omitted top-level, nested, deliverable, operation, source, target, player, and result fields in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T040 Add aggregate dependency tests for order, unknown/self/duplicate/cyclic IDs, no inheritance, dependent blocking, and independent continuation in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T041 Add independent-operation tests for recap, lore, knowledge, preparation, and player-delivery identities, preparation digests, previews, approvals, and result records in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T042 Add tests for fixed operation registration, request-field non-downgradeability, closed `player.delivery`, and no target/preview/approval on that operation in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T043 Add exact Feature 003 wire-result preservation and normalized target-state adapter tests for all six outcomes in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T044 Add read-only prepare/preview, direct apply rejection, no-op `unchanged`, applied-target, failed-target, remaining-target, and stop-on-first-failure tests in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T045 Add approval tests for mandatory preview, later exact DM decision, stale binding, invalid implicit/default/tool approval, declined review, and the narrow exemption positive case plus every single-predicate-negative case in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T046 Add aggregate status, partial completion, `isPartialCompletion`, blocked-item, contradiction, and final-player-safety invalidation tests in `tests\powershell\SessionWorkflow.Tests.ps1`

**Checkpoint**: Closed schemas, independent operations, exact result domains,
mandatory preview, narrow exemption, fresh binding, stop behavior, contradiction,
partial aggregation, and player safety pass before story implementation.

---

## Phase 3: User Story 1 - Prepare a Session without Creating History (Priority: P1) 🎯 MVP

**Goal**: Produce tentative preparation from selected sources without creating
history, knowledge, lore, or run-adventure-plan changes.

**Independent Test**: A disposable vault with used and unused adventure
material, lore, rules, root/non-standard notes, and distinct character knowledge
returns a tentative draft, exact optional preparation-note write, independently
safe delivery, and honest blocked/partial outcomes.

### Tests for User Story 1

- [ ] T047 [US1] Add preparation contract tests for stable session identity, selected source roles, closed request/result fields, tentative section roles, and zero-or-one target in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T048 [US1] Add aggregate tests rejecting zero/multiple/duplicate preparation deliverables and allowing exactly one preparation plus independent read-only player deliverables in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T049 [US1] Add acceptance tests for relevant root/non-standard material, explicit role selection, distinct character knowledge, group exceptions, and no folder creation in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T050 [US1] Add non-history tests proving preparation creates no session history, character/group knowledge, lore evolution, or adventure-plan change in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T051 [US1] Add ambiguity and stale-state tests for uncertain roles, unknown audience/player boundary, missing parents, occupied create targets, stale sources, and `AMBIGUOUS_CONTEXT` in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T052 [US1] Add stage tests proving `prepare` and `preview` are read-only and direct prepare-to-apply or write without an exact preview is rejected in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T053 [US1] Add narrow exemption tests for exactly one explicit `preparation-note` `create` or `edit` and each negative predicate: wrong count/identity, uncertain role/effect, delete/restructure/conversion/sync, actual play, knowledge, lore, adventure plan, directory/parent effect, and continuity impact in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T054 [US1] Add preparation result tests for a safe DM draft, an independently blocked player boundary, `partially completed`, no-op `unchanged`, and target/deliverable state distinction in `tests\powershell\SessionPreparation.Tests.ps1`

### Implementation for User Story 1

- [ ] T055 [US1] Implement preparation session/source/target/audience/section/character-scope/uncertainty validation in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T056 [US1] Enforce at most one `session.prepare` deliverable, zero targets for draft-only work, or exactly one `preparation-note` target for a write in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T057 [US1] Implement tentative preparation serialization with `status: "tentative"` and only contracted preparation section roles in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T058 [US1] Implement the page-local apply-only approval predicate with all and only the preparation contract's conjunctive predicates in `skills\vault-orientation\scripts\ChangePreview.psm1`
- [ ] T059 [US1] Implement the UTF-8 JSON `prepare|preview|apply` aggregate entry point and exact `session.prepare` allowlists in `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [ ] T060 [US1] Consume shared preflight, selection, version binding, read-only stage, preview/apply, no-op, partial-result, and revalidation foundations in `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [ ] T061 [US1] Return truthful available/applied/unchanged/blocked preparation deliverables plus exact target states and Feature 003 wire results in `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [ ] T062 [US1] Integrate independent closed `player.delivery` deliverables without turning preparation audience content into a campaign target or approval-bearing write in `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [ ] T063 [US1] Document tentative-only behavior, source roles, zero/one target, read-only prepare/preview, mandatory preview, narrow apply-only exemption, no-write boundaries, and partial/blocked results in `skills\session-preparation\SKILL.md`
- [ ] T064 [US1] Run `tests\powershell\SessionPreparation.Tests.ps1` through `tests\powershell\Invoke-Tests.ps1` and resolve only US1 failures

**Checkpoint**: Preparation independently yields a tentative draft or one
previewed preparation-note write, with every player delivery and campaign write
remaining an independent deliverable.

---

## Phase 4: User Story 2 - Record Actual Play and Lore Evolution (Priority: P1)

**Goal**: Draft confirmed recaps, preserve unused preparation and adventure
plans, and record lore changes with exact single-session or explicit-none
provenance.

**Independent Test**: Mixed preparation and DM-confirmed outcomes, an unused
encounter, an outside-session evolution, and ambiguous provenance produce only
confirmed recap history and exact independent lore results.

### Tests for User Story 2

- [ ] T065 [US2] Add recap tests for exact `dm-confirmed` outcomes, exactly one `session-record` target, missing/contradictory outcomes, unchanged adventure plans, and always-required approval in `tests\powershell\SessionRecap.Tests.ps1`
- [ ] T066 [US2] Add recap disposition tests for `used`, `unused`, `superseded`, exact used-to-outcome mappings, no inferred use, and preserved preparation text in `tests\powershell\SessionRecap.Tests.ps1`
- [ ] T067 [US2] Add recap partial-result tests for an available recap draft plus separately blocked lore, knowledge, or player deliverables in `tests\powershell\SessionRecap.Tests.ps1`
- [ ] T068 [US2] Add lore tests for preserved prior state, established new state, exact one-session provenance with required `sourceScope` and `selectionBasis`, explicit-none provenance, and always-required approval in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T069 [US2] Add lore negative tests for future intent, several candidate sessions, no synthetic/candidate links, uncertain session selection, and `AMBIGUOUS_CONTEXT` in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T070 [US2] Add independent-operation tests proving recap does not perform lore/knowledge and lore has its own preparation, preview, approval, result, and dependency state in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T071 [US2] Add stale recap/lore source, target, proposal, basis, provenance decision including `sourceScope` or `selectionBasis`, runtime, and mismatched-approval tests in `tests\powershell\SessionRecap.Tests.ps1` and `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`

### Implementation for User Story 2

- [ ] T072 [US2] Implement exact recap validation, confirmed-outcome filtering, preparation dispositions, divergence records, read-only adventure inputs, and unresolved-outcome blocking in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T073 [US2] Implement lore validation for `factId`, prior/new state, explicit basis, exact session provenance with `sessionIdentity`, `sessionPath`, `sourceScope`, and `selectionBasis`, explicit-none provenance, and unresolved contradiction/provenance blocking in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T074 [US2] Implement `session.recap` aggregate orchestration with exact request/proposed-content fields and one `session-record` target in `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`
- [ ] T075 [US2] Implement recap-only confirmed outcomes and preserve adventure plans, unused/superseded preparation, and independent downstream operations in `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`
- [ ] T076 [US2] Implement the independent `lore.evolution` branch with complete session provenance or explicit none, preview/later approval, preserved context, and normalized targets in `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T077 [US2] Return separate recap/lore operation results and honest partial aggregation when another requested deliverable blocks in `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1` and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T078 [US2] Document confirmed outcomes, used/unused/superseded preparation, unchanged adventure plans, independent consequence operations, and always-required approval in `skills\session-recap\SKILL.md`
- [ ] T079 [US2] Document established-state evolution, prior-context preservation, exact-or-none provenance, candidate ambiguity, future intent, and always-required approval in `skills\knowledge-lore-evolution\SKILL.md`
- [ ] T080 [US2] Run `tests\powershell\SessionRecap.Tests.ps1` and `tests\powershell\KnowledgeLoreEvolution.Tests.ps1` through `tests\powershell\Invoke-Tests.ps1` and resolve only US2 failures

**Checkpoint**: Recap and lore are independently testable, exact provenance is
preserved, and plans, unused preparation, and ambiguous changes remain unchanged.

---

## Phase 5: User Story 5 - Stop Unsafe Work and Request Appropriate Approval (Priority: P1)

**Goal**: Fail closed before unsafe note access, enforce mandatory preview and
exact approval, and report actual partial/failed/remaining state.

**Independent Test**: Dependency, context, containment, preview, approval,
stale-state, conflict, and multi-target fixtures stop unsafe work while
preserving independent safe results.

### Tests for User Story 5

- [ ] T081 [US5] Add pre-note tests for unavailable, outdated, incompatible, wrong-vault, or changed `callerPreflight` dependencies and actionable setup results in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T082 [US5] Add context tests for vault/campaign/group ambiguity, cross-campaign isolation, and unknown required guidance before note access in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T083 [US5] Add containment tests for lexical escape, symlink escape, outside-vault target, missing parent, occupied create target, and type/access failure in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T084 [US5] Add approval-policy tests for mandatory preview, exact later DM approval, required approval on all operations except the complete preparation predicate, and rejection of implicit/default/tool/agent approval in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T085 [US5] Add approval-exemption negative-matrix tests for every preparation predicate and combined failures, ensuring `CONFIRMATION_REQUIRED` and no write in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T086 [US5] Add stale-binding tests for changed content, source, target, reason, scope, outcome, runtime, resource, provenance, and player output boundary in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T087 [US5] Add aggregate-result tests for available/applied/unchanged plus blocked/failed/not-attempted deliverables and exact complete/partial/blocked predicates in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T088 [US5] Add multi-target apply tests for applied first target, failed second target, remaining later targets, exact wire/normalized states, no rollback, and fresh-cycle recovery in `tests\powershell\SessionWorkflow.Tests.ps1`

### Implementation for User Story 5

- [ ] T089 [US5] Integrate shared fail-closed preflight and immediate revalidation into `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`, `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`, and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T090 [US5] Integrate non-downgradeable operation classification and approval-exemption policy into all three shipped entry points in `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`, `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`, and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T091 [US5] Integrate independent deliverable state, partial completion, wire target preservation, normalized target states, and stop/fresh-retry reporting in `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`, `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`, and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T092 [US5] Add shared setup, pause, containment, mandatory-preview, exact-approval, stale-preview, contradiction, no-rollback, and fresh-retry guidance in `skills\vault-orientation\SKILL.md`
- [ ] T093 [US5] Run `tests\powershell\SessionWorkflow.Tests.ps1` through `tests\powershell\Invoke-Tests.ps1` and resolve only US5 failures

**Checkpoint**: Unsafe work stops before access or writes, exact approval
controls every consequential write, and reported state matches actual effects.

---

## Phase 6: User Story 3 - Apply DM Knowledge Judgments (Priority: P2)

**Goal**: Apply explicit DM decisions to characters, subsets, or groups and
exceptions without session provenance or an evidence log.

**Independent Test**: Individual, subset, group, revised-exception, and
rumor/mistaken-belief judgments change only exact subjects and always require
their own preview and approval.

### Tests for User Story 3

- [ ] T094 [US3] Add closed request tests for `individual|subset|group`, named character/group subjects, exact membership/exceptions, target correspondence, and all four statuses in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T095 [US3] Add knowledge acceptance tests proving no session, provenance, evidence-log, or session-link field is accepted or required and unrelated identities remain unchanged in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T096 [US3] Add approval tests proving every `knowledge.judgment` create/edit/supersession requires preview and a later exact DM approval with no preparation exemption in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T097 [US3] Add knowledge ambiguity/staleness tests for changed membership, exceptions, targets, input judgment, truth reference, runtime, and mismatched approval in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T098 [US3] Add truth-boundary tests proving rumor/mistaken-belief references remain DM-facing in prepare, preview, applied notes, and any separately safe delivery in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`

### Implementation for User Story 3

- [ ] T099 [US3] Implement exact subject, membership, exception, status, target, truth-reference, and no-session/no-evidence/provenance validation for `knowledge.judgment` in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T100 [US3] Implement exact character/group target proposals and exception supersession without person-to-character conflation in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T101 [US3] Consume `PlayerSafety` truth-boundary helpers for `known`, `rumor`, `mistaken-belief`, and `does-not-know` without promoting beliefs to truth in `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T102 [US3] Implement independent `knowledge.judgment` prepare/preview/apply orchestration with always-required exact approval and deterministic subject/exception target order in `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T103 [US3] Keep knowledge provenance-forbidden and independent from lore/session operations, declared dependencies, player results, and their approval state in `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T104 [US3] Document DM authority, explicit audience/exception, no evidence or provenance, always-required approval, supersession, and player-boundary handling in `skills\knowledge-lore-evolution\SKILL.md`
- [ ] T105 [US3] Run the US3 scenarios in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1` through `tests\powershell\Invoke-Tests.ps1`

**Checkpoint**: Knowledge changes only exact approved character/group subjects
and exceptions; no session provenance or evidence is required or accepted.

---

## Phase 7: User Story 4 - Review Contradictions and Safely Deliver Player-Facing Material (Priority: P2)

**Goal**: Preserve conflicting accounts and produce only explicitly bounded
read-only player-safe handout or read-aloud content.

**Independent Test**: Conflicting accounts plus mixed DM/player sources return
neutral blocked dependent work and exact independent `player.delivery` results
checked immediately before final delivery.

### Tests for User Story 4

- [ ] T106 [US4] Add contradiction tests for at-least-two versioned accounts, neutral reporting, source preservation, unresolved/deferred state, and only dependent deliverables blocked in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T107 [US4] Add contradiction-resolution tests for no inferred chronology or accepted reality and a new explicit operation when the DM resolves a conflict in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T108 [US4] Add handout tests for explicit audience/boundary, source refs, knowledge basis, DM-only facts, revealing links, embeds, hidden/collapsed callouts, HTML-hidden content, and metadata in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T109 [P] [US4] Add read-aloud tests for exact passage isolation from surrounding commentary, links, embeds, metadata, and output-boundary changes in `tests\powershell\SessionRecap.Tests.ps1`
- [ ] T110 [US4] Add truth and safety-invalidation tests for changed final bytes, source/boundary/knowledge basis, rumor without truth, and separately approved truth revelation in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T111 [US4] Add separate `player.delivery` aggregate tests for closed schema, independent no-target/no-write/no-approval operation, exact `playerSafety`, safe delivery while another item is blocked, and declared-dependency blocking in `tests\powershell\SessionWorkflow.Tests.ps1`

### Implementation for User Story 4

- [ ] T112 [US4] Consume contradiction primitives for neutral lore/recap reporting and affected-dependency blocking without mutating accounts in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T113 [US4] Implement one or more independent closed `player.delivery` deliverables with explicit audience/boundary/source refs/knowledge basis and no campaign target, `preparationId`, or write approval in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T114 [US4] Implement bounded handout/read-aloud candidate construction and immediate final `PlayerSafety` evaluation for exact final bytes in `skills\vault-orientation\scripts\PlayerSafety.psm1`
- [ ] T115 [P] [US4] Integrate an independent `player.delivery` result and final safety check into `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [ ] T116 [P] [US4] Integrate exact read-aloud `player.delivery`, declared dependencies, and final safety checks into `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`
- [ ] T117 [P] [US4] Integrate contradiction-aware `player.delivery`, rumor/truth separation, and final safety checks into `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T118 [US4] Return player deliverables as `available` with safe bytes or `blocked`/`failed` with `safeContent: null`, never as applied campaign writes, in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T119 [US4] Document independent bounded player delivery and no-target/no-write/no-approval semantics in `skills\session-preparation\SKILL.md`
- [ ] T120 [US4] Document exact read-aloud delivery, declared dependency behavior, and no inherited recap approval in `skills\session-recap\SKILL.md`
- [ ] T121 [US4] Document contradiction persistence, exact provenance boundaries, rumor/truth delivery, and separate player operations in `skills\knowledge-lore-evolution\SKILL.md`
- [ ] T122 [US4] Run contradiction and player-safety scenarios across `tests\powershell\SessionPreparation.Tests.ps1`, `tests\powershell\SessionRecap.Tests.ps1`, and `tests\powershell\KnowledgeLoreEvolution.Tests.ps1` through `tests\powershell\Invoke-Tests.ps1`
- [ ] T123 [US4] Validate aggregate `player.delivery` states in `tests\powershell\SessionWorkflow.Tests.ps1` through `tests\powershell\Invoke-Tests.ps1`

**Checkpoint**: Conflicts remain unchanged; player-facing content is an
independent read-only final-byte-checked result that is never reported applied.

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: Complete inventory, documentation, static discovery checks,
end-to-end acceptance, and evidence-bounded installed-client qualification.

- [ ] T124 [P] Add exactly one vault-facing inventory row for each new immediate-child skill in `skills\README.md`
- [ ] T125 [P] Update implemented skill status, session/lore capabilities, operation boundaries, and remaining installed-client limitations in `README.md`
- [ ] T126 [P] Update plugin layout, workflow ownership, aggregate runtime, independent operation boundaries, exact result adaptation, and evidence limits in `docs\architecture.md`
- [ ] T127 Add static source-audit coverage for every immediate-child `skills\*\SKILL.md`, exact inventory row counts, and vault-orientation delegation in `tests\powershell\SkillInventory.Tests.ps1`
- [ ] T128 Add static tests rejecting duplicated direct MCP authorization guidance in the three new skills in `tests\powershell\SkillInventory.Tests.ps1`
- [ ] T129 Add static tests for exactly the five fixed operation registrations and closed workflow contract fixtures in `tests\powershell\SkillInventory.Tests.ps1`
- [ ] T130 Add end-to-end synthetic scenarios for preparation → recap → lore evolution → knowledge judgment → `player.delivery`, including independent approvals, partial completion, and immediate revalidation in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T131 Add end-to-end synthetic scenarios for no-op deliverables versus `unchanged` target state and stop-on-first-failure versus `remaining` targets in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T132 Run the complete PowerShell acceptance suite with `pwsh -NoProfile -File tests\powershell\Invoke-Tests.ps1`
- [ ] T133 Run every static inventory command in `specs\007-session-lore-workflows\quickstart.md` from the repository root and record or correct discovery-shape evidence there
- [ ] T134 Follow `README.md` Local Installation with `copilot --plugin-dir .`, `/agent`, `/skills list`, and `copilot --plugin-dir . plugin list`, and record actual client-versioned local discovery evidence or the exact unverified limitation in `specs\007-session-lore-workflows\quickstart.md`
- [ ] T135 Run the representative static and qualification scenarios in `specs\007-session-lore-workflows\quickstart.md` and record local synthetic, installed-client, and production evidence separately in `specs\007-session-lore-workflows\quickstart.md`
- [ ] T136 Add or validate quickstart evidence for exact preflight failures, closed aggregate shapes, independent operations, exact wire/result mapping, no-op distinction, partial completion, and stop-on-first-failure in `specs\007-session-lore-workflows\quickstart.md`
- [ ] T137 Add or validate quickstart evidence for preparation's all-predicate approval exemption matrix and mandatory preview/read-only stages in `specs\007-session-lore-workflows\quickstart.md`
- [ ] T138 Add or validate quickstart evidence for lore exact single/none provenance, knowledge no-provenance/always-approval, and independent player delivery in `specs\007-session-lore-workflows\quickstart.md`
- [ ] T139 Run `pwsh -NoProfile -File .specify\scripts\powershell\check-prerequisites.ps1 -Json -RequireTasks -IncludeTasks` when available and resolve only task-discovery validation failures in `specs\007-session-lore-workflows\tasks.md`
- [ ] T140 Validate every task line in `specs\007-session-lore-workflows\tasks.md` against the strict checkbox/ID/optional-[P]/optional-story/description-with-path format without saving supporting files
- [ ] T141 Validate that story labels in `specs\007-session-lore-workflows\tasks.md` occur only in the five user-story phases and the Setup, Foundation, and Polish phases have none
- [ ] T142 Validate IDs in `specs\007-session-lore-workflows\tasks.md` are sequential from T001 through T148 with no duplicate or missing ID
- [ ] T143 Validate every source model constraint, closed contract allowlist, independent operation, approval predicate, result state, and quickstart scenario maps to at least one task in `specs\007-session-lore-workflows\tasks.md`
- [ ] T144 Reconcile the total and per-story task counts plus finish criteria with the final tasks in `specs\007-session-lore-workflows\tasks.md`
- [ ] T145 Run `git --no-pager diff --check` and resolve only whitespace errors in `specs\007-session-lore-workflows\tasks.md`
- [ ] T146 Inspect the `specs\007-session-lore-workflows\tasks.md` diff with `git --no-pager diff -- specs\007-session-lore-workflows\tasks.md` for complete coverage and unintended omitted baseline work
- [ ] T147 Inspect `git --no-pager status --short` and confirm only `specs\007-session-lore-workflows\tasks.md` is changed
- [ ] T148 Verify all task file paths use exact repository-relative Windows-style paths and all parallel markers satisfy distinct-file/no-dependency rules in `specs\007-session-lore-workflows\tasks.md`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1, T001-T007)**: No dependencies; it creates exact skill,
  entry-point, and test locations.
- **Foundation (Phase 2, T008-T046)**: Depends on Setup and blocks all stories.
  The shared closed schemas, operation registry, stage rules, exact approval
  exemption, result adapter, partial aggregation, contradictions, and
  `player.delivery` safety are Foundation-owned.
- **US1 (Phase 3, T047-T064)**: Depends on T008-T046 and is the MVP.
- **US2 (Phase 4, T065-T080)**: Depends on T008-T046; recap and lore do not
  depend on US1 completing.
- **US5 (Phase 5, T081-T093)**: Depends on T008-T046 and exercises shared
  safeguards through all three entry points.
- **US3 (Phase 6, T094-T105)**: Depends on T008-T046 and follows T076 because
  US2 and US3 edit the same knowledge/lore entry point.
- **US4 (Phase 7, T106-T123)**: Depends on T008-T046 and established entry-point
  shapes from T059, T074, T076, and T102.
- **Polish (Phase 8, T124-T148)**: Depends on the desired story increments.

### User Story Dependencies

- **US1** is independent after Foundation; no other operation may inherit its
  narrow preparation-note approval exemption.
- **US2** keeps recap, lore, knowledge, and player delivery independent even
  when one aggregate request contains several deliverables.
- **US5** is cross-cutting acceptance over every workflow and consumes, rather
  than duplicates, Foundation safeguards.
- **US3** follows the US2 edit to the shared knowledge/lore entry point.
- **US4** consumes established source operations, contradiction primitives, and
  final-byte safety; a safe player result can complete independently unless an
  exact dependency declares otherwise.

### Within Each User Story

- Contract and negative tests precede implementation.
- Closed request/result and read-only stage tests precede entry-point wiring.
- Shared behavior remains in Foundation rather than being redefined per skill.
- Operation-local previews and approvals are never shared by aggregate
  deliverables.
- Story completion is followed by its focused Pester command.

### Parallel Opportunities

- T001-T003 can run in parallel across three distinct skill directories.
- T109 is a distinct read-aloud test-file track relative to handout tests, but
  same-file work remains serialized.
- T115-T117 can run in parallel because they edit three distinct entry points.
- T124-T126 can run in parallel across three distinct documentation files.
- Other tasks are intentionally serialized because they share Foundation
  modules, test files, entry points, contracts, or task-validation dependencies.

## Parallel Example: User Story 1

```text
After T046:
T047-T054: serialize all preparation tests in SessionPreparation.Tests.ps1
T055-T058: serialize domain and approval policy work in shared modules
T063: update session-preparation\SKILL.md after implementation behavior stabilizes
```

## Parallel Example: User Story 2

```text
After T046:
T065-T067: recap tests in SessionRecap.Tests.ps1
T068-T069: lore tests in KnowledgeLoreEvolution.Tests.ps1
T070: independent-operation tests in SessionWorkflow.Tests.ps1
T078 and T079: update the two distinct skill documents
```

## Parallel Example: User Stories 3 and 4

```text
After T080:
T094-T098: serialize knowledge tests in KnowledgeLoreEvolution.Tests.ps1
T108 and T110: serialize handout tests in SessionPreparation.Tests.ps1
T109: independently edit SessionRecap.Tests.ps1
T115-T117: integrate player delivery in three distinct entry points
```

## Implementation Strategy

### MVP First (User Story 1)

1. Complete Setup T001-T007.
2. Complete and validate Foundation T008-T046.
3. Complete US1 T047-T064.
4. Stop and verify that preparation remains tentative, every write is
   previewed, only the exact single preparation-note predicate can omit later
   approval at apply, and no history, knowledge, lore, or plan changed.

### Incremental Delivery

1. Closed shared aggregate, independent operations, safety, and result model.
2. US1 tentative preparation and optional exact preparation-note write.
3. US2 confirmed recap and exact-provenance lore evolution.
4. US5 shared fail-closed and approval/result acceptance.
5. US3 explicit DM knowledge judgments without provenance.
6. US4 contradictions and independent final-byte-safe player delivery.
7. Inventory, local Pester evidence, installed-client discovery evidence,
   cross-cutting qualification, and mechanical diff validation.

### Finish Criteria

All 148 tasks are complete only when:

- every task retains the strict checklist shape and exact path;
- IDs are sequential from T001 through T148;
- story labels occur only in the five story phases;
- no same-file concurrent task is marked **[P]**;
- all closed schemas, independent operation dependencies, exact wire/normalized
  results, mandatory read-only/preview rules, approval-exemption predicates,
  lore provenance, knowledge no-provenance/always-approval, player delivery,
  partial/stop-on-first-failure behavior, and local discovery evidence are
  covered;
- Pester acceptance, quickstart evidence, format checks, `git diff --check`,
  and status inspection have completed as documented.

## Notes

- `prepare` and `preview` remain read-only in every workflow.
- Every campaign write has a mandatory preview. Approval may be omitted only at
  apply, for exactly one explicit `preparation-note` create or edit satisfying
  every shared and preparation-specific predicate.
- `player.delivery` is a separate read-only operation with no campaign target,
  `preparationId`, write preview, or write approval, and uses a closed schema.
- Recap, lore, knowledge, preparation, and player delivery each have independent
  inputs, preparation/preview/approval lifecycles, operation results, and
  dependencies.
- The exact Feature 003 target wire result remains unchanged; `targetStates`
  is only a normalized adapter.
- A `unchanged` no-op target is distinct from an `available` deliverable and
  from a `remaining` target after stop-on-first-failure.
- Lore uses exactly one applicable session or explicit DM-confirmed none.
  Knowledge always requires approval and never accepts session provenance or
  an evidence requirement.
- Synthetic tests do not establish production authorization, installed-client
  discovery, or cross-platform support.
