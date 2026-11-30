---
applyTo: "**/*.lua"
---

# Lua instructions

- Target Lua 5.1 (LuaJIT) as embedded in BeamNG.drive.
- Indent with 2 spaces.
- Single quotes.
- Every engine call needs a paragraph comment describing the engine behavior it depends on and the BeamNG.drive version that introduced it.
- Wrap engine calls in `pcall` so the mod never crashes the game.
- All code must be human-authored. Dynamic BeamAI.NG contains no AI.
- Run `npm test` and verify in-game before committing.
