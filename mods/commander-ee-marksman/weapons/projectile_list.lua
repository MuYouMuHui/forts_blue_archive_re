

--------------------------------------------------------------------
-- BA 射弹附加爆炸弹药（名单来自重武器指挥官的强化射弹）
-- 神射手开技能时：ExplodeOnTouch 触碰即爆
--   溅射伤害 = ExplosiveBABaseDamage * ExplosiveBABonusFactor[saveName]
--   溅射半径 = ExplosiveBABlastRadius * ExplosiveBABlastRadiusFactor[saveName]
--   保留射弹自身命中特效，不替换为空爆（EMP/黑爆等特殊效果不受影响）
-- 调整方法：
--   1. 改 ExplosiveBABaseDamage 一处调整全部 BA 射弹基础伤害
--   2. 改 ExplosiveBABonusFactor 中单个倍率，单独调整某个射弹伤害（1.0 = 100 点）
--   3. 改 ExplosiveBABlastRadiusFactor 中单个倍率，单独调整某个射弹爆炸范围（1.0 = 125）
--   4. 从 ExplosiveBABonusFactor 删掉某行 = 该射弹不再附带爆炸
-- 射弹不存在时（未启用对应 BA 武器包版本）会自动跳过，无需手动清理
--------------------------------------------------------------------

ExplosiveBABaseDamage = 110.0
ExplosiveBABlastRadius = 140.0

ExplosiveBABonusFactor =
{
	-- 日奈（演出版重炮）
	["BA_Hina2"] = 4.0,
	-- 圣园未花
	["BA_Mika_s"] = 2.5,
	["BA_Mika_l"] = 3.2,
	["BA_Mika_l2"] = 7.5,
	-- 白洲梓
	["BA_Azusa2"] = 1.2,
	["BA_Azusa3"] = 1.4,
	["BA_Azusa_a"] = 1.7,
	["BA_Azusa_b"] = 2.5,
	-- 守月铃美
	["BA_Suzumi"] = 2.5,
	-- 浦和花子
	["BA_Hanako_1"] = 0.45,
	-- 桐藤渚
	["BA_Nagisa2a"] = 1,7,
	-- 若叶日向
	["BA_Hinata2a"] = 2.5,
	-- 小钩晴
	["BA_Hare"] = 1.2,
	["BA_HareA"] = 1.25,
	["BA_HareB"] = 1.3,
	["BA_HareC"] = 1.35,
	["BA_HareD"] = 1.75,
	-- 才羽桃井 / 才羽绿
	["BA_MomoiL_s"] = 0.8,
	["BA_Momoi_s"] = 0.8,
	["BA_Midori_s"] = 1.75,
	-- 花凛
	["BA_Karin3"] = 10.0,
	-- 天童爱丽丝
	["BA_Alice"] = 6.0,
	["BA_Alice2"] = 3.0,
	-- 佳代子
	["BA_Kayoko2"] = 1.3,
	["BA_Kayoko3"] = 1.3,
	-- 淳子
	["BA_Junko2"] = 150,
	-- 伊织
	["BA_Iori2"] = 3.5,
	["BA_Iori3"] = 3.5,
	-- 睦月
	["BA_Mutsuki"] = 3.0,
	["BA_Mutsuki2"] = 2.0,
	["BA_Mutsuki3"] = 2.0,
	-- 濑名
	["BA_Sena2"] = 0,
	-- 伊吕波
	["BA_Iroha2"] = 2.7,
	["BA_Iroha3"] = 2.7,
	-- 伊吹
	["BA_Ibuki2"] = 0.8,
	["BA_Ibuki3"] = 0.8,
	-- 白子
	["BA_Shiroko"] = 1.5,
	["BA_Shiroko2"] = 1.6,
	["BA_Shiroko3"] = 1.7,
	-- 星野
	["BA_Hoshino2"] = 0.5,
	["BA_Hoshino3"] = 0.5,
	-- 芹香
	["BA_Serika2"] = 1.2,
	-- 绫音
	["BA_Ayane2"] = 0,
	["BA_Ayane3"] = 0,
	-- 宫子
	["BA_Miyako2"] = 2.5,
	["BA_Miyako3"] = 1.5,
	-- 咲
	["BA_Saki2"] = 0.85,
	["BA_Saki3"] = 0.85,
	-- 妮可
	["BA_Niko2"] = 0.9,
	["BA_Niko3"] = 0.9,
	-- 胡桃
	["BA_Kurumi2"] = 1.0,
	-- 音葵
	["BA_Otogi2"] = 6.5,
	-- 望（左右双管 x 两个等级）
	["BA_NozomiTL2L"] = 7.0,
	["BA_NozomiTL3L"] = 7.0,
	["BA_NozomiTL2R"] = 7.0,
	["BA_NozomiTL3R"] = 7.0,
	-- 小涂真纪
	["BA_Maki2"] = 1.8,
	["BA_Maki3"] = 1.8,
	-- 小春
	["BA_Koharu"] = 3.6,
	-- 玲纱
	["BA_Reisa2"] = 0.8,
	-- 女仆装才羽+爱丽丝
	["BA_Momoi1M_s"] = 1.1,
	["BA_MidoriM_s"] = 1.1,
	["BA_AliceM"] = 1.1,
}

-- 集中计算某个 BA 射弹的爆炸溅射伤害
GetExplosiveBADamage = function(saveName)
	return ExplosiveBABaseDamage * (ExplosiveBABonusFactor[saveName] or 1.0)
end

-- 每弹爆炸范围倍率（1.0 = ExplosiveBABlastRadius 基础值 125），调整方法同伤害表
ExplosiveBABlastRadiusFactor =
{
	-- 日奈（演出版重炮）
	["BA_Hina2"] = 4.8,
	-- 圣园未花
	["BA_Mika_s"] = 2.7,
	["BA_Mika_l"] = 3.5,
	["BA_Mika_l2"] = 5.5,
	-- 白洲梓
	["BA_Azusa2"] = 1.2,
	["BA_Azusa3"] = 1.6,
	["BA_Azusa_a"] = 2.0,
	["BA_Azusa_b"] = 4.0,
	-- 守月铃美
	["BA_Suzumi"] = 2.0,
	-- 浦和花子
	["BA_Hanako_1"] = 1.4,
	-- 桐藤渚
	["BA_Nagisa2a"] = 1.4,
	-- 若叶日向
	["BA_Hinata2a"] = 2.0,
	-- 小钩晴
	["BA_Hare"] = 1.1,
	["BA_HareA"] = 1.2,
	["BA_HareB"] = 1.3,
	["BA_HareC"] = 1.4,
	["BA_HareD"] = 1.75,
	-- 才羽桃井 / 才羽绿
	["BA_MomoiL_s"] = 1.1,
	["BA_Momoi_s"] = 1.2,
	["BA_Midori_s"] = 1.6,
	-- 花凛
	["BA_Karin3"] = 5.2,
	-- 天童爱丽丝
	["BA_Alice"] = 2.4,
	["BA_Alice2"] = 1.2,
	-- 佳代子
	["BA_Kayoko2"] = 12,
	["BA_Kayoko3"] = 12,
	-- 淳子
	["BA_Junko2"] = 0.6,
	-- 伊织
	["BA_Iori2"] = 0.3,
	["BA_Iori3"] = 0.3,
	-- 睦月
	["BA_Mutsuki"] = 1.8,
	["BA_Mutsuki2"] = 1.8,
	["BA_Mutsuki3"] = 1.8,
	-- 濑名
	["BA_Sena2"] = 0,
	-- 伊吕波
	["BA_Iroha2"] = 2.4,
	["BA_Iroha3"] = 2.4,
	-- 伊吹
	["BA_Ibuki2"] = 1.2,
	["BA_Ibuki3"] = 1.2,
	-- 白子
	["BA_Shiroko"] = 1.2,
	["BA_Shiroko2"] = 1.25,
	["BA_Shiroko3"] = 1.4,
	-- 星野
	["BA_Hoshino2"] = 0.8,
	["BA_Hoshino3"] = 0.8,
	-- 芹香
	["BA_Serika2"] = 1.2,
	-- 绫音
	["BA_Ayane2"] = 0,
	["BA_Ayane3"] = 0,
	-- 宫子
	["BA_Miyako2"] = 2.4,
	["BA_Miyako3"] = 1.8,
	-- 咲
	["BA_Saki2"] = 0.9,
	["BA_Saki3"] = 0.9,
	-- 妮可
	["BA_Niko2"] = 0.95,
	["BA_Niko3"] = 0.95,
	-- 胡桃
	["BA_Kurumi2"] = 1.0,
	-- 音葵
	["BA_Otogi2"] = 2.6,
	-- 望（左右双管 x 两个等级）
	["BA_NozomiTL2L"] = 4.8,
	["BA_NozomiTL3L"] = 4.8,
	["BA_NozomiTL2R"] = 4.8,
	["BA_NozomiTL3R"] = 4.8,
	-- 小涂真纪
	["BA_Maki2"] = 1.75,
	["BA_Maki3"] = 1.75,
	-- 小春
	["BA_Koharu"] = 2.4,
	-- 玲纱
	["BA_Reisa2"] = 1.1,
	-- 女仆装才羽+爱丽丝
	["BA_Momoi1M_s"] = 1.1,
	["BA_MidoriM_s"] = 1.1,
	["BA_AliceM"] = 1.1,
}

-- 集中计算某个 BA 射弹的爆炸范围
GetExplosiveBABlastRadius = function(saveName)
	return ExplosiveBABlastRadius * (ExplosiveBABlastRadiusFactor[saveName] or 1.0)
end

CommanderApplyModBase = function()
	local multiplier = 0.9

	incendiaryMortar = FindProjectile("mortar")
	incendiaryMortarAirBurst = incendiaryMortar.Effects.Impact["antiair"]

	-- reduce the drag for all projectiles
	for k,projectile in ipairs(Projectiles) do
		projectile.ProjectileDrag = multiplier*(projectile.ProjectileDrag or 0)

		if active and ExplosiveProjectileDamageFactor[projectile.SaveName] then
			projectile.ExplodeOnTouch = true
			projectile.ProjectileSplashDamage = 7.5*ExplosiveProjectileDamageFactor[projectile.SaveName]
			projectile.ProjectileSplashDamageMaxRadius = 90.0

			if projectile.Effects then
				for m,effect in pairs(projectile.Effects.Impact) do
					projectile.Effects.Impact[m] = incendiaryMortarAirBurst
				end
			end
		end

		if active and ExplosiveBABonusFactor[projectile.SaveName] then
			projectile.ExplodeOnTouch = true
			projectile.ProjectileSplashDamage = GetExplosiveBADamage(projectile.SaveName)
			projectile.ProjectileSplashDamageMaxRadius = GetExplosiveBABlastRadius(projectile.SaveName)
			-- 保留 BA 射弹自身的命中特效（EMP/黑爆等特殊效果不被顶替）
		end
	end
end
RegisterApplyMod(CommanderApplyModBase)
