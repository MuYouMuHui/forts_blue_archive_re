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

--[[
    插入新装置
    saveName 保存名称
    fileName 文件名称 从weapons文件夹开始索引
    prerequisite 所需科技
    icon icon图标
    btc 构建时间
    sp 回收时间
    mc 所需金属
    ec 所需电力
    mrc 维修所需金属
    erc 维修所需电力
    mrm 回收最小金属
    mra 回收最大金属
    erm 回收最小电力
    era 回收最大电力
    pc 最大建造数量
    bogo BuildOnGroundOnly
    ipod IgnitePlatformOnDestruct
    se 选中效果（装置和科技的选中音效不一样）
    tech 分类到科技栏

]]
function insertDevices(enabled, saveName, fileName, prerequisite, icon, btc, sp,
                       mc, ec, mrc, erc, mrm, mra, erm, era, pc, bogo, ipod, se,
                       tech)
    table.insert(Devices, IndexOfDevice("mine"), {
        Enabled = enabled,
        SaveName = saveName,
        FileName = path .. "/devices/" .. fileName,
        Prerequisite = prerequisite,
        Icon = icon,
        BuildTimeComplete = btc, -- 建造时长
        ScrapPeriod = sp,
        MetalCost = mc, -- 建造所需矿
        EnergyCost = ec, -- 建造所需电
        MetalRepairCost = mrc,
        EnergyRepairCost = erc,
        MetalReclaimMin = mrm,
        MetalReclaimMax = mra,
        EnergyReclaimMin = erm,
        EnergyReclaimMax = era,
        PopulationCap = pc, -- 建造上限
        MaxUpAngle = StandardMaxUpAngle,
        BuildOnGroundOnly = bogo,
        IgnitePlatformOnDestruct = ipod,
        SelectEffect = se,
        Tech = tech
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

insertDevices(true, "BA_Arona", "Arona.lua", "BA_Z", "hud-BA_Arona-icon", 0, 0, 0, 0,5, 50, 0.5, 0.5, 0.5, 0.5, 1, false, true,"ui/hud/devices/ui_devices", false)
insertDevices(true, "BA_Plana", "Plana.lua", "BA_Z", "hud-BA_Plana-icon", 0, 0, 0, 0,5, 50, 0.5, 0.5, 0.5, 0.5, 1, false, true,"ui/hud/devices/ui_devices", false)

insertDevices(true, "BA_Z", "Z.lua", nil, "hud-BA_Z-icon", 0, 0, 100, 1000,5, 50, 0.5, 0.5, 0.5, 0.5, 1, false, true,"ui/hud/technology/ui_technology", true)
insertDevices(true, "BA_PX", "PX.lua", "BA_Z", "hud-BA_PX-icon", 25, 5, 400, 3000,250, 800, 0.5, 0.5, 0.5, 0.5, 8, true, true,"ui/hud/devices/ui_devices", false)
-- 神名文字矿井：青辉石矿井的升级版（Enabled=false 只通过升级获得；Prerequisite="upgrade" 需要升级中心科技）
insertDevices(false, "BA_PX2", "PX2.lua", "upgrade", "hud-BA_PX2-icon", 45, 5, 450, 5000, 400, 1200, 0.5, 0.5, 0.5, 0.5, 8, true, true,"ui/hud/devices/ui_devices", false)
insertDeviceUpgrade("BA_PX", "BA_PX2", 450, 5000) -- 青辉石矿井 → 神名文字矿井：升级花费 450 矿 / 5000 电，升级时长 45 秒
insertDevices(true, "BA_sensei", "sensei.lua", "BA_Z", "hud-BA_sensei-icon", 20, 5, 250, 1500,50, 1000, 0.5, 0.5, 0.5, 0.5, 20, false, true,"ui/hud/devices/ui_devices", false)
insertDevices(true, "BA_Threeinone", "Threeinone.lua", "BA_Z", "hud-BA_Threeinone-icon", 30, 5, 1000, 10000,280, 3000, 0.5, 0.5, 0.5, 0.5, 1, false, true,"ui/hud/technology/ui_technology", true)
insertDevices(true, "BA_Millennium", "Millennium.lua", "BA_Z", "hud-BA_Millennium-icon", 30, 5, 1000, 10000,280, 3000, 0.5, 0.5, 0.5, 0.5, 1, false, true,"ui/hud/technology/ui_technology", true)
insertDevices(true, "BA_Gehenna", "Gehenna.lua", "BA_Z", "hud-BA_Gehenna-icon", 30, 5, 600, 6000,280, 3000, 0.5, 0.5, 0.5, 0.5, 1, false, true,"ui/hud/technology/ui_technology", true)
insertDevices(true, "BA_AbydosHighSchool", "AbydosHighSchool.lua", "BA_Z", "hud-BA_AbydosHighSchool-icon", 30, 5, 500, 5000,280, 3000, 0.5, 0.5, 0.5, 0.5, 1, false, true,"ui/hud/technology/ui_technology", true)
insertDevices(true, "BA_SRTSchool", "SRTSchool.lua", "BA_Z", "hud-BA_SRTSchool-icon", 30, 5, 1000, 10000,280, 3000, 0.5, 0.5, 0.5, 0.5, 1, false, true,"ui/hud/technology/ui_technology", true)
insertDevices(true, "BA_HighlanderSchool", "HighlanderSchool.lua", "BA_Z", "hud-BA_HighlanderSchool-icon", 30, 5, 300, 3000,280, 3000, 0.5, 0.5, 0.5, 0.5, 1, false, true,"ui/hud/technology/ui_technology", true)
insertDevices(true, "BA_AriusSatelliteSchool", "AriusSatelliteSchool.lua", "BA_Z", "hud-BA_AriusSatelliteSchool-icon", 30, 5, 100, 1000,280, 3000, 0.5, 0.5, 0.5, 0.5, 1, false, true,"ui/hud/technology/ui_technology", true)



insertDevices(true, "BA_APbattery", "APbattery.lua", "BA_Z", "hud-BA_APbattery-icon", 20, 5, 200, 3000, 40, 600, 100, 100, 1500, 1500, 10, false, true,"ui/hud/devices/ui_devices", false)
-- AP 电池 EX：AP 电池的升级版（Enabled=false 只通过升级获得；Prerequisite="upgrade" 需要升级中心科技）
insertDevices(false, "BA_APbatteryEX", "APbatteryEX.lua", "upgrade", "hud-BA_APbatteryEX-icon", 35, 5, 375, 5000, 75, 1000, 187.5, 187.5, 2500, 2500, 10, false, true,"ui/hud/devices/ui_devices", false)
insertDeviceUpgrade("BA_APbattery", "BA_APbatteryEX", 375, 5000) -- AP 电池 → AP 电池 EX：升级花费 375 矿 / 5000 电，升级时长 35 秒
insertDevices(true, "BA_PXR", "PXR.lua", "BA_Z", "hud-BA_PXR-icon", 20, 5, 300, 2000, 50, 333.33, 150, 150, 1000, 1000, 8, false, true,"ui/hud/devices/ui_devices", false)
-- 神名文字矿仓：青辉石矿仓的升级版（Enabled=false 只通过升级获得；Prerequisite="upgrade" 需要升级中心科技）
insertDevices(false, "BA_PXR2", "PXR2.lua", "upgrade", "hud-BA_PXR2-icon", 40, 5, 400, 3500, 66.67, 583.33, 200, 200, 1750, 1750, 8, false, true,"ui/hud/devices/ui_devices", false)
insertDeviceUpgrade("BA_PXR", "BA_PXR2", 400, 3500) -- 青辉石矿仓 → 神名文字矿仓：升级花费 400 矿 / 3500 电，升级时长 40 秒
insertDevices(true, "UltimateSkillBook", "UltimateSkillBook.lua", "BA_Z", "hud-UltimateSkillBook-icon", 0.1, 1, 2000, 20000,200, 1000, 0.5, 0.5, 0.5, 0.5, 15, false, true,"ui/hud/devices/ui_devices", false)
insertDevices(true, "MaterialBook", "MaterialBook.lua", "BA_Z", "hud-MaterialBook-icon", 15, 0.1, 1000, 10000, 100, 1000, 0.25, 0.5, 0.25, 0.5, 5, false, true,"ui/hud/devices/ui_devices", false)

-- insertDevices(true, "KeyStone_false", "KeyStone_false.lua", "BA_Z", "hud-KeyStone-icon", 0.1, 1, 99999,99999,200, 1000, 0.5, 0.5, 0.5, 0.5, 1, false, true,"ui/hud/devices/ui_devices", false)
-- insertDevices(false, "KeyStone", "KeyStone.lua", "BA_Z", "hud-KeyStone-icon", 0.1, 1, 100, 1000,200, 1000, 0.5, 0.5, 0.5, 0.5, 1, false, true,"ui/hud/devices/ui_devices", false)



