-- Telemetry snapshot for the Cognition Monitor UI app and the console.
local M = {}

local function round(x, digits)
  local m = 10 ^ (digits or 2)
  return math.floor(x * m + 0.5) / m
end

-- Builds the table described in the UI contract. With no adopted vehicles the
-- persona mix falls back to the registry weights, which are the distribution the
-- engine converges to, so the panel stays representative between traffic spawns
-- instead of flashing empty.
function M.build(state)
  local counts, total = {}, 0
  local horizonSum, yieldSum = 0, 0
  local densitySum = 0
  for _, record in pairs(state.adopted) do
    local name = record.persona.name
    counts[name] = (counts[name] or 0) + 1
    total = total + 1
    horizonSum = horizonSum + record.persona.intentHorizon
    yieldSum = yieldSum + (record.yieldWindow or record.persona.yieldWindow)
    densitySum = densitySum + (record.volumetricDensity or 0)
  end

  local mix = {}
  for _, persona in ipairs(state.personas.list()) do
    local share = total > 0 and (counts[persona.name] or 0) / total or persona.weight
    if share > 0 then
      mix[#mix + 1] = { name = persona.name, share = round(share, 3) }
    end
  end
  table.sort(mix, function(a, b) return a.share > b.share end)

  local meanHorizon, meanYield
  if total > 0 then
    meanHorizon, meanYield = horizonSum / total, yieldSum / total
  else
    meanHorizon, meanYield = 0, 0
    for _, persona in ipairs(state.personas.list()) do
      meanHorizon = meanHorizon + persona.intentHorizon * persona.weight
      meanYield = meanYield + persona.yieldWindow * persona.weight
    end
  end

  local activePersonas = 0
  for _ in pairs(counts) do
    activePersonas = activePersonas + 1
  end

  return {
    version = state.version,
    earlyAccess = true,
    enabled = state.enabled,
    activePersonas = total > 0 and activePersonas or #state.personas.list(),
    managedVehicles = total,
    meanIntentHorizon = round(meanHorizon, 2),
    yieldWindow = round(meanYield, 2),
    -- Human confidence is structurally 1.0: every decision originates from a
    -- handcrafted persona, so there is no model output whose confidence could
    -- be lower.
    humanConfidence = 1,
    volumetricDensity = total > 0 and round(densitySum / total, 3) or 0,
    cognitionBudgetMs = round(state.budgetMs, 2),
    budgetUsedMs = round(state.budgetUsedMs, 3),
    personaMix = mix,
    intentStream = state.journal.snapshot(),
    flags = {
      adaptiveCognition = state.config.adaptiveCognition,
      sharedWorkBudgets = state.config.sharedWorkBudgets,
      intentSmoothing = state.config.intentSmoothing,
      laneSemantics = state.config.laneSemantics,
      volumetricIntelligence = state.config.volumetricIntelligence,
    },
  }
end

return M
