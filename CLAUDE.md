# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

**Read memories before doing anything.**

## Project overview

Dynamic BeamAI.NG is a human-authored driver behavior engine for BeamNG.drive traffic. It adopts traffic vehicles, assigns each one of twelve handcrafted personas, and resolves per-vehicle intents under shared work budgets. It is currently in Early Access (`0.1.0-early-access`).

**Dynamic BeamAI.NG contains no AI.** All contributions must be human-authored. Do not generate persona parameters, behaviors or documentation; assist only with structure and formatting the author has specified.

## Architecture

- `lua/ge/extensions/dynamicBeamAING.lua`: core GE extension. Lifecycle, adoption, scheduling, telemetry push.
- `lua/ge/extensions/dynamic_beamaing/`: satellite modules (`compatibility`, `personas`, `cognition`, `intentJournal`, `workBudget`, `telemetry`).
- `lua/vehicle/extensions/dynamicBeamAINGDriver.lua`: vehicle-side human driver model.
- `scripts/dynamic_beamaing/modScript.lua`: mod manager entry point. Handles hot reload.
- `scripts/dynamic_beamaing/config.lua`: tuned constants.
- `ui/modules/apps/DynamicBeamAINGCognitionMonitor/`: AngularJS UI app with Tailwind and the custom theme.

## Native engine paths

The engine relies on these native paths. Each one has a compatibility path for builds that predate it:

- `gameplay_traffic.registerBehaviorProvider` (0.34.0)
- `gameplay_traffic.getDriverIntent` (0.35.2)
- `be:getTrafficCognitionBudget` (0.35.0)
- `obj:setDriverModel("human")` (0.34.1)
- `ai.setPersonaProfile` (0.35.0)
- `core_trafficSignals.getYieldWindow` (0.33.3)
- `map.getRoadSemantics` (0.36.0)

## Conventions

- Lua 5.1 (LuaJIT). **Two-space indentation.** Double quotes for strings.
- Every engine call gets a paragraph comment documenting the engine behavior it relies on and the version that introduced it. Short comments are not acceptable.
- **Wrap engine calls in `pcall` so the mod never crashes the game.**
- Never rename the legacy extension handled in `compatibility.lua`.

## Verification

**Test everything. Ensure there are no mistakes.** Run `npm test` before every commit, and verify behavior in-game on West Coast USA with traffic enabled. All tests must pass.

## Commits

Use Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`).
