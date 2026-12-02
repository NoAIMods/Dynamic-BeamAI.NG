-- Dynamic BeamAI.NG
-- Human-authored driver behavior engine for BeamNG.drive traffic.
-- Early Access. Copyright (c) 2026 NoAIMods.
--
-- Architecture
--
--   Traffic registry ──▶ Adoption ──▶ Persona assignment ──▶ Driver model (vehicle VM)
--                                              │
--                                              └──▶ Cognition ──▶ Intent journal ──▶ Telemetry ──▶ Cognition Monitor
--
-- The engine adopts vanilla traffic vehicles, assigns each a handcrafted persona
-- and hands that persona to the vehicle-side driver model. Cognition then resolves
-- a per-vehicle intent under a shared work budget, and the journal and telemetry
-- expose the result to the UI. Nothing in this pipeline samples a model; every
-- decision traces back to an authored persona value.
local M = {}
local compatibility = require("ge/extensions/dynamic_beamaing/compatibility")
local personas = require("ge/extensions/dynamic_beamaing/personas")
local cognition = require("ge/extensions/dynamic_beamaing/cognition")
local intentJournal = require("ge/extensions/dynamic_beamaing/intentJournal")
local workBudget = require("ge/extensions/dynamic_beamaing/workBudget").new()
local telemetry = require("ge/extensions/dynamic_beamaing/telemetry")
local volumetricIntelligence = require("ge/extensions/dynamic_beamaing/volumetricIntelligence")

M.dependencies = { "gameplay_traffic" }

local logTag = "dynamicBeamAING"
local configPath = "scripts/dynamic_beamaing/config"
local driverExtensionName = "dynamicBeamAINGDriver"
local telemetryHook = "DynamicBeamAINGTelemetry"
local fallbackVersion = "0.1.0-early-access"

M.enabled = false
M.version = fallbackVersion

local defaults = {
  enabled = true,
  autoAdoptTraffic = true,
  adoptPlayerVehicle = false,
  adoptPoliceVehicles = false,
  adoptionScanInterval = 1.25,
  adoptionMaxPerTick = 3,
  cognitionInterval = 0.0333333333,
  cognitionMaxPerTick = 6,
  cognitionBudgetMs = 1.5,
  cognitionBudgetFloorMs = 0.25,
  sharedWorkBudgets = true,
  adaptiveCognition = true,
  intentSmoothing = true,
  laneSemantics = true,
  volumetricIntelligence = true,
  volumetricRadius = 40,
  volumetricSamples = 8,
  volumetricYieldGain = 0.35,
  volumetricAggressionDamping = 0.3,
  intentSmoothingFactor = 0.18,
  intentConfidenceFloor = 0.35,
  intentConfidenceCeiling = 0.97,
  intentHorizonMin = 1.2,
  intentHorizonMax = 9.5,
  intentHysteresis = 0.06,
  yieldWindowMin = 0.4,
  yieldWindowMax = 4.0,
  mirrorCheckJitter = 0.15,
  personaSeedSalt = 7919,
  personaReapplyInterval = 12,
  personaReapplyJitter = 0.35,
  telemetryInterval = 0.25,
  telemetryHistory = 120,
  journalCapacity = 24,
  journalMinSpacing = 0.4,
  roadSemanticsCacheCell = 12,
  roadSemanticsCacheMax = 2048,
  driverReportTimeout = 3,
  teleportDistance = 25,
  minimumSpeedForIntent = 0.8,
  welcomeMessage = true,
}

local config = {}

local adopted = {}
local adoptedCount = 0
local simTime = 0
local scanTimer = 0
local cognitionTimer = 0
local telemetryTimer = 0
local providerRegistered = false
local nativeCognition = false
local lastBudgetMs = 0
local lastBudgetUsedMs = 0

local stats = {
  adopted = 0,
  released = 0,
  intents = 0,
  reapplied = 0,
  reports = 0,
  nativeReports = 0,
  compatibilityReports = 0,
}

-- Configuration ---------------------------------------------------------------

-- Merge the shipped config over the defaults. scripts/ is part of the mounted
-- package path for script mods, so require resolves the shipped config without a
-- virtual-filesystem read. The defaults remain authoritative for any key the
-- config omits, which keeps older configs forward compatible, and unknown keys
-- are dropped so a typo cannot introduce a setting the engine never reads.
local function loadConfig()
  config = deepcopy(defaults)
  local ok, userConfig = pcall(require, configPath)
  if ok and type(userConfig) == "table" then
    for key, value in pairs(userConfig) do
      if defaults[key] ~= nil then
        config[key] = value
      end
    end
  end
end

-- The mod manager mounts the package root, so /info.json is the same manifest it
-- reads at activation. Reading it here keeps the runtime version and the repository
-- listing in lockstep without a second hard-coded string.
local function readVersion()
  local ok, info = pcall(jsonReadFile, "/info.json")
  if ok and type(info) == "table" and type(info.version) == "string" then
    return info.version
  end
  return fallbackVersion
end

-- Provider registration -------------------------------------------------------

-- registerBehaviorProvider is the traffic planner's provider registry from the
-- traffic rework. A registered provider is consulted before the vanilla lane and
-- gap decisions, which lets personas own the decision instead of nudging the
-- planner after the fact. Previously the engine re-applied persona parameters on a
-- timer to win against the planner; registration replaces that race entirely, and
-- the reapply timer below remains only for builds without the registry. The
-- registry rejects duplicate names, so a hot reload cannot register twice.
local function registerProvider()
  -- Two protected layers are intentional. The inner layer isolates a provider
  -- registry that throws; the outer layer isolates the inner call itself, so a
  -- registry that succeeds on a future build cannot bypass the compatibility route
  -- and leave the engine in a partially registered state.
  local ok, registered = pcall(pcall, function()
    return gameplay_traffic.registerBehaviorProvider("dynamicBeamAING", M)
  end)
  providerRegistered = ok and registered == true
  nativeCognition = compatibility.isNativeCognitionAvailable()
  log("I", logTag, "Cognition: " .. compatibility.describe())
end

-- Called by the provider registry before the planner resolves a lane or gap
-- decision. Returning nil defers to the planner, which is the documented way for
-- a provider to accept the vanilla decision for vehicles it does not manage.
function M.onBehaviorQuery(vehId, query)
  local record = adopted[vehId]
  if not record then
    return nil
  end
  if query == "gap" then
    return record.yieldWindow or record.persona.yieldWindow
  elseif query == "lane" then
    return record.persona.laneDiscipline and "keep" or "free"
  elseif query == "aggression" then
    return record.persona.aggression
  end
  return nil
end

-- Adoption --------------------------------------------------------------------

-- getTrafficData is the vanilla traffic registry keyed by vehicle id. Membership
-- in it is the only reliable signal that a vehicle is ambient traffic: parked
-- vehicles, scenario vehicles and the player are never registered there.
local function trafficEntry(vehId)
  local ok, data = pcall(function()
    return gameplay_traffic.getTrafficData()
  end)
  if ok and type(data) == "table" then
    return data[vehId]
  end
  return nil
end

-- Police vehicles run pursuit logic on top of traffic mode. A persona would
-- overwrite their aggression mid-pursuit, so they stay with the vanilla planner
-- unless the config explicitly opts in.
local function isPolice(entry)
  local role = type(entry) == "table" and entry.role
  local name = type(role) == "table" and role.name
  return name == "police"
end

-- Persona assignment is a pure function of the vehicle id and the salt. Traffic
-- recycles vehicles by moving them rather than respawning, so the id is stable for
-- the lifetime of a traffic slot and the slot keeps one personality.
local function personaFor(vehId)
  local seed = (vehId * 2654435761 + config.personaSeedSalt) % 4294967296
  return personas.pick(seed / 4294967296)
end

local function sendPersona(veh, record)
  local persona = record.persona
  if record.volumetricDensity and record.volumetricDensity > 0 then
    persona = deepcopy(record.persona)
    persona.aggression = persona.aggression * volumetricIntelligence.aggressionScale(record.volumetricDensity, config)
  end
  local payload = serialize(persona)
  veh:queueLuaCommand(string.format(
    "extensions.load(%q) if extensions.%s then extensions.%s.applyPersona(%s) end",
    driverExtensionName, driverExtensionName, driverExtensionName, payload))
  record.sentAt = simTime
end

local function scheduleReapply(record)
  local jitter = (math.random() - 0.5) * 2 * config.personaReapplyJitter
  record.nextReapply = simTime + config.personaReapplyInterval * (1 + jitter)
end

local function adopt(vehId, persona)
  if adopted[vehId] then
    return adopted[vehId]
  end
  local veh = be:getObjectByID(vehId)
  if not veh then
    return nil
  end
  local record = {
    id = vehId,
    persona = persona or personaFor(vehId),
    adoptedAt = simTime,
    intent = nil,
    smoothedConfidence = nil,
    yieldWindow = nil,
    lastJournal = -math.huge,
    lastPos = nil,
    report = nil,
  }
  record.smoothedConfidence = record.persona.baseConfidence
  scheduleReapply(record)
  adopted[vehId] = record
  adoptedCount = adoptedCount + 1
  stats.adopted = stats.adopted + 1
  sendPersona(veh, record)
  workBudget:sync(adopted)
  return record
end

local function release(vehId)
  local record = adopted[vehId]
  if not record then
    return
  end
  adopted[vehId] = nil
  adoptedCount = adoptedCount - 1
  stats.released = stats.released + 1
  local veh = be:getObjectByID(vehId)
  if veh then
    veh:queueLuaCommand(string.format(
      "if extensions.%s then extensions.%s.release() end", driverExtensionName, driverExtensionName))
  end
  workBudget:sync(adopted)
end

local function scanForTraffic()
  if not config.autoAdoptTraffic then
    return
  end
  local budget = config.adoptionMaxPerTick
  local playerId = be:getPlayerVehicleID(0)
  for _, veh in ipairs(getAllVehicles()) do
    if budget <= 0 then
      break
    end
    local id = veh:getID()
    if not adopted[id] then
      local eligible
      if id == playerId then
        eligible = config.adoptPlayerVehicle
      else
        local entry = trafficEntry(id)
        eligible = entry ~= nil and (config.adoptPoliceVehicles or not isPolice(entry))
      end
      if eligible then
        adopt(id)
        budget = budget - 1
      end
    end
  end

  -- Release vehicles that left the traffic registry, for example when traffic is
  -- deactivated or a vehicle is taken over by a scenario.
  for id in pairs(adopted) do
    if id ~= playerId and trafficEntry(id) == nil then
      release(id)
    end
  end
end

-- Cognition -------------------------------------------------------------------

local function think(record)
  local veh = be:getObjectByID(record.id)
  if not veh then
    return
  end

  local pos = vec3(veh:getPosition())
  local speed = vec3(veh:getVelocity()):length()

  -- A jump larger than the teleport distance means traffic recycled the vehicle to
  -- a new slot. Its previous intent belongs to a different road, so it is dropped
  -- rather than smoothed into the new one.
  if record.lastPos and (pos - record.lastPos):length() > config.teleportDistance then
    record.intent = nil
    record.smoothedConfidence = record.persona.baseConfidence
  end
  record.lastPos = pos

  record.yieldWindow = cognition.yieldWindow(record.id, record.persona, config)
  record.volumetricDensity = volumetricIntelligence.sample(record, adopted, config)
  record.yieldWindow = record.yieldWindow * volumetricIntelligence.yieldScale(record.volumetricDensity, config)
  cognition.roadSemantics(pos, config)

  if speed >= config.minimumSpeedForIntent then
    local intent = cognition.resolveIntent(record.id, record.persona, simTime, speed, config)
    if config.intentSmoothing then
      local delta = intent.confidence - record.smoothedConfidence
      if math.abs(delta) > config.intentHysteresis then
        record.smoothedConfidence = record.smoothedConfidence + delta * config.intentSmoothingFactor
      end
    else
      record.smoothedConfidence = intent.confidence
    end

    local changed = not record.intent or record.intent.kind ~= intent.kind
    record.intent = intent
    stats.intents = stats.intents + 1

    if changed and simTime - record.lastJournal >= config.journalMinSpacing then
      record.lastJournal = simTime
      intentJournal.push(simTime, string.format("%s #%d resolved %s intent (%.2f)",
        record.persona.name, record.id, intent.kind, record.smoothedConfidence))
    end
  end

  -- The vanilla traffic system resets ai parameters when it recycles or re-roles a
  -- vehicle. With a registered provider this never matters; without one, periodic
  -- reapplication keeps the persona authoritative.
  if not providerRegistered and simTime >= record.nextReapply then
    sendPersona(veh, record)
    scheduleReapply(record)
    stats.reapplied = stats.reapplied + 1
  end
end

local function cognitionTick()
  local budgetMs = config.sharedWorkBudgets and cognition.budgetMs(config) or math.huge
  workBudget:begin(budgetMs)
  workBudget:run(adopted, config.cognitionMaxPerTick, think)
  lastBudgetMs = budgetMs == math.huge and config.cognitionBudgetMs or budgetMs
  lastBudgetUsedMs = workBudget.usedMs
end

-- Telemetry -------------------------------------------------------------------

local function snapshot()
  return telemetry.build({
    version = M.version,
    enabled = M.enabled,
    adopted = adopted,
    personas = personas,
    journal = intentJournal,
    config = config,
    budgetMs = lastBudgetMs,
    budgetUsedMs = lastBudgetUsedMs,
  })
end

-- Driver model reports --------------------------------------------------------

-- Every vehicle reports which driver model applied its persona, and getStats exposes the split.
function M.onDriverModelReport(vehId, report)
  local record = adopted[vehId]
  if not record then
    return
  end
  record.report = report
  stats.reports = stats.reports + 1
  if type(report) == "table" and report.path == "native" then
    stats.nativeReports = stats.nativeReports + 1
  else
    stats.compatibilityReports = stats.compatibilityReports + 1
    log("D", logTag, string.format("Vehicle %d: persona %s applied through the compatibility path",
      vehId, tostring(report and report.persona)))
  end
end

-- Hooks -----------------------------------------------------------------------

local function onUpdate(dtReal, dtSim, dtRaw)
  if not M.enabled then
    return
  end
  simTime = simTime + dtSim
  cognition.setFrameDt(dtReal)

  scanTimer = scanTimer + dtReal
  if scanTimer >= config.adoptionScanInterval then
    scanTimer = 0
    scanForTraffic()
  end

  cognitionTimer = cognitionTimer + dtSim
  if cognitionTimer >= config.cognitionInterval then
    cognitionTimer = 0
    cognitionTick()
  end

  telemetryTimer = telemetryTimer + dtReal
  if telemetryTimer >= config.telemetryInterval then
    telemetryTimer = 0
    guihooks.trigger(telemetryHook, snapshot())
  end
end

local function onVehicleDestroyed(vehId)
  if adopted[vehId] then
    adopted[vehId] = nil
    adoptedCount = adoptedCount - 1
    workBudget:sync(adopted)
  end
end

local function onClientEndMission()
  adopted = {}
  adoptedCount = 0
  intentJournal.clear()
  cognition.resetCache()
  workBudget:sync(adopted)
end

local function onExtensionLoaded()
  setExtensionUnloadMode(M, "manual")
  loadConfig()
  M.version = readVersion()
  intentJournal.setCapacity(config.journalCapacity)
  math.randomseed(os.time())
  registerProvider()
  M.enabled = config.enabled
  log("I", logTag, string.format("Dynamic BeamAI.NG %s: human-authored persona engine online. No AI.", M.version))
  if config.welcomeMessage then
    ui_message("Dynamic BeamAI.NG " .. M.version .. " · Early Access · No AI", 6, logTag, "info")
  end
end

local function onExtensionUnloaded()
  for id in pairs(adopted) do
    release(id)
  end
end

-- Public API ------------------------------------------------------------------

local function setEnabled(value)
  M.enabled = value and true or false
  if not M.enabled then
    for id in pairs(adopted) do
      release(id)
    end
  end
end

-- Flags take effect on the next cognition tick. Each flag is read at the point of
-- use rather than cached, so toggling from the Cognition Monitor never needs a
-- reload.
local flagNames = { adaptiveCognition = true, sharedWorkBudgets = true, intentSmoothing = true, laneSemantics = true, volumetricIntelligence = true }

local function setFlag(name, value)
  if not flagNames[name] then
    log("W", logTag, "Unknown flag: " .. tostring(name))
    return
  end
  config[name] = value and true or false
end

local function setPersona(vehId, key)
  local persona = personas.get(key)
  if not persona then
    log("W", logTag, "Unknown persona: " .. tostring(key))
    return
  end
  local record = adopted[vehId] or adopt(vehId, persona)
  if not record then
    return
  end
  record.persona = persona
  record.smoothedConfidence = persona.baseConfidence
  local veh = be:getObjectByID(vehId)
  if veh then
    sendPersona(veh, record)
  end
end

local function getPersonas()
  return personas.list()
end

local function getTelemetry()
  return snapshot()
end

local function getStats()
  local out = deepcopy(stats)
  out.managed = adoptedCount
  out.providerRegistered = providerRegistered
  out.nativeCognition = nativeCognition
  return out
end

M.onUpdate = onUpdate
M.onVehicleDestroyed = onVehicleDestroyed
M.onClientEndMission = onClientEndMission
M.onExtensionLoaded = onExtensionLoaded
M.onExtensionUnloaded = onExtensionUnloaded

M.setEnabled = setEnabled
M.setFlag = setFlag
M.setPersona = setPersona
M.getPersonas = getPersonas
M.getTelemetry = getTelemetry
M.getStats = getStats

return M
