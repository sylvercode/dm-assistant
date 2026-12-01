# Implementation Plan: End-to-End Session and Lore Workflows

**Branch**: `sylvercode-deliver-session-lore-workflows` | **Date**: 2026-11-30 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from
`specs/007-session-lore-workflows/spec.md`

## Summary

Deliver three portable, vault-facing skills for `session-preparation`,
`session-recap`, and `knowledge-lore-evolution`. Keep the stages distinct:
preparation produces tentative material without history or knowledge changes;
recap records confirmed actual play; knowledge/lore evolution applies explicit
DM judgments or established world changes, including outside-session events.
Each workflow activates `vault-orientation`, consumes the canonical shared
reference, and uses the established prepare/preview/apply operation pattern
when script-backed reads or writes are needed. Reuse the PowerShell runtime for
exact-vault caller confirmation, path containment, freshness, approval binding,
atomic writes, and structured failure results. Update the plugin inventory and
acceptance suite, plus directly related architecture and user documentation.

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
Add focused workflow fixtures for preparation/recap separation, lore evolution,
knowledge judgments, contradictions, player safety, stale inputs, path escape,
approval binding, multi-target partial completion, and dependency failure. Run
`pwsh -NoProfile -File tests\powershell\Invoke-Tests.ps1`. Keep installed-client
scenarios in `quickstart.md`; local tests do not prove production authorization
or installed-client support.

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
previews. Any actual-play, established-lore, knowledge, multi-note, destructive,
or continuity-changing proposal requires preview and later explicit DM
approval. A clear page-local preparation edit remains approval-free.

**Scale/Scope**: One campaign and one active group per vault. One request can
produce multiple labeled deliverables, but blocked changes remain unapplied
while safe unblocked drafts may be returned. Multiple-campaign routing,
fresh-campaign cleanup, automatic contradiction resolution, vault migration,
dynamic template execution, and bulk reorganization are out of scope.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Gate | Plan alignment |
|---|---|---|
| I. Preserve the Plugin Architecture | PASS | Add immediate-child portable skills; reuse shared runtime; add no manifest component paths, agents, hooks, or placeholder MCP servers. |
| II. Keep the Campaign Vault Separate | PASS | Resolve campaign content only inside the explicitly established and authorized vault; plugin resources remain plugin-owned. |
| III. Preserve Campaign Continuity and User Control | PASS | Preserve existing notes and adventure plans; bind approvals to exact previews; keep contradictions unresolved until DM direction. |
| IV. Respect Character Knowledge and Player Safety | PASS | Separate preparation, actual play, DM judgments, lore evolution, and final player-facing safety checks. |
| V. Distinguish Proposals from Implemented Behavior | PASS | Plan, fixtures, and reports distinguish local synthetic evidence from unverified installed-client and platform qualification. |

**Gate result**: PASS. Planning may proceed; this does not authorize campaign
vault writes or claim production qualification.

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
│   └── session-workflow-common-contract.md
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
    ├── SessionPreparation.Tests.ps1
    ├── SessionRecap.Tests.ps1
    └── KnowledgeLoreEvolution.Tests.ps1

README.md
docs/architecture.md
```

**Structure Decision**: Add three immediate-child skills matching the
repository's candidate workflow boundaries. Each owns its instructions and a
shipped prepare/preview/apply entry point, while reusable operation mechanics
stay in the existing vault-orientation runtime directory. No agent, hook, MCP
registration, or plugin manifest field is added. Runtime operation names are
fixed in the contracts and registered in the shared operation registry.

## Constitution Check (Post-Design)

| Principle | Result | Design evidence |
|---|---|---|
| I. Preserve the Plugin Architecture | PASS | Three portable immediate-child skills, no component-path manifest additions, no placeholder integrations. |
| II. Keep the Campaign Vault Separate | PASS | Inputs and writes are vault-relative or normalized in-vault paths with final containment checks; plugin resources remain under their owning skills. |
| III. Preserve Campaign Continuity and User Control | PASS | Operations distinguish preparation from facts, stop on conflicts, preserve adventure plans, and bind exact preview approval. |
| IV. Respect Character Knowledge and Player Safety | PASS | Explicit knowledge audiences, exceptions, evolution state, provenance rules, and delivery-time player-safety filtering are first-class contract data. |
| V. Distinguish Proposals from Implemented Behavior | PASS | Artifacts separate operation contracts, synthetic acceptance coverage, and optional installed-client qualification. |

**Post-design gate result**: PASS. No constitution violation needs a complexity
justification.

## Complexity Tracking

No constitution violations or exceptional complexity.
