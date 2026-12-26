dofile("scripts/forts.lua")

Faction = "BPO"
StringGroup = "Seep"

DescPassive =
{
	"WarheadBurst",
	"SiloDelay",
	"MissileReturn",
	"InvisiblePainting",
	"MissileTargets",
	"SmokeLargerLonger",
}

DescActive =
{
	"ThrustIncrease",
	"ArmouredSwarm",
	"ArmouredEMP",
	"ArmouredRocket",
}

CommanderActivationDuration = 25

GaugeDamageHitpoints = 18000
GaugeAttackHitpoints = 40000


if MarkDevicesOnActive then
	WeaponsToMark =
	{
	"Hibiki",
	"Rei",
	"missile",
	"missileinv",
	"missile2",
	"missile2inv",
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
	"Sena",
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

	-- 同名合并修复:原版 mods/commander-bpo-seep 与本子 mod 同名,commander.lua
	-- 会在同一环境被求值两遍。MarkDevicesOnActive 会把当前 On* 处理器存进
	-- forts_* 再装新包装,二次调用后包装函数经 forts_* 调到自己 → 无限递归
	-- (游戏内 stack overflow)。这里把全局换成幂等版本:已注册过就只刷新
	-- 武器列表,不再重复包装。先加载的一方(无论原版还是本 mod)都会经过
	-- 这个守卫,两种加载顺序都安全。
	if SEEP_MARK_SAFE ~= true then
		SEEP_MARK_SAFE = true
		local origMarkDevicesOnActive = MarkDevicesOnActive
		MarkDevicesOnActive = function(weaponList, effectFile)
			if MarkDevicesOnActiveList ~= nil then
				MarkDevicesOnActiveList = weaponList
				return
			end
			origMarkDevicesOnActive(weaponList, effectFile)
		end
	end

	MarkDevicesOnActive(WeaponsToMark, path .. "/effects/fast_icon.lua")
end

local BA_COST_MULTIPLIER_SCRIPT_PATHS = {
	"mods/blue_archive_re/script.lua",
	"blue_archive_re/script.lua",
	"mods/3771869200/script.lua",
	"3771869200/script.lua",
}
local function NotifyCommanderCostMultiplier()
	for index = 1, #BA_COST_MULTIPLIER_SCRIPT_PATHS do
		local ok, ret = pcall(CallScript, BA_COST_MULTIPLIER_SCRIPT_PATHS[index], TEAM_ANY, "BA_CommanderCostMultiplierSet", {teamId, "commander-bpo-seep"}, -1)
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
