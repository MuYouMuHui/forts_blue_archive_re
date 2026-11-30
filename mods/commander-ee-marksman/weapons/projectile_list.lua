--------------------------------------------------------------------
-- 鹰眼（commander-ee-marksman）射弹补丁
-- 2026-11-30 改版：主动技能换成「所有 BA 武器溅射强化」
--   主动期（24 秒）：所有 BA 武器 溅射伤害 +20%、溅射半径 +15%
--   被动：所有射弹阻力 ×0.9（沿用旧版）
-- 新武器不需要登记：按 SaveName 前缀自动识别（BA_ 前缀 + DFL 防御激光）。
-- 旧的 76 条绝对值爆弹表已删除，备份见
--   D:\浏览器下载区\BA\marksman_projectile_list_旧版_20261130.lua
--------------------------------------------------------------------

-- 取缔旧主动效果：原版脚本的 3 条爆弹名单（minigun / sniper / sniper2）一并清空，
-- 否则原版 CommanderApplyModBase 仍会在 active 时给这三把枪加爆炸弹。
ExplosiveProjectileDamageFactor = {}

-- 所有射弹的阻力系数（沿用旧版；原版脚本也有一份，两者叠乘）
local PROJECTILE_DRAG_MULTIPLIER = 0.9

-- BA 武器主动期加成
local BA_SPLASH_DAMAGE_MULTIPLIER = 1.2   -- 溅射伤害 +20%
local BA_SPLASH_RADIUS_MULTIPLIER = 1.15  -- 溅射范围 +15%

-- 本模组射弹：BA_ 前缀 + DFL（防御激光）
local function IsBAProjectile(saveName)
	return saveName == "DFL" or string.sub(saveName, 1, 3) == "BA_"
end

CommanderApplyModBase = function()
	for k, projectile in ipairs(Projectiles) do
		projectile.ProjectileDrag = PROJECTILE_DRAG_MULTIPLIER * (projectile.ProjectileDrag or 0)

		-- 只在技能开启的武器变体上生效
		if active and IsBAProjectile(projectile.SaveName) and (projectile.ProjectileSplashDamage or 0) > 0 then
			projectile.ProjectileSplashDamage = projectile.ProjectileSplashDamage * BA_SPLASH_DAMAGE_MULTIPLIER
			projectile.ProjectileSplashDamageMaxRadius = (projectile.ProjectileSplashDamageMaxRadius or 0) * BA_SPLASH_RADIUS_MULTIPLIER
		end
	end
end

RegisterApplyMod(CommanderApplyModBase)
