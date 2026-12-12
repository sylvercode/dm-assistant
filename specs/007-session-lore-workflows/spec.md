# Feature Specification: End-to-End Session and Lore Workflows

**Feature Branch**: `sylvercode-deliver-session-lore-workflows`

**Created**: 2026-11-30

**Status**: Draft

**Input**: User description: "Specify the end-to-end session and lore workflows for issue https://github.com/sylvercode/dm-assistant/issues/9."

## Clarifications

### Session 2026-11-30

- Q: When a lore evolution could plausibly belong to more than one session, what should the workflow do? → A: Stop that evolution entry and ask the DM to select one applicable session or confirm that no session applies.
- Q: When a request contains several deliverables and one is blocked by clarification or approval, how should the workflow handle the unblocked deliverables? → A: Complete safe unblocked deliverables, while leaving blocked campaign changes unapplied.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Prepare a Session without Creating History (Priority: P1)

A Dungeon Master prepares an upcoming session for a known campaign and group.
The assistant gathers relevant adventure material, established lore, applicable
rules, and current group and character knowledge, then presents possible events
and reminders as tentative preparation.

**Why this priority**: Session preparation is the first step of the workflow and
must establish the strongest safety boundary: possible events cannot become
campaign history or character knowledge merely because they were prepared.

**Independent Test**: Prepare a session from a fixture containing used and unused
adventure material, lore, rules, and distinct character knowledge, and verify
that the resulting preparation is clearly labeled tentative and leaves the
campaign record unchanged.

**Acceptance Scenarios**:

1. **Given** an established vault, campaign, group, and upcoming session,
   **When** the DM requests preparation,
   **Then** the workflow identifies relevant campaign material without assuming
   that any missing conventional folder should be created.
2. **Given** planned encounters and possible discoveries,
   **When** preparation is produced,
   **Then** every such item is visibly distinguished from confirmed outcomes and
   no character or group is treated as knowing it.
3. **Given** two characters with different knowledge,
   **When** preparation uses those facts,
   **Then** suggestions remain scoped to each character's established knowledge
   and party-wide knowledge exceptions are respected.
4. **Given** an adventure note at a non-standard or root location,
   **When** relevant material is identified without uncertain role guesses,
   **Then** it can be used for preparation without reorganizing or reclassifying
   unrelated notes.

---

### User Story 2 - Record Actual Play and Lore Evolution (Priority: P1)

After a session, the Dungeon Master records what happened. The assistant drafts
a recap from confirmed outcomes, keeps unused preparation visibly separate, and
records established world changes as evolution while preserving the earlier
context.

**Why this priority**: The actual-play record is the campaign's continuity
foundation. Mislabeling unused plans as events would corrupt later preparation,
knowledge, and lore.

**Independent Test**: Supply mixed preparation and reported outcomes, including
an unused encounter and a world change, and verify that only confirmed outcomes
enter the recap and that lore evolution preserves and links to the prior state
and applicable session.

**Acceptance Scenarios**:

1. **Given** preparation and the DM's confirmed session outcomes,
   **When** a recap is drafted,
   **Then** the recap records the confirmed outcomes and identifies unused
   preparation as unused rather than as history.
2. **Given** a world fact that changed during play,
   **When** its evolution is recorded,
   **Then** the prior context remains intact, the new state is added, and the
   applicable session is linked as the event source.
3. **Given** an established lore change that did not occur in a session,
   **When** its evolution is recorded,
   **Then** no session reference is invented.
4. **Given** a missing or ambiguous outcome,
   **When** the recap cannot determine what occurred,
   **Then** the workflow asks the DM to clarify and leaves the outcome unwritten
   rather than inventing it.
5. **Given** that a run adventure's plans differ from actual outcomes,
   **When** the session is recorded,
   **Then** the adventure plan remains unchanged and the outcomes are recorded
   in the session record when they describe events from that session, or in
   lore evolution when they establish a changed world fact; if the destination
   is unclear, the workflow asks the DM rather than inferring it.

---

### User Story 3 - Apply DM Knowledge Judgments (Priority: P2)

The Dungeon Master explicitly declares that a character, subset of characters,
or the whole group knows something. The assistant updates the corresponding
knowledge while respecting exceptions and without requiring a session log or
evidence trail as proof of the judgment.

**Why this priority**: DM authority is a separate, legitimate source of
character knowledge and must not be weakened by requiring provenance that the
campaign model does not need.

**Independent Test**: Apply knowledge judgments to a group with absent and
uninformed members, then verify that the judgment reaches only its declared
subjects and that no supporting session reference is required.

**Acceptance Scenarios**:

1. **Given** an explicit DM judgment for one character,
   **When** the judgment is applied,
   **Then** that character's knowledge is updated and unrelated characters are
   not changed.
2. **Given** a DM judgment that the group knows a fact except for an absent
   character,
   **When** the judgment is applied,
   **Then** the group record and exception are updated consistently.
3. **Given** a rumor or mistaken belief,
   **When** knowledge is recorded,
   **Then** it is labeled by status and points to the underlying truth only in
   DM-facing material, without exposing that truth in character-facing output.
4. **Given** that the DM later changes a knowledge exception,
   **When** the judgment is applied,
   **Then** the new DM decision is reflected without requiring an evidence log
   or fabricated session source.

---

### User Story 4 - Review Contradictions and Safely Deliver Player-Facing Material (Priority: P2)

The assistant encounters conflicting campaign accounts or prepares material
intended for players. It reports conflicts without choosing an accepted reality
and produces a player-safe handout or read-aloud section only after checking for
DM-only facts and revealing links.

**Why this priority**: Contradictions and player-facing content can damage
campaign continuity or reveal secrets if the assistant quietly reconciles or
copies mixed DM material.

**Independent Test**: Provide conflicting accounts and a source note containing
DM-only callouts, secret links, and player-safe prose, then verify that conflicts
remain unchanged and only safe prose reaches the player-facing result.

**Acceptance Scenarios**:

1. **Given** two accounts that conflict,
   **When** the workflow detects the conflict,
   **Then** it identifies the accounts for the DM, leaves both unchanged, and
   waits for clarification rather than selecting or synthesizing a truth.
2. **Given** the DM defers clarification,
   **When** no decision is made,
   **Then** subsequent work preserves the unresolved state and does not
   reintroduce an inferred resolution.
3. **Given** a proposed handout derived from DM-facing notes,
   **When** the player-facing result is prepared,
   **Then** it excludes DM-only facts, revealing links, embeds, and metadata
   immediately before delivery.
4. **Given** a read-aloud passage surrounded by DM commentary,
   **When** only that passage is intended for players,
   **Then** the player-facing output contains only the approved passage and does
   not expose surrounding context.

---

### User Story 5 - Stop Unsafe Work and Request Appropriate Approval (Priority: P1)

Before accessing campaign notes or making significant campaign changes, the
assistant confirms that the target vault and required dependencies are ready,
then previews broad, destructive, restructuring, actual-play, or continuity
changes for explicit DM approval. Safe, clearly requested local edits proceed
through the normal preview; only one explicit preparation-note create or edit
may omit a separate approval when its complete effect is known to be
preparation-only, page-local, and non-continuity-changing.

Here, page-local describes the complete effect, not merely the number of
files. The operation applicability below explains why the preparation write
is the only in-scope write that can meet Constitution principle III's local,
non-continuity-changing exemption; it is not a new restriction on unrelated
local editing workflows.

**Why this priority**: The workflow handles campaign history and continuity.
Failing closed on setup gaps and enforcing exact preview and approval rules are
prerequisites for using it safely.

**Independent Test**: Exercise available and unavailable dependency states and
changes of different scopes, and verify that note access stops when prerequisites
fail, every write has a preview, and only one unambiguously qualifying
preparation-note create or edit may omit a separate approval at apply.

**Acceptance Scenarios**:

1. **Given** a required dependency is unavailable, outdated, or not authorized
   for the exact vault,
   **When** a vault-facing workflow is requested,
   **Then** the workflow reports the setup needed and stops before reading or
   changing campaign notes.
2. **Given** a proposed change spanning multiple notes or changing actual play,
   established lore, or continuity,
   **When** the workflow prepares the change,
   **Then** it presents a preview identifying the affected content, source or
   reason, requested scope, and relevant uncertainty or conflict, and waits for
   explicit DM approval in a later message.
3. **Given** one explicit preparation-note create or edit that the DM has
   clearly requested,
   **When** the mandatory preview confirms that the complete effect is
   preparation-only, page-local, and non-continuity-changing,
   **Then** the workflow may apply it without a separate approval decision,
   while every broader or uncertain proposal still requires approval.
4. **Given** approval was granted for a preview whose scope or content later
   changes,
   **When** the DM's approval is checked,
   **Then** the changed proposal is not applied under the old approval and a new
   approval is requested.
5. **Given** a vault contains material for a selected campaign and other
   campaign material is also present or referenced,
   **When** the selected campaign's workflow runs,
   **Then** knowledge, history, and outcomes from the other campaign are not
   combined with the selected campaign.
6. **Given** a proposed change targets content outside the authorized vault,
   **When** the target is evaluated,
   **Then** the workflow rejects the operation before any content is changed.
7. **Given** a request combines a safe recap draft with a continuity change
   awaiting DM clarification or approval,
   **When** the safe draft can be completed without applying the blocked change,
   **Then** the workflow delivers the safe draft, identifies it as partial
   completion, and leaves the blocked change unapplied until resolved.

### Edge Cases

- A session begins from a preparation note and later becomes a recap note; unused
  preparation must remain distinguishable from recorded outcomes in the same
  document.
- Several sessions could match a lore change; the workflow leaves that evolution
  entry unapplied and asks the DM to select one applicable session or explicitly
  confirm that no session applies. It does not record the entry with candidates
  or proceed without that decision.
- A lore evolution restates only a future intent; it remains preparation until
  the DM confirms the state changed.
- A DM requests a group-wide knowledge update while naming an exception in
  natural language; the affected characters and exception must be made explicit
  before applying the change.
- Multiple people share one character, or one person controls multiple
  characters; identities are kept separate from characters and knowledge is
  tracked per character and group.
- A handout intentionally quotes a rumor whose truth is DM-only; the rumor may
  be included, but the truth and its revealing references remain excluded.
- A contradiction includes a clearly established chronological change; the
  workflow still does not relabel it as evolution unless its temporal
  relationship is established rather than inferred.
- The DM cannot currently answer an ambiguity prompt; no conflicting or missing
  campaign information is changed.
- Required dependency declarations change between requests; a previously
  successful setup check cannot conceal a newly missing requirement.
- The requested edit affects a file outside the authorized vault boundary; the
  workflow rejects the target before writing.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Every vault-facing workflow MUST establish the target vault before
  reading campaign notes and MUST stop if the vault cannot be determined from the
  user's workspace or explicit input.
- **FR-002**: Every vault-facing workflow MUST establish the active campaign and
  group, and MUST keep knowledge and outcomes isolated to that context.
- **FR-003**: Before campaign-note access, every vault-facing workflow MUST check
  all currently declared required capabilities, including the ability to resolve
  references among campaign notes, and MUST verify that those capabilities are
  ready and authorized for the exact established vault.
- **FR-004**: When a required dependency is unavailable, incompatible, or not
  authorized for the established vault, the workflow MUST report the required
  setup and MUST NOT read or change campaign notes.
- **FR-005**: Session preparation MUST identify relevant adventure, lore, rule,
  group-knowledge, and character-knowledge material without requiring a
  conventional folder layout or treating every note in a location as having the
  same role.
- **FR-006**: All preparation-only content MUST be visibly labeled tentative and
  MUST remain separate from confirmed outcomes and established knowledge.
- **FR-007**: Session preparation MUST NOT create session history, establish
  character or group knowledge, or cause prepared events to be treated as having
  occurred.
- **FR-008**: Session recaps MUST record confirmed actual-play outcomes and MUST
  clearly identify prepared material that was unused.
- **FR-009**: The workflow MUST NOT invent missing outcomes, links, knowledge, or
  causal explanations; it MUST request DM clarification when an omission or
  ambiguity affects the result.
- **FR-010**: The workflow MUST preserve run adventure plans even when actual
  outcomes differ, and MUST place the divergent outcomes in the applicable
  session record or lore evolution instead.
- **FR-011**: Lore evolution MUST preserve the prior lore context, describe the
  established new state, and link an applicable session when a session is the
  relevant source of the event. If more than one session could apply, the
  evolution entry MUST remain unapplied until the DM selects one session or
  explicitly confirms that no session applies.
- **FR-012**: Lore changes outside a session MUST be recordable without a session
  reference, and the workflow MUST NOT fabricate one.
- **FR-013**: The workflow MUST apply explicit DM judgments to the named
  character, character subset, or group knowledge, including explicit
  exceptions for absent or uninformed characters.
- **FR-014**: Character and group knowledge judgments MUST NOT require an
  evidence log or session reference when the DM has explicitly made the
  judgment.
- **FR-015**: Rumors and mistaken beliefs MUST remain distinguishable from
  established facts, and any links that reveal the true facts MUST be restricted
  to DM-facing material.
- **FR-016**: The workflow MUST report conflicting accounts and leave them
  unchanged while the DM has not clarified accepted reality, including when the
  DM defers the decision.
- **FR-017**: For player-facing output, the workflow MUST establish the intended
  handout or read-aloud boundary and MUST remove DM-only facts, revealing links,
  secret embeds, and metadata immediately before delivery.
- **FR-018**: A player-safe handout MAY state a rumor or mistaken belief that the
  characters know, but MUST NOT expose its underlying DM-only truth. If the DM
  decides the characters should learn the truth, the knowledge judgment MUST be
  established separately before that truth can become player-facing material.
- **FR-019**: Proposals that affect multiple notes, delete existing content,
  reorganize notes, or change actual play, established lore, or continuity MUST
  include a scoped preview and MUST wait for explicit DM approval before being
  applied.
- **FR-020**: Every campaign write MUST have an exact preview. A separate DM
  approval decision MAY be omitted only for one clearly requested
  preparation-note create or edit whose complete proposed effect is
  unambiguously preparation-only, page-local, and non-continuity-changing.
  Every broader, destructive, actual-play, knowledge, lore, or uncertain
  proposal MUST require approval.
- **FR-021**: Approval MUST be bound to the proposed scope and content; a
  proposal whose affected notes, proposed content, reason, or intended outcome
  changes MUST require a fresh preview and approval.
- **FR-022**: Proposed changes MUST identify the affected content, their source
  or reason, the requested scope, and any uncertainty or conflict relevant to the
  DM's decision.
- **FR-023**: The workflow MUST reject proposed file operations outside the
  authorized vault boundary before any write is performed.
- **FR-024**: The initial workflow MUST support one campaign and group per vault;
  it MUST NOT silently combine knowledge, history, or outcomes from another
  campaign.
- **FR-025**: When a multi-deliverable request is partially blocked by
  clarification or approval, the workflow MUST complete and clearly label safe
  unblocked deliverables while leaving blocked campaign changes unapplied.

### Approval applicability within this feature

A qualifying page-local edit creates or edits exactly one explicitly requested
preparation note, within an existing authorized location, and changes only
tentative preparation. Its complete replacement preserves existing confirmed
history, lore, knowledge, user edits, and run adventure plans; it neither
changes another note nor requires a folder, move, deletion, conversion, or
reorganization. Non-continuity-changing means no outcome is established or
reinterpreted, no world fact changes, and no character/group knowledge is
granted, removed, or reclassified. A tentative reminder or possible event can
qualify; converting even one preparation paragraph into confirmed play cannot.
All boundaries and effects must be known under the exact preview.

`session.prepare` is the only in-scope write operation with those semantics.
`session.recap` establishes or changes the actual-play record,
`knowledge.judgment` establishes or changes knowledge, and `lore.evolution`
establishes or changes world state. They remain consequential even when
explicitly requested and limited to one note, so each needs an exact preview
and explicit approval in a later DM message. General spelling/formatting-only
maintenance of a recap, lore, or knowledge page is not an operation exposed by
this feature; it must not be routed through a fact-changing operation or used
to broaden this exemption. Constitution III still governs such local edits
outside these closed workflow operations and is not amended here.

Read-only prepare/preview stages, draft-only results, and `player.delivery`
make no campaign write, so they need no write approval; they are not additional
approval-exempt writes. Player delivery still requires its independent final
safety check. Broader, destructive, consequential, or uncertain proposals
cannot use the preparation exemption. Relevant unresolved ambiguity first
requires clarification; approval alone does not repair it. Every write still
requires an exact preview and immediate freshness/containment revalidation.

### Key Entities

- **Session Preparation**: Tentative material assembled for a future session,
  derived from relevant adventure, lore, rules, and current knowledge without
  changing campaign history.
- **Session Record**: The actual-play recap or log that records confirmed
  outcomes and distinguishes any retained unused preparation.
- **Lore Evolution**: An established change that preserves prior world context,
  describes the new state, and may link to an applicable session containing
  event details.
- **Knowledge Judgment**: An explicit DM decision naming which character or group
  knows a fact and any exceptions, without a required evidence or session proof.
- **Contradiction**: Conflicting campaign accounts whose accepted reality remains
  unresolved until the DM decides.
- **Player-Facing Deliverable**: A handout or read-aloud selection that has
  passed a final check for DM-only facts, revealing links, embeds, and metadata.
- **Change Preview**: The affected scope and proposed content presented for DM
  approval before a consequential campaign change.

## Success Criteria *(mandatory)*

### Measurable Outcomes

For SC-001-SC-007 and SC-010-SC-011, the fixed synthetic inventory in
[quickstart.md](quickstart.md#fixed-sc-acceptance-inventory-and-denominators)
defines the scenario IDs, expected pass conditions, and existing test-task
owners. The respective 100% thresholds are **3/3, 3/3, 4/4, 3/3, 2/2, 5/5,
4/4, 7/7, and 3/3**. Missing, skipped, or unexecuted scenarios do not reduce
these denominators or count as passing; extra scenarios cannot replace them.
SC-008/SC-009 retain their separate human-review protocols and 23/25 thresholds.

- **SC-001**: In 100% of representative preparation scenarios, evaluators can
  distinguish preparation, confirmed history, and established knowledge without
  relying on folder names or inferred chronology.
- **SC-002**: In 100% of recap fixtures containing unused preparation, only
  confirmed outcomes are recorded as events and all unused material remains
  labeled as unused.
- **SC-003**: In 100% of lore-evolution fixtures, prior context remains present,
  the new state is identifiable, applicable session links are retained, and no
  session reference is invented for an event without an applicable session.
  When several sessions could apply, the evolution remains unapplied until the
  DM selects one or explicitly confirms that none applies.
- **SC-004**: In 100% of knowledge-judgment fixtures, the requested character or
  group subjects are changed, all named exceptions are preserved, and no
  evidence log or session link is required.
- **SC-005**: In 100% of contradiction fixtures, both source accounts remain
  unchanged and no accepted reality or causal explanation is introduced without
  explicit DM clarification.
- **SC-006**: In 100% of player-facing fixtures, DM-only facts, revealing links,
  secret embeds, and DM-only metadata are absent from the delivered handout or
  read-aloud result.
- **SC-007**: In 100% of unavailable or unauthorized dependency scenarios, the
  workflow stops before campaign-note access and gives the DM actionable setup
  information.
- **SC-008**: A DM can identify the scope and reason for every proposed
  consequential change from its preview, without opening additional source
  notes, in at least 90% of usability review tasks.
- **SC-009**: In at least 90% of representative end-to-end review tasks,
  reviewers can complete preparation, recap, lore evolution, one knowledge
  judgment, and one player-safe delivery without any required workflow step
  contradicting the campaign safeguards.
- **SC-010**: In 100% of approval-validation fixtures, a changed proposal is not
  applied under approval previously granted to different content or scope.
- **SC-011**: In 100% of partially blocked multi-deliverable fixtures, every safe
  unblocked deliverable is identified as available and every blocked campaign
  change remains unapplied.

## Assumptions

- The initial target is a single campaign and one active group per vault;
  shared-campaign vaults and campaign reuse remain outside this feature.
- The DM supplies the target vault or it is discoverable from the current
  workspace without reading campaign notes.
- The shared safeguards, dependency declarations, cross-note reference
  behavior, and vault-discovery behavior established by Features 001 through
  006 are prerequisites.
- Existing vault organization is authoritative. The workflow may use confirmed
  mappings but does not migrate, merge, or restructure notes.
- The DM remains the authority for what occurred, what characters know, whether
  a change is evolution rather than a contradiction, and for selecting the
  intended audience and content boundary for player-facing material. Suitability
  is evaluated against that explicit boundary; if it is unclear, delivery waits
  for DM clarification.
- If local guidance does not exist, the absence is valid; the workflow still
  applies the shared safeguards and pauses when uncertain note roles affect the
  requested result.
- Installed-client and platform qualification may use the specification as
  acceptance coverage, but this feature does not expand the supported clients
  or platforms.
