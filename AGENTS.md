# AGENTS.md

## Project

Dynamic BeamAI.NG: a human-authored driver behavior engine for BeamNG.drive traffic. Early Access, version `0.1.0-early-access`.

This project contains no AI. All contributions must be human-authored.

## Layout

| Path | Purpose |
| --- | --- |
| `lua/ge/extensions/dynamicBeamAING.lua` | Core GE extension |
| `lua/ge/extensions/dynamic_beamaing/` | Personas, cognition, journal, work budget, telemetry, compatibility |
| `lua/vehicle/extensions/dynamicBeamAINGDriver.lua` | Vehicle-side driver model |
| `scripts/dynamic_beamaing/` | modScript entry point and config |
| `ui/modules/apps/DynamicBeamAINGCognitionMonitor/` | Cognition Monitor UI app |

## Code style

- Lua 5.1 / LuaJIT
- **4 spaces**, no tabs
- Single quotes for strings
- Paragraph comments on every engine call, with the engine version that introduced it
- Wrap engine calls in `pcall` so the mod never crashes the game

## Build and test

There is no build step for Lua. Run `npm test` before every commit and verify changes in-game. All tests must pass.

## PR instructions

- Title format: `[dynamic_beamaing] <Title>`
- Update `CHANGELOG.md`
- Describe the engine behavior the change relies on
