# Session Preparation Workflow Contract

**Status: Planning contract; not an implemented runtime capability.**

This contract refines
[session-workflow-common-contract.md](session-workflow-common-contract.md) for
the `session-preparation` skill. It produces tentative material only.

## Operation registration

| Property | Fixed value |
| --- | --- |
| Operation ID | `session.prepare` |
| Modes | `preview`, `apply` internally; public entry point additionally provides read-only `prepare` |
| Fact changing | `false` |
| Change kind | `create` or `edit`, limited to one explicitly supplied preparation target when page-local-safe |
| Required campaign/group | `true` |
| Target identities | Exactly `preparation-note` when a target is supplied |
| Approval | Not required for one clearly requested preparation-only single-note edit/create. Required by shared runtime rules for multi-target or broader change. |

The script must not use this operation for a target outside the preparation
boundary or for content that records what happened, changes knowledge, or
establishes/challenges world facts. Such a request is `INVALID_REQUEST` (or a
separate workflow must be selected) even if arbitrary Markdown resembles
preparation.

## Prepare request

Exact top-level allowlist:

```text
vaultRoot
callerPreflight
campaignGroup
operation
session
sources
targets
audience
```

Additional record rules:

| Field | Shape |
| --- | --- |
| `operation` | Exact string `session.prepare`. |
| `session` | Exact `{ identity, label }`; both non-empty strings. `identity` is explicit and stable for this request, not a guessed filename/date. |
| `sources` | Ordered array of exact source records `{ identity, path, role }`. |
| `targets` | `[]` for draft-only work, or one exact `{ identity: "preparation-note", path }`. |
| `audience` | Exact enum `dm` or `player-facing`; default cannot make an unspecified audience player-facing. |

The only source roles are `adventure`, `lore`, `rule`, `group-knowledge`,
`character-knowledge`, `existing-preparation`, and `session-record`. Each role
must be established from explicit DM input, designated guidance/profile, or an
unambiguous direct relationship. A same-folder note does not acquire a role.
Character knowledge remains attributable to that character; group exceptions
remain explicit.

For `audience: "player-facing"`, prepare may produce only a bounded handout or
read-aloud draft identified in the proposal. The final delivery rules in the
common contract still apply; preparing a draft does not prove it is safe.

## Preview and apply additions

Preview and apply use the unchanged prepare fields and additionally require:

| Field | Shape |
| --- | --- |
| `preparationId` | Identifier returned by prepare. |
| `proposedContent` | Exact `{ title, status: "tentative", sections, characterKnowledge, playerBoundary }` object. |

`sections` is an ordered array of exact
`{ heading, role, text }` records. `role` is one of `context`, `possible-event`,
`reminder`, `possible-discovery`, or `unused-preparation`. Each `text` is
non-empty. `characterKnowledge` is an array of exact
`{ subjectId, knownFacts, exceptions }`; string arrays may be empty.
`playerBoundary` is `null` for DM-only content, or exact
`{ kind: "handout" | "read-aloud", boundaryIdentity }`.

Apply additionally follows the common `previewId` and approval fields. No
preparation operation accepts `approvedPreviewId` at prepare or preview.

## Preparation result

On a successful prepare, `workflowResult.preparation` is:

```json
{
  "preparationId": "sha256:<hex>",
  "contextInputs": [],
  "session": {
    "identity": "...",
    "label": "..."
  },
  "sourceSummary": [],
  "uncertainty": [],
  "suggestedDraft": {
    "status": "tentative",
    "sections": []
  }
}
```

`sourceSummary` has exact records `{ identity, path, role, version }`; versions
must match `contextInputs`. `suggestedDraft` uses the proposed-content section
shape and visibly labels the entire result tentative/preparation. A read-only
prepare may return a usable draft even when the DM does not request a write.

Preview's complete `proposal.proposedContent` is the final candidate for the
specified target and includes the title, tentative label, sections, character
scopes, and player boundary. Preview must not include unreviewed replacements
or note text beyond what is necessary to understand the change.

## Behavioral rules

1. Preparation may describe possibilities and reminders but must not state that
   a possible event occurred, a character learned it, or the world changed.
2. A possible event is never promoted to actual play merely because it appears
   in a preparation note or shares an encounter/adventure source.
3. Preparation cannot create or modify session recaps, lore evolutions,
   character knowledge, group knowledge, or adventure plans. Such target
   identities are rejected.
4. Suggestions use only the selected character's established knowledge and
   preserve group exceptions. Absence does not imply later knowledge.
5. Existing run plans are sources, not write targets. The proposal never
   silently edits, synchronizes, reorders, or marks adventure content as used.
6. A missing conventional folder is not created or inferred. A source in a
   root or non-standard location is valid when its role is established.
7. If session identity, source relevance, character knowledge, exception scope,
   or a player-facing boundary is uncertain, block the affected deliverable
   with `AMBIGUOUS_CONTEXT`. Do not fill gaps or synthesize facts.

## Success, block, and conflict

- **Success:** A tentative draft and/or the explicit preparation-note target is
  available/applied. `changedTargets` never contains another note role.
- **No change:** If the exact tentative state is already present, return
  `complete` / `NO_CHANGES` and an `available` deliverable.
- **Blocked:** Missing preflight, ambiguous source role, unknown audience, a
  target outside the authorized vault, or fact-creating content returns no
  changed target.
- **Conflict:** A stale source, changed target, changed draft, or changed
  `preparationId` returns `TARGET_CONFLICT`; no write occurs and recovery
  restarts at prepare.
- **Partial request:** If a safe DM-only draft is available but a separate
  player-facing boundary is unresolved, return that draft, set the workflow
  aggregate to `partially completed`, and leave the unsafe deliverable
  blocked/unwritten.

