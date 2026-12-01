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
| Target identities | `character:<subjectId>` or `group:<groupId>` | `lore:<factId>`; optional additional explicitly named lore target |
| Approval | Always required. | Always required. |
| Session provenance | Not accepted or required; a session is not proof. | Exactly one explicit applicable session, or explicit `none`. |

Never substitute one operation for the other. A lore fact becoming known by a
character may require two separately previewed operations: one evolution and
one knowledge judgment. The combined command may orchestrate safe partial
delivery, but each operation remains independently bound and approved.

## Knowledge judgment request

Exact prepare allowlist:

```text
vaultRoot
callerPreflight
campaignGroup
operation
judgment
sources
targets
```

| Field | Shape and rules |
| --- | --- |
| `operation` | Exact `knowledge.judgment`. |
| `judgment` | Exact `{ kind: "dm-judgment", scope, subjects, exceptions, content, status, truthReference }`. |
| `scope` | One of `individual`, `subset`, or `group`; it is not inferred. |
| `subjects` | Ordered unique non-empty character/group IDs. `individual` has exactly one; `subset` has one or more; `group` identifies the explicit active group plus its intended members. |
| `exceptions` | Ordered unique subject IDs, each naming an explicit absent/uninformed character or group exception. Every exception must be named and belong to the judgment's established membership set. |
| `content` | Non-empty fact, rumor, or mistaken belief supplied/confirmed by the DM. |
| `status` | `known`, `rumor`, `mistaken-belief`, or `does-not-know`. |
| `truthReference` | `null`, or an exact `{ identity, path }` DM-facing reference. It is forbidden as a player-facing/revealing output. |
| `sources` | Ordered exact `{ identity, path, role }` records; allowed roles are `character-knowledge`, `group-knowledge`, and `dm-facing-truth`. |
| `targets` | One or more exact target records. A character ID may map only to `character:<subjectId>`; a group update may use `group:<groupId>`. |

The target set must exactly match the requested subjects and intended group
record. Unnamed members are not inferred. Natural-language exceptions are
resolved into an explicit ID set before preview; when membership is uncertain,
stop with `AMBIGUOUS_CONTEXT`.

No `sessionProvenance`, evidence-log, or session source is accepted or needed.
DM authority is the requested basis. A later DM decision may add, remove, or
change exceptions without fabricating an original session.

## Lore evolution request

Exact prepare allowlist:

```text
vaultRoot
callerPreflight
campaignGroup
operation
evolution
sources
targets
```

| Field | Shape and rules |
| --- | --- |
| `operation` | Exact `lore.evolution`. |
| `evolution` | Exact `{ factId, priorState, newState, provenance, basis }`. |
| `factId` | Stable explicitly established lore identity, not a guessed title. |
| `priorState` | Exact summary of preserved existing context, supported by selected sources. |
| `newState` | Non-empty established state, confirmed by `basis`; a future intent is invalid. |
| `provenance` | `{ kind: "session", sessionIdentity, sessionPath }` or `{ kind: "none", reason }`; both are exact objects and the field is required. |
| `basis` | Non-empty explicit DM confirmation/reason. Its source identity must be one of the selected sources or direct DM direction recorded in the request. |
| `sources` | Ordered exact `{ identity, path, role }`; roles are `existing-lore`, `session-record`, and `dm-facing-context`. |
| `targets` | One or more `{ identity: "lore:<factId>", path }` records explicitly mapped to the evolving fact. |

If a world change could apply to multiple sessions, the prepare result blocks
the evolution with `AMBIGUOUS_CONTEXT` and requires the DM to select one exact
session, or explicitly select `{ "kind": "none", "reason": ... }`. Candidate
sessions are not persisted into a lore target and no synthetic session is
created. A `none` value is accepted only because the DM explicitly established
that no session applies; absence or uncertainty never means none.

Adventure plans are neither allowed source role nor target identity unless a
separately identified lore fact is explicitly linked from them. A run plan is
not rewritten to reflect new state.

## Preview and apply additions

Both operations carry the unchanged prepare fields and add:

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
  ],
  "playerSafeView": null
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

Unknown fields are rejected. Apply additionally requires `previewId` and exact
`approvedPreviewId`; the always-approval operations never permit apply using a
page-local exception.

## Preparation results

Knowledge prepare returns:

```json
{
  "preparationId": "sha256:<hex>",
  "contextInputs": [],
  "subjects": [],
  "exceptions": [],
  "status": "known | rumor | mistaken-belief | does-not-know",
  "truthExposureBoundary": "dm-only | unavailable",
  "ambiguities": []
}
```

Lore prepare returns:

```json
{
  "preparationId": "sha256:<hex>",
  "contextInputs": [],
  "factId": "...",
  "preservedPriorContext": "...",
  "proposedNewState": "...",
  "provenance": {},
  "contradictions": [],
  "ambiguities": []
}
```

`contradictions` contains exact records
`{ accounts: [{ identity, path, version }], relation: "unresolved", message }`.
It does not select a preferred account or synthesize chronology.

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
2. Add the established new state with the explicit single-session provenance
   when applicable. Put event details in the session record and use the lore
   entry as evolution, not as a duplicate recap.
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
  `not attempted`, and do not roll back earlier writes. `remainingWork`
  requires fresh DM-directed preparation and approval.
- **Partial request:** A recap draft or one independently approved operation
  may be returned/applied while a separate knowledge or evolution operation is
  blocked. `workflowResult` identifies the safe item as available/applied and
  the blocked item as blocked; it must not imply that the blocked continuity
  change occurred.

