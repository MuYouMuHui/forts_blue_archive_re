-- ============================================================
-- BA 伤害弹贫铀补丁 · 最终定稿
-- 分类表 + 档位参数 + 挂载逻辑，三合一
-- 追加在 BA projectile_list.lua 末尾（DFL 之后）
-- ============================================================

-- ============================================================
-- 第一部分：伤害弹分类表
-- 按“总伤害 = ProjectileDamage + ProjectileSplashDamage”分档
-- 后期修改：只改这里，下面的档位参数和挂载逻辑会自动跟随
-- ============================================================

local BA_DAMAGE_CLASSES = {
    -- 档1：微伤弹（总伤害 3~50）
    TINY = {
        "BA_Ibuki2",
        "BA_Mutsuki3",
        "BA_Mutsuki3R", "BA_Mutsuki3Y", "BA_Mutsuki3B", "BA_Mutsuki3G",
    },

    -- 档2：标准伤害弹（总伤害 100~400）
    STANDARD = {
        "BA_Hanako_1",
        "BA_Maki3", "BA_Maki3R", "BA_Maki3Y", "BA_Maki3B", "BA_Maki3G", "BA_Maki3P",
        "BA_Serika2",
        "BA_Saki2", "BA_Saki3",
        "BA_Niko2", "BA_Niko3",
        "BA_Hoshino2", "BA_Hoshino3",
        "BA_Kurumi2",
        -- 新增
        "BA_Reisa2","BA_Azusa2",
        "BA_Momoi_s", "BA_MomoiL_s","BA_SerikaS_Water","BA_HoshinoS_Water",
        -- 新增
        "BA_AliceA_LaserImpact", "BA_AliceA_LaserExp", "BA_AliceA_LaserExp2",
    },

    -- 档3：重伤害弹（总伤害 400~1500）
    HEAVY = {
        "BA_Suzumi",
        "BA_Koharu",
        "BA_Hinata2", "BA_Hinata2a",
        "BA_Nagisa2", "BA_Nagisa2a",
        "BA_Midori_s", "BA_MidoriT_s2",
        "BA_Iroha2", "BA_Iroha3",
        "BA_Azusa2", "BA_Azusa3", "BA_Azusa_b",
        "BA_Iori2", "BA_Iori3",
        "BA_Shiroko2",
        "BA_Junko2",
        -- 新增
        "BA_Mika_s", "BA_Mika_l2","BA_HoshinoA_Shell","BA_HoshinoA_BuckShot",
        -- 新增
        "BA_AliceA_Shot",
    },

    -- 档4：超重伤害弹（总伤害 ≥ 2000）
    SUPER_HEAVY = {
        "BA_Karin2", "BA_Karin3",
        "BA_Kayoko2",
        "BA_Hina2",
        "BA_Otogi2", "BA_Otogi3",
        -- 新增
        "BA_Alice", "BA_Alice2","BA_Kayoko2","BA_Mika_l","sniper","sniper2",
        "BA_Momoi1M_s","BA_MidoriM_s","BA_Yuzu3","BA_YuzuM3",
    },

    -- 结构：母弹/载体弹，不挂贫铀
    CARRIER = {
        "BA_Mika", "BA_Azusa", "BA_Nagisa", "BA_Hinata", "BA_Hoshino",
        "BA_Junko", "BA_Kayoko", "BA_Kurumi", "BA_Otogi",
        "BA_Momoi", "BA_Midori", "BA_Ibuki", "BA_Maki",
        "BA_Ayane", "BA_Shiroko",
        "BA_Yuuka", "BA_Miyu", "BA_Niko", "BA_Saki", "BA_Serika",
        "BA_Iroha", "BA_Mutsuki", "BA_Suzumi",
        "BA_Reisa", "BA_Alice",
        "BA_Iori", "BA_Hina",
    },

    -- 结构：子母弹（已有 Projectile），跳过
    CLUSTER = {
        "BA_Iori2", "BA_Miyako2",
        "BA_Miyu2", "BA_Niko2",
    },

    -- 结构：纯功能弹，绝对不挂
    UTILITY = {
        "BA_Yuuka2", "BA_Miyu3", "BA_Niko2S", "BA_MidoriT_s",
        "BA_MidoriT_s2", "BA_Kayoko3", "BA_Ayane2", "BA_Ayane3",
        "BA_Shiroko3",
        "BA_Kei", "BA_Seia", "BA_Ui", "BA_Atsuko",
        "BA_Hikari", "BA_Sena",
        "BA_Serika", "BA_AzusaS", "BA_Iroha",
        "DFL",
    },
}

-- ============================================================
-- 第二部分：档位参数表
-- 规则：
--   伤害/范围类：每升一档 ×2
--   冲击力：     每升一档 ×3
--   穿透体时间： 每升一档 +0.12s，再全局 +0.3s
--   释放速度：   每升一档 +1250
--   穿甲值：     每升一档 ×2，再全局 ×0.6
--   IncendiaryRadius：       档1=1，档2 起 50，每升一档 +25
--   IncendiaryRadiusHeated： 每升一档 ×2
-- 全局修正：伤害 ×1.25，MaxAge +0.3s，穿甲 ×0.6
-- ============================================================

local DU_TIERS = {
    [1] = {
        PenetratorDamage       = 22,
        PenetratorSplash       = 22,
        PenetratorSplashRad    = 45,
        PenetratorSplashForce  = 5000,
        PenetratorMaxAge       = 0.8,
        PenetratorSpeed        = 6000,
        PenetrationDamage      = 1800,
        IncendiaryRadius       = 1,
        IncendiaryRadiusHeated = 45,
    },
    [2] = {
        PenetratorDamage       = 45,
        PenetratorSplash       = 45,
        PenetratorSplashRad    = 90,
        PenetratorSplashForce  = 15000,
        PenetratorMaxAge       = 1,
        PenetratorSpeed        = 7250,
        PenetrationDamage      = 4500,
        IncendiaryRadius       = 75,
        IncendiaryRadiusHeated = 100,
    },
    [3] = {
        PenetratorDamage       = 90,
        PenetratorSplash       = 90,
        PenetratorSplashRad    = 135,
        PenetratorSplashForce  = 45000,
        PenetratorMaxAge       = 1.2,
        PenetratorSpeed        = 8500,
        PenetrationDamage      = 7500,
        IncendiaryRadius       = 125,
        IncendiaryRadiusHeated = 100,
    },
    [4] = {
        PenetratorDamage       = 340,
        PenetratorSplash       = 300,
        PenetratorSplashRad    = 350,
        PenetratorSplashForce  = 135000,
        PenetratorMaxAge       = 1.4,
        PenetratorSpeed        = 9750,
        PenetrationDamage      = 10000,
        IncendiaryRadius       = 300,
        IncendiaryRadiusHeated = 150,
    },
}

-- 每档共用参数
local DU_COMMON = {
    PenetratorThickness  = 4.0,
    PenetratorShootDown  = 60,
    PenetratorSprite     = "weapons/media/bullet",
    PenetratorTrail      = "mods/commander-cf-buster/effects/uranium_fly.lua",
    IgnitesBackground    = true,

    ImpactDefault        = "mods/commander-cf-buster/effects/impact_uranium.lua",
    ImpactShield         = "mods/commander-cf-buster/effects/impact_uranium_shield.lua",

    Offset               = 5,
    MinDamageToApply     = 1.0,
}

-- ============================================================
-- 第三部分：分类 → 档位映射
-- ============================================================

local DU_TIER_LISTS = {
    [1] = BA_DAMAGE_CLASSES.TINY,
    [2] = BA_DAMAGE_CLASSES.STANDARD,
    [3] = BA_DAMAGE_CLASSES.HEAVY,
    [4] = BA_DAMAGE_CLASSES.SUPER_HEAVY,
}

-- ============================================================
-- 第四部分：强制追加穿透体
-- ============================================================

local DU_FORCE_APPEND = {
    -- 目前 Azusa 通过 BA_Azusa3 挂载，不需要额外强制
}

-- ============================================================
-- 第五部分：黑名单
-- ============================================================

local DU_BLACKLIST_PREFIX = {
    "BA_KEI_", "BA_MIYU_", "BA_HIKARI_", "BA_AzusaS_",
}

local DU_BLACKLIST_EXACT = {
    -- 护盾
    ["BA_Yuuka"]=true, ["BA_Yuuka2"]=true, ["BA_Hoshino3R"]=true,
    ["BA_Kurumi3R"]=true, ["BA_MARIR2"]=true,
    -- 虚弱场
    ["BA_Miyu3"]=true, ["BA_Miyu2"]=true,
    -- 烟雾/毒雾
    ["BA_Niko2S"]=true, ["BA_MidoriT_s"]=true, ["BA_MidoriT_s2"]=true,
    ["BA_Kayoko3"]=true,
    -- 无人机
    ["BA_Ayane"]=true, ["BA_Ayane2"]=true, ["BA_Ayane3"]=true,
    ["BA_Shiroko"]=true, ["BA_Shiroko3"]=true,
    -- 纯载体
    ["BA_Kei"]=true, ["BA_Seia"]=true, ["BA_Ui"]=true, ["BA_Atsuko"]=true,
    ["BA_Hina"]=true, ["BA_Hikari"]=true, ["BA_Sena"]=true,
    ["BA_Serika"]=true, ["BA_AzusaS"]=true,
    ["BA_Iroha"]=true,
    -- 激光
    ["DFL"]=true,
}

-- ============================================================
-- 第六部分：工具函数
-- ============================================================

local function StartsWith(str, prefix)
    return string.sub(str, 1, #prefix) == prefix
end

local function IsBlacklisted(name)
    if DU_BLACKLIST_EXACT[name] then return true end
    for _, p in ipairs(DU_BLACKLIST_PREFIX) do
        if StartsWith(name, p) then return true end
    end
    return false
end

local function HasRealDamage(proj)
    local d  = proj.ProjectileDamage or 0
    local sd = proj.ProjectileSplashDamage or 0
    return (d + sd) >= DU_COMMON.MinDamageToApply
end

local function BuildPenetrator(tier)
    local t = DU_TIERS[tier]
    return {
        SaveName = "BA_DU_Penetrator_T" .. tier,

        ProjectileType = "mortar",
        ProjectileSprite = DU_COMMON.PenetratorSprite,
        ProjectileSpriteMipMap = false,
        DrawBlurredProjectile = true,
        ProjectileMass = 10,
        ProjectileDrag = 0,
        Impact = 20000,
        DisableShields = false,
        IgnitesBackgroundMaterials = DU_COMMON.IgnitesBackground,
        IgnitesBackgroundMaterialsPassing = DU_COMMON.IgnitesBackground,
        IgnitesBackgroundMaterialsPassingSource = false,
        ProjectileIncendiary = true,
        DeflectedByShields = true,
        PassesThroughMaterials = false,
        ExplodeOnTouch = false,
        ProjectileThickness = DU_COMMON.PenetratorThickness,
        ProjectileShootDownRadius = DU_COMMON.PenetratorShootDown,
        BeamTileRate = 0.02,
        BeamScrollRate = 0.0,
        ProjectileDamage = t.PenetratorDamage,
        PenetrationDamage = t.PenetrationDamage,
        PenetrationSpeedMultiplier = 0.5,
        ProjectileSplashDamage = t.PenetratorSplash,
        ProjectileSplashDamageMaxRadius = t.PenetratorSplashRad,
        ProjectileSplashMaxForce = t.PenetratorSplashForce,
        IncendiaryRadius = t.IncendiaryRadius,
        IncendiaryRadiusHeated = t.IncendiaryRadiusHeated,
        MaxAge = t.PenetratorMaxAge,
        Gravity = 0,

        TrailEffect = DU_COMMON.PenetratorTrail,

        Effects = {
            Impact = {
                ["default"] = DU_COMMON.ImpactDefault,
                ["shield"]  = DU_COMMON.ImpactShield,
            },
            Deflect = {}
        }
    }
end

-- ============================================================
-- 第七部分：注册四档穿透体
-- ============================================================

if not _G.__BA_DU_TiersRegistered then
    for tier = 1, 4 do
        table.insert(Projectiles, BuildPenetrator(tier))
    end
    _G.__BA_DU_TiersRegistered = true
    --Log("[BA-DU] Penetrators T1~T4 registered.")
end

local DU_NAME_TO_TIER = {}
for tier, list in pairs(DU_TIER_LISTS) do
    for _, name in ipairs(list) do
        DU_NAME_TO_TIER[name] = tier
    end
end

-- ============================================================
-- 第八部分：挂载逻辑
-- 情况 A：Impact.default 是字符串        → 包成表，同时释放穿透体
-- 情况 B：Impact.default 是表但无 Projectile → 补上穿透体
-- 情况 C：Impact.default 是表且已有 Projectile，且列入 DU_FORCE_APPEND → 记录，不修改
-- 情况 D：Impact.default 是表且已有 Projectile → 跳过（由子子弹自己挂）
-- ============================================================

RegisterApplyMod(function()
    local appliedByTier = {0, 0, 0, 0}
    local skipped = {}

    local snapshot = {}
    for i, p in ipairs(Projectiles) do
        snapshot[i] = p
    end

    for _, proj in ipairs(snapshot) do
        if active then
            local name = proj.SaveName
            local tier = name and DU_NAME_TO_TIER[name]

            if tier
               and not IsBlacklisted(name)
               and not proj._DU_Applied
               and HasRealDamage(proj)
               and proj.Effects
               and proj.Effects.Impact then

                local penetratorName = "BA_DU_Penetrator_T" .. tier
                local speed = DU_TIERS[tier].PenetratorSpeed
                local oldDefault = proj.Effects.Impact["default"]

                if type(oldDefault) == "string" then
                    -- 情况 A
                    proj.Effects.Impact["default"] = {
                        Effect = oldDefault,
                        Projectile = {
                            Count = 1,
                            Type = penetratorName,
                            Speed = speed,
                            StdDev = 0
                        },
                        Offset = DU_COMMON.Offset,
                        Terminate = true
                    }
                    proj._DU_Applied = true
                    appliedByTier[tier] = appliedByTier[tier] + 1

                elseif type(oldDefault) == "table" then
                    if not oldDefault.Projectile then
                        -- 情况 B
                        oldDefault.Projectile = {
                            Count = 1,
                            Type = penetratorName,
                            Speed = speed,
                            StdDev = 0
                        }
                        oldDefault.Offset = oldDefault.Offset or DU_COMMON.Offset
                        oldDefault.Terminate = true
                        proj._DU_Applied = true
                        appliedByTier[tier] = appliedByTier[tier] + 1

                    elseif DU_FORCE_APPEND[name] then
                        -- 情况 C：记录，不修改
                        table.insert(skipped, name .. " (force-append deferred)")

                    else
                        -- 情况 D：跳过
                        table.insert(skipped, name)
                    end
                end
            end
        end
    end

--    Log(string.format(
--        "[BA-DU] Applied -> T1:%d  T2:%d  T3:%d  T4:%d",
--        appliedByTier[1], appliedByTier[2], appliedByTier[3], appliedByTier[4]
--    ))
--    if #skipped > 0 then
--        Log("[BA-DU] Skipped (already has Projectile): " .. table.concat(skipped, ", "))
--    end
end)