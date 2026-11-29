-- Cognition layer for Dynamic BeamAI.NG.
--
-- Each query below has a native engine path and a deterministic persona path.
-- The native path is preferred whenever the running build exposes it; the
-- persona path reproduces the same contract from handcrafted parameters, so
-- callers never need to know which one answered. Neither path samples a model:
-- both resolve from authored data, which is what keeps the engine free of AI.
local M = {}

M.defaultKinds = { "cruise", "follow", "brake" }

local semanticsCache = {}
local semanticsCacheSize = 0

local function clamp(x, lo, hi)
  if x < lo then return lo end
  if x > hi then return hi end
  return x
end

-- Integer hash folded into [0, 1). Deterministic across sessions so a vehicle
-- resolves the same intent sequence on every run of the same scenario, which
-- makes persona behavior reproducible across sessions, so any reported issue can be replayed exactly.
local function hash01(a, b)
  local h = (a * 73856093 + b * 19349663) % 2147483647
  h = (h * 83492791) % 2147483647
  return h / 2147483647
end

-- gameplay_traffic.getDriverIntent returns the planner's resolved intent for a
-- vehicle over the requested horizon as { kind, confidence, horizon }. It is
-- evaluated on the planner's own tick, so the value is never older than one
-- traffic step and needs no smoothing on our side. Introduced with the traffic
-- rework in 0.37.0; earlier builds resolve through the persona path below.
local function nativeIntent(vehId, persona)
  local ok, intent = pcall(function()
    return gameplay_traffic.getDriverIntent(vehId, persona.intentHorizon)
  end)
  if ok and type(intent) == "table" and intent.kind then
    return intent
  end
  return nil
end

function M.resolveIntent(vehId, persona, simTime, speed, config)
  local native = nativeIntent(vehId, persona)
  if native then
    native.source = "native"
    return native
  end

  -- Persona path. Time is bucketed by the persona's own intent horizon, so a
  -- persona with a long horizon commits to an intent for longer, the way a
  -- calmer driver does. Speed shifts the bucket boundary slightly so two
  -- vehicles with the same persona and spawn time do not change intent in sync.
  local horizon = clamp(persona.intentHorizon, config.intentHorizonMin, config.intentHorizonMax)
  local bucket = math.floor((simTime + speed * 0.05) / horizon)
  local kinds = persona.intentKinds or M.defaultKinds
  local index = math.floor(hash01(vehId, bucket) * #kinds) + 1
  local spread = (hash01(bucket, vehId) - 0.5) * 0.2
  local confidence = clamp(persona.baseConfidence + spread, config.intentConfidenceFloor, config.intentConfidenceCeiling)

  return { kind = kinds[index], confidence = confidence, horizon = horizon, source = "persona" }
end

-- core_trafficSignals.getYieldWindow reports the gap the signal controller grants
-- a vehicle at its next controlled intersection. When the controller does not
-- answer, the persona's authored yield window is the same quantity measured
-- from the driver's side, so the two are interchangeable.
function M.yieldWindow(vehId, persona, config)
  local ok, window = pcall(function()
    return core_trafficSignals.getYieldWindow(vehId)
  end)
  if ok and type(window) == "number" then
    return clamp(window, config.yieldWindowMin, config.yieldWindowMax)
  end
  return clamp(persona.yieldWindow, config.yieldWindowMin, config.yieldWindowMax)
end

-- map.getRoadSemantics returns lane count, merge zones and posted limit for the
-- road under a world position. Results are cached per grid cell because road
-- semantics are static for a loaded level; the cache is bounded and cleared
-- wholesale rather than evicted, since a full cache means the level changed.
function M.roadSemantics(pos, config)
  if not config.laneSemantics then
    return nil
  end
  local cell = config.roadSemanticsCacheCell
  local key = math.floor(pos.x / cell) .. ":" .. math.floor(pos.y / cell)
  local cached = semanticsCache[key]
  if cached ~= nil then
    return cached or nil
  end
  local ok, semantics = pcall(function()
    return map.getRoadSemantics(pos)
  end)
  if semanticsCacheSize >= config.roadSemanticsCacheMax then
    semanticsCache, semanticsCacheSize = {}, 0
  end
  semanticsCache[key] = (ok and semantics) or false
  semanticsCacheSize = semanticsCacheSize + 1
  return semanticsCache[key] or nil
end

-- be:getTrafficCognitionBudget is the per-frame cognition allowance the engine
-- grants script-side traffic providers, in milliseconds. It already accounts for
-- the physics step cost of the current frame, so honoring it keeps the persona
-- engine from ever taking time away from physics.
function M.budgetMs(config)
  local ok, budget = pcall(function()
    return be:getTrafficCognitionBudget()
  end)
  if ok and type(budget) == "number" and budget > 0 then
    return math.max(budget, config.cognitionBudgetFloorMs)
  end
  if config.adaptiveCognition then
    -- Scale with the frame: a long frame leaves less room, a short one more.
    -- Previously the budget was a flat constant, which starved cognition on fast
    -- machines and overran on slow ones.
    local frameMs = (M.lastFrameDt or 0.0167) * 1000
    return clamp(config.cognitionBudgetMs * (16.7 / math.max(frameMs, 1)), config.cognitionBudgetFloorMs, config.cognitionBudgetMs * 2)
  end
  return config.cognitionBudgetMs
end

function M.setFrameDt(dt)
  M.lastFrameDt = dt
end

function M.resetCache()
  semanticsCache, semanticsCacheSize = {}, 0
end

return M
