---
name: session-preparation
description: Prepare tentative session material without establishing campaign history or knowledge.
---

# Session Preparation

Use `Invoke-DmSessionPreparation.ps1` with exactly one UTF-8 `WorkflowRequest`
and `-Action prepare`, `preview`, or `apply`.

Preparation is tentative. It may use explicitly relevant sources and may
produce possibilities or reminders, but it must not establish outcomes,
character knowledge, lore, or run-plan changes. A source role is not inferred
from folder location. Every write target is exactly one explicit
`preparation-note`; more targets or an uncertain target are rejected.

Prepare is read-only. Preview is read-only and mandatory for a preparation-note
write. Apply requires exact preview freshness. Later DM approval is required
except for the narrowly defined existing-note exception: exactly one explicitly
requested preparation note, tentative-only effect, no continuity or structural
change, and an unambiguous exact preview. In that case preview remains mandatory
but `approvedPreviewId` may be omitted.

Player delivery is independent and cannot inherit a preparation target, preview,
approval, or lifecycle. It requires its own source, audience, boundary, and
final-byte safety result.

Blocked or partial results preserve confirmed history and retain the preparation
workflow's tentative boundary. Generic cosmetic maintenance is outside this
operation.
