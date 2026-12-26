--------------------------------------------------------------------
-- 雷枭（commander-fb-fulminator，DLC3 Firebird）射弹补丁
-- 主动力场盾：HP 1000 → 9000、拦截半径 300 → 800；力场半径 775
-- （力场略小于拦截半径：来弹先进判定球扣血、再被力场拦停，与优香盾同一套思路）
-- 每秒回血 = √最大HP，由 commander.lua 包装的 Load 换算，无需在此写
--------------------------------------------------------------------

local FULMINATOR_FIELD_SHOOTDOWN_RADIUS = 800 -- 子弹假盾（防空判定）半径
local FULMINATOR_FIELD_RADIUS = 775 -- 力场半径，比拦截半径小 25
local FULMINATOR_FIELD_SPRITE_SCALE = 2.67 -- 原版罩子贴图 645px ≈ 600 直径，随半径等比缩放

local fulminatorField = FindProjectile("fulminator_forcefield")
if fulminatorField then
    fulminatorField.AntiAirHitpoints = 9000
    fulminatorField.MaxAge = 24 -- 与原版主动时长对齐（现 24 秒），避免罩子被生存上限提前收回
    fulminatorField.ProjectileShootDownRadius = FULMINATOR_FIELD_SHOOTDOWN_RADIUS
    fulminatorField.ProjectileThickness = FULMINATOR_FIELD_SHOOTDOWN_RADIUS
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
-- 伤害口径（2026-12-11：四档上限各 -50%）：
--   小型 = 总伤害 × 2 × 0.7（上限 35）
--   中型 = 直伤 × 1.5 × 0.6（上限 60）
--   大型 = 直伤 × 0.8（上限 120）
--   重型 = 直伤 × 0.7（上限 175）
-- 直伤 ≤ 0 的弹改用溅射伤再按档上限夹紧（BA_Otogi2 是唯一一例）。
--------------------------------------------------------------------

local BA_ZAP_DAMAGE = {
    -- 小型（×0.7，上限 35）
    ["BA_Ibuki2"] = 35,
    ["BA_Mutsuki3"] = 35,
    ["BA_Mutsuki3R"] = 35,
    ["BA_Mutsuki3Y"] = 35,
    ["BA_Mutsuki3B"] = 35,
    ["BA_Mutsuki3G"] = 35,
    ["BA_Mutsuki"] = 35,

    -- 中型（×0.6，上限 60）
    ["BA_Hanako_1"] = 32,
    ["BA_Maki3"] = 60,
    ["BA_Maki3R"] = 60,
    ["BA_Maki3Y"] = 60,
    ["BA_Maki3B"] = 60,
    ["BA_Maki3G"] = 60,
    ["BA_Maki3P"] = 60,
    ["BA_Serika2"] = 45,
    ["BA_Saki3"] = 60,
    ["BA_Niko2"] = 60,
    ["BA_Niko3"] = 60,
    ["BA_Hoshino2"] = 54,
    ["BA_Hoshino3"] = 60,
    ["BA_Kurumi2"] = 60,
    ["BA_Reisa2"] = 45,
    ["BA_Azusa2"] = 18,
    ["BA_AzusaA2"] = 18,
    ["BA_Momoi_s"] = 60,
    ["BA_MomoiL_s"] = 60,
    ["BA_SerikaS_Water"] = 59,
    ["BA_HoshinoS_Water"] = 60,
    ["BA_AliceA_LaserImpact"] = 5,
    ["BA_AliceA_LaserExp"] = 5,
    ["BA_AliceA_LaserExp2"] = 5,
    ["BA_HoshinoS_Shell"] = 60,
    ["BA_Miyako2"] = 60,
    ["BA_Miyako3"] = 45,
    ["BA_HareA"] = 60,
    ["BA_HareC"] = 60,
    ["BA_AliceA_Laser"] = 45,
    ["BA_Azusa_a"] = 5,
    ["BA_AzusaA_a"] = 5,

    -- 大型（×0.8，上限 120）
    ["BA_Suzumi"] = 40,
    ["BA_Koharu"] = 120,
    ["BA_Hinata2"] = 48,
    ["BA_Hinata2a"] = 120,
    ["BA_Nagisa2"] = 16,
    ["BA_Nagisa2a"] = 120,
    ["BA_Midori_s"] = 96,
    ["BA_Iroha2"] = 96,
    ["BA_Iroha3"] = 96,
    ["BA_Azusa_b"] = 120,
    ["BA_AzusaA_b"] = 120,
    ["BA_Iori2"] = 96,
    ["BA_Iori3"] = 67,
    ["BA_Shiroko2"] = 56,
    ["BA_Junko2"] = 120,
    ["BA_Mika_s"] = 96,
    ["BA_MikaW_s"] = 96,
    ["BA_Mika_l2"] = 120,
    ["BA_HoshinoA_Shell"] = 96,
    ["BA_HoshinoA_BuckShot"] = 48,
    ["BA_AliceA_Shot"] = 120,
    ["BA_Hibiki_Shell"] = 120,
    ["BA_Rei"] = 120,
    ["BA_Hiyori"] = 96,
    ["BA_HiyoriS"] = 72,
    ["BA_Hiyori_Elite"] = 96,
    ["BA_HiyoriS_Elite"] = 72,
    ["BA_Nonomi_Shell"] = 120,
    ["BA_Shiroko"] = 96,
    ["BA_Shiroko3"] = 96,

    -- 重型（×0.7，上限 175）
    ["BA_Karin3"] = 175,
    ["BA_Kayoko2"] = 42,
    ["BA_Hina2"] = 175,
    ["BA_Misaki_Rocket"] = 60,
    ["BA_Saori_Heavy"] = 120,
    ["BA_Saori_Shot"] = 60,
    ["BA_Misaki_Rocket_Elite"] = 60,
    ["BA_Saori_Heavy_Elite"] = 120,
    ["BA_Saori_Shot_Elite"] = 60,
    ["BA_Otogi2"] = 154,
    ["BA_Otogi3"] = 175,
    ["BA_Alice"] = 175,
    ["BA_Alice2"] = 175,
    ["BA_Momoi1M_s"] = 175,
    ["BA_MidoriM_s"] = 70,
    ["BA_Yuzu"] = 175,
    ["BA_YuzuM"] = 175,
    ["BA_AliceU3"] = 175,
    ["BA_AliceU2"] = 175,
    ["BA_AliceM"] = 175,
    ["BA_Otogi"] = 175
}

for saveName, damage in pairs(BA_ZAP_DAMAGE) do
    MakeElectrifiedVersion(saveName, damage)
end
