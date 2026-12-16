dofile("scripts/forts.lua")

Faction = "Asia"
StringGroup = "Architect"

DescPassive =
{
	"CheapBracing",
	"CheapBackBracing",
	"BatteryCapacity",
	"StoreCapacity",
	"StructureSpeed",
	"StorageBuildSpeed",
}

DescActive =
{
	"DeviceSpeed",
	"StructureSpeed",
}


GaugeDamageHitpoints = 38250
GaugeAttackHitpoints = 70650
CommanderActivationDuration = 18

local BA_COST_MULTIPLIER_SCRIPT_PATHS = {
	"mods/blue_archive_re/script.lua",
	"blue_archive_re/script.lua",
	"mods/3771869200/script.lua",
	"3771869200/script.lua",
}
local function NotifyCommanderCostMultiplier()
	for index = 1, #BA_COST_MULTIPLIER_SCRIPT_PATHS do
		local ok, ret = pcall(CallScript, BA_COST_MULTIPLIER_SCRIPT_PATHS[index], TEAM_ANY, "BA_CommanderCostMultiplierSet", {teamId, "commander-da-builder"}, -1)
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
