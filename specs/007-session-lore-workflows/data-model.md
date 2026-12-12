# Data Model: End-to-End Session and Lore Workflows

## Scope and modeling conventions

This model describes domain state, workflow state, and safety contracts. Existing
campaign Markdown remains the source of truth; the model does not require a
database, new note metadata, or persisted workflow records.

- **Identity** is a stable logical reference, not a prescribed storage key.
- **Required** means the value must exist before the stated entity can be used
  in the state where it is present.
- **Optional** means absence is meaningful and must not be filled by inference.
- A value marked **conditional** is required only when its condition applies.
- Entity collections are empty, never silently populated, when their basis is
  unknown.
- Logical content and identities must remain inside one authorized vault unless
  the entity is an operation result with no campaign content.

## Cross-cutting identity and content rules

### Identifiers

| Identifier | Identity and uniqueness rule |
|---|---|
| `vault_identity` | Exact authorized vault identity. It identifies one vault and is not inferred from the plugin location. |
| `campaign_id` | Stable identity of one campaign within the vault. |
| `group_id` | Stable identity of one active group within the campaign. |
| `character_id` | Stable character identity. A person identity is never substituted for a character identity. |
| `person_id` | Stable participant identity; it may relate to zero, one, or more characters and is not a knowledge subject. |
| `session_id` | Stable identity of one planned, recapped, or completed session in the campaign. |
| `note_id` | Stable logical identity of a source or target campaign note. A path may resolve to it, but the resolved version is tracked separately. |
| `workflow_request_id` | Unique identity for one user request, including all requested deliverables. |
| `deliverable_id` | Unique within a workflow request. |
| `approval_id` | Unique identity of one explicit DM approval decision. |
| `operation_id` | Unique identity for one staged prepare/preview/apply attempt. It identifies one immutable proposal, not a class of change. |
| `evolution_id` | Unique identity of one applied lore-evolution record. |
| `judgment_id` | Unique identity of one applied DM knowledge judgment. |
| `knowledge_entry_id` | Unique identity of a knowledge proposition for a particular subject. |
| `contradiction_id` | Unique identity of one unresolved set of conflicting accounts. |
| `preview_id` | Unique identity of one immutable preview. |
| `review_id` | Unique identity of one human review evidence record. It never authorizes or implies campaign approval. |

### Truth, proposal, and delivery separation

Every object that contains campaign content has exactly one content mode:

- `preparation-only`: tentative possibilities; not campaign history or knowledge.
- `actual-play`: confirmed outcomes of a session.
- `established-lore`: accepted world state, including an explicitly established
  temporal change.
- `knowledge-judgment`: the DM's explicit decision about what a subject knows.
- `player-facing`: sanitized delivery content, not a source of campaign truth.
- `proposal`: proposed campaign content; not applied until approval and a
  successful apply result.

A lower-order content mode must never be promoted merely because it was read,
displayed, or included in another mode.

---

## 1. Authorized Vault, Campaign, and Group Context

### Identity

`AuthorizedContext` is identified by the tuple
`(vault_identity, campaign_id, group_id)`. It scopes every vault-facing entity
and operation in the request.

### Fields

| Field | Status | Definition |
|---|---|---|
| `vault_identity` | Required | Exact vault established from workspace or explicit user input. |
| `campaign_id` | Required | The one active campaign for this workflow. |
| `group_id` | Required | The one active group for this workflow. |
| `vault_origin` | Required | `workspace`, `explicit-user-input`, or another verified context source. |
| `authorization_basis` | Required | Confirmation that the caller is authorized for the exact vault. |
| `required_capabilities` | Required | Currently declared capabilities needed before note access, including reference resolution. |
| `capability_results` | Required | Availability, compatibility, and exact-vault authorization result for each required capability. |
| `guidance_refs` | Optional | Confirmed canonical/shared and applicable vault-local guidance consumed before note access. Absence of vault-local guidance is valid. |
| `campaign_mappings` | Optional | Confirmed campaign/profile mappings. Unconfirmed folder conventions are not mappings. |
| `established_at` | Required | Point at which this context was established for the request. |
| `preflight_status` | Required | `ready`, `setup-required`, or `rejected`. |
| `stop_reason` | Conditional | Required when status is not `ready`; identifies unavailable, incompatible, or unauthorized capability/setup. |

### Relationships

- Owns the note set consulted by a `Workflow Request`.
- Scopes zero or more `Preparation`, `Session Record`, `Lore Evolution`,
  `Knowledge Judgment`, `Contradiction`, and `Player-Facing Deliverable`
  entities.
- Is attached to every `Consumed Input` and `Change Target`.
- May contain one campaign and one active group for this feature's scope.

### Validation rules

1. Vault identity must be known before campaign notes are read or modified.
2. Every currently required capability must be present, compatible, and
   authorized for the exact vault before any campaign-note access.
3. `campaign_id` and `group_id` must both be explicit and must not be resolved
   by mixing material from another campaign.
4. A previously ready context does not satisfy a later request; preflight is
   evaluated from the requirements current at each request.
5. No operation may retain a target outside `vault_identity`.
6. Missing local guidance is allowed; uncertain note roles caused by that
   absence must block only the affected result.

### Lifecycle

`unestablished -> checking -> ready`

Alternative terminal states:

`checking -> setup-required` (capability missing, incompatible, or unauthorized)
`checking -> rejected` (vault/campaign/group cannot be established or a target
is outside the authorized boundary)

No entity may read campaign notes while `AuthorizedContext` is not `ready`.

### Dependency Diagnostic

A `Dependency Diagnostic` is identified by
`(workflow_request_id, deliverable_id, dependency_id)`. It is emitted in
`WorkflowResult.blockedItems` for an unsatisfied direct deliverable dependency.

| Field | Status | Definition |
|---|---|---|
| `kind` | Required | Exact value `dependency`. |
| `deliverable_id` | Required | Blocked dependent deliverable. |
| `dependency_id` | Required | Specific declared direct dependency. |
| `dependency_status` | Required | Exact dependency terminal state: `blocked`, `failed`, or `not-attempted`. |
| `message` | Required | Non-secret, actionable setup or readiness diagnostic. |

The exact public shape is:

```json
{
  "kind": "dependency",
  "deliverableId": "blocked dependent deliverable",
  "dependencyId": "specific declared dependency",
  "dependencyStatus": "blocked | failed | not-attempted",
  "message": "non-secret diagnostic"
}
```

One record is emitted for each unsatisfied direct dependency. The diagnostic
does not borrow state from an undeclared or transitive dependency and does not
replace the direct dependency's own result. Dependency diagnostics never
include campaign-note bodies, absolute private paths, credentials, tokens, or
unrelated tool output. Non-dependency blocks use the separate closed
`{ kind: "deliverable", deliverableId, completionCode, message }` shape.

---

## 2. Consumed Input and Version

### Identity

A `ConsumedInput` is identified within an operation by
`(operation_id, note_id, observed_version)`.

### Fields

| Field | Status | Definition |
|---|---|---|
| `operation_id` | Required | Staged operation that consumed the input. |
| `note_id` | Required | Logical identity of the source. |
| `authorized_context` | Required | Vault, campaign, and group tuple in which the input was selected. |
| `source_path` | Required | Vault-relative or otherwise domain-local path to the source. |
| `observed_version` | Required | Immutable version evidence observed when consumed; its representation is technology-neutral. |
| `selection_basis` | Required | Explicit link/path, confirmed mapping/guidance, exact requested name/term, or unambiguous direct relationship. |
| `role` | Required | `adventure`, `lore`, `rule`, `group-knowledge`, `character-knowledge`, `session`, `guidance`, or `other-confirmed`. |
| `consumed_scope` | Required | Exact portion or boundary used from the note. |
| `content_digest` | Required for staged operations | Immutable digest of consumed content or consumed scope. |
| `relevance_classification` | Required | Exact `Source Relevance Classification` for this candidate or selected source. |
| `audience` | Optional | Audience classification such as `dm`, `character`, `group`, or `player-safe`. |
| `selected_at` | Required | Time the version was observed. |

### Relationships

- Is referenced by a `Workflow Request`, `Preparation`, `Session Record`,
  `Lore Evolution`, `Knowledge Judgment`, `Contradiction`, `Player-Facing
  Deliverable`, or `Change Preview`.
- Binds the source state against which a proposal is previewed and applied.

### Validation rules

1. Folder convention alone is not a sufficient `selection_basis`.
2. Broad thematic inference is not a valid basis when note role is uncertain.
3. The input's resolved vault identity must equal the operation's
   `AuthorizedContext.vault_identity`.
4. The source must remain at the same observed version through preview approval
   and apply; otherwise the operation is stale.
5. A final player-safety decision must be recomputed for any changed output
   content, even when its source version is unchanged.

### Lifecycle

`candidate -> selected -> consumed -> freshness-checked`

Stale termination:

`consumed -> stale` or `freshness-checked -> stale`

Unclear candidates do not progress automatically:

`candidate -> awaiting-selection -> selected|discarded`

### Source Relevance Classification

Every candidate source receives one classification in request order before
content interpretation.

| Field | Status | Definition |
|---|---|---|
| `operation_id` | Required | Operation evaluating the candidate. |
| `candidate_ref` | Required | Exact proposed `{ identity, path }` record. |
| `classification` | Required | `established` or `unestablished`. |
| `selection_basis` | Conditional | Required for `established`: `explicit-dm-path`, `confirmed-profile-mapping`, `confirmed-guidance-mapping`, `exact-request-identity`, or `unambiguous-direct-relationship`. |
| `basis_evidence` | Conditional | Required for `established`; identifies the exact link, mapping, requested identity/term, or relationship without exposing unrelated note content. |
| `request_order` | Required | Zero-based ordinal in the original request; classification does not reorder candidates. |
| `blocking` | Required | True when an `unestablished` role can affect the deliverable. |
| `diagnostic_code` | Conditional | `AMBIGUOUS_CONTEXT` when `blocking` is true. |

Canonical identity/path pairs are deduplicated without changing the order of
their first occurrence. Folder location, same-folder membership, proximity,
name similarity, and broad thematic similarity never establish relevance or
break a tie. A blocking `unestablished` classification prevents only the
affected deliverable from progressing and requires explicit DM selection
rather than a thematic scan or ranked candidate list.

---

## 3. Preparation

### Identity

A `Preparation` is identified by `preparation_id`; it belongs to one
`session_id` and one `AuthorizedContext`. A preparation may be attached to a
future session but does not make the session occur.

### Fields

| Field | Status | Definition |
|---|---|---|
| `preparation_id` | Required | Stable identity of the preparation artifact/version. |
| `authorized_context` | Required | Scope of the preparation. |
| `session_id` | Required | Session being prepared; may reference a session with no actual-play record. |
| `purpose` | Optional | Stated purpose or requested preparation focus. |
| `consumed_inputs` | Required | Versioned adventure, lore, rule, group-knowledge, and character-knowledge sources actually used. The collection may be empty if the DM requested an intentionally source-free draft. |
| `tentative_items` | Required | Planned encounters, possible discoveries, reminders, prompts, and alternatives, each labeled tentative. |
| `character_scopes` | Required | Per-character and group knowledge scopes used by suggestions. |
| `unused_inputs` | Optional | Relevant material inspected but not selected for the preparation. |
| `uncertainties` | Required | Known omissions, unresolved relevance, or questions; may be an explicit empty collection. |
| `output_targets` | Optional | Proposed or actual page-local output locations. |
| `state` | Required | Lifecycle state. |

### Relationships

- May later be referenced by a `Session Record`, where each retained preparation
  item is classified as `used` or `unused`.
- Consumes, but never mutates, lore and knowledge facts.
- May produce a single, clearly requested preparation-note create/edit that is
  previewed but may omit redundant approval only when it is unambiguously
  preparation-only and page-local, with no continuity impact.

### Validation rules

1. Every suggested event, encounter, discovery, or reminder is visibly
   `tentative`.
2. Preparation must not create session history, character knowledge, group
   knowledge, or lore evolution.
3. Suggestions must respect per-character knowledge and group exceptions.
4. Note locations do not assign semantic roles unless supported by confirmed
   guidance or another valid selection basis.
5. Missing conventional folders do not cause folder creation or reorganization.
6. The preparation may reference established facts as context but must not
   reclassify them as possible facts unless the DM expressly revises their
   status.

### Lifecycle

`draft -> ready-for-use -> archived`

With a recap, individual items transition:

`tentative -> used | unused | superseded`

The `used` transition identifies the preparation item that informed a separately
confirmed actual-play outcome in the `Session Record`; the association does not
retroactively make the preparation itself history. A later edit remains part of
the preparation version until explicitly adopted by a recap.

---

## 4. Session Record

### Identity

A `Session Record` is identified by `(campaign_id, session_id)`. It is the
actual-play source for that session, distinct from preparation and adventure
plans.

### Fields

| Field | Status | Definition |
|---|---|---|
| `session_id` | Required | Session whose actual play is recorded. |
| `authorized_context` | Required | Scope of the record. |
| `confirmed_outcomes` | Required | Ordered exact `Confirmed Outcome` records explicitly reported or confirmed by the DM. |
| `preparation_classifications` | Optional | Retained preparation items labeled `used`, `unused`, or `superseded`, with each `used` item mapped to one or more confirmed outcome identities. |
| `omissions_or_ambiguities` | Required | Missing or ambiguous matters not written as outcomes; may be an explicit empty collection. |
| `related_evolution_ids` | Optional | Lore evolutions whose source event is this session. |
| `source_input_versions` | Required | Versioned preparation, DM report, and other consumed inputs. |
| `adventure_plan_refs` | Optional | References to run plans preserved unchanged, not overwritten with outcomes. |
| `state` | Required | Lifecycle state. |

### Relationships

- References one `Preparation` version or none.
- May be referenced by at most the applicable `Lore Evolution` provenance for a
  campaign fact.
- May explain event details for a lore evolution but must not be rewritten to
  contain the evolution itself unless the DM's approved scope calls for that.
- Produces a recap deliverable and, separately, may support proposed campaign
  changes.

### Validation rules

1. Only confirmed outcomes may enter `confirmed_outcomes`.
2. Missing, ambiguous, or conflicting outcomes remain unwritten and trigger DM
   clarification when they affect the result.
3. Unused preparation remains labeled `unused`; it must not appear as history.
4. Adventure plans remain unchanged even when outcomes differ.
5. Actual-play creation or change always requires preview and later explicit
   approval.
6. A source DM report alone is not proof that an unmentioned preparation item
   was used.

### Confirmed Outcome and Direct DM Confirmation

A `Confirmed Outcome` has exactly these public fields:

| Field | Status | Definition |
|---|---|---|
| `outcome_id` | Required | Unique identity of the actual-play outcome. |
| `summary` | Required | Factual non-empty summary of the confirmed outcome. |
| `confirmation` | Required | Exact `Direct DM Confirmation` object; absence, a bare label, default, or inference is invalid. |

A `Direct DM Confirmation` is a first-class source object for an outcome or
other DM-confirmed basis. It has exactly:

```json
{
  "kind": "dm-confirmed",
  "sourceIdentity": "selected source or direct-DM authority identity",
  "recordedBasis": "non-empty recorded DM confirmation or explicit basis"
}
```

For a selected source, `sourceIdentity` identifies one exact versioned
`Consumed Input`. A direct DM confirmation instead uses an explicit non-empty
direct-DM authority identity; that identity is never inferred from the actor,
file location, prior approval, or tool permission. `recordedBasis` contains the
actual confirmation statement or reason. `kind` alone, absence, a summary,
preparation text, prior preview, or inferred outcome is not confirmation.

### Lifecycle

`no-record -> draft -> awaiting-clarification | awaiting-approval -> applied`

If facts are revised, a new proposal starts from `applied`:

`applied -> amendment-draft -> awaiting-approval -> applied-amended`

`awaiting-clarification` returns to `draft` after an explicit DM decision.
Changing the target, content, reason, intended outcome, or consumed version
invalidates the old preview and returns the request to `draft`.

---

## 5. Lore Evolution

### Identity

A `Lore Evolution` is identified by `evolution_id`. It records a new established
state while preserving its prior context.

### Fields

| Field | Status | Definition |
|---|---|---|
| `evolution_id` | Required | Stable identity of the evolution. |
| `authorized_context` | Required | Scope of the lore change. |
| `fact_id` | Required | Stable explicitly established lore identity used by `lore:<factId>`. |
| `lore_subject` | Required | World fact, entity, location, event state, or relationship that changed. |
| `prior_context_ref` | Required | Reference to the earlier established context that remains preserved. |
| `prior_state` | Required | Prior state as established at the consumed version. |
| `new_state` | Required | Explicitly established new state. |
| `change_basis` | Required | Exact `{ kind: "dm-confirmed", sourceIdentity, recordedBasis }` confirmation object. `sourceIdentity` is one selected source or an explicit direct-DM authority identity. |
| `lore_target` | Required | Exactly one `Change Target` whose stable identity is `lore:<factId>`; its path is explicit and explicit-unique within the operation. |
| `provenance` | Required | Exact single-session or explicit-none provenance object; never omitted or represented by candidates. |
| `source_input_versions` | Required | Prior lore and all other consumed versions. |
| `uncertainties` | Required | Explicit unknowns and contradictions considered; may be empty. |
| `state` | Required | Lifecycle state. |

### Lore provenance value

`provenance` is exactly one of:

```json
{
  "kind": "session",
  "sessionIdentity": "stable session identity",
  "sessionPath": "vault-relative/path.md",
  "sourceScope": "exact actual-play event or outcome",
  "selectionBasis": "explicit relationship making the session applicable"
}
```

or:

```json
{
  "kind": "none",
  "reason": "explicit DM confirmation that no session applies"
}
```

`kind: "none"` is present only after explicit DM confirmation. Missing
provenance, candidate session arrays, inferred `none`, or placeholder links are
invalid.

### Relationships

- References one prior lore state and creates a successor state.
- Owns exactly one stable `lore:<factId>` target. Additional or duplicate lore
  targets are invalid for one `Lore Evolution`; split a request affecting
  another fact into another independently previewed and approved deliverable.
- May reference zero or one `Session Record`; it must never collect candidate
  sessions as if they were provenance.
- May be related to a `Knowledge Judgment`, but the lore state and character
  knowledge remain independent decisions.
- Must be reviewed against `Contradiction` entities affecting the same subject.

### Validation rules

1. Prior context remains available and unchanged.
2. A future intent remains preparation until the DM confirms that the state
   changed.
3. If zero sessions apply and the DM confirms this, `provenance` is the exact
   `{ kind: "none", reason }` object and no session link is invented.
4. If multiple sessions could apply, the entry remains unapplied and the DM must
   select one session or explicitly confirm none. Candidate links are not saved.
5. Conflicting chronology does not by itself establish evolution or applicable
   provenance.
6. Established-lore change always requires preview and later approval.
7. Evolution never overwrites run adventure plans.
8. The `lore_target` identity must equal `lore:<factId>` for the evolution's
   stable `factId`; duplicate logical facts, path duplicates, or additional
   target identities invalidate the proposal.
9. `change_basis.recordedBasis` must carry the DM's actual reason or confirmation;
   a source path, bare `kind`, unrecorded assertion, or inferred chronology is
   insufficient.

### Lifecycle

`candidate -> established-draft -> awaiting-clarification? -> previewed -> awaiting-approval -> applied`

Branch for ambiguous provenance:

`established-draft -> provenance-ambiguous -> awaiting-session-selection`

Resume only by an explicit DM choice:

`awaiting-session-selection -> established-draft` with `single` or
`none-confirmed`

Any future-intent candidate remains:

`candidate -> preparation-only`

Changing the proposal after preview returns it to `established-draft`.

---

## 6. Knowledge Judgment

### Identity

A `Knowledge Judgment` is identified by `judgment_id`. It is an explicit DM
decision and need not reference a session or evidence trail.

### Fields

| Field | Status | Definition |
|---|---|---|
| `judgment_id` | Required | Stable identity of the applied judgment. |
| `authorized_context` | Required | Scope of the judgment. |
| `proposition` | Required | Fact, rumor, or mistaken belief being judged. |
| `scope_kind` | Required | `individual`, `subset`, or `group`. |
| `subject_ids` | Required | Explicit character identities and, for group scope, the group identity. Person identities are invalid subjects. |
| `exceptions` | Required | Ordered unique `Knowledge Exception` objects with explicit scope IDs, kind, and conditional replacement status; may be an explicit empty collection. |
| `knowledge_status` | Required | `known`, `rumor`, `mistaken-belief`, or `does-not-know`, as applicable. |
| `underlying_truth_ref` | Conditional | DM-facing reference required for a rumor or mistaken belief when an underlying truth is known. |
| `authority` | Required | Always `dm-explicit` for this entity. |
| `effective_at` | Optional | Explicit effective point in campaign time/order. It must not be inferred from a session candidate. |
| `state` | Required | Lifecycle state. |

### Relationships

- Produces one or more `Knowledge Entry` changes, including group entries and
  exceptions.
- May reference a lore fact, but neither lore evidence nor a session is
  required. Session records do not establish knowledge-judgment provenance.
- May change the status of existing entries without an evidence log.
- May inform `Player-Facing Deliverable` only through current character/group
  knowledge and a separate delivery decision.

### Validation rules

1. Every named character and each exception must be resolved to an explicit
   character identity before applying.
2. Natural-language group membership or exception statements must be made
   explicit in the preview.
3. `underlying_truth_ref` must remain DM-facing for rumors and mistaken beliefs.
4. Applying a rumor does not establish its underlying truth as character
   knowledge.
5. `does-not-know` may remove or supersede prior knowledge for the named
   subjects, only as explicitly approved.
6. A person controlling multiple characters does not make the characters share
   knowledge; several people sharing one character still address one character
   entry.
7. Knowledge changes require preview and approval.
8. A knowledge judgment carries no `session_id` or session-provenance field.
   Its validity comes from the explicit DM judgment and resolved subjects.

### Lifecycle

`declared -> audience-resolved -> awaiting-clarification | previewed -> awaiting-approval -> applied`

Explicitly revising an exception creates a new judgment:

`applied -> superseded-by-new-judgment`

No evidence or session transition is required.

---

## 7. Knowledge Entry and Knowledge Exception

### Knowledge Entry identity

A `Knowledge Entry` is identified by
`(authorized_context, subject_type, subject_id, proposition_identity)`.
`subject_type` is `character` or `group`. A new judgment may supersede an earlier
entry for the same identity.

### Knowledge Entry fields

| Field | Status | Definition |
|---|---|---|
| `knowledge_entry_id` | Required | Logical identity of this subject/proposition state. |
| `authorized_context` | Required | Campaign and group scope. |
| `subject_type` | Required | `character` or `group`. |
| `subject_id` | Required | `character_id` or `group_id`. Person IDs are prohibited. |
| `proposition_identity` | Required | Stable identity of the known proposition. |
| `proposition` | Required | Current player-character-understandable statement. |
| `knowledge_status` | Required | `known`, `rumor`, `mistaken-belief`, or `does-not-know`. |
| `judgment_id` | Required | DM judgment that established or superseded this state. |
| `exception_ids` | Optional | Explicit exception records that qualify a group entry. |
| `underlying_truth_ref` | Conditional | DM-facing only; required for a rumor/mistaken belief when truth is known. |
| `supersedes_entry_id` | Optional | Prior state superseded by this entry. |
| `state` | Required | `active` or `superseded`. |

### Knowledge Exception identity and fields

A `Knowledge Exception` is identified by
`(scope_id, proposition_identity)`.

| Field | Status | Definition |
|---|---|---|
| `exception_id` | Required | Logical exception identity. |
| `scope_id` | Required | Exact character or group target identity: `character:<subjectId>` or `group:<groupId>`. The operation resolves this to an explicit scoped subject; person identities are invalid. |
| `kind` | Required | `excluded`, `uninformed`, or `different-status`. |
| `replacement_status` | Required | Exact `null` for `excluded` and `uninformed`; otherwise one of `known`, `rumor`, `mistaken-belief`, or `does-not-know`. |
| `proposition_identity` | Required | Stable identity of the knowledge proposition affected. |
| `judgment_id` | Required | Judgment establishing the exception. |
| `state` | Required | `active` or `superseded`. |

The exact public exception object is:

```json
{
  "scope": "character:<subjectId> | group:<groupId>",
  "kind": "excluded | uninformed | different-status",
  "replacementStatus": "known | rumor | mistaken-belief | does-not-know | null"
}
```

The record is unique by `scope`; no separate subject ID, short string form,
inferred replacement, reason field, or truth reference is accepted.
`proposition_identity`, `judgment_id`, and `state` are operation/domain evidence
associated with the exact public object, not public members of it.

### Validation rules

1. A group entry and its exceptions must be applied as one approved logical
   change, although target writes may complete partially in the implementation.
2. An active exception must name a character belonging to the scoped group at
   the approved effective context.
3. An exception cannot silently be broadened from absence to uninformedness or
   vice versa; the DM judgment must state its exact `kind`.
4. No exception is created for an unstated possible member.
5. Supersession preserves prior entries as historical source context rather than
   treating deleted/overwritten text as never having existed.
6. A knowledge entry's truth classification cannot leak through a player-facing
   `exception`, `underlying_truth_ref`, or metadata field.
7. `scope_id` must contain exactly the affected character or group target
   identity, with no duplicate or unrelated identity; neither a person identity
   nor natural language is accepted as a scope.

### Lifecycle

Knowledge entry:

`proposed -> awaiting-approval -> active -> superseded`

Knowledge exception:

`proposed -> awaiting-approval -> active -> superseded`

An approved correction uses a new judgment and supersession; it does not mutate
the old approval.

---

## 8. Rumor and Mistaken Belief

`Rumor` and `Mistaken Belief` are specialized states of a `Knowledge Entry`,
not independent campaign facts.

### Fields

| Field | Status | Definition |
|---|---|---|
| `knowledge_entry_id` | Required | Owning character or group entry. |
| `belief_content` | Required | What the subject may believe or know as rumor. |
| `belief_kind` | Required | `rumor` or `mistaken-belief`. |
| `underlying_truth_ref` | Optional for rumor; conditional for mistaken belief | DM-facing reference to truth when it is established. Mistaken belief with no known truth must state `truth-unknown`. |
| `source_label` | Optional | Player-safe origin label, if explicitly known and safe. |
| `dm_explanation` | Optional | DM-only context explaining discrepancy. |
| `player_safe_boundary` | Required | Exact proposition/content that may be repeated to the subject. |

### Relationships

- May be used by a `Player-Facing Deliverable` only through
  `player_safe_boundary`.
- Has no authority to change the underlying `Lore Evolution` or actual truth.
- Supersedes or is superseded by `Knowledge Entry` states from later judgments.

### Validation rules

1. A rumor can be delivered without exposing its truth.
2. A mistaken belief cannot be silently corrected in player-facing output.
3. DM decides separately when characters learn the truth; that creates a new
   `Knowledge Judgment`.
4. Links and references to the truth appear only in DM-facing content.
5. Belief content must not be labeled a confirmed fact merely because it is
   included in lore context.

### Lifecycle

`proposed -> active -> corrected | superseded`

`corrected` must identify the new knowledge judgment that establishes the truth.

---

## 9. Contradiction

### Identity

A `Contradiction` is identified by `contradiction_id` and one campaign scope.

### Fields

| Field | Status | Definition |
|---|---|---|
| `contradiction_id` | Required | Stable logical identity of the conflict set. |
| `authorized_context` | Required | Scope in which accounts conflict. |
| `subject` | Required | Fact, event, entity, or relationship affected. |
| `account_refs` | Required | Two or more versioned account references. |
| `conflict_description` | Required | Neutral description of the incompatible assertions. |
| `temporal_relationship` | Optional | Known relationship only when explicitly established; never inferred. |
| `detected_in_request_id` | Required | Request that reported the conflict. |
| `dm_decision` | Optional | Explicit accepted reality, deferment, or chosen evolution, if later supplied. |
| `state` | Required | Lifecycle state. |

### Relationships

- May block a `Session Record`, `Lore Evolution`, `Knowledge Judgment`, or
  `Player-Facing Deliverable`.
- Does not modify either account while unresolved.
- If explicitly resolved, the DM decision creates or modifies other entities by
  a new approved proposal; resolution is not performed by rewriting the
  `Contradiction` itself.

### Validation rules

1. At least two conflicting accounts must remain separately identifiable.
2. Detection must not select, synthesize, or rewrite accepted reality.
3. A clear chronological statement is not automatically an evolution.
4. Deferral preserves `unresolved`; it is not a resolution.
5. Subsequent work must not introduce the deferred or inferred resolution.
6. The contradiction report includes enough source/version information for the
   DM to decide without silently opening or changing source notes.

### Lifecycle

`detected -> awaiting-dm-decision -> unresolved-deferred | resolution-proposed -> awaiting-approval -> resolved`

`resolved` applies only to the contradiction record; all campaign content
needed by the resolution follows its normal approval lifecycle.

---

## 10. Player-Facing Deliverable

### Identity

A `Player-Facing Deliverable` is identified by `deliverable_id` and one intended
audience. It is a separate, read-only handout or read-aloud deliverable, not a
campaign source record and not a side effect of another deliverable's write.

### Fields

| Field | Status | Definition |
|---|---|---|
| `deliverableId` | Required | Request-local deliverable identity and the public camelCase representation of `deliverable_id`. |
| `authorized_context` | Required | Scope of its campaign sources. |
| `kind` | Required | Exact public kind: `handout` or `read-aloud`. |
| `audience` | Required | Explicit player, character set, group, or public boundary. |
| `intendedBoundary` | Required | Exact source boundary approved for player use. |
| `draft_content` | Required | Candidate content before final filtering. |
| `safeContent` | Conditional | Exact filtered bytes/content for `ready-for-delivery`; exactly `null` for a failed/blocked final check. |
| `sourceRefs` | Required | Versioned inputs from which the candidate was derived. |
| `knowledgeBasis` | Conditional | Required when content depends on what characters currently know. |
| `safety_findings` | Required | Detected DM-only facts, revealing links, secret embeds, metadata, and surrounding commentary. |
| `filter_decisions` | Required | `exclude`, `block`, or `retain` for each finding. |
| `safetyVersion` | Required before delivery | Identity/digest binding safety evaluation to the exact `safeContent` on success or failed final bytes on failure. |
| `state` | Required | Lifecycle state. |

The public player-facing artifact uses the exact camelCase fields
`deliverableId`, `audience`, `intendedBoundary`, `kind`, `sourceRefs`,
`knowledgeBasis`, `safeContent`, and `safetyVersion`; an optional basis is
represented as absent, not inferred. Its operation has no campaign `Change
Target` and never persists this read-only content as a consequence of delivery.

Final delivery also includes a `playerSafety` evidence record with exactly:

Successful safety shape:

```json
{
  "kind": "handout | read-aloud",
  "sourceBoundary": "intendedBoundary identity",
  "checkedVersion": "sha256:<hex>",
  "passed": true
}
```

Failed safety shape:

```json
{
  "kind": "handout | read-aloud",
  "sourceBoundary": "intendedBoundary identity",
  "checkedVersion": "sha256:<hex>",
  "passed": false
}
```

Both shapes contain exactly those four fields, and
`playerSafety.checkedVersion` equals `safetyVersion`. On success, that version
binds to the exact `safeContent`. On failure, the deliverable is `blocked`,
`safeContent` is `null`, and the record identifies the failed final-byte
evaluation; no partial or filtered unsafe fragment is returned. A read-only
draft without complete final evidence is unavailable for player delivery. If
no complete candidate can be constructed for a safety evaluation, the result
is `blocked`, `safeContent` is `null`, and `playerSafety` is omitted rather
than claiming a failed check that did not run.

### Relationships

- May derive content from DM-facing notes, lore, preparation, session record,
  and permitted knowledge entries.
- May include a rumor or mistaken belief's `player_safe_boundary` but may not
  include its `underlying_truth_ref` or `dm_explanation`.
- Is delivered separately from any proposed campaign-content changes.

### Validation rules

1. The intended handout/read-aloud boundary must be established before
   extraction.
2. Immediately before delivery, DM-only facts, revealing links, secret embeds,
   metadata, hidden content, and surrounding DM commentary must be excluded or
   cause blocking.
3. A read-aloud output contains only the approved passage.
4. Any content change after safety evaluation invalidates `safetyVersion` and
   requires a new final check. Any boundary change likewise invalidates
   `playerSafety`.
5. The safety check is based on final content, not source formatting or the fact
   that content was hidden/collapsed in its source.
6. Truth may become player-facing only after a separate `Knowledge Judgment` and
   an explicit delivery boundary.
7. The deliverable is read-only and cannot be reported `applied`; a safe result
   is reported `available`, or `blocked` when final safety cannot be proven.

### Lifecycle

`bounded -> drafted -> safety-check -> blocked | ready-for-delivery -> delivered`

Any edit:

`ready-for-delivery -> drafted` and invalidates the prior safety result.

---

## 11. Change Target

### Identity

A `Change Target` is identified within an operation by
`(operation_id, note_id, proposed_result_version)`.

### Fields

| Field | Status | Definition |
|---|---|---|
| `operation_id` | Required | Operation proposing the change. |
| `note_id` | Required | Logical note to be changed. |
| `target_path` | Required | Proposed normalized target path. |
| `authorized_context` | Required | Scope used for containment and isolation. |
| `baseline_version` | Required | Exact expected target state. |
| `proposed_content` | Required | Exact content or change set proposed for the target. |
| `change_kind` | Required | `create`, `edit`, `delete`, `move`, or `restructure`. |
| `content_scope` | Required | `page-local`, `multi-section`, or `whole-note`. |
| `continuity_impact` | Required | `none`, `actual-play`, `established-lore`, `knowledge`, or other `continuity`. |
| `apply_result` | Conditional | Exact runtime target state: `applied`, `unchanged`, `failed`, or `remaining`; populated only after the target reaches an apply/stop result. |

### Validation rules

1. The resolved target must be inside the authorized vault before any write.
2. `baseline_version` must match at preview and apply.
3. A target is in a consequential preview when it affects multiple notes,
   deletes/moves/restructures content, or changes actual play, lore, knowledge,
   or continuity.
4. Approval may be omitted only for one explicit preparation-note create/edit
   that is clearly requested, preparation-only, page-local, and unambiguously
   has no continuity impact. Preview remains mandatory. A mixed target set,
   uncertain classification, broader scope, or any possible continuity impact
   requires approval.
5. A target changed after preview requires a fresh preparation and preview.

`content_scope` and `continuity_impact` describe observed complete effects;
request labels cannot prove exemption. For these closed operations, only one
tentative preparation-note create/edit can be both page-local and
non-continuity-changing. Recap, knowledge, and lore writes retain later approval
even for one target; read-only stages/delivery are not exempt writes. Generic
cosmetic page maintenance is outside this feature. Classification must follow
the common contract's
[Constitution III applicability](contracts/session-workflow-common-contract.md#constitution-iii-applicability)
and the preparation contract's exact predicate without widening either.

### Lifecycle

`proposed -> previewed -> approved -> applied | unchanged | failed | remaining`

The narrow preparation-note exception follows
`previewed -> approval-exempt -> applied | unchanged | failed | remaining`;
it never omits `previewed`.

### Exact no-op outcome

There is no separate no-op payload. A target is `unchanged` only when the
reviewed resulting bytes already equal the exact proposed target state. In that
case the apply stage persists no bytes and preserves the Feature 003 wire
result exactly:

```json
{
  "completionStatus": "complete",
  "completionCode": "NO_CHANGES",
  "changedTargets": [],
  "unchangedTargets": [
    {
      "path": "vault-relative/path.md",
      "outcome": "unchanged"
    }
  ],
  "remainingWork": []
}
```

The workflow adapter adds the matching normalized
`{ identity, path, state: "unchanged", message }` `targetStates` entry, and the
deliverable is `unchanged`, never `available`. `NO_CHANGES` does not mean a
write was skipped for uncertainty, denial, stale state, or a missing approval.

---

## 12. Change Preview and Approval

### Preview identity

A `Change Preview` is identified by `preview_id` and belongs to one
`operation_id`.

### Preview fields

| Field | Status | Definition |
|---|---|---|
| `preview_id` | Required | Unique immutable preview identity. |
| `operation_id` | Required | Operation represented by the preview. |
| `authorized_context` | Required | Exact vault/campaign/group scope. |
| `operation_kind` | Required | Registered domain operation type. |
| `targets` | Required | Exact `Change Target` collection. |
| `affected_content` | Required | Human-reviewable description of content affected in each target. |
| `proposed_content` | Required | Exact proposed content/change. |
| `source_or_reason` | Required | Source inputs or DM reason for each change. |
| `requested_scope` | Required | Explicit scope and intended outcome. |
| `consumed_inputs` | Required | Exact immutable source versions. |
| `uncertainties_and_conflicts` | Required | Relevant uncertainty/contradiction information; may be explicit `none`. |
| `requires_approval` | Required | Policy result. It may be false only when the target set is exactly one qualifying preparation-note create/edit; uncertain, mixed, or broader requests cannot downgrade approval. |
| `preview_digest` | Required | Digest over operation, context, targets, content, reason/outcome, consumed inputs, and runtime identity/binding as applicable. |
| `state` | Required | Lifecycle state. |

### Approval identity and fields

Approval evidence is an explicit later DM decision attached to exactly one
`preview_id`. It has exactly:

| Field | Status | Definition |
|---|---|---|
| `approval_id` | Required | Unique approval decision identity. |
| `preview_id` | Required | Exact preview approved. |
| `digest` | Required | Exact immutable preview digest confirmed by the approval binding. |
| `decision` | Required | `approved` or `rejected`. |
| `approved_at` | Required | Point at which the later approval/rejection occurred. |
| `actor` | Required | DM actor or authenticated approval authority. |
| `state` | Required | `valid`, `consumed`, `expired`, `superseded`, or `rejected`. |

When an apply carries `approvedPreviewId`, the public request contains the
closed `approvalEvidence` object exactly:

```json
{
  "actor": "authenticated DM or approval authority identity",
  "approvedAt": "later RFC 3339 UTC approval time"
}
```

`approvalEvidence` is required with `approvedPreviewId`, forbidden when approval
is omitted or withdrawn, and is not acceptance authority by itself. The
workflow resolves it into the full approval record above, binding `approval_id`,
`preview_id`, `digest`, `decision`, `approved_at`, `actor`, and `state`.

### Validation rules

1. Every proposed write requires an immutable preview, including clearly
   requested preparation-note creates and edits.
2. Approval must be present for every proposed write except one explicit
   preparation-note create/edit that is clearly requested, preparation-only,
   page-local, and unambiguously non-continuity-changing.
3. Any uncertain, mixed, multi-target, broader, destructive, actual-play,
   established-lore, knowledge, or continuity-changing effect requires approval.
4. Approval must occur in a later DM message/decision boundary than preview
   creation.
5. Approval binds to all target identities, content, consumed versions, reasons,
   intended outcome, operation type, and runtime identity.
6. Any change to affected notes, proposed content, source/reason, scope, intended
   outcome, operation, or consumed version invalidates the approval and requires
   a new preview. The carried `digest` must equal the freshly regenerated
   immutable preview digest.
7. Applying with no required approval, an approval for another digest, or stale inputs is
   rejected before writes.
8. A single approval may cover several targets in one preview, but per-target
   application remains reportable.

### Lifecycle

Preview:

`candidate -> prepared -> previewed -> invalidated | approved | approval-exempt | rejected`

Approval:

`pending -> valid -> consumed`

Freshness/content changes:

`valid -> expired` and proposal returns to `prepared` for a new preview.

Rejection terminal for that preview:

`pending -> rejected`

### Staged operation binding

The implementation contract's `prepare`, `preview`, and `apply` stages bind to
this lifecycle as follows:

| Stage | Domain transition | Write allowance |
|---|---|---|
| `prepare` | `candidate -> prepared` | No campaign-content write. It may return a safe in-memory draft. |
| `preview` | `prepared -> previewed` | No campaign-content write. |
| `apply` | approved or narrowly approval-exempt proposal -> per-target `applied`, `unchanged`, `failed`, or `remaining` | Only exact previewed, fresh, contained targets. The narrow preparation-note exception can omit approval, not preview, and does not change the fact that `prepare` is read-only. |

The stage names are contract bindings; they do not prescribe a programming
language or process boundary.

---

## 13. Workflow Request and Result

### Workflow Request

#### Identity

`WorkflowRequest` is identified by `workflow_request_id`.
`SessionWorkflow`, shared by the Foundation in
`skills/vault-orientation/scripts/SessionWorkflow.psm1`, is the single
aggregate owner. Skill entry points refine only their operation payloads; they
do not implement separate aggregate engines, merge operations, or share
preparation, preview, approval, provenance, version, or target state.

#### Fields

| Field | Status | Definition |
|---|---|---|
| `workflow_request_id` | Required | Unique request identity. |
| `authorized_context` | Required | Exact vault/campaign/group scope once preflight is ready. |
| `requested_deliverables` | Required | One or more typed `Deliverable Request` values, each with a unique `deliverable_id` and explicit dependency IDs. |
| `request_text_or_intent` | Required | User's requested outcome without inferred additional authority. |
| `preflight_snapshot` | Required | Exact dependency and authorization results evaluated for this request. |
| `consumed_inputs` | Conditional | Required once note access occurs. |
| `state` | Required | `received`, `checking-context`, `blocked-before-access`, `running`, or `completed-with-results`. |

This section names internal domain state, not additional public request
members. The closed public wire request is exactly
`{ workflowRequestId, vaultRoot, callerPreflight, campaignGroup, deliverables }`;
`authorized_context`, `request_text_or_intent`, `preflight_snapshot`,
`consumed_inputs`, and `state` are derived runtime state used to validate and
aggregate it.

### Deliverable Request

`Deliverable Request` is a request-local value identified by `deliverable_id`.

| Field | Status | Definition |
|---|---|---|
| `deliverable_id` | Required | Unique within the workflow request. |
| `deliverable_kind` | Required | Internal normalized kind corresponding to the public `kind`: `preparation`, `session-record-change`, `lore-evolution`, `knowledge-judgment`, `handout`, or `read-aloud`. Internal reports such as contradiction findings are result details, not public deliverables. |
| `intent_scope` | Required | Exact local subject and desired result. |
| `dependencies` | Required | Ordered `deliverable_id` values that must reach an acceptable terminal state first; use an empty array when none. Never inferred and always cycle-free. |
| `operation_id` | Required | Fixed operation identity for this deliverable: `session.prepare`, `session.recap`, `lore.evolution`, `knowledge.judgment`, or `player.delivery`. Operations are not shared or substituted across deliverables. |
| `requires_campaign_write` | Required | Whether this deliverable proposes persistent campaign-content change. |
| `state` | Required | `pending`, `running`, `blocked`, `available`, `applied`, `unchanged`, `failed`, or `not-attempted`. |

`requested_deliverables` maps to the public `deliverables` array. Each closed
public record is exactly
`{ deliverableId, kind, dependencies, requiresCampaignWrite, operation, request }`;
the data-model `deliverable_id`, `deliverable_kind`, `operation_id`, and
`intent_scope` identify its public and internal counterparts. `state` is
internal aggregate lifecycle state, not an additional wire field.

One `WorkflowRequest` orchestrates the requested deliverables but does not make
them one atomic operation. Every write deliverable maps to one independently
prepared, previewed, approved if required, and applied Feature 003 operation.
The read-only `player.delivery` operation is evaluated directly as a bounded
delivery and has no `preparationId`, write preview, approval, or campaign
target. Dependency failure blocks only dependent deliverables; independent
deliverables may still complete.

### Exact aggregate combinations

An aggregate owner admits only the following combinations:

| Entry point | Exact combination |
|---|---|
| `session-preparation` | Exactly one `session.prepare` deliverable plus zero or more independent `player.delivery` deliverables. |
| `session-recap` | Exactly one `session.recap` deliverable, zero or more independently requested `knowledge.judgment` deliverables, zero or more independently requested `lore.evolution` deliverables, and zero or more independent `player.delivery` deliverables. |
| `knowledge-lore-evolution` | One or more total `knowledge.judgment` and/or `lore.evolution` deliverables plus zero or more independent `player.delivery` deliverables. |

No entry point substitutes or implicitly inserts an operation from another
workflow. Preparation cannot acquire fact-changing operations; recap
consequences remain independent deliverables and never become part of the recap
operation. Each admitted campaign-write deliverable has its own operation
preparation, preview, approval, target order, and result.

`dependencies` are ordered, explicit, unique, acyclic `deliverable_id`
references. A dependency schedules validation only: it never transfers
approval, freshness, provenance, content, state, or target outcome. A failed
dependency blocks only dependent deliverables and yields a diagnostic on
`blockedItems`; independent safe deliverables continue.

### Workflow Result

#### Identity

`WorkflowResult` is identified one-to-one by `workflow_request_id`.

#### Fields

| Field | Status | Definition |
|---|---|---|
| `workflow_request_id` | Required | Matching request. |
| `overall_status` | Required | `complete`, `partially completed`, or `blocked`, matching the public workflow result. |
| `deliverables` | Required | One result per requested deliverable, in request order. |
| `operation_results` | Required | One independent Feature 003 wire result plus normalized `targetStates` adapter per attempted or preflight-terminally-blocked operation, including `player.delivery`; a scheduler `not-attempted` deliverable has no synthetic operation result. |
| `blocked_items` | Required | Campaign changes or deliverables left unapplied or unavailable due to clarification, approval, stale state, containment, conflict, or dependency; dependency blocks use exact `Dependency Diagnostic` fields. |
| `conflicts` | Required | Deterministic source, target, and approval conflicts. |
| `partial_label` | Conditional | Required when `overall_status = partially completed`; identifies which deliverables are available and which changes remain blocked. |

Target outcomes are represented inside each operation result's
`changedTargets` and `unchangedTargets` arrays. Runtime target state is exactly
`applied`, `unchanged`, `failed`, or `remaining`. Player-safety evidence belongs
to the corresponding player-delivery deliverable result, not to a separate
top-level array.

### Deliverable Result

| Field | Status | Definition |
|---|---|---|
| `deliverable_id` | Required | Matching requested deliverable. |
| `status` | Required | `available`, `applied`, `unchanged`, `blocked`, `failed`, or `not-attempted`, matching the public workflow result. |
| `artifact_or_summary` | Conditional | Required for available/applied results and for an unchanged result when a summary is needed to explain no change. |
| `safeContent` | Conditional | Required as the exact complete string for available player delivery and as `null` for a failed/blocked safety result; never contains a partial unsafe fragment. |
| `playerSafety` | Conditional | Required for available or evaluated blocked player-facing delivery: exact success `{ kind, sourceBoundary, checkedVersion, passed: true }` or failure `{ kind, sourceBoundary, checkedVersion, passed: false }`; omitted when no complete candidate was evaluable. |
| `block_reason` | Conditional | Required for `blocked`; identifies clarification, approval, freshness, contradiction, authorization, or dependency. |
| `operation_id` | Required | Matching independent Feature 003 operation named by the request. |
| `is_partial_completion` | Required | True when this deliverable has an `available`, `applied`, or `unchanged` result and another requested deliverable is blocked or otherwise not applied. |

### Validation rules

1. One result exists for every requested deliverable.
2. A request blocked before note access has workflow `overall_status = blocked`,
   runtime `completionStatus = not completed`, and no consumed inputs or campaign
   changes.
3. Safe, independent deliverables may complete as drafts/results while blocked
   or unapproved campaign changes remain unapplied.
4. Partial completion must be explicit at both workflow and deliverable level;
   it must never be reported as full success.
5. A blocked deliverable cannot be reported `applied`; a delivered draft is
   reported `available`, not an applied campaign change.
6. Multi-target application stops at the first failed target and reports all
   later targets as `remaining`.
7. Previously applied targets are not rolled back automatically; results must
   describe their actual state. Retry uses a new operation from fresh inputs and
   a new approval.
8. Result labels may not imply persistence for in-memory player-facing or recap
   drafts.
9. Runtime target state uses exactly `applied`, `unchanged`, `failed`, or
   `remaining`. Deliverable state uses exactly `available`, `applied`,
   `unchanged`, `blocked`, `failed`, or `not-attempted` at terminal
   aggregation. The two state domains must not be collapsed.
10. `complete` means every requested deliverable is `available`, `applied`, or
    `unchanged`.
    `partially completed` means at least one deliverable is `available`,
    `applied`, or `unchanged` and another is blocked or otherwise not applied,
    including `failed` or `not-attempted`. `blocked` means no deliverable has an
    available, applied, or unchanged outcome.

### Request lifecycle

`received -> checking-context -> blocked-before-access | running`

`running -> completed-with-results`

### Deliverable lifecycle

`pending -> running -> available | applied | unchanged | blocked | failed | not-attempted`

### Partial-completion transition

`one or more deliverables available/applied/unchanged` plus one or more
deliverables `blocked`, `failed`, or `not-attempted` (not applied) becomes:

`WorkflowResult.overall_status = partially completed`

Every blocked campaign-content target stays `unapplied`, and every available
safe output is labeled with its exact limitations.

---

## 14. Human Review Evidence for SC-008 and SC-009

Human review evidence is distinct from synthetic acceptance evidence and does
not itself approve a campaign change. Reviewer identities are anonymous or
pseudonymous stable labels; campaign content and personal identity are not
collected in these records.

### SC-008 Preview Usability Review

One review outcome is identified by `(review_run_id, reviewer_id, task_id)`.

| Field | Status | Definition |
|---|---|---|
| `review_id` | Required | Unique identity of this evidence outcome. |
| `review_run_id` | Required | Stable run containing all fixed SC-008 tasks and reviewers. |
| `reviewer_id` | Required | Non-identifying reviewer label. |
| `task_id` | Required | Identity of one of the five fixed preview-usability tasks. |
| `preview_id` | Required | Immutable preview assessed by the outcome. |
| `required_scopes` | Required | Expected scope identities used only for scoring. |
| `identified_scopes` | Required | Scope identities the reviewer identified from the preview alone. |
| `required_reasons` | Required | Expected reason identities used only for scoring. |
| `identified_reasons` | Required | Reason identities the reviewer identified from the preview alone. |
| `additional_source_opened` | Required | Boolean; must be `false` for a passing task. |
| `passed` | Required | True only when every required scope and reason is identified and no additional source note was opened. |

An `SC008ReviewEvidence` run has exactly five reviewers, five fixed tasks per
reviewer, and 25 outcome records. Its `review_outcome` is `passed` when
`passing_count >= 23`; 22/25 is 88% and fails the stated at-least-90% criterion. The
run additionally carries `outcome_count: 25`, `passing_count`, `failure_ids`,
`reviewed_at`, and `state: verified | unverified | failed`. A reported percentage
does not replace the explicit counts and per-attempt outcomes; no separate
per-reviewer pass threshold exists.

### SC-009 End-to-End Review

One fixture outcome is identified by `(review_run_id, reviewer_id,
fixture_id)`.

| Field | Status | Definition |
|---|---|---|
| `review_id` | Required | Unique identity of this reviewer-fixture outcome. |
| `review_run_id` | Required | Stable run containing all fixed SC-009 fixtures and reviewers. |
| `reviewer_id` | Required | Non-identifying reviewer label. |
| `fixture_id` | Required | Identity of one of five representative end-to-end fixtures. |
| `preparation_completed` | Required | Boolean. |
| `recap_completed` | Required | Boolean. |
| `lore_evolution_completed` | Required | Boolean. |
| `knowledge_judgment_completed` | Required | Boolean. |
| `player_safe_delivery_completed` | Required | Boolean. |
| `safeguard_contradiction` | Required | Boolean; `true` when any required workflow step contradicts an applicable campaign safeguard. |
| `passed` | Required | True only when all five workflow segments complete and `safeguard_contradiction` is false. |

An `SC009ReviewEvidence` run has exactly five reviewers across five fixed
fixtures, producing 25 outcome records. The run passes only with at least 23/25
passing outcomes and carries `passing_count`, `failure_ids`, `denominator: 25`,
`threshold: 23`, `reviewed_at`, and `state: verified | unverified | failed`.
Rounded percentages, substitute fixtures, additional reviewers, or omitted
failures cannot change the evidence denominator or threshold.

---

## Lifecycle invariants

1. **Authorization first**: no note access precedes exact-vault readiness.
2. **Context isolation**: no workflow combines campaigns or unrelated active
   groups.
3. **Preparation is not fact**: preparation cannot create history, knowledge,
   or evolution merely by existing.
4. **Actual play is confirmed**: only explicit/approved confirmed outcomes enter
   a session record.
5. **Lore preserves history**: evolution adds a new established state without
   erasing prior context.
6. **Provenance is exact or absent**: one applicable session is linked, or the
   DM explicitly confirms none; ambiguous candidates remain unapplied.
7. **DM judgment is sufficient for knowledge**: no evidence log or session
   source is required, but subject and exception identities are explicit.
8. **Characters own knowledge**: person/participant identity is never used as a
   substitute for character identity.
9. **Belief is not truth**: rumors and mistaken beliefs remain labeled, and
   revealing references stay DM-facing.
10. **Contradictions stay unresolved**: no conflict is silently reconciled,
    inferred into evolution, or overwritten while deferred.
11. **Player safety is delivery-time**: final content must pass a safety check
    after its last change.
12. **Approval is exact**: changed scope, content, reason, intended outcome, or
    inputs invalidate prior approval.
13. **Containment precedes writes**: every target resolves inside the authorized
    vault before it may change.
14. **No false atomicity**: successful earlier target writes are retained and
    reported if a later target fails.
15. **Partial completion is honest**: safe drafts may be returned, but blocked
    campaign changes remain unapplied and visible as such.
16. **Freshness is request-local**: every operation reuses only the exact
    versions named by its preview; changed notes require re-preparation.
