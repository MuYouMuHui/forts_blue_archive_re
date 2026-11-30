table.insert(Sprites, ButtonSprite("hud-BA_Z-icon", "HUD/HUD-BA_Z", nil,
                                   ButtonSpriteBottom, nil, nil, path))
table.insert(Sprites,
             ButtonSprite("hud-BA_APbattery-icon", "HUD/HUD-BA_APbattery", nil,
                          ButtonSpriteBottom, nil, nil, path))
-- AP 电池 EX（AP 电池升级版）图标：ui/textures/HUD/HUD-BA_APbatteryEX-A/R/S/D.dds
table.insert(Sprites,
             ButtonSprite("hud-BA_APbatteryEX-icon", "HUD/HUD-BA_APbatteryEX", nil,
                          ButtonSpriteBottom, nil, nil, path))
table.insert(Sprites,
             ButtonSprite("hud-BA_PXR-icon", "HUD/HUD-BA_PXR", nil,
                          ButtonSpriteBottom, nil, nil, path))
-- 神名文字矿仓（青辉石矿仓升级版）图标：ui/textures/HUD/HUD-BA_PXR2-A/R/S/D.dds
table.insert(Sprites,
             ButtonSprite("hud-BA_PXR2-icon", "HUD/HUD-BA_PXR2", nil,
                          ButtonSpriteBottom, nil, nil, path))
table.insert(Sprites,
             ButtonSprite("hud-BA_PX-icon", "HUD/HUD-BA_PX", nil, ButtonSpriteBottom,
                          nil, nil, path))
-- 神名文字矿井（青辉石矿井升级版）图标：ui/textures/HUD/HUD-BA_PX2-A/R/S/D.dds
table.insert(Sprites,
             ButtonSprite("hud-BA_PX2-icon", "HUD/HUD-BA_PX2", nil, ButtonSpriteBottom,
                          nil, nil, path))
table.insert(Sprites,
             ButtonSprite("hud-BA_sensei-icon", "HUD/HUD-BA_sensei", nil,
                          ButtonSpriteBottom, nil, nil, path))









table.insert(Sprites,
             ButtonSprite("hud-BA_Threeinone-icon", "HUD/HUD-BA_Threeinone", nil,
                          ButtonSpriteBottom, nil, nil, path))
table.insert(Sprites,
             ButtonSprite("hud-BA_Millennium-icon", "HUD/HUD-BA_Millennium", nil,
                          ButtonSpriteBottom, nil, nil, path))
table.insert(Sprites,
             ButtonSprite("hud-BA_Gehenna-icon", "HUD/HUD-BA_Gehenna", nil,
                          ButtonSpriteBottom, nil, nil, path))
table.insert(Sprites,
             ButtonSprite("hud-BA_AbydosHighSchool-icon", "HUD/HUD-BA_AbydosHighSchool", nil,
                          ButtonSpriteBottom, nil, nil, path))
table.insert(Sprites,
             ButtonSprite("hud-BA_SRTSchool-icon", "HUD/HUD-BA_SRTSchool", nil,
                          ButtonSpriteBottom, nil, nil, path))
table.insert(Sprites,
             ButtonSprite("hud-BA_HighlanderSchool-icon", "HUD/HUD-BA_HighlanderSchool", nil,
                          ButtonSpriteBottom, nil, nil, path))
table.insert(Sprites,
             ButtonSprite("hud-BA_AriusSatelliteSchool-icon", "HUD/HUD-BA_AriusSatelliteSchool", nil,
                          ButtonSpriteBottom, nil, nil, path))                     







table.insert(Sprites,
             ButtonSprite("hud-UltimateSkillBook-icon", "HUD/HUD-UltimateSkillBook", nil,
                          ButtonSpriteBottom, nil, nil, path))
table.insert(Sprites,
             ButtonSprite("hud-KeyStone-icon", "HUD/HUD-KeyStone", nil,
                          ButtonSpriteBottom, nil, nil, path))

table.insert(Sprites,
             ButtonSprite("hud-BA_Arona-icon", "HUD/HUD-BA_Arona", nil,
                          ButtonSpriteBottom, nil, nil, path))
table.insert(Sprites,
             ButtonSprite("hud-BA_Plana-icon", "HUD/HUD-BA_Plana", nil,
                          ButtonSpriteBottom, nil, nil, path))


table.insert(Sprites,
             ButtonSprite("hud-MaterialBook-icon", "HUD/HUD-MaterialBook", nil,
                          ButtonSpriteBottom, nil, nil, path))

-- ============================================================================
-- 注册一个装置（表参数版，2026-12-01，格式与 insertWeapons 对齐）
-- 必填：saveName
-- 可选：enabled（默认 true）/ fileName（默认 saveName..".lua"）/ prereq
--       icon（默认 "hud-"..saveName.."-icon"）
--       buildTime / scrap（默认 10）/ metal / energy
--       metalRepair / energyRepair（默认 造价/8，与武器同规则）
--       reclaim（回收比例，默认 0.5，四个值统一）
--       metalReclaimMin/Max、energyReclaimMin/Max（回收上下限不对称时单独写）
--       popCap（默认 1）/ buildOnGround（默认 false）/ igniteOnDestruct（默认 false）
--       selectEffect（默认 "ui/hud/devices/ui_devices"）/ tech（默认 false，归到科技栏）
-- ============================================================================
function insertDevices(cfg)
    local saveName = cfg.saveName
    local metal = cfg.metal or 0
    local energy = cfg.energy or 0
    local reclaim = cfg.reclaim or 0.5
    table.insert(Devices, IndexOfDevice("mine"), {
        Enabled = (cfg.enabled ~= false),
        SaveName = saveName,
        FileName = path .. "/devices/" .. (cfg.fileName or (saveName .. ".lua")),
        Prerequisite = cfg.prereq,
        Icon = cfg.icon or ("hud-" .. saveName .. "-icon"),
        BuildTimeComplete = cfg.buildTime, -- 建造时长
        ScrapPeriod = cfg.scrap or 10,
        MetalCost = metal, -- 建造所需矿
        EnergyCost = energy, -- 建造所需电
        MetalRepairCost = cfg.metalRepair or metal / 8,
        EnergyRepairCost = cfg.energyRepair or energy / 8,
        MetalReclaimMin = cfg.metalReclaimMin or reclaim,
        MetalReclaimMax = cfg.metalReclaimMax or reclaim,
        EnergyReclaimMin = cfg.energyReclaimMin or reclaim,
        EnergyReclaimMax = cfg.energyReclaimMax or reclaim,
        PopulationCap = cfg.popCap or 1, -- 建造上限
        MaxUpAngle = StandardMaxUpAngle,
        BuildOnGroundOnly = cfg.buildOnGround or false,
        IgnitePlatformOnDestruct = cfg.igniteOnDestruct or false,
        SelectEffect = cfg.selectEffect or "ui/hud/devices/ui_devices",
        Tech = cfg.tech or false
    })
end

-- 给源装置追加一条"原版式升级"入口：
--   源装置 Upgrades 表 + 目标装置 Enabled=false + 目标 Prerequisite="upgrade"（升级中心科技）
--   buildDuration 传 nil 时，升级时长用目标装置自己的 BuildTimeComplete；传 0 表示瞬间升级
function insertDeviceUpgrade(sourceSave, targetSave, metalCost, energyCost, buildDuration)
    local source = FindDevice(sourceSave) -- 升级来源装置条目
    if not source then
        Log("[Upgrade] 找不到源装置: " .. tostring(sourceSave))
        return
    end
    source.Upgrades = source.Upgrades or {}
    table.insert(source.Upgrades, {
        Enabled = true,
        SaveName = targetSave,
        MetalCost = metalCost,
        EnergyCost = energyCost,
        BuildDuration = buildDuration
    })
end

insertDevices{saveName = "BA_Arona", fileName = "Arona.lua", prereq = "BA_Z",
              buildTime = 0, scrap = 0, metal = 0, energy = 0,
              metalRepair = 5, energyRepair = 50, igniteOnDestruct = true}
insertDevices{saveName = "BA_Plana", fileName = "Plana.lua", prereq = "BA_Z",
              buildTime = 0, scrap = 0, metal = 0, energy = 0,
              metalRepair = 5, energyRepair = 50, igniteOnDestruct = true}

insertDevices{saveName = "BA_Z", fileName = "Z.lua",
              buildTime = 0, scrap = 0, metal = 100, energy = 1000,
              metalRepair = 5, energyRepair = 50, igniteOnDestruct = true,
              selectEffect = "ui/hud/technology/ui_technology", tech = true}
insertDevices{saveName = "BA_PX", fileName = "PX.lua", prereq = "BA_Z",
              buildTime = 25, scrap = 5, metal = 400, energy = 3000,
              metalRepair = 250, energyRepair = 800, popCap = 8,
              buildOnGround = true, igniteOnDestruct = true}
-- 神名文字矿井：青辉石矿井的升级版（Enabled=false 只通过升级获得；Prerequisite="upgrade" 需要升级中心科技）
insertDevices{enabled = false, saveName = "BA_PX2", fileName = "PX2.lua", prereq = "upgrade",
              buildTime = 45, scrap = 5, metal = 450, energy = 5000,
              metalRepair = 400, energyRepair = 1200, popCap = 8,
              buildOnGround = true, igniteOnDestruct = true}
insertDeviceUpgrade("BA_PX", "BA_PX2", 450, 5000) -- 青辉石矿井 → 神名文字矿井：升级花费 450 矿 / 5000 电，升级时长 45 秒
insertDevices{saveName = "BA_sensei", fileName = "sensei.lua", prereq = "BA_Z",
              buildTime = 20, scrap = 5, metal = 250, energy = 1500,
              metalRepair = 50, energyRepair = 1000, popCap = 20,
              igniteOnDestruct = true}
insertDevices{saveName = "BA_Threeinone", fileName = "Threeinone.lua", prereq = "BA_Z",
              buildTime = 30, scrap = 5, metal = 1000, energy = 10000,
              metalRepair = 280, energyRepair = 3000, igniteOnDestruct = true,
              selectEffect = "ui/hud/technology/ui_technology", tech = true}
insertDevices{saveName = "BA_Millennium", fileName = "Millennium.lua", prereq = "BA_Z",
              buildTime = 30, scrap = 5, metal = 1000, energy = 10000,
              metalRepair = 280, energyRepair = 3000, igniteOnDestruct = true,
              selectEffect = "ui/hud/technology/ui_technology", tech = true}
insertDevices{saveName = "BA_Gehenna", fileName = "Gehenna.lua", prereq = "BA_Z",
              buildTime = 30, scrap = 5, metal = 600, energy = 6000,
              metalRepair = 280, energyRepair = 3000, igniteOnDestruct = true,
              selectEffect = "ui/hud/technology/ui_technology", tech = true}
insertDevices{saveName = "BA_AbydosHighSchool", fileName = "AbydosHighSchool.lua", prereq = "BA_Z",
              buildTime = 30, scrap = 5, metal = 500, energy = 5000,
              metalRepair = 280, energyRepair = 3000, igniteOnDestruct = true,
              selectEffect = "ui/hud/technology/ui_technology", tech = true}
insertDevices{saveName = "BA_SRTSchool", fileName = "SRTSchool.lua", prereq = "BA_Z",
              buildTime = 30, scrap = 5, metal = 1000, energy = 10000,
              metalRepair = 280, energyRepair = 3000, igniteOnDestruct = true,
              selectEffect = "ui/hud/technology/ui_technology", tech = true}
insertDevices{saveName = "BA_HighlanderSchool", fileName = "HighlanderSchool.lua", prereq = "BA_Z",
              buildTime = 30, scrap = 5, metal = 300, energy = 3000,
              metalRepair = 280, energyRepair = 3000, igniteOnDestruct = true,
              selectEffect = "ui/hud/technology/ui_technology", tech = true}
insertDevices{saveName = "BA_AriusSatelliteSchool", fileName = "AriusSatelliteSchool.lua", prereq = "BA_Z",
              buildTime = 30, scrap = 5, metal = 100, energy = 1000,
              metalRepair = 280, energyRepair = 3000, igniteOnDestruct = true,
              selectEffect = "ui/hud/technology/ui_technology", tech = true}



insertDevices{saveName = "BA_APbattery", fileName = "APbattery.lua", prereq = "BA_Z",
              buildTime = 20, scrap = 5, metal = 200, energy = 3000,
              metalRepair = 40, energyRepair = 600,
              metalReclaimMin = 100, metalReclaimMax = 100,
              energyReclaimMin = 1500, energyReclaimMax = 1500, popCap = 10,
              igniteOnDestruct = true}
-- AP 电池 EX：AP 电池的升级版（Enabled=false 只通过升级获得；Prerequisite="upgrade" 需要升级中心科技）
insertDevices{enabled = false, saveName = "BA_APbatteryEX", fileName = "APbatteryEX.lua", prereq = "upgrade",
              buildTime = 35, scrap = 5, metal = 375, energy = 5000,
              metalRepair = 75, energyRepair = 1000,
              metalReclaimMin = 187.5, metalReclaimMax = 187.5,
              energyReclaimMin = 2500, energyReclaimMax = 2500, popCap = 10,
              igniteOnDestruct = true}
insertDeviceUpgrade("BA_APbattery", "BA_APbatteryEX", 375, 5000) -- AP 电池 → AP 电池 EX：升级花费 375 矿 / 5000 电，升级时长 35 秒
insertDevices{saveName = "BA_PXR", fileName = "PXR.lua", prereq = "BA_Z",
              buildTime = 20, scrap = 5, metal = 300, energy = 2000,
              metalRepair = 50, energyRepair = 333.33,
              metalReclaimMin = 150, metalReclaimMax = 150,
              energyReclaimMin = 1000, energyReclaimMax = 1000, popCap = 8,
              igniteOnDestruct = true}
-- 神名文字矿仓：青辉石矿仓的升级版（Enabled=false 只通过升级获得；Prerequisite="upgrade" 需要升级中心科技）
insertDevices{enabled = false, saveName = "BA_PXR2", fileName = "PXR2.lua", prereq = "upgrade",
              buildTime = 40, scrap = 5, metal = 400, energy = 3500,
              metalRepair = 66.67, energyRepair = 583.33,
              metalReclaimMin = 200, metalReclaimMax = 200,
              energyReclaimMin = 1750, energyReclaimMax = 1750, popCap = 8,
              igniteOnDestruct = true}
insertDeviceUpgrade("BA_PXR", "BA_PXR2", 400, 3500) -- 青辉石矿仓 → 神名文字矿仓：升级花费 400 矿 / 3500 电，升级时长 40 秒
insertDevices{saveName = "UltimateSkillBook", fileName = "UltimateSkillBook.lua", prereq = "BA_Z",
              buildTime = 0.1, scrap = 1, metal = 2000, energy = 20000,
              metalRepair = 200, energyRepair = 1000, popCap = 15,
              igniteOnDestruct = true}
insertDevices{saveName = "MaterialBook", fileName = "MaterialBook.lua", prereq = "BA_Z",
              buildTime = 15, scrap = 0.1, metal = 1000, energy = 10000,
              metalRepair = 100, energyRepair = 1000,
              metalReclaimMin = 0.25, metalReclaimMax = 0.5,
              energyReclaimMin = 0.25, energyReclaimMax = 0.5, popCap = 5,
              igniteOnDestruct = true}

-- insertDevices{saveName = "KeyStone_false", fileName = "KeyStone_false.lua", prereq = "BA_Z",
--               buildTime = 0.1, scrap = 1, metal = 99999, energy = 99999,
--               metalRepair = 200, energyRepair = 1000, igniteOnDestruct = true}
-- insertDevices{enabled = false, saveName = "KeyStone", fileName = "KeyStone.lua", prereq = "BA_Z",
--               buildTime = 0.1, scrap = 1, metal = 100, energy = 1000,
--               metalRepair = 200, energyRepair = 1000, igniteOnDestruct = true}



