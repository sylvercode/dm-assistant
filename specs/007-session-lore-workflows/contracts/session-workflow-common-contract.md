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
Each command reads one UTF-8 JSON object from standard input, validates its
exact public allowlist, and constructs the corresponding Feature 003 runtime
request. It does not expose runtime modules as the public interface.

The fixed semantic operation IDs are:

| Operation ID | Registration |
| --- | --- |
| `session.prepare` | Preparation-only; cannot create history, knowledge, or world facts. |
| `session.recap` | Actual-play and continuity-changing; always approval-required. |
| `knowledge.judgment` | Knowledge/exception-changing; always approval-required. |
| `lore.evolution` | Established-lore and continuity-changing; always approval-required. |

An operation ID is case-sensitive. Request data cannot downgrade a registered
classification. Unknown operations, stages, fields, target identities, or
argument members are `INVALID_REQUEST`.

## Common public request

Every prepare, preview, and apply object starts with exactly these common
fields. A workflow contract then lists its permitted additions and omissions.

| Field | Shape and rule |
| --- | --- |
| `vaultRoot` | Required explicit absolute vault root; never defaults to CWD, plugin, profile, or a note. |
| `callerPreflight` | Required exact `{ vaultRoot, dependenciesReady, vaultAuthorized }` object. Booleans are truthful caller assertions made after live exact-vault checks. |
| `campaignGroup` | Required exact `{ campaign, group }` object of non-empty explicit identities, or a blocked request when either cannot be established. |
| `operation` | Required one of the four IDs above, matching the invoked workflow and registration. |
| `sources` | Required ordered array of operation-specific source records, possibly `[]`; each source is explicitly selected or unambiguously related. |
| `targets` | Required ordered array of operation-specific target records, possibly `[]` for a draft-only prepare operation. |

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
conflict.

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
| `approvedPreviewId` | Required for every always-approval operation. It must equal `previewId`; it is omitted for approval-free page-local preparation. |
| `declinedReviewId` | Optional alternative to `approvedPreviewId`. If equal to the current preview, write nothing and return `USER_CANCELLED`. It is invalid together with approval. |

The command regenerates and checks the preview. It is not a resume protocol
for a partially applied multi-target change: after any apply conflict/failure,
the DM must direct a fresh prepare/preview cycle from current state.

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

## Public result shapes

Every stage returns:

```json
{
  "result": {
    "operation": "fixed-operation-id",
    "completionStatus": "complete | not completed | partially completed",
    "completionCode": "Feature 003 code",
    "changedTargets": [],
    "unchangedTargets": [],
    "remainingWork": []
  },
  "workflowResult": {
    "stage": "prepare | preview | apply",
    "overallStatus": "complete | partially completed | blocked",
    "preparation": null,
    "preview": null,
    "deliverables": [],
    "blockedItems": [],
    "conflicts": [],
    "playerSafety": null
  }
}
```

`errorDetails` is present on `result` exactly as required by Feature 003 and
omitted otherwise. `result` obeys the shared target/status rules. In particular,
`partially completed` is used only when at least one requested runtime target
was already changed.

`workflowResult.overallStatus` aggregates both read-only deliverables and writes:

- `complete`: every requested deliverable is available or applied, and no
  deliverable is blocked.
- `partially completed`: at least one requested deliverable is available,
  while another is blocked or remains unapplied.
- `blocked`: no requested deliverable is available.

A deliverable record has exactly
`{ identity, kind, status, message }`, where status is `available`, `applied`,
`unchanged`, `blocked`, `failed`, or `not-attempted`. Target records use
`applied`, `unchanged`, `failed`, or `remaining`. A blocked record identifies
safe next work but not note contents. A conflict record has exactly
`{ kind, identities, paths, message }`; paths remain vault-relative.

Successful preview additionally returns:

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

## Approval, blocking, and conflicts

Approval is required for actual play, established lore, knowledge, continuity,
multi-note, deletion, reorganization, or other destructive changes. It must be
the DM's explicit response after the exact preview is shown. Missing response,
defaults, agent guesses, and tool-permission approval are not DM approval.

Approval binds to operation, canonical vault, campaign/group, targets,
proposed content, source/reason, inputs, dependency/runtime versions, and
safety result. Any change invalidates it with `TARGET_CONFLICT` for changed
state or `CONFIRMATION_REQUIRED` for changed proposal/identity.

Contradictions and relevant ambiguity are never auto-resolved. Keep the source
accounts unchanged, identify them in `conflicts`, and leave the dependent
deliverable blocked until the DM explicitly supplies the required direction.
A later explicit DM decision becomes a new proposal; it cannot authorize the
old preview.

For a request containing several deliverables:

1. compute independently bounded safe read-only/draft deliverables;
2. identify blocked changes without reading or writing beyond authorized
   dependencies;
3. return all safe unblocked deliverables and mark the aggregate partially
   completed; and
4. leave each blocked campaign change unapplied.

## Multi-target apply behavior

Targets are processed in preview order. Before the first write, validate every
target's encoding and all dependencies. Revalidate each target and dependency
immediately before its write. Use the shared per-note atomic writer. If a
target fails or is interrupted:

- stop at the first failure;
- do not attempt later targets;
- do not roll back earlier completed targets;
- report earlier targets as changed and the failed plus later targets as
  unchanged, with `conflict`, `failed`, or `not attempted` outcomes; and
- return Feature 003's `partially completed` only if an earlier target changed.

`remainingWork` states that recovery starts from a fresh prepare after DM
direction. No command may silently resume, reorder, or regenerate stale
replacement bytes.

## Player-facing safety and containment

All workflow output is DM-facing unless it is explicitly bounded as `handout`
or `read-aloud`. Player-facing delivery must include a final `playerSafety`
record:

```json
{
  "kind": "handout | read-aloud",
  "sourceBoundary": "explicit source boundary identity",
  "checkedVersion": "sha256:<hex>",
  "passed": true
}
```

Immediately before delivery, inspect the complete final bytes and exclude
DM-only facts, revealing links, secret embeds, surrounding DM commentary, and
DM-only metadata. A hiding mechanism, callout style, HTML comment, or location
is not an access control. A rumor may be delivered without its DM-only truth.
If safety cannot be proven, do not deliver and block with `AMBIGUOUS_CONTEXT`.
Any later content change invalidates the result and requires another check.

Player safety never expands filesystem access. Every source and target remains
inside the canonical authorized vault. PowerShell rejects link and symlink
escapes; Resolver's separate target-containment qualification is not relaxed.

