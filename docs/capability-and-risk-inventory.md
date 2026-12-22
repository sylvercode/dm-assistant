# Capability and Risk Inventory

This is a working document for the architecture review in #24, to inform #26
and #29. The decision record from #29 will supersede it. It separates shipped
behavior, maintainer-reported use and friction, and validation evidence. No
production vault has been used; current exercises are tests on disposable
vaults or synthetic data. Reported friction is qualitative, not measured.

## Capabilities

| Capability | Implementation status | Documented use | Verification scope | Evidence or gap |
| --- | --- | --- | --- | --- |
| Shared guidance and pre-note checks | Shipped in the two vault-facing skills: establish the vault, check dependencies and authorization, and load shared and designated guidance before dependent note access. | Disposable-vault tests only; maintainer reports that repeating the sequence at every LLM interaction is a no-go because of the added burden and authorization request. | Agent-run installed-client scenarios and static skill inventory; human guidance walkthrough deferred. | [Skill inventory](../skills/README.md), [orientation workflow](../skills/vault-orientation/SKILL.md), [Spec 001 completion record](../specs/001-shared-vault-guidance/quickstart.md#completion-record). |
| Vault profile and configuration | Shipped `.dmassist.yaml` reading, parsing, schema validation, and applicable path and reference checks. Invalid inputs do not become guessed settings. | Synthetic, invented profile data used in tests only; no production vault. | Synthetic profile parsing, schema, and filesystem tests; selected profile-dependent authoring behavior in installed Copilot CLI. | [Configuration module](../skills/vault-orientation/scripts/VaultConfiguration.psm1) (`Read-DmVaultProfile`, `Get-DmPreNoteContext`), [profile test evidence](powershell-runtime-support.md#windows-2026-10-30-feature-003-t020t029), [installed override exercise](../specs/005-article-authoring/quickstart.md#installed-copilot-cli-configured-location-override-2026-11-20). |
| Read-only inventory and profile proposal | Shipped inventory of eligible paths and evidence-labeled mappings, with guidance-gated content inspection and an optional review-only profile proposal. A proposal diff or mapping decision does not write or authorize a write. No profile-specific apply workflow is shipped. | Test-only; run on a disposable vault. | Synthetic Pester coverage, including unchanged-vault snapshots; local discovery incomplete and human proposal walkthrough deferred. | [Inventory entry point](../skills/vault-orientation/scripts/Invoke-DmInventory.ps1), [inventory implementation](../skills/vault-orientation/scripts/VaultInventory.psm1) (`Invoke-DmInventory`), [Spec 006 evidence and profile-write boundary](../specs/006-vault-orientation-inventory/quickstart.md). |
| Article authoring and template selection | Shipped skill and `prepare` / `preview` / `apply` entry point. A valid configured template takes precedence over a bundled default; invalid configured overrides block rather than fall back. The skill drafts the content and the runtime can create one absent article. | Test-only; interactive Copilot CLI authoring on a disposable vault, including bundled and configured templates. | Synthetic runtime tests and selected installed Windows Copilot CLI cases; residual scenarios and other clients remain open. | [Authoring skill](../skills/article-authoring/SKILL.md), [authoring entry point](../skills/article-authoring/scripts/Invoke-DmArticleAuthoring.ps1) (`Invoke-ArticleStage`), [T029 evidence](../specs/005-article-authoring/quickstart.md#t029-acceptance-status-closed-2026-11-25). |
| Inspect, preview, apply, and safe writes | Shipped runtime operations include metadata-only inspection of explicit targets, preview/apply for text replacement, and guarded article creation. These operations are not a complete session or lore workflow. | Test-only on disposable vaults; generic operations have not been used on production notes. | Synthetic contract and filesystem tests; installed evidence is scoped to the article path, not all generic operations or platforms. | [Operation interface](powershell-runtime-support.md#implemented-operation-interface), [safe writer](../skills/vault-orientation/scripts/SafeNoteWriter.psm1), [article completion evidence](../specs/005-article-authoring/quickstart.md#completion-and-evidence). |
| Obsidian Link Resolver integration | Shipped caller instructions for the separately configured Resolver, baseline 2.1.0, with tool-readiness and exact-vault checks. No plugin-owned MCP process is shipped for the PowerShell operations. | Test-only on disposable vaults; maintainer has not used Resolver for another project. | Live fixture checks, including a reported no-test-provider article preflight. Resolver 2.1.0 can follow file symlinks outside its configured root for heading or block reads; the maintainer considers links configured by the vault owner intentional, not a reason for plugin containment protection. Production exact-vault authorization remains unverified. | [Current orientation preflight](../skills/vault-orientation/SKILL.md#required-pre-note-sequence), [Resolver setup and scenario matrix](../specs/004-link-resolver-integration/quickstart.md), [installed preflight rerun](../specs/005-article-authoring/quickstart.md#installed-copilot-cli-preflight-rerun-2026-11-17). |
| End-to-end session and lore workflows | Proposed. Existing guidance and templates cover parts of preparation, actual play, knowledge, and player-safe output, but do not deliver the full workflow. | Started and tested only on the [session/lore work branch](https://github.com/sylvercode/dm-assistant/tree/sylvercode-deliver-session-lore-workflows); no production use. | End-to-end behavior unverified. The branch contains test cases the maintainer intends to migrate after the new direction is established. | [Candidate workflows](vault-guidance-brainstorm.md#candidate-skills), [session and lore epic #9](https://github.com/sylvercode/dm-assistant/issues/9), [session/lore work branch](https://github.com/sylvercode/dm-assistant/tree/sylvercode-deliver-session-lore-workflows). |

The generic `note.replace-text` operation can target an existing `.dmassist.yaml`
without validating the replacement as a profile after its gates pass
([documented limitation](../specs/006-vault-orientation-inventory/quickstart.md#future-profile-write-boundary-design-only)).

## Safeguards and friction

The maintainer reports that permission prompts and repeated checks made the
tested session/lore workflow unusable. Friction below is qualitative and based
on disposable-vault tests, not production use.

| Mechanism and owner | Category | Risk addressed | Friction | Guarantee and limit |
| --- | --- | --- | --- | --- |
| Client command permission and denial handling ([authoring skill](../skills/article-authoring/SKILL.md#shipped-authoring-command)) | Execution-layer permission | A command runs without the client's permission, or a denied path is worked around. | Reported: repeated permission prompts interrupted the workflow and contributed to making the product unusable in tests. | The client owns execution permission; the skill requires stopping on denial instead of using a substitute. Permission is not vault authorization or editorial approval. |
| Live Resolver preflight in Copilot; assertion checks in [runtime preflight](../skills/vault-orientation/scripts/RuntimePreflight.psm1) and [dependency preflight](../skills/vault-orientation/scripts/DependencyPreflight.psm1) | Technical safety | Wrong vault, missing tools, or stale authorization evidence leads to access under the wrong assumptions. | Reported: repeating preflight and requesting authorization at each interaction is a no-go. Current guidance permits reuse only for the same vault in the same active session while evidence remains valid. | [Copilot checks](../skills/vault-orientation/SKILL.md#required-pre-note-sequence) both required tools, version and a normalized exact `get_server_info` root match. PowerShell checks the supplied root and positive `dependenciesReady` and `vaultAuthorized` assertions, not the live MCP session. A resolved link is not proof of authorization. |
| Filesystem boundary, no-overwrite creation, and freshness checks in [VaultBoundary](../skills/vault-orientation/scripts/VaultBoundary.psm1) and [SafeNoteWriter](../skills/vault-orientation/scripts/SafeNoteWriter.psm1) | Technical safety | Access escapes the vault, a new article overwrites an existing file, or a write uses changed inputs or target state. | Expected: path and freshness checks; conflicts can stop work and require revalidation. | Runtime operations enforce canonical containment, check expected input/target state, and create articles without replacing an occupied destination. These checks do not qualify upstream Resolver containment or judge campaign facts. |
| Scoped preview and explicit DM decision ([shared safeguards](../skills/vault-orientation/SKILL.md#apply-shared-safeguards), [article destination and operation boundary](../skills/article-authoring/SKILL.md#destination-and-operation-boundary)) | Editorial approval | Broad, destructive, restructuring, actual-play, or continuity changes proceed without informed DM approval. | Reported: reviewing and approving a preview adds work; expected: a later DM message if the client cannot establish a human answer. | Show the scoped proposal before obtaining explicit approval where required. A safe, clearly requested page-local edit does not need redundant approval. An execution permission, silence, or model guess cannot substitute for the DM's decision. |
| Preview-to-apply binding in [ChangePreview](../skills/vault-orientation/scripts/ChangePreview.psm1) and [ApplyNoteChanges](../skills/vault-orientation/scripts/ApplyNoteChanges.psm1) | Technical safety (approval binding) | Apply differs from what was reviewed because the content, target, dependencies, or runtime changed. | Expected: carry the matching preview evidence through apply, then obtain a fresh preview and any required approval on retry after staleness. | Runtime checks bind the preview to the requested change, reviewed target and dependency versions, and the runtime fingerprint, including plugin version and shared runtime module bytes. This checks consistency, not whether a human supplied approval. |

## Reported irritants and maintainer proposals

The following are maintainer reports (December 2026) from disposable-vault
tests and work on the session/lore branch, not production observations. They
are qualitative; the architecture review should assess their significance
and trade-offs.

- Repeating the pre-note checks at every LLM interaction adds substantial
  overhead; the required authorization request makes the workflow a no-go.
- Repeated client permission prompts and over-validation at each workflow step
  made the tested session/lore product unusable.
- The PowerShell runtime feels fragile, and its language complexity has become
  difficult for the maintainer to follow; a more modern programming language
  may be easier to work with.
- The LLM sometimes improvises how to launch scripts rather than following a
  reliable invocation path.
- Duplicating guidance between skills and runtime code is undesirable to the
  maintainer.

**Proposal for #26 and #29 to evaluate:** make preflight optional and manually
invoked for diagnostics, and explain it that way in the README. This would
avoid repeating the checks on every interaction; a vault or Resolver state
could change between diagnostic runs. This inventory does not decide whether
that trade-off is acceptable.

## Evidence limits and open work

- **Windows prerequisite versus qualification.** The runtime gate requires
  stable PowerShell Core 7.6.9 or later and `powershell-yaml` 0.4.12 for
  profile-dependent operations. Pester 6.2.0 is test-only. Passing the gate
  does not qualify a production platform. macOS and Linux are unsupported
  (unverified) in the [runtime support matrix](powershell-runtime-support.md#support-matrix).
- **Synthetic runtime evidence.** The historical article T029 run on Windows
  with PowerShell 7.7.0 recorded 417 passed, zero failed, and five file-symlink
  skips. The newer inventory entry-point evidence records 56 focused passes
  with one symlink skip and 530 full-suite passes with seven symlink skips
  (zero failures in both). File-symlink skips in the recorded Windows
  environment require Developer Mode or elevation to exercise; they are not
  passes. Neither suite establishes real-vault authorization.
  See [T029 final verification](../specs/005-article-authoring/quickstart.md#t029-final-local-verification-2026-11-25)
  and [inventory acceptance evidence](powershell-runtime-support.md#remaining-acceptance-work).
- **Client and Resolver evidence.** The installed Windows Copilot CLI article
  exercises used a disposable synthetic vault. The reported preflight rerun
  found an exact fixture root with Resolver 2.1.0 and stopped before template
  selection when MCP tools were unavailable. The positive preflight alone
  did not create an article; separate runs did. Feature 006 session-scoped
  discovery did not show the expected external-plugin grouping and is not
  installed-client acceptance. The [older Resolver quickstart](../specs/004-link-resolver-integration/quickstart.md)
  presents containment qualification as a gate for Resolver calls; the
  [shipped orientation skill](../skills/vault-orientation/SKILL.md#required-pre-note-sequence)
  defers that qualification to the vault owner and does not waive PowerShell
  containment. No production authorization or plugin-owned MCP deployment,
  permissions, or approval behavior follows from this evidence.
- **Installed-client epic [#5](https://github.com/sylvercode/dm-assistant/issues/5).**
  Tracks installed discovery, dependency failure paths, Resolver outcomes,
  vault safety, and platform qualification. Its complete end-to-end acceptance
  lists #2, #3, #4, #6, #7, #8, and #9 as dependencies; incremental validation
  can proceed independently as those capabilities are delivered.
- **Session and lore epic [#9](https://github.com/sylvercode/dm-assistant/issues/9).**
  Tracks the proposed end-to-end workflow and lists #2, #3, #4, #7, and #8 as
  prerequisites. Templates and isolated authoring exercises do not qualify
  actual-play, continuity, contradiction handling, or knowledge workflows.
- **Article qualification [#18](https://github.com/sylvercode/dm-assistant/issues/18).**
  References #6 and #5 and tracks other clients/platforms, live production
  exact-vault checks and caller confirmation, and unqualified symlink cases.
  [#17](https://github.com/sylvercode/dm-assistant/issues/17) separately tracks
  residual synthetic template, freshness, approval, and convention scenarios.
  Neither follow-up blocks this working inventory.
- **Human walkthroughs [#13](https://github.com/sylvercode/dm-assistant/issues/13).**
  The shared-guidance (Spec 001) and profile-proposal (Spec 006) walkthroughs
  are separate deferred checks. Agent-run and automated checks do not satisfy
  either human criterion.

Whether to keep or change PowerShell, adopt C# or another runtime, or expose
operations over MCP remains undecided. This working inventory does not assign
a support status to those alternatives or assume they would reduce permission
friction.
