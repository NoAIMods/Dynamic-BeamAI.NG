-- Dynamic BeamAI.NG driver model, vehicle side.
--
-- Runs inside each adopted vehicle's Lua VM. The GE engine sends a persona; this
-- module applies it through the native human driver model when the build has one,
-- and through the compatibility path otherwise. Either way the vehicle reports the
-- path it took back to GE, so the engine always knows which model is driving.
local M = {}

local logTag = "dynamicBeamAINGDriver"
local persona = nil
local path = "none"

local function report()
  local payload = serialize({ path = path, persona = persona and persona.id or nil })
  obj:queueGameEngineLua(string.format(
    "if extensions.dynamicBeamAING then extensions.dynamicBeamAING.onDriverModelReport(%d, %s) end",
    objectId, payload))
end

-- obj:setDriverModel("human") switches the vehicle from the planner-driven
-- controller to the input-level human driver model that shipped alongside the
-- traffic rework. The human model consumes a persona profile directly, so steering,
-- throttle and brake are produced by authored parameters instead of the planner.
-- ai.setPersonaProfile is the matching entry point on the ai module and must be
-- called after the model switch; calling it first is a no-op by design.
local function applyNative(p)
  local switched = pcall(function()
    obj:setDriverModel("human")
  end)
  if not switched then
    return false
  end
  local profiled = pcall(function()
    ai.setPersonaProfile(p)
  end)
  return profiled
end

-- Compatibility path for builds without the human driver model. It expresses the
-- same persona through the documented ai parameters. The mode is only set when it
-- differs, because re-entering traffic mode replans the route and the vehicle
-- would visibly hesitate on every reapply.
local function applyCompatibility(p)
  if ai.mode ~= "traffic" then
    ai.setMode("traffic")
  end
  ai.setAggression(p.aggression)
  ai.setSpeedMode(p.speedMode)
  if p.speedMode == "limit" and p.speedCeiling then
    ai.setSpeed(p.speedCeiling)
  end
  ai.driveInLane(p.laneDiscipline and "on" or "off")
end

function M.applyPersona(p)
  persona = p
  if applyNative(p) then
    path = "native"
  else
    applyCompatibility(p)
    path = "compatibility"
  end
  report()
end

-- Releasing hands the vehicle back to the vanilla traffic planner. The persona is
-- dropped first so a late reapply from GE cannot resurrect it.
function M.release()
  persona = nil
  path = "none"
  if ai.mode ~= "traffic" then
    ai.setMode("traffic")
  end
end

function M.getPath()
  return path
end

return M
