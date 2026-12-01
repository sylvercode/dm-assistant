---

description: "Task list for end-to-end session and lore workflow implementation"
---

# Tasks: End-to-End Session and Lore Workflows

**Input**: Design documents from `/specs/007-session-lore-workflows/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/,
quickstart.md

**Tests**: Synthetic Pester acceptance coverage is explicitly required by the
implementation plan and quickstart. Tests use disposable vaults and the
test-only authorization provider only.

**Organization**: Tasks are grouped by user story to enable independent
implementation and validation. Every path is relative to the repository root.

## Format: `- [ ] [ID] [P?] [Story?] Description`

- **[P]**: The task can run in parallel when its dependencies are complete.
- **[Story]**: User story label; present only in user-story phases.
- Every description names the file it changes or validates.

## Phase 1: Setup

**Purpose**: Establish the planned skill, entry-point, and test locations without
adding manifest components or placeholder integrations.

- [ ] T001 Create the `skills\session-preparation\SKILL.md` and `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1` entry-point skeletons specified by `specs\007-session-lore-workflows\plan.md`
- [ ] T002 [P] Create the `skills\session-recap\SKILL.md` and `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1` entry-point skeletons specified by `specs\007-session-lore-workflows\plan.md`
- [ ] T003 [P] Create the `skills\knowledge-lore-evolution\SKILL.md` and `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1` entry-point skeletons specified by `specs\007-session-lore-workflows\plan.md`
- [ ] T004 [P] Create focused test files `tests\powershell\SessionPreparation.Tests.ps1`, `tests\powershell\SessionRecap.Tests.ps1`, and `tests\powershell\KnowledgeLoreEvolution.Tests.ps1` following `tests\powershell\TestHarness.psm1`
- [ ] T005 [P] Create shared workflow acceptance coverage in `tests\powershell\SessionWorkflow.Tests.ps1` following `tests\powershell\TestHarness.psm1`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Implement the common staged runtime, operation registrations,
version binding, result envelope, and safe-apply mechanisms required by every
story.

**CRITICAL**: No user-story implementation may begin until this phase passes.

- [ ] T006 Define shared preparation/preview/apply domain values and closed common request parsing in `skills\vault-orientation\scripts\SessionWorkflow.psm1` according to `specs\007-session-lore-workflows\contracts\session-workflow-common-contract.md`
- [ ] T007 Implement canonical source and target records requiring unique non-empty `identity` and path values without control characters in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T008 Implement versioned `contextInputs` and deterministic `preparationId` binding across operation, vault, campaign/group, ordered sources/targets, arguments, and runtime/resource versions in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T009 Implement the fixed operation registrations `session.prepare`, `session.recap`, `knowledge.judgment`, and `lore.evolution` with non-downgradeable fact-changing classifications in `skills\vault-orientation\scripts\OperationRequest.psm1`
- [ ] T010 Extend structured result construction for exact `result` and `workflowResult` shapes, aggregate statuses, deliverable statuses, conflicts, and blocked items in `skills\vault-orientation\scripts\RuntimeContract.psm1`
- [ ] T011 Implement common preview regeneration and binding to exact targets, proposed content, source/reason, scope, output boundary, and ordered reviewed versions in `skills\vault-orientation\scripts\ChangePreview.psm1`
- [ ] T012 Implement exact `previewId`, `approvedPreviewId`, and mutually exclusive `declinedReviewId` enforcement with `TARGET_CONFLICT`, `CONFIRMATION_REQUIRED`, and `USER_CANCELLED` outcomes in `skills\vault-orientation\scripts\ApplyNoteChanges.psm1`
- [ ] T013 Implement deterministic multi-target application, stop-on-first-failure, actual applied/unchanged/failed/remaining reporting, and no rollback in `skills\vault-orientation\scripts\ApplyNoteChanges.psm1`
- [ ] T014 Implement fail-closed ordered pre-note orchestration for exact-vault caller confirmation, declared dependencies, shared/local guidance, campaign/group, audience, source relevance, and containment in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T015 Add reusable synthetic source/target/profile/preview fixtures for all session workflows in `tests\powershell\TestHelpers.psm1`
- [ ] T016 Add foundational Pester tests for closed field allowlists, operation downgrading prevention, digest freshness, result shape, and declined approval in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T017 Add foundational Pester tests for stop-on-first-failure, no rollback, explicit remaining targets, and fresh-cycle recovery in `tests\powershell\SessionWorkflow.Tests.ps1`

**Checkpoint**: The common staged lifecycle and exact approval/containment
contracts pass before any story-specific entry point is enabled.

---

## Phase 3: User Story 1 - Prepare a Session without Creating History (Priority: P1) 🎯 MVP

**Goal**: Produce useful tentative session preparation from explicitly selected
campaign sources without creating actual-play history, knowledge, lore, or
adventure-plan changes.

**Independent Test**: Prepare from a synthetic vault containing used and unused
adventure material, lore, rules, non-standard note locations, and distinct
character knowledge; verify a tentative result, scoped knowledge, blocked
ambiguity, and no unintended campaign changes.

### Tests for User Story 1

- [ ] T018 [P] [US1] Add preparation contract tests for selected source roles, stable session identity, zero-or-one `preparation-note` target, closed fields, and tentative section roles in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T019 [P] [US1] Add acceptance tests for relevant material at root/non-standard locations, distinct character knowledge, group exceptions, and no assumed folder creation in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T020 [P] [US1] Add acceptance tests proving preparation creates no session history, lore, knowledge, or adventure-plan changes in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T021 [P] [US1] Add blocking and stale-input tests for uncertain roles, unknown player boundary, changed sources, and `AMBIGUOUS_CONTEXT` in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T022 [P] [US1] Add apply tests for the clearly requested single preparation-note page-local exception and rejection of broader or fact-creating targets in `tests\powershell\SessionPreparation.Tests.ps1`

### Implementation for User Story 1

- [ ] T023 [P] [US1] Implement preparation-only source role, session, target, audience, section, knowledge-scope, and uncertainty validation in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T024 [US1] Implement tentative draft construction with `status: "tentative"` and section roles `context`, `possible-event`, `reminder`, `possible-discovery`, or `unused-preparation` in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T025 [US1] Implement preparation target create/edit planning and the single explicit `preparation-note` approval exception without permitting fact changes in `skills\vault-orientation\scripts\ChangePreview.psm1`
- [ ] T026 [US1] Implement UTF-8 JSON `prepare|preview|apply` orchestration and exact preparation allowlists in `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [ ] T027 [US1] Wire selected source reads, deterministic prepare results, read-only prepare/preview, safe apply, and explicit partial/blocked deliverables into `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [ ] T028 [US1] Add `session.prepare` operation usage, vault-orientation delegation, tentative-only content rules, no-write boundaries, and blocked-result guidance to `skills\session-preparation\SKILL.md`
- [ ] T029 [US1] Run `tests\powershell\SessionPreparation.Tests.ps1` through `tests\powershell\Invoke-Tests.ps1` and resolve only preparation-story failures

**Checkpoint**: Preparation is independently usable as a tentative, read-only
draft or one safe local write; no campaign facts change.

---

## Phase 4: User Story 2 - Record Actual Play and Lore Evolution (Priority: P1)

**Goal**: Draft and approve recaps from confirmed outcomes, preserve unused
preparation and adventure plans, and record established lore evolution with
exact or explicitly absent session provenance.

**Independent Test**: Use mixed preparation and DM-confirmed outcomes with an
unused encounter and a world-state change; verify only confirmed events enter
the recap, run plans remain unchanged, prior lore remains, and ambiguous
provenance or outcomes block without invention.

### Tests for User Story 2

- [ ] T030 [P] [US2] Add recap tests for exact `dm-confirmed` outcomes, one `session-record` target, missing or contradictory outcome blocking, and always-required approval in `tests\powershell\SessionRecap.Tests.ps1`
- [ ] T031 [P] [US2] Add recap tests for preparation dispositions `used`, `unused`, and `superseded`, exact used-to-outcome mappings, and unchanged adventure plans in `tests\powershell\SessionRecap.Tests.ps1`
- [ ] T032 [P] [US2] Add lore tests for preserved prior state, established new state, exact single-session provenance, explicit-none provenance, and no fabricated link in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T033 [P] [US2] Add lore tests rejecting future intent and unresolved multi-session candidates without persisting candidate links in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T034 [P] [US2] Add stale recap/lore input, changed proposal, contradiction, and mismatched approval tests in `tests\powershell\SessionRecap.Tests.ps1` and `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`

### Implementation for User Story 2

- [ ] T035 [P] [US2] Implement recap request/result validation, confirmed-outcome filtering, preparation disposition mapping, divergence records, and unresolved-outcome blocking in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T036 [P] [US2] Implement lore-evolution validation for explicit `factId`, `priorState`, established `newState`, basis, one-session or explicit-none provenance, and multi-session `AMBIGUOUS_CONTEXT` in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T037 [US2] Implement recap preview/apply serialization that keeps `unusedPreparation` and `supersededPreparation` outside actual play and maps each `used` item to one or more confirmed outcome IDs in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T038 [US2] Implement lore preview/apply serialization preserving complete prior context and refusing future-intent or candidate-session writes in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T039 [US2] Implement exact `session.recap` staged JSON orchestration with read-only adventure-plan inputs and always-required exact preview approval in `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`
- [ ] T040 [US2] Implement safe partial recap delivery when unrelated lore or knowledge changes are blocked without reporting those campaign changes as applied in `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`
- [ ] T041 [US2] Add confirmed-outcome, unused-preparation, ambiguity, preservation, and separate-operation guidance to `skills\session-recap\SKILL.md`
- [ ] T042 [US2] Implement the `lore.evolution` branch with exact staged request validation, preview/apply, preserved lore, and provenance decisions in `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T043 [US2] Add lore-state, provenance, future-intent, and ambiguity handling to `skills\knowledge-lore-evolution\SKILL.md`
- [ ] T044 [US2] Run `tests\powershell\SessionRecap.Tests.ps1` and `tests\powershell\KnowledgeLoreEvolution.Tests.ps1` through `tests\powershell\Invoke-Tests.ps1` and resolve only recap/lore-story failures

**Checkpoint**: Actual play and lore evolution are independently testable while
adventure plans, unresolved outcomes, and ambiguous provenance remain unchanged.

---

## Phase 5: User Story 5 - Stop Unsafe Work and Request Appropriate Approval (Priority: P1)

**Goal**: Fail closed before unsafe note access and require exact later DM
approval for consequential campaign changes while preserving honest partial
results for unblocked work.

**Independent Test**: Exercise dependency failure, wrong-vault authorization,
out-of-vault paths, stale target/content, changed approval, multi-deliverable
blocking, and partial multi-target application; verify no unintended read/write
and actionable stop results.

### Tests for User Story 5

- [ ] T045 [P] [US5] Add pre-note tests for unavailable or incompatible dependencies, wrong-vault `callerPreflight`, campaign/group ambiguity, and campaign isolation in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T046 [P] [US5] Add path and source tests for lexical escape, symlink escape, outside-vault target rejection, missing parent, and occupied create destination in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T047 [P] [US5] Add approval tests for later exact DM approval, stale input/target, changed content/reason/scope/outcome, and invalid reused preview binding in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T048 [P] [US5] Add result tests for safe unblocked deliverables plus blocked changes and for one applied target followed by a failed target in `tests\powershell\SessionWorkflow.Tests.ps1`

### Implementation for User Story 5

- [ ] T049 [US5] Enforce `prepare` as read-only and apply the page-local approval exception only to the `apply` stage for one safe preparation-note edit in `skills\vault-orientation\scripts\SessionWorkflow.psm1` and `skills\vault-orientation\scripts\ChangePreview.psm1`
- [ ] T050 [US5] Recheck canonical containment, campaign/group identity, source/target versions, runtime/resource identity, dependencies, and approval immediately before every affected read or write in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T051 [US5] Aggregate one result per deliverable with `available`, `applied`, `unchanged`, `blocked`, `failed`, or `not-attempted` and label blocked campaign changes unapplied in `skills\vault-orientation\scripts\RuntimeContract.psm1`
- [ ] T052 [US5] Implement partial workflow completion that returns safe independent deliverables while leaving blocked campaign changes unapplied in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T053 [US5] Implement approval-required previews for every multi-note, destructive, restructuring, actual-play, lore, knowledge, or continuity-changing proposal in `skills\vault-orientation\scripts\ChangePreview.psm1`
- [ ] T054 [US5] Add shared pause, conflict, setup, approval, and fresh-retry instructions to `skills\vault-orientation\SKILL.md` without duplicating workflow-specific content
- [ ] T055 [US5] Run `tests\powershell\SessionWorkflow.Tests.ps1` through `tests\powershell\Invoke-Tests.ps1` and resolve only safety/approval failures

**Checkpoint**: Every workflow fails closed before unsafe access, exact approval
controls consequential writes, and partial/failure reporting matches actual
state.

---

## Phase 6: User Story 3 - Apply DM Knowledge Judgments (Priority: P2)

**Goal**: Apply explicit DM knowledge decisions to only the named individual,
subset, or group, including named exceptions, without requiring a session or
evidence log.

**Independent Test**: Apply individual and group judgments to a synthetic group
with absent and uninformed members; verify exact subjects, explicit exceptions,
truth boundaries, identity separation, and no fabricated provenance.

### Tests for User Story 3

- [ ] T056 [P] [US3] Add knowledge request tests for exact `individual|subset|group` scope, named subjects/exceptions, target correspondence, and statuses `known`, `rumor`, `mistaken-belief`, or `does-not-know` in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T057 [P] [US3] Add acceptance tests proving no session or evidence field is required and unrelated characters/person identities are not changed in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T058 [P] [US3] Add tests for changed exception supersession, ambiguous membership, stale target/inputs, and mismatched approval in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T059 [P] [US3] Add tests proving rumor/mistaken-belief truth references remain DM-facing in prepare, preview, and applied knowledge notes in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`

### Implementation for User Story 3

- [ ] T060 [US3] Implement exact subject, membership, exception, knowledge status, target, and truth-reference validation for `knowledge.judgment` in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T061 [US3] Implement character/group knowledge update proposals and explicit exception supersession without person-to-character conflation in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T062 [US3] Implement DM-only truth reference handling for `known`, `rumor`, `mistaken-belief`, and `does-not-know` states in `skills\vault-orientation\scripts\PlayerSafety.psm1`
- [ ] T063 [US3] Implement prepare/preview/apply `knowledge.judgment` orchestration with exact subject/exception target order and approved multi-target result reporting in `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T064 [US3] Add DM-authority, explicit audience/exception, no-evidence, supersession, and player-boundary guidance to `skills\knowledge-lore-evolution\SKILL.md`
- [ ] T065 [US3] Run the knowledge-judgment scenarios in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1` through `tests\powershell\Invoke-Tests.ps1`

**Checkpoint**: Knowledge changes affect only approved character/group subjects
and exceptions, with no evidence requirement and no truth leakage.

---

## Phase 7: User Story 4 - Review Contradictions and Safely Deliver Player-Facing Material (Priority: P2)

**Goal**: Preserve conflicting accounts unchanged and deliver only explicitly
bounded, final player-safe handout or read-aloud content.

**Independent Test**: Use contradictory campaign accounts plus mixed DM/player
source content; verify neutral conflict reporting, no source mutation, and
delivery-time removal of all DM-only facts, links, embeds, metadata, and
surrounding commentary.

### Tests for User Story 4

- [ ] T066 [P] [US4] Add contradiction tests for at least two versioned accounts, neutral reporting, deferral, unchanged sources, and blocked dependent deliverables in `tests\powershell\KnowledgeLoreEvolution.Tests.ps1`
- [ ] T067 [P] [US4] Add handout safety tests for explicit audience/boundary, DM-only facts, revealing links, secret embeds, hidden/collapsed callouts, metadata, and HTML-hidden content in `tests\powershell\SessionPreparation.Tests.ps1`
- [ ] T068 [P] [US4] Add read-aloud tests for exact passage isolation from surrounding DM commentary, links, embeds, and metadata in `tests\powershell\SessionRecap.Tests.ps1`
- [ ] T069 [P] [US4] Add invalidation and rumor tests for changed final bytes, rumor-without-truth delivery, and separately approved truth revelation in `tests\powershell\SessionPreparation.Tests.ps1`

### Implementation for User Story 4

- [ ] T070 [US4] Implement contradiction identity, at-least-two versioned account references, neutral conflict descriptions, deferral state, and new-operation resolution rules in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T071 [US4] Implement non-mutating contradiction aggregation that blocks only affected deliverables and never infers chronology or accepted reality in `skills\vault-orientation\scripts\SessionWorkflow.psm1`
- [ ] T072 [US4] Implement bounded `handout` and `read-aloud` deliverables with explicit audience, exact intended boundary, versioned sources, knowledge basis, and final draft state in `skills\vault-orientation\scripts\PlayerSafety.psm1`
- [ ] T073 [US4] Implement final-content findings and `exclude`, `block`, or `retain` decisions for all DM-only facts, links, embeds, hidden content, metadata, and surrounding commentary in `skills\vault-orientation\scripts\PlayerSafety.psm1`
- [ ] T074 [US4] Implement exact safe-byte `safety_version` generation, `{ kind, sourceBoundary, checkedVersion, passed: true }` results, and invalidation after every content or boundary change in `skills\vault-orientation\scripts\PlayerSafety.psm1`
- [ ] T075 [P] [US4] Integrate final `PlayerSafety` checks and partial-delivery status into `skills\session-preparation\scripts\Invoke-DmSessionPreparation.ps1`
- [ ] T076 [P] [US4] Integrate exact read-aloud boundaries, contradiction blocking, and final `PlayerSafety` checks into `skills\session-recap\scripts\Invoke-DmSessionRecap.ps1`
- [ ] T077 [P] [US4] Integrate contradiction reports, rumor/truth separation, and final `PlayerSafety` checks into `skills\knowledge-lore-evolution\scripts\Invoke-DmKnowledgeLoreEvolution.ps1`
- [ ] T078 [US4] Run all player-safety and contradiction scenarios across the three workflow test files through `tests\powershell\Invoke-Tests.ps1`

**Checkpoint**: Conflicts remain source-preserving and unresolved until a new
approved operation; only exact final safe player-facing bytes can be delivered.

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: Complete plugin inventory, documentation, static discovery checks,
and evidence-bounded validation across all stories.

- [ ] T079 [P] Add exactly one vault-facing inventory row for each new immediate-child skill in `skills\README.md`
- [ ] T080 [P] Update the current implemented skill list, session/lore status, and remaining installed-client limitations in `README.md`
- [ ] T081 [P] Update the plugin layout, workflow ownership, shared runtime modules, operation boundaries, and evidence limits in `docs\architecture.md`
- [ ] T082 [P] Add or update static inventory/source-audit coverage for every immediate-child `skills\*\SKILL.md`, exact inventory row count, and vault-orientation delegation in `tests\powershell\SkillInventory.Tests.ps1`
- [ ] T083 [P] Validate every new skill delegates to `vault-orientation` and does not duplicate direct MCP authorization guidance in `tests\powershell\SkillInventory.Tests.ps1`
- [ ] T084 Add end-to-end synthetic scenarios covering preparation → recap → lore evolution → knowledge judgment → safe delivery in `tests\powershell\SessionWorkflow.Tests.ps1`
- [ ] T085 Run the complete PowerShell acceptance suite with `pwsh -NoProfile -File tests\powershell\Invoke-Tests.ps1`
- [ ] T086 Follow the `README.md` Local Installation procedure from the repository root by running `copilot --plugin-dir .`, `/agent`, `/skills list`, and `copilot --plugin-dir . plugin list`; record the client version, observed discovery results for all three new skills, and any unavailable check as explicitly unverified evidence in `specs\007-session-lore-workflows\quickstart.md`
- [ ] T087 Run all static checks and qualification scenarios in `specs\007-session-lore-workflows\quickstart.md`, recording only actual local synthetic and installed-client evidence in the final change summary
- [ ] T088 Run `git --no-pager diff --check` and inspect `git --no-pager status --short` before completing the feature

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies; T001-T005 can establish planned paths.
- **Foundational (Phase 2)**: Depends on Phase 1; T006-T017 block every user
  story because all entry points use the common request, preview, apply, result,
  and containment contracts.
- **User Story 1 (Phase 3)**: Depends on Foundational; this is the suggested MVP.
- **User Story 2 (Phase 4)**: Depends on Foundational and can be developed in
  parallel with User Story 1 after T006-T017.
- **User Story 5 (Phase 5)**: Depends on Foundational; validates and completes
  cross-cutting behavior required by every write-capable flow.
- **User Story 3 (Phase 6)**: Depends on Foundational and the shared
  `knowledge-lore-evolution` entry point established in T003 and T042.
- **User Story 4 (Phase 7)**: Depends on the story entry points from T026, T039,
  T042, and T063 plus the common runtime.
- **Polish (Phase 8)**: Depends on all desired user stories being complete.

### User Story Dependencies

- **US1 (P1)**: Independent after Foundational.
- **US2 (P1)**: Independent after Foundational; consumes preparation artifacts
  when present but does not require US1 for confirmed outcomes.
- **US5 (P1)**: Safety/approval increment; its tests validate all shared runtime
  behavior but do not depend on a completed workflow-specific UI.
- **US3 (P2)**: Independent after Foundational and uses the combined
  knowledge/lore entry point from US2.
- **US4 (P2)**: Integrates across workflow entry points but its shared
  contradiction and player-safety behavior remains separately testable.

### Parallel Opportunities

- T001-T005 may run in parallel after agreeing the planned paths.
- T006-T014 touch different responsibilities but must coordinate changes to
  shared runtime files; do not parallelize multiple writes to the same file.
- US1 test tasks T018-T022 can run in parallel with implementation design after
  contracts are stable.
- US2 recap and lore test/implementation tracks can proceed in parallel across
  `SessionRecap.Tests.ps1` and `KnowledgeLoreEvolution.Tests.ps1`.
- US3 and US4 can proceed in parallel after the shared entry points exist.
- T079-T083 documentation and static-audit tasks are independent once skills and
  runtime behavior stabilize.

## Parallel Example: User Story 1

```text
T018: Preparation allowlist and role tests in tests\powershell\SessionPreparation.Tests.ps1
T019: Relevance and knowledge-scoping scenarios in tests\powershell\SessionPreparation.Tests.ps1
T020: No-history/no-knowledge mutation scenarios in tests\powershell\SessionPreparation.Tests.ps1

T023: Preparation-specific validation in skills\vault-orientation\scripts\SessionWorkflow.psm1
T025: Page-local preview/apply policy in skills\vault-orientation\scripts\ChangePreview.psm1
T028: Portable skill guidance in skills\session-preparation\SKILL.md
```

## Parallel Example: User Story 4

```text
T066: Contradiction fixtures in tests\powershell\KnowledgeLoreEvolution.Tests.ps1
T067: Handout safety fixtures in tests\powershell\SessionPreparation.Tests.ps1
T068: Read-aloud fixtures in tests\powershell\SessionRecap.Tests.ps1
T069: Safety invalidation fixtures in tests\powershell\SessionPreparation.Tests.ps1

T070: Contradiction lifecycle in SessionWorkflow.psm1
T072-T074: Bounded final-content safety in PlayerSafety.psm1
```

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1 and the shared Phase 2 runtime.
2. Complete Phase 3 for tentative session preparation.
3. Validate User Story 1 independently with
   `tests\powershell\SessionPreparation.Tests.ps1`.
4. Stop and review: preparation must never create history, knowledge, lore, or
   adventure-plan changes.

### Incremental Delivery

1. Setup + Foundational runtime.
2. US1 tentative preparation.
3. US2 confirmed recap and lore evolution.
4. US5 safety/approval hardening over all staged operations.
5. US3 explicit DM knowledge judgments.
6. US4 contradiction and player-safety completion.
7. Polish, inventory, full acceptance suite, and evidence-bounded quickstart.

### Parallel Team Strategy

1. One contributor completes the shared runtime in Phase 2.
2. After the foundation:
   - Contributor A: US1 preparation.
   - Contributor B: US2 recap/lore.
   - Contributor C: US5 safety/approval acceptance hardening.
3. Add US3 and US4 after the shared entry points and `PlayerSafety` module are
   stable.
4. Merge only after the complete Pester suite and static inventory audit pass.

## Notes

- `prepare` and `preview` are read-only in every workflow.
- Approval-required operations cannot be downgraded by request fields.
- Every operation requires explicit vault/campaign/group context and truthful
  exact-vault `callerPreflight`.
- A stale source, target, proposal, approval, runtime, provenance decision, or
  output boundary requires a fresh prepare/preview/approval cycle.
- Synthetic tests do not establish live MCP authorization, installed-client
  discovery, production authorization, or cross-platform support.
