dofile("scripts/forts.lua")
dofile(path .. "/Utils.lua")
dofile(path .. "/stringsUTF8.lua")
dofile(path .. "/stringsUTF16.lua")
dofile(path .. "/scripts/EventHandler.lua")
dofile(path .. "/scripts/DynamicUI.lua")
dofile(path .. "/scripts/MSFClient.lua")
local FORCE_OBSERVER_MODE = false -- 调试时强制使用观察者COST界面的开关
local DEBUG_COST = false -- 调试时额外增加COST恢复和上限的开关
local MAX_COST_BARS = 10 -- 本地COST充能条最大显示数量
local BAR_WIDTH = 35 -- 单个COST充能条宽度
local BAR_HEIGHT = 18 -- 单个COST充能条高度
local BAR_GAP = 4 -- 相邻COST充能条间距
local RELOAD_PENALTY_SECONDS = 1 -- COST不足或眩晕后的装填惩罚延迟秒数
local BURST_FIRE_GAP_FRAMES = 50 -- 连发武器（RoundsEachBurst>1）：同一次开火后续发数在此帧窗口内视为同一发
local FireAnimationState = {} -- 本地角色立绘动画状态表
local CostBarBgNames = {} -- 本地COST背景条控件名称表
local CostBarFgNames = {} -- 本地COST前景条控件名称表
local CostBarCurrentWidths = {} -- 本地COST条当前显示宽度表
local ObsBarBgNames = {} -- 观察者各队伍COST背景条名称表
local ObsBarFgNames = {} -- 观察者各队伍COST前景条名称表
local ObsTeamIds = {} -- 当前战斗实际存在的观察者队伍列表
local CostBarVisible = false -- 本地COST条当前是否可见
local PopupHidden = false -- 本地启动提示是否已经隐藏
local CharacterDeathShown = {} -- 本地防止同一设备删除和摧毁事件重复播放死亡特效的记录
local displayCostLast = 0 -- 本地COST平滑显示值
local LocalTeamIdBA = 0 -- 当前实例本地队伍ID缓存
local IsObserver = false -- 当前实例是否使用观察者COST界面
Disable_ANIMATION = false -- 全局角色立绘动画禁用开关
-- 设置项默认值（原 SettingsUI.lua 迁移而来，交由 _MSF 框架管理）
BA_PERFORMANCE_MODE = "normal" -- "fast", "normal", "quality"
BA_UPDATE_RATE = 5 -- "fast 10", "normal 5", "quality 2"
BA_ANIMATION_ENABLED = true -- COST动画开关
BA_STREAMER_MODE = false -- 主播模式开关
BA_COST_POSITION = Vec3(670, 460, 0) -- 默认COST充能条位置
BA_MSF_REGISTERED = false -- _MSF 设置注册幂等标记（本地）
language = "Chinese" -- 当前实例界面语言
obsUIvisible = true -- 观察者COST面板显示开关
timerate = 1 -- COST每秒恢复倍率
BA_MUSIC = {
    enabled = false, -- 总开关：false 则完全不碰原版音乐
    forceSwitch = false, -- true = 注入后立刻切到新曲（会砍掉原版 Intro）
    silence = 0, -- 覆盖曲间静默秒数（原版 30）；0 = 一首接一首
    fadeOut = 2, -- 状态切换时旧曲淡出秒数
    fadeIn = 4, -- 状态切换时新曲淡入秒数
    states = { -- 固定单曲状态
        Intro = "", -- 留空 = 保留原版 Intro
        ReactorLow = "mods/BlueArchive/effects/Music/ReactorLow_REAoharu",
        Win = "mods/BlueArchive/effects/Music/Win_PartyTime",
        Lose = "mods/BlueArchive/effects/Music/Lose_FadeOut",
    },
    pools = { -- 随机池：每次进该状态随机挑一首
        Idle = {
            "mods/BlueArchive/effects/Music/Idle_StepByStep",
            "mods/BlueArchive/effects/Music/Idle_ConstantModerato",
            "mods/BlueArchive/effects/Music/Idle_LovelyPicnic",
            "mods/BlueArchive/effects/Music/Idle_FutureLab",
        },
        Intense = {
            "mods/BlueArchive/effects/Music/Intense_MechanicalJungle",
            "mods/BlueArchive/effects/Music/Intense_ARES",
            "mods/BlueArchive/effects/Music/Intense_TechNTech",
            "mods/BlueArchive/effects/Music/Intense_Accelerator",
        },
    },
} -- 背景音乐替换配置
BA_MUSIC_STATES = { "Intro", "ReactorLow", "Win", "Lose" } -- 固定单曲状态
BA_MUSIC_POOLS = { "Idle", "Intense" } -- 随机池状态
STUData = {
    "Mika", "Azusa", "Suzumi", "Hanako", "Nagisa", "Yuuka", "Hare", "Momoi",
    "Midori", "Hinata", "Karin", "Alice", "Kei", "Seia", "Kayoko", "Junko",
    "Iori", "Mutsuki", "Hina", "Sena", "Iroha", "Ibuki", "Shiroko", "Hoshino",
    "Serika", "Ayane", "Miyako", "Saki", "Miyu", "Niko", "Kurumi", "Otogi",
    "Hikari", "Nozomi", "Maki", "Koharu", "AzusaS", "Mari", "BA_Ui", "Reisa",
    "Atsuko", "Yuzu", "YuzuM", "SerikaS", "HoshinoS", "HoshinoA", "AliceA",
    "AliceU","Hibiki","Rei","Nonomi"
} -- 全部角色武器SaveName列表
costgeneratedevices = {
    BA_Z = 0.10,
    KeyStone = 0.3,
} -- 非学生类装置提供的固定COST每秒恢复量（学院科技改为学生倍率，奥秘之书改为总倍率，精通证书改为倍率扣减）
coststoredevices = {
    BA_Z = 10,
    MaterialBook = -1,
    UltimateSkillBook = 0.2,
    KeyStone = 10,
 } -- 各装置提供的COST上限

-- ==================== COST 恢复曲线（2026-12-16） ====================
-- 学生武器基础 COST/s：小型 0.02 / 中型 0.04 / 大型 0.06 / 重型 0.08；辅助 0.02，4 个拐单独覆盖；DFL 不产出
local BA_COST_WEAPON_CLASSES = {
    { rate = 0.02, names = { "Serika2", "Serika", "Shiroko", "Hanako", "Reisa", "Hinata", "Junko", "Suzumi", "Kurumi", "Niko", "Koharu", "Miyako", "Hiyori", "HiyoriS" } },
    { rate = 0.04, names = { "Iori", "Nagisa", "Ibuki", "Maki", "SerikaS", "Hare", "Saki", "Momoi", "Azusa", "Midori", "Kayoko", "Mutsuki", "Alice", "Hoshino", "Hibiki", "Yuzu" } },
    { rate = 0.06, names = { "Iroha2", "Iroha", "MomoiM", "Nozomi", "MidoriM", "AliceM", "HoshinoS", "Rei", "Nonomi", "YuzuM" } },
    { rate = 0.08, names = { "Hina2", "Otogi", "Mika", "AliceA", "Hina", "AliceU", "Karin", "HoshinoA" } },
    { rate = 0.01, names = { "Ayane", "Mari", "Seia", "Miyu", "BA_Ui", "Atsuko", "Sena", "Yuuka", "Kei", "Hikari", "AzusaS" } },
}
local BA_COST_SUPPORT_OVERRIDES = { Miyu = 0.02, Kei = 0.05, Hikari = 0.04, AzusaS = 0.03 }
local BA_COST_WEAPON_SCHOOLS = {
    BA_Millennium = { "Maki", "Yuuka", "Hare", "Momoi", "Midori", "MomoiM", "MidoriM", "Yuzu", "YuzuM", "Alice", "AliceM", "AliceA", "AliceU", "Kei", "Hibiki", "Rei", "Karin" },
    BA_Threeinone = { "Suzumi", "Koharu", "Mari", "Hinata", "Azusa", "AzusaS", "Hanako", "BA_Ui", "Reisa", "Seia", "Nagisa", "Mika" },
    BA_Gehenna = { "Junko", "Iori", "Sena", "Kayoko", "Ibuki", "Iroha", "Iroha2", "Mutsuki", "Hina", "Hina2" },
    BA_AbydosHighSchool = { "Serika", "Serika2", "Ayane", "Shiroko", "Hoshino", "SerikaS", "HoshinoS", "HoshinoA", "Nonomi" },
    BA_SRTSchool = { "Miyako", "Saki", "Miyu", "Niko", "Kurumi", "Otogi" },
    BA_HighlanderSchool = { "Hikari", "Nozomi" },
    BA_AriusSatelliteSchool = { "Atsuko", "Hiyori", "HiyoriS" },
}
local BA_COST_TECH_MULTIPLIER = {
    BA_Millennium = 1.2,
    BA_Threeinone = 1.2,
    BA_Gehenna = 1.2,
    BA_AbydosHighSchool = 1.1,
    BA_SRTSchool = 1.1,
    BA_HighlanderSchool = 1.0,
    BA_AriusSatelliteSchool = 1.0,
}
local BA_WEAPON_COST_BASE = {}
local BA_WEAPON_COST_SCHOOL = {}
for index = 1, #BA_COST_WEAPON_CLASSES do
    local group = BA_COST_WEAPON_CLASSES[index]
    for _, name in ipairs(group.names) do BA_WEAPON_COST_BASE[name] = group.rate end
end
for name, rate in pairs(BA_COST_SUPPORT_OVERRIDES) do BA_WEAPON_COST_BASE[name] = rate end
for school, names in pairs(BA_COST_WEAPON_SCHOOLS) do
    for _, name in ipairs(names) do BA_WEAPON_COST_SCHOOL[name] = school end
end
costweapons = {
    Mika = 7,
    Azusa = 5,
    Suzumi = 2,
    Hanako = 2,
    Nagisa = 2,
    Yuuka = 4,
    Hare = 4,
    Momoi = 4,
    Midori = 4,
    Hinata = 3,
    Karin = 7,
    Alice = 2,
    Kei = 5,
    Seia = 2,
    Kayoko = 6,
    Junko = 5,
    Iori = 3,
    Mutsuki = 4,
    Hina = 5,
    Sena = 1,
    Iroha = 4,
    Ibuki = 3,
    Shiroko = 2,
    Hoshino = 3,
    Serika = 2,
    Ayane = 1,
    Miyako = 5,
    Saki = 4,
    Miyu = 3,
    Niko = 3,
    Kurumi = 2,
    Otogi = 4,
    Hikari = 3,
    Nozomi = 4,
    Maki = 3,
    Koharu = 3,
    AzusaS = 4,
    Mari = 2,
    BA_Ui = 3,
    Reisa = 3,
    Atsuko = 3,
    MomoiM = 4,
    MidoriM = 5,
    AliceM = 4,
    Yuzu = 4,
    YuzuM = 6,
    SerikaS = 4,
    HoshinoS = 5,
    HoshinoA = 7,
    AliceA = 8,
    AliceU = 10,
    Hibiki = 4,
    Rei = 4,
    Hiyori = 0.5,
    HiyoriS = 1,
    Nonomi = 5,

} -- 各角色武器一次主开火需要消耗的COST
local OrbitalProjectileSaveNames = {
    BA_Ayane2 = true,
    BA_Nagisa2 = true,
    BA_Saki2 = true,
    BA_Hinata2 = true,
    BA_Nozomi2 = true,
    BA_Momoi_s = true,
    BA_Midori_s = true,
    BA_Mutsuki = true,
    BA_Yuuka2 = true
} -- 需要记录完整队伍归属的轨道或命中特殊射弹集合

-- 对外 API（勿删）：局内被外部脚本/扩展调用，用于动态增删 COST 恢复/上限装置配置，
-- 解决「局内删掉 COST 装置后出现状态残留」的问题。本模组内可能 0 引用，不能当死代码清理。
function addCGD(saveName, value) -- 动态加入或覆盖一个COST恢复装置配置
    costgeneratedevices[saveName] = value
end
function addCSD(saveName, value) -- 动态加入或覆盖一个COST上限装置配置
    coststoredevices[saveName] = value
end
function remCGD(saveName) -- 动态移除一个COST恢复装置配置
    costgeneratedevices[saveName] = nil
end
function remCSD(saveName) -- 动态移除一个COST上限装置配置
    coststoredevices[saveName] = nil
end
function startmusic() -- 播放进入战斗时的开场「Blue Archive」喊声（与 BA_MUSIC 的 BGM 开关无关）
    StartStream("mods/BlueArchive/effects/StartMusic", 1)
end
function teamaaddbcost(teamId, delta) -- 按当前上限安全增加或扣减指定队伍COST
    local oldValue = data.cost[teamId] or 0 -- 修改前的队伍COST
    local limit = data.costlimit[teamId] or 0 -- 当前队伍COST上限
    local newValue = oldValue + delta -- 本次修改后的候选COST
    if limit <= 0 then
        newValue = 0
    elseif newValue > limit then
        newValue = limit
    end
    if newValue < 0 then newValue = 0 end
    data.cost[teamId] = newValue
end
function teamaaddbcostlimit(teamId, delta) -- 增加或减少指定队伍COST上限并立即重新钳制当前COST
    data.costlimit[teamId] = (data.costlimit[teamId] or 0) + delta
    local limit = data.costlimit[teamId] -- 修改后的队伍COST上限
    if limit <= 0 then
        data.cost[teamId] = 0
    elseif (data.cost[teamId] or 0) > limit then
        data.cost[teamId] = limit
    end
end
function teamaaddbcostrate(teamId, delta) -- 增加或减少指定队伍每秒COST恢复速度
    data.costrate[teamId] = (data.costrate[teamId] or 0) + delta
end
function BA_GetActualTeamIds() -- 枚举当前战斗中实际存在的全部正数队伍ID并按数值排序
    local result = {} -- 保存实际存在的正数队伍ID
    local count = GetTeamCount() -- 当前战斗队伍槽数量
    for index = 0, count - 1 do -- 循环变量用于按确定范围遍历当前数据
        local teamId = GetTeamId(index) -- 当前索引对应的完整队伍ID
        if teamId and teamId > 0 then table.insert(result, teamId) end
    end
    table.sort(result)
    return result
end
function Cost_EnsureTeam(teamId) -- 确保指定队伍拥有完整COST共享状态
    if not teamId or teamId <= 0 then return end
    if data.cost[teamId] == nil then data.cost[teamId] = 0 end
    if data.costrate[teamId] == nil then data.costrate[teamId] = 0 end
    if data.costlimit[teamId] == nil then data.costlimit[teamId] = 0 end
end
local BA_COMMANDER_COST_MULTIPLIERS = {
    ["commander-bpo-scattershot"] = 0.8,
    ["commander-cf-buster"] = 0.8,
    ["commander-da-builder"] = 0.8,
    ["commander-da-speed-demon"] = 0.8,
    ["commander-fb-fulminator"] = 0.8,
    ["commander-bpo-seep"] = 1,
    ["commander-cf-moonshine"] = 1,
    ["commander-da-overclocker"] = 1,
    ["commander-iba-miser"] = 1,
    ["commander-ee-fireman"] = 1,
    ["commander-ee-heavy-weapons"] = 1,
    ["commander-bpo-shockenaugh"] = 1.25,
    ["commander-ee-marksman"] = 1.25,
    ["commander-iba-spy"] = 1.25,
    ["commander-iba-turtle"] = 1.25,
    ["commander-cf-phantom"] = 1.5,
} -- 各指挥官对全队 COST 恢复速度的倍率（只作用于恢复速度，不改上限）
function BA_CommanderCostMultiplierSet(teamIdArg, commanderKeyArg) -- 供指挥官脚本通过 CallScript 上报当前指挥官
    local targetTeam = tonumber(teamIdArg) or 0
    if targetTeam <= 0 then return 0 end
    local multiplier = BA_COMMANDER_COST_MULTIPLIERS[tostring(commanderKeyArg or "")]
    if multiplier == nil then return 0 end
    data.commanderCostMultiplier = data.commanderCostMultiplier or {}
    data.commanderCostMultiplier[targetTeam % (MAX_SIDES or 100)] = multiplier
    return 1
end
function Cost_ComputeTeamTotals() -- 按当前世界设备计算各队 COST 恢复速度与上限
    local totals = {}
    local teams = BA_GetActualTeamIds()
    for index = 1, #teams do
        totals[teams[index]] = {
            rate = 0,
            limit = 0,
            staticPositive = 0,
            staticNegative = 0,
            weaponBaseBySchool = {},
            techs = {},
            books = 0,
            materialBooks = 0
        }
    end
    local deviceCount = GetTotalDeviceCount()
    for index = 0, deviceCount - 1 do
        local deviceId = GetTotalDeviceId(index)
        if deviceId and deviceId > 0 and DeviceExists(deviceId) and not IsDummy(deviceId) then
            local teamId = GetDeviceTeamIdActual(deviceId)
            local total = totals[teamId]
            if total then
                local saveName = GetDeviceType(deviceId)
                local limitValue = coststoredevices[saveName]
                if limitValue then total.limit = total.limit + limitValue end
                if BA_COST_TECH_MULTIPLIER[saveName] ~= nil then total.techs[saveName] = true end
                if saveName == "UltimateSkillBook" then total.books = total.books + 1 end
                if saveName == "MaterialBook" then total.materialBooks = total.materialBooks + 1 end
                local baseRate = BA_WEAPON_COST_BASE[saveName]
                if baseRate then
                    local school = BA_WEAPON_COST_SCHOOL[saveName]
                    total.weaponBaseBySchool[school] = (total.weaponBaseBySchool[school] or 0) + baseRate
                end
                local staticRate = costgeneratedevices[saveName]
                if staticRate then
                    if staticRate >= 0 then
                        total.staticPositive = total.staticPositive + staticRate
                    else
                        total.staticNegative = total.staticNegative + staticRate
                    end
                end
            end
        end
    end
    for teamId, total in pairs(totals) do
        local studentRate = 0
        for school, base in pairs(total.weaponBaseBySchool) do
            local multiplier = 1
            if school and total.techs[school] then multiplier = BA_COST_TECH_MULTIPLIER[school] or 1 end
            studentRate = studentRate + base * multiplier
        end
        local bookMultiplier = math.max(0, math.min(2.2, 1 + 0.08 * total.books - 0.15 * total.materialBooks))
        local commanderMultiplier = 1
        if data.commanderCostMultiplier then
            commanderMultiplier = data.commanderCostMultiplier[teamId % (MAX_SIDES or 100)] or 1
        end
        total.rate = ((total.staticPositive + studentRate) * bookMultiplier + total.staticNegative) * commanderMultiplier
    end
    return totals
end
function Cost_RefreshAllTeams() -- 将最新计算值以差量同步到每队COST速率/上限（保留外部加成）
    data.costComputedRate = data.costComputedRate or {}
    data.costComputedLimit = data.costComputedLimit or {}
    local totals = Cost_ComputeTeamTotals()
    local teams = BA_GetActualTeamIds()
    for index = 1, #teams do
        local teamId = teams[index]
        Cost_EnsureTeam(teamId)
        local total = totals[teamId] or { rate = 0, limit = 0 }
        local oldRate = data.costComputedRate[teamId] or 0
        if total.rate ~= oldRate then
            teamaaddbcostrate(teamId, total.rate - oldRate)
            data.costComputedRate[teamId] = total.rate
        end
        local oldLimit = data.costComputedLimit[teamId] or 0
        if total.limit ~= oldLimit then
            teamaaddbcostlimit(teamId, total.limit - oldLimit)
            data.costComputedLimit[teamId] = total.limit
        end
    end
end
function Cost_DetachContributor(deviceId) -- 按设备ID幂等移除一个COST生产或存储贡献
    if not deviceId then return false end
    if data.costContributors[deviceId] then
        data.costContributors[deviceId] = nil
        Cost_RefreshAllTeams()
        return true
    end
    return false
end
function Cost_AttachContributor(deviceId, teamId, saveName) -- 按当前真实设备ID登记一个COST生产或存储贡献并立即刷新队伍曲线
    if not deviceId or deviceId <= 0 or not teamId or teamId <= 0 then
        return false
    end
    if DeviceExists(deviceId) and IsDummy(deviceId) then return false end
    data.costContributors[deviceId] = { teamId = teamId, saveName = saveName }
    Cost_RefreshAllTeams()
    return true
end
function Cost_RebuildContributors() -- 新战斗开始时从世界真实设备重新建立COST贡献表
    data.cost = {} -- 重建后的各队伍当前COST表
    data.costrate = {} -- 重建后的各队伍COST恢复速度表
    data.costlimit = {} -- 重建后的各队伍COST上限表
    data.costContributors = {} -- 重建后的设备COST贡献表
    data.costComputedRate = {}
    data.costComputedLimit = {}
    local teams = BA_GetActualTeamIds() -- 当前战斗实际队伍列表
    for index = 1, #teams do Cost_EnsureTeam(teams[index]) end
    local deviceCount = GetTotalDeviceCount() -- 当前世界设备总数
    for index = 0, deviceCount - 1 do -- 循环变量用于按确定范围遍历当前数据
        local deviceId = GetTotalDeviceId(index) -- 当前世界设备ID
        if deviceId and deviceId > 0 and DeviceExists(deviceId) and not IsDummy(deviceId) then
            local teamId = GetDeviceTeamIdActual(deviceId) -- 当前设备完整队伍ID
            local saveName = GetDeviceType(deviceId) -- 当前设备SaveName
            data.costContributors[deviceId] = { teamId = teamId, saveName = saveName }
        end
    end
    Cost_RefreshAllTeams()
end
function Cost_InitializeShared(gameStart) -- 初始化新战斗共享COST状态或恢复中途加入已有状态
    data.cost = data.cost or {}
    data.costrate = data.costrate or {}
    data.costlimit = data.costlimit or {}
    data.costContributors = data.costContributors or {}
    data.costComputedRate = data.costComputedRate or {}
    data.costComputedLimit = data.costComputedLimit or {}
    data.GameTimeFrames = data.GameTimeFrames or 0
    data.costUnlocks = data.costUnlocks or
                           {AzusaS = false, Kei = false, AliceU = false, LARGE = false,
                            HEAVY = false, DEVUPG = false}
    data.costFreeze = data.costFreeze or {}
    data.costReloadPenalty = data.costReloadPenalty or {}
    data.orbitalProjectileTeams = data.orbitalProjectileTeams or {}
    data.lastPhysicsFrame = data.lastPhysicsFrame or 0
    data.World = GetWorldExtents()
    local teams = BA_GetActualTeamIds() -- 当前实例进入时重新发现的实际队伍列表
    for index = 1, #teams do Cost_EnsureTeam(teams[index]) end
end
function HasDeviceInTeam(teamId, deviceName) -- 检查完整队伍中是否存在一个已经完成的指定设备
    if not teamId or teamId <= 0 or not deviceName or deviceName == "" then
        return false
    end
    return FindDeviceInstance(deviceName, teamId, false, 0) ~= -1
end
function GetProjectileAngle(projectileNodeId) -- 根据同步射弹速度计算当前飞行角度
    if not projectileNodeId or not IsNodeProjectile(projectileNodeId) then
        return nil
    end
    local velocity = NodeVelocity(projectileNodeId) -- 当前射弹速度向量
    local angleRad = math.atan2(velocity.y, velocity.x) -- 当前射弹方向弧度
    return math.deg(angleRad)
end
function Characters_die(pos) -- 在同步设备死亡事件路径生成角色死亡特效
    if pos then SpawnEffect(path .. "/effects/Characters_die.lua", pos) end
end
function Music_play(name, pos) -- 在同步成功开火或失败路径生成对应角色语音效果
    if not pos then return end
    if name == "ERROR" then
        SpawnEffect("mods/BlueArchive/effects/ERROR", pos)
        return
    end
    local nameParts = split(name, "EX") -- 技能音效名称拆分结果
    if #nameParts >= 2 then
        SpawnEffect(
            "mods/BlueArchive/effects/" .. nameParts[1] .. "/" .. nameParts[1] .. "_EX" ..
                nameParts[2], pos)
    end
end
BA_CHARACTER_CONFIG =
    { -- 变量BA_CHARACTER_CONFIG用于保存当前模块配置或状态
        -- 未花 Mika
        ["Mika"] = {
            index = 1,
            image = path .. "/ui/textures/character/Mika.png",
            size = Vec3(470, 800, 0),
            offset = {200, 20},
            cn = "未花"
        },
        -- 梓 Azusa
        ["Azusa"] = {
            index = 2,
            image = path .. "/ui/textures/character/Azusa.png",
            size = Vec3(520, 700, 0),
            offset = {125, 65},
            cn = "梓"
        },
        -- 花子 Hanako
        ["Hanako"] = {
            index = 3,
            image = path .. "/ui/textures/character/Hanako.png",
            size = Vec3(480, 800, 0),
            offset = {200, 50},
            cn = "花子"
        },
        -- 铃美 Suzumi
        ["Suzumi"] = {
            index = 4,
            image = path .. "/ui/textures/character/Suzumi.png",
            size = Vec3(420, 700, 0),
            offset = {150, 75},
            cn = "铃美"
        },
        -- 渚 Nagisa
        ["Nagisa"] = {
            index = 5,
            image = path .. "/ui/textures/character/Nagisa.png",
            size = Vec3(300, 720, 0),
            offset = {400, 50},
            cn = "渚"
        },
        -- 优香 Yuuka
        ["Yuuka"] = {
            index = 6,
            image = path .. "/ui/textures/character/Yuuka.png",
            size = Vec3(300, 700, 0),
            offset = {300, 70},
            cn = "优香"
        },
        -- 晴 Hare
        ["Hare"] = {
            index = 7,
            image = path .. "/ui/textures/character/Hare.png",
            size = Vec3(370, 700, 0),
            offset = {250, 70},
            cn = "晴"
        },
        -- 桃井 Momoi
        ["Momoi"] = {
            index = 8,
            image = path .. "/ui/textures/character/Momoi.png",
            size = Vec3(600, 670, 0),
            offset = {100, 80},
            cn = "桃井"
        },
        -- 绿 Midori
        ["Midori"] = {
            index = 9,
            image = path .. "/ui/textures/character/Midori.png",
            size = Vec3(600, 750, 0),
            offset = {200, 60},
            cn = "绿"
        },
        -- 日向 Hinata
        ["Hinata"] = {
            index = 10,
            image = path .. "/ui/textures/character/Hinata.png",
            size = Vec3(500, 790, 0),
            offset = {150, 50},
            cn = "日向"
        },
        -- 花凛 Karin
        ["Karin"] = {
            index = 11,
            image = path .. "/ui/textures/character/Karin.png",
            size = Vec3(600, 700, 0),
            offset = {150, 70},
            cn = "花凛"
        },
        -- 爱丽丝 Alice
        ["Alice"] = {
            index = 12,
            image = path .. "/ui/textures/character/Alice.png",
            size = Vec3(650, 720, 0),
            offset = {150, 80},
            cn = "爱丽丝"
        },
        -- 凯伊 Kei
        ["Kei"] = {
            index = 13,
            image = path .. "/ui/textures/character/Kei.png",
            size = Vec3(730, 700, 0),
            offset = {200, 60},
            cn = "凯伊"
        },
        -- 圣娅 Seia
        ["Seia"] = {
            index = 14,
            image = path .. "/ui/textures/character/Seia.png",
            size = Vec3(400, 650, 0),
            offset = {300, 70},
            cn = "圣娅"
        },
        -- 佳代子 Kayoko
        ["Kayoko"] = {
            index = 15,
            image = path .. "/ui/textures/character/Kayoko.png",
            size = Vec3(300, 700, 0),
            offset = {350, 65},
            cn = "佳代子"
        },
        -- 纯子 Junko
        ["Junko"] = {
            index = 16,
            image = path .. "/ui/textures/character/Junko.png",
            size = Vec3(400, 700, 0),
            offset = {250, 85},
            cn = "纯子"
        },
        -- 伊织 Iori
        ["Iori"] = {
            index = 17,
            image = path .. "/ui/textures/character/Iori.png",
            size = Vec3(550, 650, 0),
            offset = {250, 70},
            cn = "伊织"
        },
        -- 睦月 Mutsuki
        ["Mutsuki"] = {
            index = 18,
            image = path .. "/ui/textures/character/Mutsuki.png",
            size = Vec3(370, 700, 0),
            offset = {250, 70},
            cn = "睦月"
        },
        -- 日奈 Hina
        ["Hina"] = {
            index = 19,
            image = path .. "/ui/textures/character/Hina.png",
            size = Vec3(697, 900, 0),
            offset = {170, 0},
            cn = "日奈"
        },
        -- 濑名 Sena
        ["Sena"] = {
            index = 20,
            image = path .. "/ui/textures/character/Sena.png",
            size = Vec3(500, 600, 0),
            offset = {250, 60},
            cn = "濑名"
        },
        -- 伊吕波 Iroha
        ["Iroha"] = {
            index = 21,
            image = path .. "/ui/textures/character/Iroha.png",
            size = Vec3(400, 650, 0),
            offset = {200, 75},
            cn = "伊吕波"
        },
        -- 伊吹 Ibuki
        ["Ibuki"] = {
            index = 22,
            image = path .. "/ui/textures/character/Ibuki.png",
            size = Vec3(420, 700, 0),
            offset = {300, 100},
            cn = "伊吹"
        },
        -- 白子 Shiroko
        ["Shiroko"] = {
            index = 23,
            image = path .. "/ui/textures/character/Shiroko.png",
            size = Vec3(385, 760, 0),
            offset = {200, 75},
            cn = "白子"
        },
        -- 星野 Hoshino
        ["Hoshino"] = {
            index = 24,
            image = path .. "/ui/textures/character/Hoshino.png",
            size = Vec3(414, 750, 0),
            offset = {200, 75},
            cn = "星野"
        },
        -- 芹香 Serika
        ["Serika"] = {
            index = 25,
            image = path .. "/ui/textures/character/Serika.png",
            size = Vec3(362, 790, 0),
            offset = {200, 75},
            cn = "芹香"
        },
        -- 绫音 Ayane
        ["Ayane"] = {
            index = 26,
            image = path .. "/ui/textures/character/Ayane.png",
            size = Vec3(250, 750, 0),
            offset = {300, 75},
            cn = "绫音"
        },
        -- 宫子 Miyako
        ["Miyako"] = {
            index = 27,
            image = path .. "/ui/textures/character/Miyako.png",
            size = Vec3(300, 830, 0),
            offset = {250, 50},
            cn = "宫子"
        },
        -- 咲 Saki
        ["Saki"] = {
            index = 28,
            image = path .. "/ui/textures/character/Saki.png",
            size = Vec3(300, 792, 0),
            offset = {250, 50},
            cn = "咲"
        },
        -- 美游 Miyu
        ["Miyu"] = {
            index = 29,
            image = path .. "/ui/textures/character/Miyu.png",
            size = Vec3(375, 760, 0),
            offset = {300, 50},
            cn = "美游"
        },
        -- 妮可 Niko
        ["Niko"] = {
            index = 30,
            image = path .. "/ui/textures/character/Niko.png",
            size = Vec3(261, 690, 0),
            offset = {300, 50},
            cn = "妮可"
        },
        -- 胡桃 Kurumi
        ["Kurumi"] = {
            index = 31,
            image = path .. "/ui/textures/character/Kurumi.png",
            size = Vec3(321, 700, 0),
            offset = {300, 50},
            cn = "胡桃"
        },
        -- 音葵 Otogi
        ["Otogi"] = {
            index = 32,
            image = path .. "/ui/textures/character/Otogi.png",
            size = Vec3(494, 763, 0),
            offset = {300, 50},
            cn = "音葵"
        },
        -- 光 Hikari
        ["Hikari"] = {
            index = 33,
            image = path .. "/ui/textures/character/Hikari.png",
            size = Vec3(332, 700, 0),
            offset = {250, 75},
            cn = "光"
        },
        -- 望 Nozomi
        ["Nozomi"] = {
            index = 34,
            image = path .. "/ui/textures/character/Nozomi.png",
            size = Vec3(382, 700, 0),
            offset = {250, 75},
            cn = "望"
        },
        -- 真纪 Maki
        ["Maki"] = {
            index = 35,
            image = path .. "/ui/textures/character/Maki.png",
            size = Vec3(470, 700, 0),
            offset = {200, 70},
            cn = "真纪"
        },
        -- 小春 Koharu
        ["Koharu"] = {
            index = 36,
            image = path .. "/ui/textures/character/Koharu.png",
            size = Vec3(480, 700, 0),
            offset = {200, 75},
            cn = "小春"
        },
        -- 梓(泳装) AzusaS
        ["AzusaS"] = {
            index = 37,
            image = path .. "/ui/textures/character/AzusaS.png",
            size = Vec3(549, 660, 0),
            offset = {170, 0},
            cn = "梓(泳装)"
        },
        -- 玛丽 Mari
        ["Mari"] = {
            index = 38,
            image = path .. "/ui/textures/character/Mari.png",
            size = Vec3(320, 700, 0),
            offset = {250, 75},
            cn = "玛丽"
        },
        -- 忧 BA_Ui
        ["BA_Ui"] = {
            index = 39,
            image = path .. "/ui/textures/character/BA_Ui.png",
            size = Vec3(450, 750, 0),
            offset = {250, 75},
            cn = "忧"
        },
        -- 玲纱 Reisa
        ["Reisa"] = {
            index = 40,
            image = path .. "/ui/textures/character/Reisa.png",
            size = Vec3(407, 695, 0),
            offset = {250, 70},
            cn = "玲纱"
        },
        -- 亚津子 Atsuko
        ["Atsuko"] = {
            index = 41,
            image = path .. "/ui/textures/character/Atsuko.png",
            size = Vec3(506, 750, 0),
            offset = {300, 40},
            cn = "亚津子"
        },
        -- 桃井（女仆） MomoiM
        ["MomoiM"] = {
            index = 42,
            image = path .. "/ui/textures/character/MomoiM.png",
            size = Vec3(506, 750, 0),
            offset = {200, 40},
            cn = "桃井（女仆）"
        },
        -- 绿（女仆） MidoriM
        ["MidoriM"] = {
            index = 43,
            image = path .. "/ui/textures/character/MidoriM.png",
            size = Vec3(400, 600, 0),
            offset = {200, 100},
            cn = "绿（女仆）"
        },
        -- 爱丽丝（女仆） AliceM
        ["AliceM"] = {
            index = 44,
            image = path .. "/ui/textures/character/AliceM.png",
            size = Vec3(400, 600, 0),
            offset = {200, 125},
            cn = "爱丽丝（女仆）"
        },
        -- 柚子 Yuzu
        ["Yuzu"] = {
            index = 45,
            image = path .. "/ui/textures/character/Yuzu.png",
            size = Vec3(400, 750, 0),
            offset = {200, 100},
            cn = "柚子"
        },
        -- 柚子（女仆） YuzuM
        ["YuzuM"] = {
            index = 46,
            image = path .. "/ui/textures/character/YuzuM.png",
            size = Vec3(400, 750, 0),
            offset = {200, 100},
            cn = "柚子（女仆）"
        },
        -- 芹香（泳装） SerikaS
        ["SerikaS"] = {
            index = 47,
            image = path .. "/ui/textures/character/SerikaS.png",
            size = Vec3(300, 750, 0),
            offset = {200, 100},
            cn = "芹香（泳装）"
        },
        -- 星野（泳装） HoshinoS
        ["HoshinoS"] = {
            index = 48,
            image = path .. "/ui/textures/character/HoshinoS.png",
            size = Vec3(550, 750, 0),
            offset = {200, 100},
            cn = "星野（泳装）"
        },
        -- 猫冢 响 Hibiki
        ["Hibiki"] = {
            index = 49,
            image = path .. "/ui/textures/character/Hibiki.png",
            size = Vec3(467, 740, 0),
            offset = {200, 100},
            cn = "响"
        },
        -- 野正 莱依 Rei
        ["Rei"] = {
            index = 53,
            image = path .. "/ui/textures/character/Rei.png",
            size = Vec3(317, 740, 0),
            offset = {200, 100},
            cn = "野正 莱依"
        },
        -- 星野（临战） HoshinoA
        ["HoshinoA"] = {
            index = 50,
            image = path .. "/ui/textures/character/HoshinoA.png",
            size = Vec3(430, 740, 0),
            offset = {200, 100},
            cn = "星野（临战）"
        },
        -- 爱丽丝（临战） AliceA
        ["AliceA"] = {
            index = 51,
            image = path .. "/ui/textures/character/AliceA.png",
            size = Vec3(655, 740, 0),
            offset = {200, 100},
            cn = "爱丽丝（临战）"
        },
        -- 爱丽丝（王女） AliceU
        ["AliceU"] = {
            index = 52,
            image = path .. "/ui/textures/character/AliceU.png",
            size = Vec3(494, 740, 0),
            offset = {200, 100},
            cn = "爱丽丝（王女）"
        },
        -- 樋永 日和 Hiyori（狙击定位，不做开火立绘，只出文本与语音）
        ["Hiyori"] = {
            index = 54,
            cn = "日和"
        },
        -- 樋永 日和（泳装） HiyoriS（与常服共用同一套台词编号与语音）
        ["HiyoriS"] = {
            index = 54,
            voice = "Hiyori",
            cn = "日和（泳装）"
        },
        -- 十六夜 野宫 Nonomi
        ["Nonomi"] = {
            index = 55,
            image = path .. "/ui/textures/character/Nonomi.png",
            size = Vec3(450, 750, 0),
            offset = {200, 100},
            cn = "野宫"
        },
    }
function getIndex(name) -- 根据角色SaveName获取角色文本索引
    local config = BA_CHARACTER_CONFIG[name] -- 当前角色动画配置
    return config and config.index or 0
end
function BA_VoiceName(name) -- 实际播放语音的角色名，未配 voice 时等于武器 SaveName
    local config = BA_CHARACTER_CONFIG[name] -- 当前角色语音配置
    return config and config.voice or name
end
function BAFireEffect(name, teamId, pos, suffix, offsetOverride) -- 为本地所属队伍创建一个非共享角色立绘动画
    if Disable_ANIMATION or GetLocalTeamId() ~= teamId then return end
    local config = BA_CHARACTER_CONFIG[name] -- 当前角色立绘配置
    if not config or not config.image then return end
    local actualSuffix = suffix or "" -- 当前动画控件名称后缀
    local stateKey = tostring(teamId) .. ":" .. actualSuffix -- 当前动画本地唯一键
    if FireAnimationState[stateKey] then return end
    local controlName = "FireEffectBA" .. actualSuffix -- 当前角色立绘控件名称
    local offset = offsetOverride or config.offset -- 当前角色立绘目标偏移配置
    if ControlExists("HUD", controlName) then
        DeleteControl("HUD", controlName)
    end
    AddSpriteControl("HUD", controlName, config.image, ANCHOR_TOP_LEFT,
                     config.size, Vec3(1000, offset[2], 10), false)
    FireAnimationState[stateKey] = {
        name = controlName,
        startTime = GetRealTime(),
        offsetX = offset[1],
        offsetY = offset[2],
        duration = 4.0
    }
end
function BAFireEffect_end(teamId, suffix) -- 立即结束指定本地角色立绘动画并清理控件
    local actualSuffix = suffix or "" -- 当前动画后缀
    local stateKey = tostring(teamId) .. ":" .. actualSuffix -- 当前动画本地唯一键
    local info = FireAnimationState[stateKey] -- 当前动画状态
    if info and ControlExists("HUD", info.name) then
        DeleteControl("HUD", info.name)
    end
    FireAnimationState[stateKey] = nil
end
function BAFireEffect_control(suffix, offset) -- 兼容旧接口并由OnUpdate动画器统一接管角色立绘移动
    return
end
function warning_end() -- 清理本地所有开火警告文本
    if ControlExists("HUD", "BAwarning") then
        DeleteControl("HUD", "BAwarning")
    end
    if ControlExists("HUD", "STUNNEDwarning") then
        DeleteControl("HUD", "STUNNEDwarning")
    end
    if ControlExists("HUD", "ERRORwarning") then
        DeleteControl("HUD", "ERRORwarning")
    end
end
function BA_GetVoiceIndex(name, teamId) -- 仅根据同步事件参数与固定角色索引派生语音编号而不消耗确定性随机序列
    local baseIndex = getIndex(name) -- 当前角色文本索引
    local value = GetRandomIntegerLocal(1,3)
    if name == "Iroha" and HasDeviceInTeam(teamId, "Ibuki") then
        value = value + GetRandomIntegerLocal(1,3)
    end
    return value
end
function warning(name, teamId, pos) -- 处理同步开火结果的语音效果并仅在所属客户端显示对应HUD
    warning_end()
    local voiceIndex = BA_GetVoiceIndex(name, teamId) -- 本次同步派生的语音编号
    if name == "ERROR" or name == "STUNNED" then
        Music_play("ERROR", pos)
        if GetLocalTeamId() ~= teamId then return end
        local key = name == "STUNNED" and "BA_COST_FIRE_STUNNED_TIP" or
                        "BA_COST_FIRE_ERROR_TIP" -- 当前失败提示本地化键
        local message = BA_STRINGS.Language[language].scripts[key] -- 当前失败提示文本
        AddTextControl("HUD", name == "STUNNED" and "STUNNEDwarning" or
                           "ERRORwarning", message, ANCHOR_TOP_LEFT,
                       Vec3(420, 400, 0), false, "Normal")
        return
    end
    Music_play(BA_VoiceName(name) .. "EX" .. tostring(voiceIndex), pos)
    if GetLocalTeamId() ~= teamId then return end
    local index = getIndex(name) -- 当前角色本地文本索引
    local textValue = index > 0 and
                          BA_STRINGS.Language[language].wTList[index][voiceIndex] or
                          "" -- 当前角色开火提示文本
    if name == "Iroha" and HasDeviceInTeam(teamId, "Ibuki") then
        local parts = split(textValue, "|") -- Iroha与Ibuki联合语音文本片段
        if parts[1] then
            AddTextControl("HUD", "BAwarning", parts[1], ANCHOR_TOP_LEFT,
                           Vec3(450, 300, 0), false, "Normal")
        end
        if parts[2] then
            AddTextControl("HUD", "ERRORwarning", parts[2], ANCHOR_TOP_LEFT,
                           Vec3(450, 330, 0), false, "Normal")
        end
        BAFireEffect(name, teamId, pos)
        BAFireEffect("Ibuki", teamId, pos, "Ibuki", {340, 100})
    else
        if textValue ~= "" then
            AddTextControl("HUD", "BAwarning", textValue, ANCHOR_TOP_LEFT,
                           Vec3(450, 400, 0), false, "Normal")
        end
        if not (BA_STREAMER_MODE and name == "Hanako") then
            BAFireEffect(name, teamId, pos)
        end
    end
    ScheduleCall(5, warning_end)
end
function BA_UpdateFireAnimations(timeDelta) -- 在非同步显示帧中仅更新本地角色立绘位置并在结束后清理
    local now = GetRealTime() -- 当前实例本地会话时间
    local removeKeys = {} -- 本帧需要清理的动画键列表
    for stateKey, info in pairs(FireAnimationState) do -- 循环变量用于按确定范围遍历当前数据
        local elapsed = now - info.startTime -- 当前动画已播放秒数
        if elapsed >= info.duration then
            table.insert(removeKeys, stateKey)
        else
            local x = 0 -- 当前动画X坐标
            if elapsed < 0.35 then
                x = 1000 - elapsed / 0.35 * 1050 + info.offsetX
            elseif elapsed < 3.5 then
                x = -50 + info.offsetX - (elapsed - 0.35) * 35
            else
                x = -160 + info.offsetX - (elapsed - 3.5) / 0.5 * 900
            end
            if ControlExists("HUD", info.name) then
                SetControlAbsolutePos("HUD", info.name, Vec3(x, info.offsetY, 0))
            end
        end
    end
    for index = 1, #removeKeys do -- 循环变量用于按确定范围遍历当前数据
        local stateKey = removeKeys[index] -- 当前待清理动画键
        local info = FireAnimationState[stateKey] -- 当前待清理动画状态
        if info and ControlExists("HUD", info.name) then
            DeleteControl("HUD", info.name)
        end
        FireAnimationState[stateKey] = nil
    end
end
function RemovePopup() -- 隐藏模组启动提示文本
    local names = {
        "Modname", "Author", "Text0", "Text1", "Text2", "Text3", "Text4",
        "Text5", "Text6"
    } -- 需要隐藏的启动提示控件列表
    for index = 1, #names do
        if ControlExists("HUD", names[index]) then
            ShowControl("HUD", names[index], false)
        end
    end
    PopupHidden = true
end
-- 定时解锁武器分组（开局 Enabled=false 隐藏，到点由 EnableWeapon 放出）
BA_LARGE_WEAPONS = {"Iroha", "HoshinoS", "MomoiM", "Nozomi", "MidoriM", "AliceM", "Rei", "Nonomi", "YuzuM"} -- 大型武器（12 分钟）
BA_HEAVY_WEAPONS = {"Otogi", "Mika", "AliceA", "Hina", "Karin", "HoshinoA"} -- 重型武器（18 分钟，王女单独 40 分钟）
-- 定时解锁表里若出现装置，必须走 EnableDevice；这里显式登记，避免在 script 环境调用 FindWeapon/FindDevice
local BA_UNLOCK_DEVICE_NAMES = {
    KeyStone = true
}
-- 定时解锁表里若出现材料，必须走 EnableMaterial（材料不是武器也不是装置）
local BA_UNLOCK_MATERIAL_NAMES = {
    BA_composite = true,
    BA_compositeDoor = true
}
-- 装置升级闸门用的三组升级（源装置 → 升级目标），只作用于 BA 自己的三组资源装置
local BA_GATED_DEVICE_UPGRADES = {
    {"BA_PX", "BA_PX2"},
    {"BA_PXR", "BA_PXR2"},
    {"BA_APbattery", "BA_APbatteryEX"}
}
-- 装置升级只能走运行时 EnableDeviceUpgrade(源, 目标, 阵营号, 是否可用)，数据表里的 Upgrades[].Enabled 在脚本环境够不到
function BA_SetDeviceUpgradeGate(enabled) -- 对两个阵营同时开关三组装置升级
    if type(EnableDeviceUpgrade) ~= "function" then return false end
    for index = 1, #BA_GATED_DEVICE_UPGRADES do
        local pair = BA_GATED_DEVICE_UPGRADES[index] -- 当前这一组升级的源装置与目标装置
        EnableDeviceUpgrade(pair[1], pair[2], 1, enabled)
        EnableDeviceUpgrade(pair[1], pair[2], 2, enabled)
    end
    return true
end
function BA_ApplyDeviceUpgradeGate() -- 按解锁进度同步升级开关（重开战斗后引擎会重置这个状态，必须重新下发）
    local unlocked = data.costUnlocks and data.costUnlocks.DEVUPG == true
    return BA_SetDeviceUpgradeGate(unlocked)
end
local BA_ALICEU_UPGRADE_PREREQS = {"BA_Millennium", "BA_Z", "Kei"}
function BA_AliceUPrereqsMet(teamId) -- 王女升级要求千禧年科技、什亭之匣与凯伊装置均已建成
    for index = 1, #BA_ALICEU_UPGRADE_PREREQS do
        if not HasDeviceInTeam(teamId, BA_ALICEU_UPGRADE_PREREQS[index]) then
            return false
        end
    end
    return true
end
function BA_ApplyAliceUUpgradeGate(force) -- 按 40 分钟解锁进度与前置装置同步 Alice→AliceU 升级按钮
    if type(EnableWeaponUpgrade) ~= "function" then return false end
    if force then data.aliceUUpgradeGate = nil end
    data.aliceUUpgradeGate = data.aliceUUpgradeGate or {}
    local unlocked = data.costUnlocks and data.costUnlocks.AliceU == true
    local teams = BA_GetActualTeamIds()
    for index = 1, #teams do
        local teamId = teams[index]
        local side = teamId % (MAX_SIDES or 100)
        local enabled = unlocked and BA_AliceUPrereqsMet(teamId)
        if data.aliceUUpgradeGate[side] ~= enabled then
            EnableWeaponUpgrade("Alice", "AliceU", side, enabled)
            data.aliceUUpgradeGate[side] = enabled
        end
    end
    return true
end
function BA_EnableWeaponGroup(saveNames) -- 把一组武器/装置/材料对两个阵营同时放出
    for index = 1, #saveNames do
        local name = saveNames[index] -- 当前要解锁的条目名
        if BA_UNLOCK_MATERIAL_NAMES[name] then
            if type(EnableMaterial) == "function" then
                EnableMaterial(name, true, 1)
                EnableMaterial(name, true, 2)
            end
        elseif BA_UNLOCK_DEVICE_NAMES[name] then
            if type(EnableDevice) == "function" then
                EnableDevice(name, true, 1)
                EnableDevice(name, true, 2)
            end
        else
            EnableWeapon(name, true, 1)
            EnableWeapon(name, true, 2)
        end
    end
end
-- ==================== [测试开关] 快速测试时间轴：默认关闭用正式时间；调试时可临时打开 ====================
local BA_TEST_UNLOCK = false -- true = 用下面的测试秒数；false = 正式时间（600/720/1080/1200/1800/2400）
local BA_TEST_SECONDS = {AzusaS = 15, DEVUPG = 20, LARGE = 30, HEAVY = 45, COMPOSITE = 60, Kei = 60, AliceU = 45, KeyStone = 90}
local function BA_UnlockSeconds(key, normalSeconds) -- 取解锁秒数（测试期用测试值）
    if BA_TEST_UNLOCK and BA_TEST_SECONDS[key] then return BA_TEST_SECONDS[key] end
    return normalSeconds
end
-- ==================== [测试开关] 结束 ====================
-- 开局显示的 3 条解锁提示：用 DynamicUI 显示在右上角，到点原地换成解锁信息并停留 10 秒
local BA_UNLOCK_HINTS = {
    {key = "LARGE", seconds = 720, hintKey = "BA_HINT_LARGE", unlockKey = "BA_UNLOCK_LARGE",
     colour = Colour(120, 200, 255, 255)},
    {key = "HEAVY", seconds = 1080, hintKey = "BA_HINT_HEAVY", unlockKey = "BA_UNLOCK_HEAVY",
     colour = Colour(255, 150, 80, 255)},
    {key = "AliceU", seconds = 2400, hintKey = "BA_HINT_ALICEU", unlockKey = "BA_UNLOCK_AliceU",
     colour = Colour(230, 51, 70, 255)}
}
local BA_UNLOCK_HINT_HOLD = 10 -- 解锁信息停留秒数
-- 2026-12-10：三行倒计时合并成一行（只显示最近的一批），CallScript 从 3 次/秒降到 1 次/秒
local BA_UNLOCK_HINT_ID = nil -- 当前显示的那一行 id
local BA_UNLOCK_HINT_KEY = nil -- 当前显示的是哪一批
local BA_UNLOCK_HINT_TEXT = nil -- 上一次已发送的文本
local BA_UNLOCK_HINT_SEC = nil -- 上一次已渲染的剩余秒数
local BA_UNLOCK_HINT_DONE = {} -- key -> 是否已切换到解锁信息
local function BA_ClearUnlockHintRow() -- 撤掉当前倒计时那一行
    if BA_UNLOCK_HINT_ID then DynamicUI_Kill(BA_UNLOCK_HINT_ID) end
    BA_UNLOCK_HINT_ID = nil
    BA_UNLOCK_HINT_KEY = nil
    BA_UNLOCK_HINT_TEXT = nil
    BA_UNLOCK_HINT_SEC = nil
end
function BA_ResetUnlockHints() -- 重开战斗时清理提示状态
    BA_ClearUnlockHintRow()
    BA_UNLOCK_HINT_DONE = {}
end
function BA_UpdateUnlockHints() -- 刷新右上角那一行倒计时：只显示最近的一批 → 到点换成解锁信息
    local frames = data.GameTimeFrames or 0
    local scripts = BA_STRINGS.Language[language].scripts
    local nextHint = nil
    local nextUnlockFrames = 0
    for index = 1, #BA_UNLOCK_HINTS do
        local hint = BA_UNLOCK_HINTS[index]
        local unlockFrames = BA_UnlockSeconds(hint.key, hint.seconds) * FrameRate
        if frames < unlockFrames then
            if not nextHint or unlockFrames < nextUnlockFrames then
                nextHint = hint
                nextUnlockFrames = unlockFrames
            end
        elseif not BA_UNLOCK_HINT_DONE[hint.key] then
            -- 到点：先撤掉这一批自己的倒计时行，再播一次解锁信息
            BA_UNLOCK_HINT_DONE[hint.key] = true
            if BA_UNLOCK_HINT_KEY == hint.key then BA_ClearUnlockHintRow() end
            DynamicUI_Show("HUD", "unlock_hint_" .. hint.key, scripts[hint.unlockKey],
                           BA_UNLOCK_HINT_HOLD, hint.colour)
        end
    end
    if not nextHint then
        if BA_UNLOCK_HINT_ID then BA_ClearUnlockHintRow() end
        return
    end
    if BA_UNLOCK_HINT_KEY ~= nextHint.key then
        BA_ClearUnlockHintRow()
        BA_UNLOCK_HINT_KEY = nextHint.key
    end
    local remainSeconds = math.ceil((nextUnlockFrames - frames) / FrameRate)
    if BA_UNLOCK_HINT_SEC ~= remainSeconds or not BA_UNLOCK_HINT_ID then
        BA_UNLOCK_HINT_SEC = remainSeconds
        local text = string.format(scripts[nextHint.hintKey],
                                   string.format("%d:%02d",
                                                 math.floor(remainSeconds / 60),
                                                 remainSeconds % 60))
        if BA_UNLOCK_HINT_TEXT ~= text then
            BA_UNLOCK_HINT_TEXT = text
            if BA_UNLOCK_HINT_ID then
                DynamicUI_Update(BA_UNLOCK_HINT_ID, text)
            else
                BA_UNLOCK_HINT_ID = DynamicUI_Show("HUD",
                                                   "unlock_hint_" .. nextHint.key,
                                                   text, 999999, nextHint.colour)
            end
        end
    end
end
-- 解锁时间表（B12）：key 用于存档与测试开关；names 对两个阵营同时放出；popup 为可选弹窗
local BA_UNLOCK_SCHEDULE = {
    {key = "AzusaS", seconds = 600,
     names = {"AzusaS"},
     popup = {id = "AZUSA_UNLOCK", textKey = "BA_UNLOCK_AZUSA", seconds = 8,
              colour = Colour(230, 230, 230, 255)}},
    {key = "DEVUPG", seconds = 600, names = {}, deviceUpgrades = true,
     popup = {id = "DEVUPG_UNLOCK", textKey = "BA_UNLOCK_DEVUPG", seconds = 8,
              colour = Colour(140, 220, 150, 255)}},
    {key = "LARGE", seconds = 720, names = BA_LARGE_WEAPONS},
    {key = "HEAVY", seconds = 1080, names = BA_HEAVY_WEAPONS},
    {key = "COMPOSITE", seconds = 1200, names = {"BA_composite", "BA_compositeDoor"}},
    {key = "Kei", seconds = 1440, names = {"Kei"},
     popup = {id = "KEI_UNLOCK", textKey = "BA_UNLOCK_KEI", seconds = 8,
              colour = Colour(230, 51, 230, 255)}},
    {key = "KeyStone", seconds = 1800, names = {"KeyStone"},
     popup = {id = "KEYSTONE_UNLOCK", textKey = "BA_UNLOCK_KEYSTONE", seconds = 8,
              colour = Colour(255, 190, 90, 255)}},
    {key = "AliceU", seconds = 2400, names = {}, weaponUpgrades = true}
}

function Cost_UpdateUnlocks() -- 在物理帧中按帧计数推进共享解锁状态
    local frames = data.GameTimeFrames or 0
    for index = 1, #BA_UNLOCK_SCHEDULE do
        local entry = BA_UNLOCK_SCHEDULE[index] -- 当前解锁条目
        if not data.costUnlocks[entry.key] and
            frames >= BA_UnlockSeconds(entry.key, entry.seconds) * FrameRate then
            data.costUnlocks[entry.key] = true
            BA_EnableWeaponGroup(entry.names)
            if entry.deviceUpgrades then BA_SetDeviceUpgradeGate(true) end
            if entry.weaponUpgrades then BA_ApplyAliceUUpgradeGate() end
            if entry.popup then
                DynamicUI_Show("HUD", entry.popup.id,
                               BA_STRINGS.Language[language].scripts[entry.popup.textKey],
                               entry.popup.seconds, entry.popup.colour)
            end
        end
    end
end
function Cost_QueueReloadPenalty(weaponId, teamId, saveName, frame) -- 把失败开火的装填惩罚登记为同步物理帧延迟任务
    data.costReloadPenalty[weaponId] = {
        teamId = teamId,
        saveName = saveName,
        readyFrame = frame +
            math.max(1, math.floor(FrameRate * RELOAD_PENALTY_SECONDS + 0.5))
    }
end
function Cost_ProcessReloadPenalty(frame) -- 按设备ID稳定顺序执行已经到期的装填惩罚
    if not data.costReloadPenalty or next(data.costReloadPenalty) == nil then
        return -- 没有待处理惩罚时直接返回，避免每帧新建排序表
    end
    local ids = BA_SortedNumericKeys(data.costReloadPenalty) -- 按设备ID排序的装填惩罚列表
    for index = 1, #ids do -- 循环变量用于按确定范围遍历当前数据
        local weaponId = ids[index] -- 当前待处理武器ID
        local info = data.costReloadPenalty[weaponId] -- 当前装填惩罚记录
        if info and frame >= info.readyFrame then
            if DeviceExists(weaponId) then
                local period = GetWeaponReloadPeriodById(weaponId) -- 当前武器真实装填周期
                SetWeaponReloadTime(weaponId, math.max(0, period -
                                                           RELOAD_PENALTY_SECONDS))
            end
            data.costReloadPenalty[weaponId] = nil
        end
    end
end
function Cost_MigrateDeviceState(oldId, newId) -- 在升级或移动改变设备ID时迁移仍应延续的主COST延迟任务引用
    if not oldId or oldId <= 0 or not newId or newId <= 0 or oldId == newId then
        return
    end
    if data.costReloadPenalty[oldId] then
        data.costReloadPenalty[newId] = data.costReloadPenalty[oldId];
        data.costReloadPenalty[oldId] = nil
    end
end
function Cost_GetActualWeaponCost(teamId, saveName) -- 计算折扣系统（多来源乘算）与Seia状态共同作用后的本次真实COST
    local originalCost = costweapons[saveName] -- 武器基础COST
    if not originalCost then return nil, nil end
    local discountMultiplier, discountSources = 1, {} -- 乘算后的系数与生效来源
    if DiscountSystem_GetCombinedMultiplier then
        discountMultiplier, discountSources = DiscountSystem_GetCombinedMultiplier(teamId)
    else
        local discountInfo = DiscountSystem_GetBestDiscount and
                                 DiscountSystem_GetBestDiscount(teamId, saveName) or
                                 nil -- 兼容旧接口
        if discountInfo and discountInfo.discount and discountInfo.discount > 0 then
            discountMultiplier = 1 - discountInfo.discount
            discountSources = {discountInfo.weaponSave}
        end
    end
    local actualCost = originalCost * (discountMultiplier or 1) -- 折扣后真实COST
    -- 守财奴主动：本方 BA 武器 COST 再乘 0.5（标记由指挥官脚本经 CallScript 写入，键为 side id）
    local miserKey = teamId % (MAX_SIDES or 100)
    local miserFlag = (data.miserDiscount and data.miserDiscount[miserKey]) or (BA_MISER_ACTIVE and BA_MISER_ACTIVE[miserKey])
    if miserFlag then
        actualCost = actualCost * 0.5
    end
    if saveName ~= "Seia" and BA_IsSeiaActive and BA_IsSeiaActive(teamId) then
        actualCost = actualCost * (SEIA_CONFIG.EX or 1)
    end
    return actualCost, discountSources
end
function Cost_ActivateSuccessfulSkills(teamId, saveName, weaponId,
                                       projectileNodeId) -- 在主COST确认支付成功后统一激活角色共享技能
    if Generic_EnterStage then Generic_EnterStage(weaponId, teamId, saveName) end
    if saveName == "Sena" and Sena_Activate then
        Sena_Activate(weaponId, teamId, saveName)
    end
    if saveName == "Alice" and Alice_Activate then
        Alice_Activate(weaponId, teamId, saveName, projectileNodeId)
    end
    if saveName == "Nonomi" and Nonomi_Activate then
        Nonomi_Activate(weaponId, teamId, saveName, projectileNodeId)
    end
    if saveName == "Seia" and Seia_Activate then
        Seia_Activate(teamId, weaponId, projectileNodeId)
    end
    if saveName == "Atsuko" and ActivateDamageReduction then
        local atsukoPosition = DeviceExists(weaponId) and
                                   GetDevicePosition(weaponId) or nil -- Atsuko成功开火时用于烟雾表现的同步武器位置
        if atsukoPosition then
            SpawnEffect("mods/BlueArchive/effects/SmokeBomb", atsukoPosition)
        end
        ActivateDamageReduction(teamId, saveName)
    end
    if StatBoost_OnWeaponFiredSuccess then
        StatBoost_OnWeaponFiredSuccess(teamId, saveName, weaponId,
                                       projectileNodeId, 0)
    end
end
function Cost_HandlePrimaryWeaponFired(teamId, saveName, weaponId,
                                       projectileNodeId, projectileNodeIdFrom) -- 对角色武器主射弹执行眩晕校验 COST支付和成功技能激活
    if projectileNodeIdFrom and projectileNodeIdFrom ~= 0 then return end
    if not costweapons[saveName] then return end
    Cost_EnsureTeam(teamId)
    local frame = data.lastPhysicsFrame or 0 -- 当前同步物理帧
    local weaponPos = DeviceExists(weaponId) and GetDevicePosition(weaponId) or
                          Vec3(0, 0, 0) -- 当前武器同步位置
    -- 连发武器每一发都会触发本函数：同一次开火的后续发数直接返回，
    -- 避免重复扣 COST、重复播语音/文本/立绘（响 5 连发就是这个坑）
    local burstKey = weaponId or 0 -- 当前武器ID（作为连发去重键）
    data.burstFireFrame = data.burstFireFrame or {}
    if frame - (data.burstFireFrame[burstKey] or -100000) < BURST_FIRE_GAP_FRAMES then
        return
    end
    data.burstFireFrame[burstKey] = frame
    if BA_IsWeaponStunned and BA_IsWeaponStunned(weaponId) then
        warning("STUNNED", teamId, weaponPos)
        if DeviceExists(weaponId) then
            EMPDevice(weaponId, RELOAD_PENALTY_SECONDS)
        end
        if projectileNodeId and IsNodeProjectile(projectileNodeId) then
            DestroyProjectile(projectileNodeId)
        end
        Cost_QueueReloadPenalty(weaponId, teamId, saveName, frame)
        return
    end
    local actualCost, discountSources = Cost_GetActualWeaponCost(teamId, saveName) -- 本次真实COST与折扣来源列表
    if (data.cost[teamId] or 0) < (actualCost or math.huge) then
        warning("ERROR", teamId, weaponPos)
        if DeviceExists(weaponId) then
            EMPDevice(weaponId, RELOAD_PENALTY_SECONDS)
        end
        if projectileNodeId and IsNodeProjectile(projectileNodeId) then
            DestroyProjectile(projectileNodeId)
        end
        Cost_QueueReloadPenalty(weaponId, teamId, saveName, frame)
        return
    end
    teamaaddbcost(teamId, -actualCost)
    if discountSources and DiscountSystem_NotifyUsed then
        for index = 1, #discountSources do
            DiscountSystem_NotifyUsed(teamId, discountSources[index])
        end
    end
    if DiscountSystem_Success then DiscountSystem_Success(teamId, saveName) end
    if saveName == "Junko" and DeviceExists(weaponId) and
        GetDeviceHealth(weaponId) > 0.3 then
        ApplyDamageToDevice(weaponId, 150)
    end
    Cost_ActivateSuccessfulSkills(teamId, saveName, weaponId, projectileNodeId)
    warning(saveName, teamId, weaponPos)
end
function Cost_AccumulateOneSecond(frame) -- 在物理帧中按同步帧间隔为全部实际队伍结算一次COST恢复
    local interval = math.max(1, math.floor(FrameRate * timerate + 0.5)) -- COST恢复结算物理帧间隔
    if frame % interval ~= 0 then return end
    local teams = BA_GetActualTeamIds() -- 当前战斗实际队伍列表
    for index = 1, #teams do -- 循环变量用于按确定范围遍历当前数据
        local teamId = teams[index] -- 当前结算队伍ID
        Cost_EnsureTeam(teamId)
        local frozen = data.costFreeze and data.costFreeze[teamId] -- 当前队伍COST冻结记录
        local isFrozen = frozen == true or
                             (type(frozen) == "number" and frozen > frame) or
                             (type(frozen) == "table" and
                                 (frozen.expireFrame or frozen.untilFrame or 0) >
                                 frame) -- 当前队伍是否仍在冻结
        if not isFrozen then
            teamaaddbcost(teamId, data.costrate[teamId] or 0)
        end
    end
end
function CreateCostBars() -- 创建或重建本地玩家十格COST充能条
    for index = 1, MAX_COST_BARS do -- 循环变量用于按确定范围遍历当前数据
        local bgName = "CostBarBg" .. tostring(index) -- 当前背景条控件名
        local fgName = "CostBarFg" .. tostring(index) -- 当前前景条控件名
        if ControlExists("HUD", bgName) then DeleteControl("HUD", bgName) end
        if ControlExists("HUD", fgName) then DeleteControl("HUD", fgName) end
        local x = BA_COST_POSITION.x + (index - 1) * (BAR_WIDTH + BAR_GAP) -- 当前充能条X坐标
        AddSpriteControl("HUD", bgName, "BA_P", ANCHOR_TOP_LEFT,
                         Vec3(BAR_WIDTH, BAR_HEIGHT, 0),
                         Vec3(x, BA_COST_POSITION.y, 0), false)
        AddSpriteControl("HUD", fgName, "BA_R", ANCHOR_TOP_LEFT,
                         Vec3(0, BAR_HEIGHT, 0), Vec3(x, BA_COST_POSITION.y, 0),
                         false)
        CostBarBgNames[index] = bgName
        CostBarFgNames[index] = fgName
        CostBarCurrentWidths[index] = 0
    end
    CostBarVisible = true
    ApplyCostPosition()
end
function SetCostBarsVisible(visible) -- 统一显示或隐藏本地玩家全部COST条
    CostBarVisible = visible == true
    for index = 1, MAX_COST_BARS do -- 循环变量用于按确定范围遍历当前数据
        if CostBarBgNames[index] and ControlExists("HUD", CostBarBgNames[index]) then
            ShowControl("HUD", CostBarBgNames[index], CostBarVisible)
        end
        if CostBarFgNames[index] and ControlExists("HUD", CostBarFgNames[index]) then
            ShowControl("HUD", CostBarFgNames[index], CostBarVisible)
        end
    end
end
function ApplyCostPosition() -- 把当前本地COST位置配置应用到文字和全部充能条
    local startX = BA_COST_POSITION.x -- 当前COST左上X坐标
    local startY = BA_COST_POSITION.y -- 当前COST左上Y坐标
    if ControlExists("HUD", "cost") then
        SetControlAbsolutePos("HUD", "cost", Vec3(startX, startY - 20, 0))
    end
    if ControlExists("HUD", "cost_weapons") then
        SetControlAbsolutePos("HUD", "cost_weapons",
                              Vec3(startX, startY - 40, 0))
    end
    for index = 1, MAX_COST_BARS do -- 循环变量用于按确定范围遍历当前数据
        local x = startX + (index - 1) * (BAR_WIDTH + BAR_GAP) -- 当前充能条X坐标
        if CostBarBgNames[index] and ControlExists("HUD", CostBarBgNames[index]) then
            SetControlAbsolutePos("HUD", CostBarBgNames[index],
                                  Vec3(x, startY, 0))
        end
        if CostBarFgNames[index] and ControlExists("HUD", CostBarFgNames[index]) then
            SetControlAbsolutePos("HUD", CostBarFgNames[index],
                                  Vec3(x, startY, 0))
        end
    end
end
function UpdateCostBars(displayOverride) -- 按共享COST或纯本地显示覆盖值刷新本地十格充能条且不写回data
    local teamId = GetLocalTeamId() -- 当前本地队伍ID
    if teamId <= 0 then
        SetCostBarsVisible(false)
        return
    end
    if not CostBarVisible then SetCostBarsVisible(true) end
    local costValue = type(displayOverride) == "number" and displayOverride or
                          (data.cost[teamId] or 0) -- 当前仅用于HUD绘制的COST值
    local limitValue = math.min(MAX_COST_BARS,
                                math.max(0, data.costlimit[teamId] or 0)) -- 当前本地显示上限
    for index = 1, MAX_COST_BARS do -- 循环变量用于按确定范围遍历当前数据
        local fill = 0 -- 当前格填充比例
        if index <= limitValue then
            if costValue >= index then
                fill = 1
            elseif costValue > index - 1 then
                fill = costValue - (index - 1)
            end
        end
        local width = fill * BAR_WIDTH -- 当前格前景宽度
        CostBarCurrentWidths[index] = width
        if CostBarFgNames[index] and ControlExists("HUD", CostBarFgNames[index]) then
            SetControlSize("HUD", CostBarFgNames[index],
                           Vec3(width, BAR_HEIGHT, 0))
        end
    end
end
function UpdateCostBarsQuality() -- 使用本地平滑值刷新高质量COST充能条动画且不改写共享COST
    local teamId = GetLocalTeamId() -- 当前本地队伍ID
    if teamId <= 0 then
        SetCostBarsVisible(false)
        return
    end
    local target = data.cost[teamId] or 0 -- 当前共享COST目标值
    displayCostLast = math.abs(target - displayCostLast) > 0.01 and
                          displayCostLast + (target - displayCostLast) * 0.1 or
                          target
    UpdateCostBars(displayCostLast)
end
function CreateObsCostBars() -- 根据当前战斗实际队伍动态创建观察者COST界面
    ObsTeamIds = BA_GetActualTeamIds()
    for row = 1, #ObsTeamIds do -- 循环变量用于按确定范围遍历当前数据
        local teamId = ObsTeamIds[row] -- 当前观察队伍ID
        local textName = "Obs_Text_" .. tostring(teamId) -- 当前观察队伍文字控件名
        local baseY = 70 + (row - 1) * 38 -- 当前观察队伍行Y坐标
        AddTextControl("HUD", textName, "Team " .. tostring(teamId),
                       ANCHOR_TOP_LEFT, Vec3(10, baseY - 18, 0), false, "Normal")
        ObsBarBgNames[teamId] = {}
        ObsBarFgNames[teamId] = {}
        for index = 1, MAX_COST_BARS do -- 循环变量用于按确定范围遍历当前数据
            local bgName = "Obs_Bg_" .. tostring(teamId) .. "_" ..
                               tostring(index) -- 当前观察背景条名称
            local fgName = "Obs_Fg_" .. tostring(teamId) .. "_" ..
                               tostring(index) -- 当前观察前景条名称
            local x = 10 + (index - 1) * (BAR_WIDTH + BAR_GAP) -- 当前观察充能条X坐标
            AddSpriteControl("HUD", bgName, "BA_P", ANCHOR_TOP_LEFT,
                             Vec3(BAR_WIDTH, BAR_HEIGHT, 0), Vec3(x, baseY, 0),
                             false)
            AddSpriteControl("HUD", fgName, "BA_R", ANCHOR_TOP_LEFT,
                             Vec3(0, BAR_HEIGHT, 0), Vec3(x, baseY, 0), false)
            ObsBarBgNames[teamId][index] = bgName
            ObsBarFgNames[teamId][index] = fgName
        end
    end
end
function CreateObsToggleBtn() -- 创建观察者COST界面显示隐藏按钮
    if ControlExists("HUD", "ObsToggleBtn") then return end
    AddTextButtonControl("HUD", "ObsToggleBtn", BA_STRINGS.Language[language]
                             .scripts.BA_COST_OBSTEAM_HIDE, ANCHOR_TOP_LEFT,
                         Vec3(450, 10, 0), false, "Normal")
end
function UpdateObsCostBars() -- 刷新观察者看到的全部实际队伍COST条和数值
    for row = 1, #ObsTeamIds do -- 循环变量用于按确定范围遍历当前数据
        local teamId = ObsTeamIds[row] -- 当前观察队伍ID
        local visible = obsUIvisible == true and BA_ANIMATION_ENABLED ~= false -- 当前观察界面显示状态（COST动画关闭时一并隐藏）
        if ControlExists("HUD", "Obs_Text_" .. tostring(teamId)) then
            ShowControl("HUD", "Obs_Text_" .. tostring(teamId), visible)
        end
        for index = 1, MAX_COST_BARS do -- 循环变量用于按确定范围遍历当前数据
            if ObsBarBgNames[teamId] and ObsBarBgNames[teamId][index] and
                ControlExists("HUD", ObsBarBgNames[teamId][index]) then
                ShowControl("HUD", ObsBarBgNames[teamId][index], visible)
            end
            if ObsBarFgNames[teamId] and ObsBarFgNames[teamId][index] and
                ControlExists("HUD", ObsBarFgNames[teamId][index]) then
                ShowControl("HUD", ObsBarFgNames[teamId][index], visible)
            end
        end
        if visible then
            local costValue = data.cost[teamId] or 0 -- 当前观察队伍COST
            local limitValue = math.min(MAX_COST_BARS, math.max(0,
                                                                data.costlimit[teamId] or
                                                                    0)) -- 当前观察队伍显示上限
            local rateValue = data.costrate[teamId] or 0 -- 当前观察队伍恢复速度
            SetControlText("HUD", "Obs_Text_" .. tostring(teamId),
                           BA_STRINGS.Language[language].scripts
                               .BA_COST_OBSTEAM_TEAM .. tostring(teamId) ..
                               " : " .. string.format("%.2f", limitValue) .. "/" ..
                               string.format("%.2f", costValue) .. "  " ..
                               string.format("%+.2f", rateValue))
            for index = 1, MAX_COST_BARS do -- 循环变量用于按确定范围遍历当前数据
                local fill = 0 -- 当前观察格填充比例
                if index <= limitValue then
                    if costValue >= index then
                        fill = 1
                    elseif costValue > index - 1 then
                        fill = costValue - (index - 1)
                    end
                end
                if ObsBarFgNames[teamId] and ObsBarFgNames[teamId][index] then
                    SetControlSize("HUD", ObsBarFgNames[teamId][index],
                                   Vec3(fill * BAR_WIDTH, BAR_HEIGHT, 0))
                end
            end
        end
    end
end
function Cost_UpdateLocalUI(frame) -- 在物理帧中仅刷新本地HUD而不改变共享战斗状态
    local updateRate = BA_UPDATE_RATE or 5 -- 当前本地UI刷新间隔帧数
    if frame % updateRate ~= 0 then return end
    if BA_ANIMATION_ENABLED == false then
        -- COST动画关闭：不再刷新充能条，并把已经创建的控件隐藏（等同旧版禁用行为）
        if IsObserver then
            UpdateObsCostBars()
        else
            SetCostBarsVisible(false)
        end
    elseif IsObserver then
        UpdateObsCostBars()
    elseif BA_PERFORMANCE_MODE == "fast" then
        UpdateCostBars()
    else
        UpdateCostBarsQuality()
    end
    local teamId = GetLocalTeamId() -- 当前本地队伍ID
    if teamId > 0 and ControlExists("HUD", "cost") then
        SetControlText("HUD", "cost",
                       string.format("%.2f", data.costlimit[teamId] or 0) .. "/" ..
                           string.format("%.2f", data.cost[teamId] or 0) .. "  " ..
                           string.format("%+.2f", data.costrate[teamId] or 0))
    end
end
function Cost_UpdateSelectedWeaponText(deviceId) -- 根据本地选中角色武器显示折扣后的实时COST需求
    if not deviceId or deviceId <= 0 or not DeviceExists(deviceId) then
        return
    end
    local saveName = GetDeviceType(deviceId) -- 当前本地选中武器SaveName
    if not costweapons[saveName] then
        if ControlExists("HUD", "cost_weapons") then
            DeleteControl("HUD", "cost_weapons")
        end
        data.costSelectedWeaponText = nil -- 清掉文本缓存，换选其他武器时重新计算
        return
    end
    local teamId = GetDeviceTeamIdActual(deviceId) -- 当前选中武器完整队伍ID
    local displayCost, discountInfo = Cost_GetActualWeaponCost(teamId, saveName) -- 当前显示COST和折扣来源
    local extraText = "" -- 当前附加折扣说明
    if discountInfo and discountInfo.discount and discountInfo.discount > 0 then
        extraText = extraText .. " (-" ..
                        string.format("%.0f%%", discountInfo.discount * 100) ..
                        ")"
    end
    if saveName ~= "Seia" and BA_IsSeiaActive and BA_IsSeiaActive(teamId) then
        if language == "Chinese" then
            extraText = extraText .. " (圣娅 EX)"
        else
            extraText = extraText .. " (Seia EX)"
        end
    end
    local miserKeyForText = teamId % (MAX_SIDES or 100)
    if (data.miserDiscount and data.miserDiscount[miserKeyForText]) or (BA_MISER_ACTIVE and BA_MISER_ACTIVE[miserKeyForText]) then
        if language == "Chinese" then
            extraText = extraText .. " (守财奴 EX)"
        else
            extraText = extraText .. " (Miser EX)"
        end
    end
    local text = BA_STRINGS.Language[language].scripts.BA_COST_FIRE_WEAPONS_TIP ..
                     string.format("%.1f", displayCost or 0) .. extraText -- 本次要显示的文本
    if data.costSelectedWeaponText == text and ControlExists("HUD", "cost_weapons") then
        return -- 文本没变就不重设控件，省掉每帧的 SetControlText
    end
    data.costSelectedWeaponText = text
    if not ControlExists("HUD", "cost_weapons") then
        AddTextControl("HUD", "cost_weapons", "", ANCHOR_TOP_LEFT,
                       Vec3(BA_COST_POSITION.x, BA_COST_POSITION.y - 40, 0),
                       false, "Normal")
    end
    SetControlText("HUD", "cost_weapons", text)
end
function initialization() -- 兼容旧接口并初始化当前实例COST界面状态而不清空已恢复的共享data
    LocalTeamIdBA = GetLocalTeamId()
    IsObserver = LocalTeamIdBA == TEAM_OBS or FORCE_OBSERVER_MODE
    displayCostLast = LocalTeamIdBA > 0 and (data.cost[LocalTeamIdBA] or 0) or 0
    if not ControlExists("HUD", "cost") then
        AddTextControl("HUD", "cost", "", ANCHOR_TOP_LEFT,
                       Vec3(BA_COST_POSITION.x, BA_COST_POSITION.y - 20, 0),
                       false, "Normal")
    end
end
function BA_IsTrackedOrbitalProjectile(projectileNodeId) -- 判断当前射弹是否需要保存轨道特殊逻辑完整队伍归属
    if not projectileNodeId or projectileNodeId <= 0 or
        not IsNodeProjectile(projectileNodeId) then return false end
    local saveName = GetNodeProjectileSaveName(projectileNodeId) -- 当前射弹SaveName
    if OrbitalProjectileSaveNames[saveName] then return true end
    for index = 1, #orbital_Config do
        if saveName == orbital_Config[index][1] then return true end
    end
    return false
end
function BA_GetTrackedProjectileTeam(projectileNodeId, fallbackTeamId) -- 获取特殊射弹在OnWeaponFired时记录的完整队伍归属
    local info = data.orbitalProjectileTeams[projectileNodeId] -- 当前射弹共享归属记录
    if info and info.teamId then return info.teamId end
    return fallbackTeamId or 0
end
orbital_Config = {} -- 外部脚本可扩展的通用轨道射弹配置列表
function GodRay_FireSingle(rayTips, target, team, proj, speed, life, offX, offY) -- 函数作用：执行GodRay_FireSingle对应的模块逻辑
    local tip = rayTips[GetRandomInteger(1, #rayTips, "12345")] -- 变量tip用于当前函数的状态保存或计算
    local pos =
        Vec3(tip.x + GetRandomFloat(-offX, offX, "gx"), -- 变量pos用于当前函数的状态保存或计算
             tip.y + GetRandomFloat(-offY, offY, "gy"), 0)
    local dx, dy = target.x - pos.x, target.y - pos.y -- 变量dx、 dy用于当前函数的状态保存或计算
    local d = math.sqrt(dx * dx + dy * dy) -- 变量d用于当前函数的状态保存或计算
    if d > 0.001 then dx, dy = dx / d * speed, dy / d * speed end
    dlc2_CreateProjectile(proj, "TANK_EXP", team, pos, Vec3(dx, dy, 0), life)
end
function SpawnGodRays(pos, team, cfg) -- 函数作用：执行SpawnGodRays对应的模块逻辑
    local baseY = pos.y + cfg.baseOffY -- 变量baseY用于当前函数的状态保存或计算
    local halfLen = cfg.rayLen / 2 -- 变量halfLen用于当前函数的状态保存或计算
    local step = cfg.count > 1 and math.rad(cfg.spread) / (cfg.count - 1) or 0 -- 神光束角度步进
    local start = -math.rad(cfg.spread / 2) -- 变量start用于当前函数的状态保存或计算
    local tips = {} -- 变量tips用于当前函数的状态保存或计算
    for i = 0, cfg.count - 1 do -- 循环变量用于按确定范围遍历当前数据
        local ang = start + step * i -- 变量ang用于当前函数的状态保存或计算
        local bx = pos.x + (i - (cfg.count - 1) / 2) * cfg.xSpace -- 变量bx用于当前函数的状态保存或计算
        local dx, dy = math.sin(ang), -math.cos(ang) -- 变量dx、 dy用于当前函数的状态保存或计算
        table.insert(tips,
                     Vec3(bx + dx * cfg.rayLen, baseY + dy * cfg.rayLen, 0))
        local center = Vec3(bx + dx * halfLen, baseY + dy * halfLen, 0) -- 变量center用于当前函数的状态保存或计算
        dlc2_CreateProjectile("GodRays_UI_L", "TANK_EXP", team, center,
                              Vec3(dx * 0.1, dy * 0.1, 0), cfg.life)
        dlc2_CreateProjectile("GodRays_UI_G", "TANK_EXP", team, center,
                              Vec3(dx * 0.1, dy * 0.1, 0), cfg.life)
    end
    for i = 1, cfg.projCount do -- 循环变量用于按确定范围遍历当前数据
        ScheduleCall((i - 1) * cfg.interval, GodRay_FireSingle, tips, pos, team,
                     cfg.proj, cfg.projSpeed, cfg.projLife, cfg.offX, cfg.offY)
    end
end
function SpawnSolarEclipse(center, team, proj, radius, speed, life) -- 函数作用：执行SpawnSolarEclipse对应的模块逻辑
    local step = math.rad(15) -- 变量step用于当前函数的状态保存或计算
    for i = 0, 23 do -- 循环变量用于按确定范围遍历当前数据
        local ang = step * i -- 变量ang用于当前函数的状态保存或计算
        local sx, sy = center.x + math.cos(ang) * radius, -- 变量sx、 sy用于当前函数的状态保存或计算
                       center.y + math.sin(ang) * radius
        local dx, dy = center.x - sx, center.y - sy -- 变量dx、 dy用于当前函数的状态保存或计算
        local d = math.sqrt(dx * dx + dy * dy) -- 变量d用于当前函数的状态保存或计算
        if d > 0.001 then dx, dy = dx / d * speed, dy / d * speed end
        dlc2_CreateProjectile(proj, "TANK_EXP", team, Vec3(sx, sy, 0),
                              Vec3(dx, dy, 0), life)
    end
end
function SpawnRadialBurst(center, team, proj, speed, life, count) -- 函数作用：执行SpawnRadialBurst对应的模块逻辑
    count = count or 24
    local step = math.rad(360 / count) -- 变量step用于当前函数的状态保存或计算
    for i = 0, count - 1 do -- 循环变量用于按确定范围遍历当前数据
        local ang = step * i -- 变量ang用于当前函数的状态保存或计算
        local dx, dy = math.cos(ang), math.sin(ang) -- 变量dx、 dy用于当前函数的状态保存或计算
        dlc2_CreateProjectile(proj, "TANK_EXP", team, center,
                              Vec3(dx * speed, dy * speed, 0), life)
    end
end
function SpawnProbShot(center, team, p1, p2, chance, count, speed, life) -- 函数作用：执行SpawnProbShot对应的模块逻辑
    if GetRandomInteger(1, 100, "ps") <= chance then
        StartStream("mods/ShellShockLive/effects/Explosion/Explosion", 1.5)
        for i = 1, count do -- 循环变量用于按确定范围遍历当前数据
            local a = GetRandomFloat(0, math.pi * 2, "ps_a") -- 变量a用于当前函数的状态保存或计算
            dlc2_CreateProjectile(p2, "TANK_EXP", team, center, Vec3(
                                      math.cos(a) * speed, math.sin(a) * speed,
                                      0), life)
        end
    else
        StartStream("mods/ShellShockLive/effects/fart", 1.5)
        local a = GetRandomFloat(0, math.pi * 2, "ps_a") -- 变量a用于当前函数的状态保存或计算
        dlc2_CreateProjectile(p1, "TANK_EXP", team, center, Vec3(
                                  math.cos(a) * speed, math.sin(a) * speed, 0),
                              life)
    end
end
function SpawnFanBurst(center, team, proj, spread, count, interval, aim, speed, -- 函数作用：执行SpawnFanBurst对应的模块逻辑
                       life, isRandom)
    aim = aim or -90
    isRandom = isRandom or false
    local half = math.rad(spread) / 2 -- 变量half用于当前函数的状态保存或计算
    local startAng = math.rad(aim) - half -- 变量startAng用于当前函数的状态保存或计算
    local endAng = math.rad(aim) + half -- 变量endAng用于当前函数的状态保存或计算
    local step = count > 1 and math.rad(spread) / (count - 1) or 0 -- 扇形射弹角度步进
    for i = 0, count - 1 do -- 循环变量用于按确定范围遍历当前数据
        local ang -- 变量ang用于当前函数的状态保存或计算
        if isRandom then
            ang = GetRandomFloat(startAng, endAng, "fan_rand")
        else
            ang = startAng + step * i
        end
        ScheduleCall(i * interval, dlc2_CreateProjectile, proj, "TANK_EXP",
                     team, center,
                     Vec3(math.cos(ang) * speed, math.sin(ang) * speed, 0), life)
    end
end
function SpawnFanBurst2(center, team, proj, spread, count, minDelay, maxDelay, -- 函数作用：执行SpawnFanBurst2对应的模块逻辑
                        aim, speed, life, isRandom)
    aim = aim or -90
    isRandom = isRandom or false
    minDelay = minDelay or 0
    maxDelay = maxDelay or 0
    local half = math.rad(spread) / 2 -- 变量half用于当前函数的状态保存或计算
    local startAng = math.rad(aim) - half -- 变量startAng用于当前函数的状态保存或计算
    local endAng = math.rad(aim) + half -- 变量endAng用于当前函数的状态保存或计算
    local step = count > 1 and math.rad(spread) / (count - 1) or 0 -- 扇形射弹角度步进
    for i = 0, count - 1 do -- 循环变量用于按确定范围遍历当前数据
        local ang -- 变量ang用于当前函数的状态保存或计算
        if isRandom then
            ang = GetRandomFloat(startAng, endAng, "fan_rand")
        else
            ang = startAng + step * i
        end
        local delay -- 变量delay用于当前函数的状态保存或计算
        if maxDelay > minDelay then
            delay = GetRandomFloat(minDelay, maxDelay, "fan_delay")
        else
            delay = minDelay
        end
        ScheduleCall(delay, dlc2_CreateProjectile, proj, "TANK_EXP", team,
                     center,
                     Vec3(math.cos(ang) * speed, math.sin(ang) * speed, 0), life)
    end
end
function SpawnSkyRain(center, team, proj, count, speed, life) -- 函数作用：执行SpawnSkyRain对应的模块逻辑
    local minX, maxX, y = data.World.MinX, data.World.MaxX, data.World.MinY -- 变量minX、 maxX、 y用于当前函数的状态保存或计算
    for i = 1, count do -- 循环变量用于按确定范围遍历当前数据
        local sx = GetRandomFloat(minX, maxX, "sky_rain") -- 变量sx用于当前函数的状态保存或计算
        local dx, dy = center.x - sx, center.y - y -- 变量dx、 dy用于当前函数的状态保存或计算
        local d = math.sqrt(dx * dx + dy * dy) -- 变量d用于当前函数的状态保存或计算
        if d > 0.001 then dx, dy = dx / d * speed, dy / d * speed end
        dlc2_CreateProjectile(proj, "TANK_EXP", team, Vec3(sx, y, 0),
                              Vec3(dx, dy, 0), life)
    end
end
function SpawnSkyRainEx(center, team, proj, count, speed, life, targetXRange) -- 函数作用：执行SpawnSkyRainEx对应的模块逻辑
    targetXRange = targetXRange or 0
    local minX, maxX, y = data.World.MinX, data.World.MaxX, data.World.MinY -- 变量minX、 maxX、 y用于当前函数的状态保存或计算
    for i = 1, count do -- 循环变量用于按确定范围遍历当前数据
        local sx = GetRandomFloat(minX, maxX, "sky_rain") -- 变量sx用于当前函数的状态保存或计算
        local targetX =
            center.x + -- 变量targetX用于当前函数的状态保存或计算
                GetRandomFloat(-targetXRange, targetXRange, "target_x_rand")
        local dx, dy = targetX - sx, center.y - y -- 变量dx、 dy用于当前函数的状态保存或计算
        local d = math.sqrt(dx * dx + dy * dy) -- 变量d用于当前函数的状态保存或计算
        if d > 0.001 then dx, dy = dx / d * speed, dy / d * speed end
        dlc2_CreateProjectile(proj, "TANK_EXP", team, Vec3(sx, y, 0),
                              Vec3(dx, dy, 0), life)
    end
end
function SpawnSkyRainEx2(center, team, proj, count, speed, life, targetXRange, -- 函数作用：执行SpawnSkyRainEx2对应的模块逻辑
                         yRange, minDelay, maxDelay)
    targetXRange = targetXRange or 0
    yRange = yRange or 0
    minDelay = minDelay or 0
    maxDelay = maxDelay or 0
    local minX, maxX, baseY = data.World.MinX, data.World.MaxX, data.World.MinY -- 变量minX、 maxX、 baseY用于当前函数的状态保存或计算
    for i = 1, count do -- 循环变量用于按确定范围遍历当前数据
        local sx = GetRandomFloat(minX, maxX, "sky_rain") -- 变量sx用于当前函数的状态保存或计算
        local sy = baseY + GetRandomFloat(-yRange, yRange, "sky_rain_y_offset") -- 变量sy用于当前函数的状态保存或计算
        local targetX =
            center.x + -- 变量targetX用于当前函数的状态保存或计算
                GetRandomFloat(-targetXRange, targetXRange, "target_x_rand")
        local dx, dy = targetX - sx, center.y - sy -- 变量dx、 dy用于当前函数的状态保存或计算
        local d = math.sqrt(dx * dx + dy * dy) -- 变量d用于当前函数的状态保存或计算
        if d > 0.001 then dx, dy = dx / d * speed, dy / d * speed end
        local pos = Vec3(sx, sy, 0) -- 变量pos用于当前函数的状态保存或计算
        local vel = Vec3(dx, dy, 0) -- 变量vel用于当前函数的状态保存或计算
        local delay = 0 -- 变量delay用于当前函数的状态保存或计算
        if maxDelay > minDelay then
            delay = GetRandomFloat(minDelay, maxDelay, "sky_rain_delay")
        else
            delay = minDelay
        end
        ScheduleCall(delay, dlc2_CreateProjectile, proj, "TANK_EXP", team, pos,
                     vel, life)
    end
end
function SpawnSkyRainEx3(center, team, proj, count, speed, life, targetXRange, -- 函数作用：执行SpawnSkyRainEx3对应的模块逻辑
                         yRange, minDelay, maxDelay)
    targetXRange = targetXRange or 0
    yRange = yRange or 0
    minDelay = minDelay or 0
    maxDelay = maxDelay or 0
    local baseY = data.World.MinY -- 变量baseY用于当前函数的状态保存或计算
    for i = 1, count do -- 循环变量用于按确定范围遍历当前数据
        local sx =
            center.x + -- 变量sx用于当前函数的状态保存或计算
            GetRandomFloat(-targetXRange, targetXRange, "sky_rain_x")
        local sy = baseY + GetRandomFloat(-yRange, yRange, "sky_rain_y") -- 变量sy用于当前函数的状态保存或计算
        local dx, dy = center.x - sx, center.y - sy -- 变量dx、 dy用于当前函数的状态保存或计算
        local d = math.sqrt(dx * dx + dy * dy) -- 变量d用于当前函数的状态保存或计算
        if d > 0.001 then dx, dy = dx / d * speed, dy / d * speed end
        local pos = Vec3(sx, sy, 0) -- 变量pos用于当前函数的状态保存或计算
        local vel = Vec3(dx, dy, 0) -- 变量vel用于当前函数的状态保存或计算
        local delay = 0 -- 变量delay用于当前函数的状态保存或计算
        if maxDelay > minDelay then
            delay = GetRandomFloat(minDelay, maxDelay, "sky_rain_delay")
        else
            delay = minDelay
        end
        ScheduleCall(delay, dlc2_CreateProjectile, proj, "TANK_EXP", team, pos,
                     vel, life)
    end
end
function SpawnSkyRainEx4(center, team, proj, count, speed, life, targetXRange, -- 函数作用：执行SpawnSkyRainEx4对应的模块逻辑
                         yRange, minDelay, maxDelay, aimXRange)
    aimXRange = aimXRange or 0
    targetXRange = targetXRange or 0
    yRange = yRange or 0
    minDelay = minDelay or 0
    maxDelay = maxDelay or 0
    if not data.World or not data.World.MinX then
        local ext = GetWorldExtents() -- 变量ext用于当前函数的状态保存或计算
        data.World = {MinX = ext.MinX, MaxX = ext.MaxX, MinY = ext.MinY}
    end
    local minX, maxX, baseY = data.World.MinX, data.World.MaxX, data.World.MinY -- 变量minX、 maxX、 baseY用于当前函数的状态保存或计算
    local midX = (minX + maxX) / 2 -- 变量midX用于当前函数的状态保存或计算
    local rangeMin, rangeMax -- 变量rangeMin、 rangeMax用于当前函数的状态保存或计算
    if center.x > midX then
        rangeMin = minX
        rangeMax = midX
    else
        rangeMin = midX
        rangeMax = maxX
    end
    local sharedBaseX =
        GetRandomFloat(rangeMin, rangeMax, -- 变量sharedBaseX用于当前函数的状态保存或计算
                       "sky_rain_shared_base")
    for i = 1, count do -- 循环变量用于按确定范围遍历当前数据
        local sx =
            sharedBaseX + -- 变量sx用于当前函数的状态保存或计算
                GetRandomFloat(-targetXRange, targetXRange, "sky_rain_offset")
        local sy = baseY + GetRandomFloat(-yRange, yRange, "sky_rain_y") -- 变量sy用于当前函数的状态保存或计算
        local targetX =
            center.x + -- 变量targetX用于当前函数的状态保存或计算
                GetRandomFloat(-aimXRange, aimXRange, "sky_rain_aim_offset")
        local targetY = center.y -- 变量targetY用于当前函数的状态保存或计算
        local dx, dy = targetX - sx, targetY - sy -- 变量dx、 dy用于当前函数的状态保存或计算
        local d = math.sqrt(dx * dx + dy * dy) -- 变量d用于当前函数的状态保存或计算
        if d > 0.001 then dx, dy = dx / d * speed, dy / d * speed end
        local pos = Vec3(sx, sy, 0) -- 变量pos用于当前函数的状态保存或计算
        local vel = Vec3(dx, dy, 0) -- 变量vel用于当前函数的状态保存或计算
        local delay =
            (maxDelay > minDelay) and -- 变量delay用于当前函数的状态保存或计算
                GetRandomFloat(minDelay, maxDelay, "delay") or minDelay
        ScheduleCall(delay, dlc2_CreateProjectile, proj, "TANK_EXP", team, pos,
                     vel, life)
    end
end
function SpawnSkyRainEx5(center, team, proj, count, speed, life, targetXRange, -- 函数作用：执行SpawnSkyRainEx5对应的模块逻辑
                         yRange, minDelay, maxDelay, aimXRange)
    aimXRange = aimXRange or 0
    targetXRange = targetXRange or 0
    yRange = yRange or 0
    minDelay = minDelay or 0
    maxDelay = maxDelay or 0
    if not data.World or not data.World.MinY then
        local ext = GetWorldExtents() -- 变量ext用于当前函数的状态保存或计算
        data.World = data.World or {}
        data.World.MinY = ext.MinY
    end
    local baseY = data.World.MinY -- 变量baseY用于当前函数的状态保存或计算
    for i = 1, count do -- 循环变量用于按确定范围遍历当前数据
        local sx =
            center.x + -- 变量sx用于当前函数的状态保存或计算
            GetRandomFloat(-targetXRange, targetXRange, "sky_rain_x")
        local sy = baseY + GetRandomFloat(-yRange, yRange, "sky_rain_y") -- 变量sy用于当前函数的状态保存或计算
        local targetX =
            center.x + -- 变量targetX用于当前函数的状态保存或计算
                GetRandomFloat(-aimXRange, aimXRange, "sky_rain_aim_offset")
        local targetY = center.y -- 变量targetY用于当前函数的状态保存或计算
        local dx, dy = targetX - sx, targetY - sy -- 变量dx、 dy用于当前函数的状态保存或计算
        local d = math.sqrt(dx * dx + dy * dy) -- 变量d用于当前函数的状态保存或计算
        if d > 0.001 then dx, dy = dx / d * speed, dy / d * speed end
        local pos = Vec3(sx, sy, 0) -- 变量pos用于当前函数的状态保存或计算
        local vel = Vec3(dx, dy, 0) -- 变量vel用于当前函数的状态保存或计算
        local delay = 0 -- 变量delay用于当前函数的状态保存或计算
        if maxDelay > minDelay then
            delay = GetRandomFloat(minDelay, maxDelay, "sky_rain_delay")
        else
            delay = minDelay
        end
        ScheduleCall(delay, dlc2_CreateProjectile, proj, "TANK_EXP", team, pos,
                     vel, life)
    end
end
function SpawnSkyRainEx6(center, team, projLeft, projRight, count, speed, life, -- 函数作用：执行SpawnSkyRainEx6对应的模块逻辑
                         targetXRange, yRange, minDelay, maxDelay, aimXRange)
    aimXRange = aimXRange or 0
    targetXRange = targetXRange or 0
    yRange = yRange or 0
    minDelay = minDelay or 0
    maxDelay = maxDelay or 0
    if not data.World or not data.World.MinX then
        local ext = GetWorldExtents() -- 变量ext用于当前函数的状态保存或计算
        data.World = {MinX = ext.MinX, MaxX = ext.MaxX, MinY = ext.MinY}
    end
    local minX, maxX, baseY = data.World.MinX, data.World.MaxX, data.World.MinY -- 变量minX、 maxX、 baseY用于当前函数的状态保存或计算
    local midX = (minX + maxX) / 2 -- 变量midX用于当前函数的状态保存或计算
    local rangeMin, rangeMax -- 变量rangeMin、 rangeMax用于当前函数的状态保存或计算
    if center.x > midX then
        rangeMin = minX
        rangeMax = midX
    else
        rangeMin = midX
        rangeMax = maxX
    end
    local sharedBaseX =
        GetRandomFloat(rangeMin, rangeMax, -- 变量sharedBaseX用于当前函数的状态保存或计算
                       "sky_rain_shared_base")
    for i = 1, count do -- 循环变量用于按确定范围遍历当前数据
        local sx =
            sharedBaseX + -- 变量sx用于当前函数的状态保存或计算
                GetRandomFloat(-targetXRange, targetXRange, "sky_rain_offset")
        -- 根据实际生成位置选择射弹类型：左侧用projLeft，右侧用projRight
        local proj = (sx < midX) and projLeft or projRight -- 变量proj用于当前函数的状态保存或计算
        local sy = baseY + GetRandomFloat(-yRange, yRange, "sky_rain_y") -- 变量sy用于当前函数的状态保存或计算
        local targetX =
            center.x + -- 变量targetX用于当前函数的状态保存或计算
                GetRandomFloat(-aimXRange, aimXRange, "sky_rain_aim_offset")
        local targetY = center.y -- 变量targetY用于当前函数的状态保存或计算
        local dx, dy = targetX - sx, targetY - sy -- 变量dx、 dy用于当前函数的状态保存或计算
        local d = math.sqrt(dx * dx + dy * dy) -- 变量d用于当前函数的状态保存或计算
        if d > 0.001 then dx, dy = dx / d * speed, dy / d * speed end
        local pos = Vec3(sx, sy, 0) -- 变量pos用于当前函数的状态保存或计算
        local vel = Vec3(dx, dy, 0) -- 变量vel用于当前函数的状态保存或计算
        local delay =
            (maxDelay > minDelay) and -- 变量delay用于当前函数的状态保存或计算
                GetRandomFloat(minDelay, maxDelay, "delay") or minDelay
        ScheduleCall(delay, dlc2_CreateProjectile, proj, "TANK_EXP", team, pos,
                     vel, life)
    end
end
function ORBITAL(NID, POS, TID, EID) -- 函数作用：执行ORBITAL对应的模块逻辑
    if not NID or NID <= 0 or not IsNodeProjectile(NID) then return end
    local name = GetNodeProjectileSaveName(NID) -- 变量name用于当前函数的状态保存或计算
    if name == "BA_Ayane2" then
        if EID == 0 or EID == nil then return end
        AddResources(EID, {metal = 300, energy = 3000}, false, Vec3(0, 0, 0))
        return
    end
    if name == "BA_Nagisa2" then
        DestroyProjectile(NID)
        SpawnSkyRainEx4(POS, TID, "BA_Nagisa2a", 30, 4000, 40, 600, 300, 0, 5,
                        600)
        return
    end
    if name == "BA_Saki2" then
        DestroyProjectile(NID)
        SpawnSkyRainEx4(POS, TID, "BA_Saki3", 100, 5000, 40, 600, 300, 0, 3, 600)
        return
    end
    if name == "BA_Hinata2" then
        DestroyProjectile(NID)
        SpawnSkyRainEx5(POS, TID, "BA_Hinata2a", 5, 5000, 40, 1000, 0, 0, 2,
                        1000)
        return
    end
    if name == "BA_Nozomi2" then
        DestroyProjectile(NID)
        SpawnSkyRainEx6(POS, TID, "BA_NozomiTLL", "BA_NozomiTLR", 1, 10, 40, 0,
                        0, 0, 0, 0)
        return
    end
    if name == "BA_Momoi_s" then
        if HasDeviceInTeam(TID, "Midori") then
            dlc2_CreateProjectile("BA_MomoiL_s", "TANK_EXP", TID, POS,
                                  Vec3(0, 0, 0), 60)
        end
    elseif name == "BA_Midori_s" then
        if HasDeviceInTeam(TID, "Momoi") then
            dlc2_CreateProjectile("BA_MidoriT_s", "TANK_EXP", TID, POS,
                                  Vec3(0, 0, 0), 60)
        end
    end
    if name == "BA_Mutsuki" then
        SpawnFanBurst(POS, TID, "BA_Mutsuki2", 0, 1, 0.01, -90, 1, 40, true)
        SpawnFanBurst2(POS, TID, "BA_Mutsuki3R", 30, 30, 2, 10, -90, 1000, 5,
                       false)
        SpawnFanBurst2(POS, TID, "BA_Mutsuki3Y", 30, 30, 2, 10, -90, 1000, 5,
                       false)
        SpawnFanBurst2(POS, TID, "BA_Mutsuki3B", 30, 30, 2, 10, -90, 1000, 5,
                       false)
        SpawnFanBurst2(POS, TID, "BA_Mutsuki3G", 30, 30, 2, 10, -90, 1000, 5,
                       false)
        return
    end
    for k, v in ipairs(orbital_Config) do -- 循环变量用于按确定范围遍历当前数据
        if name == v[1] then
            ScheduleCall(v[8], CreateProj, v, NID, POS, TID)
            return
        end
    end
end
function CreateProj(v, NID, POS, TID) -- 函数作用：执行CreateProj对应的模块逻辑
    for i = 1, v[3], 1 do -- 循环变量用于按确定范围遍历当前数据
        ScheduleCall(v[4] * (i + 1), dlc2_CreateProjectile, v[2], "TANK_EXP",
                     TID, Vec3(POS.x - v[7] + v[6] * i, data.World.MinY, 0),
                     Vec3(0, v[5], 0), 60)
    end
end
dofile(path .. "/Gu.lua")

-- ===================== _MSF 设置框架接入 =====================
function BA_RegisterMSFSettings()
    if BA_MSF_REGISTERED then return end
    BA_MSF_REGISTERED = true
    -- 设置目标路径（本地 _MSF 目录名），幂等；发布到工坊后需改成对应 PublishedFileId
    MSFClient.RegisterMod({
        sourceId = "BlueArchive_Re",
        name = "BlueArchive_Re",
        display = { chinese = "碧蓝档案 Re", english = "Blue Archive Re" },
        version = "v0.9.7",
        order = 10,
        path = path .. "/script.lua",
    })
    -- 性能模式：3 档，level 的 value 必须严格递增
    MSFClient.AddSetting({
        modId = "BlueArchive_Re", key = "performance", type = "level",
        label = { chinese = "性能模式", english = "Performance mode" },
        hint = { chinese = "影响立绘动画更新频率，fast最流畅", english = "Animation update rate" },
        levels = {
            { value = 1, label = { chinese = "流畅 fast", english = "Fast" } },
            { value = 2, label = { chinese = "普通 normal", english = "Normal" } },
            { value = 3, label = { chinese = "高质 quality", english = "Quality" } },
        },
        default = 2,
    })
    -- COST 动画开关
    MSFClient.AddSetting({
        modId = "BlueArchive_Re", key = "costAnimation", type = "level",
        label = { chinese = "COST动画", english = "COST animation" },
        levels = {
            { value = 1, label = { chinese = "关闭", english = "Off" } },
            { value = 2, label = { chinese = "开启", english = "On" } },
        },
        default = 2,
    })
    -- 人物立绘动画开关
    MSFClient.AddSetting({
        modId = "BlueArchive_Re", key = "characterAnimation", type = "level",
        label = { chinese = "人物动画", english = "Character animation" },
        levels = {
            { value = 1, label = { chinese = "关闭", english = "Off" } },
            { value = 2, label = { chinese = "开启", english = "On" } },
        },
        default = 2,
    })
    -- 主播模式（隐藏角色名）
    MSFClient.AddSetting({
        modId = "BlueArchive_Re", key = "streamerMode", type = "level",
        label = { chinese = "主播模式", english = "Streamer mode" },
        levels = {
            { value = 1, label = { chinese = "关闭", english = "Off" } },
            { value = 2, label = { chinese = "开启", english = "On" } },
        },
        default = 1,
    })
    -- COST 条位置 X / Y（替代旧版鼠标拖拽定位）
    MSFClient.AddSetting({
        modId = "BlueArchive_Re", key = "costPosX", type = "int",
        label = { chinese = "COST条位置 X", english = "COST bar X" },
        min = 0, max = 1920, step = 10, default = 670,
    })
    MSFClient.AddSetting({
        modId = "BlueArchive_Re", key = "costPosY", type = "int",
        label = { chinese = "COST条位置 Y", english = "COST bar Y" },
        min = 0, max = 1080, step = 10, default = 460,
    })
    -- 统一监听回调（回调名必须是本模组根 script.lua 的全局函数）
    MSFClient.RegisterListener({
        modId = "BlueArchive_Re", key = "*", event = "commit",
        callback = "BA_OnMSFSetting",
    })
end

-- MSF 设置变更回调（框架通过 CallScript 调用）
function BA_OnMSFSetting(payload)
    if type(payload) ~= "table" then return { ok = true } end
    local key, value = payload.key, payload.value
    if key == "performance" then
        local mode = ({ [1] = "fast", [2] = "normal", [3] = "quality" })[value] or "normal"
        BA_PERFORMANCE_MODE = mode
        BA_UPDATE_RATE = ({ fast = 10, normal = 5, quality = 2 })[mode] or 5
    elseif key == "costAnimation" then
        BA_ANIMATION_ENABLED = (value == 2) -- 1=关闭, 2=开启
        -- 旧版 SettingsUI 在关闭时会删除十格充能条；迁移到 _MSF 后只改了标志位，
        -- 导致开关关闭后已创建的控件仍然留在屏幕上，表现为"关不掉"。
        -- 这里补上立即生效的显隐/重建处理。
        if BA_ANIMATION_ENABLED then
            if not IsObserver then CreateCostBars() end
        else
            SetCostBarsVisible(false)
        end
        if IsObserver then UpdateObsCostBars() end
    elseif key == "characterAnimation" then
        Disable_ANIMATION = (value == 1) -- 1=关闭动画(true), 2=开启动画(false)
    elseif key == "streamerMode" then
        BA_STREAMER_MODE = (value == 2)
    elseif key == "costPosX" or key == "costPosY" then
        BA_COST_POSITION = Vec3(
            key == "costPosX" and (tonumber(value) or 670) or BA_COST_POSITION.x,
            key == "costPosY" and (tonumber(value) or 460) or BA_COST_POSITION.y, 0)
        if ApplyCostPosition then ApplyCostPosition() end
    end
    return { ok = true }
end

-- ==================== 背景音乐替换（2026-12-06） ====================
function BA_MusicOverride(attempt) -- 固定状态改 Series；Idle/Intense 装洗牌 + 淡入淡出钩子
    if not BA_MUSIC.enabled or type(ExecuteInScript) ~= "function" then return end
    local parts = {}
    for _, state in ipairs(BA_MUSIC_STATES) do
        local p = BA_MUSIC.states[state]
        if p and p ~= "" then
            parts[#parts + 1] = 'if MusicState and MusicState["' .. state ..
                '"] then MusicState["' .. state .. '"].Series = "' .. p .. '" end'
        end
    end
    local poolParts = {}
    for _, poolName in ipairs(BA_MUSIC_POOLS) do
        local list = BA_MUSIC.pools[poolName]
        local valid = {}
        if list then
            for i = 1, #list do
                if list[i] and list[i] ~= "" then valid[#valid + 1] = '"' .. list[i] .. '"' end
            end
        end
        if #valid > 0 then
            poolParts[#poolParts + 1] = '["' .. poolName .. '"] = {' .. table.concat(valid, ',') .. '}'
        end
    end
    if #parts == 0 and #poolParts == 0 then return end
    parts[#parts + 1] = '__BA_MUSIC_POOLS = {' .. table.concat(poolParts, ',') .. '}'
    local fadeOut = tonumber(BA_MUSIC.fadeOut) or 2
    local fadeIn = tonumber(BA_MUSIC.fadeIn) or 4
    parts[#parts + 1] = 'if not __BA_MUSIC_HOOKED then __BA_MUSIC_HOOKED = true '
        .. 'local __baOldChangeMusic = ChangeMusic '
        .. 'if not __BA_MUSIC_OSC_HOOKED then __BA_MUSIC_OSC_HOOKED = true '
        .. 'local __baOldOnStreamComplete = OnStreamComplete '
        .. 'function OnStreamComplete(channel, fromReplay) '
        .. 'local expected = (channel == currentChannel) or (channel == data.introTrack) or (channel == reactorLow) '
        .. 'if not expected then '
        .. 'return '
        .. 'end '
        .. 'return __baOldOnStreamComplete(channel, fromReplay) '
        .. 'end '
        .. 'end '
        .. 'function __BA_MusicStopChannel(ch) if StopStream then pcall(StopStream, ch) end end '
        .. 'ChangeMusic = function(state, loop, randomise) '
        .. 'local willChange = data and data.currentState ~= state '
        .. 'local pool = state and __BA_MUSIC_POOLS and __BA_MUSIC_POOLS[state] '
        .. 'if willChange and pool and #pool > 0 and MusicState and MusicState[state] then '
        .. '__BA_MUSIC_LAST = __BA_MUSIC_LAST or {} '
        .. '__BA_MUSIC_BAG = __BA_MUSIC_BAG or {} '
        .. 'local bag = __BA_MUSIC_BAG[state] '
        .. 'if not bag or #bag == 0 then '
        .. 'bag = {} '
        .. 'for k = 1, #pool do bag[k] = k end '
        .. 'for k = #bag, 2, -1 do '
        .. 'local j = 1 '
        .. 'if GetRandomIntegerLocal then j = GetRandomIntegerLocal(1, k) end '
        .. 'bag[k], bag[j] = bag[j], bag[k] '
        .. 'end '
        .. 'if #bag > 1 and bag[#bag] == __BA_MUSIC_LAST[state] then bag[#bag], bag[1] = bag[1], bag[#bag] end '
        .. '__BA_MUSIC_BAG[state] = bag '
        .. 'end '
        .. 'local i = table.remove(bag) '
        .. '__BA_MUSIC_LAST[state] = i '
        .. 'local pick = pool[i] '
        .. 'if pick then MusicState[state].Series = pick end '
        .. 'end '
        .. 'local oldChannel = currentChannel '
        .. 'local manualFade = (willChange and oldChannel and data and data.currentState ~= nil and AdjustStreamVolume and StopStream) and true or false '
        .. 'local savedFade = FadePeriod '
        .. 'if manualFade then '
        .. 'AdjustStreamVolume(oldChannel, ' .. tostring(fadeOut) .. ', 0) '
        .. 'currentChannel = nil '
        .. 'elseif willChange and oldChannel then '
        .. 'FadePeriod = ' .. tostring(fadeOut) .. ' '
        .. 'end '
        .. 'local beforeChannel = currentChannel '
        .. 'local result = __baOldChangeMusic(state, loop, randomise) '
        .. 'FadePeriod = savedFade '
        .. 'if manualFade then '
        .. 'ScheduleCall(' .. tostring(fadeOut) .. ', __BA_MusicStopChannel, oldChannel) '
        .. 'end '
        .. 'if currentChannel and currentChannel ~= beforeChannel then '
        .. 'if AdjustStreamVolume then '
        .. 'AdjustStreamVolume(currentChannel, 0, 0) '
        .. 'AdjustStreamVolume(currentChannel, ' .. tostring(fadeIn) .. ', 1) '
        .. 'elseif PauseStream then '
        .. 'PauseStream(currentChannel, true, 0) '
        .. 'PauseStream(currentChannel, false, ' .. tostring(fadeIn) .. ') '
        .. 'end '
        .. 'end '
        .. 'return result '
        .. 'end '
        .. 'end'
    local silence = tonumber(BA_MUSIC.silence) or 0
    parts[#parts + 1] = 'SilencePeriodMin = ' .. tostring(silence)
    parts[#parts + 1] = 'SilencePeriodMax = ' .. tostring(silence)
    local code = table.concat(parts, ' ')
    if BA_MUSIC.forceSwitch then
        code = code .. ' if data and data.currentState then local s = data.currentState; FadeCurrent(0); data.currentState = nil; ChangeMusic(s) end'
    end
    if not pcall(ExecuteInScript, "scripts/music.lua", TEAM_ANY, code) then
        for _, team in ipairs({ 1, 2 }) do
            pcall(ExecuteInScript, "scripts/music.lua", team, code)
        end
    end
end

function BA_MusicApply(attempt)
    BA_MusicOverride(attempt)
end

function BA_MusicApplyRetry()
    BA_MusicApply(2)
end

-- ==================== DLC3 闪电光束 × BA 炮弹：递归深度限制 ====================
-- 走 ExecuteInScript 装进 dlc3 的脚本环境，而不是只写 mods/dlc3/lightningbeam.lua 补丁：
-- DLC3 是 dlc3.pack，实测那个补丁文件根本没被执行（日志里没有安装标记、stack overflow 照旧）。
local BA_DLC3_BOLT_PATCH_CODE = [==[
    if type(LightningBolt) ~= "function" or type(LightningBeamProjectileCollision) ~= "function" then
        return
    end
    if BA_DLC3_BOLT_WRAPPED and LightningBolt == BA_DLC3_BOLT_WRAPPED then
        return
    end
    local vanillaBolt = LightningBolt
    local vanillaBeam = LightningBeamProjectileCollision
    local BA_MAX_BOLT_DEPTH = 4 -- LightningBolt 递归深度硬上限
    local BA_MAX_STRIKES = 2 -- BA 弹一次撞光束最多几次 strike
    local boltDepth = 0
    local clampStrikes = nil
    local beamBusy = false
    function LightningBolt(fromPos, teamId, clientId, targetTeam, direction, maxAngle, charges, maxStrikes, impactSuffix)
        if boltDepth >= BA_MAX_BOLT_DEPTH then return RAY_HIT_NOTHING end
        if clampStrikes then
            if maxStrikes and maxStrikes > clampStrikes then maxStrikes = clampStrikes end
            if charges and charges > clampStrikes then charges = clampStrikes end
        end
        boltDepth = boltDepth + 1
        local result = vanillaBolt(fromPos, teamId, clientId, targetTeam, direction, maxAngle, charges, maxStrikes, impactSuffix)
        boltDepth = boltDepth - 1
        return result
    end
    function LightningBeamProjectileCollision(nodeId, saveName, weaponId, arg4, arg5, arg6)
        if beamBusy then return RAY_HIT_NOTHING end
        local isBAProjectile = type(saveName) == "string" and string.sub(saveName, 1, 3) == "BA_"
        if isBAProjectile then clampStrikes = BA_MAX_STRIKES end
        beamBusy = true
        local ok, result = pcall(vanillaBeam, nodeId, saveName, weaponId, arg4, arg5, arg6)
        beamBusy = false
        clampStrikes = nil
        if ok then return result end
        return RAY_HIT_NOTHING
    end
    BA_DLC3_BOLT_WRAPPED = LightningBolt
]==]

function BA_InstallDlc3BoltPatch() -- 把递归深度限制装进 dlc3 的脚本环境（ScheduleCall 回调必须是全局函数）
    if type(ExecuteInScript) ~= "function" then return end
    local targets = {"mods/dlc3/script.lua", "mods/dlc3/lightningbeam.lua"}
    for index = 1, #targets do
        pcall(ExecuteInScript, targets[index], TEAM_ANY, BA_DLC3_BOLT_PATCH_CODE)
    end
end

function BA_HideCompositeMaterials() -- 复合装甲在解锁前不出现（材料只能走运行时 EnableMaterial，且必须传 1/2，不能 TEAM_ANY）
    if type(EnableMaterial) ~= "function" then return false end
    local ok = true
    for _, team in ipairs({ 1, 2 }) do
        if not EnableMaterial("BA_composite", false, team) then ok = false end
        if not EnableMaterial("BA_compositeDoor", false, team) then ok = false end
    end
    return ok
end

function BA_MainLoad(gameStart) -- 初始化主脚本本地界面并按新战斗或中途加入恢复共享状态
    BA_RegisterMSFSettings() -- 注册设置项到 _MSF 框架
    BA_RegisterModGuide()

    language = Language()
    if language ~= "Chinese" then language = "English" end
    Log(
        "=========================================================================================")
    LogW(BA_STRINGS_UTF16.Language[language].scripts.TIP)
    LogW(BA_STRINGS_UTF16.Language[language].scripts.TIP2)
    LogW(BA_STRINGS_UTF16.Language[language].scripts.TIP3)
    LogW(BA_STRINGS_UTF16.Language[language].scripts.TIP4)
    LogW(BA_STRINGS_UTF16.Language[language].scripts.TIP5)
    LogW(BA_STRINGS_UTF16.Language[language].scripts.TIP6)
    Log(
        "=========================================================================================")
    LogW(BA_STRINGS_UTF16.Language[language].scripts.BA_FIX_VERSION)

    if BA_STRINGS_UTF16.Language[language].scripts.BA_BETA_WARNING then
        LogW(BA_STRINGS_UTF16.Language[language].scripts.BA_BETA_WARNING)
    end

    Cost_InitializeShared(gameStart)
    Cost_RefreshAllTeams()
    initialization()
    BA_HideCompositeMaterials() -- 复合装甲 20 分钟前对两个阵营都不出现
    BA_ApplyDeviceUpgradeGate() -- 三组装置升级开局锁死，到 10 分钟由解锁时间表放出
    BA_ApplyAliceUUpgradeGate(true) -- 王女升级按钮开局锁死，40 分钟且前置装置齐备后开放
    if DEBUG_COST and gameStart then
        teamaaddbcostrate(1, 10)
        teamaaddbcostlimit(1, 10)
        teamaaddbcostrate(2, 10)
        teamaaddbcostlimit(2, 10)
    end
    if IsObserver then
        CreateObsCostBars()
        CreateObsToggleBtn()
    else
        CreateCostBars()
    end
    BA_MusicApply(1)
    ScheduleCall(0.05, BA_MusicApplyRetry)
    ScheduleCall(0.1, startmusic)
    ScheduleCall(0.1, BA_T)
    ScheduleCall(0.3, BA_InstallDlc3BoltPatch) -- dlc3 脚本环境可能还没就绪，1 秒后再补一次
    ScheduleCall(1.3, BA_InstallDlc3BoltPatch)
end

dofile(path .. "/displayname.lua")
dofile(path .. "/publishedfileid.lua")
function BA_T()
    DynamicUI_ShowW("HUD", "BA_TITLE_VERSION", DisplayName[language], 10, Colour(200, 200, 200, 255))
    DynamicUI_Show("HUD", "BA_STEAMID_VERSION", "BA STEAM ID:"..PublishedFileId, 10, Colour(200, 200, 200, 255))
end
function BA_MainRestart() -- 战斗真正重开时重置主COST共享状态并重建本地界面
    CharacterDeathShown = {}
    data.burstFireFrame = {}
    BA_ResetUnlockHints()
    Cost_InitializeShared(true)
    Cost_RefreshAllTeams()
    initialization()
    -- 重开战斗后引擎会把这些可用性开关恢复成数据表默认值，未到点的时间闸门要重新锁上
    if not (data.costUnlocks and data.costUnlocks.COMPOSITE) then BA_HideCompositeMaterials() end
    BA_ApplyDeviceUpgradeGate()
    BA_ApplyAliceUUpgradeGate(true)
end
function BA_MainUpdate(frame) -- 在同步物理帧推进主COST恢复 装填惩罚 解锁和本地COST显示
    MSFClient.Pump(frame) -- 重试尚未就绪的 _MSF 设置注册
    data.lastPhysicsFrame = frame
    data.GameTimeFrames = (data.GameTimeFrames or 0) + 1
    Cost_UpdateUnlocks()
    if frame % FrameRate == 0 then
        Cost_RefreshAllTeams() -- 每秒校正一次学生/科技/奥秘之书曲线
        BA_ApplyAliceUUpgradeGate() -- 前置装置建成/摧毁后同步王女升级按钮
    end
    BA_UpdateUnlockHints() -- 刷新/撤回右上角那一行解锁倒计时
    Cost_AccumulateOneSecond(frame)
    Cost_ProcessReloadPenalty(frame)
    Cost_UpdateLocalUI(frame)
    -- 选中角色武器时刷新实际 COST（折扣/Seia/守财奴变化在 5 帧内反映即可，不必每帧重算）
    if data.costSelectedWeaponId and DeviceExists(data.costSelectedWeaponId) and
        frame % (BA_UPDATE_RATE or 5) == 0 then
        Cost_UpdateSelectedWeaponText(data.costSelectedWeaponId)
    end
end
function BA_MainOnDeviceCreated(teamId, deviceId, saveName, nodeA, nodeB, t,
                                upgradedId) -- 在设备新建或升级后重新绑定COST贡献和主系统设备引用
    if upgradedId and upgradedId > 0 then
        Cost_MigrateDeviceState(upgradedId, deviceId)
        Cost_DetachContributor(upgradedId)
    end
    Cost_AttachContributor(deviceId, teamId, saveName)
    CharacterDeathShown[deviceId] = nil
end
function BA_MainOnGroundDeviceCreated(teamId, deviceId, saveName, pos,
                                      upgradedId) -- 地面装置创建或升级后重新绑定COST贡献和主系统设备引用
    if upgradedId and upgradedId > 0 then
        Cost_MigrateDeviceState(upgradedId, deviceId)
        Cost_DetachContributor(upgradedId)
    end
    Cost_AttachContributor(deviceId, teamId, saveName)
    CharacterDeathShown[deviceId] = nil
end
function BA_MainOnDeviceMoved(teamId, deviceId, temporaryDeviceId, saveName) -- 在设备移动完成后把COST贡献和延迟任务迁移到最终设备ID
    if temporaryDeviceId and temporaryDeviceId > 0 then
        Cost_MigrateDeviceState(temporaryDeviceId, deviceId)
        Cost_DetachContributor(temporaryDeviceId)
    end
    Cost_AttachContributor(deviceId, teamId, saveName)
end
function BA_MainOnDeviceRemoved(teamId, deviceId, saveName, showDeath) -- 对设备删除或摧毁进行幂等COST贡献清理并仅在设备仍有效时播放死亡表现
    if showDeath and costweapons[saveName] and not CharacterDeathShown[deviceId] then
        CharacterDeathShown[deviceId] = true
        if DeviceExists(deviceId) then
            local deathPos = GetDevicePosition(deviceId) -- 当前仍有效设备用于播放角色死亡表现的位置
            Characters_die(deathPos)
        end
    end
    Cost_DetachContributor(deviceId)
    data.costReloadPenalty[deviceId] = nil
end
function BA_MainOnDeviceTeamUpdated(oldTeamId, newTeamId, deviceId, saveName) -- 在设备换队后把已有COST贡献完整迁移到新队伍
    local info = data.costContributors[deviceId] -- 当前设备已有COST贡献记录
    if info then Cost_DetachContributor(deviceId) end
    Cost_AttachContributor(deviceId, newTeamId, saveName)
end
function BA_MainOnWeaponFired(teamId, saveName, weaponId, projectileNodeId,
                              projectileNodeIdFrom) -- 记录特殊射弹归属并处理角色主武器COST支付
    if BA_IsTrackedOrbitalProjectile(projectileNodeId) then
        data.orbitalProjectileTeams[projectileNodeId] = {teamId = teamId}
    end
    Cost_HandlePrimaryWeaponFired(teamId, saveName, weaponId, projectileNodeId,
                                  projectileNodeIdFrom)
end
function BA_MainOnProjectileDestroyed(nodeId, teamId, saveName, structureIdHit,
                                      destroyType) -- 在射弹销毁后清理轨道特殊射弹完整队伍归属记录
    data.orbitalProjectileTeams[nodeId] = nil
end
function BA_MainOnKey(key, down) -- 处理本地右键关闭提示（设置界面已交由 _MSF 框架，移除 Ctrl+T）
    if not down then return false end
    if key == "mouse right" then
        RemovePopup()
        return false
    end
    return false
end
function BA_MainOnControlActivated(name, code, doubleClick) -- 处理观察者COST界面显示隐藏按钮
    if name ~= "ObsToggleBtn" then return end
    obsUIvisible = not obsUIvisible
    local textValue = obsUIvisible and
                          BA_STRINGS.Language[language].scripts
                              .BA_COST_OBSTEAM_HIDE or
                          BA_STRINGS.Language[language].scripts
                              .BA_COST_OBSTEAM_SHOW -- 当前观察者按钮文字
    SetControlText("HUD", "ObsToggleBtn", textValue)
    UpdateObsCostBars()
end
function BA_MainOnGroupSelected(deviceId) -- 本地选中武器时显示实际COST消耗
    data.costSelectedWeaponId = deviceId
    Cost_UpdateSelectedWeaponText(deviceId)
end
function BA_MainOnGroupDeselected(deviceId) -- 本地取消选中武器时清理COST消耗提示
    data.costSelectedWeaponId = nil
    data.costSelectedWeaponText = nil -- 清掉文本缓存
    if ControlExists("HUD", "cost_weapons") then
        DeleteControl("HUD", "cost_weapons")
    end
end
RegisterEventHandler("Load", BA_MainLoad)
RegisterEventHandler("OnRestart", BA_MainRestart)
RegisterEventHandler("Update", BA_MainUpdate)
RegisterEventHandler("OnUpdate", BA_UpdateFireAnimations)
RegisterEventHandler("OnDeviceCreated", BA_MainOnDeviceCreated)
RegisterEventHandler("OnGroundDeviceCreated", BA_MainOnGroundDeviceCreated)
RegisterEventHandler("OnDeviceMoved", BA_MainOnDeviceMoved)
RegisterEventHandler("OnDeviceDestroyed",
                     function(teamId, deviceId, saveName, nodeA, nodeB, t) -- 设备被摧毁时执行主系统幂等清理
    BA_MainOnDeviceRemoved(teamId, deviceId, saveName, true)
end)
RegisterEventHandler("OnDeviceDeleted",
                     function(teamId, deviceId, saveName, nodeA, nodeB, t) -- 设备被主动删除时执行主系统幂等清理
    BA_MainOnDeviceRemoved(teamId, deviceId, saveName, true)
end)
RegisterEventHandler("OnDeviceTeamUpdated", BA_MainOnDeviceTeamUpdated)
RegisterEventHandler("OnWeaponFired", BA_MainOnWeaponFired)
RegisterEventHandler("OnProjectileDestroyed", BA_MainOnProjectileDestroyed)
RegisterEventHandler("OnKey", BA_MainOnKey)
RegisterEventHandler("OnControlActivated", BA_MainOnControlActivated)
RegisterEventHandler("OnGroupMemberSelected", BA_MainOnGroupSelected)
RegisterEventHandler("OnGroupMemberDeselected", BA_MainOnGroupDeselected)
RegisterEventHandler("OnLinkHit",
                     function(nodeIdA, nodeIdB, objectId, objectTeamId,
                              objectSaveName, damage, pos, reflectedByEnemy) -- 特殊射弹命中结构时执行轨道与联动逻辑
    ORBITAL(objectId, pos, BA_GetTrackedProjectileTeam(objectId, objectTeamId),
            NodeTeam(nodeIdA))
end)
RegisterEventHandler("OnTerrainHit",
                     function(terrainId, damage, projectileNodeId,
                              projectileSaveName, surfaceType, pos, normal,
                              reflectedByEnemy) -- 特殊射弹命中地形时使用开火时记录的完整队伍执行轨道逻辑
    ORBITAL(projectileNodeId, pos,
            BA_GetTrackedProjectileTeam(projectileNodeId, 0), 0)
end)
RegisterEventHandler("OnDeviceHit",
                     function(teamId, deviceId, saveName, newHealth,
                              projectileNodeId, projectileTeamId, pos,
                              reflectedByEnemy) -- 特殊射弹命中设备时执行轨道与联动逻辑
    ORBITAL(projectileNodeId, pos,
            BA_GetTrackedProjectileTeam(projectileNodeId, projectileTeamId),
            teamId)
end)
RegisterEventHandler("OnExecuteProjectileAction",
                     function(nodeId, saveName, pos, normal, hitType, hitTeamId,
                              hitSaveName) -- 特殊射弹执行空中碰撞动作时保留原有优香联动轨道逻辑
    if hitType == HIT_PROJECTILE then
        if hitSaveName == "BA_Yuuka2" or hitSaveName == "BA_Hoshino3R" or hitSaveName == "BA_Kurumi3R" or hitSaveName == "BA_MARIR2" then
            ORBITAL(nodeId, pos, BA_GetTrackedProjectileTeam(nodeId, 0), hitTeamId)
        end
    end
end)
-- 护盾 HUD：优香 / 玛丽开火后实时显示盾的剩余 HP 与剩余时间（DynamicUI，同 buff 提示口径）
local BA_SHIELD_MIN_ALPHA = 0.5 -- 护盾残血时的最低不透明度（0 HP 才降到 0）
local BA_SHIELD_HUD_CONFIG = {
    Yuuka = {
        projectile = "BA_Yuuka2",
        textKey = "BA_SHIELD_HUD_YUUKA",
        life = 35,
        maxHitpoints = 15000,
        colour = Colour(17, 147, 237, 255)
    },
    Mari = {
        projectile = "BA_MARIR2",
        textKey = "BA_SHIELD_HUD_MARI",
        life = 20,
        maxHitpoints = 2000,
        colour = Colour(255, 165, 20, 255)
    }
}
local BA_SHIELD_HUD_SCAN_SPAN = 1024 -- 从开火射弹节点向后扫描的节点号范围
local BA_SHIELD_HUD_RATE = math.max(1, math.floor((FrameRate or 30) * 0.1 + 0.5)) -- 护盾 HUD 约 0.1 秒一更（HP 要跟手；其它提示已改 1 秒）
local BA_SHIELD_HUD_SCAN_STEP = 64 -- 每帧最多扫描的节点数
local BA_SHIELD_HUD_GIVE_UP = 12 -- 超过这么多秒还没找到盾就放弃
local BA_SHIELD_HUD = {} -- 按武器ID保存的 HUD 记录
local function BA_ShieldHudClear(weaponId) -- 清掉一把武器对应的 HUD 记录与提示
    local entry = BA_SHIELD_HUD[weaponId]
    if not entry then return end
    entry.uiId = BA_HintClear(entry.uiId)
    BA_SHIELD_HUD[weaponId] = nil
end
local function BA_ShieldHudScan(entry) -- 在开火节点附近扫描出盾的射弹节点
    while entry.scanned < BA_SHIELD_HUD_SCAN_STEP and
        entry.scanCursor <= entry.baseId + BA_SHIELD_HUD_SCAN_SPAN do
        local nodeId = entry.scanCursor
        entry.scanCursor = entry.scanCursor + 1
        entry.scanned = entry.scanned + 1
        if IsNodeProjectile(nodeId) and
            GetNodeProjectileSaveName(nodeId) == entry.projectile then
            return nodeId
        end
    end
    if entry.scanCursor > entry.baseId + BA_SHIELD_HUD_SCAN_SPAN then
        entry.scanCursor = entry.baseId
    end
    return nil
end
RegisterEventHandler("OnWeaponFired",
                     function(teamId, saveName, weaponId, projectileNodeId) -- 优香/玛丽开火后开始跟踪其护盾
    local config = BA_SHIELD_HUD_CONFIG[saveName]
    if not config or not weaponId or not projectileNodeId or projectileNodeId <= 0 then
        return
    end
    BA_ShieldHudClear(weaponId)
    BA_SHIELD_HUD[weaponId] = {
        projectile = config.projectile,
        textKey = config.textKey,
        life = config.life,
        maxHitpoints = config.maxHitpoints,
        colour = config.colour,
        teamId = teamId,
        uiId = nil,
        baseId = projectileNodeId,
        scanCursor = projectileNodeId,
        scanned = 0,
        nodeId = nil,
        expireFrame = 0,
        startFrame = data.lastPhysicsFrame or 0
    }
end)
RegisterEventHandler("Update", function(frame) -- 每 10 帧（0.4 秒）刷新一次护盾 HUD（只显示本队护盾）
    if frame % BA_SHIELD_HUD_RATE ~= 0 then return end
    local localTeam = GetLocalTeamId()
    for weaponId, entry in pairs(BA_SHIELD_HUD) do
        if not entry.nodeId then
            entry.scanned = 0
            entry.nodeId = BA_ShieldHudScan(entry)
            if entry.nodeId then
                -- 2026-12-10 修：盾的寿命从"它自己生成"那刻算，不是从"HUD 认领到"那刻算。
                -- 优香盾是开火后约 1.2 秒才生成、玛丽盾是载体命中点生成，认领通常晚 1~3 秒，
                -- 按认领帧起算会让 HUD 比真实盾多活这么久（表现为"还剩 2~3 秒盾就没了"）。
                local age = 0
                if GetNodeAge then age = GetNodeAge(entry.nodeId) or 0 end
                local remainLife = entry.life - age
                if remainLife < 0 then remainLife = 0 end
                entry.expireFrame = frame + remainLife * FrameRate
            elseif frame > entry.startFrame + BA_SHIELD_HUD_GIVE_UP * FrameRate then
                BA_ShieldHudClear(weaponId)
            end
        elseif not IsNodeProjectile(entry.nodeId) then
            BA_ShieldHudClear(weaponId)
        else
            local hp = 0
            if GetProjectileAntiAirHitpoints then
                hp = GetProjectileAntiAirHitpoints(entry.nodeId) or 0
            end
            -- 盾越挨打越淡：满血 100% → 残血前最低 50%，0 HP 直接消失（2026-12-08 用户定规）
            -- 透明度变化不足 2% 就不重设，省掉每 3 帧一次的无效引擎调用
            if SetNodeProjectileAlpha and entry.maxHitpoints and
                entry.maxHitpoints > 0 then
                local ratio = hp / entry.maxHitpoints
                local alpha = 0
                if ratio > 0 then
                    alpha = BA_SHIELD_MIN_ALPHA +
                                (1 - BA_SHIELD_MIN_ALPHA) * ratio
                    if alpha > 1 then
                        alpha = 1
                    end
                end
                if entry.shownAlpha == nil or alpha == 0 or
                    math.abs(alpha - entry.shownAlpha) >= 0.02 then
                    entry.shownAlpha = alpha
                    SetNodeProjectileAlpha(entry.nodeId, alpha)
                end
            end
            local remain = (entry.expireFrame - frame) / FrameRate
            if remain <= 0 then
                BA_ShieldHudClear(weaponId)
            elseif entry.teamId ~= localTeam then
                entry.uiId = BA_HintClear(entry.uiId)
            else
                local template = BA_STRINGS.Language[language].scripts[entry.textKey]
                local text = string.format(template, hp, math.ceil(remain)) -- 2026-12-10：秒数整秒显示，未变化时缓存会跳过 CallScript
                entry.uiId = BA_HintSet(entry.uiId,
                                        "ShieldHUD_" .. tostring(weaponId), text,
                                        entry.colour)
            end
        end
    end
end)
RegisterEventHandler("OnRestart", function() -- 重开战斗清掉所有护盾 HUD
    for weaponId in pairs(BA_SHIELD_HUD) do
        BA_ShieldHudClear(weaponId)
    end
end)
Log("Blue Archive:RegisterScript")
dofile(path .. "/scripts/BA_Characters.lua")
dofile(path .. "/scripts/StatBoost.lua")
dofile(path .. "/scripts/GENERIC_UPGRADE_CONFIG.lua")
dofile(path .. "/scripts/StunSystem.lua")
dofile(path .. "/scripts/ChaosSystem.lua")
dofile(path .. "/scripts/DiscountSystem.lua")
dofile(path .. "/scripts/Weak.lua")
dofile(path .. "/scripts/DamageReduction.lua")
dofile(path .. "/scripts/ProjectileStructureDamageMultiplier.lua")
dofile(path .. "/scripts/Debug.lua")
-- 设置界面已交由 _MSF 框架，原 SettingsUI.lua 与 TipButton.lua 已移除
