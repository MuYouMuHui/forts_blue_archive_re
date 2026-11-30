-- Turtle commander, cheaper armor, doors and shields, faster doors

armour = FindMaterial("armour")
if armour then
	armour.Mass = 0.5*armour.Mass
end

door = FindMaterial("door")
if door then
	door.Mass = 0.5*door.Mass
end

function UpdateMaterial(material)
	local multiplier = 0.8
	material.MetalBuildCost = multiplier*(material.MetalBuildCost or 0)
	material.MetalReclaim = multiplier*(material.MetalReclaim or 0)
	material.EnergyBuildCost = multiplier*(material.EnergyBuildCost or 0)
	material.EnergyReclaim = multiplier*(material.EnergyReclaim or 0)
end

function UpdateMaterialRepair(material)
	local multiplier = 0.8
	if active then
		multiplier = 0.5
	end

	material.MetalRepairCost = multiplier*(material.MetalRepairCost or 0)
	material.EnergyRepairCost = multiplier*(material.EnergyRepairCost or 0)
end

-- BACU plates (BA_armor/BA_door series): tougher, lighter, cheaper, faster to build and scrap
local baPlates = {
	BA_armor = true, BA_armor_b = true,
	BA_armor1 = true, BA_armor2 = true, BA_armor3 = true, BA_armor4 = true,
	BA_door = true, BA_door1 = true, BA_door2 = true, BA_door3 = true, BA_door4 = true,
}

local baDoors = {
	BA_door = true, BA_door1 = true, BA_door2 = true, BA_door3 = true, BA_door4 = true,
}

function UpdateMaterialBA(material)
	material.Stiffness = 2*(material.Stiffness or 0)
	material.Mass = 0.15*(material.Mass or 0)
	material.HitPoints = 1.4*(material.HitPoints or 0)
	material.MetalBuildCost = (material.MetalBuildCost or 0)/2
	material.EnergyBuildCost = (material.EnergyBuildCost or 0)/2
	material.BuildTime = (material.BuildTime or 0) - 4
	material.ScrapTime = (material.ScrapTime or 0) - 3
end

CommanderApplyModBase = function()
	local multiplierDoorSpeed = 1.75

	for k, material in ipairs(Materials) do
		if material.SaveName == "armour" or
		   material.SaveName == "door" or
		   material.SaveName == "shield" then
			UpdateMaterial(material)
			if not active then
				UpdateMaterialRepair(material)
			end
		end

		if material.SaveName == "shield" then
			material.HitPoints = 800
			if (material.Stiffness or 0) < 500000 then
				material.Stiffness = 600000
			end
		end

		if baPlates[material.SaveName] then
			UpdateMaterialBA(material)
		end

		if material.SaveName == "door" or baDoors[material.SaveName] then
			material.DoorSpeed = multiplierDoorSpeed*(material.DoorSpeed or 0)
			if material.DoorSpeedClose then
				material.DoorSpeedClose = multiplierDoorSpeed*material.DoorSpeedClose
			end
		end
		
		if active then
			-- half price repair on everything
			UpdateMaterialRepair(material)
		end
	end
end
RegisterApplyMod(CommanderApplyModBase)