# Skill, Tool, and Resolver Responsibility Rubric

This rubric turns the working [capability and risk
inventory](capability-and-risk-inventory.md) into a repeatable ownership
decision. It is a proposal guide for architecture review, not evidence that a
candidate is implemented or verified. The shipped PowerShell runtime and
Obsidian Link Resolver remain the only documented implementations in scope.

## Decision questions

Classify a responsibility only after answering all applicable questions:

1. **Does it require interpretation or a DM decision?**
   Conversation, missing-value resolution, editorial judgment, audience
   boundaries, continuity, and actual-play facts belong in a Markdown skill
   together with explicit DM authority.
2. **Does the existing Resolver contract already provide the operation?**
   Reuse the Resolver for link resolution and server-reported startup
   configuration within its documented contract. Resolution and root reporting
   are not authorization evidence, and Resolver symlink containment is not
   established by the preflight.
3. **Is there a precisely verifiable invariant?**
   Assign it to deterministic code only when the inputs, outputs, target scope,
   and failure behavior are mechanically testable. The code must fail closed
   instead of guessing or continuing unsafely.
4. **Do multiple owners need to cooperate?**
   Use hybrid ownership. State the skill's judgment, the tool or runtime
   invariant, the evidence exchanged, and who fails or pauses at each boundary.
5. **Would an MCP tool expose an existing implementation?**
   Decide MCP exposure separately from implementation ownership. A tool should
   exist only for a demonstrated need and a clear contract. Client discovery,
   permission frequency, cross-platform behavior, and MCP approval behavior
   remain unverified until tested in the supported client.

## Classification record

Every candidate should produce one record with these fields:

| Field | Required content |
| --- | --- |
| Scope | One concrete responsibility and one target operation or workflow. |
| Owner | `Skill`, `MCP tool`, `Resolver`, `Deterministic code`, or `Hybrid`. |
| Rationale | The objective question answered and the rejected alternatives. |
| Status | `shipped`, `test-only`, `proposed`, or `open decision`, with evidence scope. |
| Guarantee | For code or tools, the exact invariant and failure behavior. |
| Judgment | For skills or hybrids, the judgment or human decision retained. |
| Friction | Execution cost or human approval cost, with "reported" or "expected" qualification. |
| Duplication justification | Why a proposed implementation is or is not needed when a tool exists. |

## Capability classifications

| Capability candidate | Classification | Rationale and evidence |
| --- | --- | --- |
| Shared guidance and pre-note checks | Hybrid: Skill + deterministic code + live Resolver check | The skill establishes campaign context and loads guidance. Copilot performs live dependency and exact-root checks, while PowerShell validates the caller confirmation and filesystem prerequisites. Neither the script nor a resolved link independently authenticates the MCP session. |
| Vault profile parsing and validation | Deterministic code | Profile syntax, JSON Schema, canonical paths, and applicable references are mechanically checkable. The skill supplies context and pauses on invalid or ambiguous configuration. Shipped in `VaultConfiguration.psm1`, with synthetic Pester coverage and no production-vault authorization evidence. |
| Read-only inventory | Hybrid: Skill + deterministic code | The skill selects relevant guidance and decides whether the inventory answers the task. The runtime scans explicit eligible paths and constructs an evidence-labeled review-only result. A profile proposal is not approval or authorization to write. |
| Profile proposal | Skill + review-only deterministic code | The runtime can compare mappings and produce a proposal. The DM supplies the judgment and approval for any future write; no profile-specific apply workflow is shipped. |
| `notes.inspect` | Deterministic code | This operation has a testable target, existence/type, and fingerprint contract. It is metadata-only and must not return note content or change facts. The invoking skill retains note interpretation. |
| `note.replace-text` | Hybrid | Deterministic code replaces explicit ordinal text and checks target/input state. The invoking skill decides whether the edit is page-local or changes actual-play or established continuity and must obtain the exact-preview approval required for broader or fact-changing work. |
| `get_server_info` | Resolver | The Resolver owns server version and configured vault-root reporting. The skill performs normalized exact-root comparison. Readiness, a resolved link, or successful server communication is not authorization evidence. |
| `resolve_obsidian_link` | Resolver | The Resolver owns link resolution semantics. A skill may use resolved context, but resolution alone is never vault authorization or consent to access an unrelated target. |
| Article authoring | Hybrid: Skill + deterministic code | The skill supplies intent, judgment, content, and DM approval. The runtime validates and selects templates, path containment, no-overwrite creation, preparation freshness, and exact-preview binding. MCP exposure is not decided here. |
| Session/lore workflows | Proposed hybrid | Proposed editorial workflows require skill judgment for preparation, actual play, knowledge, contradictions, and player-safe output. A write mechanism would need a separate mechanically verifiable contract and must not silently establish continuity. No end-to-end workflow is currently shipped. |

## Worked article authoring flow

The shipped authoring entry point is a representative hybrid:

1. **Prepare** - The skill activates vault orientation and establishes the exact
   vault and live prerequisites. `Invoke-ArticleStage prepare` validates the
   profile and template selection, reads designated guidance, and returns
   preparation data. Required but missing or ambiguous values are not
   fabricated.
2. **Draft** - The skill performs editorial judgment. It completes known
   required markers, withholds uncertain player-facing content, distinguishes
   DM-only facts and revealing links, and keeps preparation separate from
   established actual play.
3. **Preview** - The skill sends the draft and exact context identities to
   `Invoke-ArticleStage preview`. Deterministic code checks the destination,
   profile, guidance, templates, dependencies, and consumed input versions.
   It refuses occupied or stale targets with `TARGET_CONFLICT` or the
   applicable structured error.
4. **DM decision** - Ordinary, clearly requested page-local creation can
   proceed without redundant approval. A fact-changing or continuity-changing
   article requires a scoped preview and explicit DM approval. A human response
   cannot be inferred from client permission or silence.
5. **Apply** - The skill sends the unchanged preview and exact preview identity.
   The runtime regenerates the preview, rechecks authorization and target state,
   and performs create-only write. A stale input, destination conflict,
   mismatched preview, or unavailable safe-write mechanism stops without
   automatically retrying or replacing existing content.

The exact in-vault destination must be absent, with an existing parent. The
bundled or valid configured template takes precedence according to the current
authoring contract; invalid configured templates block instead of falling back
to guessed configuration. A new article that records actual play or changes
established continuity uses `note.create-article-fact-change`; ordinary
page-local creation uses `note.create-article`.

## Technical invariants and failure behavior

The following classifications include the invariant and refusal behavior that
a future implementation should preserve or justify changing:

| Responsibility | Owner | Exact invariant | Failure behavior |
| --- | --- | --- | --- |
| Exact-vault authorization handoff | Skill + runtime | `callerPreflight.vaultRoot` exactly matches the established vault, and dependency/authorization assertions are positive. | Missing or negative confirmation returns `PREREQUISITE_MISSING` or `VAULT_AUTHORIZATION_UNPROVEN` before profile or note access. |
| Canonical vault containment | Deterministic code | Every target resolves inside the selected canonical vault boundary. | `PATH_OUTSIDE_VAULT`, `PATH_INVALID`, or a structured conflict stops without target access or write. |
| No-overwrite article creation | Deterministic code | A reviewed article destination is absent immediately before creation and remains absent through staging. | `TARGET_CONFLICT` stops and reports the race or occupied destination; no existing file is replaced. |
| Preview freshness | Deterministic code | The preview is bound to target, content, consumed dependencies, runtime version, and exact preview identity. | Stale or mismatched state returns `TARGET_CONFLICT`; apply must not reuse or silently rebuild approval. |
| Safe apply | Deterministic code | Inputs and target state match immediately before the write, and the reviewed approval identity matches the applied preview. | Stop on stale state or approval mismatch. Apply reports earlier completed changes without rollback. |
| Profile proposal | Review-only code | Proposal output does not change profile or note state. | Invalid or ambiguous data produces a block or a review-only result, never guessed settings or authorization. |
| Editorial fact and audience classification | Skill + DM | Known DM-only facts and revealing links are withheld from player-facing output; uncertain material is not exposed or invented. | Stop and ask; do not replace missing knowledge with placeholders or inferred links. |

These guarantees do not establish production platform support or the
authorization of a real vault. Synthetic Pester runs and disposable vault
fixtures provide local evidence only.

## Safeguards

| Mechanism | Owner | Category | Risk covered | User friction | Failure behavior |
| --- | --- | --- | --- | --- | --- |
| Client command permission | Client + skill | Execution permission | A command or write runs without the client's permission or a denial is worked around. | Repeated prompts were reported as interruptive in disposable-vault tests. | The skill stops on denial or unavailability; no substitute script or direct write is used. |
| Live Resolver preflight | Copilot skill | Technical authorization evidence | Wrong vault, missing tools, stale evidence, or missing exact-vault authorization leads to accidental access. | Reported as repeated request and interaction overhead. | Stop before campaign-note access if tools, version, or exact root cannot be established. |
| Runtime caller assertion | Deterministic code | Technical authorization handoff | Script access proceeds without the caller's exact-vault confirmation. | Preflight evidence can make a workflow feel repetitive or opaque. | Reject missing, negative, or wrong-vault `callerPreflight` before access. This is not independent MCP authentication. |
| Canonical boundary and no-overwrite | Deterministic code | Technical safety | A target escapes the vault or an absent article is replaced. | Path and conflict checks can stop work and require revalidation. | Block with a structured path or target conflict and perform no unsafe write. |
| Input and target freshness | Deterministic code | Technical safety | Apply uses changed profile, guidance, template, context, or destination state. | Changed state requires a fresh prepare/preview and, where relevant, a fresh approval. | Return `TARGET_CONFLICT` and do not silently refresh or retry. |
| Scoped preview and DM decision | Skill + DM | Editorial approval | A broad, destructive, continuity-changing, or actual-play proposal proceeds without informed approval. | Preview review adds work; a later DM response may be required if native approval is unavailable. | Withhold application; stop until an exact approved preview or a clear page-local decision is established. |
| Preview-to-apply binding | Deterministic code | Technical approval binding | Apply differs from the reviewed target, content, dependencies, or runtime. | Revalidation can invalidate a previously reviewed proposal. | Require the exact preview identity and matching target and dependencies; reject mismatch or staleness. |

Client execution permission is not vault authorization or editorial approval.
The runtime cannot infer a human decision from `callerPreflight`, model output,
silence, or tool permission. The skill owns the DM decision and must request
it through the user-facing mechanism rather than guessing.

## Preflight cost comparison

Three options have distinct trade-offs and remain undecidable for #29:

| Option | Benefit | Cost and risk | Evidence needed |
| --- | --- | --- | --- |
| Live preflight for every interaction | Detects the fresh MCP, tool, and exact-vault state at the interaction boundary. | Repeating authorization and tool checks adds the reported workflow friction and permission burden. | Supported-client measurements of prompt frequency and denial behavior. |
| Reuse for the active session and exact vault | Preserves authorization evidence without repeating successful checks while evidence remains valid. | Configuration or vault state can change unnoticed; the current model must detect known or suspected invalidation and stop for failures or lost evidence. | Session invalidation behavior and a real-vault walkthrough. |
| Optional manual diagnostics | Reduces routine interruption; a user can request readiness or authorization diagnosis when needed. | Access may proceed with stale or changed state unless a safe, scoped recheck remains at the point of vault access. | Which operations require live evidence, and a clear diagnostics contract. |

The inventory proposal should not describe these options as measured
alternatives. Reported friction is disposable-vault maintainer observation, not
production evidence.

## Duplicate and reuse decisions

### Obsidian Link Resolver

Reuse the existing Resolver for:

- `resolve_obsidian_link` link semantics.
- `get_server_info` server version and configured root reporting.

Do not reimplement these as a plugin-owned MCP process, and do not infer vault
authorization from successful resolution or readiness. A future implementation
may wrap the Resolver only when a missing supported operation or a qualification
gap is documented. Its contract must preserve exact-root normalization and the
known symlink limit: Resolver 2.1.0 can follow file symlinks outside configured
roots for heading or block reads, so containment qualification is deferred to
the vault owner while PowerShell containment remains mandatory.

### Deterministic runtime

Reuse the shipped PowerShell runtime for existing request validation,
filesystem boundaries, profile validation, previews, freshness, approval
binding, and create-only safe writes. Do not duplicate these mechanics in skill
prose or a speculative MCP wrapper unless a future runtime changes the contract.
Revisit the implementation only for a documented portability, reliability,
language, MCP, or platform gap supported by real evidence.

One known runtime limitation must remain visible: generic `note.replace-text`
can target an existing `.dmassist.yaml` without validating the replacement as a
profile after the authorization and generic write gates pass. Future profile
edit support requires a separate validated apply contract; this rubric does not
authorize or implement that behavior.

An existing tool does not justify a duplicate implementation merely because it
is inconvenient to invoke. A duplicate is justified only by a measurable
contract improvement, a demonstrated capability gap, or a platform result that
the existing runtime cannot provide. The implementation status, evidence scope,
and failure behavior must be stated before a migration is considered.

## Editorial scenarios

These scenarios check the rubric rather than establish new behavior:

| Scenario | Skill/DM responsibility | Deterministic responsibility | Outcome |
| --- | --- | --- | --- |
| Clear one-page article, explicit destination absent | Draft from approved context and choose ordinary local creation. | Validate template, exact vault, destination, freshness, and no-overwrite. | Preview/apply may proceed without redundant approval. |
| One-page article records an actual-play outcome | Identify the fact-changing or continuity-changing boundary and obtain explicit DM approval. | Bind the exact preview and recheck the destination and consumed inputs. | Do not apply until the exact preview is approved. |
| Required marker has no established value | Ask the DM, or stop if competing alternatives remain unresolved. | Refuse draft preview if a required value is not complete. | No placeholder or guessed value becomes campaign content. |
| Handout may expose a DM-only fact or revealing link | Withhold the uncertain section and ask; keep DM-only facts in DM-facing context. | No runtime fact or audience judgment should substitute for skill review. | Do not deliver or apply uncertain player-facing content. |
| Inventory and profile proposal | Classify guidance and propose mappings, while recognizing that a proposal is not a write approval. | Produce a review-only result and leave files unchanged. | DM may approve a separate future profile apply; it is not implicit in this proposal. |
| Mismatched or stale approval | Stop and explain which preview or input changed. | Reject mismatched preview ID, target, dependency, or runtime state. | Ask for a fresh prepare/preview and approval when the broader change remains approved. |
