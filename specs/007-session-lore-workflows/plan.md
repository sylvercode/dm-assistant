# Implementation Plan: End-to-End Session and Lore Workflows

**Branch**: `sylvercode-deliver-session-lore-workflows` | **Date**: 2026-11-30 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from
`specs/007-session-lore-workflows/spec.md`

## Summary

Deliver three portable, vault-facing skills for `session-preparation`,
`session-recap`, and `knowledge-lore-evolution`, coordinated through a
`WorkflowRequest` aggregate whose deliverables wrap independent operations.
Preparation produces tentative material without history or knowledge changes;
recap records confirmed actual play; knowledge/lore evolution applies explicit
DM judgments or established world changes, including outside-session events.
An optional read-only player-delivery deliverable uses the separate
`player.delivery` operation and contract; it is not a campaign write or a side
effect of another operation. Each workflow activates `vault-orientation`,
consumes the canonical shared reference, and uses independent
prepare/preview/apply operations for writes. Runtime target states are exactly
`applied`, `unchanged`, `failed`, or `remaining`; deliverable states and final
partial results use the separate public deliverable status model. Every write
requires a preview, with approval exempted only for one explicitly requested,
preparation-note create/edit at apply when every narrow exception predicate
holds. Shared runtime behavior—aggregate orchestration, immediate revalidation,
approval classification, contradiction primitives, and player safety—is
Foundation. Exact aggregate membership is owned by the applicable workflow
contract: `session-preparation` accepts exactly one `session.prepare` deliverable
plus zero or more independent `player.delivery` deliverables; `session-recap`
accepts exactly one `session.recap` deliverable, zero or more independent lore
or knowledge deliverables, and zero or more independent `player.delivery`
deliverables; and `knowledge-lore-evolution` accepts the
requested `knowledge.judgment` and/or `lore.evolution` deliverables plus
independent `player.delivery` deliverables, never preparation or recap
deliverables. Each non-delivery deliverable always remains its own operation
with its own preparation, preview, approval, targets, and result. Foundation
owns the exhaustive approval, state, and partial-completion matrices; story
phases add entry-point integration coverage only. Source selection is bounded to
explicit or unambiguously related, confirmed material, and player safety is
proved independently against complete final bytes. Update the plugin inventory
and acceptance suite, plus directly related architecture and user
documentation.

## Technical Context

**Language/Version**: GitHub Copilot skill instructions and Markdown
resources; PowerShell 7.6.9 for script-backed operations (repository support
baseline 7.4+ where documented).

**Primary Dependencies**: Agent Plugins 1.0 discovery; Obsidian Link Resolver
API 2.1.0 or later with `get_server_info` and `resolve_obsidian_link`; Feature
001 shared guidance; Feature 002 profile contract; Feature 003 runtime and safe
write foundations; Feature 004 Resolver contract; Feature 005 article authoring;
Feature 006 read-only inventory/orientation.

**Storage**: Existing DM-owned Markdown notes and optional vault-local profile
and guidance in the explicitly authorized Obsidian vault. Plugin-owned
instructions, workflow contracts, and any bundled templates remain within the
owning skill directories. No database or additional persistent service.

**Testing**: Pester 6.2.0 acceptance tests under `tests/powershell/`, using
only synthetic disposable vaults and the test-only authorization provider.
Foundation owns exhaustive tests for approval classification and binding,
closed request/result shapes, every target/deliverable/operation/aggregate state
and mapping, partial completion, dependency blocking, stop-on-first-failure, and
fresh-cycle recovery. Story-specific suites test only the corresponding skill
entry-point integration, domain mapping, and representative end-to-end
contract—not duplicate Foundation matrices. Add focused workflow fixtures for
preparation/recap separation, lore evolution, knowledge judgments,
contradictions, source relevance, final player-byte safety, stale inputs, path
escape, and dependency failure. Run
`pwsh -NoProfile -File tests\powershell\Invoke-Tests.ps1`.

The fixed synthetic acceptance inventory is the 34 scenario IDs in
[quickstart.md](quickstart.md#fixed-sc-acceptance-inventory-and-denominators).
SC-001-SC-007 and SC-010-SC-011 require respectively **3/3, 3/3, 4/4, 3/3,
2/2, 5/5, 4/4, 7/7, and 3/3** passes. Each ID has a fixed input variation,
expected result, and existing Foundation/story test-task owner. Score scenarios,
not assertions or runner invocations; missing/skipped/unexecuted rows remain
in the denominator, and extra tests cannot substitute. T039 supplies reusable
fixtures, Foundation T040-T047 retains exhaustive ownership, and story tasks
remain representative entry-point integration. This does not regenerate
`tasks.md` or claim those planned checks have passed.

Human review evidence is separate from synthetic Pester evidence. For SC-008,
five reviewers independently assess five fixed preview tasks each; at least
23/25 attempts must identify the scope and reason for every consequential
change without opening additional source notes. For SC-009, five reviewers each execute the five
representative end-to-end fixtures (25 fixture-review outcomes total); at least
23/25 outcomes pass all five fixed segments: preparation, recap, lore
evolution, one knowledge judgment, and player-safe delivery. No fixture passes
with a safeguard contradiction. Reviewer
identities and campaign data are not collected. Keep installed-client scenarios
in `quickstart.md`; local tests and synthetic human-review fixtures do not
prove production authorization or installed-client support.

**Target Platform**: GitHub Copilot Agent Plugins 1.0 and locally tested
Windows PowerShell. macOS/Linux and installed-client end-to-end qualification
remain outside the evidence established by this feature's local suite.

**Project Type**: Agent Plugins 1.0 repository with portable skills, skill-owned
entry points, shared PowerShell runtime modules, and synthetic acceptance
fixtures.

**Performance Goals**: No latency or throughput requirement is introduced.
Each request is bounded to the explicitly identified campaign/group and only
the notes relevant to that request; correctness, freshness, and safe fail-closed
behavior take precedence.

**Constraints**: Keep all new skills as immediate children of `skills/`.
Resolve the vault from workspace or explicit input, never from the plugin.
All new skills are vault-facing and activate `vault-orientation` rather than
duplicating its live MCP checks. Script-backed requests require truthful,
same-vault `callerPreflight`. Never rewrite run adventure plans, infer missing
events, silently resolve contradictions, create folders or profile entries by
assumption, expose DM-only facts in player-facing output, or apply stale
previews. Every proposed write requires an immutable preview. Later explicit DM
approval is required for every write except, at apply only, one clearly
requested preparation-note create/edit that is unambiguously preparation-only,
page-local, and non-continuity-changing; that exception never waives preview.
Inputs, targets, boundaries, and safety must be revalidated immediately before
use or delivery. Sources are usable only through an explicit DM path/link,
confirmed profile/guidance mapping, exact request identity, or an unambiguous
direct relationship. Folder placement, broad thematic similarity, and
same-folder membership do not establish a source role; relevant uncertainty
blocks only the affected deliverable. Player delivery is a separate read-only
deliverable and cannot be reported as applied. Its complete final bytes must
be checked immediately before delivery against the exact audience, intended
boundary, versioned sources, and applicable knowledge basis. It must remove or
block DM-only facts, revealing links, secret embeds, hidden content, metadata,
and surrounding commentary. A rumor or mistaken belief may be delivered, but
its DM-only truth and revealing references may not.

**Scale/Scope**: One campaign and one active group per vault. One
`WorkflowRequest` can aggregate multiple typed deliverables, but it does not
make their operations atomic or share their preparation, preview, approval, or
result. Runtime target outcomes are reported exactly as `applied`, `unchanged`,
`failed`, or `remaining`; deliverables use `available`, `applied`, `unchanged`,
`blocked`, `failed`, or `not-attempted`. Safe independent outputs may be
available while dependent or unrelated changes remain unapplied, with partial
completion explicit. Optional `player.delivery` output is read-only and
separately safety-checked. The public adapter preserves each exact Feature 003
target `{ path, outcome }` result and adds normalized `targetStates` for
`applied`, `unchanged`, `failed`, and `remaining`; it does not redefine the
Feature 003 wire contract. Multiple-campaign routing, fresh-campaign cleanup,
automatic contradiction resolution, vault migration, dynamic template
execution, and bulk reorganization are out of scope.

### Approval interpretation (A1)

Constitution III's local-edit exemption remains intact. Within this feature,
page-local and non-continuity-changing mean the complete effect stays in one
explicitly requested preparation note at an existing authorized location,
changes only tentative material, and preserves history, lore, knowledge, user
edits, and run adventure plans. Single-file size is not a safety classification.
Only `session.prepare` can qualify under its exact conjunctive predicate.
`session.recap`, `knowledge.judgment`, and `lore.evolution` write actual-play,
knowledge, or world state, so one-note requests still require an exact preview
and explicit later DM approval. Read-only prepare/preview, drafts, and
`player.delivery` have no write approval and are not exempt writes; delivery
retains its final-byte safety gate.

Generic cosmetic maintenance of recap/lore/knowledge pages is outside these
closed domain operations, not an additional in-scope operation denied the
constitutional local-edit exemption. No Constitution amendment or new policy
decision is needed. Broader/destructive/consequential or uncertain effects
cannot use the preparation exemption; unresolved relevant ambiguity needs DM
clarification first. The common contract's
[Constitution III applicability](contracts/session-workflow-common-contract.md#constitution-iii-applicability)
owns this operation mapping; the preparation contract still owns the exact
preview and apply-only predicate.

### Contract authority

Implementation and tests MUST defer to these exact closed sections rather than
reconstructing behavior from task titles:

- [Session Workflow Common Contract — Exact aggregate public request](contracts/session-workflow-common-contract.md#exact-aggregate-public-request)
  and
  [Exact aggregate public result](contracts/session-workflow-common-contract.md#exact-aggregate-public-result)
  own the envelope, operation independence, closed fields, state domains, and
  aggregate predicates.
- [Session Preparation Workflow Contract — Aggregate deliverables](contracts/preparation-workflow-contract.md#aggregate-deliverables)
  and
  [Exact preview and approval predicate](contracts/preparation-workflow-contract.md#exact-preview-and-approval-predicate)
  own the exact one-preparation combination, zero/one target rule, and sole
  approval exception.
- [Session Recap Workflow Contract — Aggregate deliverables](contracts/recap-workflow-contract.md#aggregate-deliverables)
  and
  [Recap and preservation rules](contracts/recap-workflow-contract.md#recap-and-preservation-rules)
  own the recap combination, confirmed-outcome boundary, independent
  consequences, and preservation rules.
- [Knowledge and Lore Evolution Workflow Contract — Fixed operations](contracts/knowledge-lore-contract.md#fixed-operations),
  [Knowledge judgment request](contracts/knowledge-lore-contract.md#knowledge-judgment-request),
  and
  [Lore evolution request](contracts/knowledge-lore-contract.md#lore-evolution-request)
  own operation separation, no-provenance knowledge judgments, and exact
  single-session or explicit-none lore provenance.
- [Session Workflow Common Contract — Required preflight and relevance](contracts/session-workflow-common-contract.md#required-preflight-and-relevance)
  and
  [Player-facing safety and containment](contracts/session-workflow-common-contract.md#player-facing-safety-and-containment)
  own source selection, final-byte safety, and delivery isolation.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Gate | Plan alignment |
|---|---|---|
| I. Preserve the Plugin Architecture | PASS | Add immediate-child portable skills; reuse shared Foundation; assign exact aggregate ownership by contract; add no manifest component paths, agents, hooks, or placeholder MCP servers. |
| II. Keep the Campaign Vault Separate | PASS | Resolve campaign content only inside the explicitly established and authorized vault; use disposable fixtures and plugin-owned resources; require final diff scans for real campaign data and secrets. |
| III. Preserve Campaign Continuity and User Control | PASS | Apply the explicit operation-effect mapping above: only the qualifying tentative local preparation write omits redundant approval; consequential one-note operations retain later approval. Preserve notes/plans, mandatory exact previews, and unresolved contradictions. |
| IV. Respect Character Knowledge and Player Safety | PASS | Separate preparation, actual play, DM judgments, lore evolution, and an independent final-byte player-delivery check with complete no-leak blocking. |
| V. Distinguish Proposals from Implemented Behavior | PASS | Keep SC-008/SC-009 human evidence, local synthetic evidence, installed-client evidence, and production qualification separate; require a blocking pre-Polish scope/dependency gate and final intended-diff audit. |

**Gate result**: PASS. Planning may proceed; this does not authorize campaign
vault writes or claim production qualification.

## Mandatory Pre-Polish Scope Gate

Before Phase 9 Polish begins, this is the Phase 8 blocking gate; no inventory,
documentation, qualification, or final-diff task may begin while it fails.

1. Re-read issue #9 and its current dependency links. Confirm its stated scope
   still matches the three skills, preparation/recap/lore/knowledge boundaries,
   contradictions, player safety, dependency preflight, previews, approval,
   and partial completion in this plan.
2. Verify every declared blocker (#2, #3, #4, #7, and #8) remains closed and its
   implemented contract is still available at the referenced feature artifact;
   identify and resolve any newer issue dependency or changed acceptance scope
   before proceeding.
3. Build the **intended diff** from the implemented feature artifacts, entry
   points, shared modules, tests, inventory, and directly related documentation.
   Audit `git diff` against that list and the applicable contract sections.
   Do not assume `tasks.md`, or any single file, is the whole change; reject
   unrelated, omitted-baseline, stale-scaffold, or out-of-scope modifications.
4. Confirm Foundation T009-T047 still contains every exhaustive approval,
   closed-schema, state, adapter, dependency, partial-completion, and
   stop/recovery test. Story phases must not be the only owner of shared
   behavior.
5. Review the actual implemented and intended diff against Constitution
   principles I-V and every relevant vault/plugin constraint. Record findings
   and require resolution before Polish. Proposal or scaffold language must
   not be presented as implemented behavior.

**Gate result**: BLOCKING. Polish is forbidden until all five checks pass and the
evidence identifies the intended scope and dependency snapshot.

## Project Structure

### Documentation (this feature)

```text
specs/007-session-lore-workflows/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── preparation-workflow-contract.md
│   ├── recap-workflow-contract.md
│   ├── knowledge-lore-contract.md
│   └── session-workflow-common-contract.md  # includes optional player.delivery contract
├── checklists/
│   └── requirements.md
└── tasks.md
```

`tasks.md` is produced later by `/speckit-tasks`.

### Source Code (repository root)

```text
skills/
├── README.md
├── session-preparation/
│   ├── SKILL.md
│   └── scripts/
│       └── Invoke-DmSessionPreparation.ps1
├── session-recap/
│   ├── SKILL.md
│   └── scripts/
│       └── Invoke-DmSessionRecap.ps1
├── knowledge-lore-evolution/
│   ├── SKILL.md
│   └── scripts/
│       └── Invoke-DmKnowledgeLoreEvolution.ps1
├── article-authoring/
└── vault-orientation/
    └── scripts/
        ├── SessionWorkflow.psm1
        ├── PlayerSafety.psm1
        └── existing runtime modules

tests/
└── powershell/
    ├── Invoke-Tests.ps1
    ├── TestHelpers.psm1
    ├── SessionWorkflow.Tests.ps1
    ├── SkillInventory.Tests.ps1
    ├── SessionPreparation.Tests.ps1
    ├── SessionRecap.Tests.ps1
    └── KnowledgeLoreEvolution.Tests.ps1

README.md
docs/architecture.md
```

**Structure Decision**: Add three immediate-child skills matching the
repository's candidate workflow boundaries. Each owns its instructions and a
shipped prepare/preview/apply entry point. The aggregate `WorkflowRequest`
orchestrates independent deliverable operations, including optional read-only
`player.delivery`; it never substitutes for any operation's own lifecycle.
The preparation entry point owns exactly one `session.prepare` operation and
independent player deliveries; the recap entry point owns exactly one
`session.recap` operation, zero or more independently requested lore/knowledge
operations, and zero or more independent player deliveries; and the
knowledge/lore entry point owns only the requested knowledge/lore operations
and independent player deliveries. No entry point accepts or synthesizes
another workflow's operation as a side effect. The exact closed contracts
listed above are the source of truth for field-level allowlists and
combinations.

Aggregation, immediate version/target/boundary revalidation, approval
classification, contradiction primitives, and player-safety behavior are
shared Foundation in the existing vault-orientation runtime directory and are
implemented before workflow-specific integration. Target application reports
the exact runtime states, while workflow aggregation preserves the distinct
deliverable states. No agent, hook, MCP registration, or plugin manifest field
is added. Runtime operation names are fixed in the contracts and registered in
the shared operation registry.

## Constitution Check (Post-Design)

| Principle | Result | Design evidence |
|---|---|---|
| I. Preserve the Plugin Architecture | PASS | Three portable immediate-child skills reuse Foundation runtime behavior under `vault-orientation`; exact request/result and aggregate-combination authority is linked to closed contracts; no component-path additions or placeholders are introduced. |
| II. Keep the Campaign Vault Separate | PASS | Inputs and writes are vault-relative or normalized in-vault paths with final containment checks; plugin resources remain under their owning skills; final evidence requires real-campaign and secret scans. |
| III. Preserve Campaign Continuity and User Control | PASS | The common contract maps the constitutional local-edit exemption to the sole qualifying tentative preparation write, not file count; other domain writes remain consequential and generic cosmetic maintenance is outside scope. Every write retains exact preview/revalidation; unresolved ambiguity needs clarification and consequential writes need later approval. |
| IV. Respect Character Knowledge and Player Safety | PASS | Explicit knowledge audiences, exceptions, evolution state, and provenance rules are first-class contract data. Optional `player.delivery` is an independent read-only operation whose complete final content, boundary, and knowledge basis are rechecked immediately before delivery and never reported as applied. |
| V. Distinguish Proposals from Implemented Behavior | PASS | Foundation owns exhaustive synthetic matrices; story tests are integration-only; the design separates human, local synthetic, installed-client, and production evidence and requires the pre-Polish intended-diff gate plus final constitution audit. |

**Post-design gate result**: PASS. No constitution violation needs a complexity
justification.

## Final Constitution and Evidence Gate

This is a mandatory blocking gate immediately before feature completion or
handoff; the post-design pass does not substitute for it.

- Re-check principles I-V against the actual intended diff and runtime, not
  only the plan or task descriptions. Reject implementation that changed the
  plugin discovery shape, crossed the vault boundary, rewrote continuity
  silently, leaked player-restricted facts, or presented proposals as
  qualified behavior.
- Audit the complete intended diff, including untracked files, from
  merge-base through the final worktree. Compare it to the pre-Polish scope
  inventory, not to a tasks-only assumption, and retain the file list and
  rationale for any scope adjustment.
- Run and retain evidence for scans of all intended-diff files and synthetic
  fixtures: (1) credentials/secrets/private keys/tokens; (2) real campaign
  content, personal paths, and production-vault identifiers; and (3) synthetic
  or placeholder test content that escaped the disposable-test boundary into
  production guidance or runtime files. Record the commands, scope, result,
  and disposition of any false positives; a secret or real-campaign finding
  blocks completion until removed and rechecked.
- Run `git --no-pager diff --check`, the complete Pester acceptance command,
  focused static inventory checks, and final status inspection. Record local
  synthetic, installed-client, and production evidence separately; passing
  synthetic tests never stand in for the other two classes.
- Confirm the SC-008 and SC-009 23/25 reviewer thresholds are recorded, or
  explicitly mark them unverified rather than treating synthetic tests as a
  pass. Confirm every aggregate/state example agrees with the closed
  contracts.

**Final gate result**: BLOCKING / NOT YET EVALUATED. It may pass only after
implementation and the evidence above are available; otherwise the feature is
not complete.

## Complexity Tracking

No constitution violations or exceptional complexity.
