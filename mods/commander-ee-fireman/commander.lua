dofile("scripts/forts.lua")

Faction = ""
StringGroup = "Fireman"

DescPassive =
{
	"MortarsIncendiary",
	"CannonsIncendiary",
	"Cannon20mmIncendiary",
	"FastExtinguish",
	"SlowFire",
	"FirebeamPenetration",
	"FirebeamDuration",
	"ArmourBlocks",
	"NoFlamingMissileExpiry",
	"FireAlarm",
}

DescActive =
{
	"ProjectilesIncendiaryAoE",
	"WarheadIncendiary",
}

GaugeDamageHitpoints = 26640
GaugeAttackHitpoints = 47520
CommanderActivationDuration = 22

isActive = false

WeaponsToMark =
{
	"Hibiki",
	"Rei",
	"machinegun",
	"minigun",
	"sniper",
	"sniper2",
	"mortar2",
	"missile",
	"missile2",
	"cannon",
	"zapper",
	"fireball_cannon",
	"emp_beam",
	"lightningbeam",
	"striker",
	"Alice",
	"Ayane",
	"Azusa",
	"AzusaA",
	"Hanako",
	"Hare",
	"Hina",
	"Hina2",
	"Hinata",
	"Hoshino",
	"Ibuki",
	"Iori",
	"Iroha",
	"Iroha2",
	"Junko",
	"Karin",
	"Kayoko",
	"Midori",
	"Mika",
	"MikaW",
	"Momoi",
	"Mutsuki",
    "Nagisa",
	"Serika",
	"Serika2",
	"Shiroko",
	"Suzumi",
	"Miyako",
	"Saki",
	"Niko",
	"Kurumi",
	"Otogi",
	"Nozomi",
	"Maki",
	"Koharu",
	"Reisa",
	"MomoiM",
	"MidoriM",
	"AliceM",
	"SerikaS",
	"HoshinoA",
	"HoshinoS",
	"Yuzu",
	"YuzuM",
	"AliceA",
	"Hiyori",
	"HiyoriS",
	"Nonomi",
	"Misaki",
	"Saori",
}

CommanderApplyModBase = function()
	for k,v in ipairs(WeaponsToMark) do
		AddDeviceNodeEffect(teamId, v, "Root", path .. "/effects/fire_icon.lua", false)
	end
end
RegisterApplyMod(CommanderApplyModBase)

local BA_COST_MULTIPLIER_SCRIPT_PATHS = {
	"mods/blue_archive_re/script.lua",
	"blue_archive_re/script.lua",
	"mods/3771869200/script.lua",
	"3771869200/script.lua",
}
local function NotifyCommanderCostMultiplier()
	for index = 1, #BA_COST_MULTIPLIER_SCRIPT_PATHS do
		local ok, ret = pcall(CallScript, BA_COST_MULTIPLIER_SCRIPT_PATHS[index], TEAM_ANY, "BA_CommanderCostMultiplierSet", {teamId, "commander-ee-fireman"}, -1)
		if ok and ret == 1 then return true end
	end
	return false
end

function Load(gameStart)
	NotifyCommanderCostMultiplier()
end

function OnRestart()
	isActive = false
	NotifyCommanderCostMultiplier()
end

function OnActivation(active)
	local localTeamId = GetLocalTeamId()
	if localTeamId%MAX_SIDES ~= teamId%MAX_SIDES then return end

	isActive = active

	for k,v in ipairs(WeaponsToMark) do
		ConfigureDeviceNodeEffect(teamId, v, "Root", active, false)
	end
end

function OnDeviceTeamUpdated(oldTeamId, newTeamId, deviceId, saveName)
	if oldTeamId%MAX_SIDES == teamId or newTeamId%MAX_SIDES == teamId then
		if TrackingType(saveName, WeaponsToMark) then
			ConfigureDeviceNodeEffect(newTeamId, saveName, "Root", isActive and newTeamId%MAX_SIDES == teamId, false)
		end
	end
end

function OnDeviceCompleted(deviceTeamId, deviceId, saveName)
	OnDeviceTeamUpdated(0, deviceTeamId, deviceId, saveName)
end
