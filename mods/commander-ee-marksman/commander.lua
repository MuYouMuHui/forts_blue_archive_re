dofile("scripts/forts.lua")

Faction = ""
StringGroup = "EagleEye"

DescPassive =
{
	"SniperBuildSpeed",
	"SniperGroups",
	"SniperDeviation",
	"SniperReload",
	"MinigunAntiAir",
	"MinigunSpinUp",
	"LaserSights",
}

DescActive =
{
	-- 2026-11-30：旧「爆弹」效果换成 BA 武器溅射强化（+20% 伤害 / +15% 范围）
	"ExplosiveRounds",
	"MachineGunExtraRounds",
}

GaugeDamageHitpoints = 16500
GaugeAttackHitpoints = 27500
CommanderActivationDuration = 24

WeaponsToMark =
{
	"minigun",
	"sniper",
	"sniper2",
	"Hibiki",
	"Rei",
	-- 以下武器的射弹在 projectile_list.lua 中附加了爆炸弹药
	"Alice",
	"Azusa",
	"Hanako",
	"Hare",
	"Hina2",
	"Hinata",
	"Ibuki",
	"Iori",
	"Iroha2",
	"Junko",
	"Karin",
	"Kayoko",
	"Koharu",
	"Kurumi",
	"Maki",
	"Mika",
	"Midori",
	"Momoi",
	"Mutsuki",
	"Nagisa",
	"Niko",
	"Nozomi",
	"Otogi",
	"Saki",
	"Sena",
	"Serika2",
	"Shiroko",
	"Hoshino",
	"Suzumi",
	"Iroha",
	"Ayane",
	"Miyako",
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
}

WeaponsWithSights =
{
	"sniper",
	"sniper2",
	"minigun",
	"cannon",
	"20mmcannon",
	"flak",
	"shotgun",
	"Alice",
	"Azusa",
	"DFL",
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
	"Koharu",
	"Kurumi",
	"Maki",
	"Midori",
	"Mika",
	"Miyako",
	"Miyu",
	"Momoi",
	"Mutsuki",
	"Nagisa",
	"Niko",
	"Nozomi",
	"Otogi",
	"Saki",
	"Serika",
	"Serika2",
	"Shiroko",
	"Suzumi",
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
	"Hibiki",
	"Rei",
}

isActive = false

CommanderApplyModBase = function()
	for k,v in ipairs(WeaponsToMark) do
		AddDeviceNodeEffect(teamId, v, "Root", path .. "/effects/explosives_icon.lua", false)
	end
end
RegisterApplyMod(CommanderApplyModBase)

function OnRestart()
	isActive = false
end

function OnActivation(active)
	if GetLocalTeamId()%MAX_SIDES ~= teamId then return end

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

function TryShowTip(saveName)
	local id = GetLocalSelectedDeviceId()
	if id > 0 and not tipShown then
		local currSaveName = GetDeviceType(id)
		if saveName == currSaveName and TrackingType(saveName, WeaponsWithSights) then
			if IsDeviceFullyBuilt(id) then
				ShowTip("ui/textures/HUD/tips/Tip-LaserSight.dds", "TipAdjustLaserSights")
				tipShown = true
			elseif IsDeviceFullyBuilt(id) then
				ScheduleCall(3, TryShowTip, saveName)
			end
		end
	end
end

function OnDeviceSelected(saveName)
	if TipsEnabled() and GetLocalTeamId()%MAX_SIDES == teamId and not tipShown and TrackingType(saveName, WeaponsWithSights) then
		ScheduleCall(3, TryShowTip, saveName)
	end
end
