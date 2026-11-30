-- Commander Architect (BACU) - Device / Technology build time
--
-- Passive : devices & technology build speed +100% -> BuildTimeComplete x 0.75
-- Active  : devices & technology build speed +700% -> BuildTimeComplete x 0.125

multiplierDeviceBuildTimePassive = 0.75
multiplierDeviceBuildTimeActive = 0.125

CommanderApplyModBase = function()
	for k, device in ipairs(Devices) do
		if device.Prerequisite ~= "upgrade" then
			if active then
				device.BuildTimeComplete = multiplierDeviceBuildTimeActive*(device.BuildTimeComplete or 1)
			else
				device.BuildTimeComplete = multiplierDeviceBuildTimePassive*(device.BuildTimeComplete or 1)
			end
		end
	end
end
RegisterApplyMod(CommanderApplyModBase)
