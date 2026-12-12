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

## Aggregate deliverables

The exact `WorkflowRequest` envelope is the common contract. `deliverables`
contains exactly one recap write record, zero or more independently requested
`lore.evolution` records, zero or more independently requested
`knowledge.judgment` records, and zero or more independent player-delivery
records:

```json
{
  "deliverableId": "recap change identity",
  "kind": "session-record-change",
  "dependencies": [],
  "requiresCampaignWrite": true,
  "operation": "session.recap",
  "request": {}
}
```

The exact write `request` allowlist at prepare is:

```text
session
sources
targets
confirmedOutcomes
preparationDisposition
```

Payload rules:

| Field | Shape |
| --- | --- |
| `session` | Exact `{ identity, label }`, with explicit non-empty values. |
| `sources` | Ordered exact `{ identity, path, role }` records. |
| `targets` | Exactly one `{ identity: "session-record", path }`. |
| `confirmedOutcomes` | Ordered array of exact `{ outcomeId, summary, confirmation }` records. |
| `preparationDisposition` | Ordered array of exact `{ preparationItemId, status }`, status `used`, `unused`, or `superseded`. |

Each `confirmation` is the exact closed object:

```json
{
  "kind": "dm-confirmed",
  "sourceIdentity": "selected source or direct DM authority identity",
  "recordedBasis": "non-empty recorded DM confirmation or explicit basis"
}
```

`sourceIdentity` must identify a selected `sources` record. A direct DM
confirmation instead uses its explicit non-empty direct-DM authority identity
in `sourceIdentity` and records the DM's actual basis in `recordedBasis`; the
authority identity is not inferred from the actor, file location, or prior
approval. `kind` alone, absence, a summary, an inferred outcome, or a prior
preview is not confirmation.

Allowed source roles are `session-preparation`, `session-record`,
`adventure-plan`, and `outcome-reference`. `adventure-plan` sources are
read-only and can never be target paths in this operation. If a referenced
outcome's `sourceIdentity` is absent from `sources` and is not a direct DM
confirmation, the affected outcome is blocked.

`confirmedOutcomes` may not contain inferred causation, a future intent, or
placeholder text. `summary` must be factual, supplied by the DM, or directly
established in the explicitly selected authorized outcome source.

### Separate player-delivery request

An aggregate may additionally request independent read-only player-delivery
record:

```json
{
  "deliverableId": "player delivery identity",
  "kind": "handout | read-aloud",
  "dependencies": [],
  "requiresCampaignWrite": false,
  "operation": "player.delivery",
  "request": {
    "audience": "explicit player, character-set, group, or public boundary",
    "intendedBoundary": "explicit boundary identity",
    "sourceRefs": [],
    "knowledgeBasis": []
  }
}
```

Its `request` is closed. `sourceRefs` is an ordered non-empty array of exact
`{ identity, path }` records selected from the authorized recap inputs.
When the content depends on character knowledge, `knowledgeBasis` is an
ordered non-empty array of exact
`{ subjectId, contentIdentity, status }` records; `status` is `known`, `rumor`,
or `mistaken-belief`. Omit it when content does not depend on knowledge; never
infer or fabricate a basis. `audience` is a non-empty explicit player,
character-set, group, or public-boundary identity.

This is an independent read-only Feature 003 `player.delivery` operation. It
has no campaign targets, write preview, approval, or persistent write. A
`dependencies` entry identifies the recap write only when delivery is
intentionally contingent on that exact write. If it has no dependency, delivery
is independently bounded by the selected source and established knowledge data.
A blocked recap write does not automatically block that safe independent
delivery; a declared dependency does.

No player delivery is inherited from the recap, lore, or knowledge
deliverables. Each is explicit, has no preparation lifecycle or approval
evidence of its own, and remains outside their proposal/approval records.

## Preview and apply additions

Preview and apply carry the complete unchanged recap write payload and add:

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

At prepare, the recap write deliverable is `available` as a draft and adds:

```json
{
  "preparation": {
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
}
```

`actualPlayDraft` contains only `confirmedOutcomes`. `unusedPreparation`
retains the prepared item as preparation/unused, never as an event.
`ambiguities` identify missing or conflicting outcome identity without writing
an assumed result. Adventure plan paths are included in `contextInputs` and
listed as read-only for review.

The player-delivery result adds exactly:

```json
{
  "audience": "matching explicit audience identity",
  "intendedBoundary": "explicit boundary identity",
  "sourceRefs": [
    {
      "identity": "selected source identity",
      "path": "vault-relative/path.md",
      "version": "sha256:<lowercase hex>"
    }
  ],
  "knowledgeBasis": [
    {
      "subjectId": "explicit character or group identity",
      "contentIdentity": "explicit safe-content or judgment identity",
      "status": "known | rumor | mistaken-belief"
    }
  ],
  "safeContent": "complete player-safe string",
  "safetyVersion": "sha256:<lowercase hex>",
  "playerSafety": {
    "kind": "handout | read-aloud",
    "sourceBoundary": "explicit intendedBoundary identity",
    "checkedVersion": "matching safetyVersion",
    "passed": true
  }
}
```

The success form has the exact common `playerSafety` record with
`passed: true`. On a completed check that fails, the deliverable is `blocked`,
`safeContent` is `null`, and the exact failure `playerSafety` record has
`passed: false`; `safetyVersion` identifies and binds the failed complete
candidate, and no partial unsafe bytes are returned. If no complete candidate
exists for evaluation, `playerSafety` is omitted. This read-only result does
not become an approval substitute for the session record.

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
   operations, each with its own aggregate deliverable, preparation, preview,
   exact approval, and Feature 003 result. The player-delivery result remains
   another independent read-only deliverable.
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
  A player-delivery deliverable can likewise be `available` independently when
  its source and safety boundary are proven and it has no blocked dependency.
- **No automatic repair:** After conflict or ambiguity, do not rewrite the
  adventure plan, reconcile accounts, or start a fresh prepare unless the DM
  explicitly directs recovery.
