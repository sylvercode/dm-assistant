# Knowledge and Lore Evolution Workflow Contract

**Status: Planning contract; not an implemented runtime capability.**

This contract refines
[session-workflow-common-contract.md](session-workflow-common-contract.md) for
the `knowledge-lore-evolution` skill. It keeps explicit knowledge judgments
separate from established lore evolution.

## Fixed operations

| Property | `knowledge.judgment` | `lore.evolution` |
| --- | --- | --- |
| Purpose | Apply an explicit DM decision about who knows a fact and applicable exceptions. | Record an established world-state change while preserving prior context. |
| Fact changing | `true` | `true` |
| Required campaign/group | `true` | `true` |
| Target identities | `character:<subjectId>` or `group:<groupId>` | Exactly one `lore:<factId>` target |
| Approval | Always required. | Always required. |
| Session provenance | Not accepted or required; a session is not proof. | Exactly one explicit applicable session, or explicit `none`. |

Never substitute one operation for the other. A lore fact becoming known by a
character may require two separately previewed operations: one evolution and
one knowledge judgment. The combined command may orchestrate safe partial
delivery, but each operation is a different aggregate deliverable and an
independent Feature 003 operation with independent inputs, preparation,
preview, approval, and result. Declared `dependencies` may order them but never
transfer approval, provenance, or completion state.

## Knowledge judgment request

The exact `WorkflowRequest` envelope is the common contract. A knowledge
deliverable has:

```json
{
  "deliverableId": "knowledge judgment identity",
  "kind": "knowledge-judgment",
  "dependencies": [],
  "requiresCampaignWrite": true,
  "operation": "knowledge.judgment",
  "request": {}
}
```

Its exact prepare `request` allowlist is:

```text
judgment
sources
targets
```

| Field | Shape and rules |
| --- | --- |
| `judgment` | Exact `{ kind: "dm-judgment", scope, subjects, exceptions, content, status, truthReference }`. |
| `scope` | One of `individual`, `subset`, or `group`; it is not inferred. |
| `subjects` | Ordered unique non-empty character/group IDs. `individual` has exactly one; `subset` has one or more; `group` identifies the explicit active group plus its intended members. |
| `exceptions` | Ordered array of unique exact exception records. Every exception must be named and belong to the judgment's established membership set. |
| `content` | Non-empty fact, rumor, or mistaken belief supplied/confirmed by the DM. |
| `status` | `known`, `rumor`, `mistaken-belief`, or `does-not-know`. |
| `truthReference` | `null`, or an exact `{ identity, path }` DM-facing reference. It is forbidden as a player-facing/revealing output. |
| `sources` | Ordered exact `{ identity, path, role }` records; allowed roles are `character-knowledge`, `group-knowledge`, and `dm-facing-truth`. |
| `targets` | One or more exact target records. A character ID may map only to `character:<subjectId>`; a group update may use `group:<groupId>`. |

Each exception is closed and has the exact shape:

```json
{
  "scope": "character:<subjectId> | group:<groupId>",
  "kind": "excluded | uninformed | different-status",
  "replacementStatus": "known | rumor | mistaken-belief | does-not-know | null"
}
```

`scope` is the exact character or group target identity for the exception.
`replacementStatus` is null for `excluded` and `uninformed`; it is one of the
four knowledge statuses for `different-status`. The record is unique by
`scope`. No separate subject ID, short string form, inferred replacement,
reason field, or truth reference is accepted.

The target set must exactly match the requested subjects and intended group
record. Unnamed members are not inferred. Natural-language exceptions are
resolved into an explicit ID set before preview; when membership is uncertain,
stop with `AMBIGUOUS_CONTEXT`.

No `sessionProvenance`, `provenance`, `evidenceLog`, session source, or
knowledge-derived session link is accepted anywhere in this operation's
request, proposed content, or result. DM authority is the requested basis. A
later DM decision may add, remove, or change exceptions without fabricating an
original session. The word `provenance` in the separate player-delivery
knowledge basis is not permitted either; provenance remains forbidden rather
than merely optional.

## Lore evolution request

A lore deliverable has:

```json
{
  "deliverableId": "lore evolution identity",
  "kind": "lore-evolution",
  "dependencies": [],
  "requiresCampaignWrite": true,
  "operation": "lore.evolution",
  "request": {}
}
```

Its exact prepare `request` allowlist is:

```text
evolution
sources
targets
```

| Field | Shape and rules |
| --- | --- |
| `evolution` | Exact `{ factId, priorState, newState, provenance, basis }`. |
| `factId` | Stable explicitly established lore identity, not a guessed title. |
| `priorState` | Exact summary of preserved existing context, supported by selected sources. |
| `newState` | Non-empty established state, confirmed by `basis`; a future intent is invalid. |
| `provenance` | `{ kind: "session", sessionIdentity, sessionPath, sourceScope, selectionBasis }` or `{ kind: "none", reason }`; both are exact objects and the field is required. `sourceScope` identifies the actual-play event or outcome establishing the change, and `selectionBasis` explains the explicit relationship that makes this session applicable. |
| `basis` | Exact DM confirmation record `{ kind: "dm-confirmed", sourceIdentity, recordedBasis }`. |
| `sources` | Ordered exact `{ identity, path, role }`; roles are `existing-lore`, `session-record`, and `dm-facing-context`. |
| `targets` | Exactly one `{ identity: "lore:<factId>", path }` record explicitly mapped to the evolving fact. |

For `basis`, `sourceIdentity` is a selected source identity or an explicit
non-empty direct-DM authority identity; it is never inferred. `recordedBasis`
is the non-empty recorded DM confirmation or reason. `kind` alone, an
unrecorded assertion, a source path without recorded reasoning, or an inferred
new state is invalid.

If a world change could apply to multiple sessions, the prepare result blocks
the evolution with `AMBIGUOUS_CONTEXT` and requires the DM to select one exact
session, or explicitly select `{ "kind": "none", "reason": ... }`. Candidate
sessions are not persisted into a lore target and no synthetic session is
created. A `none` value is accepted only because the DM explicitly established
that no session applies; absence or uncertainty never means none.

No second lore target is permitted to carry a related fact, alias, prior
context, or copied content. A related fact requires a separate
`lore.evolution` deliverable with its own single target, preparation, preview,
and approval.

Adventure plans are neither allowed source role nor target identity unless a
separately identified lore fact is explicitly linked from them. A run plan is
not rewritten to reflect new state.

## Separate player-delivery request

The knowledge/lore aggregate may additionally contain one or more explicit
independent read-only player-delivery records:

```json
{
  "deliverableId": "player delivery identity",
  "kind": "handout | read-aloud",
  "dependencies": [],
  "requiresCampaignWrite": false,
  "operation": "player.delivery",
  "request": {
    "audience": "explicit player, character-set, group, or public boundary",
    "intendedBoundary": "explicit source/passage boundary identity",
    "sourceRefs": [],
    "knowledgeBasis": []
  }
}
```

The request is closed. `sourceRefs` is an ordered non-empty array of exact
`{ identity, path }` records. When the content depends on character knowledge,
`knowledgeBasis` is an ordered non-empty array of
exact `{ subjectId, contentIdentity, status }` records, where `status` is
`known`, `rumor`, or `mistaken-belief`. Omit it when there is no knowledge
dependency; do not fill it with a lore/session provenance inference.
`audience` is a non-empty explicit player, character-set, group, or
public-boundary identity.

This is an independent read-only Feature 003 `player.delivery` operation. It
has no campaign targets, write preview, approval, session provenance, evidence
log, or persistent write. `dependencies` names only explicitly required
campaign deliverables. An independent safe delivery may be available while a
knowledge or lore write is blocked; if it declares such a dependency, its state
is `blocked` until that exact operation completes.

No delivery is inherited from either write or from a dependency. It has no
preparation lifecycle, campaign target, `preparationId`, proposed content,
write preview, approval evidence, or withdrawal transition.

## Preview and apply additions

Each write deliverable carries its unchanged operation payload and adds:

| Field | Shape |
| --- | --- |
| `preparationId` | Exact identifier returned by prepare. |
| `proposedContent` | Operation-specific exact proposal below. |

For `knowledge.judgment`:

```json
{
  "kind": "knowledge-judgment",
  "judgment": {},
  "targetUpdates": [
    {
      "targetIdentity": "character:<subjectId>",
      "content": "complete proposed contribution",
      "includedExceptionIds": []
    }
  ]
}
```

For `lore.evolution`:

```json
{
  "kind": "lore-evolution",
  "factId": "...",
  "preservedPriorContext": "text retained in proposal",
  "newState": "...",
  "provenance": {},
  "targetUpdates": [
    {
      "targetIdentity": "lore:<factId>",
      "content": "complete proposed contribution"
    }
  ]
}
```

The lore `targetUpdates` array has exactly one record and its target identity
must exactly match the one request target. No unknown fields or additional
lore target updates are accepted.

Unknown fields are rejected. Apply for each operation additionally requires that deliverable's own
`previewId` and exact `approvedPreviewId`; the always-approval operations
never permit apply using a page-local exception. One approval never authorizes
the other deliverable or the player-delivery result.

## Preparation results

The knowledge deliverable adds:

```json
{
  "preparation": {
    "preparationId": "sha256:<hex>",
    "contextInputs": [],
    "subjects": [],
    "exceptions": [],
    "status": "known | rumor | mistaken-belief | does-not-know",
    "truthExposureBoundary": "dm-only | unavailable",
    "ambiguities": []
  }
}
```

The lore deliverable adds:

```json
{
  "preparation": {
    "preparationId": "sha256:<hex>",
    "contextInputs": [],
    "factId": "...",
    "preservedPriorContext": "...",
    "proposedNewState": "...",
    "provenance": {},
    "contradictions": [],
    "ambiguities": []
  }
}
```

`contradictions` contains exact records
`{ accounts: [{ identity, path, version }], relation: "unresolved", message }`.
It does not select a preferred account or synthesize chronology.

The successful player-delivery result adds:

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

On success, `playerSafety` is the exact passing common record and has
`passed: true`. If a complete candidate fails its check, status is `blocked`,
`safeContent` is `null`, and the exact failure `playerSafety` record has
`passed: false`; `safetyVersion` binds the failed complete candidate and no
unsafe fragment is delivered. If no candidate was evaluable, the member is
omitted. A
`truthReference`, hidden truth, revealing link, or DM-only metadata cannot be
copied through `safeContent` or `knowledgeBasis`. The player-delivery result
does not create or record a knowledge judgment.

## Knowledge safety and exceptions

1. `known`, `rumor`, and `mistaken-belief` remain distinct. Existence of a rumor
   or mistake does not expose the underlying truth.
2. A `truthReference` is used only in DM-facing material. A player-facing view
   may include the known rumor/mistaken belief, but not the truth, revealing
   link, embed, or metadata.
3. A group update and every exception must be represented consistently in the
   group and character proposals. The operation blocks if the intended target
   notes and declared exception IDs cannot be matched unambiguously.
4. Group knowledge does not apply to a named exception. Unnamed absence is not
   an exception and cannot authorize withholding or granting knowledge.
5. A new DM judgment can change an exception without evidence or a session
   reference. It remains a continuity-changing approved proposal.
6. If identities for multiple people/characters overlap, each target maps to
   the explicit character ID. Real-person identity is not an operation subject.

## Evolution, contradictions, and provenance

1. Preserve prior lore in the proposed replacement; do not overwrite or
   compress it into only the new state.
2. Add the established new state with the explicit single-session provenance,
   including the actual-play `sourceScope` and the `selectionBasis` for choosing
   that session, when applicable. Put event details in the session record and
   use the lore entry as evolution, not as a duplicate recap.
3. Use explicit `none` provenance only for a confirmed non-session evolution.
   Never fabricate, infer, or leave a placeholder for a session link.
4. A future intent is tentative preparation, not evolution. A relevantly
   incomplete transition remains blocked.
5. Detect contradictions by comparing the explicitly selected relevant
   accounts. Report and leave every account unchanged. Do not choose by date,
   wording, popularity, folder, or chronology inference.
6. If the DM later explicitly decides accepted reality, that decision must be a
   new operation with a new basis, prepare, preview, and approval. The old
   contradiction proposal cannot be reused.
7. A request that says multiple sessions "might" apply has no valid provenance
   object. It remains blocked until the DM selects one or explicitly confirms
   none.

## Success, conflict, and partial completion

- **Success:** The exact approved character/group and/or lore targets change in
  deterministic order. Knowledge results contain only named subjects/exceptions;
  evolution retains prior context and the explicit provenance decision.
- **Blocked:** Ambiguous provenance, unknown membership/exception, unresolved
  contradiction, future intent, failed preflight, unproven player safety, or an
  in-vault target mapping failure makes the affected operation `not completed`.
- **Conflict:** Any changed source or target, candidate session, DM judgment,
  exception set, content, runtime, or provenance selection returns
  `TARGET_CONFLICT` or `CONFIRMATION_REQUIRED` and leaves the current target
  unchanged. An already completed earlier multi-target target remains applied
  and is reported.
- **Multi-target stop:** On the first target failure, stop, mark later targets
  with runtime state `remaining`, and do not roll back earlier writes. `remainingWork`
  requires fresh DM-directed preparation and approval.
- **Partial request:** A recap draft or one independently approved operation
  may be returned/applied while a separate knowledge or evolution operation is
  blocked. `workflowResult` identifies the safe item as available/applied and
  the blocked item as blocked; it must not imply that the blocked continuity
  change occurred. The aggregate may also return an independently safe
  player-delivery result, subject only to its exact declared dependencies and
  common delivery-time safety check.
