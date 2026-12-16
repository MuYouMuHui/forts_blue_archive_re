dofile("scripts/forts.lua")

Faction = "Russia"
StringGroup = "Miser"

DescPassive =
{
	"MineProduction",
	"TurbineProduction",
	"DeviceReclaim",
	"StructureReclaim",
}

DescActive =
{
	"FireCost",
}

GaugeDamageHitpoints = 21110
GaugeAttackHitpoints = 41110

CommanderActivationDuration = 30

isActive = false

CommanderApplyModBase = function()
	local sideId = 1 -- can't be local team, for consistency of enumeration
	local count = GetDeviceTypeCount(sideId) - 1
	for i = 0, count do
		local saveName = GetDeviceTypeSaveNameByIndex(i, sideId)
		if IsDeviceTypeAWeapon(saveName, sideId) then
			AddDeviceNodeEffect(teamId, saveName, "Root", path .. "/effects/dollarsign_icon.lua", false)
		end
	end
end
RegisterApplyMod(CommanderApplyModBase)

local function NotifyCommanderCostMultiplier()
	for index = 1, #MISER_SCRIPT_PATHS do
		local ok, ret = pcall(CallScript, MISER_SCRIPT_PATHS[index], TEAM_ANY, "BA_CommanderCostMultiplierSet", {teamId, "commander-iba-miser"}, -1)
		if ok and ret == 1 then return true end
	end
	return false
end

function Load(gameStart)
	NotifyCommanderCostMultiplier()
end

function OnRestart()
	isActive = false
	local flag = 0
	for index = 1, #MISER_SCRIPT_PATHS do
		local ok, ret = pcall(CallScript, MISER_SCRIPT_PATHS[index], TEAM_ANY, "BA_MiserDiscountSet", {teamId, flag}, -1)
		if ok and ret == 1 then break end
	end
	NotifyCommanderCostMultiplier()
end

-- 跨脚本通道：指挥官脚本无法直接调用模组脚本全局函数，
-- 官方 CallScript 的脚本路径使用小写模组文件夹名（已实测）
MISER_SCRIPT_PATHS = {
	"mods/blue_archive_re/script.lua",
	"blue_archive_re/script.lua",
	"mods/3771869200/script.lua",
	"3771869200/script.lua",
}

function OnActivation(active)
	-- 主动技能：本方队伍 BA 武器 COST 乘算折扣（只作用于自己队伍）
	local flag = active and 1 or 0
	for index = 1, #MISER_SCRIPT_PATHS do
		local ok, ret = pcall(CallScript, MISER_SCRIPT_PATHS[index], TEAM_ANY, "BA_MiserDiscountSet", {teamId, flag}, -1)
		if ok and ret == 1 then
			break
		end
	end

	if GetLocalTeamId()%MAX_SIDES ~= teamId then return end

	isActive = active

	local sideId = 1
	for i = 0, GetDeviceTypeCount(sideId) - 1 do
		local saveName = GetDeviceTypeSaveNameByIndex(i, sideId)
		if IsDeviceTypeAWeapon(saveName, sideId) then
			ConfigureDeviceNodeEffect(teamId, saveName, "Root", active, false)
		end
	end
end

function OnDeviceTeamUpdated(oldTeamId, newTeamId, deviceId, saveName)
	if oldTeamId%MAX_SIDES == sideId or newTeamId%MAX_SIDES == teamId then
		if IsDeviceTypeAWeapon(saveName, 1) then
			ConfigureDeviceNodeEffect(newTeamId, saveName, "Root", isActive and newTeamId%MAX_SIDES == teamId, false)
		end
	end
end

function OnDeviceCompleted(deviceTeamId, deviceId, saveName)
	OnDeviceTeamUpdated(0, deviceTeamId, deviceId, saveName)
end
