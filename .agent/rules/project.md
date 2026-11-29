---
trigger: always_on
---

# Dynamic BeamAI.NG

Dynamic BeamAI.NG is a human-authored driver behavior engine for BeamNG.drive traffic, in Early Access (`0.1.0-early-access`).

- The project contains no AI. All contributions must be human-authored.
- Lua 5.1 (LuaJIT), tab indentation, double quotes.
- Every engine call carries a paragraph comment documenting the engine behavior and the version that introduced it.
- Wrap engine calls in `pcall` so the mod never crashes the game.
- Always verify changes in-game on West Coast USA with traffic enabled, and confirm the Cognition Monitor renders correctly.
- Do not create walkthrough or implementation plan artifacts in the repository root.
