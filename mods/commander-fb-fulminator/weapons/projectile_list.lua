--------------------------------------------------------------------
-- 雷枭（commander-fb-fulminator，DLC3 Firebird）射弹补丁
-- 主动力场盾：HP 1000 → 15000、半径 300 → 1500，罩子按同倍放大
-- 每秒回血 = 最大 HP ÷ 主动时长（15 秒），由 commander.lua 的 Load 自动换算，无需在此写
--------------------------------------------------------------------

local FULMINATOR_FIELD_RADIUS = 1500
local FULMINATOR_FIELD_SPRITE_SCALE = 5 -- 原版罩子贴图 645px ≈ 600 直径，随半径等比放大

local fulminatorField = FindProjectile("fulminator_forcefield")
if fulminatorField then
    fulminatorField.AntiAirHitpoints = 15000
    fulminatorField.MaxAge = 24 -- 与原版主动时长对齐（现 24 秒），避免罩子被生存上限提前收回
    fulminatorField.ProjectileShootDownRadius = FULMINATOR_FIELD_RADIUS
    fulminatorField.ProjectileThickness = FULMINATOR_FIELD_RADIUS
    fulminatorField.FieldRadius = FULMINATOR_FIELD_RADIUS

    -- ProjectileSprite 按贴图原始像素绘制，没有缩放字段；改用 Root 节点才能套 Scale
    fulminatorField.ProjectileSprite = nil
    fulminatorField.Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Sprite = "forcefield_effect",
            Scale = FULMINATOR_FIELD_SPRITE_SCALE
        }
    }
end

--------------------------------------------------------------------
-- BA 弹的闪电参数载体
-- 原版闪电只认 ProjectilesToElectrify 里的 11 个弹名；这里给 BA 的伤害弹各注册一颗
-- "electrified<弹名>" 参数射弹（从不真正生成，只被 HasProjectileParamNode 读 ZapperParams）。
-- 充能 / 锥角 / 判定半径三列在 commander.lua 的 BA_ZAP_TIER_OF，两份表必须同步。
-- 伤害口径（2026-12-08 口径 + 下调，BA 多弹武器容易被闪电清零）：
--   小型 = 总伤害 × 2 × 0.7（上限 70）
--   中型 = 直伤 × 1.5 × 0.6（上限 120）
--   大型 = 直伤 × 0.8（上限 240）
--   重型 = 直伤 × 0.7（上限 350）
-- 直伤 ≤ 0 的弹改用溅射伤再按档上限夹紧（BA_Otogi2 是唯一一例）。
--------------------------------------------------------------------

local BA_ZAP_DAMAGE = {
    -- 小型（×0.7，上限 70）
    ["BA_Ibuki2"] = 70,
    ["BA_Mutsuki3"] = 63,
    ["BA_Mutsuki3R"] = 63,
    ["BA_Mutsuki3Y"] = 63,
    ["BA_Mutsuki3B"] = 63,
    ["BA_Mutsuki3G"] = 63,
    ["BA_Mutsuki"] = 70,

    -- 中型（×0.6，上限 120）
    ["BA_Hanako_1"] = 32,
    ["BA_Maki3"] = 104,
    ["BA_Maki3R"] = 104,
    ["BA_Maki3Y"] = 104,
    ["BA_Maki3B"] = 104,
    ["BA_Maki3G"] = 104,
    ["BA_Maki3P"] = 104,
    ["BA_Serika2"] = 45,
    ["BA_Saki3"] = 90,
    ["BA_Niko2"] = 68,
    ["BA_Niko3"] = 120,
    ["BA_Hoshino2"] = 54,
    ["BA_Hoshino3"] = 72,
    ["BA_Kurumi2"] = 120,
    ["BA_Reisa2"] = 45,
    ["BA_Azusa2"] = 18,
    ["BA_Momoi_s"] = 120,
    ["BA_MomoiL_s"] = 108,
    ["BA_SerikaS_Water"] = 59,
    ["BA_HoshinoS_Water"] = 120,
    ["BA_AliceA_LaserImpact"] = 5,
    ["BA_AliceA_LaserExp"] = 5,
    ["BA_AliceA_LaserExp2"] = 5,
    ["BA_HoshinoS_Shell"] = 120,
    ["BA_Miyako2"] = 108,
    ["BA_Miyako3"] = 45,
    ["BA_HareA"] = 90,
    ["BA_HareC"] = 120,
    ["BA_AliceA_Laser"] = 45,
    ["BA_Azusa_a"] = 5,

    -- 大型（×0.8，上限 240）
    ["BA_Suzumi"] = 40,
    ["BA_Koharu"] = 160,
    ["BA_Hinata2"] = 48,
    ["BA_Hinata2a"] = 120,
    ["BA_Nagisa2"] = 16,
    ["BA_Nagisa2a"] = 120,
    ["BA_Midori_s"] = 96,
    ["BA_Iroha2"] = 96,
    ["BA_Iroha3"] = 96,
    ["BA_Azusa_b"] = 240,
    ["BA_Iori2"] = 96,
    ["BA_Iori3"] = 67,
    ["BA_Shiroko2"] = 56,
    ["BA_Junko2"] = 240,
    ["BA_Mika_s"] = 96,
    ["BA_Mika_l2"] = 240,
    ["BA_HoshinoA_Shell"] = 96,
    ["BA_HoshinoA_BuckShot"] = 48,
    ["BA_AliceA_Shot"] = 240,
    ["BA_Hibiki_Shell"] = 240,
    ["BA_Rei"] = 240,
    ["BA_Hiyori"] = 96,
    ["BA_HiyoriS"] = 72,
    ["BA_Shiroko"] = 96,
    ["BA_Shiroko3"] = 96,

    -- 重型（×0.7，上限 350）
    ["BA_Karin3"] = 350,
    ["BA_Kayoko2"] = 42,
    ["BA_Hina2"] = 350,
    ["BA_Otogi2"] = 154,
    ["BA_Otogi3"] = 350,
    ["BA_Alice"] = 350,
    ["BA_Alice2"] = 350,
    ["BA_Momoi1M_s"] = 245,
    ["BA_MidoriM_s"] = 70,
    ["BA_Yuzu"] = 210,
    ["BA_YuzuM"] = 350,
    ["BA_AliceU3"] = 350,
    ["BA_AliceU2"] = 350,
    ["BA_AliceM"] = 350,
    ["BA_Otogi"] = 350
}

for saveName, damage in pairs(BA_ZAP_DAMAGE) do
    MakeElectrifiedVersion(saveName, damage)
end
