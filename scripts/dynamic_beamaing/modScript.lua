local extensionName = "dynamicBeamAING"
local compatibility = require("ge/extensions/dynamic_beamaing/compatibility")

-- Hot activation may still have a previous package's persona engine resident in
-- the GE Lua VM. Unload each legacy runtime once; never create a second active
-- engine or an old-name alias, because two engines would both claim authority
-- over the same traffic vehicles and alternate their persona parameters.
for _, legacyName in ipairs(compatibility.legacyExtensionNames) do
  if extensions.isExtensionLoaded(legacyName) then
    extensions.unload(legacyName)
  end
end

-- A modScript is the supported entry point BeamNG's mod manager uses for script
-- mods. Reload explicitly so activating an updated unpacked package cannot leave
-- an older in-memory persona engine behind.
if extensions.isExtensionLoaded(extensionName) then
  extensions.unload(extensionName)
end

extensions.load(extensionName)
-- onExtensionLoaded registers the manual unload mode. Vanilla ge/main.lua accepts
-- either a module table or its name, so registering here again is unnecessary.
