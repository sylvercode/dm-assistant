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
| Change kind | Draft-only `prepare` with zero targets, or exactly one `preparation-note` `create` or `edit` at `preview`/`apply` |
| Required campaign/group | `true` |
| Target identities | Exactly `preparation-note` when a target is supplied |
| Approval | Omitted only when the complete single-target approval exception below is true; otherwise required. Every write still requires preview. |

The script must not use this operation for a target outside the preparation
boundary or for content that records what happened, changes knowledge, or
establishes/challenges world facts. Such a request is `INVALID_REQUEST` (or a
separate workflow must be selected) even if arbitrary Markdown resembles
preparation.

## Aggregate deliverables

The exact `WorkflowRequest` envelope is the common contract. This workflow
contains exactly one `session.prepare` deliverable and zero or more independent
`player.delivery` deliverables. Its draft-only preparation record is:

```json
{
  "deliverableId": "unique preparation identity",
  "kind": "preparation",
  "dependencies": [],
  "requiresCampaignWrite": false,
  "operation": "session.prepare",
  "request": {}
}
```

Every player delivery is a separately authored `player.delivery` request. It
has no `session.prepare` preparation lifecycle, is not inherited from
preparation, and cannot carry `preparationId`, proposed content, a campaign
target, a write preview, approval evidence, or withdrawal fields. Preparing
player-facing draft text is not delivery: a draft becomes a delivery result
only through that independent operation's requested-stage safety evaluation.

`requiresCampaignWrite` is `false` only when `targets` is `[]`; it is `true`
when the aggregate contains the one explicit preparation-note write intent,
including at its read-only `prepare` and `preview` stages. Although a
draft-only request has no target, `operation` remains `session.prepare`
because its draft preparation and input validation are bound by that operation.

The exact `request` allowlist at prepare is:

```text
session
sources
targets
audience
```

Payload record rules:

| Field | Shape |
| --- | --- |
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

Preview and apply use the unchanged prepare payload and additionally require:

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
There is no zero-target preview or apply and no multi-target preparation
operation. If one draft-only prepare request later becomes a write request,
restart prepare with the one explicit target. More than one target is
`INVALID_REQUEST`; split it into independently requested workflows rather
than combining target identities or sharing approval.

### Exact preview and approval predicate

Preview is mandatory before every `preparation-note` create or edit. At apply,
`approvedPreviewId` may be omitted if and only if all of these conditions are
true:

1. `targets` contains exactly one `{ identity: "preparation-note", path }`;
2. the change is an explicitly requested `create` or `edit`, not deletion,
   reorganization, conversion, synchronization, or a parent/directory change;
3. the complete proposed effect is clear and known to remain preparation only;
   it records no confirmed outcome, session history, character/group knowledge,
   lore truth, adventure-plan change, or other continuity effect; and
4. the target boundary, existing state, replacement, and source role are
   unambiguous under the exact preview.

All four conditions are conjunctive. If target count is zero or greater than
one, the effect is uncertain or broader, the target is not an exact
preparation-note, or any condition may be affected by context, omission of
approval is invalid and `CONFIRMATION_REQUIRED` applies. Broader or uncertain
fact-changing work must be submitted to the separately registered recap,
knowledge, or lore operation and receive its own preview and approval; it
cannot be made approval-free by calling it preparation.

For this predicate, page-local means the complete change stays in the one
explicitly requested preparation note at an existing authorized location and
preserves existing confirmed history, lore, knowledge, user edits, and run
adventure plans. Only tentative content may change: adding a possible event or
tentative reminder can qualify; establishing an outcome, changing knowledge,
reinterpreting prior events, or converting the note to a recap cannot.
Single-file scope alone proves nothing. See the common contract's
[Constitution III applicability](session-workflow-common-contract.md#constitution-iii-applicability)
for the complete operation mapping and the distinction from out-of-scope
generic page maintenance.

## Preparation result

On a successful prepare, the one deliverable adds:

```json
{
  "status": "available",
  "message": "...",
  "preparation": {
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
  `complete` / `NO_CHANGES` and an `unchanged` deliverable for the reviewed
  write target. A separate read-only draft remains `available`; no-op
  persistence is not reported as applied.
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
