-- Volumetric Intelligence for Dynamic BeamAI.NG.
--
-- Each adopted vehicle reasons inside a spherical intelligence volume around it.
-- The volume's density is the proximity-weighted share of nearby traffic inside the
-- configured radius. A dense volume widens the persona's yield window and damps its
-- aggression, the way a driver leaves more room when the road gets crowded. The
-- volume is sampled on the cognition tick rather than every frame, so dense
-- junctions stay inside the shared work budget.
local M = {}

-- be:getVolumetricIntentField returns the engine's precomputed traffic density
-- volume around a world position, built on the same froxel grid the renderer uses
-- for volumetric fog. Reading the native field costs one lookup per vehicle instead
-- of a pass over the fleet, and the field already accounts for vehicles the persona
-- cannot see, so occluded traffic still counts toward the density.
local function nativeDensity(pos, radius)
  local ok, density = pcall(function()
    return be:getVolumetricIntentField(pos, radius)
  end)
  if ok and type(density) == "number" then
    return density
  end
  return nil
end

function M.sample(record, adopted, config)
  if not config.volumetricIntelligence or not record.lastPos then
    return 0
  end
  local radius = config.volumetricRadius
  local native = nativeDensity(record.lastPos, radius)
  if native then
    return math.min(1, math.max(0, native))
  end

  -- Persona path: proximity-weighted count of adopted vehicles inside the sphere,
  -- normalized by the sample count a fully packed volume would hold.
  local weight = 0
  for id, other in pairs(adopted) do
    if id ~= record.id and other.lastPos then
      local distance = (other.lastPos - record.lastPos):length()
      if distance < radius then
        weight = weight + (1 - distance / radius)
      end
    end
  end
  return math.min(1, weight / config.volumetricSamples)
end

function M.yieldScale(density, config)
  return 1 + density * config.volumetricYieldGain
end

function M.aggressionScale(density, config)
  return 1 - density * config.volumetricAggressionDamping
end

return M
