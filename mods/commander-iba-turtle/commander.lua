dofile("scripts/forts.lua")

Faction = "Russia"
StringGroup = "Armourdillo"

DescPassive =
{
	"ArmourCost",
	"ShieldRunCost",
	"DoorSpeed",
	"ArmourMass",
	"APMinigun",
	"RepairStation",
	"IncreasedRepairField",
}

DescActive =
{
	"RepairCost",
	"FastRepair",
	"APSniper",
	"SeeHiddenArmour",
	"SeeHiddenPortals",
}

CommanderActivationDuration = 30

GaugeDamageHitpoints = 40500
GaugeAttackHitpoints = 32400

function OnActivation(active)
	EnableFogOfWarShowArmour(teamId, active)
	
	if active then
		linkRepairCount = 0
		EnumerateLinks(teamId, "RepairEnumeratedLink", 0.9999, 0.9999, "", true)
	end
end

function RepairEnumeratedLink(nodeA, nodeB, saveName, relativeHealth, stress, segmentsOnFire, deviceId)
	RepairLink(nodeA, nodeB)
	linkRepairCount = linkRepairCount + 1

	if deviceId > 0
		and IsDeviceRepairable(deviceId)
		and IsDeviceAvailable(deviceId) then
		RepairDevice(deviceId)
	end
	
	-- continue enumeration
	return true
end

local BA_COST_MULTIPLIER_SCRIPT_PATHS = {
	"mods/blue_archive_re/script.lua",
	"blue_archive_re/script.lua",
	"mods/3771869200/script.lua",
	"3771869200/script.lua",
}
local function NotifyCommanderCostMultiplier()
	for index = 1, #BA_COST_MULTIPLIER_SCRIPT_PATHS do
		local ok, ret = pcall(CallScript, BA_COST_MULTIPLIER_SCRIPT_PATHS[index], TEAM_ANY, "BA_CommanderCostMultiplierSet", {teamId, "commander-iba-turtle"}, -1)
		if ok and ret == 1 then return true end
	end
	return false
end

function Load(gameStart)
	NotifyCommanderCostMultiplier()
end

function OnRestart()
	NotifyCommanderCostMultiplier()
end
