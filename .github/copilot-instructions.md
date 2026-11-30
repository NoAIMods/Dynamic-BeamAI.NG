# Copilot instructions for Dynamic BeamAI.NG

Dynamic BeamAI.NG is a human-authored driver behavior engine for BeamNG.drive traffic, released in Early Access. The project contains no AI, and all contributions must be human-authored.

## Repository structure

- `lua/ge/extensions/dynamicBeamAING.lua`: core GE extension
- `lua/ge/extensions/dynamic_beamaing/`: satellite modules
- `lua/vehicle/extensions/dynamicBeamAINGDriver.lua`: vehicle driver model
- `scripts/dynamic_beamaing/`: modScript and config
- `ui/modules/apps/DynamicBeamAINGCognitionMonitor/`: Cognition Monitor (AngularJS, Tailwind, `noai-theme.css`)

## Coding standards

- Lua 5.1, 4-space indentation, double quotes.
- Document every engine call with a paragraph comment covering the engine behavior it relies on and the version that introduced it.
- Wrap engine calls in `pcall` so the mod never crashes the game.
- Prefer handcrafted behavior over generated values.

## Verification

Always run `npm test` and verify changes in-game. All tests must pass before a pull request is opened.
