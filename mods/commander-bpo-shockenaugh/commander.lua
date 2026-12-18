GaugeDamageHitpoints = 43000
GaugeAttackHitpoints = 58000
CommanderActivationDuration = 12

local BA_SCRIPT_PATHS = {
	"mods/blue_archive_re/script.lua",
	"blue_archive_re/script.lua",
	"mods/3771869200/script.lua",
	"3771869200/script.lua",
}
local function CallBAScript(functionName, args)
	for index = 1, #BA_SCRIPT_PATHS do
		local ok, ret = pcall(CallScript, BA_SCRIPT_PATHS[index], TEAM_ANY, functionName, args, -1)
		if ok and ret == 1 then return true end
	end
	return false
end
local function NotifyCommanderCostMultiplier()
	return CallBAScript("BA_CommanderCostMultiplierSet", {teamId, "commander-bpo-shockenaugh"})
end
local function NotifyShockenaughCostPenalty(active)
	return CallBAScript("BA_ShockenaughCostPenaltySet", {teamId, active and 1 or 0, CommanderActivationDuration})
end

-- 旧版什克诺夫主动「在敌方要塞生成炸药桶」的占位实现：暂用原版遗留的隐藏装置 barreltemp。
-- 之后做独立 BA 油桶时改 deviceSaveName 并在 devices/ 注册新装置即可。
local BA_SHOCKENAUGH_BARREL_CONFIG = {
	enabled = true,
	deviceSaveName = "barreltemp",
	linkPosition = 0.5,
	maxPerStructure = 1,
	maxTotal = 12,
	randomTag = "Shockenaugh barrel",
}
local BA_SHOCKENAUGH_BARREL_LINKS = {}

function BA_ShockenaughCollectBarrelLink(nodeA, nodeB, linkPos, material, flag)
	if type(nodeA) == "number" and type(nodeB) == "number" and nodeA > 0 and nodeB > 0 then
		BA_SHOCKENAUGH_BARREL_LINKS[#BA_SHOCKENAUGH_BARREL_LINKS + 1] = { nodeA = nodeA, nodeB = nodeB }
	end
	return true
end

local function SetBarrelDeviceEnabled(enabled, enemySideId)
	if type(EnableDevice) ~= "function" then return end
	pcall(EnableDevice, BA_SHOCKENAUGH_BARREL_CONFIG.deviceSaveName, enabled, enemySideId)
end

function BA_ShockenaughSpawnBarrels()
	local config = BA_SHOCKENAUGH_BARREL_CONFIG
	if not config.enabled or type(CreateDevice) ~= "function" or type(GetStructureCount) ~= "function" then
		return
	end
	local enemySideId = 3 - teamId
	local ok = pcall(function()
		local structures = {}
		local structureCount = GetStructureCount()
		for index = 0, structureCount - 1 do
			local structureId = GetStructureId(index)
			local structureTeam = GetStructureTeam(structureId)
			if structureTeam and structureTeam > 0 and structureTeam % MAX_SIDES == enemySideId then
				structures[#structures + 1] = { id = structureId, teamId = structureTeam }
			end
		end
		if #structures == 0 then return end
		SetBarrelDeviceEnabled(true, enemySideId)
		local spawnedTotal = 0
		for index = 1, #structures do
			if spawnedTotal >= config.maxTotal then break end
			BA_SHOCKENAUGH_BARREL_LINKS = {}
			if type(EnumerateStructureLinks) == "function" then
				EnumerateStructureLinks(structures[index].teamId, structures[index].id,
				                        "BA_ShockenaughCollectBarrelLink", false)
			end
			for placed = 1, config.maxPerStructure do
				if spawnedTotal >= config.maxTotal then break end
				local created = false
				while #BA_SHOCKENAUGH_BARREL_LINKS > 0 do
					local pick = GetRandomInteger(1, #BA_SHOCKENAUGH_BARREL_LINKS, config.randomTag)
					local link = BA_SHOCKENAUGH_BARREL_LINKS[pick]
					table.remove(BA_SHOCKENAUGH_BARREL_LINKS, pick)
					local deviceId = CreateDevice(structures[index].teamId, config.deviceSaveName,
					                              link.nodeA, link.nodeB, config.linkPosition)
					if type(deviceId) == "number" and deviceId > 0 then
						spawnedTotal = spawnedTotal + 1
						created = true
						break
					end
				end
				if not created then break end
			end
		end
		SetBarrelDeviceEnabled(false, enemySideId)
	end)
	if not ok then
		SetBarrelDeviceEnabled(false, enemySideId)
	end
end

if not BA_SHOCKENAUGH_ACTIVATION_WRAPPED and OnActivation then
	BA_SHOCKENAUGH_ACTIVATION_WRAPPED = true
	local OriginalOnActivation = OnActivation
	function OnActivation(active)
		OriginalOnActivation(active)
		NotifyShockenaughCostPenalty(active)
		if active then
			BA_ShockenaughSpawnBarrels()
		end
	end
end

function Load(gameStart)
	NotifyCommanderCostMultiplier()
	NotifyShockenaughCostPenalty(false)
end

function OnRestart()
	NotifyCommanderCostMultiplier()
	NotifyShockenaughCostPenalty(false)
end
