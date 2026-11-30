---
mode: agent
description: Add a handcrafted persona to Dynamic BeamAI.NG
tools: ["codebase", "editFiles"]
---

Add a new persona named `${input:personaName}` to the persona engine.

Personas are human-authored. Ask for each parameter before editing: aggression, speed mode, lane discipline, intent horizon, yield window and distribution weight.

- Add the persona to [personas.lua](../../lua/ge/extensions/dynamic_beamaing/personas.lua).
- Add a row to the persona table in [README.md](../../README.md).
- Add an Unreleased entry to [CHANGELOG.md](../../CHANGELOG.md).
- Document the mapping to `ai.setPersonaProfile` in a paragraph comment.

Run `npm test` and verify the persona in-game.
