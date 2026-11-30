
--------------------------------------------------------------------
-- BA mod(碧蓝档案武器包)强化:所有子弹速度 +50%,冲击力 +200%
-- 对应官方技能 ThrustIncrease 的子弹版,`active` 为真(主动技能持续
-- 期间)时生效:
--   * 速度:Effects 分裂规格(Age/Impact 等)子弹 Speed ×1.50;
--     导弹型 BA 弹体 RocketThrust ×1.50;
--     武器级发射速度 ×1.50 见 mods/<BA mod id>/weapons/*.lua
--   * 冲击力:Impact(直接命中)与 ProjectileSplashMaxForce(溅射)×3
-- SeepBABoosted / SeepSpeedScaled 标记保证同 pass 内二次求值不叠加
--------------------------------------------------------------------
local SEEP_BA_SPEED_MULT = 1.50
local SEEP_BA_IMPACT_MULT = 3

local function seepIsBAProjectile(saveName)
	if type(saveName) ~= "string" then
		return false
	end
	return string.sub(saveName, 1, 3) == "BA_" or saveName == "uraniumProjectile_BA"
end

-- 递归缩放 Effects 树里带数字 Speed 的分裂规格;visited 去重,同一效果表
-- 被多个 Age 键引用只走一次;表上的 SeepSpeedScaled 标记防止跨弹体共享的
-- 效果表被不同回调重复缩放
local function seepScaleEffectsSpeed(effects, multiplier, visited)
	if type(effects) ~= "table" or visited[effects] then
		return
	end
	visited[effects] = true

	for k, v in pairs(effects) do
		if type(v) == "table" then
			if type(v.Speed) == "number" and v.SeepSpeedScaled ~= true then
				v.SeepSpeedScaled = true
				v.Speed = multiplier*v.Speed
			end
			seepScaleEffectsSpeed(v, multiplier, visited)
		end
	end
end

local function seepApplyBABoost()
	local visited = {}
	for k, projectile in ipairs(Projectiles) do
		if seepIsBAProjectile(projectile.SaveName) and projectile.SeepBABoosted ~= true then
			projectile.SeepBABoosted = true

			if projectile.Missile then
				if projectile.Missile.RocketThrust then
					projectile.Missile.RocketThrust = SEEP_BA_SPEED_MULT*projectile.Missile.RocketThrust
				end
				if projectile.Missile.RocketThrustChange then
					projectile.Missile.RocketThrustChange = SEEP_BA_SPEED_MULT*projectile.Missile.RocketThrustChange
				end
			end

			if type(projectile.Impact) == "number" then
				projectile.Impact = SEEP_BA_IMPACT_MULT*projectile.Impact
			end
			if type(projectile.ProjectileSplashMaxForce) == "number" then
				projectile.ProjectileSplashMaxForce = SEEP_BA_IMPACT_MULT*projectile.ProjectileSplashMaxForce
			end
			if type(projectile.Effects) == "table" then
				seepScaleEffectsSpeed(projectile.Effects, SEEP_BA_SPEED_MULT, visited)
			end
		end
	end
end

-- 同名合并去重:两份 common 文件都会求值,armoured* 弹体会被插入两次,
-- BA 的变体生成器又会把两份都变体化。回调阶段按 SaveName 保留首个
-- (与引擎 duplicate-ignoring 行为一致),在引擎报重复之前清理掉,
-- 消除加载报错。幂等,可安全多次调用。
local function seepDedupeProjectiles()
	local seen = {}
	local write = 0
	for i = 1, #Projectiles do
		local p = Projectiles[i]
		local key = p.SaveName or tostring(p)
		if not seen[key] then
			seen[key] = true
			write = write + 1
			Projectiles[write] = p
		end
	end
	for i = #Projectiles, write + 1, -1 do
		Projectiles[i] = nil
	end
end

if RegisterApplyMod then
	RegisterApplyMod(function()
		if active then
			seepApplyBABoost()
		end
		seepDedupeProjectiles()
	end)
end
