---
description: Add a handcrafted persona to the persona engine
---

1. Ask the author for the persona name and every parameter: aggression, speed mode, lane discipline, intent horizon, yield window, distribution weight.
2. Open `lua/ge/extensions/dynamic_beamaing/personas.lua` and add the persona to the registry.
3. Write a paragraph comment above the persona documenting how each parameter maps to `ai.setPersonaProfile`.
4. Add the persona to the persona table in `README.md`.
5. Add an entry under Unreleased in `CHANGELOG.md`.
6. Run `npm test` and verify the new persona in-game with traffic enabled.
