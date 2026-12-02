# Contributing to Dynamic BeamAI.NG

Thank you for your interest in contributing! Dynamic BeamAI.NG is a human-authored project, and every contribution is expected to meet the same standard.

## Human-authored contributions only

AI-generated contributions are not accepted. This includes code, comments, documentation, persona tuning and commit messages. Every line must be written by a person.

## Code style

- Lua 5.1 (LuaJIT), tabs for indentation, as set in `.editorconfig`.
- Every engine call is documented with a paragraph comment describing the engine behavior it relies on and the version that introduced it.
- Wrap engine calls in `pcall` so the mod never crashes the game.
- New personas go in `lua/ge/extensions/dynamic_beamaing/personas.lua` and need a row in the README persona table.

## Verification

Test every change in-game before opening a pull request, and make sure `npm test` passes.

## Pull requests

1. Fork the repository and create a branch.
2. Make your change.
3. Update `CHANGELOG.md` under Unreleased.
4. Open a pull request describing the engine behavior your change relies on.

## Code of conduct

Be kind and constructive. We are all humans here.
