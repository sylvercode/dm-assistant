# Session Workflow Common Contract

**Status: Planning contract; not an implemented runtime capability.**

This contract is the shared public interface for the `session-preparation`,
`session-recap`, and `knowledge-lore-evolution` skills. The three workflow
contracts refine it. Feature 003 owns the internal request/result mechanics;
Features 001, 002, and 004 own shared guidance, profile, and Resolver behavior.

## Command and stage boundary

Each skill owns one shipped entry point:

- `Invoke-DmSessionPreparation.ps1`
- `Invoke-DmSessionRecap.ps1`
- `Invoke-DmKnowledgeLoreEvolution.ps1`

An invocation selects exactly one transport-level action:

```text
-Action prepare | preview | apply
```

The action is an entry-point parameter, not a caller-supplied runtime field.
Each command reads one UTF-8 `WorkflowRequest` from standard input, validates
its exact public allowlist, and constructs zero or more independent Feature 003
runtime operations. The aggregate request is orchestration data, not a Feature
003 operation: every campaign write remains its own operation, with its own
prepare, preview, exact approval, and result. A read-only player deliverable
uses the separate `player.delivery` Feature 003 operation, which has no
campaign target or write approval.

`SessionWorkflow` in the shared foundation is the single owner of aggregate
validation, dependency scheduling, lifecycle transitions, approval policy,
result mapping, and partial/terminal aggregation. Skill entry points refine
operation-specific payloads but do not implement separate aggregate engines or
create implied deliverables.

The fixed semantic operation IDs are:

| Operation ID | Registration |
| --- | --- |
| `session.prepare` | Preparation-only; cannot create history, knowledge, or world facts. |
| `session.recap` | Actual-play and continuity-changing; always approval-required. |
| `knowledge.judgment` | Knowledge/exception-changing; always approval-required. |
| `lore.evolution` | Established-lore and continuity-changing; always approval-required. |
| `player.delivery` | Read-only `handout` or `read-aloud` safety and delivery; no campaign target or write approval. |

An operation ID is case-sensitive. Request data cannot downgrade a registered
classification. Unknown operations, stages, fields, target identities, or
argument members are `INVALID_REQUEST`.

## Exact aggregate public request

Every prepare, preview, and apply command accepts exactly this
`WorkflowRequest`:

```json
{
  "workflowRequestId": "non-empty stable request identity",
  "vaultRoot": "/absolute/vault/path",
  "callerPreflight": {
    "vaultRoot": "/same/absolute/vault/path",
    "dependenciesReady": true,
    "vaultAuthorized": true
  },
  "campaignGroup": {
    "campaign": "explicit campaign identity",
    "group": "explicit group identity"
  },
  "deliverables": []
}
```

The object and every nested record are closed: unknown fields are rejected.
`workflowRequestId` identifies the aggregate request only and is never reused as
a Feature 003 `requestId`, `preparationId`, `previewId`, or approval token.
`deliverables` contains one or more unique request records. A deliverable record
is exact in its workflow contract and has this common envelope:

```json
{
  "deliverableId": "unique-within-workflow-request",
  "kind": "contracted deliverable kind",
  "dependencies": [],
  "requiresCampaignWrite": true,
  "operation": "fixed-operation-id",
  "request": {}
}
```

For a read-only deliverable, `requiresCampaignWrite` is `false`, `operation`
is the fixed read-only operation ID, and `request` is its exact read-only
request. For a write deliverable, `operation` is its registered write
operation ID and `request` contains the exact operation-specific
prepare/preview/apply fields. A deliverable never includes another operation's
fields. `dependencies` is an ordered array of `deliverableId` strings; unknown,
self, duplicate, or cyclic references are `INVALID_REQUEST`. A
dependency does not merge operations, approvals, inputs, or target state.

The workflow contract may require or forbid particular aggregate members, but
it must not add top-level fields. In particular, sources, targets, audience,
outcomes, judgments, and proposed content belong to a deliverable's `request`.

| Field | Shape and rule |
| --- | --- |
| `workflowRequestId` | Required non-empty stable identity containing no control characters. |
| `vaultRoot` | Required explicit absolute vault root; never defaults to CWD, plugin, profile, or a note. |
| `callerPreflight` | Required exact `{ vaultRoot, dependenciesReady, vaultAuthorized }` object. Booleans are truthful caller assertions made after live exact-vault checks. |
| `campaignGroup` | Required exact `{ campaign, group }` object of non-empty explicit identities, or a blocked request when either cannot be established. |
| `deliverables` | Required ordered array of one or more exact deliverable request records. |

Do not accept internal runtime fields such as `contractVersion`, `requestId`,
`mode`, `arguments`, `authoringInputs`, `reviewedVersions`, or
`reviewedDependencyVersions` as public input.

All paths are explicit vault-relative paths using `/`. The public boundary may
normalize an in-vault absolute target into its vault-relative identity, as the
article command does, but never accepts an absolute or relative path that would
escape the authorized root. Existing Feature 003 lexical, component-aware
containment, symlink, type, accessibility, and immediate pre-access/pre-write
checks are mandatory.

Source and target records have the exact base shape:

```json
{
  "identity": "non-empty opaque identity",
  "path": "Sessions/..."
}
```

`identity` and `path` are both non-empty strings without control characters.
Workflow contracts may add only their documented exact members, such as
`role`; all resulting members remain closed and unknown members are rejected.
Identities are unique in their array and mean the operation-specific logical
role, not an approval token. Allowed identities and source/target roles are
closed per workflow. A target's path is never inferred from a configured
folder. Missing parents are not created; an occupied create target is a
conflict. A read-only deliverable has no target records and never receives a
campaign-write target through dependency inheritance.

### Aggregate combinations by owner

The aggregate owner admits only these closed entry-point combinations:

| Entry point | Exact deliverable combination |
| --- | --- |
| `session-preparation` | Exactly one `session.prepare` plus zero or more independent `player.delivery` deliverables. |
| `session-recap` | Exactly one `session.recap`, zero or more independently requested `lore.evolution` deliverables, zero or more independently requested `knowledge.judgment` deliverables, and zero or more independent `player.delivery` deliverables. Lore and knowledge are never consequence fields of the recap. |
| `knowledge-lore-evolution` | One or more total `knowledge.judgment` and/or `lore.evolution` deliverables, plus zero or more independent `player.delivery` deliverables. |

Unknown combinations, duplicate primary operations, a missing required primary
operation, preparation or recap deliverables owned by another entry point, and
implicit operation substitution are `INVALID_REQUEST`. In particular, a
player delivery is never inherited from a campaign deliverable or dependency;
it must be an explicit `player.delivery` request with its own inputs and
boundary. Lore and knowledge deliverables are distinct operations and are
independently prepared, previewed, approved, applied, and reported even when
they appear in one recap aggregate.

## Stage-specific common fields

### Prepare

Prepare is read-only with respect to campaign notes. It may produce a draft or
a safe preparation result but does not write. Its response returns
`preparationId`, selected sources, and every consulted input's version.

### Preview

Preview additionally requires:

| Field | Rule |
| --- | --- |
| `preparationId` | Exact `sha256:<hex>` identifier returned by prepare. A mismatch is `TARGET_CONFLICT`; the caller does not retry automatically. |
| `proposedContent` | Exact operation-specific structured proposal, or a per-target content map defined by the workflow contract. It must not contain unsupported fields. |

Preview reads no new source outside the versioned preparation inputs. If the DM
changes content or scope, restart at prepare. Preview never writes.

### Apply

Apply requires `preparationId`, the unchanged `proposedContent`, and:

| Field | Rule |
| --- | --- |
| `previewId` | Required and equal to the freshly regenerated exact preview. |
| `approvedPreviewId` | Required for every always-approval operation. It must equal `previewId`; it may be omitted only by the exact preparation exception documented in the preparation contract. |
| `approvalEvidence` | Exact `{ actor, approvedAt }`. Required with `approvedPreviewId` and forbidden otherwise. `actor` is the authenticated DM actor or approval authority identity; `approvedAt` is the later RFC 3339 UTC approval time. |
| `declinedReviewId` | Optional alternative to `approvedPreviewId`. If equal to the current preview, write nothing and return `USER_CANCELLED`. It is invalid together with approval. |

The command regenerates and checks the preview. It is not a resume protocol
for a partially applied multi-target change: after any apply conflict/failure,
the DM must direct a fresh prepare/preview cycle from current state.
Every campaign write, including an approval-free preparation-note write, is
previewed first. A direct prepare-to-apply transition is `INVALID_REQUEST`.
`player.delivery` has no prepare, preview, or apply lifecycle of its own: it
may be evaluated when its aggregate reaches a requested stage, but it never
accepts `preparationId`, `proposedContent`, `previewId`, approval evidence, or
withdrawal fields and is never produced from a preparation draft by
inheritance.

## Versioned inputs and preparation binding

Prepare emits `contextInputs` as an ordered array of exact records:

```json
{
  "identity": "confirmed source or target role",
  "path": "vault-relative/path.md",
  "version": "sha256:<lowercase hex>"
}
```

Absent create destinations use version `absent`; an existing required directory
state uses `directory`. Include the profile when used, designated guidance,
shared runtime/resource identities, every consulted campaign note, target
state, and relevant session provenance. Bundle resource versions use their
stable plugin-resource identities rather than vault paths.

`preparationId` is a deterministic digest of the operation, canonical vault
identity, campaign/group, ordered sources, ordered targets, all observed input
versions, operation arguments, and runtime/resource identity. `requestId`
and stage are excluded. The digest is change detection, not authorization.

The preview digest additionally binds proposed content, each target's
`observedVersion`, `replacementVersion`, `conversionDecision`, and the ordered
dependency versions using the Feature 003 canonicalization and approval
contract. A changed target, input, operation, path, content, reason, scope,
runtime, or output boundary requires a new preview and approval.

## Required preflight and relevance

The caller activates `vault-orientation` and completes this order before note
access:

1. Establish the explicit vault from workspace or DM input.
2. Verify every declared dependency's readiness and exact-vault authorization.
3. Load the bundled shared reference.
4. Load and validate the profile and designated local guidance as applicable.
5. Establish campaign/group, audience, and the exact requested workflow.
6. Select only explicit, confirmed, or unambiguously related sources.
7. Resolve and version the selected paths, then interpret their content.

A required dependency, `callerPreflight`, or vault failure blocks before profile,
guidance, or campaign-note access. The caller owns live MCP checks; PowerShell
enforces filesystem containment and the asserted same-root confirmation.
Resolver availability, a successful link, or a profile value is not evidence
of authorization.

Do not scan by assumed folder semantics or treat similarly located notes as
equivalent. A source is usable only through an explicit DM path/link, confirmed
profile/guidance mapping, an exact request identity, or an unambiguous direct
relationship. If a name, role, session, campaign, or outcome remains relevantly
uncertain, stop that deliverable with `AMBIGUOUS_CONTEXT`. Broad scans and
automatic retries are not permitted to remove uncertainty.

## Exact aggregate public result

Every stage returns exactly one `WorkflowResult` wrapper:

```json
{
  "workflowResult": {
    "workflowRequestId": "matching WorkflowRequest identity",
    "stage": "prepare | preview | apply",
    "overallStatus": "complete | partially completed | blocked",
    "deliverables": [],
    "operationResults": [],
    "blockedItems": [],
    "conflicts": []
  }
}
```

`workflowResult` and all nested records are closed. There is one deliverable
result for each request record, in the request's order, with this exact base
shape plus only the kind-specific fields documented by a workflow:

```json
{
  "deliverableId": "matching request identity",
  "kind": "contracted deliverable kind",
  "status": "available | applied | unchanged | blocked | failed | not-attempted",
  "message": "non-secret diagnostic",
  "isPartialCompletion": false
}
```

Each write deliverable adds `preparation`, `preview`, or its applied result
only as contracted for that stage. Its independent Feature 003 result appears
in `operationResults` as:

```json
{
  "deliverableId": "matching request deliverable",
  "operation": "fixed-operation-id",
  "result": {
    "operation": "fixed-operation-id",
    "completionStatus": "complete | not completed | partially completed",
    "completionCode": "Feature 003 code",
    "changedTargets": [],
    "unchangedTargets": [],
    "remainingWork": []
  },
  "targetStates": []
}
```

`result.errorDetails` is present exactly when required by Feature 003 and is
otherwise omitted. `operationResults` contains exactly one record for each
attempted or preflight-terminally-blocked deliverable operation, including
`player.delivery`; a scheduler `not-attempted` deliverable has no operation
result because no runtime operation was started. `result` is the unchanged
Feature 003 wire result: target
records in `changedTargets` and `unchangedTargets` are exact
`{ path, outcome }` records and use Feature 003 outcomes
`written`, `deleted`, `unchanged`, `conflict`, `failed`, and `not attempted`.
Operations are never combined into one runtime result. The player operation has
empty target arrays and is never reported as an applied campaign write.

`targetStates` is the workflow-level adapter, one record per `result` target:
`{ identity, path, state, message }`. It maps the Feature 003 outcome without
changing the nested result:

| Feature 003 target array/outcome | Workflow `state` |
| --- | --- |
| `changedTargets` / `written` or `deleted` | `applied` |
| `unchangedTargets` / `unchanged` | `unchanged` |
| `unchangedTargets` / `conflict` or `failed` | `failed` |
| `unchangedTargets` / `not attempted` | `remaining` |

The normalized record's `message` is the workflow's safe diagnostic explaining
the mapping or blocker. The four normalized states do not replace or alter the
Feature 003 arrays: `targetStates[].state` is derived from the matching
`changedTargets` or `unchangedTargets` entry.

Those four workflow target states are not Feature 003 wire outcomes.
`not-attempted` is a deliverable
state, never a runtime target state. A later target that was not reached
because an earlier target failed is `remaining` and belongs to
`targetStates`, mapped from Feature 003 outcome `not attempted`.

`not-attempted` means no operation attempt began for that deliverable because
an earlier stop-on-first-failure decision or an unsatisfied declared dependency
prevented scheduling. It has no synthetic Feature 003 operation result and no
invented `changedTargets` or `unchangedTargets`; its deliverable `message`
identifies the exact blocking deliverable or dependency. By contrast, an
operation that did begin and then stopped before a later target may have that
target reported as Feature 003 `not attempted` and workflow state `remaining`.
These are different semantics and must not be substituted for one another.

The six deliverable states have these exact meanings: `available` is a safe
read-only result; `applied` means the write completed; `unchanged` means the
write need not change content; `blocked` means a prerequisite, approval,
ambiguity, or dependency prevents work; `failed` means an attempted operation
failed; and `not-attempted` means earlier stop-on-first-failure behavior
prevented this later deliverable from being attempted. A deliverable never uses
`failed` for a target that was not attempted.

`isPartialCompletion` is true exactly for a deliverable in `available`,
`applied`, or `unchanged` when another requested deliverable is `blocked`,
`failed`, or `not-attempted`; it is false for the non-successful deliverables
and for a fully complete aggregate.

`workflowResult.overallStatus` is computed after every deliverable result and
independent runtime result is known:

1. `complete` iff all requested deliverables are `available`, `applied`, or
   `unchanged`; no blocked, failed, or not-attempted deliverable may exist.
2. `partially completed` iff at least one deliverable is `available`,
   `applied`, or `unchanged` and at least one other deliverable is `blocked`,
   `failed`, or `not-attempted`.
3. `blocked` iff every requested deliverable is `blocked`, `failed`, or
   `not-attempted`.

This predicate, rather than Feature 003's per-operation
`completionStatus`, defines the aggregate status. A blocked record identifies
safe next work but not note contents. A conflict record has exactly
`{ kind, identities, paths, message }`; paths remain vault-relative.

Successful preview additionally adds `preview` to each write deliverable:

```json
{
  "preview": {
    "previewId": "sha256:<hex>",
    "requiresApproval": true,
    "targets": [],
    "reviewedVersions": [],
    "reviewedDependencyVersions": [],
    "proposal": {
      "operation": "fixed-operation-id",
      "scope": "specific deterministic description",
      "sourceOrReason": [],
      "uncertainty": [],
      "conflicts": [],
      "proposedContent": {}
    }
  }
}
```

`proposal.proposedContent` is the complete DM-review material needed to
understand the change; it is never a substitute for the versioned target
metadata. Diagnostics do not expose unrelated note bodies or secrets.

An exact no-op apply has deliverable `status: "unchanged"` and no separate
no-op payload. Its unchanged Feature 003 result is exactly
`completionStatus: "complete"`, `completionCode: "NO_CHANGES"`, empty
`changedTargets`, exactly matching `{ path, outcome: "unchanged" }` entries in
`unchangedTargets` for all requested targets, and empty `remainingWork`. The
corresponding `targetStates` entries are all `unchanged`. A no-op is never reported as
`available`, `applied`, or as a special success result.

## Approval, blocking, and conflicts

Approval is required for actual play, established lore, knowledge, continuity,
multi-note, deletion, reorganization, or other destructive changes. It must be
the DM's explicit response after the exact preview is shown. Missing response,
defaults, agent guesses, and tool-permission approval are not DM approval.
The only documented exception is the exact single preparation-note predicate
in the preparation contract; every exception candidate still receives a
preview.

### Constitution III applicability

Page-local is a semantic boundary, not a one-file shortcut. A qualifying
preparation write changes only tentative material in one explicitly requested
preparation note in an existing authorized location, preserving confirmed
history, lore, knowledge, user edits, and run adventure plans. Its complete
effect must exclude another note, folder creation, deletion, movement,
conversion, reorganization, or any continuity change. The exact conjunctive
predicate remains owned by the preparation contract.

| Operation/stage | Applicability | Preview and later write approval |
| --- | --- | --- |
| `session.prepare` with one qualifying preparation-note create/edit | Clearly requested local, non-continuity-changing write under Constitution III. | Exact preview mandatory; separate later approval may be omitted only at apply when every predicate holds. |
| Other valid `session.prepare` write | Broader or uncertain effects do not establish the exemption. | Exact preview and later explicit approval required; unresolved relevant ambiguity must first be clarified. |
| `session.recap` write | Establishes/changes confirmed actual-play history, including a one-note request. | Exact preview and later explicit approval required. |
| `knowledge.judgment` write | Establishes/changes character or group knowledge, including one subject/note. | Exact preview and later explicit approval required. |
| `lore.evolution` write | Establishes/changes world state, including one lore note. | Exact preview and later explicit approval required. |
| Read-only prepare/preview, draft-only result, or `player.delivery` | No campaign write; not an approval-exempt write. | No write approval; player delivery retains its independent final-byte safety gate. |

No other in-scope write qualifies: these are closed domain operations, not
generic page-maintenance interfaces. Spelling/formatting-only maintenance of
an existing recap, lore, or knowledge page is outside these operation schemas;
do not relabel it as a fact-changing operation or infer a new exemption.
Constitution III's local-edit rule continues to apply outside this feature.
This interpretation neither amends the Constitution nor authorizes new
operations. A no-op outcome also does not bypass the chosen write operation's
preview/approval lifecycle.

Approval binds to operation, canonical vault, campaign/group, targets,
proposed content, source/reason, inputs, dependency/runtime versions, and
safety result. Any change invalidates it with `TARGET_CONFLICT` for changed
state or `CONFIRMATION_REQUIRED` for changed proposal/identity.

Required approval evidence is the exact `approvalEvidence` object described
for apply. The authenticated actor must be a DM or authorized approval
authority, `approvedAt` must be later than preview creation, and the evidence
does not authorize another preview, operation, aggregate, or deliverable.
Missing, earlier, invalid, or mismatched evidence is `CONFIRMATION_REQUIRED`;
tool permission and a preview display are not evidence.

Contradictions and relevant ambiguity are never auto-resolved. Keep the source
accounts unchanged, identify them in `conflicts`, and leave the dependent
deliverable blocked until the DM explicitly supplies the required direction.
A later explicit DM decision becomes a new proposal; it cannot authorize the
old preview.

For a request containing several deliverables:

1. compute independently bounded safe read-only/draft deliverables;
2. evaluate declared dependencies without borrowing state or approval from
   another deliverable;
3. identify blocked changes without reading or writing beyond authorized
   dependencies;
4. return all safe unblocked deliverables and mark the aggregate with the
   exact predicate above; and
5. leave each blocked campaign change unapplied.

Dependency blocking is diagnosed without changing the Feature 003 result. An
affected `workflowResult.blockedItems` record is closed:

```json
{
  "kind": "dependency",
  "deliverableId": "blocked dependent deliverable",
  "dependencyId": "specific declared dependency",
  "dependencyStatus": "blocked | failed | not-attempted",
  "message": "non-secret diagnostic"
}
```

One record is emitted for each unsatisfied direct dependency. No status is
borrowed from an undeclared or transitive deliverable; the direct dependency's
terminal status is reported exactly, and its own diagnostics remain separate.
The other closed `blockedItems` variant is:

```json
{
  "kind": "deliverable",
  "deliverableId": "blocked deliverable",
  "completionCode": "Feature 003 or workflow blocking code",
  "message": "non-secret diagnostic"
}
```

Dependency and non-dependency diagnostics use one of those exact variants;
unknown or merged diagnostic fields are rejected.

## Multi-target apply behavior

Targets are processed in preview order. Before the first write, validate every
target's encoding and all dependencies. Revalidate each target and dependency
immediately before its write. Use the shared per-note atomic writer. If a
target fails or is interrupted:

- stop at the first failure;
- do not attempt later targets;
- do not roll back earlier completed targets;
- report earlier targets with runtime state `applied` in `changedTargets`, the
  failed target with state `failed`, and later targets with state `remaining`
  in `unchangedTargets`; and
- return Feature 003's `partially completed` only if an earlier target changed.

`remainingWork` states that recovery starts from a fresh prepare after DM
direction. No command may silently resume, reorder, or regenerate stale
replacement bytes.

## Player-facing safety and containment

All workflow output is DM-facing unless it is an explicitly bounded
`handout` or `read-aloud` player-delivery deliverable. Such a deliverable is
read-only, has `operation: "player.delivery"` and
`requiresCampaignWrite: false`, and never shares the preview or approval of a
campaign write. Its request and result fields are exact in the workflow
contract. The `player.delivery` operation performs its independent read-only
safety evaluation at the aggregate's requested action; it never creates a
campaign preview, target, or approval record and is terminally `available`,
`blocked`, or `failed`.

The exact closed player-delivery request is:

```json
{
  "audience": "explicit player, character-set, group, or public boundary",
  "intendedBoundary": "explicit boundary identity",
  "sourceRefs": []
}
```

`knowledgeBasis` is omitted when the content has no knowledge dependency.
Otherwise it is an ordered non-empty array of exact
`{ subjectId, contentIdentity, status }` records whose status is `known`,
`rumor`, or `mistaken-belief`. `sourceRefs` is always an ordered non-empty
array of exact `{ identity, path }` records. Unknown request members, targets,
and campaign-write lifecycle fields are rejected. The player operation has no
preparation stage or inherited preparation result.

Immediately before returning a player-delivery result, inspect the complete
final bytes. A successful result has `safeContent` as a complete non-empty
string and produces exactly this closed `playerSafety` record:

```json
{
  "kind": "handout | read-aloud",
  "sourceBoundary": "intendedBoundary identity",
  "checkedVersion": "sha256:<hex>",
  "passed": true
}
```

The failed result has `safeContent: null` and produces exactly this closed
failure record:

```json
{
  "kind": "handout | read-aloud",
  "sourceBoundary": "intendedBoundary identity",
  "checkedVersion": "sha256:<hex>",
  "passed": false
}
```

For both variants, `checkedVersion` equals the deliverable's `safetyVersion`.
It binds the evaluation to the complete candidate `safeContent`, selected
sources, intended boundary, and knowledge basis; for a failed result the
candidate remains internal and no bytes are returned. No nullable or partial
safety record is accepted. If no complete candidate can be constructed for a
safety evaluation, the deliverable is `blocked`, `safeContent` is `null`, and
the `playerSafety` member is omitted rather than claiming a failed check that
did not run.

Exclude DM-only facts, revealing links, secret embeds, surrounding DM
commentary, and DM-only metadata. A hiding mechanism, callout style, HTML
comment, or location is not an access control. A rumor may be delivered
without its DM-only truth. If safety cannot be proven, do not deliver and
block with `AMBIGUOUS_CONTEXT`. Any later content change invalidates the
result and requires another check.

Player safety depends on established character or group knowledge, not on
proof that a knowledge judgment came from a session. Session provenance,
evidence logs, and synthetic knowledge sources are never inferred or accepted
for `knowledge.judgment`.

Player safety never expands filesystem access. Every source and target remains
inside the canonical authorized vault. PowerShell rejects link and symlink
escapes; Resolver's separate target-containment qualification is not relaxed.
