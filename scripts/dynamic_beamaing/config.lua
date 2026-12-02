-- Dynamic BeamAI.NG configuration.
-- Values here override the engine defaults. Every value was tuned by hand on West
-- Coast USA with 48 traffic vehicles at 60 fps; see CHANGELOG for history.
return {
  enabled = true,
  autoAdoptTraffic = true,
  adoptPlayerVehicle = false,
  adoptPoliceVehicles = false,

  -- Adoption
  adoptionScanInterval = 1.0,
  adoptionMaxPerTick = 4,

  -- Cognition
  cognitionMaxPerTick = 8,
  cognitionBudgetMs = 1.25,
  cognitionBudgetFloorMs = 0.2,
  adaptiveCognition = true,
  sharedWorkBudgets = true,

  -- Intent
  intentSmoothing = true,
  intentSmoothingFactor = 0.22,
  intentConfidenceFloor = 0.3,
  intentConfidenceCeiling = 0.98,
  intentHorizonMin = 1.0,
  intentHorizonMax = 10.0,

  -- Lane semantics
  laneSemantics = true,
  roadSemanticsCacheCell = 10,

  -- Volumetric Intelligence
  volumetricIntelligence = true,
  volumetricRadius = 45,

  -- Persona reapplication
  personaReapplyInterval = 8,
  personaReapplyJitter = 0.4,

  -- Telemetry
  telemetryInterval = 0.25,
  journalCapacity = 24,
  journalMinSpacing = 0.35,
}
