
ProjectilesToAffect =
{
	"BA_Misaki_Rocket", "BA_Saori_Heavy", "BA_Saori_Shot",
	"BA_Misaki_Rocket_Elite", "BA_Saori_Heavy_Elite", "BA_Saori_Shot_Elite",
	"rocket",
	"flamingrocket",
	"cannon",
	"flamingcannon",
	"20mmcannon",
	"flaming20mmcannon",
	"missile2",
	"damagedmissile2",
	"flamingmissile2",
	"flamingdamagedmissile2",
	"fireball",
	"striker",
	"lightningbeam",
	"rodsfromgod",
	"BA_Hina2",
	"BA_Mika_s",
	"BA_MikaW_s",
	"BA_Mika_l",
	"BA_Mika_l2",
	"BA_Azusa2",
	"BA_Azusa3",
	"BA_Azusa_a",
	"BA_Azusa_b",
	"BA_AzusaA2",
	"BA_AzusaA3",
	"BA_AzusaA_a",
	"BA_AzusaA_b",
	"BA_Suzumi",
	"BA_Hanako_1",
	"BA_Nagisa2a",
	"BA_Hinata2a",
	"BA_Hare",
	"BA_HareA",
	"BA_HareB",
	"BA_HareC",
	"BA_HareD",
    "BA_MomoiL_s",
	"BA_Momoi_s",
	"BA_Midori_s",
	"BA_Karin3",
	"BA_Alice",
	"BA_Alice2",
	"BA_Kayoko2",
	"BA_Kayoko3",
	"BA_Junko2",
	"BA_Iori2",
	"BA_Iori3",
	"BA_Mutsuki",
	"BA_Mutsuki2",
	"BA_Mutsuki3",
	"BA_Sena2",
	"BA_Iroha2",
	"BA_Iroha3",
	"BA_Ibuki2",
	"BA_Ibuki3",
	"BA_Shiroko",
	"BA_Shiroko2",
	"BA_Shiroko3",
	"BA_Hoshino2",
	"BA_Hoshino3",
	"BA_Serika2",
	"BA_Ayane2",
	"BA_Ayane3",
	"BA_Miyako2",
	"BA_Miyako3",
	"BA_Saki2",
	"BA_Saki3",
	"BA_Niko2",
	"BA_Niko3",
	"BA_Kurumi2",
	"BA_Otogi2",
	"BA_NozomiTL2L",
	"BA_NozomiTL3L",
	"BA_NozomiTL2R",
	"BA_NozomiTL3R",
	"BA_Maki2",
	"BA_Maki3",
	"BA_Koharu",
	"BA_Reisa2",
	"BA_Momoi1M_s",
	"BA_MidoriM_s",
	"BA_AliceM",
	"BA_Yuzu",
    "BA_YuzuM",
    "BA_SerikaS_Water",
    "BA_HoshinoS_Water",
    "BA_HoshinoA_Shell",
    "BA_HoshinoA_BuckShot",
    "BA_AliceA_Shot",
    "BA_AliceA_LaserImpact",
    "BA_AliceA_LaserExp",
    "BA_AliceA_LaserExp2",
    "BA_Hibiki_Shell",
	"BA_Rei",
	"BA_Hiyori",
	"BA_HiyoriS",
	"BA_Hiyori_Elite",
	"BA_HiyoriS_Elite",
	"BA_Nonomi_Shell",
}

CommanderApplyModBase = function()
	local noactive = 1.1
	local noactiveSplash = 1.1
	local noactiveSplashRadius = 1.1
	local multiplier = 1.4
	local multiplierSplashDamage = 1.4
	local multiplierSplashRadius = 0.95

	for k,projectile in ipairs(Projectiles) do
		if projectile.Missile then
			projectile.Missile.RocketThrust = multiplier*(projectile.Missile.RocketThrust or 0)
		end
	end

	for k,v in ipairs(ProjectilesToAffect) do
		local projectile = FindProjectile(v)
			if projectile then
				projectile.ProjectileDamage = noactive*(projectile.ProjectileDamage or 0)
				projectile.ProjectileSplashDamage = noactiveSplash*(projectile.ProjectileSplashDamage or 0)
				projectile.ProjectileSplashDamageMaxRadius = noactiveSplashRadius*(projectile.ProjectileSplashDamageMaxRadius or 0)
			end
		end
	if active then
		for k,v in ipairs(ProjectilesToAffect) do
			local projectile = FindProjectile(v)
			if projectile then
				projectile.ProjectileDamage = multiplier*(projectile.ProjectileDamage or 0)
				projectile.ProjectileSplashDamage = multiplierSplashDamage*(projectile.ProjectileSplashDamage or 0)
				projectile.ProjectileSplashDamageMaxRadius = multiplierSplashRadius*(projectile.ProjectileSplashDamageMaxRadius or 0)
			end
		end
	
		local flashbang = FindProjectile("flashbang")
		if flashbang then		
			flashbang.Effects.Impact["antiair"].Chain[1].Effect = "mods/dlc3/effects/flashbang_smoke_large.lua"
			flashbang.Effects.Impact["antiair"].Chain[2].Effect = "mods/dlc3/effects/flashbang_smoke_friendly_large.lua"
			
			flashbang.Effects.Impact["ground"].Chain[1].Effect = "mods/dlc3/effects/flashbang_smoke_large.lua"
			flashbang.Effects.Impact["ground"].Chain[2].Effect = "mods/dlc3/effects/flashbang_smoke_friendly_large.lua"
			
			flashbang.Effects.Impact["default"].Chain[1].Effect = "mods/dlc3/effects/flashbang_smoke_large.lua"
			flashbang.Effects.Impact["default"].Chain[2].Effect = "mods/dlc3/effects/flashbang_smoke_friendly_large.lua"

		end
		local flashbang_smoke = FindProjectile("flashbang_smoke")
		if flashbang_smoke then
			flashbang_smoke.FieldRadius = 15000 -- If you change this, you also have to change the above effects
			flashbang_smoke.ProjectileThickness = flashbang_smoke.FieldRadius
			flashbang_smoke.ProjectileShootDownRadius = flashbang_smoke.FieldRadius
		end
	end
end
RegisterApplyMod(CommanderApplyModBase)