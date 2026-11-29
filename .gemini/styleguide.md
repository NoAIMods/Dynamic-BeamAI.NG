# Dynamic BeamAI.NG Style Guide

This style guide is used by Gemini Code Assist when reviewing pull requests.

## Authorship

Dynamic BeamAI.NG is human-authored and contains no AI. Flag any contribution that appears AI-generated.

## Lua

- 2-space indentation.
- Single quotes for strings.
- `local` for every function and module-level variable.
- Every engine call must have a paragraph comment documenting the engine behavior it relies on and the BeamNG.drive version that introduced it. Flag comments shorter than three lines.
- Wrap every engine call in `pcall` so the mod never crashes the game. Flag any engine call that isn't wrapped.

## JavaScript (UI app)

- AngularJS 1.x directive style, matching the stock BeamNG apps.
- Tailwind utility classes for layout; theme variables from `noai-theme.css` for color.

## Verification

Every change must include in-game verification notes and pass `npm test`.
