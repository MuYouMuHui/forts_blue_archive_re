
RegisterApplyMod(function()
	for k, projectile in ipairs(Projectiles) do
		if active then
			projectile.DisableShields = true
			projectile.EMPRadius = projectile.EMPRadius or 0
			projectile.EMPDuration = projectile.EMPDuration or 0
			if projectile.EMPRadius < 500 then
				projectile.EMPRadius = 500
			end
			if not projectile.EMPOffset then
				projectile.EMPOffset = 150
			end
			if projectile.EMPDuration < 18 then
				projectile.EMPDuration = 18
			end
		end
	end
end)

RegisterApplyMod(function()
    if not active then return end

    -- 先收集所有已有 SaveName
    local existing = {}
    for _, p in ipairs(Projectiles) do
        if p.SaveName then
            existing[p.SaveName] = true
        end
    end

    local t = {}
    for k, p in ipairs(Projectiles) do
        local b = DeepCopy(p)
        b.Chaos = {
            ChaosDuration = 15,
            ChaosRadius = 800,
            ChaosStackable = false
        }
        -- 如果这个名字已经存在，就跳过
        if b.SaveName and not existing[b.SaveName .. "_Chaos"] then
            b.SaveName = b.SaveName .. "_Chaos"   -- 改个名，避免重名
            table.insert(t, b)
        end
    end
    for _, b in ipairs(t) do
        table.insert(Projectiles, b)
    end
end)