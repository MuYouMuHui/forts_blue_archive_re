dofile(path .. "/Utils.lua")

-- ==================== 一、工具函数 ====================
local PROJECTILE_SPLASH_DAMAGE_LIMIT = 1000000 -- 引擎对 ProjectileSplashDamage 的上下限，超出会被夹断并写 out of bounds 警告
local function BA_ClampSplashDamage(value) -- 把增强倍率后的溅射伤害夹回引擎允许范围，避免每次加载都刷警告
    return clamp(value, -PROJECTILE_SPLASH_DAMAGE_LIMIT, PROJECTILE_SPLASH_DAMAGE_LIMIT)
end

function split(str, sep)
    local res = {}
    local start = 1
    while true do
        local pos = string.find(str, sep, start)
        if not pos then
            table.insert(res, string.sub(str, start))
            break
        end
        table.insert(res, string.sub(str, start, pos - 1))
        start = pos + #sep
    end
    return res
end

-- ==================== 二、强化变体生成（凯伊 / 美游 / 光 / 梓泳装） ====================
-- 柯伊增强射弹批量生成 KEI
function KeiVersion(object)
    local projectile = object
    local b = DeepCopy(projectile)
    b.SaveName = "BA_KEI_" .. projectile.SaveName
    b.ProjectileDamage = (b.ProjectileDamage or 1) * 1.25
    b.ProjectileSplashDamage = BA_ClampSplashDamage((b.ProjectileSplashDamage or 1) * 1.5)
    b.ProjectileSplashDamageMaxRadius =
        (b.ProjectileSplashDamageMaxRadius or 1) * 1.2
    if object.SaveName == "uraniumProjectile_BA" then
        b.Effects.Impact["default"] = path .. "/effects/impact_uranium.lua"
    end
    b.DamageMultiplier = nil
    b = Mat_typeEx(b, 4) -- 包含神秘克制

    return b
end
-- 美游增强射弹批量生成 Miyu
function MiyuVersion(object)
    local projectile = object
    local b = DeepCopy(projectile)
    b.SaveName = "BA_MIYU_" .. projectile.SaveName
    b.ProjectileDamage = (b.ProjectileDamage or 1) * 0.80
    b.ProjectileSplashDamage = BA_ClampSplashDamage((b.ProjectileSplashDamage or 1) * 0.80)
    b.ProjectileSplashDamageMaxRadius =
        (b.ProjectileSplashDamageMaxRadius or 1) * 0.80
    b.DamageMultiplier = nil
    b = Mat_typeEx(b, 3) -- 包含贯穿克制

    local t = {}
    table.insert(t, b)
    table.insert(t, KeiVersion(b))
    return t
end
-- 光增强射弹批量生成 Hikari
function HikariVersion(object)
    local projectile = object
    local b = DeepCopy(projectile)
    b.SaveName = "BA_HIKARI_" .. projectile.SaveName
    b.ProjectileDamage = (b.ProjectileDamage or 1) * 0.6
    b.ProjectileSplashDamage = BA_ClampSplashDamage((b.ProjectileSplashDamage or 1) * 0.6)
    b.ProjectileSplashDamageMaxRadius =
        (b.ProjectileSplashDamageMaxRadius or 1) * 0.6
    b.EMPRadius = clamp((b.ProjectileSplashDamageMaxRadius or 1) * 0.30, 0, 300)
    b.EMPOffset = 50
    b.EMPDuration = clamp((b.ProjectileSplashDamage or 1) * 0.1, 0, 3)
    if object.SaveName == "uraniumProjectile_BA" then
        b.Effects.Impact["default"] = path .. "/effects/impact_uranium.lua"
    end

    b.DamageMultiplier = nil
    b = Mat_typeEx(b, 5) -- 包含振动克制

    local t = {}
    table.insert(t, b)
    table.insert(t, KeiVersion(b))
    return t
end
-- 梓（泳装）增强射弹批量生成 AzusaS
function AzusaSVersion(object)
    local projectile = object
    local b = DeepCopy(projectile)
    b.SaveName = "BA_AzusaS_" .. projectile.SaveName
    b.ProjectileDamage = (b.ProjectileDamage or 1) * 1.25
    b.ProjectileSplashDamage = BA_ClampSplashDamage((b.ProjectileSplashDamage or 1) * 1.25)
    b.ProjectileSplashDamageMaxRadius =
        (b.ProjectileSplashDamageMaxRadius or 1) * 1.25
    if object.SaveName == "uraniumProjectile_BA" then
        b.Effects.Impact["default"] = path .. "/effects/impact_uranium.lua"
    end
    b.Chaos = {
        ChaosDuration = 7.5, -- 混乱状态持续时间（秒）
        ChaosRadius = 600, -- 混乱波及半径
        ChaosStackable = false -- 是否可叠加
    }

    b.DamageMultiplier = nil
    b = Mat_typeEx(b, 4) -- 包神秘克制

    local t = {}
    table.insert(t, b)
    table.insert(t, KeiVersion(b))
    for k, v in ipairs(HikariVersion(b)) do table.insert(t, v) end
    return t
end

-- ==================== 三、护盾规则与白名单 ====================
-- ============================================================================
--  BACU Ree -- projectile override
-- ----------------------------------------------------------------------------
--  本文件做三件事（只改本 mod，不动任何原版 / DLC 武器文件）：
--
--    1. DestroyShields = false   取消「一换一炸掉盾门」，回到按血量扣伤
--       DestroyShields = true 的原机制是「可破坏能量盾（一对一抵消）」：
--       命中被判定为能量盾的材料时弹丸与盾同归于尽，【完全不看血量】。
--       我们的 shielddoor 因 ReflectsBeams = true 被判定为能量盾，所以会被一击打碎。
--
--    2. DisableShields = true    改为「破盾但不摧毁」（只对原 DestroyShields 弹丸）
--
--    3. EMPDuration = EMPDuration * 1.5
--       额外限制：盾门被 EMP 的时长 = 该武器自身 EMP 时长的 1.5 倍。
--
--  【重要】第 3 条必须对所有带 EMPDuration 的弹丸生效，不能只筛 DestroyShields。
--  踩过的坑：第一版把 ×1.5 写在 `if p.DestroyShields then` 里面，
--  结果 EMP 火箭（weapon_pack\weapons\projectile_list.lua:217-239）用的是
--  `DisableShields = true` 而不是 DestroyShields，被整个跳过，
--  它的 EMPDuration 一直是 10 而不是 15。日志里 "applied to 2" 就是证据。
--
--  为什么用遍历而不是逐个改文件：
--    DLC 武器（榴弹炮 / 炮塔 / 轨道激光等）的数值锁在加密的 .pack 里，
--    散装文件读不出来。实测遍历内存表命中 30 个 DestroyShields 弹丸，
--    而可读的散装文件中只有 1 处（加农炮）——逐个改文件会漏掉 29 个。
--
--  先例：本工作区的 commander-cf-moonshine\weapons\projectile_list.lua:8-16
--        就是用同样的遍历手法强制 EMPDuration >= 15。
--
--  注意：日志一律用纯 ASCII。Log() 要的是宽字符串，UTF-8 中文会变乱码，
--        而宽字符串字面量 L"..." 又要求源文件本身是 UTF-16LE。
-- ============================================================================

EMPDURATION_MULTIPLIER = 1.5

-- 去除护盾相互冲突
function BA_Shield(saveName)
    local t = {
        {SaveName = "BA_Yuuka", AntiAir = 0},
        {SaveName = "BA_Yuuka2", AntiAir = 0},
        {SaveName = "BA_Mari", AntiAir = 0},
        {SaveName = "BA_MARIR2", AntiAir = 0},
        {SaveName = "BA_Kurumi2", AntiAir = 0},
        {SaveName = "BA_Kurumi3", AntiAir = 0},
        {SaveName = "BA_Kurumi3R", AntiAir = 0},
        {SaveName = "BA_Hoshino3R", AntiAir = 0},
        {SaveName = "BA_HoshinoS_Shield", AntiAir = 0},
        {SaveName = "BA_HoshinoA_BigShield", AntiAir = 0},
        {SaveName = "BA_HoshinoA_SmallShield", AntiAir = 0},
        {SaveName = "BA_HoshinoA_SmallShield_Accel", AntiAir = 0}
    }
    local projectile = FindProjectile(saveName)
    if projectile then
        if projectile.DamageMultiplier == nil then
            projectile.DamageMultiplier = {}
        end
        if t then
            for i, item in ipairs(t) do
                table.insert(projectile.DamageMultiplier, item)
            end
        end
    else
        Log("error NULL " .. saveName)
    end
end

-- 盾/盾门交互白名单：只作用于本模组弹体（BA_ 前缀 + DFL），原版弹保持原样。
-- 未登记的 BA 弹体一律三项 false —— 不给盾弹开、不炸盾、不破盾，直接按伤害结算。
-- 以后新增武器必须在这里登记，否则打盾门只会伤血。
BA_SHIELD_FLAGS = {
    -- 反弹（被弹开，不给盾造成伤害）
    BA_Azusa = { Deflect = true },
    BA_Azusa2 = { Deflect = true },
    BA_Azusa3 = { Deflect = true },
    BA_Azusa_a = { Deflect = true },
    BA_Azusa_b = { Deflect = true },
    BA_AzusaA = { Deflect = true },
    BA_AzusaA2 = { Deflect = true },
    BA_AzusaA3 = { Deflect = true },
    BA_AzusaA_a = { Deflect = true },
    BA_AzusaA_b = { Deflect = true },
    BA_Hanako_1 = { Deflect = true },
    BA_Nagisa = { Deflect = true },
    BA_AliceA_Laser = { Deflect = true },
    BA_AliceA_LaserImpact = { Deflect = true },
    BA_AliceA_LaserExp = { Deflect = true },
    BA_AliceA_LaserExp2 = { Deflect = true },
    BA_Karin = { Deflect = true },
    BA_Junko2 = { Deflect = true },
    BA_Mutsuki3 = { Deflect = true },
    BA_Mutsuki3R = { Deflect = true },
    BA_Mutsuki3Y = { Deflect = true },
    BA_Mutsuki3B = { Deflect = true },
    BA_Mutsuki3G = { Deflect = true },
    BA_Saki = { Deflect = true },
    BA_Nozomi = { Deflect = true },
    DFL = { Deflect = true },
    BA_Hiyori = { Deflect = true },
    BA_Hiyori_Elite = { Deflect = true },

    -- 一换一炸掉
    BA_Misaki_Rocket = { Destroy = true },
    BA_Saori_Heavy = { Destroy = true },
    BA_Saori_Shot = { Destroy = true },
    BA_Misaki_Rocket_Elite = { Destroy = true },
    BA_Saori_Heavy_Elite = { Destroy = true },
    BA_Saori_Shot_Elite = { Destroy = true },
    BA_Hinata2 = { Destroy = true },
    BA_Hinata2a = { Destroy = true },
    BA_Mika_s = { Destroy = true },
    BA_Mika_l2 = { Destroy = true },
    BA_MikaW_s = { Destroy = true },
    BA_Midori_s = { Destroy = true },
    BA_MidoriM_s = { Destroy = true },
    BA_Yuzu = { Destroy = true },
    BA_YuzuM = { Destroy = true },
    BA_Alice = { Destroy = true },
    BA_AliceM = { Destroy = true },
    BA_AliceA_Shot = { Destroy = true },
    BA_Kayoko2 = { Destroy = true },
    BA_Mutsuki = { Destroy = true },
    BA_Rei = { Destroy = true },
    BA_Nonomi_Shell = { Destroy = true },
    BA_Hina2 = { Destroy = true },
    BA_Otogi = { Destroy = true },
    BA_Otogi2 = { Destroy = true },
    BA_Otogi3 = { Destroy = true },
    BA_Nozomi2 = { Destroy = true },
    BA_NozomiTL1L = { Destroy = true },
    BA_NozomiTL2L = { Destroy = true },
    BA_NozomiTL3L = { Destroy = true },
    BA_NozomiTL1R = { Destroy = true },
    BA_NozomiTL2R = { Destroy = true },
    BA_NozomiTL3R = { Destroy = true },

    -- 破盾（关闭，等待重新充能）
    BA_Koharu = { Disable = true },
    BA_Nagisa2 = { Disable = true },
    BA_Nagisa2a = { Disable = true },
    BA_HareA = { Disable = true },
    BA_HareC = { Disable = true },
    BA_Hibiki_Shell = { Disable = true },
    BA_Iroha = { Disable = true },
    BA_Iroha2 = { Disable = true },
    BA_Iroha3 = { Disable = true },
    BA_Shiroko = { Disable = true },
    BA_Shiroko2 = { Disable = true },
    BA_Shiroko3 = { Disable = true },
    BA_Hoshino2 = { Disable = true },
    BA_Hoshino3 = { Disable = true },
    BA_Hoshino3R = { Disable = true },
    BA_HoshinoS_Shell = { Disable = true },
    BA_HoshinoS_Water = { Disable = true },
    BA_HoshinoA_Shell = { Disable = true },
    BA_HoshinoA_BuckShot = { Disable = true },
    BA_Miyako2 = { Disable = true },
    BA_Miyako3 = { Disable = true },
    BA_Niko2 = { Disable = true },
    BA_Niko3 = { Disable = true },
}

-- 增益副本会把弹体复制成 BA_KEI_xxx / BA_MIYU_xxx / BA_HIKARI_xxx / BA_AzusaS_xxx（可能套多层），
-- 复制弹按剥掉前缀后的原弹体继承同一套盾交互
local BA_SHIELD_PREFIXES = { "BA_KEI_", "BA_MIYU_", "BA_HIKARI_", "BA_AzusaS_" }

local function BA_ShieldRuleFor(name)
	local probe = name
	for _ = 1, 4 do
		local rule = BA_SHIELD_FLAGS[probe]
		if rule then return rule end
		local stripped = nil
		for i = 1, #BA_SHIELD_PREFIXES do
			local prefix = BA_SHIELD_PREFIXES[i]
			if string.sub(probe, 1, #prefix) == prefix then
				stripped = string.sub(probe, #prefix + 1)
				break
			end
		end
		if not stripped then return nil end
		probe = stripped
	end
	return nil
end

function BACU_ApplyShieldProjectileRules()
	if type(Projectiles) ~= "table" then
		return -1, -1
	end

	local flagged, empScaled, missing = 0, 0, 0

	for _, p in ipairs(Projectiles) do
		if type(p) == "table" and type(p.SaveName) == "string" then
			local isBA = p.SaveName == "DFL" or string.sub(p.SaveName, 1, 3) == "BA_"
			if isBA then
				local rule = BA_ShieldRuleFor(p.SaveName)
				p.DeflectedByShields = rule ~= nil and rule.Deflect == true
				p.DestroyShields = rule ~= nil and rule.Destroy == true
				p.DisableShields = rule ~= nil and rule.Disable == true
				flagged = flagged + 1
			end

			if type(p.EMPDuration) == "number" and p.EMPDuration > 0 then
				p.EMPDuration = p.EMPDuration * EMPDURATION_MULTIPLIER
				empScaled = empScaled + 1
			end
		end
	end

	-- 表里写了但游戏里找不到同名的弹体：多半是弹体名打错，发布前必须清零
	for name in pairs(BA_SHIELD_FLAGS) do
		local found = false
		for _, p in ipairs(Projectiles) do
			if type(p) == "table" and p.SaveName == name then found = true break end
		end
		if not found then
			missing = missing + 1
			Log("BA shield flag: no projectile named " .. name)
		end
	end

	return flagged, empScaled, missing
end

-- ==================== 四、属性克制（Mat_type / Mat_typeEx） ====================
-- mode 
--[[
mode
1 普通
2 爆炸
3 贯穿
4 神秘
5 振动
]]

function Mat_type(saveName, mode)
    local t = nil
    if mode == 2 then
        t = {
            {SaveName = "BA_armor1", Direct = 2, Splash = 2},
            {SaveName = "BA_armor2", Direct = 1, Splash = 1},
            {SaveName = "BA_armor3", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_armor4", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_door1", Direct = 2, Splash = 2},
            {SaveName = "BA_door2", Direct = 1, Splash = 1},
            {SaveName = "BA_door3", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_door4", Direct = 0.5, Splash = 0.5}
        }
    elseif mode == 3 then
        t = {
            {SaveName = "BA_armor1", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_armor2", Direct = 2, Splash = 2},
            {SaveName = "BA_armor3", Direct = 1, Splash = 1},
            {SaveName = "BA_armor4", Direct = 1, Splash = 1},
            {SaveName = "BA_door1", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_door2", Direct = 2, Splash = 2},
            {SaveName = "BA_door3", Direct = 1, Splash = 1},
            {SaveName = "BA_door4", Direct = 1, Splash = 1}
        }
    elseif mode == 4 then
        t = {
            {SaveName = "BA_armor1", Direct = 1, Splash = 1},
            {SaveName = "BA_armor2", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_armor3", Direct = 2, Splash = 2},
            {SaveName = "BA_armor4", Direct = 1, Splash = 1},
            {SaveName = "BA_door1", Direct = 1, Splash = 1},
            {SaveName = "BA_door2", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_door3", Direct = 2, Splash = 2},
            {SaveName = "BA_door4", Direct = 1, Splash = 1}
        }
    elseif mode == 5 then
        t = {
            {SaveName = "BA_armor1", Direct = 1, Splash = 1},
            {SaveName = "BA_armor2", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_armor3", Direct = 1.5, Splash = 1.5},
            {SaveName = "BA_armor4", Direct = 2, Splash = 2},
            {SaveName = "BA_door1", Direct = 1, Splash = 1},
            {SaveName = "BA_door2", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_door3", Direct = 1.5, Splash = 1.5},
            {SaveName = "BA_door4", Direct = 2, Splash = 2}
        }
    end

    if t then
        local composite = (mode == 4 or mode == 5) and 0.5 or 1 -- 复合装甲：抗神秘 / 振动，其余普通
        t[#t + 1] = { SaveName = "BA_composite", Direct = composite, Splash = composite }
        t[#t + 1] = { SaveName = "BA_compositeDoor", Direct = composite, Splash = composite }
    end
    local projectile = FindProjectile(saveName)
    if projectile then
        if projectile.DamageMultiplier == nil then
            projectile.DamageMultiplier = {}
        end
        if t then
            for i, item in ipairs(t) do
                table.insert(projectile.DamageMultiplier, item)
            end
        end
    else
        Log("error mat_type " .. saveName)
    end
end
function Mat_typeEx(object, mode)
    local t = nil
    if mode == 2 then
        t = {
            {SaveName = "BA_armor1", Direct = 2, Splash = 2},
            {SaveName = "BA_armor2", Direct = 1, Splash = 1},
            {SaveName = "BA_armor3", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_armor4", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_door1", Direct = 2, Splash = 2},
            {SaveName = "BA_door2", Direct = 1, Splash = 1},
            {SaveName = "BA_door3", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_door4", Direct = 0.5, Splash = 0.5}
        }
    elseif mode == 3 then
        t = {
            {SaveName = "BA_armor1", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_armor2", Direct = 2, Splash = 2},
            {SaveName = "BA_armor3", Direct = 1, Splash = 1},
            {SaveName = "BA_armor4", Direct = 1, Splash = 1},
            {SaveName = "BA_door1", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_door2", Direct = 2, Splash = 2},
            {SaveName = "BA_door3", Direct = 1, Splash = 1},
            {SaveName = "BA_door4", Direct = 1, Splash = 1}
        }
    elseif mode == 4 then
        t = {
            {SaveName = "BA_armor1", Direct = 1, Splash = 1},
            {SaveName = "BA_armor2", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_armor3", Direct = 2, Splash = 2},
            {SaveName = "BA_armor4", Direct = 1, Splash = 1},
            {SaveName = "BA_door1", Direct = 1, Splash = 1},
            {SaveName = "BA_door2", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_door3", Direct = 2, Splash = 2},
            {SaveName = "BA_door4", Direct = 1, Splash = 1}
        }
    elseif mode == 5 then
        t = {
            {SaveName = "BA_armor1", Direct = 1, Splash = 1},
            {SaveName = "BA_armor2", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_armor3", Direct = 1.5, Splash = 1.5},
            {SaveName = "BA_armor4", Direct = 2, Splash = 2},
            {SaveName = "BA_door1", Direct = 1, Splash = 1},
            {SaveName = "BA_door2", Direct = 0.5, Splash = 0.5},
            {SaveName = "BA_door3", Direct = 1.5, Splash = 1.5},
            {SaveName = "BA_door4", Direct = 2, Splash = 2}
        }
    end
    local projectile = object
    if projectile then
        if projectile.DamageMultiplier == nil then
            projectile.DamageMultiplier = {}
        end
        if t then
            for i, item in ipairs(t) do
                table.insert(projectile.DamageMultiplier, item)
            end
            return projectile
        end
    else
        Log("error mat_type " .. saveName)
    end
end

-- ==================== 五、子弹定义（按学院归类） ====================

-- ---------- 5.1 千年（Millennium） ----------

-- 早濑 优香（Yuuka）
-- 创建两个护盾 一个护盾拦截不了巨型导弹
YuukaDetonation = {
    Effect = nil,
    Projectile = {Count = 1, Type = "BA_Yuuka2", StdDev = 0, Speed = 0},
    Terminate = true
}
table.insert(Projectiles, {
    SaveName = "BA_Yuuka", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 1.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,
    AntiAirDamage = 1000000000,
    Gravity = 0, -- 重力
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = {Effect = nil, Splash = false, Terminate = false}},
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {["default"] = {Effect = nil, Splash = false, Terminate = false}},
        Age = {t1200 = YuukaDetonation}
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Yuuka2",

    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 1000,
    ProjectileDrag = 0,
    Impact = 200000,
    DestroyShields = false,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 600.0,
    ProjectileShootDownRadius = 600,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 1.0,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    SpeedIndicatorFactor = 0.25,
    Gravity = 0,
    AntiAirHitpoints = 15000,
    AntiAirDamage = 1000000000,
    MaxAge = 35,
    CollidesWithBeams = false,
    CollidesWithStructure = false,

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Pivot = {0, 0, 1000},
            Sprite = path .. "/weapons/media/hd.png",
            Scale = 2.6,
            Colour = {17, 147, 237, 255}
        }
    },

    Effects = {
        Impact = {
            ["DFL"] = {Effect = nil, Splash = false, Terminate = false},
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_Miyu3"] = {Effect = nil, Splash = false, Terminate = false},
            ["default"] = {Effect = nil, Terminate = false}

        },
        Deflect = {}
    }
})

-- 公共防空/反弹弹模板：优香 BA_Yuuka2（全局，必须在使用前定义：栗子3R/玛丽R/星野3R 都基于它）
BA_Yuuka_PROJ = FindProjectile("BA_Yuuka2")

-- 小涂 真纪（Maki）

Maki1 = {
    Effect = path .. "/effects/Hare_fire.lua",
    Projectile = {Count = 2, Type = "BA_Maki3R", Speed = 6000, StdDev = 0.03},
    Offset = 0,
    Terminate = false
}
Maki2 = {
    Effect = path .. "/effects/Hare_fire.lua",
    Projectile = {Count = 2, Type = "BA_Maki3G", Speed = 6000, StdDev = 0.03},
    Offset = 0,
    Terminate = false
}
Maki3 = {
    Effect = path .. "/effects/Hare_fire.lua",
    Projectile = {Count = 2, Type = "BA_Maki3B", Speed = 6000, StdDev = 0.03},
    Offset = 0,
    Terminate = false
}
Maki4 = {
    Effect = path .. "/effects/Hare_fire.lua",
    Projectile = {Count = 2, Type = "BA_Maki3Y", Speed = 6000, StdDev = 0.03},
    Offset = 0,
    Terminate = false
}
Maki5 = {
    Effect = path .. "/effects/Hare_fire.lua",
    Projectile = {Count = 2, Type = "BA_Maki3P", Speed = 6000, StdDev = 0.03},
    Offset = 0,
    Terminate = false
}

table.insert(Projectiles, {
    SaveName = "BA_Maki", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {
            t3600 = Maki1,
            t3700 = Maki5,
            t3800 = Maki3,
            t3900 = Maki4,
            t4000 = Maki2,
            t4100 = Maki1,
            t4200 = Maki2,
            t4300 = Maki1,
            t4400 = Maki2,
            t4500 = Maki1,
            t4600 = Maki4,
            t4700 = Maki5,
            t4800 = Maki2,
            t4900 = Maki3,
            t5000 = Maki1,
            t5100 = Maki4,
            t5200 = Maki2,
            t5300 = Maki5,
            t5400 = Maki3,
            t5500 = Maki1,
            t5600 = Maki5,
            t5700 = Maki2,
            t5800 = Maki3,
            t5900 = Maki1,
            t6000 = Maki4,
            t6100 = Maki5,
            t6200 = Maki2,
            t6300 = Maki3,
            t6400 = Maki4,
            t6500 = Maki5,
            t6501 = {Terminate = true}

        },
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Maki2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 90.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 250, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 10.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 10.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 1100, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 60.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚

    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Ibuki_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = path .. "/effects/Ibuki_hit.lua"},

        Deflect = -- 这个是被防御的效果
        {}
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Maki3",

    ProjectileType = "mortar",
    ProjectileSpriteMipMap = true,
    DrawBlurredProjectile = false,
    ProjectileMass = 1.8,
    ProjectileDrag = 0,
    Impact = 10,
    DestroyShields = true,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = false,
    ProjectileThickness = 3.0,
    ProjectileShootDownRadius = 1,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 115, -- large enough to destroy an undamaged cannon
    PenetrationDamage = 1600,
    PenetrationSpeedMultiplier = 0.49,
    ProjectileSplashDamage = 8.0, -- low splash damage
    ProjectileSplashDamageMaxRadius = 10.0,
    ProjectileSplashMaxForce = 10, -- moderate shockwave
    SpeedIndicatorFactor = 0.75,
    WeaponDamageBonus = 100.0,
    AntiAirHitpoints = 1,

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Sprite = path .. "/weapons/media/DefaultGlow.png",
            Scale = 0.4
        }
    },

    Effects = {
        Impact = {["default"] = path .. "/effects/Maki_hit.lua"},
        Deflect = {}
    }
})

local BA_Maki3_PROJ = FindProjectile("BA_Maki3")

local BA_MAKI1 = DeepCopy(BA_Maki3_PROJ)
BA_MAKI1.SaveName = BA_Maki3_PROJ.SaveName .. "R"
BA_MAKI1.Projectile = {
    Root = {
        Name = "Root",
        Angle = 0,
        Sprite = path .. "/effects/media/WhiteDot1.dds",
        Scale = 0.7,
        Colour = {200, 50, 50, 255}
    }
}
table.insert(Projectiles, BA_MAKI1)

local BA_MAKI2 = DeepCopy(BA_Maki3_PROJ)
BA_MAKI2.SaveName = BA_Maki3_PROJ.SaveName .. "Y"
BA_MAKI2.Projectile = {
    Root = {
        Name = "Root",
        Angle = 0,
        Sprite = path .. "/effects/media/WhiteDot1.dds",
        Scale = 0.5,
        Colour = {200, 200, 50, 255}
    }
}
table.insert(Projectiles, BA_MAKI2)

local BA_MAKI3 = DeepCopy(BA_Maki3_PROJ)
BA_MAKI3.SaveName = BA_Maki3_PROJ.SaveName .. "B"
BA_MAKI3.Projectile = {
    Root = {
        Name = "Root",
        Angle = 0,
        Sprite = path .. "/effects/media/WhiteDot1.dds",
        Scale = 0.5,
        Colour = {50, 50, 200, 255}
    }
}
table.insert(Projectiles, BA_MAKI3)

local BA_MAKI4 = DeepCopy(BA_Maki3_PROJ)
BA_MAKI4.SaveName = BA_Maki3_PROJ.SaveName .. "G"
BA_MAKI4.Projectile = {
    Root = {
        Name = "Root",
        Angle = 0,
        Sprite = path .. "/effects/media/WhiteDot1.dds",
        Scale = 0.5,
        Colour = {50, 200, 50, 255}
    }
}
table.insert(Projectiles, BA_MAKI4)

local BA_MAKI5 = DeepCopy(BA_Maki3_PROJ)
BA_MAKI5.SaveName = BA_Maki3_PROJ.SaveName .. "P"
BA_MAKI5.Projectile = {
    Root = {
        Name = "Root",
        Angle = 0,
        Sprite = path .. "/effects/media/WhiteDot1.dds",
        Scale = 0.5,
        Colour = {148, 0, 211, 255}
    }
}
table.insert(Projectiles, BA_MAKI5)

-- 小钩 晴（Hare）
HareDetonation = {
    Effect = path .. "/effects/Hare_fire.lua",
    Projectile = {Count = 3, Type = "BA_HareA", StdDev = 0.05},
    Terminate = true
}
table.insert(Projectiles, {
    SaveName = "BA_Hare",

    ProjectileType = "missile",
    DrawBlurredProjectile = false,
    ProjectileMass = 5.0,
    ProjectileDrag = 20,
    DisableShields = true,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 15,
    Impact = 100000,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 1.0,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    ProjectileSplashMaxForce = 50000,
    SpeedIndicatorFactor = 0.05,
    AntiAirDamage = 60.0,
    EMPRadius = 150,
    EMPOffset = 50,
    EMPDuration = 10,
    EMPSensitivity = 0,
    Gravity = 0,
    IgnitesBackgroundMaterials = true,
    IgnitesBackgroundMaterialsPassing = true,
    IgnitesBackgroundMaterialsPassingSource = false,
    AntiAirHitpoints = 70,
    -- example usage
    -- MaxAgeUnderwater = 3,
    -- UnderwaterFadeDuration = 0.5,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Sprite = path .. "/weapons/media/fyp",
            Pivot = {0, 0}
        }
    },

    TrailEffect = "mods/weapon_pack/effects/emp_trail.lua",

    Missile = {
        ThrustAngleExtent = 30,
        ErraticAngleExtentStdDev = 0.3,
        ErraticAngleExtentMax = 0.6,
        MaxSteerPerSecond = 200,
        MaxSteerPerSecondErratic = 300,
        ErraticAnglePeriodMean = 0.3,
        ErraticAnglePeriodStdDev = 0.05,
        RocketThrust = 10000,
        RocketThrustChange = 8000,
        ErraticThrust = 1.4,
        CruiseTargetDistance = 300,
        CruiseTargetDuration = .5,
        TargetRearOffsetDistance = 100000,
        MinTargetUpdateDistance = 2000
    },

    Effects = {
        Impact = {["default"] = HareDetonation},
        Deflect = {},
        Age = {t100 = HareDetonation}
    }
})
table.insert(Projectiles, {
    SaveName = "BA_HareA",

    ProjectileType = "missile",
    DrawBlurredProjectile = false,
    ProjectileMass = 5.0,
    ProjectileDrag = 15,
    DisableShields = true,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 15,
    Impact = 100000,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 100.0,
    ProjectileSplashDamage = 40.0,
    ProjectileSplashDamageMaxRadius = 120.0,
    ProjectileSplashMaxForce = 50000,
    SpeedIndicatorFactor = 0.05,
    AntiAirDamage = 60.0,
    EMPRadius = 150,
    EMPOffset = 50,
    EMPDuration = 10,
    EMPSensitivity = 0,
    Gravity = 0,
    IgnitesBackgroundMaterials = true,
    IgnitesBackgroundMaterialsPassing = true,
    IgnitesBackgroundMaterialsPassingSource = false,
    AntiAirHitpoints = 40,
    -- example usage
    -- MaxAgeUnderwater = 3,
    -- UnderwaterFadeDuration = 0.5,

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Sprite = path .. "/weapons/media/fyp",
            Pivot = {0, 0}
        }
    },

    TrailEffect = "mods/weapon_pack/effects/emp_trail.lua",

    Missile = {
        ThrustAngleExtent = 30,
        ErraticAngleExtentStdDev = 0.3,
        ErraticAngleExtentMax = 0.6,
        MaxSteerPerSecond = 200,
        MaxSteerPerSecondErratic = 300,
        ErraticAnglePeriodMean = 0.3,
        ErraticAnglePeriodStdDev = 0.05,
        RocketThrust = 10000,
        RocketThrustChange = 8000,
        ErraticThrust = 1.4,
        CruiseTargetDistance = 300,
        CruiseTargetDuration = .5,
        TargetRearOffsetDistance = 100000,
        MinTargetUpdateDistance = 2000
    },

    Effects = {
        Impact = {
            ["default"] = {
                Effect = nil,
                Projectile = {
                    Count = 1,
                    Type = "BA_HareB",
                    Speed = 1,
                    StdDev = 0
                },
                Offset = -300,
                Terminate = true
            }
        },
        Deflect = {}
    }
})

table.insert(Projectiles, {
    SaveName = "BA_HareB",

    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 1000,
    ProjectileDrag = 100,
    Impact = 200000,
    DestroyShields = false,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 0,
    ProjectileShootDownRadius = 0,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 1.0,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    SpeedIndicatorFactor = 0.25,
    Gravity = 0,
    AntiAirHitpoints = 1000000000,

    Projectile = {
        Root = {Name = "Root", Angle = 0, Sprite = path .. "/weapons/media/fyp"}
    },

    Effects = {
        Impact = {
            ["default"] = {Effect = nil, Splash = false, Terminate = false}
        },
        Deflect = {},
        Age = {
            t1000 = {
                Effect = path .. "/effects/Hare2_hit.lua",
                Projectile = {
                    Count = 10,
                    Type = "BA_HareC",
                    Speed = 9000,
                    StdDev = 1
                },
                Offset = 0,
                Terminate = false
            },
            t2000 = {
                Effect = path .. "/effects/Hare2_hit.lua",
                Projectile = {
                    Count = 10,
                    Type = "BA_HareC",
                    Speed = 9000,
                    StdDev = 1
                },
                Offset = 0,
                Terminate = false
            },
            t3000 = {
                Effect = path .. "/effects/Hare2_hit.lua",
                Projectile = {
                    Count = 10,
                    Type = "BA_HareC",
                    Speed = 9000,
                    StdDev = 1
                },
                Offset = 0,
                Terminate = false
            },
            t4000 = {
                Effect = path .. "/effects/Hare2_hit.lua",
                Projectile = {
                    Count = 10,
                    Type = "BA_HareC",
                    Speed = 9000,
                    StdDev = 1
                },
                Offset = 0,
                Terminate = false
            },
            t5000 = {
                Effect = path .. "/effects/Hare2_hit.lua",
                Projectile = {
                    Count = 10,
                    Type = "BA_HareC",
                    Speed = 9000,
                    StdDev = 1
                },
                Offset = 0,
                Terminate = false
            },
            t6000 = {
                Effect = path .. "/effects/Hare_hit.lua",
                Projectile = NIL,
                Offset = 0,
                Terminate = true
            }
        }
    }
})

table.insert(Projectiles, {

    SaveName = "BA_HareC",

    ProjectileType = "mortar",
    ProjectileSprite = nil,
    ProjectileSpriteMipMap = true,
    DrawBlurredProjectile = true,
    ProjectileMass = 100,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 15,
    Impact = 30000,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 150.0,
    ProjectileSplashDamage = 1,
    ProjectileSplashDamageMaxRadius = 100.0,
    PenetrationDamage = 0,
    PenetrationSpeedMultiplier = 1,
    WeaponDamageBonus = 150.0,
    SpeedIndicatorFactor = 0.05,
    MaxAge = 0.1,
    Gravity = 0,
    EMPRadius = 250,
    EMPOffset = 50,
    EMPDuration = 17,
    EMPSensitivity = 0,

    Effects = {Impact = {["default"] = nil}, Deflect = {}}
})

-- 才羽 桃井（Momoi）
Momoi1 = {
    Effect = path .. "/effects/Momoi_fire.lua",
    Projectile = {Count = 3, Type = "BA_Momoi_s", Speed = 8000, StdDev = 0.05},
    Offset = 0,
    Terminate = false
}

table.insert(Projectiles, {
    SaveName = "BA_Momoi", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {
            t3600 = Momoi1,
            t3700 = Momoi1,
            t3800 = Momoi1,
            t3900 = Momoi1,
            t4000 = Momoi1,
            t4100 = Momoi1,
            t4200 = Momoi1,
            t4300 = Momoi1,
            t4400 = Momoi1,
            t4500 = Momoi1,
            t4600 = Momoi1,
            t4700 = Momoi1,
            t4800 = Momoi1,
            t4900 = Momoi1,
            t5000 = Momoi1,
            t5100 = Momoi1,
            t5200 = Momoi1,
            t5300 = Momoi1,
            t5301 = {Terminate = true}

        },
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Momoi_s", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 3.3, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 50000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 135.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 3000, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.47, -- 穿透速度衰减
    ProjectileSplashDamage = 0.8, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 180.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 11000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Momoi_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["MidoriT_s"] = {Effect = nil, Splash = false, Terminate = false},

            ["default"] = path .. "/effects/Momoi_hit.lua" -- 默认效果
        },
        Deflect = -- 这个是被防御的效果
        {}
    }

})

-- 燃烧弹Momoi
table.insert(Projectiles, {
    SaveName = "BA_MomoiL_s", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -10, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 100.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    IgnitesBackgroundMaterials = true,
    IgnitesBackgroundMaterialsPassing = true,
    IgnitesBackgroundMaterialsPassingSource = false,
    ProjectileIncendiary = true,
    IncendiaryRadius = 200,
    AlwaysIncendiary = true,
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 120.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 10, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 180.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 11000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirDamage = 10,
    Gravity = 0, -- 重力
    MaxAge = 0.2,
    CollidesWithProjectiles = false,
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["default"] = nil -- 默认效果
        },
        Deflect = -- 这个是被防御的效果
        {}
    }

})

-- 才羽 绿（Midori）

Midori1 = {
    Effect = path .. "/effects/Midori_fire.lua",
    Projectile = {Count = 1, Type = "BA_Midori_s", Speed = 8000, StdDev = 0.02},
    Offset = 0,
    Terminate = false
}

table.insert(Projectiles, {
    SaveName = "BA_Midori", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {
            t3600 = Midori1,
            t3900 = Midori1,
            t4200 = Midori1,
            t4500 = Midori1,
            t4800 = Midori1,
            t4801 = {Terminate = true}

        },
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Midori_s", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 120.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 10, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 200.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 180.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 11000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Midori_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["Momoi_s"] = {Effect = nil, Splash = false, Terminate = false},
            ["default"] = path .. "/effects/Midori_hit.lua" -- 默认效果
        },
        Deflect = -- 这个是被防御的效果
        {}
    }

})

-- 小绿的毒雾
table.insert(Projectiles, {
    SaveName = "BA_MidoriT_s",

    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 1000,
    ProjectileDrag = 100,
    Impact = 200000,
    DestroyShields = false,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 0,
    ProjectileShootDownRadius = 0,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 1.0,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    SpeedIndicatorFactor = 0.25,
    Gravity = 0,
    AntiAirHitpoints = 1000000000,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    TrailEffect = path .. "/effects/MidoriT_Smoke.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = {
        Impact = {
            ["default"] = {Effect = nil, Splash = false, Terminate = false}
        },
        Deflect = {},
        Age = {
            t500 = {
                Effect = nil,
                Projectile = {
                    Count = 10,
                    Type = "BA_MidoriT_s2",
                    Speed = 5000,
                    StdDev = 360
                },
                Offset = 0,
                Terminate = false
            },
            t1000 = {
                Effect = nil,
                Projectile = {
                    Count = 10,
                    Type = "BA_MidoriT_s2",
                    Speed = 5000,
                    StdDev = 360
                },
                Offset = 0,
                Terminate = false
            },
            t1500 = {
                Effect = nil,
                Projectile = {
                    Count = 10,
                    Type = "BA_MidoriT_s2",
                    Speed = 5000,
                    StdDev = 360
                },
                Offset = 0,
                Terminate = false
            },
            t2000 = {
                Effect = nil,
                Projectile = {
                    Count = 10,
                    Type = "BA_MidoriT_s2",
                    Speed = 5000,
                    StdDev = 360
                },
                Offset = 0,
                Terminate = false
            },
            t2500 = {
                Effect = nil,
                Projectile = {
                    Count = 10,
                    Type = "BA_MidoriT_s2",
                    Speed = 5000,
                    StdDev = 360
                },
                Offset = 0,
                Terminate = false
            },
            t3000 = {
                Effect = nil,
                Projectile = {
                    Count = 10,
                    Type = "BA_MidoriT_s2",
                    Speed = 5000,
                    StdDev = 360
                },
                Offset = 0,
                Terminate = true
            }
        }
    }
})

table.insert(Projectiles, {

    SaveName = "BA_MidoriT_s2",

    ProjectileType = "mortar",
    ProjectileSprite = nil,
    ProjectileSpriteMipMap = true,
    DrawBlurredProjectile = true,
    ProjectileMass = 1,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = false,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 15,
    Impact = 30000,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 5.0,
    PenetrationDamage = 0,
    PenetrationSpeedMultiplier = 0.5,
    WeaponDamageBonus = 100.0,
    SpeedIndicatorFactor = 0.05,
    ProjectileSplashDamage = 10.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 125.0, -- 子弹溅射范围
    MaxAge = 0.1,
    Gravity = 0,
    CollidesWithProjectiles = false,
    Effects = {Impact = {["default"] = nil}, Deflect = {}}
})

-- 才羽 桃井（女仆）（MomoiM）

BA_Momoi1M = {
    Effect = path .. "/effects/Momoi_fire.lua",
    Projectile = {Count = 3, Type = "BA_Momoi1M_s", Speed = 8000, StdDev = 0.04},
    Offset = 0,
    Terminate = false
}

table.insert(Projectiles, {
    SaveName = "BA_MomoiM", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {
            t3600 = BA_Momoi1M,
            t3900 = BA_Momoi1M,
            t4200 = BA_Momoi1M,
            t4201 = {Terminate = true}

        },
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Momoi1M_s", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 350.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 10, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 150.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 250.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 11000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Momoi_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["BA_Momoi1M_s"] = {Effect = nil, Splash = false, Terminate = false},
            ["default"] = path .. "/effects/Momoi_hit.lua" -- 默认效果
        },
        Deflect = -- 这个是被防御的效果
        {}
    }

})

-- 才羽 绿（女仆）（MidoriM）

Midori1M = {
    Effect = path .. "/effects/Midori_fire.lua",
    Projectile = {Count = 1, Type = "BA_MidoriM_s", Speed = 8000, StdDev = 0.008},
    Offset = 0,
    Terminate = false
}

table.insert(Projectiles, {
    SaveName = "BA_MidoriM", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {
            t3600 = Midori1M,
            t3900 = Midori1M,
            t4200 = Midori1M,
            t4201 = {Terminate = true}

        },
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_MidoriM_s", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 100.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 10, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 550.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 225.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 11000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/MidoriM_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["Momoi_s"] = {Effect = nil, Splash = false, Terminate = false},
            ["default"] = path .. "/effects/Midori_hit.lua" -- 默认效果
        },
        Deflect = -- 这个是被防御的效果
        {}
    }

})

-- 花冈 柚子（Yuzu）
------------------------柚子-----------------------------


table.insert(Projectiles, {
    SaveName = "BA_Yuzu",

    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图

    Gravity = 500,
    ProjectileSpriteMipMap = true,
    DrawBlurredProjectile = false,
    ProjectileMass = 1,
    ProjectileDrag = 0,
    Impact = 0,
    MaxAge = 120,
    DetonatesOnExpiry = true,
    CanBeShotDown = true,
    AntiAirHitpoints = 200,
    DestroyShields = true,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = false,
    CollidesWithBackgroundMaterials = true,
    CollidesWithLike = true,
    CollidesWithLikeTag = "yuzu",
    ProjectileThickness = 3.0,
    ProjectileShootDownRadius = 100,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 2400, -- large enough to destroy an undamaged cannon
    ProjectileSplashDamage = 100, -- low splash damage
    ProjectileSplashDamageMaxRadius = 350.0,
    DeviceDamageBonus = 150,
    WeaponDamageBonus = 400,
    ProjectileSplashMaxForce = 0, -- moderate shockwave
    SpeedIndicatorFactor = 1,
    MomentumThreshold = {default = {Reflect = 1, Penetrate = 0}},
    DamageMultiplier = {
        {SaveName = "bracing", Splash = 4},
        {SaveName = "backbracing", Splash = 4},
    },


    TrailEffect = path .. "/effects/Yuzu_trail.lua",

    Effects = {
        Impact = {["default"] = path .. "/effects/Yuzu_hit.lua"},
        Deflect = {
            ["armour"] = "effects/armor_ricochet.lua",
            ["door"] = "effects/armor_ricochet.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua"
        }
    }
})

-- 拦截抗性：flak 破片与激光打柚子弹只剩 28% / 0.012%（原版榴弹炮同款口径）
SetDamageMultiplierSpecific("shrapnel", "BA_Yuzu", "AntiAir", 0.28)
SetDamageMultiplierSpecific("laser", "BA_Yuzu", "AntiAir", 1.2E-4)

-- 柚子（女仆）（YuzuM）
------------------------柚子(女仆)-----------------------------

table.insert(Projectiles, {
    SaveName = "BA_YuzuM",

    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图

    Gravity = 500,
    ProjectileSpriteMipMap = true,
    DrawBlurredProjectile = false,
    ProjectileMass = 1,
    ProjectileDrag = 0,
    Impact = 0,
    MaxAge = 120,
    DetonatesOnExpiry = true,
    CanBeShotDown = true,
    AntiAirHitpoints = 300,
    DestroyShields = true,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = false,
    CollidesWithBackgroundMaterials = true,
    CollidesWithLike = true,
    CollidesWithLikeTag = "yuzuM",
    ProjectileThickness = 3.0,
    ProjectileShootDownRadius = 100,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 4800, -- large enough to destroy an undamaged cannon
    ProjectileSplashDamage = 160, -- low splash damage
    ProjectileSplashDamageMaxRadius = 450.0,
    DeviceDamageBonus = 300,
    WeaponDamageBonus = 500,
    ProjectileSplashMaxForce = 0, -- moderate shockwave
    SpeedIndicatorFactor = 1,
    MomentumThreshold = {default = {Reflect = 1, Penetrate = 0}},
    DamageMultiplier = {
        {SaveName = "bracing", Splash = 3},
        {SaveName = "backbracing", Splash = 3},
    },


    TrailEffect = path .. "/effects/YuzuM_trail.lua",

    Effects = {
        Impact = {["default"] = path .. "/effects/YuzuM_hit.lua"},
        Deflect = {
            ["armour"] = "effects/armor_ricochet.lua",
            ["door"] = "effects/armor_ricochet.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua"
        }
    }
})





-- 拦截抗性：与柚子常服同口径
SetDamageMultiplierSpecific("shrapnel", "BA_YuzuM", "AntiAir", 0.28)
SetDamageMultiplierSpecific("laser", "BA_YuzuM", "AntiAir", 1.2E-4)

-- 天童 爱丽丝（Alice）

table.insert(Projectiles, {
    SaveName = "BA_Alice", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -2, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 2000, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 1000, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 200, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,
    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Alice_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["DFL"] = {Effect = nil, Splash = false, Terminate = false},
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},

            ["default"] = path .. "/effects/Alice_hit.lua"
            -- ["default"] = path .. "/effects/mushroom_cloudA.lua"

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {}
    }

})

-- 爱丽丝加强射弹
table.insert(Projectiles, {
    SaveName = "BA_Alice2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 100, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1000, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 500, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 62.5, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["DFL"] = {Effect = nil, Splash = false, Terminate = false},
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},

            -- ["default"] = path .. "/effects/Alice_hit.lua",
            ["default"] = path .. "/effects/mushroom_cloudA.lua"

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {}
    }
})

-- 天童 爱丽丝（女仆）（AliceM）

table.insert(Projectiles, {
    SaveName = "BA_AliceM", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -2, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 2000, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 1000000, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 150, -- 子弹溅射范围
    ProjectileSplashMaxForce = 5000000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,
    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Alice_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["DFL"] = {Effect = nil, Splash = false, Terminate = false},
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},

            ["default"] = path .. "/effects/AliceM_hit.lua"
            -- ["default"] = path .. "/effects/mushroom_cloudA.lua"

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {}
    }

})

-- 天童 爱丽丝（临战）（AliceA）
AliceAshot = {
    Effect = path .. "/effects/Alice_fire.lua",
    Projectile = {Count = 1, Type = "BA_AliceA_Shot", Speed = 10000, StdDev = 0.004},
    Terminate = false
}
AliceACharge = {
    Effect = path .. "/effects/AliceA_charge.lua",
    Terminate = false
}
AliceAlaser = {
    Projectile = {Count = 1, Type = "BA_AliceA_Laser", Speed = 22500, StdDev = 0},
    Terminate = false
}
table.insert(Projectiles, {
    SaveName = "BA_AliceA",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/NULL.png",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 20000,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 100000,
    ProjectileDamage = 5.0,
    PenetrationDamage = 1,
    PenetrationSpeedMultiplier = 0.5,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.2,
    ProjectileSplashMaxForce = 2500,
    SpeedIndicatorFactor = 0.05,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0,
    TrailEffect = nil,
    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},
    Effects = {
        Impact = {["default"] = "effects/impact_heavy.lua"},
        Deflect = {["armour"] = "effects/armor_ricochet.lua"},
        Age = {
            t3600 = AliceAshot,
            t3800 = AliceAshot,
            t4000 = AliceAshot,
            t4200 = AliceAshot,
            t4201 = AliceACharge,
            t6500 = AliceAlaser,
            t10001 = {Terminate = true}
        },
        Penetrate = {
            ["armour"] = {Effect = "effects/bullet_armor_hit.lua", Terminate = false}
        }
    }
})

table.insert(Projectiles, {
    SaveName = "BA_AliceA_Shot",
    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 10,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 2.4,
    ProjectileShootDownRadius = 10.0,
    Impact = 125000,
    ProjectileDamage = 2000,
    ProjectileSplashDamage = 100,
    ProjectileSplashDamageMaxRadius = 400,
    ProjectileSplashMaxForce = 125000,
    CollidesWithBeams = false,
    Gravity = 0,
    TrailEffect = path .. "/effects/AliceA_shot_trail.lua",
    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},
    Effects = {
        Impact = {["default"] = "effects/mortar_air_burst.lua"},
        Deflect = {}
    }
})

table.insert(Projectiles, {
    SaveName = "BA_AliceA_Laser",
    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 10,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 100000,
    ProjectileDamage = 50,
    ProjectileSplashDamage = 30,
    ProjectileSplashDamageMaxRadius = 96,
    ProjectileSplashMaxForce = 50000,
    Gravity = 0,
    TrailEffect = path .. "/effects/AliceA_laser_trail.lua",
    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},
    Effects = {
        Impact = {
            ["default"] = {
                Effect = path .. "/effects/AliceA_laser_impact.lua",
                Projectile = {Count = 1, Type = "BA_AliceA_LaserImpact", Speed = 0.001, StdDev = 0},
                Terminate = true
            }
        },
        Deflect = {}
    }
})

-- 类激光冲击：命中点的高溅射分裂弹（隐形），第一段
local AliceALaserImpact = {
    SaveName = "BA_AliceA_LaserImpact",
    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 10,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 100000,
    ProjectileDamage = 6,
    ProjectileSplashDamage = 400,
    ProjectileSplashDamageMaxRadius = 240,
    ProjectileSplashMaxForce = 400000,
    Gravity = 0,
    TrailEffect = nil,
    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Effects = {
        Impact = {["default"] = "effects/impact_heavy.lua"},
        Deflect = {},
        Age = {}
    }
}
table.insert(Projectiles, AliceALaserImpact)
-- 75ms 一发，共 5 发分裂弹；每发再分出 5 个
for index = 1, 5 do
    AliceALaserImpact.Effects.Age["t" .. index * 75] = {
        Projectile = {Count = 1, speed = 1, Type = "BA_AliceA_LaserExp"},
        Splash = true,
        Terminate = false
    }
end

-- 类激光冲击：第二段分裂弹（隐形），每个再分 5 个
table.insert(Projectiles, {
    SaveName = "BA_AliceA_LaserExp",
    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 10,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 100000,
    ProjectileDamage = 6,
    ProjectileSplashDamage = 75,
    ProjectileSplashDamageMaxRadius = 375,
    ProjectileSplashMaxForce = 150000,
    Gravity = 0,
    TrailEffect = nil,
    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Effects = {
        Impact = {["default"] = "effects/impact_heavy.lua"},
        Deflect = {},
        Age = {
            t10 = {
                Projectile = {Count = 5, Type = "BA_AliceA_LaserExp2", Speed = 8000, StdDev = 0.5},
                Splash = true,
                Terminate = true
            }
        }
    }
})

-- 类激光冲击：第三段分裂弹（隐形），真正的溅射伤害
table.insert(Projectiles, {
    SaveName = "BA_AliceA_LaserExp2",
    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 10,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 100000,
    ProjectileDamage = 6,
    ProjectileSplashDamage = 40,
    ProjectileSplashDamageMaxRadius = 340,
    ProjectileSplashMaxForce = 100000,
    Gravity = 0,
    TrailEffect = nil,
    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = true,
    Effects = {
        Impact = {["default"] = "effects/impact_heavy.lua"},
        Deflect = {},
        }
})

-- 无名众神的王女（AliceU）
AliceU0 = {
    Projectile = {Count = 8, Type = "BA_AliceU3", Speed = 20000, StdDev = 0.04},
    Terminate = false
}
AliceTU = {
    Effect = path .. "/effects/AliceU_charge.lua",
    Projectile = {Count = 1, Type = "BA_AliceU2", Speed = 0.001, StdDev = 0},
    Terminate = false
}
table.insert(Projectiles, {
    SaveName = "BA_AliceU", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -2, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 1, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1, -- 子弹溅射范围
    ProjectileSplashMaxForce = 1, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {},
        Age = {
            t4000 = AliceTU,
            t7000 = AliceTU,
            t8500 = AliceTU,
            t9000 = AliceTU,
            t9400 = AliceTU,
            t9600 = AliceTU,
            t9700 = AliceTU,
            t9800 = AliceTU,
            t9900 = AliceTU,
            t9950 = AliceTU,
            t9975 = AliceTU,
            t9990 = AliceTU,
            t9995 = AliceTU,
            t9996 = AliceTU,
            t9997 = AliceTU,
            t9998 = AliceTU,
            t9999 = AliceTU,
            t10000 = AliceU0,
            t10500 = AliceU0,
            t11000 = AliceU0,
            t11500 = AliceU0,
            t12000 = AliceU0,
            t12001 = {Terminate = true},
        },

        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {}
    }

})

table.insert(Projectiles, {
    SaveName = "BA_AliceU2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -10, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 100000, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 100, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 10000, -- 子弹溅射范围
    ProjectileSplashMaxForce = 1, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1,
    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/AliceU_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["DFL"] = {Effect = nil, Splash = false, Terminate = false},
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},

            ["default"] = path .. "/effects/AliceU_hit.lua"
            -- ["default"] = path .. "/effects/mushroom_cloudA.lua"

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {}
    }

})
table.insert(Projectiles, {
    SaveName = "BA_AliceU3", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -2, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 10000, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 1000000, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 700, -- 子弹溅射范围
    ProjectileSplashMaxForce = 1000000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,
    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/AliceU_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["DFL"] = {Effect = nil, Splash = false, Terminate = false},
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},

            ["default"] = path .. "/effects/AliceU_hit.lua"
            -- ["default"] = path .. "/effects/mushroom_cloudA.lua"

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {}
    }

})

-- 天童 凯伊（Kei）

table.insert(Projectiles, {
    SaveName = "BA_Kei", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 1, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,
    Gravity = 0, -- 重力
    MaxAge = 35,
    -- TrailEffect = path .. "/effects/Alice_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = {Effect = nil, Splash = false, Terminate = false}},
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {}
    }

})

-- 猫冢 响（Hibiki）
-- 猫冢 响：5 发迫击炮弹（B 方案：武器直接发射，RoundsEachBurst=5 / RoundPeriod=0.4）
table.insert(Projectiles, {
    SaveName = "BA_Hibiki_Shell",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/media/Hibiki_shell.png",
    ProjectileSpriteMipMap = true,
    DrawBlurredProjectile = false,
    ProjectileMass = 20,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 10.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 200000,
    ProjectileDamage = 300,
    PenetrationDamage = 0,
    ProjectileSplashDamage = 200,
    ProjectileSplashDamageMaxRadius = 225,
    ProjectileSplashMaxForce = 60000,
    SpeedIndicatorFactor = 0.05,
    TrailEffect = path .. "/effects/Hibiki_trail.lua",
    Effects = {
        Impact = {["default"] = path .. "/effects/Hibiki_hit.lua"},
        Deflect = {}
    }
})

-- 野正 莱依（Rei）
table.insert(Projectiles, {
    SaveName = "BA_Rei",
    ProjectileType = "mortar",
    ProjectileSprite = "weapons/media/bullet",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = true,
    ProjectileMass = 35,
    ProjectileDrag = -0.01,
    DeflectedByShields = false,
    ExplodeOnTouch = false,
    ProjectileThickness = 10.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 80000,
    ProjectileDamage = 5000,
    PenetrationDamage = 0,
    ProjectileSplashDamage = 150,
    ProjectileSplashDamageMaxRadius = 300,
    ProjectileSplashMaxForce = 80000,
    SpeedIndicatorFactor = 0.05,
    TrailEffect = path .. "/effects/Rei_trail.lua",
    Effects = {
        Impact = {["default"] = path .. "/effects/Rei_hit.lua"},
        Deflect = {}
    }
})

-- 角楯 花凛（Karin）

KarinDetonation = {
    Effect = path .. "/effects/Karin_fire.lua",
    Projectile = {Count = 1, Type = "BA_Karin2", StdDev = 0, Speed = 10000},
    Terminate = true
}
table.insert(Projectiles, {
    SaveName = "BA_Karin", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 2000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 0.001, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {t3600 = KarinDetonation},
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Karin2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/media/Azusa_bullet.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 0.001, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 1, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,

    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Karin_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},

            ["default"] = nil
        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        }
    }

})

-- 3000米狙击弹
table.insert(Projectiles, {
    SaveName = "BA_Karin3", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = true, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -0.5, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 2500.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 575.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 700.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,

    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Karin_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = {
        Impact = {
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},

            ["default"] = path .. "/effects/Karin_hit.lua" -- 默认效果
        },
        Deflect = {}
    }

})

-- ---------- 5.2 圣三一（Trinity） ----------

-- 守月 铃美（Suzumi）
table.insert(Projectiles, {
    SaveName = "BA_Suzumi",

    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/media/Suzumi_bullet.tga",
    ProjectileSpriteMipMap = true,
    DrawBlurredProjectile = false,
    ProjectileMass = 1,
    ProjectileDrag = 0,
    Impact = 400000,
    DestroyShields = true,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 3.0,
    ProjectileShootDownRadius = 100,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 50, -- large enough to destroy an undamaged cannon
    ProjectileSplashDamage = 50.0, -- low splash damage
    ProjectileSplashDamageMaxRadius = 300.0,
    ProjectileSplashMaxForce = 90000, -- moderate shockwave
    SpeedIndicatorFactor = 0.75,
    -- Gravity = 600,
    WeaponDamageBonus = 100.0,
    AntiAirHitpoints = 10,
    EMPRadius = 1200,
    EMPOffset = 0,
    EMPDuration = 7.5,

    DamageMultiplier = {
        {SaveName = "BA_bracing", Direct = 5, Splash = 1.5},
        {SaveName = "BA_smokewooddoor", Direct = 5, Splash = 1.5}

    },

    TrailEffect = path .. "/effects/Suzumi_trail.lua",

    Effects = {
        Impact = {["default"] = path .. "/effects/Suzumi_hit.lua"},
        Deflect = {
            ["armour"] = "effects/armor_ricochet.lua",
            ["door"] = "effects/armor_ricochet.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua"
        }
    }
})

-- 下江 小春（Koharu）
table.insert(Projectiles, {
    SaveName = "BA_Koharu",

    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/media/gds.png",
    ProjectileSpriteMipMap = true,
    DrawBlurredProjectile = false,
    ProjectileMass = 1,
    ProjectileDrag = 0,
    Impact = 400000,
    DestroyShields = true,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 3.0,
    ProjectileShootDownRadius = 100,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 200, -- large enough to destroy an undamaged cannon
    ProjectileSplashDamage = 300.0, -- low splash damage
    ProjectileSplashDamageMaxRadius = 300.0,
    ProjectileSplashMaxForce = 220000, -- moderate shockwave
    SpeedIndicatorFactor = 0.75,
    -- Gravity = 600,
    -- WeaponDamageBonus = 100.0,
    AntiAirHitpoints = 20,

    TrailEffect = path .. "/effects/Koharu_trail.lua",

    Effects = {
        Impact = {["default"] = path .. "/effects/Koharu_hit.lua"},
        Deflect = {
            ["armour"] = "effects/armor_ricochet.lua",
            ["door"] = "effects/armor_ricochet.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua"
        }
    }
})

-- 伊落 玛丽（Mari）
table.insert(Projectiles, {
    SaveName = "BA_Mari",

    ProjectileType = "bullet",
    ProjectileSprite = "weapons/media/bullet",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = true,
    ProjectileMass = 0.2,
    ProjectileDrag = -30,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 2.0,
    ProjectileShootDownRadius = 0,
    ProjectileShootDownRadiusBeamWidth = 0,
    CollisionLookaheadDist = 0,
    Impact = 10000,
    ProjectileDamage = 1.0,
    AntiAirDamage = 0,
    WeaponDamageBonus = 1.0,
    SpeedIndicatorFactor = 5.0,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    Gravity = 0,

    Effects = {
        Impact = {
            ["DFL"] = {Effect = nil, Splash = false, Terminate = false},
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_Miyu3"] = {Effect = nil, Splash = false, Terminate = true},
            ["BA_Yuuka2"] = {Effect = nil, Splash = false, Terminate = true},
            ["BA_Hoshino3R"] = {Effect = nil, Splash = false, Terminate = true},
            ["BA_Kurumi3R"] = {Effect = nil, Splash = false, Terminate = true},

            ["default"] = {
                Effect = nil,
                Projectile = {Count = 1, Type = "BA_MARIR2", Speed = 1},
                Offset = -20,
                Terminate = true
            }
        },
        Deflect = {}
    }
})

local BA_MARIR = DeepCopy(BA_Yuuka_PROJ)
BA_MARIR.SaveName = "BA_MARIR2"
BA_MARIR.MaxAge = 20
BA_MARIR.ProjectileShootDownRadius = 650
BA_MARIR.AntiAirHitpoints = 2000 -- 独立于优香盾（DeepCopy 不跟随模板改数值）
BA_MARIR.TrailEffect = path .. "/effects/Mari_trail.lua"
BA_MARIR.Projectile = {
    Root = {
        Name = "Root",
        Angle = 0,
        Pivot = {0, 0, 1000},
        Sprite = path .. "/weapons/media/hd.png",
        Scale = 2.81665, -- 0.0043333
        Colour = {255, 165, 20, 255}
    }
}
BA_MARIR.Effects.Impact["BA_Kurumi2"] = {
    Effect = nil,
    Splash = false,
    Terminate = false
}
BA_MARIR.Effects.Impact["BA_Miyu3"] = {
    Effect = nil,
    Splash = false,
    Terminate = false
}

table.insert(Projectiles, BA_MARIR)

-- 若叶 日向（Hinata）

HinataDetonation = {
    Effect = path .. "/effects/Hinata_fire.lua",
    Projectile = {Count = 1, Type = "BA_Hinata2", StdDev = 0, Speed = 10000},
    Terminate = true
}
table.insert(Projectiles, {
    SaveName = "BA_Hinata", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {t3600 = HinataDetonation},
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Hinata2",

    ProjectileType = "mortar",
    DrawBlurredProjectile = false,
    ProjectileMass = 20.0,
    ProjectileDrag = 0,
    ProjectileIncendiary = false,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 15,
    Impact = 200000,
    DisableShields = true,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 60.0,
    ProjectileSplashDamage = 90.0,
    ProjectileSplashDamageMaxRadius = 130.0,
    SpeedIndicatorFactor = 0.05,

    TrailEffect = path .. "/effects/Hinata_trail.lua",

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Sprite = path .. "/weapons/media/book.dds",
            Scale = 2
        }
    },

    Effects = {
        Impact = {["default"] = path .. "/effects/Hinata_hit.lua"},
        Deflect = {}
    }
})
-- 炮击炸弹
table.insert(Projectiles, {
    SaveName = "BA_Hinata2a",

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = true, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 50, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 35.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 150.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 450.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 200.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 50000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚

    -- Gravity = 0,

    TrailEffect = path .. "/effects/Hinata2_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["default"] = path .. "/effects/Hinata2_hit.lua" -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        }
    }

})

-- 白洲 梓（Azusa）
AzusaDetonation = {
    Effect = path .. "/effects/Azusa_fire.lua",
    Projectile = {Count = 1, Type = "BA_Azusa2", StdDev = 0, Speed = 10000},
    Terminate = true
}
table.insert(Projectiles, {
    SaveName = "BA_Azusa", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {
            t1 = {
                Effect = path .. "/effects/Azusa_rd.lua",
                Projectile = nil,
                Terminate = false
            },
            t3600 = AzusaDetonation
        },
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Azusa2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/media/Azusa_bullet.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 20, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,
    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Azusa_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["BA_Azusa2"] = {Effect = nil, Splash = false, Terminate = false},
            ["default"] = {
                Effect = nil,
                Projectile = {
                    Count = 1,
                    Type = "BA_Azusa3",
                    Speed = 1,
                    StdDev = 0
                },
                Offset = -100,
                Terminate = true
            } -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        }
    }

})

AzusaL = {
    Effect = nil,
    Projectile = {Count = 1, Type = "BA_Azusa_a", Speed = 4500},
    Offset = -100,
    Terminate = false
}

-- 虚拟射弹
table.insert(Projectiles, {
    SaveName = "BA_Azusa3", -- 第二次子弹发射出去后的效果

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = true, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 19, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 6.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 20, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 1, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,
    Gravity = 0, -- 重力
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["default"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_Azusa2"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_Azusa3"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_Azusa_a"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_Azusa_b"] = {Effect = nil, Splash = false, Terminate = false}
        },
        Deflect = -- 这个是被防御的效果
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {
            t100 = AzusaL,
            t250 = AzusaL,
            t400 = AzusaL,
            t550 = AzusaL,
            t700 = AzusaL,
            t850 = AzusaL,
            t1000 = AzusaL,
            t1150 = AzusaL,
            t1300 = AzusaL,
            t1450 = AzusaL,
            t1600 = AzusaL,
            t3000 = {
                Effect = nil,
                Projectile = {
                    Count = 1,
                    Type = "BA_Azusa_b",
                    Speed = 5000,
                    StdDev = 0
                },
                Offset = -100,
                Terminate = true
            }
        }
    }

})

-- 梓 小伤害子弹
table.insert(Projectiles, {
    SaveName = "BA_Azusa_a",

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 25.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 170.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 200000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,
    Gravity = 0, -- 重力

    -- TrailEffect = path .. "/effects/Azusa_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["BA_Azusa2"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_Azusa3"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_Azusa_a"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_Azusa_b"] = {Effect = nil, Splash = false, Terminate = false},
            ["default"] = path .. "/effects/Azusa_hit.lua" -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        }
    }

})

-- 梓 大伤害子弹
table.insert(Projectiles, {
    SaveName = "BA_Azusa_b",

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/media/Azusa_bullet.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -200, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 2200.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 175.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 310.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 80000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,
    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Azusa_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    DamageMultiplier = {{SaveName = "reactor", Direct = 0, Splash = 0}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["BA_Azusa2"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_Azusa3"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_Azusa_a"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_Azusa_b"] = {Effect = nil, Splash = false, Terminate = false},
            ["default"] = path .. "/effects/Azusa_explosion.lua" -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        }
    }

})

-- 白洲 梓（阿里乌斯）（AzusaA）—— 叛变后替换原梓的独立弹链，数值与原梓互不影响，可直接改这里
AzusaADetonation = {
    Effect = path .. "/effects/Azusa_fire.lua",
    Projectile = {Count = 1, Type = "BA_AzusaA2", StdDev = 0, Speed = 10000},
    Terminate = true
}
table.insert(Projectiles, {
    SaveName = "BA_AzusaA",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/NULL.png",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 20000,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 100000,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 5.0,
    PenetrationDamage = 1,
    PenetrationSpeedMultiplier = 0.5,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    ProjectileSplashMaxForce = 2500,
    WeaponDamageBonus = 2.0,
    SpeedIndicatorFactor = 0.05,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0,
    TrailEffect = nil,
    Effects = {
        Impact = {
            ["device"] = "effects/impact_heavy.lua",
            ["foundations"] = "effects/impact_heavy_ground.lua",
            ["rocks01"] = "effects/impact_heavy_ground.lua",
            ["bracing"] = "effects/impact_heavy.lua",
            ["armour"] = "effects/impact_heavy.lua",
            ["door"] = "effects/impact_heavy.lua",
            ["default"] = "effects/impact_heavy.lua",
            ["shield"] = ""
        },
        Deflect = {
            ["armour"] = "effects/armor_ricochet.lua",
            ["door"] = "effects/armor_ricochet.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua"
        },
        Age = {
            t1 = {
                Effect = path .. "/effects/Azusa_rd.lua",
                Projectile = nil,
                Terminate = false
            },
            t3600 = AzusaADetonation
        },
        Penetrate = {
            ["bracing"] = "effects/bullet_bracing_hit.lua",
            ["armour"] = "effects/bullet_armor_hit.lua",
            ["door"] = "effects/bullet_armor_hit.lua",
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            }
        }
    }
})

table.insert(Projectiles, {
    SaveName = "BA_AzusaA2",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/media/Azusa_bullet.png",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 6,
    ProjectileDrag = 0,
    DeflectedByShields = true,
    ExplodeOnTouch = false,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 0,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 40,
    PenetrationDamage = 0,
    ProjectileSplashDamage = 1.75,
    ProjectileSplashDamageMaxRadius = 1.5,
    ProjectileSplashMaxForce = 0,
    WeaponDamageBonus = 2.0,
    SpeedIndicatorFactor = 0.05,
    AntiAirHitpoints = 1000000000,
    Gravity = 0,
    TrailEffect = path .. "/effects/Azusa_trail.lua",
    Effects = {
        Impact = {
            ["BA_AzusaA2"] = {Effect = nil, Splash = false, Terminate = false},
            ["default"] = {
                Effect = nil,
                Projectile = {
                    Count = 1,
                    Type = "BA_AzusaA3",
                    Speed = 1,
                    StdDev = 0
                },
                Offset = -100,
                Terminate = true
            }
        },
        Deflect = {
            ["armour"] = "effects/armor_ricochet.lua",
            ["door"] = "effects/armor_ricochet.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua"
        }
    }
})

AzusaAL = {
    Effect = nil,
    Projectile = {Count = 1, Type = "BA_AzusaA_a", Speed = 4500},
    Offset = -100,
    Terminate = false
}

table.insert(Projectiles, {
    SaveName = "BA_AzusaA3",
    ProjectileType = "mortar",
    ProjectileSprite = nil,
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = true,
    ProjectileMass = 19,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 6.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 0,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 1.0,
    PenetrationDamage = 20,
    PenetrationSpeedMultiplier = 1,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    ProjectileSplashMaxForce = 0,
    WeaponDamageBonus = 2.0,
    SpeedIndicatorFactor = 0.05,
    AntiAirHitpoints = 1000000000,
    Gravity = 0,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    TrailEffect = nil,
    Effects = {
        Impact = {
            ["default"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_AzusaA2"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_AzusaA3"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_AzusaA_a"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_AzusaA_b"] = {Effect = nil, Splash = false, Terminate = false}
        },
        Deflect = {
            ["armour"] = "effects/armor_ricochet.lua",
            ["door"] = "effects/armor_ricochet.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua"
        },
        Age = {
            t100 = AzusaAL,
            t250 = AzusaAL,
            t400 = AzusaAL,
            t550 = AzusaAL,
            t700 = AzusaAL,
            t850 = AzusaAL,
            t1000 = AzusaAL,
            t1150 = AzusaAL,
            t1300 = AzusaAL,
            t1450 = AzusaAL,
            t1600 = AzusaAL,
            t3000 = {
                Effect = nil,
                Projectile = {
                    Count = 1,
                    Type = "BA_AzusaA_b",
                    Speed = 5000,
                    StdDev = 0
                },
                Offset = -100,
                Terminate = true
            }
        }
    }
})

table.insert(Projectiles, {
    SaveName = "BA_AzusaA_a",
    ProjectileType = "mortar",
    ProjectileSprite = nil,
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 20,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 100000,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 10.0,
    PenetrationDamage = 0,
    PenetrationSpeedMultiplier = 0.5,
    ProjectileSplashDamage = 43.75,
    ProjectileSplashDamageMaxRadius = 255.0,
    ProjectileSplashMaxForce = 200000,
    WeaponDamageBonus = 2.0,
    SpeedIndicatorFactor = 0.05,
    AntiAirHitpoints = 1000000000,
    Gravity = 0,
    Effects = {
        Impact = {
            ["BA_AzusaA2"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_AzusaA3"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_AzusaA_a"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_AzusaA_b"] = {Effect = nil, Splash = false, Terminate = false},
            ["default"] = path .. "/effects/Azusa_hit.lua"
        },
        Deflect = {
            ["armour"] = "effects/armor_ricochet.lua",
            ["door"] = "effects/armor_ricochet.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua"
        }
    }
})

table.insert(Projectiles, {
    SaveName = "BA_AzusaA_b",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/media/Azusa_bullet.png",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 20,
    ProjectileDrag = -200,
    DeflectedByShields = false,
    ExplodeOnTouch = false,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 100000,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 4400.0,
    PenetrationDamage = 0,
    PenetrationSpeedMultiplier = 0.5,
    ProjectileSplashDamage = 306.25,
    ProjectileSplashDamageMaxRadius = 465.0,
    ProjectileSplashMaxForce = 80000,
    WeaponDamageBonus = 2.0,
    SpeedIndicatorFactor = 0.05,
    AntiAirHitpoints = 1000000000,
    Gravity = 0,
    TrailEffect = path .. "/effects/Azusa_trail.lua",
    DamageMultiplier = {{SaveName = "reactor", Direct = 0, Splash = 0}},
    Effects = {
        Impact = {
            ["BA_AzusaA2"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_AzusaA3"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_AzusaA_a"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_AzusaA_b"] = {Effect = nil, Splash = false, Terminate = false},
            ["default"] = path .. "/effects/Azusa_explosion.lua"
        },
        Deflect = {
            ["armour"] = "effects/armor_ricochet.lua",
            ["door"] = "effects/armor_ricochet.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua"
        }
    }
})

-- 白洲 梓（泳装）（AzusaS）

table.insert(Projectiles, {
    SaveName = "BA_AzusaS", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 1, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,
    Gravity = 0, -- 重力
    MaxAge = 35,
    -- TrailEffect = path .. "/effects/Alice_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = {Effect = nil, Splash = false, Terminate = false}},
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {}
    }
})

-- 浦和花子（泳装）（Hanako）
------------------------花子-----------------------------
HanakoEffect = {
    Effect = path .. "/effects/Hanako_fire.lua",
    Projectile = {Count = 15, Type = "BA_Hanako_1", Speed = 9000, StdDev = 0.04},
    Offset = 0,
    Terminate = false
}
table.insert(Projectiles, {
    SaveName = "BA_Hanako", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {
            t1100 = HanakoEffect,
            t1200 = HanakoEffect,
            t1300 = HanakoEffect,
            t1301 = {Terminate = true}

        },
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Hanako_1",

    ProjectileType = "mortar", -- necessary to make a trail
    ProjectileSprite = path .. "/weapons/media/EMPbullet",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = true,
    ProjectileMass = 2,
    ProjectileDrag = 0,
    DeflectedByShields = true,
    DeflectedByTerrain = false,
    ExplodeOnTouch = false,
    PassesThroughMaterials = false,
    ProjectileThickness = 8,
    ProjectileShootDownRadius = 12,
    ProjectileShootDownRadiusBeamWidth = 200,
    Impact = 250000,
    ImpactMomentumLimit = 200000,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 35.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 2000, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.3, -- 穿透速度衰减
    ProjectileSplashDamage = 20.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 120.0, -- 子弹溅射范围
    DeviceDamageBonus = 1, -- applied only to devices, not weapons or structure
    WeaponDamageBonus = 250.0,
    SpeedIndicatorFactor = 0.05,
    Gravity = 900,

    TrailEffect = path .. "/effects/Hanako_trail.lua",

    Effects = {
        ImpactDevice = {
            ["default"] = path .. "/effects/Hanako_hit.lua",
            ["tumor"] = path .. "/effects/Hanako_hit.lua"
        },
        Impact = {["default"] = path .. "/effects/Hanako_hit.lua"},
        Deflect = {
            ["bracing"] = "effects/bullet_bracing_hit.lua",
            ["backbracing"] = "effects/bullet_bracing_hit.lua",
            ["armour"] = "effects/bullet_armor_ricochet.lua",
            ["door"] = "effects/bullet_armor_ricochet.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua"

        }
    },
    DamageMultiplier = {{SaveName = "BA_tumor", Direct = 0, Splash = 0}}
})

-- 古关 忧（BA_Ui）

table.insert(Projectiles, {
    SaveName = "BA_Ui", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 1, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,
    Gravity = 0, -- 重力
    MaxAge = 35,
    -- TrailEffect = path .. "/effects/Alice_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = {Effect = nil, Splash = false, Terminate = false}},
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {}
    }

})

-- 宇泽 玲纱（Reisa）

Reisa1 = {
    Effect = path .. "/effects/Reisa_fire.lua",
    Projectile = {Count = 20, Type = "BA_Reisa2", Speed = 8000, StdDev = 0.025},
    Offset = 0,
    Terminate = false
}

table.insert(Projectiles, {
    SaveName = "BA_Reisa", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {t3600 = Reisa1, t4200 = Reisa1, t4201 = {Terminate = true}},
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Reisa2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 4, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 50.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 6000, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.59, -- 穿透速度衰减
    ProjectileSplashDamage = 20.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 80.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 11000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    -- WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    MaxAge = 5,
    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Reisa_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["default"] = "effects/mortar_air_burst.lua" -- 默认效果
        },
        Deflect = -- 这个是被防御的效果
        {}
    }

})

-- 百合园 圣娅（Seia）

table.insert(Projectiles, {
    SaveName = "BA_Seia", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 1, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,
    Gravity = 0, -- 重力
    MaxAge = 30,
    -- TrailEffect = path .. "/effects/Alice_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = {Effect = nil, Splash = false, Terminate = false}},
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {}
    }

})

-- 桐藤 渚（Nagisa）

NagisaDetonation = {
    Effect = path .. "/effects/Nagisa_fire.lua",
    Projectile = {Count = 1, Type = "BA_Nagisa2", StdDev = 0, Speed = 10000},
    Terminate = true
}
table.insert(Projectiles, {
    SaveName = "BA_Nagisa", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {t3600 = NagisaDetonation},
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Nagisa2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/media/Azusa_bullet.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 20, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚

    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Nagisa_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = path .. "/effects/Nagisa_hit.lua"},
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        }
    }

})

-- 炮击炸弹
table.insert(Projectiles, {
    SaveName = "BA_Nagisa2a",

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = true, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 50, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 35.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 150, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 50.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 250.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 50000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚

    Gravity = 0,

    TrailEffect = path .. "/effects/Nagisa2_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["default"] = path .. "/effects/Nagisa2_hit.lua" -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            -- ["default"] = "mods/dlc2/effects/impact_paveway.lua" -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        }
    }

})

-- 圣园 未花（Mika）
mikax1 = {
    Effect = path .. "/effects/Mika_fire.lua",
    Projectile = {Count = 1, Type = "BA_Mika_s", Speed = 10000, StdDev = 0.01},
    Offset = 0,
    Terminate = false
}
mikax2 = {
    Effect = nil,
    Projectile = {Count = 1, Type = "BA_Mika_l", Speed = 12500, StdDev = 0},
    Offset = 0,
    Terminate = true
}
table.insert(Projectiles, {
    SaveName = "BA_Mika", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.1, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {
            t3600 = mikax1,
            t3700 = mikax1,
            t3800 = mikax1,
            t3900 = mikax1,

            t4400 = mikax1,
            t4500 = mikax1,
            t4600 = mikax1,
            t4700 = mikax1,
            t4800 = mikax1,
            t4900 = mikax1,

            t5500 = mikax2

        },
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Mika_s", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/media/Mika_bullet.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = true, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 120.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 225.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 225.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 55000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚

    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Mika_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},

            ["default"] = path .. "/effects/Mika_hit.lua" -- 默认效果
        },
        Deflect = -- 这个是被防御的效果
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

mikax3 = {
    Effect = path .. "/effects/Mika_StoreEnergy.lua",
    Projectile = {Count = 1, Type = "BA_Mika_l2", Speed = 0.01, StdDev = 0},
    Terminate = true
}

table.insert(Projectiles, {
    SaveName = "BA_Mika_l", -- 第二次子弹发射出去后的效果

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = true, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 19, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 6.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1000, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 1, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚

    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},

            ["default"] = mikax3 -- 默认效果
        },
        Deflect = -- 这个是被防御的效果
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        }
    }

})

mikax4 = {
    Effect = path .. "/effects/Mika_explosion.lua",
    Splash = true,
    Terminate = true
}

table.insert(Projectiles, {
    SaveName = "BA_Mika_l2", -- 大爆炸子弹

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = true, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 19, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 6.0, -- 不清楚
    ProjectileShootDownRadius = 0.001, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 10000.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 60, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 325.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 570.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 150000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},

            ["default"] = nil -- 默认效果
        },
        Deflect = -- 这个是被防御的效果
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        },
        Age = {t4000 = mikax4}
    }

})

-- ---------- 5.3 格黑娜（Gehenna） ----------

-- 赤司 淳子（Junko）

JunkoDetonation = {
    Effect = path .. "/effects/Junko_fire.lua",
    Projectile = {Count = 1, Type = "BA_Junko2", StdDev = 0, Speed = 10000},
    Terminate = true
}
table.insert(Projectiles, {
    SaveName = "BA_Junko", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {t3600 = JunkoDetonation},
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Junko2",

    ProjectileType = "mortar",
    DrawBlurredProjectile = false,
    ProjectileMass = 20.0,
    ProjectileDrag = -10,
    ProjectileIncendiary = false,
    DeflectedByShields = true,
    ExplodeOnTouch = false,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 15,
    Impact = 0,
    DisableShields = true,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 4000.0,
    ProjectileSplashDamage = 0.0,
    ProjectileSplashDamageMaxRadius = 0.0,
    SpeedIndicatorFactor = 0.05,

    MomentumThreshold = {
        ["shield"] = {Reflect = 400, Penetrate = 9000} -- 这个也不是很清楚，我抄官方的
    },

    DamageMultiplier = {
        {SaveName = "bracing", Direct = 2, Splash = 2}, -- 对木板特攻 不会被Mat_type覆盖
        {SaveName = "armour", Direct = 0.3, Splash = 0.3}, -- 对钢板弱
        {SaveName = "door", Direct = 0.3, Splash = 0.3}, -- 对钢板弱   
        {SaveName = "BA_armor", Direct = 0, Splash = 0},
        {SaveName = "BA_door", Direct = 0, Splash = 0}
    },
    TrailEffect = path .. "/effects/Junko_trail.lua",

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil, Scale = 2}},

    Effects = {
        Impact = {["default"] = path .. "/effects/Junko_hit.lua"},
        Deflect = {}
    }
})

-- 银镜 伊织（Iori）

Iori1 = {
    Effect = path .. "/effects/Iori_fire.lua",
    Projectile = {Count = 1, Type = "BA_Iori2", Speed = 8000, StdDev = 0.025},
    Offset = 0,
    Terminate = false
}

table.insert(Projectiles, {
    SaveName = "BA_Iori", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {
            t3600 = Iori1,
            t6000 = Iori1,
            t8400 = Iori1,
            t8401 = {Terminate = true}

        },
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Iori2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 120.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 10, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 0.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 0.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 11000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚

    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Iori_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["default"] = {
                Effect = path .. "/effects/Iori_hit.lua",
                Projectile = {
                    Count = 15,
                    Type = "BA_Iori3",
                    Speed = 8000,
                    StdDev = 0.05
                },
                Offset = -300,
                Terminate = true
            }

        },
        Deflect = -- 这个是被防御的效果
        {}
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Iori3", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 84.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 3000, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.2, -- 穿透速度衰减
    ProjectileSplashDamage = 40.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 40.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 11000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚

    Gravity = 0, -- 重力

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["default"] = path .. "/effects/Iori_hit.lua" -- 默认效果
        },
        Deflect = -- 这个是被防御的效果
        {}
    }

})

-- 氷室 濑名（Sena）
table.insert(Projectiles, {
    SaveName = "BA_Sena", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 0,
    Gravity = 0, -- 重力
    MaxAge = 1,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = nil},
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {}
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Sena2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = true, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 2, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 1, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = -1000.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    AntiAirDamage = 0, -- 治疗弹不能对射弹产生防空结算（否则负伤害会给护盾回血）
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 1.0, -- 穿透速度衰减
    ProjectileSplashDamage = -1000.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1000.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    -- Projectile = {Root = {Name = "Root", Angle = 0, Sprite = path .. "/weapons/media/DefaultGlow.png",Scale = 0.5,Colour = {200,50,50,255}}},
    Effects = {
        Impact = {
            -- ["Sena"] = {Effect = nil, Splash = false, Terminate = false},

            ["default"] = path .. "/effects/hit.lua" -- 默认效果
        },
        Deflect = {}
    }

})

-- 鬼方 佳代子（Kayoko）

KayokoDetonation = {
    Effect = path .. "/effects/Kayoko_fire.lua",
    Projectile = {Count = 1, Type = "BA_Kayoko2", StdDev = 0, Speed = 10000},
    Terminate = true
}
table.insert(Projectiles, {
    SaveName = "BA_Kayoko", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {t3600 = KayokoDetonation},
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Kayoko2",

    ProjectileType = "mortar",
    DrawBlurredProjectile = false,
    ProjectileMass = 20.0,
    ProjectileDrag = 0,
    ProjectileIncendiary = false,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 15,
    Impact = 200000,
    DisableShields = true,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 60.0,
    ProjectileSplashDamage = 15.0,
    ProjectileSplashDamageMaxRadius = 3250.0,
    SpeedIndicatorFactor = 0.05,

    TrailEffect = path .. "/effects/Kayoko_trail.lua",

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil, Scale = 2}},

    Effects = {
        Impact = {
            ["default"] = {
                Effect = path .. "/effects/Kayoko_hit.lua",
                Projectile = {
                    Count = 1,
                    Type = "BA_Kayoko3",
                    StdDev = 0,
                    Speed = 1
                },
                Offset = -100,
                Terminate = true
            }
        },
        Deflect = {}
    }
})

table.insert(Projectiles, {
    SaveName = "BA_Kayoko3",

    ProjectileType = "mortar",
    DrawBlurredProjectile = false,
    ProjectileMass = 100.0,
    ProjectileDrag = 100,
    ProjectileIncendiary = false,
    DeflectedByShields = false,
    ExplodeOnTouch = false,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 0.01,
    Impact = 0,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 0.0,
    ProjectileSplashDamage = 0.0,
    ProjectileSplashDamageMaxRadius = 0.0,
    SpeedIndicatorFactor = 0.05,
    MaxAge = 30,
    Gravity = 0,

    TrailEffect = path .. "/effects/Kayoko_smoke.lua",

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil, Scale = 2}},

    Effects = {
        Impact = {
            ["default"] = {Effect = nil, Splash = false, Terminate = false}
        },
        Deflect = {
            ["default"] = {Effect = nil, Splash = false, Terminate = false}
        }
    }
})

-- 丹花 伊吹（Ibuki）

Ibuki1 = {
    Effect = path .. "/effects/Ibuki_fire.lua",
    Projectile = {Count = 1, Type = "BA_Ibuki2", Speed = 8000, StdDev = 0.03},
    Offset = 0,
    Terminate = false
}

table.insert(Projectiles, {
    SaveName = "BA_Ibuki", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {
            t3600 = Ibuki1,
            t3700 = Ibuki1,
            t3800 = Ibuki1,
            t3900 = Ibuki1,
            t4000 = Ibuki1,
            t4100 = Ibuki1,
            t4200 = Ibuki1,
            t4300 = Ibuki1,
            t4400 = Ibuki1,
            t4500 = Ibuki1,
            t4600 = Ibuki1,
            t4700 = Ibuki1,
            t4800 = Ibuki1,
            t4900 = Ibuki1,
            t5000 = Ibuki1,
            t5100 = Ibuki1,
            t5200 = Ibuki1,
            t5300 = Ibuki1,
            t5400 = Ibuki1,
            t5500 = Ibuki1,
            t5600 = Ibuki1,
            t5700 = Ibuki1,
            t5800 = Ibuki1,
            t5900 = Ibuki1,
            t6000 = Ibuki1,
            t6100 = Ibuki1,
            t6200 = Ibuki1,
            t6300 = Ibuki1,
            t6400 = Ibuki1,
            t6500 = Ibuki1,
            t6501 = {Terminate = true}

        },
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Ibuki2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 2.8, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 70000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 125.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1600, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.24, -- 穿透速度衰减
    ProjectileSplashDamage = 8.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 10.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 1100, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚

    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Ibuki_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = path .. "/effects/Ibuki_hit.lua"},

        Deflect = -- 这个是被防御的效果
        {}
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Ibuki3", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 0.1, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 30.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 10000, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 1, -- 穿透速度衰减
    ProjectileSplashDamage = 0.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 0.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    IgnitesBackgroundMaterials = false,
    IgnitesBackgroundMaterialsPassing = false,
    IgnitesBackgroundMaterialsPassingSource = false,
    ProjectileIncendiary = true,
    IncendiaryRadius = 100,
    AlwaysIncendiary = false,

    Gravity = 0, -- 重力

    -- TrailEffect = path .. "/effects/Ibuki_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            -- ["default"] = {
            --     Effect = path .. "/effects/impact_uranium.lua",
            --     Projectile = {Count = 1, Type = "uraniumProjectile_BA"}
            -- }
            ["default"] = path .. "/effects/impact_uranium.lua"

        },
        Deflect = -- 这个是被防御的效果
        {}
    }

})

-- 枣 伊吕波（Iroha）

table.insert(Projectiles, {
    SaveName = "BA_Iroha", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 100.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力
    MaxAge = 1,

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Iroha2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 2, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 100.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 120.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 10, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 300.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 200.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 11000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 125,

    -- Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Iroha_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = path .. "/effects/Iroha_hit.lua"},

        Deflect = -- 这个是被防御的效果
        {}
    }

})

-- 增强炮弹
table.insert(Projectiles, {
    SaveName = "BA_Iroha3", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 100.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 120.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 10, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 150.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 400.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 55000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 75,

    Gravity = 0, -- 重力

    -- TrailEffect = path .. "/effects/Iroha_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = path .. "/effects/Iroha2_hit.lua"},

        Deflect = -- 这个是被防御的效果
        {}
    }

})

-- 浅黄 睦月（礼服）（Mutsuki）
table.insert(Projectiles, {
    SaveName = "BA_Mutsuki",

    ProjectileType = "mortar",
    ProjectileSpriteMipMap = true,
    DrawBlurredProjectile = false,
    ProjectileMass = 1,
    ProjectileDrag = 0,
    Impact = 400000,
    DestroyShields = true,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 3.0,
    ProjectileShootDownRadius = 100,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 1000, -- large enough to destroy an undamaged cannon
    ProjectileSplashDamage = 300.0, -- low splash damage
    ProjectileSplashDamageMaxRadius = 300.0,
    ProjectileSplashMaxForce = 100000, -- moderate shockwave
    SpeedIndicatorFactor = 0.75,
    IgnitesBackgroundMaterials = true,
    IgnitesBackgroundMaterialsPassing = true,
    IgnitesBackgroundMaterialsPassingSource = false,
    ProjectileIncendiary = true,
    IncendiaryRadius = 350,
    AlwaysIncendiary = true,
    WeaponDamageBonus = 100.0,
    AntiAirHitpoints = 230,

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Sprite = path .. "/weapons/media/Mutsuki.png",
            Scale = 1
        }
    },

    TrailEffect = path .. "/effects/Mutsuki_trail.lua",

    Effects = {
        Impact = {["default"] = path .. "/effects/Mutsuki_hit.lua"},
        Deflect = {}
    }
})

table.insert(Projectiles, {
    SaveName = "BA_Mutsuki2",

    ProjectileType = "mortar",
    ProjectileSpriteMipMap = true,
    DrawBlurredProjectile = false,
    ProjectileMass = 1,
    ProjectileDrag = 0,
    Impact = 1,
    DestroyShields = true,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = false,
    ProjectileThickness = 3.0,
    ProjectileShootDownRadius = 1,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 1, -- large enough to destroy an undamaged cannon
    ProjectileSplashDamage = 1.0, -- low splash damage
    ProjectileSplashDamageMaxRadius = 1.0,
    ProjectileSplashMaxForce = 1, -- moderate shockwave
    SpeedIndicatorFactor = 0.75,
    WeaponDamageBonus = 100.0,
    AntiAirHitpoints = 320,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0,
    MaxAge = 10,
    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Sprite = path .. "/weapons/media/Mutsuki.png",
            Scale = 0.5
        }
    },

    -- TrailEffect = path .. "/effects/Mutsuki_trail.lua",

    Effects = {
        Impact = {
            ["default"] = {Effect = nil, Splash = false, Terminate = false}
        },
        Deflect = {}
    }
})

table.insert(Projectiles, {
    SaveName = "BA_Mutsuki3",

    ProjectileType = "mortar",
    ProjectileSpriteMipMap = true,
    DrawBlurredProjectile = true,
    ProjectileMass = 1,
    ProjectileDrag = 0,
    Impact = 10,
    DestroyShields = true,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 3.0,
    ProjectileShootDownRadius = 1,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 35, -- large enough to destroy an undamaged cannon
    ProjectileSplashDamage = 10.0, -- low splash damage
    ProjectileSplashDamageMaxRadius = 10.0,
    ProjectileSplashMaxForce = 10, -- moderate shockwave
    SpeedIndicatorFactor = 0.75,
    IgnitesBackgroundMaterials = false,
    IgnitesBackgroundMaterialsPassing = false,
    IgnitesBackgroundMaterialsPassingSource = false,
    ProjectileIncendiary = true,
    IncendiaryRadius = 50,
    AlwaysIncendiary = false,
    WeaponDamageBonus = 100.0,
    AntiAirHitpoints = 10,
    CollidesWithProjectiles = false,

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Sprite = path .. "/weapons/media/DefaultGlow.png",
            Scale = 0.5
        }
    },

    TrailEffect = path .. "/effects/Mutsuki2_trail.lua",

    Effects = {
        Impact = {["default"] = path .. "/effects/Mutsuki_hit2.lua"},
        Deflect = {}
    }
})

local BA_Mutsuki3_PROJ = FindProjectile("BA_Mutsuki3")

local BA_MP1 = DeepCopy(BA_Mutsuki3_PROJ)
BA_MP1.SaveName = BA_Mutsuki3_PROJ.SaveName .. "R"
BA_MP1.Projectile = {
    Root = {
        Name = "Root",
        Angle = 0,
        Sprite = path .. "/weapons/media/DefaultGlow.png",
        Scale = 0.5,
        Colour = {200, 50, 50, 255}
    }
}
BA_MP1.TrailEffect = path .. "/effects/Mutsuki2R_trail.lua"
table.insert(Projectiles, BA_MP1)

local BA_MP2 = DeepCopy(BA_Mutsuki3_PROJ)
BA_MP2.SaveName = BA_Mutsuki3_PROJ.SaveName .. "Y"
BA_MP2.Projectile = {
    Root = {
        Name = "Root",
        Angle = 0,
        Sprite = path .. "/weapons/media/DefaultGlow.png",
        Scale = 0.5,
        Colour = {200, 200, 50, 255}
    }
}
BA_MP2.TrailEffect = path .. "/effects/Mutsuki2Y_trail.lua"
table.insert(Projectiles, BA_MP2)

local BA_MP3 = DeepCopy(BA_Mutsuki3_PROJ)
BA_MP3.SaveName = BA_Mutsuki3_PROJ.SaveName .. "B"
BA_MP3.Projectile = {
    Root = {
        Name = "Root",
        Angle = 0,
        Sprite = path .. "/weapons/media/DefaultGlow.png",
        Scale = 0.5,
        Colour = {50, 50, 200, 255}
    }
}
BA_MP3.TrailEffect = path .. "/effects/Mutsuki2B_trail.lua"
table.insert(Projectiles, BA_MP3)

local BA_MP4 = DeepCopy(BA_Mutsuki3_PROJ)
BA_MP4.SaveName = BA_Mutsuki3_PROJ.SaveName .. "G"
BA_MP4.Projectile = {
    Root = {
        Name = "Root",
        Angle = 0,
        Sprite = path .. "/weapons/media/DefaultGlow.png",
        Scale = 0.5,
        Colour = {50, 200, 50, 255}
    }
}
BA_MP4.TrailEffect = path .. "/effects/Mutsuki2G_trail.lua"
table.insert(Projectiles, BA_MP4)

-- 空崎 日奈（礼服）（Hina）
table.insert(Projectiles, {
    SaveName = "BA_Hina", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 0,
    Gravity = 0, -- 重力
    MaxAge = 1,

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = nil},
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {}
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Hina2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = true, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 2000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -40, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 2300.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 100, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 1.0, -- 穿透速度衰减
    ProjectileSplashDamage = 500.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 190.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚

    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Hina_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = {
        Impact = {
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},

            ["default"] = path .. "/effects/Hina_hit.lua" -- 默认效果
        },
        Deflect = {}
    }

})

-- ---------- 5.4 阿拜多斯（Abydos） ----------

-- 黒見 芹香（Serika）
table.insert(Projectiles, {
    SaveName = "BA_Serika", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 0,
    Gravity = 0, -- 重力
    MaxAge = 1,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = nil},
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {}
    }

})

-- 芹香 伤害
table.insert(Projectiles, {
    SaveName = "BA_Serika2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = true, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 2000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -40, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 1,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 50.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 1.0, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 100.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    DeviceDamageBonus = 100.0,
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚

    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Serika_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = {
        Impact = {
            ["default"] = path .. "/effects/Serika_hit.lua" -- 默认效果
        },
        Deflect = {}
    }

})

-- 奥空 绫音（Ayane）
Ayane1 = {
    Effect = nill,
    Projectile = {Count = 1, Type = "BA_Ayane2", Speed = 1, StdDev = 1},
    Offset = -300,
    Terminate = true
}
Ayane2 = {
    Effect = nill,
    Projectile = {Count = 1, Type = "BA_Ayane3", Speed = 1, StdDev = 1},
    Offset = -300,
    Terminate = false
}

table.insert(Projectiles, {
    SaveName = "BA_Ayane", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    -- ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 1,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0, -- 穿透速度衰减
    ProjectileSplashDamage = 0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚

    Gravity = 0, -- 重力
    Projectile = {
        Root = {
            Name = "Root",
            Angle = 180,
            Sprite = path .. "/weapons/media/bjwrj",
            Scale = 3
        }
    },

    -- TrailEffect = path .. "/effects/Hina_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = {
        Impact = {
            ["default"] = Ayane1 -- 默认效果
        },
        Deflect = {}
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Ayane2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    -- ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 1,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    AntiAirDamage = 0, -- 治疗弹不能对射弹产生防空结算
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 1.0, -- 穿透速度衰减
    ProjectileSplashDamage = -1000.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1000.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    MaxAge = 5,
    -- Gravity = 0, -- 重力
    Projectile = {
        Root = {
            Name = "Root",
            Angle = 180,
            Sprite = path .. "/weapons/media/bj",
            Scale = 3
        }
    },

    -- TrailEffect = path .. "/effects/Hina_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = {
        Impact = {
            ["default"] = path .. "/effects/Sena_aura.lua" -- 默认效果
        },
        Age = {t5 = Ayane2},
        Deflect = {}
    }

})

-- 无人机 撤退
table.insert(Projectiles, {
    SaveName = "BA_Ayane3", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    -- ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 1,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 1.0, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚

    Gravity = -2000, -- 重力
    MaxAge = 20,
    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Sprite = path .. "/weapons/media/bjwrj",
            Scale = 3
        }
    },

    -- TrailEffect = path .. "/effects/Hina_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = {
        Impact = {
            ["default"] = nil -- 默认效果
        },
        Deflect = {}
    }

})

-- 砂狼 白子（Shiroko）

Shiroko1 = {
    Effect = "mods/weapon_pack/effects/rocket_launch.lua",
    Projectile = {Count = 2, Type = "BA_Shiroko2", Speed = 8250, StdDev = 0.02},
    Offset = 0,
    Terminate = false
}

table.insert(Projectiles, {
    SaveName = "BA_Shiroko", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -0.5, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 120.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 600, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 10.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 10.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 1100, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 60.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    -- TrailEffect = path .. "/effects/Shiroko_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {
        Root = {
            Name = "Root",
            Angle = -90,
            Sprite = path .. "/weapons/media/wrj",
            Scale = 3
        }
    },

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = "mods/weapon_pack/effects/rocket_structure_hit.lua"},
        Age = {
            t800 = Shiroko1,
            t1200 = Shiroko1,
            t1800 = Shiroko1,
            t2200 = Shiroko1,
            t2800 = Shiroko1,
            t3200 = Shiroko1,
            t3800 = Shiroko1,
            t4200 = Shiroko1,
            t4400 = {
                Effect = nil,
                Projectile = {
                    Count = 1,
                    Type = "BA_Shiroko3",
                    Speed = 1,
                    StdDev = 0
                },
                Offset = 0,
                Terminate = true
            }
        },
        Deflect = -- 这个是被防御的效果
        {}
    }

})

-- 白子 无人机导弹
table.insert(Projectiles, {
    SaveName = "BA_Shiroko2",

    ProjectileType = "mortar",
    DrawBlurredProjectile = false,
    ProjectileMass = 5.0,
    ProjectileDrag = 0,
    DisableShields = true,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 150,
    Impact = 100000,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 70.0,
    ProjectileSplashDamage = 75.0,
    ProjectileSplashDamageMaxRadius = 225.0,
    ProjectileSplashMaxForce = 75000,
    SpeedIndicatorFactor = 0.05,
    IgnitesBackgroundMaterials = true,
    IgnitesBackgroundMaterialsPassing = true,
    IgnitesBackgroundMaterialsPassingSource = false,
    EMPSensitivity = 0,
    Gravity = 0,
    AntiAirDamage = 60,
    AntiAirHitpoints = 30,

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Sprite = path .. "/weapons/media/CHROCKET",
            Pivot = {0, 0.35},
            Scale = 6
        }
    },

    TrailEffect = "mods/weapon_pack/effects/rocket_trail.lua",

    Effects = {
        Impact = {
            ["default"] = "mods/weapon_pack/effects/rocket_structure_hit.lua"
        },
        Deflect = {}
    }
})

-- 白子 无人机 撤退
table.insert(Projectiles, {
    SaveName = "BA_Shiroko3", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 120.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 600, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 10.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 10.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 1100, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 60.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    MaxAge = 20,
    Gravity = -2000, -- 重力

    -- TrailEffect = path .. "/effects/Shiroko_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Sprite = path .. "/weapons/media/wrj",
            Scale = 3
        }
    },

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = "mods/weapon_pack/effects/rocket_structure_hit.lua"},
        Deflect = -- 这个是被防御的效果
        {}
    }

})

-- 小鸟游 星野（Hoshino）
-- ============================================================================
-- 小鸟游 星野（三态子弹集中区：原装 Hoshino / 泳装 HoshinoS / 临战 HoshinoA）
-- ============================================================================
-- 小鸟游 星野

Hoshino1 = {
    Effect = path .. "/effects/Hoshino_fire.lua",
    Projectile = {Count = 15, Type = "BA_Hoshino2", Speed = 8000, StdDev = 0.02},
    Offset = 0,
    Terminate = false
}
Hoshino2 = {
    Effect = path .. "/effects/Hoshino_fire.lua",
    Projectile = {Count = 30, Type = "BA_Hoshino3", Speed = 8000, StdDev = 0.02},
    Offset = 0,
    Terminate = false
}

-- 星野（原装） 独立 Age 表：三态各自拆开，便于单独调整时间轴
HoshinoAge = {
    t1000 = {
        Effect = nil,
        Projectile = {
            Count = 1,
            Type = "BA_Hoshino3R",
            StdDev = 0,
            Speed = 0
        },
        Terminate = false
    },
    t3600 = Hoshino1,
    t4200 = Hoshino1,
    t4800 = Hoshino1,
    t5200 = Hoshino1,
    t5700 = Hoshino1,
    t6700 = Hoshino2,
    t6701 = {Terminate = true}
}

table.insert(Projectiles, {
    SaveName = "BA_Hoshino", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = HoshinoAge,
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Hoshino2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 60.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 500, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 10.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 100.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 11000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    EMPRadius = 150,
    EMPOffset = 50,
    EMPDuration = 1,
    EMPSensitivity = 0,
    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Hoshino_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["default"] = "effects/mortar_air_burst.lua" -- 默认效果
        },
        Deflect = -- 这个是被防御的效果
        {}
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Hoshino3", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 80.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1250, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 10.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 100.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 11000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    EMPRadius = 150,
    EMPOffset = 50,
    EMPDuration = 2.5,
    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Hoshino_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["default"] = "effects/mortar_air_burst.lua" -- 默认效果
        },
        Deflect = -- 这个是被防御的效果
        {}
    }

})
-- BA_Yuuka_PROJ 已在优香2定义处作为全局取得（栗子/玛丽/星野共用）
local BA_hsoR = DeepCopy(BA_Yuuka_PROJ)
BA_hsoR.SaveName = "BA_Hoshino3R"
BA_hsoR.MaxAge = 15
BA_hsoR.ProjectileShootDownRadius = 400
BA_hsoR.AntiAirHitpoints = 8500 -- 独立于优香盾（DeepCopy 不跟随模板改数值）
BA_hsoR.Projectile = {
    Root = {
        Name = "Root",
        Angle = 0,
        Pivot = {0, 0, -1000},
        Sprite = path .. "/weapons/media/hd.png",
        Scale = 2, -- 0.0043333
        Colour = {255, 204, 255, 255}
    }
}
table.insert(Projectiles, BA_hsoR)

-- 黒見 芹香（泳装）（SerikaS）
-- 芹香（泳装） 怒之波涛：Suzumi 式力度可调抛物线射弹，t1 分裂50个水弹（StdDev=0.1，不设 Speed）
table.insert(Projectiles, {
    SaveName = "BA_SerikaS",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/media/ab",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 1,
    ProjectileDrag = 0,
    Impact = 400000,
    DestroyShields = true,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 3.0,
    ProjectileShootDownRadius = 100,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 1.0,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    ProjectileSplashMaxForce = 90000,
    SpeedIndicatorFactor = 0.75,
    WeaponDamageBonus = 100.0,
    TrailEffect = path .. "/effects/stream1_trail.lua",

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = path .. "/weapons/media/ab"}},

    Effects = {
        Impact = {["default"] = path .. "/effects/stream1_EX.lua"},
        Deflect = {["default"] = path .. "/effects/stream1_EX.lua"},
        Age = {
            t1 = {
                Effect = nil,
                Projectile = {Count = 50, Type = "BA_SerikaS_Water", StdDev = 0.03},
                Offset = 0,
                Terminate = true
            }
        }
    }
})

-- 芹香（泳装） 水弹子射弹（复用 stream1 击中/尾迹特效）
table.insert(Projectiles, {
    SaveName = "BA_SerikaS_Water",
    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 1000,
    ProjectileDrag = 0,
    Impact = 150000,
    DestroyShields = true,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 8.0,
    ProjectileShootDownRadius = 30,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 65,
    ProjectileSplashDamage = 20.0,
    ProjectileSplashDamageMaxRadius = 100,
    ProjectileSplashMaxForce = 50000,
    SpeedIndicatorFactor = 0.25,

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Sprite = path .. "/weapons/media/ab",
        }
    },
    TrailEffect = path .. "/effects/stream1_trail.lua",

    Effects = {
        Impact = {["default"] = path .. "/effects/stream1_EX.lua"},
        Deflect = {["default"] = path .. "/effects/stream1_EX.lua"},
    }
})

-- 小鸟游 星野（泳装）（HoshinoS）
-- 星野（泳装） 蓝色护盾：照抄优香 BA_Yuuka2 的静止防空射弹（hd.png 球罩 + 蓝色）
table.insert(Projectiles, {
    SaveName = "BA_HoshinoS_Shield",

    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 1000,
    ProjectileDrag = 0,
    Impact = 200000,
    DestroyShields = false,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 400.0,
    ProjectileShootDownRadius = 400,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 1.0,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    SpeedIndicatorFactor = 0.25,
    Gravity = 0,
    AntiAirHitpoints = 600,
    AntiAirDamage = 1000000000,
    MaxAge = 37,
    CollidesWithBeams = false,
    CollidesWithStructure = false,

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Pivot = {0, 0, 1000},
            Sprite = path .. "/weapons/media/hd.png",
            Scale = 1.8,
            Colour = {17, 147, 237, 255}
        }
    },

    Effects = {
        Impact = {
            ["DFL"] = {Effect = nil, Splash = false, Terminate = false},
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_Miyu3"] = {Effect = nil, Splash = false, Terminate = false},
            ["default"] = {Effect = nil, Terminate = false}
        },
        Deflect = {}
    }
})

-- 星野（泳装） 母弹 t1000 释放蓝色护盾（Terminate=false 不打断后续散射）
HoshinoSShieldDetonation = {
    Effect = nil,
    Projectile = {Count = 2, Type = "BA_HoshinoS_Shield", Speed = 0, StdDev = 0},
    Terminate = false
}

-- 星野（泳装） 水上支援：母弹悬浮投放器，t3600 起分波次散射（每发延时分裂5水弹）
HoshinoSSalvo = {
    Effect = path .. "/effects/Hoshino_fire.lua",
    Projectile = {Count = 2, Type = "BA_HoshinoS_Shell", Speed = 8000, StdDev = 0.025},
    Offset = 0,
    Terminate = false
}

-- 星野（泳装） 独立 Age 表
HoshinoSAge = {
    t1000 = HoshinoSShieldDetonation,
    t3600 = HoshinoSSalvo,
    t4200 = HoshinoSSalvo,
    t4800 = HoshinoSSalvo,
    t5400 = HoshinoSSalvo,
    t5700 = HoshinoSSalvo,
    t5701 = {Terminate = true}
}
-- 星野（泳装） 射出弹的独立 Age 表（t200 分裂 5 水弹）
HoshinoSShellAge = {
    t200 = {
        Effect = nil,
        Projectile = {Count = 4, Type = "BA_HoshinoS_Water", StdDev = 0.018},
        Offset = 0,
        Terminate = true
    }
}
table.insert(Projectiles, {
    SaveName = "BA_HoshinoS",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/NULL.png",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 20000,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 100000,
    ProjectileDamage = 5.0,
    PenetrationDamage = 1,
    PenetrationSpeedMultiplier = 0.5,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    ProjectileSplashMaxForce = 2500,
    SpeedIndicatorFactor = 0.05,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0,
    TrailEffect = nil,
    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},
    Effects = {
        Impact = {["default"] = "effects/impact_heavy.lua"},
        Deflect = {["armour"] = "effects/armor_ricochet.lua"},
        Age = HoshinoSAge,
        Penetrate = {
            ["armour"] = {Effect = "effects/bullet_armor_hit.lua", Terminate = false}
        }
    }
})

-- 星野（泳装） 射出的弹：t200 分裂5个水弹（StdDev=0.02）
table.insert(Projectiles, {
    SaveName = "BA_HoshinoS_Shell",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/NULL.png",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 20,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = false,
    CollidesWithStructure = false,
    ProjectileThickness = 8.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 10000,
    ProjectileDamage = 250,
    ProjectileSplashDamage = 125,
    ProjectileSplashDamageMaxRadius = 200,
    ProjectileSplashMaxForce = 50000,
    Gravity = 0,
    TrailEffect = path .. "/effects/stream1_trail.lua",
    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = path .. "/weapons/media/ab"}},
    Effects = {
        Impact = {["default"] = path .. "/effects/stream1_EX.lua"},
        Deflect = {["default"] = path .. "/effects/stream1_EX.lua"},
        Age = HoshinoSShellAge
    }
})

-- 星野（泳装） 水弹子射弹（复用 stream1 击中/尾迹特效）
table.insert(Projectiles, {
    SaveName = "BA_HoshinoS_Water",
    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 1000,
    ProjectileDrag = 0,
    Impact = 200000,
    DestroyShields = true,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 8.0,
    ProjectileShootDownRadius = 30,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 250,
    ProjectileSplashDamage = 100.0,
    ProjectileSplashDamageMaxRadius = 125.0,
    ProjectileSplashMaxForce = 125000,
    SpeedIndicatorFactor = 0.25,

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Sprite = path .. "/weapons/media/ab",
        }
    },
    TrailEffect = path .. "/effects/stream1_trail.lua",

    Effects = {
        Impact = {["default"] = path .. "/effects/stream1_EX.lua"},
        Deflect = {["default"] = path .. "/effects/stream1_EX.lua"},
    }
})

-- 小鸟游 星野（临战）（HoshinoA）
-- ============================================================================
-- 星野（临战） HoshinoA —— 压制攻击（神秘属性）
-- EX 流程：母弹悬浮 → t1000 大护盾 → t1200 前方散射 3 小护盾 →
--          t3600/t4200/t4800/t5400 四次向前射击 → t7000/t7200 霰弹枪大散射
-- ============================================================================

-- 大护盾：照抄优香 BA_Yuuka2（蓝色改神秘紫），radius 600 / HP 8500 / Scale 2.6
table.insert(Projectiles, {
    SaveName = "BA_HoshinoA_BigShield",
    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 1000,
    ProjectileDrag = 0,
    Impact = 200000,
    DestroyShields = false,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 600.0,
    ProjectileShootDownRadius = 600,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 1.0,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    SpeedIndicatorFactor = 0.25,
    Gravity = 0,
    AntiAirHitpoints = 8500,
    AntiAirDamage = 1000000000,
    MaxAge = 37,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Pivot = {0, 0, 1000},
            Sprite = path .. "/weapons/media/hd.png",
            Scale = 2.6,
            Colour = {180, 120, 255, 255}
        }
    },
    Effects = {
        Impact = {
            ["DFL"] = {Effect = nil, Splash = false, Terminate = false},
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_Miyu3"] = {Effect = nil, Splash = false, Terminate = false},
            ["default"] = {Effect = nil, Terminate = false}
        },
        Deflect = {}
    }
})

-- 小护盾：缩小版（radius 180 / HP 300 / Scale 0.7），向前散射
-- 星野（临战） 小护盾独立 Age 表（t200 分裂加速版）
HoshinoASmallShieldAge = {
    t200 = {
        Effect = nil,
        Projectile = {Count = 1, Type = "BA_HoshinoA_SmallShield_Accel", Speed = 1, StdDev = 0},
        Offset = 0,
        Terminate = true
    }
}
table.insert(Projectiles, {
    SaveName = "BA_HoshinoA_SmallShield",
    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 1000,
    ProjectileDrag = 0,
    Impact = 200000,
    DestroyShields = false,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 180.0,
    ProjectileShootDownRadius = 180,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 1.0,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    SpeedIndicatorFactor = 0.25,
    Gravity = 0,
    AntiAirHitpoints = 300,
    AntiAirDamage = 1000000000,
    MaxAge = 15,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Pivot = {0, 0, 1000},
            Sprite = path .. "/weapons/media/hd.png",
            Scale = 0.7,
            Colour = {180, 120, 255, 255}
        }
    },
    Effects = {
        Impact = {
            ["DFL"] = {Effect = nil, Splash = false, Terminate = false},
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_Miyu3"] = {Effect = nil, Splash = false, Terminate = false},
            ["default"] = {Effect = nil, Terminate = false}
        },
        Deflect = {},
        Age = HoshinoASmallShieldAge
    }
})

-- 加速小护盾：阻力100，由小护盾 t200 分裂生成（Speed=1）
table.insert(Projectiles, {
    SaveName = "BA_HoshinoA_SmallShield_Accel",
    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 1000,
    ProjectileDrag = 100,
    Impact = 200000,
    DestroyShields = false,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 180.0,
    ProjectileShootDownRadius = 180,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 1.0,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    SpeedIndicatorFactor = 0.25,
    Gravity = 0,
    AntiAirHitpoints = 300,
    AntiAirDamage = 1000000000,
    MaxAge = 15,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Pivot = {0, 0, 1000},
            Sprite = path .. "/weapons/media/hd.png",
            Scale = 0.7,
            Colour = {180, 120, 255, 255}
        }
    },
    Effects = {
        Impact = {
            ["DFL"] = {Effect = nil, Splash = false, Terminate = false},
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},
            ["BA_Miyu3"] = {Effect = nil, Splash = false, Terminate = false},
            ["default"] = {Effect = nil, Terminate = false}
        },
        Deflect = {}
    }
})

-- 四次向前射击的射弹：命中产生溅射
table.insert(Projectiles, {
    SaveName = "BA_HoshinoA_Shell",
    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 20,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = false,
    ProjectileThickness = 8.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 10000,
    ProjectileDamage = 120,
    PenetrationDamage = 6000,
    PenetrationSpeedMultiplier = 0.45,
    ProjectileSplashDamage = 48,
    ProjectileSplashDamageMaxRadius = 120,
    ProjectileSplashMaxForce = 60000,
    Gravity = 0,
    TrailEffect = path .. "/effects/Hoshino_trail.lua",
    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},
    Effects = {
        Impact = {["default"] = "effects/mortar_air_burst.lua"},
        Deflect = {}
    }
})

-- 霰弹枪大散射射弹：密集小弹
table.insert(Projectiles, {
    SaveName = "BA_HoshinoA_BuckShot",
    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 10,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = false,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 5000,
    ProjectileDamage = 60,
    PenetrationDamage = 6000,
    PenetrationSpeedMultiplier = 0.5,
    ProjectileSplashDamage = 60,
    ProjectileSplashDamageMaxRadius = 200,
    ProjectileSplashMaxForce = 30000,
    Gravity = 0,
    TrailEffect = path .. "/effects/Hoshino_trail.lua",
    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},
    Effects = {
        Impact = {["default"] = "effects/mortar_air_burst.lua"},
        Deflect = {}
    }
})

-- 母弹悬浮部署器：各阶段 salvo 表
HoshinoABigShield = {
    Effect = nil,
    Projectile = {Count = 1, Type = "BA_HoshinoA_BigShield", Speed = 0, StdDev = 0},
    Terminate = false
}
HoshinoASmallShield = {
    Effect = nil,
    Projectile = {Count = 3, Type = "BA_HoshinoA_SmallShield", Speed = 6000, StdDev = 0.2},
    Terminate = false
}
HoshinoAFire = {
    Effect = path .. "/effects/Hoshino_fire.lua",
    Projectile = {Count = 20, Type = "BA_HoshinoA_Shell", Speed = 10000, StdDev = 0.04},
    Terminate = false
}
HoshinoABuckShot = {
    Effect = path .. "/effects/Hoshino_fire.lua",
    Projectile = {Count = 40, Type = "BA_HoshinoA_BuckShot", Speed = 10000, StdDev = 0.07},
    Terminate = false
}
-- 星野（临战） 独立 Age 表：大护盾 → 3 小护盾 → 四次射击 → 两次霰弹散射
HoshinoAAge = {
    t1000 = HoshinoABigShield,
    t1200 = HoshinoASmallShield,
    t3600 = HoshinoAFire,
    t4200 = HoshinoAFire,
    t4800 = HoshinoAFire,
    t5400 = HoshinoAFire,
    t7000 = HoshinoABuckShot,
    t7200 = HoshinoABuckShot,
    t7201 = {Terminate = true}
}
table.insert(Projectiles, {
    SaveName = "BA_HoshinoA",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/NULL.png",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 20000,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 100000,
    ProjectileDamage = 5.0,
    PenetrationDamage = 1,
    PenetrationSpeedMultiplier = 0.5,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    ProjectileSplashMaxForce = 2500,
    SpeedIndicatorFactor = 0.05,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0,
    TrailEffect = nil,
    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},
    Effects = {
        Impact = {["default"] = "effects/impact_heavy.lua"},
        Deflect = {["armour"] = "effects/armor_ricochet.lua"},
        Age = HoshinoAAge,
        Penetrate = {
            ["armour"] = {Effect = "effects/bullet_armor_hit.lua", Terminate = false}
        }
    }
})

-- 十六夜 野宫（Nonomi）
-- 十六夜 野宫：加特林扫射载体（50 发由 scripts/BA_Characters.lua 按 ±10° 正弦逐发生成）
NonomiAge = {
    t7600 = {Terminate = true}
}

table.insert(Projectiles, {
    SaveName = "BA_Nonomi",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/NULL.png",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 20000,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 100000,
    ProjectileDamage = 5.0,
    PenetrationDamage = 1,
    PenetrationSpeedMultiplier = 0.5,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    ProjectileSplashMaxForce = 2500,
    SpeedIndicatorFactor = 0.05,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0,
    TrailEffect = nil,
    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},
    Effects = {
        Impact = {["default"] = "effects/impact_heavy.lua"},
        Deflect = {["armour"] = "effects/armor_ricochet.lua"},
        Age = NonomiAge,
        Penetrate = {
            ["armour"] = {Effect = "effects/bullet_armor_hit.lua", Terminate = false}
        }
    }
})

table.insert(Projectiles, {
    SaveName = "BA_Nonomi_Shell",
    ProjectileType = "mortar",
    ProjectileSprite = "weapons/media/bullet",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = true,
    ProjectileMass = 16,
    ProjectileDrag = 0,
    Impact = 20000,
    DisableShields = false,
    DeflectedByShields = true,
    PassesThroughMaterials = false,
    ExplodeOnTouch = false,
    ProjectileThickness = 5.0,
    ProjectileShootDownRadius = 60,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 240.0,
    ProjectileSplashDamage = 50.0,
    ProjectileSplashDamageMaxRadius = 75.0,
    ProjectileSplashMaxForce = 10000,
    AntiAirHitpoints = 40,
    SpeedIndicatorFactor = 0.25,
    ProjectileIncendiary = true,
    IncendiaryRadius = 125,
    IncendiaryRadiusHeated = 75,
    TrailEffect = "mods/weapon_pack/effects/20mmcannon_trail.lua",
    Effects = {
        Impact = {
            ["default"] = "effects/impact_medium.lua",
        },
        Deflect = {
            ["armour"] = "effects/armor_ricochet.lua",
            ["door"] = "effects/armor_ricochet.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua",
        },
    },
    DamageMultiplier = {
        { SaveName = "sandbags", Direct = 0.6, Splash = 0.6 },
    },
})

-- ---------- 5.5 SRT ----------

-- 月雪 宫子（Miyako）
MiyakoDetonation = {
    Effect = path .. "/effects/Miyako_fire.lua",
    Projectile = {Count = 1, Type = "BA_Miyako2", StdDev = 0, Speed = 2000},
    Terminate = true
}
table.insert(Projectiles, {
    SaveName = "BA_Miyako", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {t3600 = MiyakoDetonation},
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Miyako2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 120.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 200.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 500.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 55000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 60.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 75,
    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Miyako_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Sprite = path .. "/weapons/media/sgwrj",
            Scale = 1.5
        }
    },

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["default"] = {
                Effect = path .. "/effects/Suzumi_hit.lua",
                Projectile = {
                    Count = 10,
                    Type = "BA_Miyako3",
                    Speed = 3000,
                    StdDev = -360
                },
                Offset = -200,
                Terminate = true
            }

        },

        Deflect = -- 这个是被防御的效果
        {}
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Miyako3",

    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/media/Suzumi_bullet.tga",
    ProjectileSpriteMipMap = true,
    DrawBlurredProjectile = false,
    ProjectileMass = 1,
    ProjectileDrag = 0,
    Impact = 400000,
    DestroyShields = true,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 3.0,
    ProjectileShootDownRadius = 100,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 50, -- large enough to destroy an undamaged cannon
    ProjectileSplashDamage = 50.0, -- low splash damage
    ProjectileSplashDamageMaxRadius = 300.0,
    ProjectileSplashMaxForce = 90000, -- moderate shockwave
    SpeedIndicatorFactor = 0.75,
    -- Gravity = 600,
    WeaponDamageBonus = 100.0,
    AntiAirHitpoints = 10,
    EMPRadius = 1200,
    EMPOffset = 0,
    EMPDuration = 1,

    DamageMultiplier = {
        {SaveName = "BA_bracing", Direct = 5, Splash = 1.5},
        {SaveName = "BA_smokewooddoor", Direct = 5, Splash = 1.5}

    },

    TrailEffect = path .. "/effects/Suzumi_trail.lua",

    Effects = {
        Impact = {["default"] = path .. "/effects/Suzumi_hit.lua"},
        Deflect = {
            ["armour"] = "effects/armor_ricochet.lua",
            ["door"] = "effects/armor_ricochet.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua"
        }
    }
})

-- 空井 咲（Saki）

SakiDetonation = {
    Effect = path .. "/effects/Saki_fire.lua",
    Projectile = {Count = 1, Type = "BA_Saki2", StdDev = 0, Speed = 10000},
    Terminate = true
}
table.insert(Projectiles, {
    SaveName = "BA_Saki", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {t3600 = SakiDetonation},
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Saki2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/media/Azusa_bullet.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚

    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Saki_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = path .. "/effects/Saki_hit.lua"},
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        }
    }

})

-- 支援射弹
table.insert(Projectiles, {
    SaveName = "BA_Saki3",

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = true, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 50, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 35.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 100.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 50.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 10.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 50000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    IgnitesBackgroundMaterials = true,
    IgnitesBackgroundMaterialsPassing = true,
    IgnitesBackgroundMaterialsPassingSource = false,
    ProjectileIncendiary = true,
    IncendiaryRadius = 50,
    AlwaysIncendiary = true,
    Gravity = 0,

    TrailEffect = path .. "/effects/Saki2_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = path .. "/effects/Saki2_hit.lua"},
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        }
    }

})

-- 霞泽 美游（Miyu）
MiyuDetonation = {
    Effect = path .. "/effects/Saki_fire.lua",
    Projectile = {Count = 1, Type = "BA_Miyu2", StdDev = 0, Speed = 10000},
    Terminate = true
}
table.insert(Projectiles, {
    SaveName = "BA_Miyu", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"
    AntiAirDamage = 0, -- 不消耗护盾/防空的耐久（否则一发就能打掉玛丽的盾）

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {t3600 = MiyuDetonation},
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Miyu2",

    ProjectileType = "bullet",
    ProjectileSprite = "weapons/media/bullet",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = true,
    ProjectileMass = 0.2,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 2.0,
    ProjectileShootDownRadius = 0,
    ProjectileShootDownRadiusBeamWidth = 0,
    CollisionLookaheadDist = 0,
    Impact = 10000,
    ProjectileDamage = 1.0,
    AntiAirDamage = 0,
    WeaponDamageBonus = 1.0,
    SpeedIndicatorFactor = 5.0,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    Gravity = 0,

    Effects = {
        Impact = {
            ["DFL"] = {Effect = nil, Splash = false, Terminate = false},
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},
            ["default"] = {
                Effect = nil,
                Projectile = {Count = 1, Type = "BA_Miyu3", Speed = 1},
                Offset = -120,
                Terminate = true
            }
        },
        Deflect = {}
        -- Age =
        -- {
        -- 	t200 = { Effect = nil, Projectile = { Count = 1, Type = "BA_Miyu3", Speed = 1}, Terminate = true, },
        -- },
    }
})

table.insert(Projectiles, {
    SaveName = "BA_Miyu3",

    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 0.2,
    ProjectileDrag = 0,
    Impact = 0,
    DestroyShields = false,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 300.0,
    ProjectileShootDownRadius = 300,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 1.0,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    SpeedIndicatorFactor = 0.25,
    Gravity = 0,
    AntiAirHitpoints = 1,
    AntiAirDamage = 0,
    MaxAge = 120,

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Pivot = {0, 0, 1000},
            Sprite = path .. "/weapons/media/WEAK.png",
            Scale = 13
        }
    },

    Effects = {
        Impact = {
            ["DFL"] = {Effect = nil, Splash = false, Terminate = false},
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},

            ["default"] = nil

        },
        Deflect = {}
    }
})

-- 吉野 妮可（Niko）
Niko1Detonation = {
    Effect = path .. "/effects/Saki_fire.lua",
    Projectile = {Count = 1, Type = "BA_Niko2", StdDev = 0, Speed = 8000},
    Terminate = false
}
Niko2Detonation = {
    Effect = path .. "/effects/Hoshino_fire.lua",
    Projectile = {Count = 30, Type = "BA_Niko3", Speed = 8000, StdDev = 0.03},
    Offset = 0,
    Terminate = true
}

table.insert(Projectiles, {
    SaveName = "BA_Niko", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {t3600 = Niko1Detonation, t4300 = Niko2Detonation},
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

-- 妮可烟雾弹
table.insert(Projectiles, {
    SaveName = "BA_Niko2",

    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/media/Suzumi_bullet.tga",
    ProjectileSpriteMipMap = true,
    DrawBlurredProjectile = false,
    ProjectileMass = 1,
    ProjectileDrag = 0,
    Impact = 400000,
    DestroyShields = true,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 3.0,
    ProjectileShootDownRadius = 100,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 75, -- large enough to destroy an undamaged cannon
    ProjectileSplashDamage = 50.0, -- low splash damage
    ProjectileSplashDamageMaxRadius = 300.0,
    ProjectileSplashMaxForce = 90000, -- moderate shockwave
    SpeedIndicatorFactor = 0.75,
    AntiAirHitpoints = 10,
    Gravity = 0,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,

    TrailEffect = path .. "/effects/Suzumi_trail.lua",

    Effects = {
        Impact = {
            ["default"] = {
                Effect = "mods/BlueArchive/effects/SmokeBomb",
                Projectile = {Count = 1, Type = "BA_Niko2S", Speed = 1},
                Terminate = true
            }
        },
        Deflect = {
            ["armour"] = "effects/armor_ricochet.lua",
            ["door"] = "effects/armor_ricochet.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua"
        }
    }
})
table.insert(Projectiles, {
    SaveName = "BA_Niko2S",

    ProjectileType = "mortar",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 1000,
    ProjectileDrag = 0,
    Impact = 200000,
    DestroyShields = false,
    DeflectedByShields = false,
    PassesThroughMaterials = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 1.0,
    ProjectileShootDownRadius = 1,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 1.0,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    SpeedIndicatorFactor = 0.25,
    Gravity = 0,
    AntiAirHitpoints = 8500,
    AntiAirDamage = 1000000000,
    MaxAge = 25,
    CollidesWithStructure = false,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    TrailEffect = path .. "/effects/SMOKE.lua",

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Pivot = {0, 0, 1000},
            Sprite = nil,
            Scale = 2.6
        }
    },

    Effects = {
        Impact = {
            ["default"] = {Effect = nil, Splash = false, Terminate = false}

        },
        Deflect = {}
    }
})

table.insert(Projectiles, {
    SaveName = "BA_Niko3", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 8.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 150.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 10.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 120.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 11000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    IgnitesBackgroundMaterials = true,
    IgnitesBackgroundMaterialsPassing = true,
    IgnitesBackgroundMaterialsPassingSource = false,
    ProjectileIncendiary = true,
    IncendiaryRadius = 100,
    AlwaysIncendiary = true,

    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Hoshino_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {
            ["default"] = "effects/mortar_air_burst.lua" -- 默认效果
        },
        Deflect = -- 这个是被防御的效果
        {}
    }

})

-- 高仓 胡桃（Kurumi）

Kurumi1 = {
    Effect = path .. "/effects/Kurumi_fire.lua",
    Projectile = {Count = 1, Type = "BA_Kurumi2", Speed = 8000, StdDev = 0.02},
    Offset = 0,
    Terminate = false
}

Kurumi2 = {
    Effect = nil,
    Projectile = {Count = 1, Type = "BA_Kurumi3", Speed = 20000, StdDev = 0},
    Offset = 0,
    Terminate = false
}
table.insert(Projectiles, {
    SaveName = "BA_Kurumi", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {
            t1000 = {
                Effect = nil,
                Projectile = {
                    Count = 1,
                    Type = "BA_Kurumi3R",
                    StdDev = 0,
                    Speed = 0
                },
                Terminate = false
            },
            t3600 = Kurumi1,
            t3700 = Kurumi1,
            t3800 = Kurumi1,
            t3900 = Kurumi1,
            t4000 = Kurumi1,
            t4100 = Kurumi1,
            t4200 = Kurumi1,
            t4300 = Kurumi1,
            t4400 = Kurumi1,
            t4500 = Kurumi1,
            t4600 = Kurumi1,
            t4700 = Kurumi1,
            t4800 = Kurumi1,
            t4900 = Kurumi1,
            t5000 = Kurumi1,
            t5100 = Kurumi1,
            t5200 = Kurumi1,
            t5300 = Kurumi1,
            t5400 = Kurumi1,
            t5500 = Kurumi1,
            t5600 = Kurumi1,
            t5700 = Kurumi1,
            t5800 = Kurumi1,
            t5900 = Kurumi1,
            t6000 = Kurumi1,
            t6001 = Kurumi2,
            t6002 = {Terminate = true}
        },
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Kurumi2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 10000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 150.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1000, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 1, -- 穿透速度衰减
    ProjectileSplashDamage = 10.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 10.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 1100, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 60.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚

    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Kurumi_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = path .. "/effects/Ibuki_hit.lua"},

        Deflect = -- 这个是被防御的效果
        {}
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Kurumi3", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 0.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 0.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    IgnitesBackgroundMaterials = true,
    IgnitesBackgroundMaterialsPassing = true,
    IgnitesBackgroundMaterialsPassingSource = false,
    MaxAge = 5,
    AntiAirDamage = 1000000000,
    Gravity = 0, -- 重力
    EMPRadius = 3000,
    EMPOffset = 0,
    EMPDuration = 5,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    TrailEffect = path .. "/effects/Kurumi2_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = path .. "/effects/Kurumi2_hit.lua"},

        Deflect = -- 这个是被防御的效果
        {}
    }

})

local BA_KRMR = DeepCopy(BA_Yuuka_PROJ)
BA_KRMR.SaveName = "BA_Kurumi3R"
BA_KRMR.MaxAge = 12
BA_KRMR.ProjectileShootDownRadius = 700
BA_KRMR.AntiAirHitpoints = 425 -- 独立于优香盾（DeepCopy 不跟随模板改数值）
BA_KRMR.Projectile = {
    Root = {
        Name = "Root",
        Angle = 0,
        Pivot = {0, 0, 1000},
        Sprite = path .. "/weapons/media/hd.png",
        Scale = 3.03331, -- 0.0043333
        Colour = {255, 255, 51, 255}
    }
}

table.insert(Projectiles, BA_KRMR)

-- 天神山 音葵（Otogi）

BA_Otogi1 = {
    Effect = path .. "/effects/Otogi_fire.lua",
    Projectile = {Count = 1, Type = "BA_Otogi2", Speed = 8000, StdDev = 0},
    Offset = 0,
    Terminate = false
}
BA_Otogi2 = {
    Effect = nil,
    Projectile = {Count = 1, Type = "BA_Otogi3", Speed = 8000, StdDev = 0},
    Offset = 0,
    Terminate = false
}

table.insert(Projectiles, {
    SaveName = "BA_Otogi", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 3000.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {t3600 = BA_Otogi1, t3650 = BA_Otogi2, t3651 = {Terminate = true}},
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Otogi2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 9000000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 0.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 220.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 500.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 450000, -- 子弹溅射的冲击力，需要与子弹溅射范围配合
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    IgnitesBackgroundMaterials = true,
    IgnitesBackgroundMaterialsPassing = true,
    IgnitesBackgroundMaterialsPassingSource = false,
    ProjectileIncendiary = true,
    IncendiaryRadius = 450,
    AlwaysIncendiary = true,
    MaxAge = 5,
    AntiAirDamage = 1000000000,
    Gravity = 0, -- 重力

    DamageMultiplier = {{SaveName = "structure", Direct = 3, Splash = 3}},

    TrailEffect = path .. "/effects/Otogi_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = path .. "/effects/Ibuki_hit.lua"},

        Deflect = -- 这个是被防御的效果
        {}
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Otogi3", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 100, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -20, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 4000.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationSpeedMultiplier = 1, -- 穿透速度衰减
    ProjectileSplashDamage = 0.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 0.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0, -- 这个也不是很清楚
    AntiAirDamage = 1000000000,
    MaxAge = 5,

    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Otogi_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    -- ProjectileIncendiary = true,

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = path .. "/effects/Ibuki_hit.lua"},

        Deflect = -- 这个是被防御的效果
        {}
    }

})

-- ---------- 5.6 海兰德（Highlander） ----------

-- 橘 光（Hikari）
table.insert(Projectiles, {
    SaveName = "BA_Hikari", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 1, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,
    Gravity = 0, -- 重力
    MaxAge = 25,
    -- TrailEffect = path .. "/effects/Alice_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = {Effect = nil, Splash = false, Terminate = false}},
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {}
    }

})

-- 橘 望（Nozomi）
BA_Nozomi1 = {
    Effect = "mods/BlueArchive/effects/Fire",
    Projectile = {Count = 1, Type = "BA_Nozomi2", Speed = 8000, StdDev = 0},
    Offset = 0,
    Terminate = false
}
table.insert(Projectiles, {
    SaveName = "BA_Nozomi", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {t3600 = BA_Nozomi1, t3601 = {Terminate = true}},
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_Nozomi2", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -5, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 1,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 1, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 60.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    Gravity = 0, -- 重力

    TrailEffect = path .. "/effects/Nozomi_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = path .. "/effects/Nozomi_hit.lua"},

        Deflect = -- 这个是被防御的效果
        {}
    }

})

local TL_D = 500
local TL_SD = 200
local TL_SDR = 500
local TL_I = 10000000
local TL_MF = 100

local TL_D2 = 300
local TL_SD2 = 100
local TL_SDR2 = 500
local TL_I2 = 10000000
local TL_MF2 = 100

-- LEFT

BA_NozomiTL1L = {
    Effect = nil,
    Projectile = {Count = 1, Type = "BA_NozomiTL1L", Speed = 8000, StdDev = 0},
    Offset = 0,
    Terminate = false
}
BA_NozomiTL2L = {
    Effect = nil,
    Projectile = {Count = 1, Type = "BA_NozomiTL2L", Speed = 4000, StdDev = 0},
    Offset = 0,
    Terminate = false
}
BA_NozomiTL3L = {
    Effect = nil,
    Projectile = {Count = 1, Type = "BA_NozomiTL3L", Speed = 4000, StdDev = 0},
    Offset = 0,
    Terminate = false
}
table.insert(Projectiles, {
    SaveName = "BA_NozomiTLL", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {
            t10 = BA_NozomiTL1L,
            t1000 = BA_NozomiTL2L,
            t1040 = BA_NozomiTL3L,
            t1080 = BA_NozomiTL3L,
            t1081 = {Terminate = true}
        },
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_NozomiTL1L", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -5, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 1,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 1, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 60.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    Gravity = 0, -- 重力
    CollidesWithProjectiles = false,
    TrailEffect = path .. "/effects/NozomiL_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = nil},

        Deflect = -- 这个是被防御的效果
        {}
    }

})

table.insert(Projectiles, {
    SaveName = "BA_NozomiTL2L", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -5, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = TL_I,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = TL_D, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = TL_SD, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = TL_SDR, -- 子弹溅射范围
    ProjectileSplashMaxForce = TL_MF, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 60.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Sprite = path .. "/weapons/media/TL.dds",
            Scale = 15
        }
    },

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = path .. "/effects/Hinata2_hit.lua"},

        Deflect = -- 这个是被防御的效果
        {}
    }

})

table.insert(Projectiles, {
    SaveName = "BA_NozomiTL3L", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -5, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = TL_I2,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = TL_D2, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = TL_SD2, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = TL_SDR2, -- 子弹溅射范围
    ProjectileSplashMaxForce = TL_MF2, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 60.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 0,
            Sprite = path .. "/weapons/media/T2L.dds",
            Scale = 15
        }
    },

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = path .. "/effects/Hinata2_hit.lua"},

        Deflect = -- 这个是被防御的效果
        {}
    }

})

-- RIGHT

BA_NozomiTL1R = {
    Effect = nil,
    Projectile = {Count = 1, Type = "BA_NozomiTL1R", Speed = 8000, StdDev = 0},
    Offset = 0,
    Terminate = false
}
BA_NozomiTL2R = {
    Effect = nil,
    Projectile = {Count = 1, Type = "BA_NozomiTL2R", Speed = 4000, StdDev = 0},
    Offset = 0,
    Terminate = false
}
BA_NozomiTL3R = {
    Effect = nil,
    Projectile = {Count = 1, Type = "BA_NozomiTL3R", Speed = 4000, StdDev = 0},
    Offset = 0,
    Terminate = false
}
table.insert(Projectiles, {
    SaveName = "BA_NozomiTLR", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/NULL.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20000, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = false, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 2500, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    CollidesWithProjectiles = false,
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {

            ["device"] = "effects/impact_heavy.lua", -- device这个是碰到装置的子弹效果，这些文件可以看官方怎么写照抄或者自己写一个子弹效果的文件
            ["foundations"] = "effects/impact_heavy_ground.lua", -- foundations这个应该是碰到地面的效果
            ["rocks01"] = "effects/impact_heavy_ground.lua", -- rocks01这个好像是碰到另一种不同地面的效果，地面有好多种，做过地图的都知道
            ["bracing"] = "effects/impact_heavy.lua", -- bracing这个是碰到原版木板的效果
            ["armour"] = "effects/impact_heavy.lua", -- 这个是碰到原版铁板的效果
            ["door"] = "effects/impact_heavy.lua", -- 这个是碰到门的效果
            ["default"] = "effects/impact_heavy.lua", -- 这个是碰到其他板子的效果，一般来说其他模组做的板子都属于这类
            ["shield"] = "" -- 这个碰到盾的效果

        },
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {
            ["armour"] = "effects/armor_ricochet.lua", -- 这个是被木板防御的效果
            ["door"] = "effects/armor_ricochet.lua", -- 这个是被门防御的效果
            ["shield"] = "effects/energy_shield_ricochet.lua" -- 这个是被盾防御的效果
        },
        Age = {
            t10 = BA_NozomiTL1R,
            t1000 = BA_NozomiTL2R,
            t1040 = BA_NozomiTL3R,
            t1080 = BA_NozomiTL3R,
            t1081 = {Terminate = true}
        },
        Penetrate = -- 这个是穿甲的效果
        {
            ["bracing"] = "effects/bullet_bracing_hit.lua", -- 这个是穿过木板的效果
            ["armour"] = "effects/bullet_armor_hit.lua", -- 这个是穿过铁板的效果
            ["door"] = "effects/bullet_armor_hit.lua", -- 这个是穿过门的效果
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            } -- 这个是穿过盾的效果
        }
    }

})

table.insert(Projectiles, {
    SaveName = "BA_NozomiTL1R", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -5, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 1,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 1.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1.0, -- 子弹溅射范围
    ProjectileSplashMaxForce = 1, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 60.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    Gravity = 0, -- 重力
    CollidesWithProjectiles = false,
    TrailEffect = path .. "/effects/NozomiR_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Projectile = {Root = {Name = "Root", Angle = 0, Sprite = nil}},

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = nil},

        Deflect = -- 这个是被防御的效果
        {}
    }

})

table.insert(Projectiles, {
    SaveName = "BA_NozomiTL2R", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -5, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = TL_I,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = TL_D, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = TL_SD, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = TL_SDR, -- 子弹溅射范围
    ProjectileSplashMaxForce = TL_MF, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 60.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 180,
            Sprite = path .. "/weapons/media/TLR.dds",
            Scale = 15
        }
    },

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = path .. "/effects/Hinata2_hit.lua"},

        Deflect = -- 这个是被防御的效果
        {}
    }

})

table.insert(Projectiles, {
    SaveName = "BA_NozomiTL3R", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 20, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = -5, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = TL_I2,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = TL_D2, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 1, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = TL_SD2, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = TL_SDR2, -- 子弹溅射范围
    ProjectileSplashMaxForce = TL_MF2, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 60.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    Gravity = 0, -- 重力

    TrailEffect = nil, -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图

    Projectile = {
        Root = {
            Name = "Root",
            Angle = 180,
            Sprite = path .. "/weapons/media/T2L.dds",
            Scale = 15
        }
    },

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = path .. "/effects/Hinata2_hit.lua"},

        Deflect = -- 这个是被防御的效果
        {}
    }

})

-- ---------- 5.7 阿里乌斯（Arius） ----------

-- 秤 亚津子（Atsuko）

table.insert(Projectiles, {
    SaveName = "BA_Atsuko", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "mortar", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = nil, -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果，你去试一下就知道了
    ProjectileMass = 6, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = true, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 10.0, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    Impact = 0,
    BeamTileRate = 0.02, -- 不清楚
    BeamScrollRate = 0.0, -- 不清楚
    ProjectileDamage = 1.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 0, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    ProjectileSplashDamage = 1, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 1, -- 子弹溅射范围
    ProjectileSplashMaxForce = 0, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚
    AntiAirHitpoints = 1000000000,
    Gravity = 0, -- 重力
    MaxAge = 60,
    -- TrailEffect = path .. "/effects/Alice_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,

    Effects = -- 效果，这个很重要
    {
        Impact = -- 这个是碰撞的效果，每个效果都对应一个效果文件或另一个子弹
        {["default"] = {Effect = nil, Splash = false, Terminate = false}},
        Deflect = -- 这个是被防御的效果(errorsa:实际上是被摊开)
        {}
    }

})

-- 樋永 日和（Hiyori）
-- 樋永 日和：普通狙击弹（单发直射，可穿板但不会爆）
table.insert(Projectiles, {
    SaveName = "BA_Hiyori",
    ProjectileType = "mortar",
    ProjectileSprite = "weapons/media/bullet",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = true,
    ProjectileMass = 0.6,
    ProjectileDrag = 0,
    DeflectedByShields = true,
    DeflectedByTerrain = false,
    ExplodeOnTouch = false,
    PassesThroughMaterials = false,
    ProjectileThickness = 3.0,
    ProjectileShootDownRadius = 15,
    Impact = 30000,
    ImpactMomentumLimit = 2000,
    ProjectileDamage = 120,
    PenetrationDamage = 0,
    WeaponDamageBonus = 360,
    DeviceDamageBonus = 180,
    SpeedIndicatorFactor = 0.05,
    TrailEffect = path .. "/effects/Hiyori_trail.lua",
    Effects = {
        ImpactDevice = {["sandbags"] = "effects/bullet_sandbag_hit.lua"},
        Impact = {
            ["device"] = "effects/impact_light.lua",
            ["foundations"] = "effects/ground_hit.lua",
            ["rocks01"] = "effects/ground_hit.lua",
            ["bracing"] = "effects/bullet_bracing_hit.lua",
            ["backbracing"] = "effects/bullet_bracing_hit.lua",
            ["armour"] = "effects/bullet_armor_hit.lua",
            ["door"] = "effects/bullet_armor_hit.lua",
            ["shield"] = "effects/impact_light.lua",
            ["default"] = "effects/impact_light.lua"
        },
        Deflect = {
            ["bracing"] = "effects/bullet_bracing_hit.lua",
            ["backbracing"] = "effects/bullet_bracing_hit.lua",
            ["armour"] = "effects/bullet_armor_ricochet.lua",
            ["door"] = "effects/bullet_armor_ricochet.lua",
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                RicochetFade = {BiteThreshold = 0.6, MinDuration = 0.4, MaxDuration = 1.2}
            }
        }
    }
})

-- 樋永 日和（泳装）（HiyoriS）
-- 樋永 日和（泳装）：穿甲狙击弹（可穿多层钢板，不被护盾弹开）
table.insert(Projectiles, {
    SaveName = "BA_HiyoriS",
    ProjectileType = "mortar",
    ProjectileSprite = "weapons/media/bullet",
    ProjectileSpriteMipMap = true,
    DrawBlurredProjectile = true,
    ProjectileMass = 6.6,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    DeflectedByTerrain = false,
    ExplodeOnTouch = false,
    PassesThroughMaterials = false,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 15,
    Impact = 30000,
    ProjectileDamage = 90,
    PenetrationDamage = 6000,
    PenetrationSpeedMultiplier = 0.526,
    WeaponDamageBonus = 400,
    DeviceDamageBonus = 200,
    SpeedIndicatorFactor = 0.05,
    TrailEffect = path .. "/effects/HiyoriS_trail.lua",
    MomentumThreshold = {
        ["shield"] = {Reflect = 2000, Penetrate = 10000}
    },
    Effects = {
        ImpactDevice = {["sandbags"] = "effects/bullet_sandbag_hit.lua"},
        Impact = {
            ["device"] = "effects/impact_light.lua",
            ["foundations"] = "effects/ground_hit.lua",
            ["rocks01"] = "effects/ground_hit.lua",
            ["bracing"] = "effects/bullet_bracing_hit.lua",
            ["backbracing"] = "effects/bullet_bracing_hit.lua",
            ["armour"] = "effects/bullet_armor_hit.lua",
            ["door"] = "effects/bullet_armor_hit.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua",
            ["default"] = "effects/impact_light.lua"
        },
        Deflect = {
            ["bracing"] = "effects/bullet_bracing_hit.lua",
            ["backbracing"] = "effects/bullet_bracing_hit.lua",
            ["armour"] = "effects/bullet_armor_ricochet.lua",
            ["door"] = "effects/bullet_armor_ricochet.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua"
        },
        Penetrate = {
            ["bracing"] = "effects/bullet_bracing_hit.lua",
            ["armour"] = "effects/bullet_armor_hit.lua",
            ["door"] = "effects/bullet_armor_hit.lua",
            ["shield"] = {Effect = "effects/energy_shield_ricochet.lua", Terminate = false}
        }
    }
})

-- 戒野 美咲（Misaki）：flak 式直射母弹，撞击或蓄力定时（MinAgeTrigger~MaxAgeTrigger）在爆点空爆分裂 7 枚火箭弹自然下坠
MisakiDetonation = {
    Effect = "mods/weapon_pack/effects/flak_explode.lua",
    Projectile = {Count = 7, Type = "BA_Misaki_Rocket", Speed = 2600, StdDev = 0.22, AngleOffset = 0.06},
    Offset = 100,
    Terminate = true
}
table.insert(Projectiles, {
    SaveName = "BA_Misaki",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/NULL.png",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    CanBeShotDown = true,
    CollidesWithBeams = true,
    ProjectileMass = 1.2,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 20,
    Impact = 50000,
    ProjectileDamage = 5.0,
    ProjectileSplashDamage = 0,
    ProjectileSplashDamageMaxRadius = 1,
    PenetrationDamage = 0,
    SpeedIndicatorFactor = 0.05,
    AntiAirHitpoints = 80,
    AntiAirDamage = 0,
    Gravity = 0,
    MaxAge = 8,
    TrailEffect = path .. "/effects/Misaki_carrier_trail.lua",
    Effects = {
        Impact = {
            ["device"] = MisakiDetonation,
            ["foundations"] = MisakiDetonation,
            ["rocks01"] = MisakiDetonation,
            ["ground"] = MisakiDetonation,
            ["bracing"] = MisakiDetonation,
            ["backbracing"] = MisakiDetonation,
            ["armour"] = MisakiDetonation,
            ["door"] = MisakiDetonation,
            ["shield"] = MisakiDetonation,
            ["antiair"] = {Effect = "effects/beam_antiair.lua", Splash = false, Terminate = true},
            ["default"] = MisakiDetonation,
            ["laser"] = {Effect = "effects/beam_antiair.lua", Splash = false, Terminate = true}
        },
        Deflect = {},
        Age = {
            t200 = MisakiDetonation
        }
    },
    DamageMultiplier = {
        {SaveName = "laser", AntiAir = 1},
        {SaveName = "DFL", AntiAir = 1}
    }
})

table.insert(Projectiles, {
    SaveName = "BA_Misaki_Rocket",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/NULL.png",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 4,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 5.0,
    ProjectileShootDownRadius = 10,
    Impact = 20000,
    ProjectileDamage = 150,
    ProjectileSplashDamage = 240,
    ProjectileSplashDamageMaxRadius = 220,
    ProjectileSplashMaxForce = 30000,
    PenetrationDamage = 0,
    WeaponDamageBonus = 0,
    DeviceDamageBonus = 0,
    SpeedIndicatorFactor = 0.05,
    AntiAirHitpoints = 40,
    AntiAirDamage = 0,
    Gravity = 450,
    MaxAge = 6,
    TrailEffect = path .. "/effects/Misaki_rocket_trail.lua",
    Effects = {
        Impact = {
            ["foundations"] = path .. "/effects/Misaki_hit.lua",
            ["rocks01"] = path .. "/effects/Misaki_hit.lua",
            ["ground"] = path .. "/effects/Misaki_hit.lua",
            ["antiair"] = path .. "/effects/Misaki_hit.lua",
            ["shield"] = path .. "/effects/Misaki_hit.lua",
            ["default"] = path .. "/effects/Misaki_hit.lua"
        },
        Deflect = {},
        Age = {}
    }
})

-- 锭前 纱织（Saori）：隐形载体 Age 驱动 1+3+1（t3600 大威力弹 → t4600/t4800/t5000 三发 → t6000 大威力弹 → t6001 销毁载体）
SaoriHeavySalvo = {
    Effect = path .. "/effects/Saori_heavy_fire.lua",
    Projectile = {Count = 1, Type = "BA_Saori_Heavy", Speed = 11000, StdDev = 0},
    Offset = 100,
    Terminate = false
}
SaoriBurstSalvo = {
    Effect = path .. "/effects/Saori_shot_fire.lua",
    Projectile = {Count = 1, Type = "BA_Saori_Shot", Speed = 10000, StdDev = 0.01},
    Offset = 100,
    Terminate = false
}
SaoriCarrierAge = {
    t3600 = SaoriHeavySalvo,
    t4600 = SaoriBurstSalvo,
    t4800 = SaoriBurstSalvo,
    t5000 = SaoriBurstSalvo,
    t6000 = SaoriHeavySalvo,
    t6001 = {Terminate = true}
}
table.insert(Projectiles, {
    SaveName = "BA_Saori",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/NULL.png",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 20,
    ProjectileDrag = 0,
    ExplodeOnTouch = false,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 10,
    AntiAirHitpoints = 1000000000,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    CollidesWithBackgroundMaterials = false,
    Gravity = 0,
    TrailEffect = nil,
    Effects = {
        Impact = {["default"] = {Effect = nil, Splash = false, Terminate = false}},
        Age = SaoriCarrierAge,
        Deflect = {}
    }
})

table.insert(Projectiles, {
    SaveName = "BA_Saori_Heavy",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/NULL.png",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    CanBeShotDown = true,
    CollidesWithBeams = true,
    ProjectileMass = 8,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 6.0,
    ProjectileShootDownRadius = 14,
    Impact = 80000,
    ProjectileDamage = 1500,
    ProjectileSplashDamage = 200,
    ProjectileSplashDamageMaxRadius = 300,
    ProjectileSplashMaxForce = 80000,
    PenetrationDamage = 0,
    WeaponDamageBonus = 0,
    DeviceDamageBonus = 0,
    SpeedIndicatorFactor = 0.05,
    AntiAirHitpoints = 20,
    AntiAirDamage = 0,
    Gravity = 0,
    MaxAge = 8,
    TrailEffect = path .. "/effects/Saori_trail.lua",
    Effects = {
        Impact = {
            ["foundations"] = path .. "/effects/Saori_heavy_hit.lua",
            ["rocks01"] = path .. "/effects/Saori_heavy_hit.lua",
            ["ground"] = path .. "/effects/Saori_heavy_hit.lua",
            ["antiair"] = "effects/beam_antiair.lua",
            ["laser"] = {Effect = "effects/beam_antiair.lua", Terminate = true},
            ["shield"] = "effects/energy_absorb.lua",
            ["default"] = path .. "/effects/Saori_heavy_hit.lua"
        },
        Deflect = {}
    },
    DamageMultiplier = {
        {SaveName = "laser", AntiAir = 1},
        {SaveName = "DFL", AntiAir = 1}
    }
})

table.insert(Projectiles, {
    SaveName = "BA_Saori_Shot",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/NULL.png",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    CanBeShotDown = true,
    CollidesWithBeams = true,
    ProjectileMass = 1.5,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 3.0,
    ProjectileShootDownRadius = 10,
    Impact = 20000,
    ProjectileDamage = 800,
    ProjectileSplashDamage = 80,
    ProjectileSplashDamageMaxRadius = 160,
    ProjectileSplashMaxForce = 15000,
    PenetrationDamage = 0,
    WeaponDamageBonus = 0,
    DeviceDamageBonus = 0,
    SpeedIndicatorFactor = 0.05,
    AntiAirHitpoints = 20,
    AntiAirDamage = 0,
    Gravity = 0,
    MaxAge = 6,
    TrailEffect = path .. "/effects/Saori_trail.lua",
    Effects = {
        Impact = {
            ["foundations"] = path .. "/effects/Saori_shot_hit.lua",
            ["rocks01"] = path .. "/effects/Saori_shot_hit.lua",
            ["ground"] = path .. "/effects/Saori_shot_hit.lua",
            ["antiair"] = "effects/beam_antiair.lua",
            ["laser"] = {Effect = "effects/beam_antiair.lua", Terminate = true},
            ["shield"] = "effects/energy_absorb.lua",
            ["default"] = path .. "/effects/Saori_shot_hit.lua"
        },
        Deflect = {}
    },
    DamageMultiplier = {
        {SaveName = "laser", AntiAir = 1},
        {SaveName = "DFL", AntiAir = 1}
    }
})

-- ---------- 5.8 其他 ----------

-- 铀弹载体（uraniumProjectile_BA）
table.insert(Projectiles, {
    SaveName = "uraniumProjectile_BA",

    ProjectileType = "mortar",
    ProjectileSprite = "weapons/media/bullet",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = true,
    ProjectileMass = 10,
    ProjectileDrag = 0,
    Impact = 20000,
    DisableShields = false,
    IgnitesBackgroundMaterials = true,
    IgnitesBackgroundMaterialsPassing = true,
    IgnitesBackgroundMaterialsPassingSource = false,
    ProjectileIncendiary = true,
    DeflectedByShields = true,
    PassesThroughMaterials = false,
    ExplodeOnTouch = false,
    ProjectileThickness = 5.0,
    ProjectileShootDownRadius = 60,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 0.1,
    ProjectileSplashDamage = 0.1,
    ProjectileSplashDamageMaxRadius = 100.0,
    IncendiaryRadius = 1,
    IncendiaryRadiusHeated = 35,
    MaxAge = 1,
    Gravity = 0,

    TrailEffect = "effects/sniper_trail.lua",

    Effects = {
        Impact = {

            ["default"] = {
                Effect = nil,
                Projectile = {Count = 1, Type = "uraniumProjectile_BA"},
                Splash = false,
                Terminate = true,
                KeepLifespan = true,
                Offset = 60
            }
        }
    }
})

-- 防御激光（DFL）
table.insert(Projectiles, -- 必要的，照抄就行
{
    SaveName = "DFL", -- 子弹名字，对应于Electromagnetic_gun_Basic.lua里面的Projectile = "Electromagnetic_gun_Basic"

    ProjectileType = "beam", -- 子弹的分类，bullet是像机关枪那样的子弹，mortar是像狙击枪和迫击炮和加农炮那样的子弹，missile是像蜂巢飞弹那样的子弹，beam是像激光那样的子弹，
    ProjectileSprite = path .. "/weapons/DFL/bullet.png", -- 子弹的贴图，可以换成ProjectileSprite = XXX,就可以用动态贴图
    ProjectileSpriteMipMap = false, -- 不清楚
    DrawBlurredProjectile = false, -- 子弹模糊效果
    ProjectileMass = 1, -- 子弹质量，它与加速度控制子弹的瞬时速度
    ProjectileDrag = 0.1, -- 子弹受到的阻力，越大，就会越摇摆，像蜂巢核弹那样摇摆
    DeflectedByShields = true, -- 防护盾是否可以阻挡，一般小型子弹和激光会被盾阻挡
    ExplodeOnTouch = false, -- 接触爆炸，就是说像火箭弹那样碰到障碍物就直接触发爆炸销毁子弹，如果是false就像狙击子弹可以穿过板子（能不能穿过要看PenetrationDamage和语句）
    ProjectileThickness = 4.0, -- 不清楚
    ProjectileShootDownRadius = 16, -- 子弹碰撞箱大小，越大可能碰到别的子弹，会不会销毁子弹要看碰到别的子弹的攻击力与其生命值
    -- Impact = 100000,
    BeamTileRate = 0.02, -- 不清楚
    ProjectileDamage = 5.0, -- 子弹直接伤害，指子弹碰到板时板子受到的直接伤害
    PenetrationDamage = 10, -- 子弹穿甲数值，越大越能穿过越高层数的铁板，好像最高只能穿过7层钢板
    PenetrationSpeedMultiplier = 0.5, -- 穿透速度衰减
    ProjectileSplashDamage = 5.0, -- 子弹溅射伤害，需要与子弹溅射范围配合，就是子弹碰到板子后周围一定溅射范围内所有物体受到的伤害
    ProjectileSplashDamageMaxRadius = 20, -- 子弹溅射范围
    ProjectileSplashMaxForce = 100, -- 子弹溅射的冲击力，需要与子弹溅射范围配合，
    WeaponDamageBonus = 2.0, -- 这个也不是很清楚，应该是武器所受到的伤害
    SpeedIndicatorFactor = 0.05, -- 这个也不是很清楚              
    DeflectedByTerrain = false, ----被地板反弹
    BeamScrollRate = -10,

    BeamOcclusionDistance = 1200,

    Gravity = 0, -- 重力

    TrailEffect = "effects/sniper_trail.lua", -- 子弹的尾迹效果，找到这个文件，里面控制子弹的尾迹的贴图
    ProjectileIncendiary = false,
    AlwaysIncendiary = false,
    IgnitesBackgroundMaterials = false,
    IgnitesBackgroundMaterialsPassing = false,
    IgnitesBackgroundMaterialsPassingSource = false,

    MomentumThreshold = {
        ["shield"] = {Reflect = 400, Penetrate = 9000} -- 这个也不是很清楚，我抄官方的
    },

    Effects = {
        Impact = {
            ["foundations"] = "effects/beam_hit_ground.lua",
            ["rocks01"] = "effects/beam_hit_ground.lua",
            ["shield"] = "effects/energy_absorb.lua",
            ["antiair"] = "effects/beam_antiair.lua",
            ["default"] = "effects/beam_hit.lua"
        },
        Deflect = {
            ["armour"] = "effects/beam_hit.lua",
            ["door"] = "effects/beam_hit.lua",
            ["shield"] = "effects/beam_hit.lua"
        }
    },
    DamageMultiplier = -- 子弹对特定装置或武器或科技造成的伤害伤害
    {{SaveName = "weapon", Direct = 1.2, Splash = 1.2}}

})

-- ==================== 六、属性克制挂载（Mat_type 调用） ====================
Mat_type("BA_Mika", 3)
Mat_type("BA_Mika_s", 3)
Mat_type("BA_Mika_l", 3)
Mat_type("BA_Mika_l2", 3)

Mat_type("BA_Suzumi", 2)

Mat_type("BA_Hanako", 5)
Mat_type("BA_Hanako_1", 5)

Mat_type("BA_Nagisa", 2)
Mat_type("BA_Nagisa2", 2)
Mat_type("BA_Nagisa2a", 2)

Mat_type("BA_Azusa", 2)
Mat_type("BA_Azusa2", 2)
Mat_type("BA_Azusa3", 2)
Mat_type("BA_Azusa_a", 2)
Mat_type("BA_Azusa_b", 2)
Mat_type("BA_AzusaA", 2)
Mat_type("BA_AzusaA2", 2)
Mat_type("BA_AzusaA3", 2)
Mat_type("BA_AzusaA_a", 2)
Mat_type("BA_AzusaA_b", 2)

Mat_type("BA_Hinata", 4)
Mat_type("BA_Hinata2", 4)

Mat_type("BA_Hare", 2)
Mat_type("BA_HareA", 2)
Mat_type("BA_HareB", 2)
Mat_type("BA_HareC", 2)

Mat_type("BA_Momoi", 3)
Mat_type("BA_Momoi_s", 3)
Mat_type("BA_MomoiL_s", 3)

Mat_type("BA_Midori", 3)
Mat_type("BA_Midori_s", 3)
Mat_type("BA_MidoriT_s", 3)
Mat_type("BA_MidoriT_s2", 3)

Mat_type("BA_Karin", 3)
Mat_type("BA_Karin2", 3)
Mat_type("BA_Karin3", 3)

-- 爱丽丝御三家
Mat_type("BA_Alice", 4)
Mat_type("BA_Alice2", 4)
Mat_type("BA_AliceA", 4)
Mat_type("BA_AliceU", 1)
Mat_type("BA_AliceU2", 1)
Mat_type("BA_AliceU3", 1)

Mat_type("BA_Kayoko", 2)
Mat_type("BA_Kayoko2", 2)
Mat_type("BA_Kayoko3", 2)

Mat_type("BA_Junko", 3)
Mat_type("BA_Junko2", 3)

Mat_type("BA_Iori", 3)
Mat_type("BA_Iori2", 3)

Mat_type("BA_Mutsuki", 4)
Mat_type("BA_Mutsuki2", 4)
Mat_type("BA_Mutsuki3", 4)

Mat_type("BA_Hina", 2)
Mat_type("BA_Hina2", 2)

Mat_type("BA_Sena", 5)
Mat_type("BA_Sena2", 5)

Mat_type("BA_Iroha", 4)
Mat_type("BA_Iroha2", 4)
Mat_type("BA_Iroha3", 4)

Mat_type("BA_Ibuki", 4)
Mat_type("BA_Ibuki2", 4)
Mat_type("BA_Ibuki3", 4)

Mat_type("BA_Shiroko", 2)
Mat_type("BA_Shiroko2", 2)
Mat_type("BA_Shiroko3", 2)

Mat_type("BA_Hoshino", 3)
Mat_type("BA_Hoshino2", 3)
Mat_type("BA_Hoshino3", 3)
-- 星野（泳装） 爆炸属性
Mat_type("BA_HoshinoS", 2)
Mat_type("BA_HoshinoS_Shell", 2)
Mat_type("BA_HoshinoS_Water", 2)
-- 星野（临战） 神秘属性
Mat_type("BA_HoshinoA", 4)
Mat_type("BA_HoshinoA_Shell", 4)
Mat_type("BA_HoshinoA_BuckShot", 4)
-- 野宫 贯穿属性
Mat_type("BA_Nonomi", 3)
Mat_type("BA_Nonomi_Shell", 3)

Mat_type("BA_Serika", 2)
Mat_type("BA_Serika2", 2)
-- 芹香（泳装） 神秘属性
Mat_type("BA_SerikaS", 4)
Mat_type("BA_SerikaS_Water", 4)

-- 花冈柚子 贯穿属性：贯穿榴弹
Mat_type("BA_Yuzu", 3)

-- 柚子（女仆） 爆炸属性：高爆榴弹
Mat_type("BA_YuzuM", 2)

Mat_type("BA_Ayane", 3)
Mat_type("BA_Ayane2", 3)
Mat_type("BA_Ayane3", 3)

Mat_type("BA_Miyako", 3)
Mat_type("BA_Miyako2", 3)
Mat_type("BA_Miyako3", 3)

Mat_type("BA_Saki", 3)
Mat_type("BA_Saki2", 3)
Mat_type("BA_Saki3", 3)

Mat_type("BA_Miyu", 3)
Mat_type("BA_Miyu2", 3)
Mat_type("BA_Miyu3", 3)

Mat_type("BA_Niko", 2)
Mat_type("BA_Niko2", 2)
Mat_type("BA_Niko2S", 2)
Mat_type("BA_Niko3", 2)

Mat_type("BA_Kurumi", 2)
Mat_type("BA_Kurumi2", 2)

Mat_type("BA_Otogi", 2)
Mat_type("BA_Otogi2", 2)

Mat_type("BA_NozomiTL1L", 5)
Mat_type("BA_NozomiTL2L", 5)
Mat_type("BA_NozomiTL3L", 5)
Mat_type("BA_NozomiTL1R", 5)
Mat_type("BA_NozomiTL2R", 5)
Mat_type("BA_NozomiTL3R", 5)

Mat_type("BA_Maki3R", 3)
Mat_type("BA_Maki3G", 3)
Mat_type("BA_Maki3B", 3)
Mat_type("BA_Maki3Y", 3)
Mat_type("BA_Maki3P", 3)

Mat_type("BA_Koharu", 2)

Mat_type("BA_Reisa", 3)
Mat_type("BA_Reisa2", 3)

-- 以下实伤弹补挂 Mat_type：漏挂时对 BA 钢板/门的伤害倍率会回落到默认 1.0
-- 按各自角色的属性补齐：音葵/睦月=爆炸(2)、伊织/桃井/绿=贯穿(3)、日向/爱丽丝系=神秘(4)、女仆桃井/女仆绿=振动(5)
Mat_type("BA_Otogi3", 2)
Mat_type("BA_Iori3", 3)
Mat_type("BA_Hinata2a", 4)
Mat_type("BA_AliceM", 4)
Mat_type("BA_Momoi1M_s", 5)
Mat_type("BA_MidoriM_s", 5)
-- 爱丽丝（临战） 神秘属性：主炮与整条激光链
Mat_type("BA_AliceA_Shot", 4)
Mat_type("BA_AliceA_Laser", 4)
Mat_type("BA_AliceA_LaserImpact", 4)
Mat_type("BA_AliceA_LaserExp", 4)
Mat_type("BA_AliceA_LaserExp2", 4)
-- 睦月（礼服）四色变体（SaveName 是运行时拼出来的）
Mat_type("BA_Mutsuki3R", 4)
Mat_type("BA_Mutsuki3Y", 4)
Mat_type("BA_Mutsuki3B", 4)
Mat_type("BA_Mutsuki3G", 4)
-- 猫冢 响：爆炸属性(2)
Mat_type("BA_Hibiki_Shell", 2)
Mat_type("BA_Rei", 5)

-- 樋永 日和：普通狙击=爆炸(2)，泳装穿甲狙击=贯穿(3)
Mat_type("BA_Hiyori", 2)
Mat_type("BA_HiyoriS", 3)

-- 美咲 / 纱织：爆炸(2)（母弹为隐形载体不参与克制倍率，只挂实伤弹）
Mat_type("BA_Misaki", 2)
Mat_type("BA_Misaki_Rocket", 2)
Mat_type("BA_Saori_Heavy", 2)
Mat_type("BA_Saori_Shot", 2)

-- ==================== 七、护盾互不干扰与力场 ====================
BA_Shield("BA_Yuuka")
BA_Shield("BA_Yuuka2")
BA_Shield("BA_Mari")
BA_Shield("BA_MARIR2")
BA_Shield("BA_Kurumi2")
BA_Shield("BA_Kurumi3R")
BA_Shield("BA_Hoshino3R")
BA_Shield("BA_HoshinoS_Shield")
BA_Shield("BA_HoshinoA_BigShield")
BA_Shield("BA_HoshinoA_SmallShield")
BA_Shield("BA_HoshinoA_SmallShield_Accel")

-- 力场只给两把纯盾（优香 / 玛丽）：力场不分敌我，边打边守的护盾挂上会挡自家火力
-- 挡自家射弹是有意保留的（2026-12-08 用户定规：盾下还能攻击敌方太赖）
-- 除拦停射弹外，再吃掉落在罩内的溅射伤害（FIELD_BLOCK_SPLASH_DAMAGE）
-- 半径取各自判定半径的 0.9，让来袭弹先进入防空判定球扣盾血，再被力场拦停
for _, shieldSaveName in ipairs({"BA_Yuuka2", "BA_MARIR2"}) do
    local shieldProjectile = FindProjectile(shieldSaveName)
    if shieldProjectile and shieldProjectile.ProjectileShootDownRadius then
        shieldProjectile.FieldRadius =
            shieldProjectile.ProjectileShootDownRadius * 0.9
        shieldProjectile.FieldType = FIELD_BLOCK_ENEMY_PROJECTILES |
                                         FIELD_BLOCK_SPLASH_DAMAGE
        shieldProjectile.FieldStrengthMax = 1.0
    end
end

-- ==================== 八、ApplyMod 注册（变体克隆） ====================
RegisterApplyMod(function()
    local t_l = {}
    for k, v in ipairs(Projectiles) do
        table.insert(t_l, KeiVersion(v))
        for k, v in ipairs(MiyuVersion(v)) do table.insert(t_l, v) end
        for k, v in ipairs(HikariVersion(v)) do table.insert(t_l, v) end
        for k, v in ipairs(AzusaSVersion(v)) do table.insert(t_l, v) end
    end
    Log("Blue Archive:Projectiles Cache Count:" .. tostring(#t_l))
    for k, v in ipairs(t_l) do table.insert(Projectiles, v) end
    Log("Blue Archive:Projectiles Load Count:" .. tostring(#Projectiles))
    for k, v in ipairs(Projectiles) do v.EnemyCanTeleport = false end

    BACU_ApplyShieldProjectileRules()
    --        if split(v.SaveName, "_")[1] == "BA" then
    -- KeiVersion(v.SaveName) -- 柯伊增强射弹
    -- MiyuVersion(v.SaveName) -- 美游增强射弹
    --   end
    -- Log(""..split(v.SaveName, "_")[1] == "BA")
end)

-- ==================== 九、原版武器强化补丁 ====================
-- ============================================================================
-- 原版武器强化补丁（core + 新版武器包 Tons of Guns + DLC1 目标月球 /
-- DLC2 起航远洋 / DLC3 火鸟）
-- 规则：所有「可攻击型」射弹（直伤 > 0 或溅射伤 > 0）：
--       直接伤害 ×2.5、溅射伤害 ×2、溅射半径 ×1.5。
-- 例外：core 的等离子激光束（SaveName = "laser"）伤害走武器的时间算伤表，
--       在 weapons/beamlaser.lua 补丁里把 BeamTable 第 3 列（伤害）保持 ×3 不变。
-- 本模组自己的射弹（BA_ 前缀 / DFL / uraniumProjectile_BA）不参与。
-- 放在 RegisterApplyMod 里执行：此时所有 mod（含最后激活的 DLC2）的射弹都已加载。
-- 说明：项目里有既有的 ApplyMod 钩子（克隆 BA_ 射弹）注册在本文件更早位置，
--       所以执行顺序是「先克隆，后倍率」，BA_ 克隆不会被误伤。
-- ============================================================================
BA_VANILLA_DIRECT_DAMAGE_MULTIPLIER = 2.5
BA_VANILLA_SPLASH_DAMAGE_MULTIPLIER = 1.6
BA_VANILLA_SPLASH_RADIUS_MULTIPLIER = 1.4

local function BA_IsBAModProjectile(saveName)
    return string.sub(saveName, 1, 3) == "BA_" or
           saveName == "DFL" or
           saveName == "uraniumProjectile_BA"
end

local function BA_MultiplyVanillaDamage(p)
    local directDamage = p.ProjectileDamage or 0
    local splashDamage = p.ProjectileSplashDamage or 0
    if directDamage <= 0 and splashDamage <= 0 then
        return false
    end
    if directDamage > 0 then
        p.ProjectileDamage = directDamage * BA_VANILLA_DIRECT_DAMAGE_MULTIPLIER
    end
    if splashDamage > 0 then
        p.ProjectileSplashDamage = splashDamage * BA_VANILLA_SPLASH_DAMAGE_MULTIPLIER
    end
    local splashRadius = p.ProjectileSplashDamageMaxRadius or 0
    if splashRadius > 0 then
        p.ProjectileSplashDamageMaxRadius = splashRadius * BA_VANILLA_SPLASH_RADIUS_MULTIPLIER
    end
    return true
end

RegisterApplyMod(function()
    local scaledCount = 0
    for _, projectile in ipairs(Projectiles) do
        local saveName = projectile.SaveName or ""
        if not BA_IsBAModProjectile(saveName) and not projectile.BA_VanillaDamageScaled then
            projectile.BA_VanillaDamageScaled = true
            if saveName ~= "laser" then -- 激光改时间算伤表，见 weapons/beamlaser.lua
                if BA_MultiplyVanillaDamage(projectile) then
                    scaledCount = scaledCount + 1
                end
            end
        end
    end
end)

-- ==================== 十、光 / 梓（泳装）变体地形爆炸 ====================
-- ============================================================================
-- 光 / 梓（泳装）变体射弹：命中山体、地面直接爆炸，不再生成穿地形的子射弹
-- 原逻辑：这类弹的 Effects.Impact["default"] 里挂了 Projectile（分裂/穿透子射弹），
-- 而 Impact 表没有地形键，引擎回落到 default → 子射弹生成在山体内部、检测不到地表，
-- 于是穿山打到山后（与终结者贫铀弹是同一类问题，那边用 DisablePenetratorOnTerrain 补地形键解决）。
-- 柯伊（BA_KEI_*）变体按要求不限制（其文案写明可穿透）。
-- 必须在"变体生成"的 RegisterApplyMod 之后注册，才能覆盖到运行期追加的副本。
-- ============================================================================
local BA_TERRAIN_IMPACT_KEYS = {"foundations", "rocks01", "ground"}

local function BA_TerrainBlastImpact(impact) -- 取一个"只有爆炸、不带子射弹"的地形命中项
    local base = impact["default"]
    if type(base) == "string" then
        return base
    end
    if type(base) == "table" and type(base.Effect) == "string" then
        return {Effect = base.Effect, Splash = base.Splash, Terminate = true}
    end
    local fallbackKeys = {"device", "bracing", "armour", "door"}
    for i = 1, #fallbackKeys do
        local other = impact[fallbackKeys[i]]
        if type(other) == "string" then
            return {Effect = other, Splash = true, Terminate = true}
        end
        if type(other) == "table" and type(other.Effect) == "string" then
            return {Effect = other.Effect, Splash = other.Splash, Terminate = true}
        end
    end
    return "effects/ground_hit.lua" -- 兜底：原版地面爆炸
end

local function BA_ForceTerrainBlast(projectile) -- 给三种地形键都挂上纯爆炸项
    if type(projectile.Effects) ~= "table" or
        type(projectile.Effects.Impact) ~= "table" then
        return
    end
    local impact = projectile.Effects.Impact
    local entry = BA_TerrainBlastImpact(impact)
    for i = 1, #BA_TERRAIN_IMPACT_KEYS do
        impact[BA_TERRAIN_IMPACT_KEYS[i]] = entry
    end
end

RegisterApplyMod(function()
    for _, projectile in ipairs(Projectiles) do
        local saveName = projectile.SaveName or ""
        local isHikari = string.sub(saveName, 1, 10) == "BA_HIKARI_"
        local isAzusaS = string.sub(saveName, 1, 10) == "BA_AzusaS_"
        if (isHikari or isAzusaS) and
            not string.find(saveName, "BA_KEI_", 1, true) then
            BA_ForceTerrainBlast(projectile)
        end
    end
end)

-- ==================== 十一、随机事件子弹表 ====================
-- 本区集中存放随机事件专用的强化/变体弹体（未花魔女化、阿里乌斯精英小队），与普通弹体分区隔离，数值直接改这里

-- 圣园 未花（魔女）（MikaW）：载体自 t3600 起每 300ms 发射 1 发，共 12 发（t3600~t6900），无大爆炸弹，t6901 收尾
MikaWSalvo = {
    Effect = path .. "/effects/Mika_fire.lua",
    Projectile = {Count = 1, Type = "BA_MikaW_s", Speed = 13000, StdDev = 0},
    Offset = 0,
    Terminate = false
}
local MikaWCarrierAge = {}
for shot = 0, 11 do
    MikaWCarrierAge["t" .. (3600 + shot * 300)] = MikaWSalvo
end
MikaWCarrierAge.t6901 = {Terminate = true}

table.insert(Projectiles, {
    SaveName = "BA_MikaW",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/NULL.png",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = false,
    ProjectileMass = 20000,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 4.0,
    ProjectileShootDownRadius = 10.1,
    Impact = 100000,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 5.0,
    PenetrationDamage = 1,
    PenetrationSpeedMultiplier = 0.5,
    ProjectileSplashDamage = 1.0,
    ProjectileSplashDamageMaxRadius = 1.0,
    ProjectileSplashMaxForce = 2500,
    WeaponDamageBonus = 2.0,
    SpeedIndicatorFactor = 0.05,
    CollidesWithProjectiles = false,
    CollidesWithBeams = false,
    CollidesWithStructure = false,
    Gravity = 0,
    TrailEffect = nil,
    Effects = {
        Impact = {
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},
            ["device"] = "effects/impact_heavy.lua",
            ["foundations"] = "effects/impact_heavy_ground.lua",
            ["rocks01"] = "effects/impact_heavy_ground.lua",
            ["bracing"] = "effects/impact_heavy.lua",
            ["armour"] = "effects/impact_heavy.lua",
            ["door"] = "effects/impact_heavy.lua",
            ["default"] = "effects/impact_heavy.lua",
            ["shield"] = ""
        },
        Deflect = {
            ["armour"] = "effects/armor_ricochet.lua",
            ["door"] = "effects/armor_ricochet.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua"
        },
        Age = MikaWCarrierAge,
        Penetrate = {
            ["bracing"] = "effects/bullet_bracing_hit.lua",
            ["armour"] = "effects/bullet_armor_hit.lua",
            ["door"] = "effects/bullet_armor_hit.lua",
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            }
        }
    }
})
Mat_type("BA_MikaW", 3)

table.insert(Projectiles, {
    SaveName = "BA_MikaW_s",
    ProjectileType = "mortar",
    ProjectileSprite = path .. "/weapons/media/MikaW_bullet.png",
    ProjectileSpriteMipMap = false,
    DrawBlurredProjectile = true,
    ProjectileMass = 20,
    ProjectileDrag = 0,
    DeflectedByShields = false,
    ExplodeOnTouch = true,
    ProjectileThickness = 8.0,
    ProjectileShootDownRadius = 10.0,
    Impact = 100000,
    BeamTileRate = 0.02,
    BeamScrollRate = 0.0,
    ProjectileDamage = 240.0,
    PenetrationDamage = 0,
    PenetrationSpeedMultiplier = 0.5,
    ProjectileSplashDamage = 250.0,
    ProjectileSplashDamageMaxRadius = 300.0,
    ProjectileSplashMaxForce = 55000,
    WeaponDamageBonus = 2.0,
    SpeedIndicatorFactor = 0.05,
    Gravity = 0,
    TrailEffect = path .. "/effects/MikaW_trail.lua",
    Effects = {
        Impact = {
            ["laser"] = {Effect = nil, Splash = false, Terminate = false},
            ["default"] = path .. "/effects/MikaW_hit.lua"
        },
        Deflect = {
            ["armour"] = "effects/armor_ricochet.lua",
            ["door"] = "effects/armor_ricochet.lua",
            ["shield"] = "effects/energy_shield_ricochet.lua"
        },
        Penetrate = {
            ["bracing"] = "effects/bullet_bracing_hit.lua",
            ["armour"] = "effects/bullet_armor_hit.lua",
            ["door"] = "effects/bullet_armor_hit.lua",
            ["shield"] = {
                Effect = "effects/energy_shield_ricochet.lua",
                Terminate = false
            }
        }
    }
})
Mat_type("BA_MikaW_s", 3)

-- 阿里乌斯精英小队强化弹（伊甸园条约 95% 签约失败后，日和 / 泳装日和射出强化弹：直伤 +100%，穿甲参数不变）
-- 注：日和两把原弹溅射为 0（纯狙击），强化弹保持单发不爆炸特性，对武器/装置加成同步 +100%
for _, eliteSpec in ipairs({
    {base = "BA_Hiyori", save = "BA_Hiyori_Elite", mode = 2},
    {base = "BA_HiyoriS", save = "BA_HiyoriS_Elite", mode = 3}
}) do
    local baseProj = FindProjectile(eliteSpec.base)
    if baseProj then
        local eliteProj = DeepCopy(baseProj)
        eliteProj.SaveName = eliteSpec.save
        eliteProj.ProjectileDamage = (eliteProj.ProjectileDamage or 0) * 2
        eliteProj.WeaponDamageBonus = (eliteProj.WeaponDamageBonus or 0) * 2
        if eliteProj.DeviceDamageBonus then
            eliteProj.DeviceDamageBonus = eliteProj.DeviceDamageBonus * 2
        end
        eliteProj.ProjectileSplashDamage = BA_ClampSplashDamage((eliteProj.ProjectileSplashDamage or 0) * 1.75)
        eliteProj.ProjectileSplashDamageMaxRadius = (eliteProj.ProjectileSplashDamageMaxRadius or 0) * 1.5
        table.insert(Projectiles, eliteProj)
        Mat_type(eliteSpec.save, eliteSpec.mode)
    end
end

-- 美咲 / 纱织阿里乌斯精英强化弹（与日和同一套倍率口径：直伤 ×2、溅射 ×1.75、半径 ×1.5，穿透/属性/激光交互保留）
local function BA_ApplyAriusEliteStats(p, mode)
    p.ProjectileDamage = (p.ProjectileDamage or 0) * 2
    if p.WeaponDamageBonus then p.WeaponDamageBonus = p.WeaponDamageBonus * 2 end
    if p.DeviceDamageBonus then p.DeviceDamageBonus = p.DeviceDamageBonus * 2 end
    p.ProjectileSplashDamage = BA_ClampSplashDamage((p.ProjectileSplashDamage or 0) * 1.75)
    p.ProjectileSplashDamageMaxRadius = (p.ProjectileSplashDamageMaxRadius or 0) * 1.5
    Mat_type(p.SaveName, mode)
end

local baseMisakiRocket = FindProjectile("BA_Misaki_Rocket")
if baseMisakiRocket then
    local eliteRocket = DeepCopy(baseMisakiRocket)
    eliteRocket.SaveName = "BA_Misaki_Rocket_Elite"
    table.insert(Projectiles, eliteRocket)
    BA_ApplyAriusEliteStats(eliteRocket, 2)
end

local baseMisakiCarrier = FindProjectile("BA_Misaki")
if baseMisakiCarrier then
    local eliteMisakiCarrier = DeepCopy(baseMisakiCarrier)
    eliteMisakiCarrier.SaveName = "BA_Misaki_Elite"
    local eliteDetonation = {
        Effect = MisakiDetonation.Effect,
        Projectile = {Count = 7, Type = "BA_Misaki_Rocket_Elite", Speed = 2600, StdDev = 0.22, AngleOffset = 0.06},
        Offset = 100,
        Terminate = true
    }
    local newImpact = {}
    for k, v in pairs(eliteMisakiCarrier.Effects.Impact) do
        if type(v) == "table" and v == MisakiDetonation then
            newImpact[k] = eliteDetonation
        else
            newImpact[k] = v
        end
    end
    eliteMisakiCarrier.Effects.Impact = newImpact
    eliteMisakiCarrier.Effects.Age = {t200 = eliteDetonation}
    table.insert(Projectiles, eliteMisakiCarrier)
    Mat_type("BA_Misaki_Elite", 2)
end

SaoriEliteHeavySalvo = {
    Effect = path .. "/effects/Saori_heavy_fire.lua",
    Projectile = {Count = 1, Type = "BA_Saori_Heavy_Elite", Speed = 11000, StdDev = 0},
    Offset = 100,
    Terminate = false
}
SaoriEliteBurstSalvo = {
    Effect = path .. "/effects/Saori_shot_fire.lua",
    Projectile = {Count = 1, Type = "BA_Saori_Shot_Elite", Speed = 10000, StdDev = 0.01},
    Offset = 100,
    Terminate = false
}

local baseSaoriHeavy = FindProjectile("BA_Saori_Heavy")
if baseSaoriHeavy then
    local eliteSaoriHeavy = DeepCopy(baseSaoriHeavy)
    eliteSaoriHeavy.SaveName = "BA_Saori_Heavy_Elite"
    table.insert(Projectiles, eliteSaoriHeavy)
    BA_ApplyAriusEliteStats(eliteSaoriHeavy, 2)
end

local baseSaoriShot = FindProjectile("BA_Saori_Shot")
if baseSaoriShot then
    local eliteSaoriShot = DeepCopy(baseSaoriShot)
    eliteSaoriShot.SaveName = "BA_Saori_Shot_Elite"
    table.insert(Projectiles, eliteSaoriShot)
    BA_ApplyAriusEliteStats(eliteSaoriShot, 2)
end

local baseSaoriCarrier = FindProjectile("BA_Saori")
if baseSaoriCarrier then
    local eliteSaoriCarrier = DeepCopy(baseSaoriCarrier)
    eliteSaoriCarrier.SaveName = "BA_Saori_Elite"
    eliteSaoriCarrier.Effects.Age = {
        t3600 = SaoriEliteHeavySalvo,
        t4600 = SaoriEliteBurstSalvo,
        t4800 = SaoriEliteBurstSalvo,
        t5000 = SaoriEliteBurstSalvo,
        t6000 = SaoriEliteHeavySalvo,
        t6001 = {Terminate = true}
    }
    table.insert(Projectiles, eliteSaoriCarrier)
end
