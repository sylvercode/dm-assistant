---
name: session-recap
description: Record only DM-confirmed actual-play outcomes in a separate session recap.
---

# Session Recap

Use `Invoke-DmSessionRecap.ps1` with a `session-recap` WorkflowRequest and
`prepare`, `preview`, or `apply`.

Only explicitly confirmed outcomes enter actual play. Used, unused, and
superseded preparation remains separate; adventure plans remain read-only
sources. Lore, knowledge, and player delivery consequences remain independent
deliverables with their own proposals and approval.

Recap writes require exact preview and a later explicit DM approval. Missing,
stale, or mismatched approval leaves the recap unapplied. A fresh prepare and
preview cycle is required after any changed state.

Player-facing read-aloud or handout delivery is independent. It has no inherited
recap target, write, preview, or approval. A complete final-byte candidate must
pass the audience, boundary, source, and knowledge checks; without it, delivery
is blocked and returns no partial content.
