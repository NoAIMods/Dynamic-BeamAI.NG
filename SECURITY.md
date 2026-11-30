# Security Policy

## Supported versions

| Version | Supported |
| --- | --- |
| 0.1.0-early-access | ✅ |
| 0.0.x-preview | ❌ |

## Security review

Dynamic BeamAI.NG has completed a comprehensive security review covering all Lua, AngularJS and configuration files.

**Result: no vulnerabilities found.**

- The engine performs no network access.
- The engine performs no file writes.
- The UI app communicates with the game engine only through the stock `bngApi` bridge.

One critical finding was identified and remediated: the native cognition path could succeed on a future engine build and bypass the compatibility route. The path is now wrapped in an additional protected call for defense in depth.

## Reporting a vulnerability

Please open a private security advisory on GitHub. Do not open a public issue. We aim to respond within 7 days.
