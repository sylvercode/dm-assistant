# Portable Skills

This is the declared inventory of every immediate-child skill directory that
contains a `SKILL.md`. Classify each skill as vault-facing or non-vault-facing.
Vault-facing skills must load the canonical shared reference and check every
required runtime dependency, including vault authorization, before campaign
note access. The **Expected Runtime Dependencies** table in
`specs/001-shared-vault-guidance/spec.md` is authoritative; do not duplicate its
dependency inventory here.

| Skill | Classification | Preflight |
| --- | --- | --- |
| [vault-orientation](vault-orientation/SKILL.md) | Vault-facing | Loads its bundled [`VAULT-REFERENCE.md`](vault-orientation/VAULT-REFERENCE.md), any DM-designated local guidance, and verifies the authoritative required-dependency inventory and exact-vault authorization before campaign-note access. |
| [article-authoring](article-authoring/SKILL.md) | Vault-facing | Requires shared-reference loading and declared-dependency checks before campaign-note access; see [vault-orientation](vault-orientation/SKILL.md) for shared safeguards. |
| [session-preparation](session-preparation/SKILL.md) | Vault-facing | Produces tentative preparation only, uses shared vault preflight and exact preview, and never establishes campaign history or knowledge. |
| [session-recap](session-recap/SKILL.md) | Vault-facing | Records only DM-confirmed outcomes; requires exact preview and later DM approval and preserves unused preparation and adventure plans. |
| [knowledge-lore-evolution](knowledge-lore-evolution/SKILL.md) | Vault-facing | Applies explicit knowledge judgments or established lore evolution with separate operations, exact previews, and always-required approval. |

Add every future skill here when its immediate-child directory contains a
`SKILL.md`. Classify it as vault-facing if it reads, interprets, creates, or
changes campaign material; link to its instructions instead of duplicating
them. For each vault-facing skill, verify from source that it loads the
canonical reference and designated local guidance, and checks every dependency
in the specification's authoritative table before note access.
