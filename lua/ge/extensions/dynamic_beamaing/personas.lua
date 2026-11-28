-- Handcrafted persona registry. Every value here was authored by hand; nothing in
-- this file is learned, sampled from data or generated. Weights sum to 1.0 and
-- describe the steady-state traffic mix on a populated map.
local M = {}

-- Field reference:
--   aggression            vanilla ai aggression, 0.1 (passive) .. 1.0 (maximum)
--   speedMode             "legal" follows posted limits, "limit" holds the set
--                         ceiling, "off" lets the planner choose
--   speedCeiling          m/s ceiling held in "limit" mode
--   laneDiscipline        true keeps the vehicle in lane on multi-lane roads
--   intentHorizon         seconds of look-ahead used when resolving intent
--   yieldWindow           seconds of gap the persona needs before it commits
--   baseConfidence        resting intent confidence before smoothing
--   indicatorProbability  share of lane changes announced with an indicator
--   mirrorCheckInterval   seconds between modeled mirror checks
--   intentKinds           intents the persona is allowed to resolve
M.registry = {
  {
    id = "commuter", name = "Commuter", weight = 0.22,
    aggression = 0.42, speedMode = "legal", laneDiscipline = true,
    intentHorizon = 4.5, yieldWindow = 1.6, baseConfidence = 0.74,
    indicatorProbability = 0.81, mirrorCheckInterval = 6.0,
    intentKinds = { "cruise", "follow", "merge", "yield", "brake" },
  },
  {
    id = "sundayDriver", name = "Sunday Driver", weight = 0.08,
    aggression = 0.15, speedMode = "legal", laneDiscipline = true,
    intentHorizon = 8.5, yieldWindow = 3.4, baseConfidence = 0.61,
    indicatorProbability = 0.97, mirrorCheckInterval = 3.5,
    intentKinds = { "cruise", "follow", "yield", "brake" },
  },
  {
    id = "courier", name = "Courier", weight = 0.09,
    aggression = 0.71, speedMode = "limit", speedCeiling = 27, laneDiscipline = false,
    intentHorizon = 2.6, yieldWindow = 0.9, baseConfidence = 0.83,
    indicatorProbability = 0.44, mirrorCheckInterval = 8.0,
    intentKinds = { "cruise", "follow", "merge", "overtake", "turn" },
  },
  {
    id = "lateForWork", name = "Late for Work", weight = 0.07,
    aggression = 0.88, speedMode = "off", laneDiscipline = false,
    intentHorizon = 1.8, yieldWindow = 0.6, baseConfidence = 0.79,
    indicatorProbability = 0.31, mirrorCheckInterval = 11.0,
    intentKinds = { "cruise", "merge", "overtake", "brake" },
  },
  {
    id = "rideshare", name = "Rideshare", weight = 0.08,
    aggression = 0.48, speedMode = "legal", laneDiscipline = true,
    intentHorizon = 3.9, yieldWindow = 1.4, baseConfidence = 0.69,
    indicatorProbability = 0.58, mirrorCheckInterval = 5.0,
    intentKinds = { "cruise", "follow", "turn", "brake", "yield" },
  },
  {
    id = "retiree", name = "Retiree", weight = 0.06,
    aggression = 0.12, speedMode = "legal", laneDiscipline = true,
    intentHorizon = 9.5, yieldWindow = 4.0, baseConfidence = 0.66,
    indicatorProbability = 0.99, mirrorCheckInterval = 4.0,
    intentKinds = { "cruise", "follow", "yield", "brake" },
  },
  {
    id = "studentDriver", name = "Student Driver", weight = 0.04,
    aggression = 0.10, speedMode = "legal", laneDiscipline = true,
    intentHorizon = 6.0, yieldWindow = 3.8, baseConfidence = 0.38,
    indicatorProbability = 1.00, mirrorCheckInterval = 2.0,
    intentKinds = { "cruise", "yield", "brake" },
  },
  {
    id = "nightShift", name = "Night Shift", weight = 0.07,
    aggression = 0.55, speedMode = "limit", speedCeiling = 25, laneDiscipline = true,
    intentHorizon = 3.2, yieldWindow = 1.2, baseConfidence = 0.71,
    indicatorProbability = 0.62, mirrorCheckInterval = 7.5,
    intentKinds = { "cruise", "follow", "merge", "turn" },
  },
  {
    id = "tourist", name = "Tourist", weight = 0.06,
    aggression = 0.22, speedMode = "legal", laneDiscipline = false,
    intentHorizon = 5.5, yieldWindow = 2.6, baseConfidence = 0.47,
    indicatorProbability = 0.73, mirrorCheckInterval = 4.5,
    intentKinds = { "cruise", "turn", "brake", "yield" },
  },
  {
    id = "contractor", name = "Contractor", weight = 0.08,
    aggression = 0.63, speedMode = "limit", speedCeiling = 24, laneDiscipline = true,
    intentHorizon = 3.4, yieldWindow = 1.1, baseConfidence = 0.77,
    indicatorProbability = 0.52, mirrorCheckInterval = 6.5,
    intentKinds = { "cruise", "follow", "merge", "overtake" },
  },
  {
    id = "schoolRun", name = "School Run", weight = 0.08,
    aggression = 0.51, speedMode = "legal", laneDiscipline = true,
    intentHorizon = 3.0, yieldWindow = 1.5, baseConfidence = 0.64,
    indicatorProbability = 0.68, mirrorCheckInterval = 5.5,
    intentKinds = { "cruise", "follow", "turn", "brake", "merge" },
  },
  {
    id = "hypermiler", name = "Hypermiler", weight = 0.07,
    aggression = 0.18, speedMode = "limit", speedCeiling = 19, laneDiscipline = true,
    intentHorizon = 7.0, yieldWindow = 2.2, baseConfidence = 0.86,
    indicatorProbability = 0.88, mirrorCheckInterval = 5.0,
    intentKinds = { "cruise", "follow", "yield" },
  },
}

local byId, byName = {}, {}
for _, persona in ipairs(M.registry) do
  byId[persona.id] = persona
  byName[persona.name] = persona
end

function M.get(key)
  return byId[key] or byName[key]
end

function M.list()
  return M.registry
end

-- Weighted pick from a uniform sample in [0, 1). The registry order is part of
-- the persona contract: a vehicle id always maps to the same persona, so
-- reordering entries would reassign every vehicle on a running map.
function M.pick(sample)
  local acc = 0
  for _, persona in ipairs(M.registry) do
    acc = acc + persona.weight
    if sample < acc then
      return persona
    end
  end
  return M.registry[#M.registry]
end

return M
