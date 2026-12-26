function MakeIncendiaryFromSplash(saveName, trail)
	local projectile = FindProjectile(saveName)
	if projectile then
		if not turret.IncendiaryRadius or projectile.IncendiaryRadius < projectile.ProjectileSplashDamageMaxRadius then
			projectile.IncendiaryRadius = projectile.ProjectileSplashDamageMaxRadius
		end
		projectile.ProjectileIncendiary = true
		if trail then
			projectile.TrailEffect = trail
		else
			projectile.TrailEffect = "mods/commander-ee-fireman/effects/mortar_trail_smoke_small.lua"
		end
	end
end

activeExtraSplashDamage = 32

CommanderApplyModBase = function()
	local activeRadius = 125
	local activeRadiusHeated = 80
	local activeOffset = 15

	local incendiaryMortar = FindProjectile("mortar")
	if incendiaryMortar then
		incendiaryMortar.IncendiaryRadius = 50
		incendiaryMortar.IncendiaryRadiusHeated = 50
		incendiaryMortar.IncendiaryOffset = activeOffset
		incendiaryMortar.AlwaysIncendiary = true
		incendiaryMortar.ProjectileSplashDamage = 40
	end

	local cannon = FindProjectile("cannon")
	if cannon then
		cannon.ProjectileIncendiary = true
		cannon.IncendiaryRadius = 50
		cannon.IncendiaryRadiusHeated = 60
		cannon.IncendiaryOffset = -10
		cannon.AlwaysIncendiary = true
	end

	local cannon20mm = FindProjectile("cannon20mm")
	if cannon20mm then
		cannon20mm.ProjectileIncendiary = true
	end

	local flamingNoExpire =
	{
		"flamingmortar",
		"flamingmortar2",
		"flamingrocketemp",
		"flamingrocket",
		"flamingmissile",
		"flamingmissile2",
		"flamingdamagedmissile2",
	}

	for k,saveName in ipairs(flamingNoExpire) do
		local flamingProj = FindProjectile(saveName)
		if flamingProj then
			flamingProj.MaxAge = nil
		end
	end


	local noactive =
	{
	"BA_Misaki_Rocket", "BA_Saori_Heavy", "BA_Saori_Shot",
	"BA_Misaki_Rocket_Elite", "BA_Saori_Heavy_Elite", "BA_Saori_Shot_Elite",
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
	"BA_Hiyori_Elite",
	"BA_HiyoriS_Elite",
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
	"BA_Nonomi_Shell",
	"BA_Hiyori_Elite",
	"BA_HiyoriS_Elite",
	}

	for k,inactive in ipairs(noactive) do
	local omg = FindProjectile(inactive)
		if omg then
			omg.IncendiaryRadius = 70
			omg.IncendiaryRadiusHeated = 45
			omg.IncendiaryOffset = 75
			omg.AlwaysIncendiary = true
		end
	end
	-- 响：燃烧半径 300（其余字段同 noactive 的处理）
	local hibikiShell = FindProjectile("BA_Hibiki_Shell")
	if hibikiShell then
		hibikiShell.IncendiaryRadius = 300
		hibikiShell.IncendiaryRadiusHeated = 300
		hibikiShell.IncendiaryOffset = 75
		hibikiShell.AlwaysIncendiary = true
	end
	-- 莱依：燃烧半径 200
	local reiShell = FindProjectile("BA_Rei")
	if reiShell then
		reiShell.IncendiaryRadius = 200
		reiShell.IncendiaryRadiusHeated = 200
		reiShell.IncendiaryOffset = 75
		reiShell.AlwaysIncendiary = true
	end

	-- 日和/日和（泳装）：燃烧半径 150，普通狙击与穿甲狙击一致
	for _, name in ipairs({"BA_Hiyori", "BA_HiyoriS", "BA_Hiyori_Elite", "BA_HiyoriS_Elite"}) do
		local hiyoriShell = FindProjectile(name)
		if hiyoriShell then
			hiyoriShell.IncendiaryRadius = 150
			hiyoriShell.IncendiaryRadiusHeated = 150
			hiyoriShell.IncendiaryOffset = 75
			hiyoriShell.AlwaysIncendiary = true
		end
	end

	-- 十六夜 野宫：燃烧半径 240 / 加热 120
	local nonomiShell = FindProjectile("BA_Nonomi_Shell")
	if nonomiShell then
		nonomiShell.IncendiaryRadius = 240
		nonomiShell.IncendiaryRadiusHeated = 120
		nonomiShell.IncendiaryOffset = 75
		nonomiShell.AlwaysIncendiary = true
	end

	if active then
		local sniper = FindProjectile("sniper")
		local sniper2 = FindProjectile("sniper2")
		local dome = FindProjectile("dome")
		local shrapnel = FindProjectile("shrapnel")
		local water = FindProjectile("water")

		if sniper then
			sniper.TrailEffect = "mods/commander-ee-fireman/effects/sniper_trail_incendiary.lua"
		end
		if sniper2 then
			sniper2.TrailEffect = "mods/commander-ee-fireman/effects/sniper_trail_incendiary.lua"
		end
		local mortar = FindProjectile("mortar2")
		if mortar then
			mortar.TrailEffect = "mods/commander-ee-fireman/effects/mortar_trail_smoke_small.lua"
		end

		for k, v in ipairs(Projectiles) do
            if v ~= dome and v ~= shrapnel and v ~= water then
                v.ProjectileIncendiary = true
                if v ~= sniper2 and v ~= incendiaryMortar and v ~= cannon then
                    if not v.IncendiaryRadius or v.IncendiaryRadius < activeRadius then
                        if v.ProjectileType ~= "bullet" then
                            v.IncendiaryRadius = activeRadius
                            v.IncendiaryRadiusHeated = activeRadiusHeated
                            v.IncendiaryOffset = activeOffset
                            v.AlwaysIncendiary = true
                        end
                        if v.ProjectileType == "missile" then
                            -- HACK: need to hard code here otherwise the effect isn't preloaded and goes missing
                            v.TrailEffect = "mods/commander-ee-fireman/effects/mortar_trail.lua"
                        end
                    end
                end
			end
		end
		
		local BA_Karin3 = FindProjectile("BA_Karin3")
		if BA_Karin3 then
			BA_Karin3.IncendiaryRadius = 850
			BA_Karin3.IncendiaryRadiusHeated = 50
			BA_Karin3.IncendiaryOffset = activeOffset
			BA_Karin3.AlwaysIncendiary = true
		end

		local BA_Nagisa2a = FindProjectile("BA_Nagisa2a")
		if BA_Nagisa2a then
			BA_Nagisa2a.IncendiaryRadius = 375
			BA_Nagisa2a.IncendiaryRadiusHeated = 50
			BA_Nagisa2a.IncendiaryOffset = activeOffset
			BA_Nagisa2a.AlwaysIncendiary = true
		end

		local BA_Serika = FindProjectile("BA_Serika")
		if BA_Serika then
			BA_Serika.IncendiaryRadius = 0
			BA_Serika.IncendiaryRadiusHeated = 0
			BA_Serika.IncendiaryOffset = activeOffset
			BA_Serika.AlwaysIncendiary = false
		end

		local BA_Hina = FindProjectile("BA_Hina")
		if BA_Hina then
			BA_Hina.IncendiaryRadius = 0
			BA_Hina.IncendiaryRadiusHeated = 0
			BA_Hina.IncendiaryOffset = activeOffset
			BA_Hina.AlwaysIncendiary = false
		end

		local BA_Hina2 = FindProjectile("BA_Hina2")
		if BA_Hina2 then
			BA_Hina2.IncendiaryRadius = 400
			BA_Hina2.IncendiaryRadiusHeated = 50
			BA_Hina2.IncendiaryOffset = activeOffset
			BA_Hina2.AlwaysIncendiary = true
		end

		local BA_Alice = FindProjectile("BA_Alice")
		if BA_Alice then
			BA_Alice.IncendiaryRadius = 450
			BA_Alice.IncendiaryRadiusHeated = 50
			BA_Alice.IncendiaryOffset = activeOffset
			BA_Alice.AlwaysIncendiary = true
		end

		local BA_Alice2 = FindProjectile("BA_Alice2")
		if BA_Alice2 then
			BA_Alice2.IncendiaryRadius = 225
			BA_Alice2.IncendiaryRadiusHeated = 50
			BA_Alice2.IncendiaryOffset = activeOffset
			BA_Alice2.AlwaysIncendiary = true
		end

		local BA_Iroha = FindProjectile("BA_Iroha")
		if BA_Iroha then
			BA_Iroha.IncendiaryRadius = 0
			BA_Iroha.IncendiaryRadiusHeated = 0
			BA_Iroha.IncendiaryOffset = activeOffset
			BA_Iroha.AlwaysIncendiary = false
		end

		local BA_Iroha2 = FindProjectile("BA_Iroha2")
		if BA_Iroha2 then
			BA_Iroha2.IncendiaryRadius = 0
			BA_Iroha2.IncendiaryRadiusHeated = 0
			BA_Iroha2.IncendiaryOffset = activeOffset
			BA_Iroha2.AlwaysIncendiary = false
		end

		local BA_Junko2 = FindProjectile("BA_Junko2")
		if BA_Junko2 then
			BA_Junko2.IncendiaryRadius = 100
			BA_Junko2.IncendiaryRadiusHeated = 50
			BA_Junko2.IncendiaryOffset = activeOffset
			BA_Junko2.AlwaysIncendiary = true
		end

		local BA_Mutsuki = FindProjectile("BA_Mutsuki")
		if BA_Mutsuki then
			BA_Mutsuki.IncendiaryRadius = 475
			BA_Mutsuki.IncendiaryRadiusHeated = 50
			BA_Mutsuki.IncendiaryOffset = activeOffset
			BA_Mutsuki.AlwaysIncendiary = true
		end

		local HoshinoIncendiary =
		{
			"BA_Hoshino2",
			"BA_Hoshino3",
			"BA_HoshinoS_Water",
			"BA_HoshinoA_Shell",
			"BA_HoshinoA_BuckShot",
		}

		for k,saveName in ipairs(HoshinoIncendiary) do
			local projectile = FindProjectile(saveName)
			if projectile then
				projectile.IncendiaryRadius = 250
				projectile.IncendiaryRadiusHeated = 40
				projectile.IncendiaryOffset = activeOffset
				projectile.AlwaysIncendiary = true
			end
		end

		-- 爱丽丝（临战）AliceA：三颗溅射弹 250
		local AliceAIncendiary =
		{
			"BA_AliceA_LaserImpact",
			"BA_AliceA_LaserExp",
			"BA_AliceA_LaserExp2",
		}

		for k,saveName in ipairs(AliceAIncendiary) do
			local projectile = FindProjectile(saveName)
			if projectile then
				projectile.IncendiaryRadius = 250
				projectile.IncendiaryRadiusHeated = 40
				projectile.IncendiaryOffset = activeOffset
				projectile.AlwaysIncendiary = true
			end
		end

		-- 爱丽丝（临战）普通弹 350
		local BA_alicea_shot = FindProjectile("BA_AliceA_Shot")
		if BA_alicea_shot then
			BA_alicea_shot.IncendiaryRadius = 350
			BA_alicea_shot.IncendiaryRadiusHeated = 40
			BA_alicea_shot.IncendiaryOffset = activeOffset
			BA_alicea_shot.AlwaysIncendiary = true
		end

		local BA_Serika2 = FindProjectile("BA_Serika2")
		if BA_Serika2 then
			BA_Serika2.IncendiaryRadius = 150
			BA_Serika2.IncendiaryRadiusHeated = 100
			BA_Serika2.IncendiaryOffset = activeOffset
			BA_Serika2.AlwaysIncendiary = true
		end

		local BA_SerikaS_Water = FindProjectile("BA_SerikaS_Water")
		if BA_SerikaS_Water then
			BA_SerikaS_Water.IncendiaryRadius = 200
			BA_SerikaS_Water.IncendiaryRadiusHeated = 100
			BA_SerikaS_Water.IncendiaryOffset = activeOffset
			BA_SerikaS_Water.AlwaysIncendiary = true
		end

		local BA_Kayoko2 = FindProjectile("BA_Kayoko2")
		if BA_Kayoko2 then
			BA_Kayoko2.IncendiaryRadius = 825
			BA_Kayoko2.IncendiaryRadiusHeated = 50
			BA_Kayoko2.IncendiaryOffset = activeOffset
			BA_Kayoko2.AlwaysIncendiary = true
		end

		local BA_Mika_l2 = FindProjectile("BA_Mika_l2")
		if BA_Mika_l2 then
			BA_Mika_l2.IncendiaryRadius = 600
			BA_Mika_l2.IncendiaryRadiusHeated = 50
			BA_Mika_l2.IncendiaryOffset = activeOffset
			BA_Mika_l2.AlwaysIncendiary = true
		end

		local BA_Mika_s = FindProjectile("BA_Mika_s")
		if BA_Mika_s then
			BA_Mika_s.IncendiaryRadius = 350
			BA_Mika_s.IncendiaryRadiusHeated = 50
			BA_Mika_s.IncendiaryOffset = activeOffset
			BA_Mika_s.AlwaysIncendiary = true
		end
		local BA_MikaW_s = FindProjectile("BA_MikaW_s")
		if BA_MikaW_s then
			BA_MikaW_s.IncendiaryRadius = 400
			BA_MikaW_s.IncendiaryRadiusHeated = 120
			BA_MikaW_s.IncendiaryOffset = activeOffset
			BA_MikaW_s.AlwaysIncendiary = true
		end

		local BA_Mika_l = FindProjectile("BA_Mika_l")
		if BA_Mika_l then
			BA_Mika_l.IncendiaryRadius = 250
			BA_Mika_l.IncendiaryRadiusHeated = 50
			BA_Mika_l.IncendiaryOffset = activeOffset
			BA_Mika_l.AlwaysIncendiary = true
		end

		local BA_Miyako2 = FindProjectile("BA_Miyako2")
		if BA_Miyako2 then
			BA_Miyako2.IncendiaryRadius = 450
			BA_Miyako2.IncendiaryRadiusHeated = 50
			BA_Miyako2.IncendiaryOffset = activeOffset
			BA_Miyako2.AlwaysIncendiary = true
		end

		local BA_Miyako3 = FindProjectile("BA_Miyako3")
		if BA_Miyako3 then
			BA_Miyako3.IncendiaryRadius = 350
			BA_Miyako3.IncendiaryRadiusHeated = 50
			BA_Miyako3.IncendiaryOffset = activeOffset
			BA_Miyako3.AlwaysIncendiary = true
		end

		local BA_Niko2 = FindProjectile("BA_Niko2")
		if BA_Niko2 then
			BA_Niko2.IncendiaryRadius = 375
			BA_Niko2.IncendiaryRadiusHeated = 50
			BA_Niko2.IncendiaryOffset = activeOffset
			BA_Niko2.AlwaysIncendiary = true
		end

		local BA_Otogi2 = FindProjectile("BA_Otogi2")
		if BA_Otogi2 then
			BA_Otogi2.IncendiaryRadius = 600
			BA_Otogi2.IncendiaryRadiusHeated = 50
			BA_Otogi2.IncendiaryOffset = activeOffset
			BA_Otogi2.AlwaysIncendiary = true
		end

		local Nozoki =
		{
			"BA_NozomiTL2L",
	        "BA_NozomiTL3L",
	        "BA_NozomiTL2R",
	        "BA_NozomiTL3R",
			"BA_Maki2",
        	"BA_Maki3",
			"BA_Koharu",
		}

		for k,saveName in ipairs(Nozoki) do
			local projectile = FindProjectile(saveName)
			if projectile then
			    projectile.IncendiaryRadius = 400
			    projectile.IncendiaryRadiusHeated = 50
			    projectile.IncendiaryOffset = activeOffset
			    projectile.AlwaysIncendiary = true
			end
		end

		local BA_Reisa2 = FindProjectile("BA_Reisa2")
		if BA_Reisa2 then
			BA_Reisa2.IncendiaryRadius = 275
			BA_Reisa2.IncendiaryRadiusHeated = 50
			BA_Reisa2.IncendiaryOffset = activeOffset
			BA_Reisa2.AlwaysIncendiary = true
		end

		local BA_momoim = FindProjectile("BA_Momoi1M_s")
		if BA_momoim then
			BA_momoim.IncendiaryRadius = 400
			BA_momoim.IncendiaryRadiusHeated = 50
			BA_momoim.IncendiaryOffset = activeOffset
			BA_momoim.AlwaysIncendiary = true
		end

		local BA_midorim = FindProjectile("BA_MidoriM_s")
		if BA_midorim then
			BA_midorim.IncendiaryRadius = 350
			BA_midorim.IncendiaryRadiusHeated = 50
			BA_midorim.IncendiaryOffset = activeOffset
			BA_midorim.AlwaysIncendiary = true
		end

		local BA_alicem = FindProjectile("BA_AliceM")
		if BA_alicem then
			BA_alicem.IncendiaryRadius = 500
			BA_alicem.IncendiaryRadiusHeated = 50
			BA_alicem.IncendiaryOffset = activeOffset
			BA_alicem.AlwaysIncendiary = true
		end

		local BA_Yuzu = FindProjectile("BA_Yuzu")
		if BA_Yuzu then
			BA_Yuzu.IncendiaryRadius = 375
			BA_Yuzu.IncendiaryRadiusHeated = 40
			BA_Yuzu.IncendiaryOffset = activeOffset
			BA_Yuzu.AlwaysIncendiary = true
		end

		local BA_YuzuM = FindProjectile("BA_YuzuM")
		if BA_YuzuM then
			BA_YuzuM.IncendiaryRadius = 375
			BA_YuzuM.IncendiaryRadiusHeated = 40
			BA_YuzuM.IncendiaryOffset = activeOffset
			BA_YuzuM.AlwaysIncendiary = true
		end

		local BA_MisakiRocket = FindProjectile("BA_Misaki_Rocket")
		if BA_MisakiRocket then
			BA_MisakiRocket.IncendiaryRadius = 400
			BA_MisakiRocket.IncendiaryRadiusHeated = 100
			BA_MisakiRocket.IncendiaryOffset = activeOffset
			BA_MisakiRocket.AlwaysIncendiary = true
		end

		local BA_SaoriHeavy = FindProjectile("BA_Saori_Heavy")
		if BA_SaoriHeavy then
			BA_SaoriHeavy.IncendiaryRadius = 300
			BA_SaoriHeavy.IncendiaryRadiusHeated = 80
			BA_SaoriHeavy.IncendiaryOffset = activeOffset
			BA_SaoriHeavy.AlwaysIncendiary = true
		end

		local BA_SaoriShot = FindProjectile("BA_Saori_Shot")
		if BA_SaoriShot then
			BA_SaoriShot.IncendiaryRadius = 250
			BA_SaoriShot.IncendiaryRadiusHeated = 80
			BA_SaoriShot.IncendiaryOffset = activeOffset
			BA_SaoriShot.AlwaysIncendiary = true
		end

		local BA_MisakiRocketElite = FindProjectile("BA_Misaki_Rocket_Elite")
		if BA_MisakiRocketElite then
			BA_MisakiRocketElite.IncendiaryRadius = 400
			BA_MisakiRocketElite.IncendiaryRadiusHeated = 100
			BA_MisakiRocketElite.IncendiaryOffset = activeOffset
			BA_MisakiRocketElite.AlwaysIncendiary = true
		end

		local BA_SaoriHeavyElite = FindProjectile("BA_Saori_Heavy_Elite")
		if BA_SaoriHeavyElite then
			BA_SaoriHeavyElite.IncendiaryRadius = 300
			BA_SaoriHeavyElite.IncendiaryRadiusHeated = 80
			BA_SaoriHeavyElite.IncendiaryOffset = activeOffset
			BA_SaoriHeavyElite.AlwaysIncendiary = true
		end

		local BA_SaoriShotElite = FindProjectile("BA_Saori_Shot_Elite")
		if BA_SaoriShotElite then
			BA_SaoriShotElite.IncendiaryRadius = 250
			BA_SaoriShotElite.IncendiaryRadiusHeated = 80
			BA_SaoriShotElite.IncendiaryOffset = activeOffset
			BA_SaoriShotElite.AlwaysIncendiary = true
		end

		local extraSplashProjectiles =
		{
			"BA_Misaki_Rocket", "BA_Saori_Heavy", "BA_Saori_Shot",
			"BA_Misaki_Rocket_Elite", "BA_Saori_Heavy_Elite", "BA_Saori_Shot_Elite",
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
    		"BA_Nonomi_Shell",
			"BA_Hiyori_Elite",
			"BA_HiyoriS_Elite",
		}

		local extraSplashOverrides =
		{
			BA_Karin3 = 115,
			BA_Nagisa2a = 60,
			BA_Hina2 = 80,
			BA_Alice = 140,
			BA_Alice2 = 70,
		}

		for k,saveName in ipairs(extraSplashProjectiles) do
			local projectile = FindProjectile(saveName)
			if projectile then
				projectile.ProjectileSplashDamage = (projectile.ProjectileSplashDamage or 0) + (extraSplashOverrides[saveName] or activeExtraSplashDamage)
			end
		end

		local missile = FindProjectile("missile2")
		if missile then
			missile.IncendiaryRadius = 3.5*activeRadius
			missile.IncendiaryRadiusHeated = 4.0*activeRadiusHeated
			missile.AlwaysIncendiary = true
		end

		local missileDamaged = FindProjectile("damagedmissile2")
		if missileDamaged then
			missileDamaged.IncendiaryRadius = 3.5*activeRadius
			missileDamaged.IncendiaryRadiusHeated = 4.0*activeRadiusHeated
			missileDamaged.AlwaysIncendiary = true
			missileDamaged.TrailEffect = "mods/commander-ee-fireman/effects/mortar_trail_smoke.lua"
		end
		
		local fireball = FindProjectile("fireball")
		if fireball then
			fireball.IncendiaryRadius = 150
			fireball.IncendiaryRadiusHeated = 150
		end
		
		local emp_beam = FindProjectile("emp_beam")
		if emp_beam then
			emp_beam.IncendiaryRadius = 50
			emp_beam.IncendiaryRadiusHeated = 50
			emp_beam.IgnitesBackgroundMaterialsPassing = true
		end
		
		local rfg = FindProjectile("rodsfromgod")
		if rfg then
			rfg.ProjectileIncendiary = true
			rfg.IncendiaryRadius = 50
			rfg.IncendiaryRadiusHeated = 50
		end
		
		local rfgBoulder = FindProjectile("flaming_boulder_rfg")
		if rfgBoulder then
			rfgBoulder.IncendiaryRadius = rfgBoulder.IncendiaryRadius + 50
			rfgBoulder.IncendiaryRadiusHeated = rfgBoulder.IncendiaryRadiusHeated + 50
		end
	end
end
RegisterApplyMod(CommanderApplyModBase)