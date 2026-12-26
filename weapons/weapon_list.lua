-- ============================================================================
-- 武器图标批量注册（B10）：约定 sprite 名 "hud-<SaveName>-icon"、贴图 "HUD/HUD-<SaveName>"
-- 新增武器只需把 SaveName 加进下面列表，不用再抄 3 行 ButtonSprite
-- ============================================================================
local BA_WEAPON_ICON_NAMES = {
    "Mika", "Azusa", "Suzumi", "Hanako", "Nagisa", "Yuuka", "Hare", "Momoi",
    "Midori", "Hinata", "Karin", "Alice", "Kei", "Seia", "Kayoko", "Junko",
    "Iori", "Mutsuki", "Hina", "Sena", "Iroha", "Ibuki", "Shiroko", "Hoshino",
    "Serika", "Ayane", "Miyako", "Saki", "Miyu", "Niko", "Kurumi", "Otogi",
    "Hikari", "Nozomi", "Maki", "Koharu", "AzusaS", "Mari", "BA_Ui", "Reisa",
    "Atsuko", "MomoiM", "MidoriM", "AliceM", "AliceA", "AliceU", "Yuzu",
    "YuzuM", "SerikaS", "HoshinoS", "HoshinoA", "Hibiki", "Rei",
    "Hiyori", "HiyoriS", "Nonomi", "AzusaA", "MikaW", "Misaki", "Saori"
}
for index = 1, #BA_WEAPON_ICON_NAMES do
    local name = BA_WEAPON_ICON_NAMES[index]
    table.insert(Sprites,
                 ButtonSprite("hud-" .. name .. "-icon", "HUD/HUD-" .. name, nil,
                              ButtonSpriteBottom, nil, nil, path))
end

-- ============================================================================
-- 编组按钮（GroupButton）：按学院分 7 组，贴图 ui/textures/groups/Group-BA-<School>-{A,D,R,S}.png
-- 新增本学院角色只改下面 BA_GROUP_WEAPONS 对应那一行
-- ============================================================================
local BA_GROUP_SCHOOLS = { "Millennium", "Trinity", "Gehenna", "Abydos", "SRT",
                           "Highlander", "Arius" }
local BA_GROUP_WEAPONS = {
    Trinity    = { "Suzumi", "Koharu", "Mari", "Hinata", "Azusa", "AzusaS", "Hanako",
                   "BA_Ui", "Reisa", "Seia", "Nagisa", "Mika", "MikaW" },
    Millennium = { "Maki", "Yuuka", "Hare", "Momoi", "Midori", "MomoiM", "MidoriM",
                   "Yuzu", "YuzuM", "Alice", "AliceM", "AliceA", "AliceU", "Kei",
                   "Hibiki", "Rei", "Karin" },
    Gehenna     = { "Junko", "Iori", "Sena", "Kayoko", "Ibuki", "Iroha", "Iroha2",
                    "Mutsuki", "Hina", "Hina2" },
    Abydos      = { "Serika", "Serika2", "Ayane", "Shiroko", "Hoshino", "SerikaS",
                    "HoshinoS", "HoshinoA", "Nonomi" },
    SRT         = { "Miyako", "Saki", "Miyu", "Niko", "Kurumi", "Otogi" },
    Arius       = { "Atsuko", "Hiyori", "HiyoriS", "AzusaA", "Misaki", "Saori" },
    Highlander  = { "Hikari", "Nozomi" },
}
local BA_GROUP_OF = {}
for school, list in pairs(BA_GROUP_WEAPONS) do
    for index = 1, #list do
        BA_GROUP_OF[list[index]] = school
    end
end
local BA_SCHOOL_PRIORITY = {}
for index = 1, #BA_GROUP_SCHOOLS do
    BA_SCHOOL_PRIORITY[BA_GROUP_SCHOOLS[index]] = index
end
local BA_SUPPORT_OTHER = { Ayane = true, Mari = true, Seia = true, BA_Ui = true, Atsuko = true, Sena = true, Yuuka = true }
local BA_SUPPORT_BUFF = { Miyu = 1, Hikari = 2, AzusaS = 3, Kei = 4 }
local BA_MAIN_SORT_TIER = {}
local function BA_SetMainSortTier(tier, names)
    for index = 1, #names do BA_MAIN_SORT_TIER[names[index]] = tier end
end
BA_SetMainSortTier(0, { "Serika2", "Serika", "Shiroko", "Hanako", "Reisa", "Hinata", "Junko", "Suzumi", "Kurumi", "Niko", "Koharu", "Miyako", "Hiyori", "HiyoriS",
                        "Iori", "Nagisa", "Ibuki", "Maki", "SerikaS", "Hare", "Saki", "Momoi", "Azusa", "AzusaA", "Midori", "Kayoko", "Mutsuki", "Alice", "Hoshino", "Hibiki", "Yuzu", "Misaki" })
BA_SetMainSortTier(1, { "Iroha2", "Iroha", "MomoiM", "Nozomi", "MidoriM", "AliceM", "HoshinoS", "Rei", "Nonomi", "YuzuM", "Hina", "Saori" })
BA_SetMainSortTier(2, { "Hina2", "Otogi", "Mika", "MikaW", "AliceA", "AliceU", "Karin", "HoshinoA" })
for index = 1, #BA_GROUP_SCHOOLS do
    local key = BA_GROUP_SCHOOLS[index]
    local function groupFrame(state)
        return { Frames = { { texture = path .. "/ui/textures/groups/Group-BA-" .. key .. "-" .. state .. ".png", bottom = GroupButtonSpriteBottom, right = GroupButtonSpriteBottom }, }, }
    end
    table.insert(Sprites,
    {
        Name = "hud-group-ba-" .. key,
        States =
        {
            Normal = groupFrame("A"),
            Rollover = groupFrame("R"),
            Pressed = groupFrame("S"),
            Disabled = groupFrame("D"),
        },
    })
end

                          
-- ============================================================================
-- 注册一把武器（表参数版）
-- 必填：saveName
-- 可选：enabled（默认 true）/ fileName（默认 saveName..".lua"）/ prereq
--       icon（默认 "hud-"..SaveName.."-icon"）/ group（默认 "hud-group-minigun"）
--       buildTime / scrap（默认 10）/ metal / energy
--       drawBlurred（默认 true）/ maxGroup（默认 3）/ popCap（默认 1）/ canMove（默认 false）
--       before（默认 nil；写武器 SaveName 则插到该武器之前，不写则插在 20mmcannon 之后）
--       detail（默认 true = 注册 hud-detail-<SaveName>，贴图放 ui/textures/HUD/detail/HUD-Details-<SaveName>.png；写 false 可关）
-- 维修/回收统一规则：维修 = 造价/8，回收 = 0.5
-- ============================================================================
local BA_WEAPON_REPAIR_DIVISOR = 8
local BA_WEAPON_RECLAIM_VALUE = 0.5
function insertWeapons(cfg)
    local saveName = cfg.saveName
    local school = BA_GROUP_OF[saveName]
    local compatibleGroupTypes = {}
    if school then
        local peers = BA_GROUP_WEAPONS[school]
        for index = 1, #peers do
            if peers[index] ~= saveName then
                compatibleGroupTypes[#compatibleGroupTypes + 1] = peers[index]
            end
        end
    end
    local weapon = {
        Enabled = (cfg.enabled ~= false),
        ExcludeUnlockAll = cfg.excludeUnlockAll or nil,
        BA_Weapon = true,
        SaveName = saveName,
        FileName = path .. "/weapons/" .. (cfg.fileName or (saveName .. ".lua")),
        Prerequisite = cfg.prereq,
        Icon = cfg.icon or ("hud-" .. saveName .. "-icon"),
        GroupButton = cfg.group or (BA_GROUP_OF[saveName] and ("hud-group-ba-" .. BA_GROUP_OF[saveName]) or "hud-group-minigun"),
        BuildTimeComplete = cfg.buildTime,
        ScrapPeriod = cfg.scrap or 10,
        MetalCost = cfg.metal,
        EnergyCost = cfg.energy,
        MetalRepairCost = (cfg.metal or 0) / BA_WEAPON_REPAIR_DIVISOR,
        EnergyRepairCost = (cfg.energy or 0) / BA_WEAPON_REPAIR_DIVISOR,
        MetalReclaimMin = BA_WEAPON_RECLAIM_VALUE,
        MetalReclaimMax = BA_WEAPON_RECLAIM_VALUE,
        EnergyReclaimMin = BA_WEAPON_RECLAIM_VALUE,
        EnergyReclaimMax = BA_WEAPON_RECLAIM_VALUE,
        SpotterFactor = 0,
        MaxSpotterAssistance = 0.2,
        MaxUpAngle = StandardMaxUpAngle,
        BuildOnGroundOnly = false,
        DrawBlurredProjectile = (cfg.drawBlurred ~= false),
        MaxWeaponGroupSize = cfg.maxGroup or 3,
        PopulationCap = cfg.popCap or 1,
        CanMove = cfg.canMove or false,
        SelectEffect = "ui/hud/weapons/ui_weapons",
        CompatibleGroupTypes = compatibleGroupTypes,
        Upgrades = {}
    }
    if cfg.detail ~= false then
        local detailName = "hud-detail-" .. saveName
        table.insert(Sprites,
        {
            Name = detailName,
            States =
            {
                Normal = { Frames = {{ texture = path .. "/ui/textures/HUD/detail/HUD-Details-" .. saveName .. ".png", bottom = 0.9218, right = 0.748 },},},
            },
        })
        weapon.Detail = detailName
    end
    if cfg.before then
        InsertWeaponBefore(cfg.before, weapon)
    else
        InsertWeaponBehind("20mmcannon", weapon)
    end
end

function wUpgrade(eb, fw, uw, m, e, duration)
    local f = FindWeapon(fw)
    table.insert(f.Upgrades, {
        Enabled = eb,
        SaveName = uw,
        MetalCost = m,
        EnergyCost = e,
        BuildDuration = duration or 0
    })
end


-- 禁用的原版武器白名单：只保留机枪手、狙击手、等离子激光束、磁力激光、火焰束、高射炮、霰弹枪、DLC3 闪电光束炮与 EMP 束
local BA_ALLOWED_VANILLA_WEAPONS = {
    machinegun = true,
    sniper = true,
    laser = true,
    magnabeam = true,
    firebeam = true,
    flak = true,
    shotgun = true,
    lightningbeam = true,
    emp_beam = true,
}

RegisterApplyMod(function()
    for k, v in ipairs(Weapons) do
        if not Weapons.BA_PhantomMovementRules then
            v.CanMove = false
        end
        if not v.BA_Weapon then
            if not BA_ALLOWED_VANILLA_WEAPONS[v.SaveName] then
                v.Enabled = false
                v.ExcludeUnlockAll = true
            end
            if type(v.Upgrades) == "table" then
                for _, upgrade in pairs(v.Upgrades) do
                    if type(upgrade) == "table" and upgrade.SaveName and
                        not BA_ALLOWED_VANILLA_WEAPONS[upgrade.SaveName] then
                        upgrade.Enabled = false
                    end
                end
            end
        end
    end
    local w = FindWeapon("Yuuka")
    if w then w.CanMove = true end

    -- 武器栏顺序：辅助（其他增益按学院 → 价格，4 名拐按强度 美游→光→梓→凯伊）在前，主战（学院 → 小中型/大型/重型 → 价格）在后；DFL 等无学院武器排最后
    local baWeapons = {}
    local baIndices = {}
    for index = 1, #Weapons do
        local weapon = Weapons[index]
        if weapon and weapon.BA_Weapon then
            local supportGroup = nil
            if BA_SUPPORT_BUFF[weapon.SaveName] then
                supportGroup = 1
            elseif BA_SUPPORT_OTHER[weapon.SaveName] then
                supportGroup = 0
            end
            local hasMainTier = BA_MAIN_SORT_TIER[weapon.SaveName] ~= nil
            local sortClass = 2
            if supportGroup then
                sortClass = 0
            elseif hasMainTier then
                sortClass = 1
            end
            baWeapons[#baWeapons + 1] = {
                weapon = weapon,
                order = index,
                sortClass = sortClass,
                supportGroup = supportGroup or 0,
                buffRank = BA_SUPPORT_BUFF[weapon.SaveName] or 0,
                tier = BA_MAIN_SORT_TIER[weapon.SaveName] or 0,
                school = BA_SCHOOL_PRIORITY[BA_GROUP_OF[weapon.SaveName]] or 99,
                metal = weapon.MetalCost or 0
            }
            baIndices[#baIndices + 1] = index
        end
    end
    table.sort(baWeapons, function(a, b)
        if a.sortClass ~= b.sortClass then return a.sortClass < b.sortClass end
        if a.sortClass == 0 and a.supportGroup ~= b.supportGroup then return a.supportGroup < b.supportGroup end
        if a.sortClass == 0 and a.supportGroup == 1 and a.buffRank ~= b.buffRank then return a.buffRank < b.buffRank end
        if a.school ~= b.school then return a.school < b.school end
        if a.sortClass == 1 and a.tier ~= b.tier then return a.tier < b.tier end
        if a.metal ~= b.metal then return a.metal < b.metal end
        return a.order < b.order
    end)
    for index = 1, #baIndices do
        Weapons[baIndices[index]] = baWeapons[index].weapon
    end
end)




-- 守月 铃美
insertWeapons{saveName = "Suzumi", prereq = "BA_Threeinone",
              buildTime = 30, metal = 900, energy = 8000}
-- 下江 小春
insertWeapons{saveName = "Koharu", prereq = "BA_Threeinone",
              buildTime = 35, metal = 1500, energy = 14000}
-- 伊落 玛丽
insertWeapons{saveName = "Mari", prereq = "BA_Threeinone",
              buildTime = 40, metal = 1300, energy = 12000}
-- 若叶 日向
insertWeapons{saveName = "Hinata", prereq = "BA_Threeinone",
              buildTime = 35, metal = 1750, energy = 27000}
-- 白洲 梓
insertWeapons{saveName = "Azusa", prereq = "BA_Threeinone",
              buildTime = 65, metal = 2500, energy = 25000}
-- 白洲 梓（泳装）
insertWeapons{enabled = false, saveName = "AzusaS", prereq = "BA_Threeinone",
              buildTime = 90, metal = 4000, energy = 36000}

-- 浦和 花子（泳装）
insertWeapons{saveName = "Hanako", prereq = "BA_Threeinone",
              buildTime = 45, metal = 2250, energy = 20000}
-- 古关 忧
insertWeapons{saveName = "BA_Ui", fileName = "Ui.lua", prereq = "BA_Threeinone",
              buildTime = 40, metal = 900, energy = 10000}
-- 宇泽 玲纱
insertWeapons{saveName = "Reisa", prereq = "BA_Threeinone",
              buildTime = 45, metal = 2200, energy = 25000}
-- 圣娅
insertWeapons{saveName = "Seia", prereq = "BA_Threeinone",
              buildTime = 40, metal = 750, energy = 7500}
-- 桐藤 渚
insertWeapons{saveName = "Nagisa", prereq = "BA_Threeinone",
              buildTime = 40, metal = 2500, energy = 27500}
-- 圣园 未花
insertWeapons{enabled = false, saveName = "Mika", prereq = "BA_Threeinone",
              buildTime = 215, metal = 6900, energy = 69000}
-- 圣园 未花（魔女）：注册为关闭，仅在未花魔女化随机事件判定成功时由脚本 EnableWeapon 放出（仍属圣三一）
insertWeapons{enabled = false, saveName = "MikaW", prereq = "BA_Threeinone",
              buildTime = 155, metal = 7500, energy = 75000}





-- 小涂 真纪
insertWeapons{saveName = "Maki", prereq = "BA_Millennium", canMove = true,
              buildTime = 68, metal = 2300, energy = 27500}
-- 早濑 优香
insertWeapons{saveName = "Yuuka", prereq = "BA_Millennium", canMove = true,
              buildTime = 20, metal = 1000, energy = 12500}
-- 小钩 晴 
insertWeapons{saveName = "Hare", prereq = "BA_Millennium",
              buildTime = 70, metal = 2000, energy = 25000}
-- 才羽 桃井
insertWeapons{saveName = "Momoi", prereq = "BA_Millennium",
              buildTime = 70, metal = 2100, energy = 27000}
-- 才羽 绿
insertWeapons{saveName = "Midori", prereq = "BA_Millennium",
              buildTime = 70, metal = 2100, energy = 27000}

-- 桃井（女仆）
insertWeapons{enabled = false, saveName = "MomoiM", prereq = "BA_Millennium",
              buildTime = 100, metal = 3500, energy = 40000}
-- 绿（女仆）
insertWeapons{enabled = false, saveName = "MidoriM", prereq = "BA_Millennium",
              buildTime = 150, metal = 4750, energy = 40000}



-- 柚子
insertWeapons{saveName = "Yuzu", prereq = "BA_Millennium",
              buildTime = 100, metal = 3500, energy = 40000}
              
-- 柚子（女仆）
insertWeapons{enabled = false, saveName = "YuzuM", prereq = "BA_Millennium",
              buildTime = 200, metal = 5200, energy = 48000}
              


-- 天童 爱丽丝
insertWeapons{saveName = "Alice", prereq = "BA_Millennium",
              buildTime = 65, metal = 2500, energy = 20000}
-- 天童 爱丽丝（女仆）
insertWeapons{enabled = false, saveName = "AliceM", prereq = "BA_Millennium",
              buildTime = 145, metal = 5000, energy = 45000}
-- 天童 爱丽丝（临战）
insertWeapons{enabled = false, saveName = "AliceA", prereq = "BA_Millennium",
              buildTime = 240, metal = 10000, energy = 90000}

-- 天童 爱丽丝（王女）：仅由爱丽丝升级获得，40 分钟且前置装置齐备后开放升级按钮
insertWeapons{enabled = false, saveName = "AliceU", prereq = "upgrade",
              scrap = 1, buildTime = 200, metal = 1000, energy = 9000, excludeUnlockAll = true}

-- 天童 柯伊
insertWeapons{enabled = false, saveName = "Kei", prereq = "BA_Millennium",
              buildTime = 120, metal = 5000, energy = 45000}

-- 猫冢 响
insertWeapons{saveName = "Hibiki", prereq = "BA_Millennium",
              buildTime = 75, metal = 3000, energy = 30000}

-- 野正 莱依
insertWeapons{enabled = false, saveName = "Rei", prereq = "BA_Millennium",
              buildTime = 110, metal = 5400, energy = 55000}

-- 花凛
insertWeapons{enabled = false, saveName = "Karin", prereq = "BA_Millennium",
              buildTime = 230, metal = 7000, energy = 65000}

-- 淳子
insertWeapons{saveName = "Junko", prereq = "BA_Gehenna",
              buildTime = 40, metal = 1350, energy = 12000}
-- 伊织
insertWeapons{saveName = "Iori", prereq = "BA_Gehenna",
              buildTime = 50, metal = 2200, energy = 18500}
-- 濑名
insertWeapons{saveName = "Sena", prereq = "BA_Gehenna",
              buildTime = 25, metal = 2400, energy = 24000}
-- 佳代子
insertWeapons{saveName = "Kayoko", prereq = "BA_Gehenna",
              buildTime = 60, metal = 3500, energy = 32000}
-- 伊吹
insertWeapons{saveName = "Ibuki", prereq = "BA_Gehenna",
              buildTime = 55, metal = 2500, energy = 25000}
-- 伊吕波
insertWeapons{enabled = false, saveName = "Iroha", prereq = "BA_Gehenna",
              buildTime = 60, metal = 3800, energy = 38000}
insertWeapons{enabled = false, saveName = "Iroha2", fileName = "Iroha2.lua",
              prereq = "", icon = "hud-Iroha-icon", scrap = 0.04,
              buildTime = 0.04, metal = 0, energy = 0, excludeUnlockAll = true}
-- 睦月
insertWeapons{saveName = "Mutsuki", prereq = "BA_Gehenna",
              buildTime = 65, metal = 2500, energy = 25000}
-- 日奈
insertWeapons{enabled = false, saveName = "Hina", prereq = "BA_Gehenna",
              buildTime = 140, metal = 5500, energy = 50000}
-- 日奈 演出
insertWeapons{enabled = false, saveName = "Hina2", fileName = "Hina2.lua",
              prereq = "", icon = "hud-Hina-icon", scrap = 0.04,
              buildTime = 0.04, metal = 0, energy = 0, excludeUnlockAll = true}




-- 芹香
insertWeapons{saveName = "Serika", prereq = "BA_AbydosHighSchool",
              buildTime = 30, metal = 800, energy = 6000}
insertWeapons{enabled = false, saveName = "Serika2", fileName = "Serika2.lua",
              prereq = "", icon = "hud-Serika-icon", scrap = 0.04,
              buildTime = 0.04, metal = 0, energy = 0, excludeUnlockAll = true}
-- 绫音
insertWeapons{saveName = "Ayane", prereq = "BA_AbydosHighSchool",
              buildTime = 22, metal = 1000, energy = 9000}
-- 白子
insertWeapons{saveName = "Shiroko", prereq = "BA_AbydosHighSchool",
              buildTime = 50, metal = 1760, energy = 22000}
-- 星野
insertWeapons{saveName = "Hoshino", prereq = "BA_AbydosHighSchool",
              buildTime = 60, metal = 2000, energy = 22000}

-- 芹香（泳装）
insertWeapons{saveName = "SerikaS", prereq = "BA_AbydosHighSchool",
              buildTime = 45, metal = 2500, energy = 20000}

-- 星野（泳装）
insertWeapons{enabled = false, saveName = "HoshinoS", prereq = "BA_AbydosHighSchool",
              buildTime = 155.25, metal = 5000, energy = 55000}

-- 星野（临战）
insertWeapons{enabled = false, saveName = "HoshinoA", prereq = "BA_AbydosHighSchool",
              scrap = 12, buildTime = 220, metal = 8000, energy = 88000}

-- 十六夜 野宫
insertWeapons{enabled = false, saveName = "Nonomi", prereq = "BA_AbydosHighSchool",
              buildTime = 90, metal = 5200, energy = 48000}






-- 宫子
insertWeapons{saveName = "Miyako", prereq = "BA_SRTSchool",
              buildTime = 40, metal = 1500, energy = 15000}
-- 咲
insertWeapons{saveName = "Saki", prereq = "BA_SRTSchool",
              buildTime = 70, metal = 3200, energy = 35000}
-- 美游
insertWeapons{saveName = "Miyu", prereq = "BA_SRTSchool",
              buildTime = 50, metal = 2500, energy = 25000}

-- 妮可
insertWeapons{saveName = "Niko", prereq = "BA_SRTSchool",
              buildTime = 50, metal = 2100, energy = 25000}
-- 胡桃
insertWeapons{saveName = "Kurumi", prereq = "BA_SRTSchool",
              buildTime = 40, metal = 2000, energy = 25000}
-- 音葵
insertWeapons{enabled = false, saveName = "Otogi", prereq = "BA_SRTSchool",
              buildTime = 220, metal = 7000, energy = 60000}





-- 光
insertWeapons{saveName = "Hikari", prereq = "BA_HighlanderSchool",
              buildTime = 75, metal = 3000, energy = 27000}
-- 望
insertWeapons{enabled = false, saveName = "Nozomi", prereq = "BA_HighlanderSchool",
              buildTime = 220, metal = 5500, energy = 55000}
              
              
-- 亚津子
insertWeapons{saveName = "Atsuko", prereq = "BA_AriusSatelliteSchool",
              buildTime = 30, metal = 1250, energy = 20000}

-- 樋永 日和（插在亚津子前面）
insertWeapons{saveName = "Hiyori", prereq = "BA_AriusSatelliteSchool", before = "Atsuko",
              buildTime = 25.5, metal = 1000, energy = 12000, scrap = 5}
-- 樋永 日和（泳装）：由常服升级而来，不可直接建造
insertWeapons{enabled = false, saveName = "HiyoriS", prereq = "upgrade", before = "Atsuko",
              buildTime = 21.25, metal = 1200, energy = 15000, scrap = 6, excludeUnlockAll = true}
-- 白洲 梓（阿里乌斯）：注册为关闭，仅在梓叛变随机事件成功后由脚本 EnableWeapon 放出（造价较原梓 +50%，对应强化子弹）
insertWeapons{enabled = false, saveName = "AzusaA", prereq = "BA_AriusSatelliteSchool", before = "Atsuko",
              buildTime = 65, metal = 3750, energy = 37500}
insertWeapons{saveName = "Misaki", prereq = "BA_AriusSatelliteSchool", before = "Hiyori",
              buildTime = 65, metal = 3500, energy = 37700}
insertWeapons{enabled = false, saveName = "Saori", prereq = "BA_AriusSatelliteSchool", before = "Atsuko",
              buildTime = 100, metal = 4800, energy = 49000}
              


        


wUpgrade(false, "Hina", "Hina2", 0, 0)
wUpgrade(false, "Hina2", "Hina", 0, 0)

wUpgrade(false, "Iroha", "Iroha2", 0, 0)
wUpgrade(false, "Iroha2", "Iroha", 0, 0)

wUpgrade(false, "Serika", "Serika2", 0, 0)
wUpgrade(false, "Serika2", "Serika", 0, 0)

wUpgrade(true, "Hiyori", "HiyoriS", 1200, 15000, 21.25)

wUpgrade(false, "Alice", "AliceU", 1000, 9000, 200)

-- 防御激光
insertWeapons{saveName = "DFL", fileName = "DFL.lua", icon = "hud-beamlaser-icon",
              scrap = 3, buildTime = 25, metal = 300, energy = 3000, popCap = 2}

RegisterApplyMod(function()
    local w = FindWeapon("missile")
    if w then w.PopulationCap = 3 end
    local w = FindWeapon("missileinv")
    if w then w.PopulationCap = 3 end
    local w = FindWeapon("missile2")
    if w then w.PopulationCap = 1 end
    local w = FindWeapon("missile2inv")
    if w then w.PopulationCap = 1 end
end)
