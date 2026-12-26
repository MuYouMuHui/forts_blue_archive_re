--------------------------------------------------------------------
-- 雷枭（commander-fb-fulminator）BA 闪电补丁
-- 原版被动只给 ProjectilesToElectrify 里的 11 个弹名放闪电；这里把 BA 的 77 条伤害弹
-- 按 小型/中型/大型/重型 四档接进同一套机制（档位沿用终结者 BA_DAMAGE_CLASSES 的口径）。
--   档位  主动链击充能  被动锥角    判定半径  伤害口径
--   小型       1       后 ±36°       500    总伤害 × 2 × 0.7（≤35）
--   中型       2       后 ±48°       750    直伤 × 1.5 × 0.6（≤60）
--   大型       3       后 ±60°      1000    直伤 × 0.8（≤120）
--   重型       4       后 ±72°      1100    直伤 × 0.7（≤175）
-- 伤害值写在 weapons/projectile_list.lua 的 BA_ZAP_DAMAGE（"electrified<弹名>" 参数载体），
-- 本文件的档位表必须与那份同步；改档位/加弹名要两个文件一起动。
--------------------------------------------------------------------
CommanderActivationDuration = 24
GaugeDamageHitpoints = 24000
GaugeAttackHitpoints = 48000
local BA_ZAP_TIERS = {
    {charges = 1, angleDegrees = 36, radius = 500},  -- 小型
    {charges = 2, angleDegrees = 48, radius = 750},  -- 中型
    {charges = 3, angleDegrees = 60, radius = 1000}, -- 大型
    {charges = 4, angleDegrees = 72, radius = 1100}  -- 重型
}

local BA_ZAP_TIER_OF = {
    -- 小型
    ["BA_Ibuki2"] = 1,
    ["BA_Mutsuki3"] = 1,
    ["BA_Mutsuki3R"] = 1,
    ["BA_Mutsuki3Y"] = 1,
    ["BA_Mutsuki3B"] = 1,
    ["BA_Mutsuki3G"] = 1,
    ["BA_Mutsuki"] = 1,

    -- 中型
    ["BA_Hanako_1"] = 2,
    ["BA_Maki3"] = 2,
    ["BA_Maki3R"] = 2,
    ["BA_Maki3Y"] = 2,
    ["BA_Maki3B"] = 2,
    ["BA_Maki3G"] = 2,
    ["BA_Maki3P"] = 2,
    ["BA_Serika2"] = 2,
    ["BA_Saki3"] = 2,
    ["BA_Niko2"] = 2,
    ["BA_Niko3"] = 2,
    ["BA_Hoshino2"] = 2,
    ["BA_Hoshino3"] = 2,
    ["BA_Kurumi2"] = 2,
    ["BA_Reisa2"] = 2,
    ["BA_Azusa2"] = 2,
    ["BA_AzusaA2"] = 2,
    ["BA_Momoi_s"] = 2,
    ["BA_MomoiL_s"] = 2,
    ["BA_SerikaS_Water"] = 2,
    ["BA_HoshinoS_Water"] = 2,
    ["BA_AliceA_LaserImpact"] = 2,
    ["BA_AliceA_LaserExp"] = 2,
    ["BA_AliceA_LaserExp2"] = 2,
    ["BA_HoshinoS_Shell"] = 2,
    ["BA_Miyako2"] = 2,
    ["BA_Miyako3"] = 2,
    ["BA_HareA"] = 2,
    ["BA_HareC"] = 2,
    ["BA_AliceA_Laser"] = 2,
    ["BA_Azusa_a"] = 2,
    ["BA_AzusaA_a"] = 2,

    -- 大型
    ["BA_Suzumi"] = 3,
    ["BA_Koharu"] = 3,
    ["BA_Hinata2"] = 3,
    ["BA_Hinata2a"] = 3,
    ["BA_Nagisa2"] = 3,
    ["BA_Nagisa2a"] = 3,
    ["BA_Midori_s"] = 3,
    ["BA_Iroha2"] = 3,
    ["BA_Iroha3"] = 3,
    ["BA_Azusa_b"] = 3,
    ["BA_AzusaA_b"] = 3,
    ["BA_Iori2"] = 3,
    ["BA_Iori3"] = 3,
    ["BA_Shiroko2"] = 3,
    ["BA_Junko2"] = 3,
    ["BA_Mika_s"] = 3,
    ["BA_MikaW_s"] = 3,
    ["BA_Mika_l2"] = 3,
    ["BA_HoshinoA_Shell"] = 3,
    ["BA_HoshinoA_BuckShot"] = 3,
    ["BA_AliceA_Shot"] = 3,
    ["BA_Hibiki_Shell"] = 3,
    ["BA_Rei"] = 3,
    ["BA_Hiyori"] = 3,
    ["BA_HiyoriS"] = 3,
    ["BA_Hiyori_Elite"] = 3,
    ["BA_HiyoriS_Elite"] = 3,
    ["BA_Nonomi_Shell"] = 3,
    ["BA_Shiroko"] = 3,
    ["BA_Shiroko3"] = 3,

    -- 重型
    ["BA_Karin3"] = 4,
    ["BA_Kayoko2"] = 4,
    ["BA_Hina2"] = 4,
    ["BA_Misaki_Rocket"] = 2,
    ["BA_Saori_Heavy"] = 3,
    ["BA_Saori_Shot"] = 2,
    ["BA_Misaki_Rocket_Elite"] = 2,
    ["BA_Saori_Heavy_Elite"] = 3,
    ["BA_Saori_Shot_Elite"] = 2,
    ["BA_Otogi2"] = 4,
    ["BA_Otogi3"] = 4,
    ["BA_Alice"] = 4,
    ["BA_Alice2"] = 4,
    ["BA_Momoi1M_s"] = 4,
    ["BA_MidoriM_s"] = 4,
    ["BA_Yuzu"] = 4,
    ["BA_YuzuM"] = 4,
    ["BA_AliceU3"] = 4,
    ["BA_AliceU2"] = 4,
    ["BA_AliceM"] = 4,
    ["BA_Otogi"] = 4
}

-- 每个弹种一条配置：扫描时只查一次表（免掉三次字符串查找与每帧拼载体名）
local BA_ZAP_CONFIG = {}

for saveName, tier in pairs(BA_ZAP_TIER_OF) do
    local tierConfig = BA_ZAP_TIERS[tier]
    BA_ZAP_CONFIG[saveName] = {
        charges = tierConfig.charges,
        angle = tierConfig.angleDegrees * math.pi / 180,
        radius = tierConfig.radius,
        carrier = "electrified" .. saveName
    }
end

-- 原版的逐帧扫描只认它自己的 11 个弹名。扫描期间让 GetZaps 对 BA 弹名返回 0，
-- 避免同一颗弹先被原版参数（1 充能 / 45° / 1000）电一次、再被下面的档位参数电一次。
local BA_ZAP_EFFECT = "mods/commander-fb-fulminator/effects/zapper_chain.lua"
local BA_vanillaUpdateProjectiles = UpdateProjectiles
local BA_vanillaGetZaps = GetZaps
local BA_zapInVanillaScan = false
local BA_ZAP_MAX_CALLS_PER_FRAME = 8 -- 单帧最多发起几次链式搜索
local BA_zapTargets = {} -- 每帧重建的敌方装置坐标，用于便宜的半径预筛

function GetZaps(saveName)
    local config = BA_ZAP_CONFIG[saveName]
    if config and not BA_zapInVanillaScan then
        return config.charges
    end
    return BA_vanillaGetZaps(saveName)
end

function BA_ZapScanOwnProjectiles()
    local count = ProjectileCount(teamId)
    if count <= 0 then
        return -- 场上没有本方射弹时直接退出，不进入逐帧检索
    end

    -- 每帧重建一次敌方（含中立 0 方）装置坐标：纯点查询，比 ZapClosestTarget 内部的
    -- 逐目标 CastRay 便宜一个数量级，用来挡掉"离要塞还很远"的射弹
    local targetCount = 0
    for pass = 1, 2 do
        local side = pass == 1 and (3 - teamId) or 0
        local deviceCount = GetDeviceCountSide(side)
        for index = 0, deviceCount - 1 do
            targetCount = targetCount + 1
            BA_zapTargets[targetCount] =
                GetDeviceCentrePosition(GetDeviceIdSide(side, index))
        end
    end
    if targetCount <= 0 then
        return
    end

    local discharged = data.PassiveDischargedProjectiles
    local calls = 0
    for index = 0, count - 1 do
        local nodeId = GetProjectileId(teamId, index)
        if discharged[nodeId] == nil then
            local config = BA_ZAP_CONFIG[GetNodeProjectileSaveName(nodeId)]
            if config then
                local position = NodePosition(nodeId)
                local maxSqr = config.radius * config.radius
                local inRange = false
                for targetIndex = 1, targetCount do
                    local target = BA_zapTargets[targetIndex]
                    local dx = target.x - position.x
                    local dy = target.y - position.y
                    local dz = target.z - position.z
                    if dx * dx + dy * dy + dz * dz < maxSqr then
                        inRange = true
                        break
                    end
                end
                if inRange and calls < BA_ZAP_MAX_CALLS_PER_FRAME then
                    calls = calls + 1
                    local zapped = ZapClosestTarget(NodeWeaponId(nodeId),
                                                    NodeTeam(nodeId), position,
                                                    config.charges,
                                                    BA_ZAP_EFFECT,
                                                    config.carrier,
                                                    config.radius,
                                                    -Vec3Unit(NodeVelocity(nodeId)),
                                                    config.angle, false, false)
                    if zapped then
                        discharged[nodeId] = true
                    end
                end
            end
        end
    end
end

function UpdateProjectiles()
    BA_zapInVanillaScan = true
    BA_vanillaUpdateProjectiles()
    BA_zapInVanillaScan = false
    BA_ZapScanOwnProjectiles()
end

-- 力场回血：原版按「最大 HP ÷ 主动时长」（15000 ÷ 24 ≈ 625/秒）回血，
-- 现改成每秒回 √最大HP（9000 → 约 95/秒）。HP 从射弹参数读取，改 HP 会自动跟随。
local BA_COST_MULTIPLIER_SCRIPT_PATHS = {
    "mods/blue_archive_re/script.lua",
    "blue_archive_re/script.lua",
    "mods/3771869200/script.lua",
    "3771869200/script.lua",
}
local function NotifyCommanderCostMultiplier()
    for index = 1, #BA_COST_MULTIPLIER_SCRIPT_PATHS do
        local ok, ret = pcall(CallScript, BA_COST_MULTIPLIER_SCRIPT_PATHS[index], TEAM_ANY, "BA_CommanderCostMultiplierSet", {teamId, "commander-fb-fulminator"}, -1)
        if ok and ret == 1 then return true end
    end
    return false
end

local BA_vanillaLoad = Load
function Load(...)
    if BA_vanillaLoad then BA_vanillaLoad(...) end
    if ForceFieldMaxHitpoints then
        ForceFieldRechargeHP = math.sqrt(ForceFieldMaxHitpoints)
    end
    NotifyCommanderCostMultiplier()
end

local BA_vanillaOnRestart = OnRestart
function OnRestart(...)
    if BA_vanillaOnRestart then BA_vanillaOnRestart(...) end
    NotifyCommanderCostMultiplier()
end
