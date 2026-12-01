# Session Recap Workflow Contract

**Status: Planning contract; not an implemented runtime capability.**

This contract refines
[session-workflow-common-contract.md](session-workflow-common-contract.md) for
the `session-recap` skill. Its source of authority is confirmed actual play,
not preparation.

## Operation registration

| Property | Fixed value |
| --- | --- |
| Operation ID | `session.recap` |
| Modes | `preview`, `apply` internally; public entry point additionally provides read-only `prepare` |
| Fact changing | `true` |
| Change kind | `create` or `edit` of actual-play session content |
| Required campaign/group | `true` |
| Target identity | Exactly one `session-record` target |
| Approval | Always required, including a newly created single-note recap |

Request data cannot classify a recap as page-local-safe. Preview and later
explicit DM approval are required even when the confirmed outcomes were
supplied directly by the DM.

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
confirmedOutcomes
preparationDisposition
```

Rules for additions:

| Field | Shape |
| --- | --- |
| `operation` | Exact `session.recap`. |
| `session` | Exact `{ identity, label }`, with explicit non-empty values. |
| `sources` | Ordered exact `{ identity, path, role }` records. |
| `targets` | Exactly one `{ identity: "session-record", path }`. |
| `confirmedOutcomes` | Ordered array of exact `{ outcomeId, summary, confirmation: "dm-confirmed", sourceIdentity }`. |
| `preparationDisposition` | Ordered array of exact `{ preparationItemId, status }`, status `used`, `unused`, or `superseded`. |

Allowed source roles are `session-preparation`, `session-record`,
`adventure-plan`, and `outcome-reference`. `adventure-plan` sources are
read-only and can never be target paths in this operation. If a referenced
outcome's `sourceIdentity` is absent from `sources` and is not a direct DM
confirmation, the affected outcome is blocked.

`confirmedOutcomes` may not contain inferred causation, a future intent, or
placeholder text. `summary` must be factual, supplied by the DM, or directly
established in the explicitly selected authorized outcome source.

## Preview and apply additions

Preview and apply carry the complete unchanged prepare fields and add:

| Field | Shape |
| --- | --- |
| `preparationId` | Exact prepare identifier. |
| `proposedContent` | Exact `{ title, actualPlay, preparationClassifications, unusedPreparation, supersededPreparation, divergences }` object. |

`actualPlay` is the ordered confirmed-outcome content, each entry containing
`outcomeId` and non-empty text. `preparationClassifications` contains exact
`{ preparationItemId, status, outcomeIds }` records; `status` is `used`,
`unused`, or `superseded`. A `used` record requires one or more `outcomeIds`;
`unused` and `superseded` records require an empty array. `unusedPreparation`
and `supersededPreparation` contain the corresponding exact
`{ preparationItemId, text, status }` records. `divergences` is an array of exact
`{ preparationItemId, outcomeIds, explanation }` records. An explanation may
be omitted only when no explanation is needed to record confirmed divergence;
it can never invent a causal reason.

Apply also includes `previewId` and `approvedPreviewId`. `declinedReviewId`
may replace approval only as a withdrawal. Missing or mismatched approval is
`CONFIRMATION_REQUIRED`.

## Prepare result and preview

Prepare returns:

```json
{
  "preparationId": "sha256:<hex>",
  "contextInputs": [],
  "session": {
    "identity": "...",
    "label": "..."
  },
  "actualPlayDraft": [],
  "unusedPreparation": [],
  "divergences": [],
  "ambiguities": [],
  "readOnlyAdventurePaths": []
}
```

`actualPlayDraft` contains only `confirmedOutcomes`. `unusedPreparation`
retains the prepared item as preparation/unused, never as an event.
`ambiguities` identify missing or conflicting outcome identity without writing
an assumed result. Adventure plan paths are included in `contextInputs` and
listed as read-only for review.

The preview proposal includes the complete exact replacement/create content
and enough source/reason detail for the DM to identify:

- which target is changed;
- which confirmed outcomes become actual play;
- which prepared items remain unused, used, or superseded;
- which adventure plans remain unchanged; and
- all uncertainty or contradiction affecting the recap.

## Recap and preservation rules

1. Only `dm-confirmed` outcomes enter actual play. A used preparation item does
   not prove the event, its details, or its consequences occurred.
2. Unused/superseded preparation remains visibly separate under that status.
   It may stay in the same note only inside an explicitly labeled preparation
   section.
3. The workflow never modifies an `adventure-plan` source to match outcomes.
   Divergence is recorded in the session record and/or a separate evolution
   operation.
4. Missing, conflicting, or ambiguous outcomes are left unwritten. Mark the
   affected deliverable blocked with `AMBIGUOUS_CONTEXT`; do not infer a result
   from sequence, adventure text, character state, or presumed play.
5. A recap does not itself make character/group knowledge or world facts change.
   Such consequences must be separate `knowledge.judgment` or `lore.evolution`
   operations, each with its own preview/approval.
6. If preparation is not found or cannot be conclusively mapped, confirmed
   outcomes may still yield a partial recap draft. The missing preparation
   disposition is identified as blocked instead of invented.
7. If the session target is already a preparation note, the exact proposed
   replacement preserves unrelated bytes and clearly separates preparation
   from actual play using the final reviewed convention.

## Success, block, conflict, and partial completion

- **Success:** Exactly one session record is applied under an approved exact
  preview. Every requested actual-play outcome is classified; unused
  preparation is not represented as history.
- **Block:** Missing DM confirmation, session ambiguity, contradictory outcome,
  missing target boundary, failed preflight, or insufficient context leaves the
  target unchanged with `AMBIGUOUS_CONTEXT` or the applicable shared code.
- **Conflict:** Stale recap/plan/preparation state, changed target bytes, or a
  changed proposed replacement returns `TARGET_CONFLICT` and writes nothing.
  Changed proposal identity or approval scope returns `CONFIRMATION_REQUIRED`.
- **Partial delivery:** The workflow may return a safe recap draft while a
  downstream lore/knowledge operation is blocked or awaiting its own approval.
  The draft is `available` and the blocked campaign change `blocked`; the
  aggregate is `partially completed`, and no blocked write occurs.
- **No automatic repair:** After conflict or ambiguity, do not rewrite the
  adventure plan, reconcile accounts, or start a fresh prepare unless the DM
  explicitly directs recovery.

