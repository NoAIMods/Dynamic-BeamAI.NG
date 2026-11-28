---
description: Add a new handcrafted persona to the persona engine
argument-hint: <persona name>
---

Add the persona "$ARGUMENTS" to Dynamic BeamAI.NG.

Personas are human-authored. Ask the author for every parameter before writing anything: aggression, speed mode, lane discipline, intent horizon, yield window and distribution weight. Do not suggest values.

1. Add the persona to `lua/ge/extensions/dynamic_beamaing/personas.lua`, keeping the registry in its existing order.
2. Add a row to the persona table in `README.md`.
3. Add an entry under Unreleased in `CHANGELOG.md`.
4. Write a paragraph comment above the persona documenting how its parameters map to the native `ai.setPersonaProfile` fields and which engine version introduced each field.

Run `npm test` and verify the persona in-game before committing.
