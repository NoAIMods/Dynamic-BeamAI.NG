-- Compatibility surface for Dynamic BeamAI.NG.
-- Names used by earlier distributions of the persona engine. The engine has only
-- shipped under one name, but unpacked installs from preview builds persist
-- across updates, so the list is kept authoritative here rather than in the
-- modScript.
local M = {}

M.legacyExtensionNames = { "dynamicBeamAI", "beamAING", "noAI", "dynamic_beamaing_core" }

-- 0.36.4 is the first public build whose traffic registry exposes per-vehicle
-- roles through getTrafficData. Native cognition (registerBehaviorProvider,
-- getDriverIntent, getTrafficCognitionBudget) arrived with the traffic rework in
-- 0.37.0; earlier builds use the compatibility path, which produces the same
-- persona behavior through the documented ai interface.
M.minimumGameVersion = "0.36.4"
M.nativeCognitionVersion = "0.37.0"

-- Engine.Cognition is the native namespace that backs the traffic provider
-- registry. Probing the namespace is cheaper than probing each function and
-- cannot produce a false positive, because the namespace is only bound when the
-- registry is compiled in.
function M.isNativeCognitionAvailable()
  local ok, available = pcall(function()
    return Engine.Cognition ~= nil
  end)
  return ok and available == true
end

function M.describe()
  if M.isNativeCognitionAvailable() then
    return "native cognition (" .. M.nativeCognitionVersion .. "+)"
  end
  return "compatibility path (" .. M.minimumGameVersion .. "+)"
end

return M
