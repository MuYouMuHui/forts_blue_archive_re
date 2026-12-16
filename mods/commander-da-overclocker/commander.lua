dofile("scripts/forts.lua")
dofile("mods/commander-da-overclocker/commander.lua")

Faction = "Asia"
StringGroup = "Overclocker"

GaugeDamageHitpoints = 18000
GaugeAttackHitpoints = 33750

CommanderActivationDuration = 24

local BA_COST_MULTIPLIER_SCRIPT_PATHS = {
	"mods/blue_archive_re/script.lua",
	"blue_archive_re/script.lua",
	"mods/3771869200/script.lua",
	"3771869200/script.lua",
}
local function NotifyCommanderCostMultiplier()
	for index = 1, #BA_COST_MULTIPLIER_SCRIPT_PATHS do
		local ok, ret = pcall(CallScript, BA_COST_MULTIPLIER_SCRIPT_PATHS[index], TEAM_ANY, "BA_CommanderCostMultiplierSet", {teamId, "commander-da-overclocker"}, -1)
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
