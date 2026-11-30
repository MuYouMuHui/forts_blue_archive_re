
CommanderApplyModBase = function()
	local multiplier = 0.5
	if active then
		for k, device in ipairs(Weapons) do
			device.MetalRepairCost = multiplier*(device.MetalRepairCost or 0)
			device.EnergyRepairCost = multiplier*(device.EnergyRepairCost or 0)
		end
	end
end
RegisterApplyMod(CommanderApplyModBase)