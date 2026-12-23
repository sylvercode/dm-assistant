# Skill, Tool, and Resolver Responsibility Rubric

This rubric turns the working [capability and risk
inventory](capability-and-risk-inventory.md) into a repeatable ownership
decision. It is a proposal guide for architecture review, not evidence that a
candidate is implemented or verified. The shipped PowerShell runtime and
Obsidian Link Resolver remain the only documented implementations in scope.
The [product decisions](#product-decisions-and-evidence-for-29) establish the
target direction. They do not imply that it has been implemented or that
client behavior has been verified; the current skills still apply until their
contracts and implementations change.

## Decision questions

Classify a responsibility only after answering all applicable questions:

1. **Does it require interpretation or a DM decision?**
   Conversation, missing-value resolution, editorial judgment, audience
   boundaries, continuity, and actual-play facts belong in a Markdown skill
   together with explicit DM authority.
2. **Does the existing Resolver contract already provide the operation?**
   Reuse the Resolver for link resolution and server-reported startup
   configuration within its documented contract. Successful resolution or
   server availability alone is not authorization evidence. The current skill
   uses an exact match against the roots reported by `get_server_info` as its
   authorization check; that check does not establish Resolver symlink
   containment.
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

The shipped authoring entry point is a representative hybrid. This describes
the current behavior, not the decided target policy below:

1. **Prepare** - The skill activates vault orientation and establishes the exact
   vault and live prerequisites. `Invoke-ArticleStage prepare` validates the
   profile and template selection, reads designated guidance, and returns
   preparation data. The runtime does not decide whether required values are
   known or unambiguous.
2. **Draft** - The skill performs editorial judgment. It completes known
   required markers only with known, unambiguous values and rejects
   placeholders such as `TBD`. It withholds uncertain player-facing content,
   distinguishes DM-only facts and revealing links, and keeps preparation
   separate from established actual play.
3. **Preview** - The skill sends the draft and exact context identities to
   `Invoke-ArticleStage preview`. Deterministic code checks the destination,
   profile, guidance, templates, dependencies, and consumed input versions.
   The entry point rejects an empty draft or a remaining required-marker
   pattern; it does not detect semantically incomplete values such as `TBD`.
   It refuses occupied or stale targets with `TARGET_CONFLICT` or the
   applicable structured error.
4. **DM decision** - Ordinary, clearly requested page-local creation can
   proceed without redundant approval. A fact-changing or continuity-changing
   article requires a scoped preview and explicit DM approval. A human response
   cannot be inferred from client permission or silence.
5. **Apply** - The skill sends the unchanged preview and exact preview identity.
   The runtime regenerates the preview, rechecks the supplied caller
   confirmation and target state, and performs a create-only write. It does
   not independently reauthenticate the active MCP session. A stale input,
   destination conflict, changed article `previewId`, or unavailable
   safe-write mechanism stops without automatically retrying or replacing
   existing content. For generic apply operations, an absent or mismatched
   approval digest returns `CONFIRMATION_REQUIRED`; a stale or occupied target
   returns `TARGET_CONFLICT`.

The exact in-vault destination must be absent, with an existing parent. A valid
configured template takes precedence over a bundled default; invalid configured
templates block instead of falling back to guessed configuration. A new article
that records actual play or changes established continuity uses
`note.create-article-fact-change`; ordinary page-local creation uses
`note.create-article`.

## Technical invariants and failure behavior

The following table describes the current invariants and refusal behavior.
Changes to them are decided below but require adaptation of the relevant
contracts and implementations; they are not current behavior.

| Responsibility | Owner | Exact invariant | Failure behavior |
| --- | --- | --- | --- |
| Exact-vault authorization handoff | Skill + runtime | `callerPreflight.vaultRoot` exactly matches the established vault, and dependency/authorization assertions are positive. | Missing or negative confirmation returns `PREREQUISITE_MISSING` or `VAULT_AUTHORIZATION_UNPROVEN` before profile or note access. |
| Canonical vault containment | Deterministic code | Every target resolves inside the selected canonical vault boundary. | `PATH_OUTSIDE_VAULT`, `PATH_INVALID`, or a structured conflict stops without target access or write. |
| No-overwrite article creation | Deterministic code | A reviewed article destination is absent immediately before creation and remains absent through staging. | `TARGET_CONFLICT` stops and reports the race or occupied destination; no existing file is replaced. |
| Preview freshness | Deterministic code | The preview is bound to target, content, consumed dependencies, runtime version, and exact preview identity. | Stale or mismatched state returns `TARGET_CONFLICT`; apply must not reuse or silently rebuild approval. |
| Safe apply | Deterministic code | Inputs and target state match immediately before the write; when approval is required, its identity matches the applied preview. | A stale or occupied target returns `TARGET_CONFLICT`. A missing or mismatched approval digest on generic apply returns `CONFIRMATION_REQUIRED`. The article entry point reports a changed `previewId` as `TARGET_CONFLICT`. Apply reports earlier completed changes without rollback. |
| Required article markers | Runtime syntax check + skill judgment | The entry point requires nonempty draft text and rejects remaining exact required-marker syntax. It does not validate the meaning of replacement text; `TBD` passes this syntax check. The skill must ensure each required value is established and unambiguous and reject placeholders. | The runtime returns `INVALID_REQUEST` for an empty draft or remaining required marker. The skill asks the DM or stops when a value is unknown, ambiguous, or only a placeholder. |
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

Three options have distinct trade-offs. The product decision selects optional
manual diagnostics for the target design; #29 must evaluate the consequences:

| Option | Benefit | Cost and risk | Evidence needed |
| --- | --- | --- | --- |
| Live preflight for every interaction | Detects the fresh MCP, tool, and exact-vault state at the interaction boundary. | Repeating authorization and tool checks adds the reported workflow friction and permission burden. | Supported-client measurements of prompt frequency and denial behavior. |
| Reuse for the active session and exact vault | Preserves authorization evidence without repeating successful checks while evidence remains valid. | Configuration or vault state can change unnoticed; the current model must detect known or suspected invalidation and stop for failures or lost evidence. | Session invalidation behavior and a real-vault walkthrough. |
| Optional manual diagnostics | Could reduce routine interruption; a user can request readiness or authorization diagnosis when needed. | Without a live recheck, access can proceed when Resolver configuration or vault state has changed, or when prerequisites are missing. Failures may instead surface at the point of use. | Which checks move to diagnostics, and evidence for the resulting behavior and permission frequency. |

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

For shipped behavior, reuse the PowerShell runtime for existing request validation,
filesystem boundaries, profile validation, previews, freshness, approval
binding, and create-only safe writes. Do not duplicate these mechanics in skill
prose or a speculative MCP wrapper unless a future runtime changes the contract.
The decided C# direction and specific changes are described below; #29 must
work out the migration, unresolved guarantees, and evidence-based contingencies.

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
| Required marker has no established value | Determine whether the value is known and unambiguous; ask the DM or stop if it is missing, ambiguous, or only a placeholder. | Reject an empty draft or remaining exact required-marker syntax; it does not establish semantic completeness (`TBD` passes). | The skill does not submit a semantically incomplete draft for preview; no guessed value becomes campaign content. |
| Handout may expose a DM-only fact or revealing link | Withhold the uncertain section and ask; keep DM-only facts in DM-facing context. | No runtime fact or audience judgment should substitute for skill review. | Do not deliver or apply uncertain player-facing content. |
| Inventory and profile proposal | Classify guidance and propose mappings, while recognizing that a proposal is not a write approval. | Produce a review-only result and leave files unchanged. | DM may approve a separate future profile apply; it is not implicit in this proposal. |
| Mismatched or stale approval | Stop and explain which preview or input changed. | Reject mismatched preview ID, target, dependency, or runtime state. | Ask for a fresh prepare/preview and approval when the broader change remains approved. |

## Product decisions and evidence for #29

The following records the product owner's decisions from the architecture
discussion on 2026-12-22. These are **official decisions for the target
direction**, not shipped behavior, validation results, or permission to bypass
the current skills. Implementation details, client behavior, and fallback
choices remain subject to evidence. The existing
[runtime support record](powershell-runtime-support.md) and
[authoring skill](../skills/article-authoring/SKILL.md) remain authoritative
for today's operations.

### Priorities and trust model

1. Minimize execution-authorization prompts in the Copilot harness. Investigate
   zero where supported, but do not assume it is possible or circumvent a
   denial. A runtime check that does not cause a prompt does not necessarily
   explain prompt frequency.
2. Make the code easier for the product architect to read, debug, and extend.
   PowerShell syntax and unclear invocation paths are the stated obstacles.
   The architect should be able to trace an article operation from the MCP
   entry point to the write and add or change a simple allowlisted operation.
   This is a maintainer constraint, not a feature the DM must learn.
3. Reassess existing safeguards instead of treating all of them as mandatory.
   The maintainer considers some protection disproportionate to the product's
   needs, favors a clear explicitly requested action over repeated approval,
   and assumes the vault is managed in Git for recovery.

The target functional scope remains the vault selected by the user, once per
session. The product owner decided to rely on OS and harness permissions for
execution rather than adding a separate plugin authorization gate. **A command
permission does not itself establish a vault-scoped filesystem sandbox**:
whether the selected-vault boundary is technically enforced, and by which
component, requires evidence and a decision. A process could otherwise access
other files available to the OS account. Selection is a scope requirement, not
proof that access is confined to that scope.

Git recovery is an assumption, not a rollback guarantee. Untracked files,
pre-existing uncommitted changes, partial writes, or concurrent edits might not
be recoverable from a commit. Do not require the entire vault to be clean; the
preference is to preserve changes already present on the targeted files before
the task. The maintainer accepts the risk that a change made concurrently while
the LLM is working could be overwritten: the proposed flow would not block on
freshness rechecks between preview and apply. How pre-existing changes are
identified and preserved without reintroducing a concurrent-change guard
remains an implementation question for #29.

### Decided architecture direction

- **C#/.NET on Windows:** Implement the representative article flow natively
  in C#, not merely as a C# wrapper around PowerShell. Favor an explicit,
  understandable operation path and few abstractions. The desired deployment
  is framework-dependent, with the .NET runtime installed manually; no
  automatic install, upgrade, elevation, or bootstrap script. If .NET is
  absent, the server cannot start its own diagnostic: document the host's
  startup error and manual installation instructions instead.
- **Version:** The maintainer selected the latest stable .NET, .NET 11 STS at
  the time of discussion, over .NET 10 LTS. According to the
  [Microsoft support policy](https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core),
  both then had an end-of-support date of 2028-11-14. Recheck runtime version,
  patch requirements, Windows architecture, and support dates when implementing.
- **MCP:** Use one local `stdio` DM Assistant server and a generic dispatcher
  restricted to a closed list of operations and validated per-operation
  arguments. Do not expose arbitrary shell or PowerShell execution. The
  separately configured Obsidian Link Resolver remains a separate server.
  The eventual transport, plugin discovery, packaging, and permission behavior
  are hypotheses until tested in the intended clients.
- **Approval scope:** Prefer a persistent approval limited to the DM Assistant
  server where supported, otherwise a session-scoped approval. Do not enable
  a global `Approve all` setting merely to reduce prompts. The target is at
  most one server approval in a cold session and no further per-call approval;
  persistent reuse across sessions is desirable only when supported at the
  chosen scope. Measure separately in the standalone GitHub Copilot app and
  Copilot CLI. Neither plugin installation nor the MCP protocol guarantees
  this permission scope or prompt count.
- **Vault handoff:** Keep the user's session selection in the client context
  and pass `vaultRoot` explicitly on each tool call. This repeats an argument,
  not a user-facing question or Resolver preflight. It was preferred to a
  stateful `select_vault` server command, whose in-memory choice could be lost
  on restart or become stale, and to persistent vault configuration, whose
  scope and host-specific state would need separate management.
- **Diagnostics:** Provide a manually invoked, read-only diagnostic for runtime
  and Resolver prerequisites, including version and exact configured-root
  checks, without reading campaign notes or changing the vault. Normal local
  article operations would not run an automatic Resolver preflight. When a
  link must actually be resolved, pass the selected `vault_root` directly to
  `resolve_obsidian_link` and report Resolver errors; do not automatically
  call `get_server_info` first. The inspected upstream Resolver's
  [root selection](https://github.com/sylvercode/obsidian-link-resolver/blob/1ad9de58d6242bf3c158419278b1718afe583ea3/crates/obsidian-link-resolver-mcp/src/mcp.rs#L533-L562)
  checks that the requested root is configured and the context is within it,
  but this is not independent user authorization or proof of symlink-target
  containment. How the DM Assistant diagnostic obtains live information from
  a separate Resolver server without a plugin-owned MCP client is unresolved.

For comparison, Agent Plugins document root-level
[`mcp.json` discovery and local `stdio` servers](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-plugin-reference#components).
Copilot CLI documents [tool permission scopes](https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/configure-copilot-cli#setting-allowed-tools),
and the Copilot app documents [session permission modes](https://docs.github.com/en/copilot/how-tos/github-copilot-app/agent-sessions#choosing-tool-permissions).
These documents describe possible client features, not observed behavior for
this plugin, and do not establish that both clients offer the same persistent
server-only approval.

### Decided workflow and editorial trade-offs

- The DM expresses intent in natural language; the LLM chooses the internal
  operation. Favor separate internal create and update operations rather than
  an opaque upsert. Creation of an absent article should not replace an
  existing destination; editing an existing note is a distinct operation.
- For a clear, explicitly scoped request, show the proposed scope or diff and
  apply without waiting for a second approval, including multi-note edits,
  deletions, reorganizations, and continuity or actual-play changes. Ask when
  the intended targets or result are ambiguous; do not infer unspecified
  destructive actions. A visible preview is not an approval-binding lock.
- Handouts are DM drafts marked for review before sharing, without a blocking
  automated DM-secret filter. The DM is responsible for final player-facing
  review. The risk of disclosing DM-only facts or revealing links is accepted
  as part of this proposal, not claimed to be eliminated.

These are decided changes to the safeguards documented above, including the
current skill's exact-vault preflight, fact-change approval, preview binding,
freshness checks, and player-facing content gate. No existing skill or runtime
behavior changes merely because they are recorded here.

### Prototype evidence and decisions still needed

The decided experiment is a complete native C# article-authoring slice:
prepare, skill-led drafting, preview, and apply through the proposed MCP
server, using only synthetic disposable vaults. Observe server launch and
discovery, successful and denied calls, prompt count and scope, and error
behavior separately in the Copilot app and CLI. Exercise the local article path
without an automatic Resolver preflight and verify the claimed functional
vault scope. The maintainer will assess whether the code path is traceable and
extensible; the DM does not need to understand its implementation. If that
slice is validated, the longer-term direction is an incremental
replacement of the other PowerShell runtime operations rather than a single
full rewrite.

The prompt threshold is a **target to measure**, not a proven capability.
If the MCP approach produces equal prompt counts, C# may still be worthwhile
for maintainability, but it must not be presented as a prompt reduction. #29
must compare this candidate with retaining or simplifying PowerShell and with
TypeScript, and provide a viable non-MCP alternative if MCP qualification is
unfavorable or unavailable.

[#27](https://github.com/sylvercode/dm-assistant/issues/27) qualifies MCP on
Windows before claiming client behavior. [#28](https://github.com/sylvercode/dm-assistant/issues/28)
tracks the representative native C# cycle; its scope must agree with the
decisions above. #29 should document the phased rollout and evidence-based
contingencies, resolve remaining technical questions, identify affected specs
and follow-up stories, and plan migration of useful session/lore tests without
assuming a full rewrite or permanent duplicate implementations.
