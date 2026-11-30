-- Commander Architect (BACU) - Material build time
--
-- Passive : materials build speed +200% -> BuildTime x 2/3(original*0.5)
-- Active  : materials build speed +700% -> BuildTime x 0.125

multiplierMaterialBuildTimePassive = 2/3
multiplierMaterialBuildTimeActive = 0.125

CommanderApplyModBase = function()
	for k, material in ipairs(Materials) do
		if active then
			material.BuildTime = multiplierMaterialBuildTimeActive*(material.BuildTime or 1)
		else
			material.BuildTime = multiplierMaterialBuildTimePassive*(material.BuildTime or 1)
		end
	end
end
RegisterApplyMod(CommanderApplyModBase)
