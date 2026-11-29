# Dynamic BeamAI.NG

## Context

You are assisting with Dynamic BeamAI.NG, a human-authored driver behavior engine for BeamNG.drive traffic, currently in Early Access.

The project is human-authored and contains no AI. Never generate persona tuning, behavior logic or documentation content. Contributions must be written by the author.

## Key files

- `lua/ge/extensions/dynamicBeamAING.lua`: core extension
- `lua/ge/extensions/dynamic_beamaing/cognition.lua`: intent resolution
- `lua/ge/extensions/dynamic_beamaing/personas.lua`: persona registry
- `lua/vehicle/extensions/dynamicBeamAINGDriver.lua`: vehicle driver model
- `ui/modules/apps/DynamicBeamAINGCognitionMonitor/`: UI app

## Rules

1. Indent Lua with **tabs**.
2. Use double quotes.
3. Every engine call has a paragraph comment that documents the engine behavior it depends on and the version that introduced it.
4. Wrap engine calls in `pcall` so the mod never crashes the game.
5. Always run `npm test` and verify in-game.
6. Never shorten an existing comment.
