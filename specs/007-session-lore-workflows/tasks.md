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

**Tests**: Synthetic Pester acceptance coverage is explicitly required by the
implementation plan and quickstart. Tests use only disposable vaults and the
test-only authorization provider.

**Organization**: Tasks are grouped by user story. Every task names the exact
repository-relative path it changes or validates. All five story acceptance
areas remain independently testable.

**Finish count**: 116 tasks.

## Format: `- [ ] [ID] [P?] [Story?] Description with path`

- **[P]**: The task has no incomplete dependency and edits a different file
  from concurrent work.
- **[Story]**: Required only in user-story phases.
- A task without **[P]** may still be independently testable; same-file edits
  are deliberately serialized.

## Phase 1: Setup

**Purpose**: Establish the three portable skill entry points and focused
acceptance locations without changing plugin manifest structure.

- [ ] T001 Create the `session-preparation` skill skeleton in `skills\session-preparation\SKILL.md` and `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [ ] T002 Create the `session-recap` skill skeleton in `skills\session-recap\SKILL.md` and `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`
- [ ] T003 Create the `knowledge-lore-evolution` skill skeleton in `skills\knowledge-lore-evolution\SKILL.md` and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T004 Create preparation acceptance coverage in `tests\powershell\SessionPreparation.Tests.ps1` following `tests\powershell\TestHarness.psm1`
- [ ] T005 Create recap acceptance coverage in `tests\powershell\SessionRecap.Tests.ps1` following `tests\powershell\TestHarness.psm1`
- [ ] T006 Create knowledge/lore acceptance coverage in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1` following `tests\powershell\TestHarness.psm1`
- [ ] T007 Create shared aggregate workflow acceptance coverage in `tests\powershell\SessionWorkflow.Tests.ps1` following `tests\powershell\TestHarness.psm1`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Build the common closed contracts, independent operation
orchestration, aggregation, revalidation, approval, result, contradiction,
and player-safety foundations consumed by every story.

**CRITICAL**: No user-story implementation begins until T008-T038 pass.

- [ ] T008 Define closed shared preparation, audience, source-role, target-role, and bounded-operation domain values in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T009 Implement the exact aggregate `WorkflowRequest` and `WorkflowResult` envelope in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T010 Implement ordered, unique, acyclic `deliverableId` dependency validation without state inheritance in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T011 Implement one independent runtime operation/result mapping for each requested deliverable in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T012 Implement canonical source and target records requiring unique non-empty `identity` and vault-relative `path` values without control characters in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T013 Implement ordered `contextInputs` records for sources, targets, profile/guidance, provenance, and shared runtime/resource versions in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T014 Implement deterministic `preparationId` binding across operation, canonical vault, campaign/group, ordered sources/targets, arguments, versions, and runtime/resource identity in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T015 Register fixed non-downgradeable `session.prepare`, `session.recap`, `knowledge.judgment`, `lore.evolution`, and read-only `player.delivery` operations in `skills\vault-orientation\scripts\OperationRequest.psm1`
- [ ] T016 Preserve exact Feature 003 `{ path, outcome }` target records and implement the normalized `targetStates` adapter with `applied`, `unchanged`, `failed`, and `remaining` in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T017 Implement exact deliverable states `available`, `applied`, `unchanged`, `blocked`, `failed`, and `not-attempted` in `skills\vault-orientation\scripts\RuntimeContract.psm1`
- [ ] T018 Implement closed Feature 003 `result`, aggregate `workflowResult`, blocked-item, conflict, and operation-result shapes in `skills\vault-orientation\scripts\RuntimeContract.psm1`
- [ ] T019 Implement aggregate `complete`, `partially completed`, and `blocked` predicates from all deliverable states in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T020 Implement shared partial-completion aggregation that preserves safe successful deliverables while blocked campaign changes remain unapplied in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T021 Implement fail-closed ordered pre-note orchestration for exact-vault caller confirmation, dependencies, shared/local guidance, campaign/group, audience, source relevance, and containment in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T022 Implement immediate revalidation of vault, campaign/group, source/target versions, dependencies, runtime/resource identity, provenance, output boundary, and approval before every affected read or write in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T023 Implement deterministic preview regeneration from exact targets, proposed content, source/reason, scope, uncertainty/conflicts, and ordered reviewed versions in `skills\vault-orientation\scripts\ChangePreview.psm1`
- [ ] T024 Implement the shared preview/approval policy requiring a preview for every write and a fresh later DM decision except for one qualifying explicit preparation-note create or edit at apply in `skills\vault-orientation\scripts\ChangePreview.psm1`
- [ ] T025 Implement exact `previewId`, `approvedPreviewId`, and mutually exclusive `declinedReviewId` binding with `TARGET_CONFLICT`, `CONFIRMATION_REQUIRED`, and `USER_CANCELLED` outcomes in `skills\vault-orientation\scripts\ApplyNoteChanges.psm1`
- [ ] T026 Enforce mandatory preview before every campaign write and reject direct prepare-to-apply transitions in `skills\vault-orientation\scripts\ApplyNoteChanges.psm1`
- [ ] T027 Implement deterministic preview-order multi-target application and immediate per-target pre-write checks in `skills\vault-orientation\scripts\ApplyNoteChanges.psm1`
- [ ] T028 Implement stop-on-first-failure, exact Feature 003 outcomes plus normalized applied/unchanged/failed/remaining `targetStates` reporting, and no rollback after prior writes in `skills\vault-orientation\scripts\ApplyNoteChanges.psm1` and `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T029 Implement closed non-secret aggregate conflict records and blocked-item reporting without unrelated note contents in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T030 Implement contradiction identity, at-least-two versioned account references, neutral descriptions, unresolved/deferred state, and explicit-new-operation resolution primitives in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T031 Implement non-mutating contradiction dependency blocking that affects only dependent deliverables in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T032 Implement the separate read-only `player.delivery` deliverable and closed handout/read-aloud boundary, source-reference, knowledge-basis, and result primitives in `skills\vault-orientation\scripts\PlayerSafety.psm1`
- [ ] T033 Implement core final-byte exclusion/block/retain decisions for DM-only facts, revealing links, embeds, hidden content, metadata, and surrounding commentary in `skills\vault-orientation\scripts\PlayerSafety.psm1`
- [ ] T034 Implement exact `safeContent`/`safetyVersion`/`playerSafety` generation and invalidation after source, boundary, content, or knowledge-basis change in `skills\vault-orientation\scripts\PlayerSafety.psm1`
- [ ] T035 Add reusable aggregate, source, target, profile, preview, contradiction, and player-delivery fixtures for disposable vaults in `tests\powershell\TestHelpers.psm1`
- [ ] T036 Add foundational tests for closed aggregate fields, dependency cycles, operation isolation, fixed registrations, and exact result shapes in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T037 Add foundational tests for digest freshness, immediate revalidation, exact approval, partial completion, and truthful per-target/per-deliverable states in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T038 Add foundational contradiction preservation and `PlayerSafety` final-byte filtering/invalidation tests in `tests\powershell\SessionWorkflow.Tests.ps1`

**Checkpoint**: The shared aggregate, partial-completion, revalidation, preview,
result-state, contradiction, and `PlayerSafety` contracts pass before any
story-specific entry point is enabled.

---

## Phase 3: User Story 1 - Prepare a Session without Creating History (Priority: P1) 🎯 MVP

**Goal**: Produce tentative preparation from selected campaign sources without
creating history, knowledge, lore, or run-adventure-plan changes.

**Independent Test**: Prepare from a synthetic vault containing used and unused
adventure material, lore, rules, root/non-standard notes, and distinct
character knowledge; verify a tentative result, scoped knowledge, blocked
ambiguity, mandatory preview, and no unintended campaign changes.

### Tests for User Story 1

- [ ] T039 [US1] Add preparation contract tests for stable session identity, selected source roles, zero/one target, closed fields, and tentative section roles in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T040 [US1] Add preparation acceptance tests for relevant root/non-standard material, explicit role selection, distinct character knowledge, and group exceptions in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T041 [US1] Add preparation acceptance tests proving preparation creates no session history, character/group knowledge, lore evolution, or adventure-plan changes in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T042 [US1] Add preparation ambiguity tests for uncertain roles, unknown player boundary, stale sources, missing targets, and `AMBIGUOUS_CONTEXT` in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T043 [US1] Add aggregate-result tests for a safe DM preparation draft plus a blocked player boundary and explicit partial completion in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T044 [US1] Add page-local policy tests proving preview is mandatory and the approval exemption is allowed only at apply for one explicit `preparation-note` `create` or `edit` in `tests\powershell\SessionPreparation.Tests.ps1`

### Implementation for User Story 1

- [ ] T045 [US1] Implement preparation-only session, source, target, audience, section, character-scope, and uncertainty validation in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T046 [US1] Implement tentative preparation serialization with `status: "tentative"` and only contracted preparation section roles in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T047 [US1] Implement the page-local policy in `skills\vault-orientation\scripts\ChangePreview.psm1`: preview is mandatory, and approval may be exempted only at apply for one explicit `preparation-note` `create` or `edit`
- [ ] T048 [US1] Implement UTF-8 JSON `prepare|preview|apply` aggregate orchestration and the exact preparation request allowlists in `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [ ] T049 [US1] Consume shared source/version, preflight, immediate-revalidation, result-state, and preview/apply foundations in `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [ ] T050 [US1] Implement truthful available/applied/unchanged/blocked preparation deliverables and aggregate partial status from the shared result contract in `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [ ] T051 [US1] Document `session.prepare`, tentative-only behavior, no-write boundaries, blocked-result handling, and mandatory preview with the apply-only single preparation-note create/edit exemption in `skills\session-preparation\SKILL.md`
- [ ] T052 [US1] Run `tests\powershell\SessionPreparation.Tests.ps1` through `tests\powershell\Invoke-Tests.ps1` and resolve only US1 failures

**Checkpoint**: Preparation independently yields tentative drafts or one safely
previewed, page-local preparation-note write; all campaign facts remain
unchanged.

---

## Phase 4: User Story 2 - Record Actual Play and Lore Evolution (Priority: P1)

**Goal**: Draft approved recaps from confirmed outcomes, preserve unused
preparation and adventure plans, and record established lore evolution with
exact single-session or explicit-none provenance.

**Independent Test**: Use mixed preparation and DM-confirmed outcomes, an unused
encounter, a world-state change, an outside-session evolution, and ambiguous
provenance; verify only confirmed events enter the recap and ambiguity never
creates or links campaign content.

### Tests for User Story 2

- [ ] T053 [US2] Add recap tests for exact `dm-confirmed` outcomes, one `session-record` target, missing/contradictory outcome blocking, and always-required approval in `tests\powershell\SessionRecap.Tests.ps1`
- [ ] T054 [US2] Add recap tests for `used`, `unused`, and `superseded` preparation dispositions, exact used-to-outcome mappings, and unchanged adventure plans in `tests\powershell\SessionRecap.Tests.ps1`
- [ ] T055 [US2] Add recap partial-result tests for an available recap draft plus independently blocked lore or knowledge deliverables in `tests\powershell\SessionRecap.Tests.ps1`
- [ ] T056 [US2] Add lore tests for preserved prior state, established new state, exact single-session provenance, and explicit-none provenance in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T057 [US2] Add lore tests for future-intent rejection, several possible sessions, candidate-link non-persistence, and `AMBIGUOUS_CONTEXT` in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T058 [US2] Add stale recap/lore input, target, proposal, provenance, and mismatched-approval tests in `tests\powershell\SessionRecap.Tests.ps1` and `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`

### Implementation for User Story 2

- [ ] T059 [US2] Implement recap request/result validation, confirmed-outcome filtering, preparation disposition mapping, divergence records, and unresolved-outcome blocking in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T060 [US2] Implement lore-evolution validation for `factId`, prior state, established new state, basis, exact provenance, and unresolved contradiction/provenance blocking in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T061 [US2] Implement `session.recap` aggregate orchestration, exact preparation/preview/apply fields, and read-only adventure-plan inputs in `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`
- [ ] T062 [US2] Consume shared independent deliverables and partial-completion foundations in `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1` so blocked lore/knowledge changes are never reported as applied
- [ ] T063 [US2] Implement the `lore.evolution` branch with independent aggregate deliverables, exact provenance, preview/apply, and preserved prior context in `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T064 [US2] Document confirmed outcomes, preparation dispositions, read-only adventure plans, always-required approval, and separate consequence operations in `skills\session-recap\SKILL.md`
- [ ] T065 [US2] Document established-state, exact-or-none provenance, future-intent, contradiction, and always-required approval handling in `skills\knowledge-lore-evolution\SKILL.md`
- [ ] T066 [US2] Run `tests\powershell\SessionRecap.Tests.ps1` and `tests\powershell\KnowledgeLoreEvolution.Tests.ps1` through `tests\powershell\Invoke-Tests.ps1` and resolve only US2 failures

**Checkpoint**: Actual play and lore evolution are independently testable while
plans, unresolved outcomes, and ambiguous provenance remain unchanged.

---

## Phase 5: User Story 5 - Stop Unsafe Work and Request Appropriate Approval (Priority: P1)

**Goal**: Fail closed before unsafe note access, require an exact preview for
every write, require exact later approval except for the one qualifying
preparation-note exception, and return honest partial results.

**Independent Test**: Exercise dependency failure, wrong-vault authorization,
out-of-vault paths, changed approval, different scopes, campaign isolation,
multi-deliverable blocking, and partial multi-target application; verify no
unsafe read/write and actionable stop results.

### Tests for User Story 5

- [ ] T067 [US5] Add pre-note tests for unavailable, outdated, incompatible, or wrong-vault `callerPreflight` dependencies and actionable setup results in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T068 [US5] Add context tests for campaign/group ambiguity, cross-campaign isolation, and unknown required guidance before note access in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T069 [US5] Add containment tests for lexical escape, symlink escape, outside-vault target rejection, missing parent, and occupied create destinations in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T070 [US5] Add approval tests for later exact DM approval, preview-required writes, and rejection of implicit/default/tool-permission approval in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T071 [US5] Add stale-binding tests for changed content, reason, scope, outcome, target, runtime, provenance, and output boundary in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T072 [US5] Add page-local policy tests proving preview is mandatory and approval is exempt only at apply for one explicit `preparation-note` `create` or `edit` in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T073 [US5] Add aggregate tests for safe unblocked deliverables plus blocked/failed/not-attempted changes and correct `complete`/`partially completed`/`blocked` status in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T074 [US5] Add multi-target apply tests for one applied target followed by one failed target, later remaining targets, no rollback, and fresh-cycle recovery in `tests\powershell\SessionWorkflow.Tests.ps1`

### Implementation for User Story 5

- [ ] T075 [US5] Integrate shared fail-closed preflight and immediate-revalidation foundations into `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`, `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`, and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T076 [US5] Integrate exact approval-required/non-downgradeable operation handling into `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`, `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`, and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T077 [US5] Integrate independent aggregate deliverable state, partial completion, and stop/fresh-retry reporting into `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`, `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`, and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T078 [US5] Add shared pause, setup, containment, approval, changed-preview, contradiction, and fresh-retry guidance to `skills\vault-orientation\SKILL.md` without duplicating workflow-specific content
- [ ] T079 [US5] Run `tests\powershell\SessionWorkflow.Tests.ps1` through `tests\powershell\Invoke-Tests.ps1` and resolve only US5 failures

**Checkpoint**: Every workflow stops before unsafe access, exact approval
controls consequential writes, and partial/failure reporting matches actual
state.

---

## Phase 6: User Story 3 - Apply DM Knowledge Judgments (Priority: P2)

**Goal**: Apply explicit DM knowledge decisions to named characters, subsets, or
groups and exceptions without requiring session provenance or an evidence log.

**Independent Test**: Apply individual, subset, group, and revised-exception
judgments; verify exact subjects, DM truth boundaries, separate identities, and
no fabricated provenance.

### Tests for User Story 3

- [ ] T080 [US3] Add knowledge request tests for exact `individual|subset|group` scope, named subjects/exceptions, target correspondence, and all four knowledge statuses in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T081 [US3] Add knowledge acceptance tests proving no session/evidence field is required and unrelated character/person identities are unchanged in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T082 [US3] Add knowledge ambiguity/staleness tests for changed exceptions, membership, targets, inputs, and mismatched approval in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T083 [US3] Add knowledge-safety tests proving rumor/mistaken-belief truth references stay DM-facing in prepare, preview, and applied notes in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`

### Implementation for User Story 3

- [ ] T084 [US3] Implement exact subject, membership, exception, status, target, and no-session/no-evidence validation for `knowledge.judgment` in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T085 [US3] Consume the core `PlayerSafety` truth-boundary helpers for `known`, `rumor`, `mistaken-belief`, and `does-not-know` states in `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T086 [US3] Implement exact character/group target proposals and explicit exception supersession without person-to-character conflation in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T087 [US3] Implement `knowledge.judgment` prepare/preview/apply orchestration with independent approvals and exact subject/exception target order in `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T088 [US3] Document DM authority, explicit audience/exception, no-evidence, supersession, and player-boundary handling in `skills\knowledge-lore-evolution\SKILL.md`
- [ ] T089 [US3] Run the US3 scenarios in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1` through `tests\powershell\Invoke-Tests.ps1`

**Checkpoint**: Knowledge changes affect only approved characters/group subjects
and exceptions, without evidence requirements or truth leakage.

---

## Phase 7: User Story 4 - Review Contradictions and Safely Deliver Player-Facing Material (Priority: P2)

**Goal**: Preserve conflicting accounts unchanged and produce only explicitly
bounded, final player-safe handout or read-aloud content through a separate
read-only deliverable.

**Independent Test**: Use conflicting accounts plus mixed DM/player sources;
verify neutral reporting, no source mutation, exact handout/read-aloud
boundaries, separate `player.delivery` results, and immediate final-byte safety
checks.

### Tests for User Story 4

- [ ] T090 [US4] Add contradiction tests for two versioned accounts, neutral reporting, source preservation, and blocked dependent deliverables in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T091 [US4] Add contradiction-deferral tests for unresolved/deferred persistence, no inferred chronology, and new-operation resolution in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T092 [US4] Add handout safety tests for explicit audience/boundary, DM-only facts, revealing links, embeds, hidden/collapsed callouts, metadata, and HTML-hidden content in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T093 [P] [US4] Add read-aloud tests for exact passage isolation from surrounding DM commentary, links, embeds, and metadata in `tests\powershell\SessionRecap.Tests.ps1`
- [ ] T094 [US4] Add safety invalidation and truth-separation tests for changed final bytes, changed knowledge basis, rumor-without-truth delivery, and separately approved truth revelation in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T095 [US4] Add separate `player.delivery` aggregate tests for independent no-target/no-write operation results and safe delivery while another deliverable is blocked in `tests\powershell\SessionWorkflow.Tests.ps1`

### Implementation for User Story 4

- [ ] T096 [US4] Consume shared contradiction primitives for neutral lore/recap conflict reporting and affected-deliverable blocking in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T097 [US4] Implement workflow-specific request/result handling for one or more independent `player.delivery` deliverables with explicit audience, boundary, source refs, knowledge basis, and no campaign target or approval in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T098 [US4] Implement bounded handout/read-aloud preparation and final `PlayerSafety` invocation for exact source boundaries in `skills\vault-orientation\scripts\PlayerSafety.psm1`
- [ ] T099 [P] [US4] Integrate a separate `player.delivery` result, final safety check, and partial-delivery status into `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [ ] T100 [P] [US4] Integrate a separate `player.delivery` result for exact read-aloud boundaries, contradiction dependencies, and final safety checks into `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`
- [ ] T101 [P] [US4] Integrate a separate `player.delivery` result for contradictions, rumor/truth separation, and final safety checks into `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T102 [US4] Document distinct bounded player-delivery behavior and no-write/no-approval semantics in `skills\session-preparation\SKILL.md`
- [ ] T103 [US4] Document exact read-aloud delivery and declared dependency behavior in `skills\session-recap\SKILL.md`
- [ ] T104 [US4] Document contradiction persistence, rumor/truth delivery, and separate `player.delivery` handling in `skills\knowledge-lore-evolution\SKILL.md`
- [ ] T105 [US4] Run contradiction and player-safety scenarios across `tests\powershell\SessionPreparation.Tests.ps1`, `tests\powershell\SessionRecap.Tests.ps1`, and `tests\powershell\KnowledgeLoreEvolution.Tests.ps1` through `tests\powershell\Invoke-Tests.ps1`
- [ ] T106 [US4] Validate `player.delivery` aggregate-state scenarios in `tests\powershell\SessionWorkflow.Tests.ps1` through `tests\powershell\Invoke-Tests.ps1`

**Checkpoint**: Conflicts remain unchanged and unresolved; only an independently
evaluated final safe player-delivery result can be made available.

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: Complete plugin inventory, documentation, static discovery checks,
end-to-end acceptance, and evidence-bounded qualification.

- [ ] T107 [P] Add exactly one vault-facing inventory row for each new immediate-child skill in `skills\README.md`
- [ ] T108 [P] Update implemented skill status, session/lore capabilities, and remaining installed-client limitations in `README.md`
- [ ] T109 [P] Update plugin layout, workflow ownership, shared aggregate runtime, operation boundaries, and evidence limits in `docs\architecture.md`
- [ ] T110 Add static source-audit coverage for every immediate-child `skills\*\SKILL.md`, exact inventory row counts, and vault-orientation delegation in `tests\powershell\SkillInventory.Tests.ps1`
- [ ] T111 Add static tests rejecting duplicated direct MCP authorization guidance in the three new skills using `tests\powershell\SkillInventory.Tests.ps1`
- [ ] T112 Add end-to-end synthetic scenarios for preparation → recap → lore evolution → knowledge judgment → `player.delivery`, including partial completion and immediate revalidation in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T113 Run the complete PowerShell acceptance suite with `pwsh -NoProfile -File tests\powershell\Invoke-Tests.ps1`
- [ ] T114 Follow the `README.md` Local Installation procedure from the repository root, run `copilot --plugin-dir .`, `/agent`, `/skills list`, and `copilot --plugin-dir . plugin list`, and record actual discovery evidence and unavailable checks in `specs\007-session-lore-workflows\quickstart.md`
- [ ] T115 Run the static and qualification scenarios in `specs\007-session-lore-workflows\quickstart.md` and record only actual synthetic/installed-client evidence in `specs\007-session-lore-workflows\quickstart.md`
- [ ] T116 Run `git --no-pager diff --check` and inspect `git --no-pager status --short` before completing the feature without changing any task-unrelated files

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1, T001-T007)**: No dependencies; tasks establish the exact
  paths later reused by implementation and are intentionally serialized.
- **Foundational (Phase 2, T008-T038)**: Depends on Setup paths. It blocks all
  user stories because all entry points consume the shared envelope, operation,
  partial-completion, immediate-revalidation, result-state, preview/approval,
  contradiction, and `PlayerSafety` contracts.
- **US1 (Phase 3, T039-T052)**: Depends on T008-T038; it is the suggested MVP.
- **US2 (Phase 4, T053-T066)**: Depends on T008-T038; confirmed recap and lore
  behavior do not depend on completing US1.
- **US5 (Phase 5, T067-T079)**: Depends on T008-T038 and exercises the shared
  safety foundation through all three installed entry-point shapes.
- **US3 (Phase 6, T080-T089)**: Depends on T008-T038 and follows T063 because
  both US2 and US3 edit
  `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`.
- **US4 (Phase 7, T090-T106)**: Depends on T008-T038 and the three story entry
  points, including T049, T061-T063, and T085-T087.
- **Polish (Phase 8, T107-T116)**: Depends on all desired story increments.

### User Story Dependencies

- **US1**: Independent after Foundation; its preparation exemption is not a
  precedent for any fact-changing operation.
- **US2**: Independent after Foundation; preparation is an optional input, not
  a prerequisite for confirmed outcomes.
- **US5**: Cross-cutting acceptance over all workflows; it consumes Foundation
  rather than redefining shared safety primitives.
- **US3**: Uses the combined knowledge/lore entry point; it follows the US2 edit
  to the same file.
- **US4**: Integrates `PlayerSafety` and contradiction foundations into each
  established workflow entry point.

### Parallel Opportunities

- T001-T007 are not marked **[P]** because their skill and test paths are reused
  by later implementation tasks.
- Foundation edits to `SessionWorkflow.psm1`, `RuntimeContract.psm1`,
  `ChangePreview.psm1`, `ApplyNoteChanges.psm1`, and `PlayerSafety.psm1` must be
  serialized by file; marked parallelism is intentionally absent for same-file
  work.
- After Foundation, US1 T039-T044, US2 T053-T058, and US3 T080-T083 may be split
  across contributors only by distinct test files; repeated edits to the same
  file remain sequential.
- T090 and T093 are distinct contradiction and read-aloud test tracks; handout
  tasks T092 and T094 remain serialized in
  `tests\powershell\SessionPreparation.Tests.ps1`.
- T099-T101 may run in parallel because they integrate player delivery into
  different entry-point files.
- T107-T109 may run in parallel because they edit different documentation files.

## Parallel Example: User Story 1

```text
After T038:
T039-T044: serialize preparation tests in SessionPreparation.Tests.ps1
T045-T046: serialize domain/serialization work in SessionWorkflow.psm1
T051: document the stable US1 contract in skills\session-preparation\SKILL.md

No tasks that concurrently edit SessionWorkflow.psm1, the preparation entry
point, or SessionPreparation.Tests.ps1 are marked [P].
```

## Parallel Example: User Story 2

```text
After T038:
T053-T055: recap tests in SessionRecap.Tests.ps1
T056-T057: lore tests in KnowledgeLoreEvolution.Tests.ps1
T064: recap skill guidance in skills\session-recap\SKILL.md
T065: knowledge/lore guidance in skills\knowledge-lore-evolution\SKILL.md
```

## Parallel Example: User Stories 3 and 4

```text
After the US2 edit to the shared knowledge/lore entry point:
T080-T083: knowledge tests in KnowledgeLoreEvolution.Tests.ps1
T092: handout tests in SessionPreparation.Tests.ps1
T093: read-aloud tests in SessionRecap.Tests.ps1
T099-T101: player.delivery integrations in three distinct entry-point files
```

## Implementation Strategy

### MVP First (User Story 1)

1. Finish Setup T001-T007.
2. Finish and independently validate Foundation T008-T038.
3. Finish US1 T039-T052.
4. Stop and verify that no history, knowledge, lore, or adventure-plan fact
   changed through preparation.

### Incremental Delivery

1. Shared aggregate/safety foundation.
2. US1 tentative preparation.
3. US2 confirmed recap and lore evolution.
4. US5 shared safety/approval acceptance hardening.
5. US3 explicit DM knowledge judgments.
6. US4 contradiction review and separate player-safe delivery.
7. Inventory, full Pester acceptance, installed-client evidence, and diff check.

### Finish Criteria

All 116 tasks are complete only when:

- every task retains the strict checklist shape;
- IDs are sequential from T001 through T116;
- all five story acceptance areas are represented;
- no same-file concurrent tasks are marked **[P]**;
- the complete acceptance suite, static checks, quickstart qualification, and
  `git diff --check` have been run as documented.

## Notes

- `prepare` and `preview` remain read-only in every workflow.
- Every campaign write has a mandatory preview; a page-local exemption may omit
  approval only at apply and only for one explicit `preparation-note` `create`
  or `edit` satisfying every shared and operation-specific predicate.
- `player.delivery` is a separate read-only aggregate deliverable with no
  campaign target, `preparationId`, write preview, or approval.
- Registered operations and fact-changing classifications cannot be
  downgraded by request fields.
- A stale or changed source, target, proposal, approval, runtime, provenance,
  contradiction decision, or output boundary starts a fresh cycle.
- Synthetic tests do not establish live production authorization,
  installed-client discovery, or cross-platform support.
