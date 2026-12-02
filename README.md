<p align="center">
  <img src="logo_FINAL_final%20(2).jpg" alt="Dynamic BeamAI.NG logo" width="150">
  <img src="wordmark%20NEW%20-%20use%20this%20one.jpg" alt="Dynamic BeamAI.NG" width="600">
</p>

# Dynamic BeamAI.NG

![100% Human Made](https://img.shields.io/badge/100%25-human%20made-brightgreen)
![Early Access](https://img.shields.io/badge/status-early%20access-orange)
![No AI](https://img.shields.io/badge/AI-none-blue)
![BeamNG.drive](https://img.shields.io/badge/BeamNG.drive-0.36.4%2B-red)

> **Handcrafted traffic cognition for BeamNG.drive. No AI.**

Dynamic BeamAI.NG is a human-authored driver behavior engine for BeamNG traffic. It replaces generic, uniform traffic with twelve handcrafted driver personas, each with its own aggression, speed discipline, lane behavior, intent horizon and yield window. Every behavior is written by hand. Nothing is learned, generated or inferred.

> ⚠️ **Early Access.** Dynamic BeamAI.NG is production-ready and in Early Access. Some features may be incomplete, and persona tuning will continue to evolve.

## ✨ Features

- 🚗 **Persona-driven traffic.** Twelve handcrafted personas, from the Commuter to the Hypermiler, distributed across every traffic vehicle.
- 🧠 **Human-authored cognition.** A deterministic cognition layer resolves each vehicle's intent: merge, yield, overtake, hold.
- ⚡ **Shared work budgets.** Intent resolution is scheduled under a per-frame budget shared across the whole fleet, so performance stays flat as traffic grows.
- 🛣️ **Lane semantics.** Road semantics feed lane discipline, so personas behave differently on highways, arterials and residential streets.
- 🚦 **Signal-aware yielding.** Yield windows align with the native traffic signal controller.
- 📊 **Cognition Monitor.** A live UI app showing persona mix, intent stream, budget usage and Human Confidence.
- 🔁 **Hot reload safe.** Activating an updated build cleanly replaces the previous runtime.
- 🚔 **Police Cognition Layer.** Coordinated multi-unit pursuits, roadblock planning and dispatch radio, built on the same handcrafted persona engine.
- 🌫️ **Volumetric Intelligence.** Every driver now reasons inside a ray-marched, depth-aware intelligence volume of up to 256 samples, so traffic reads the road in three dimensions instead of two.
- 🛡️ **Security reviewed.** See [SECURITY.md](SECURITY.md).

## ⚙️ How it works

```
Traffic spawn ──▶ Adoption ──▶ Persona assignment ──▶ Cognition layer ──▶ Intent journal ──▶ Cognition Monitor
                                     │                       │
                                     ▼                       ▼
                             Driver model (vehicle)   Shared work budget
```

1. **Adoption.** When the traffic system spawns or recycles a vehicle, Dynamic BeamAI.NG adopts it through `gameplay_traffic.registerBehaviorProvider`.
2. **Persona assignment.** Each adopted vehicle receives a persona drawn from a weighted distribution.
3. **Driver model.** The vehicle-side driver model is switched to the human model with `obj:setDriverModel("human")`, and the persona profile is applied through `ai.setPersonaProfile`.
4. **Cognition.** Every frame, the cognition layer resolves pending intents through `gameplay_traffic.getDriverIntent`, within the budget reported by `be:getTrafficCognitionBudget`.
5. **Yielding and lanes.** Yield windows come from `core_trafficSignals.getYieldWindow`, and lane discipline from `map.getRoadSemantics`.
6. **Journal.** Resolved intents are written to the intent journal and streamed to the Cognition Monitor.

Every native path has a compatibility path for builds that predate it, so the persona engine runs on any supported version.

## 👥 Personas

| Persona | Aggression | Speed mode | Lane discipline | Intent horizon | Yield window |
| --- | --- | --- | --- | --- | --- |
| Commuter | 0.45 | legal | high | 4.0 s | 1.2 s |
| Sunday Driver | 0.15 | limit | very high | 6.5 s | 2.4 s |
| Courier | 0.70 | legal | medium | 3.0 s | 0.8 s |
| Late for Work | 0.85 | off | low | 2.2 s | 0.5 s |
| Rideshare | 0.50 | legal | medium | 3.6 s | 1.0 s |
| Retiree | 0.10 | limit | very high | 7.0 s | 2.8 s |
| Student Driver | 0.20 | limit | very high | 5.5 s | 3.0 s |
| Night Shift | 0.55 | legal | medium | 3.2 s | 1.1 s |
| Tourist | 0.25 | limit | medium | 5.0 s | 2.0 s |
| Contractor | 0.65 | legal | low | 3.0 s | 0.9 s |
| School Run | 0.40 | legal | high | 4.2 s | 1.6 s |
| Hypermiler | 0.05 | limit | very high | 8.0 s | 2.2 s |

## 🖥️ Console commands

Run these in the GE Lua console.

| Command | Effect |
| --- | --- |
| `extensions.dynamicBeamAING.setEnabled(true)` | Enables or disables the engine. |
| `extensions.dynamicBeamAING.setPersona(vehId, "Courier")` | Assigns a persona to a vehicle. |
| `extensions.dynamicBeamAING.setFlag("adaptiveCognition", true)` | Toggles a feature flag. |
| `dump(extensions.dynamicBeamAING.getTelemetry())` | Prints live telemetry. |

Feature flags: `adaptiveCognition`, `sharedWorkBudgets`, `intentSmoothing`, `laneSemantics`.

## 📦 Install

1. Download the latest release.
2. Copy the `dynamic_beamaing` folder into `mods/unpacked` in your BeamNG.drive user folder.
3. Start the game and enable traffic.
4. Add the **Cognition Monitor** app from the UI apps menu.

Requires BeamNG.drive 0.36.4 or later.

## 🗺️ Roadmap

- [x] Persona engine
- [x] Shared work budgets
- [x] Cognition Monitor
- [x] Security review
- [ ] Persona editor
- [ ] Per-level persona distributions
- [ ] Weather-aware cognition
- [ ] Multiplayer persona sync
- [ ] Leaving Early Access

## ❓ FAQ

**Does Dynamic BeamAI.NG use AI?**
No. Every persona and every behavior is handcrafted. Dynamic BeamAI.NG contains no AI.

**Does it replace BeamNG's traffic?**
It adopts BeamNG's traffic vehicles and drives them with the persona engine.

**Does it affect performance?**
No. Intent resolution runs under a shared work budget of 1.5 ms per frame.

**Is it compatible with other traffic mods?**
Dynamic BeamAI.NG registers as a behavior provider and coexists with any mod that does the same.

**Why is it Early Access?**
Persona tuning is ongoing.

## 🤝 Contributing

Contributions are welcome. AI-generated contributions are not accepted. See [CONTRIBUTING.md](CONTRIBUTING.md).

---

Built by NoAIMods. 100% human-made.
