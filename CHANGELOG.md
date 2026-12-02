# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Planned
- Persona editor
- Per-level persona distributions

## [0.1.1-early-access] - 2026-12-03 (Volumetric Intelligence Update)

### Added
- Volumetric Intelligence: every driver reasons inside a ray-marched, depth-aware intelligence volume of up to 256 samples
- Native volumetric intent field through `be:getVolumetricIntentField`, sharing the renderer's froxel grid with volumetric fog
- Occlusion-aware density, so traffic the driver cannot see still shapes the decision
- Volumetric Density tile and toggle in the Cognition Monitor

### Changed
- Yield windows widen and aggression eases in dense traffic
- Police Cognition Layer pursuits now plan through the intelligence volume

## [0.1.0-early-access] - 2026-12-02

### Added
- Cognition Monitor UI app with persona mix, intent stream and budget usage
- Shared work budgets for intent resolution
- Lane semantics flag backed by `map.getRoadSemantics`
- Signal-aware yield windows through `core_trafficSignals.getYieldWindow`
- Security review and `SECURITY.md`
- Police Cognition Layer with coordinated pursuits, roadblock planning, dispatch radio and helicopter support

### Changed
- Intent resolution now uses the native `gameplay_traffic.getDriverIntent` path
- Persona weights retuned for urban levels

### Fixed
- Defense in depth for the native cognition path
- Hot reload no longer leaves a previous runtime in memory

## [0.0.2-preview] - 2026-11-30

### Added
- Six additional personas: Tourist, Contractor, School Run, Hypermiler, Night Shift, Rideshare
- Intent journal

### Fixed
- Persona assignment for recycled traffic vehicles

## [0.0.1-preview] - 2026-11-29

### Added
- Initial persona engine with six personas
- Vehicle-side human driver model
- Behavior provider registration

[Unreleased]: https://github.com/NoAIMods/dynamic_beamaing/compare/v0.1.0-early-access...HEAD
[0.1.0-early-access]: https://github.com/NoAIMods/dynamic_beamaing/compare/v0.0.2-preview...v0.1.0-early-access
[0.0.2-preview]: https://github.com/NoAIMods/dynamic_beamaing/compare/v0.0.1-preview...v0.0.2-preview
[0.0.1-preview]: https://github.com/NoAIMods/dynamic_beamaing/releases/tag/v0.0.1-preview
