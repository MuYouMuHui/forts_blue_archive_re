dofile("scripts/forts.lua")
dofile(path .. "/Utils.lua")
dofile(path .. "/stringsUTF8.lua")
dofile(path .. "/stringsUTF16.lua")
dofile(path .. "/scripts/EventHandler.lua")
dofile(path .. "/scripts/DynamicUI.lua")
dofile(path .. "/scripts/MSFClient.lua")

dofile(path .. "/Gu.lua")
dofile(path .. "/displayname.lua")
dofile(path .. "/publishedfileid.lua")

-- ==================== 二、全局开关、常量与共享状态 ====================
local FORCE_OBSERVER_MODE = false -- 调试时强制使用观察者COST界面的开关
local DEBUG_COST = false -- 调试时额外增加COST恢复和上限的开关
local MAX_COST_BARS = 10 -- 本地COST充能条最大显示数量
local BAR_WIDTH = 35 -- 单个COST充能条宽度
local BAR_HEIGHT = 18 -- 单个COST充能条高度
local BAR_GAP = 4 -- 相邻COST充能条间距
local RELOAD_PENALTY_SECONDS = 1 -- COST不足或眩晕后的装填惩罚延迟秒数
local BURST_FIRE_GAP_FRAMES = 50 -- 连发武器（RoundsEachBurst>1）：同一次开火后续发数在此帧窗口内视为同一发
local BA_SHOCKENAUGH_COST_PENALTY = 0.3 -- 什克诺夫主动期间敌方COST恢复速度固定扣减
local BA_SHOCKENAUGH_BOOK_MULTIPLIER_PENALTY = 0.2 -- 什克诺夫主动期间敌方COST恢复倍率扣减（与奥秘之书/精通证书同环节）
-- 随机事件配置：probability 为伊甸园条约开局触发概率（0~1，自填）；后续分支概率与时间点也在这里改
local BA_RANDOM_EVENT_CONFIG = {
    enabled = true,
    id = "EdenTreaty",
    probability = 0.25, -- 伊甸园：与凯撒债务、总力战、常规对局四分均等
    rollFrames = 1,
    introSeconds = 5,
    resultHoldSeconds = 8,
    treatyResolveSeconds = 750,
    treatySuccessProbability = 0.05,
    azusaBetraySeconds = 500,
    azusaBetrayProbability = 0.5,
    nagisaHinaSeconds = 1000,
    nagisaHinaDeathProbability = 0.15,
    mikaWitchSeconds = 1200,
    mikaWitchProbability = 0.25,
    kaiserDebtProbability = 0.25,
    kaiserDebtFirstCheckSeconds = 420,
    kaiserDebtIntervalSeconds = 240,
    kaiserDebtAmounts = {5000, 7500, 10000}, -- 按检测期数取应还矿量，超出表长后沿用最后一项
    totalAssaultProbability = 0.25, -- 总力战：与伊甸园、凯撒债务、常规对局四分均等
    totalAssaultMaterialUnlockSeconds = 900, -- 总力战：复合装甲/门 15:00 开放
    totalAssaultAliceUUnlockSeconds = 1500, -- 总力战：王女升级固定 25:00 开放
    totalAssaultDflCap = 4 -- 总力战：DFL 建造上限
}
local BA_RANDOM_EVENT_NONE_ID = "None"
local BA_RANDOM_EVENT_KAISER_DEBT_ID = "KaiserDebt"
local BA_RANDOM_EVENT_TOTAL_ASSAULT_ID = "TotalAssault"
-- 梓叛变切换：500 秒判定成功后用 EnableWeapon 关圣三一梓、开阿里乌斯梓（AzusaA 注册 enabled=false，仅叛变后放出，弹链自带强化数值）
local BA_AZUSA_ARIUS_SAVE = "AzusaA"
local BA_AZUSA_TRINITY_SAVE = "Azusa"
-- 未花魔女化切换：1200 秒判定成功后用 EnableWeapon 关原 Mika、开 MikaW（MikaW 注册 enabled=false 且不在 BA_HEAVY_WEAPONS 中，只在觉醒时放出）
local BA_MIKA_WITCH_SAVE = "MikaW"
local BA_MIKA_TRINITY_SAVE = "Mika"
-- 阿里乌斯主攻武器强化弹映射：伊甸园条约 95% 失败（阿里乌斯小队登场）后，这些武器射出的弹体替换为强化弹（直伤+100%、溅射+75%、半径+50% 在弹体定义里写死）
local BA_ARIUS_ELITE_PROJECTILE_SWAP = {
    Hiyori = { from = "BA_Hiyori", to = "BA_Hiyori_Elite", life = 60 },
    HiyoriS = { from = "BA_HiyoriS", to = "BA_HiyoriS_Elite", life = 60 },
    Misaki = { from = "BA_Misaki", to = "BA_Misaki_Elite", life = 60, keepAgeTrigger = true, spawnOffset = 100 },
    Saori = { from = "BA_Saori", to = "BA_Saori_Elite", life = 60, preserveVelocity = true, spawnOffset = 40 }
}
local FireAnimationState = {} -- 本地角色立绘动画状态表
local BAWarningSerial = 0 -- 开火字幕批次号，旧计时器只能清理自己那一批
local CostBarBgNames = {} -- 本地COST背景条控件名称表
local CostBarFgNames = {} -- 本地COST前景条控件名称表
local ObsBarBgNames = {} -- 观察者各队伍COST背景条名称表
local ObsBarFgNames = {} -- 观察者各队伍COST前景条名称表
local ObsTeamIds = {} -- 当前战斗实际存在的观察者队伍列表
local CostBarVisible = false -- 本地COST条当前是否可见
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

-- ==================== 三、COST 系统 ====================

-- ---------- 3.1 COST 配置数据 ----------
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

-- ==================== COST 恢复曲线 ====================
-- 学生武器基础 COST/s：小型 0.02 / 中型 0.04 / 大型 0.06 / 重型 0.08；辅助 0.02，4 个拐单独覆盖；DFL 不产出
local BA_COST_WEAPON_CLASSES = {
    { rate = 0.02, names = { "Serika2", "Serika", "Shiroko", "Hanako", "Reisa", "Hinata", "Junko", "Suzumi", "Kurumi", "Niko", "Koharu", "Miyako", "Hiyori", "HiyoriS" } },
    { rate = 0.04, names = { "Iori", "Nagisa", "Ibuki", "Maki", "SerikaS", "Hare", "Saki", "Momoi", "Azusa", "AzusaA", "Midori", "Kayoko", "Mutsuki", "Alice", "Hoshino", "Hibiki", "Yuzu", "Misaki" } },
    { rate = 0.06, names = { "Iroha2", "Iroha", "MomoiM", "Nozomi", "MidoriM", "AliceM", "HoshinoS", "Rei", "Nonomi", "YuzuM", "Hina", "Hina2", "Saori" } },
    { rate = 0.08, names = { "Otogi", "Mika", "MikaW", "AliceA", "AliceU", "Karin", "HoshinoA" } },
    { rate = 0.01, names = { "Ayane", "Mari", "Seia", "Miyu", "BA_Ui", "Atsuko", "Sena", "Yuuka", "Kei", "Hikari", "AzusaS" } },
}
local BA_COST_SUPPORT_OVERRIDES = { Miyu = 0.02, Kei = 0.05, Hikari = 0.04, AzusaS = 0.03 }
local BA_COST_WEAPON_SCHOOLS = {
    BA_Millennium = { "Maki", "Yuuka", "Hare", "Momoi", "Midori", "MomoiM", "MidoriM", "Yuzu", "YuzuM", "Alice", "AliceM", "AliceA", "AliceU", "Kei", "Hibiki", "Rei", "Karin" },
    BA_Threeinone = { "Suzumi", "Koharu", "Mari", "Hinata", "Azusa", "AzusaS", "Hanako", "BA_Ui", "Reisa", "Seia", "Nagisa", "Mika", "MikaW" },
    BA_Gehenna = { "Junko", "Iori", "Sena", "Kayoko", "Ibuki", "Iroha", "Iroha2", "Mutsuki", "Hina", "Hina2" },
    BA_AbydosHighSchool = { "Serika", "Serika2", "Ayane", "Shiroko", "Hoshino", "SerikaS", "HoshinoS", "HoshinoA", "Nonomi" },
    BA_SRTSchool = { "Miyako", "Saki", "Miyu", "Niko", "Kurumi", "Otogi" },
    BA_HighlanderSchool = { "Hikari", "Nozomi" },
    BA_AriusSatelliteSchool = { "Atsuko", "Hiyori", "HiyoriS", "AzusaA", "Misaki", "Saori" },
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
    MikaW = 6,
    Azusa = 5,
    AzusaA = 5,
    Misaki = 5,
    Saori = 4,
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

-- ---------- 3.2 COST 对外 API ----------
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

-- ---------- 3.3 COST 基础运算 ----------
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

-- ---------- 3.4 指挥官 COST 倍率 ----------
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
    ["commander-cf-phantom"] = 1,
} -- 各指挥官对全队 COST 恢复速度的倍率（只作用于恢复速度，不改上限）
function BA_CommanderCostMultiplierSet(teamIdArg, commanderKeyArg) -- 供指挥官脚本通过 CallScript 上报当前指挥官
    local targetTeam = tonumber(teamIdArg) or 0
    if targetTeam <= 0 then return 0 end
    local multiplier = BA_COMMANDER_COST_MULTIPLIERS[tostring(commanderKeyArg or "")]
    if multiplier == nil then return 0 end
    data.commanderCostMultiplier = data.commanderCostMultiplier or {}
    data.commanderKey = data.commanderKey or {}
    data.commanderCostMultiplier[targetTeam % (MAX_SIDES or 100)] = multiplier
    data.commanderKey[targetTeam % (MAX_SIDES or 100)] = tostring(commanderKeyArg or "")
    return 1
end

-- ---------- 3.5 COST 曲线计算与刷新 ----------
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
        local shockenaughPenalty = data.shockenaughCostPenalty and
                                       data.shockenaughCostPenalty[teamId % (MAX_SIDES or 100)]
        local shockenaughPenaltyActive = shockenaughPenalty and
                                             (shockenaughPenalty.expiresFrame or 0) > (data.lastPhysicsFrame or 0)
        local bookMultiplierValue = 1 + 0.08 * total.books - 0.15 * total.materialBooks
        if shockenaughPenaltyActive then
            bookMultiplierValue = bookMultiplierValue - BA_SHOCKENAUGH_BOOK_MULTIPLIER_PENALTY
        end
        local bookMultiplier = math.max(0, math.min(2.2, bookMultiplierValue))
        local staticNegative = total.staticNegative
        if shockenaughPenaltyActive then
            staticNegative = staticNegative - BA_SHOCKENAUGH_COST_PENALTY
        end
        local commanderMultiplier = 1
        if data.commanderCostMultiplier then
            commanderMultiplier = data.commanderCostMultiplier[teamId % (MAX_SIDES or 100)] or 1
        end
        local eventBaseBonus, eventLocked = BA_RandomEventGetCostEffects(teamId)
        total.eventBaseBonus = eventBaseBonus
        total.rate = ((total.staticPositive + studentRate + eventBaseBonus) * bookMultiplier + staticNegative) * commanderMultiplier
        if eventLocked then
            total.rate = 0
            total.limit = 0
        end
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

-- ---------- 3.6 COST 贡献者登记与初始化 ----------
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
function Cost_InitializeShared(gameStart) -- 初始化新战斗共享COST状态或恢复中途加入已有状态
    data.cost = data.cost or {}
    data.costrate = data.costrate or {}
    data.costlimit = data.costlimit or {}
    data.costContributors = data.costContributors or {}
    data.costComputedRate = data.costComputedRate or {}
    data.costComputedLimit = data.costComputedLimit or {}
    if gameStart then
        data.shockenaughCostPenalty = {}
        data.shockenaughActive = {}
    end
    data.shockenaughCostPenalty = data.shockenaughCostPenalty or {}
    data.shockenaughActive = data.shockenaughActive or {}
    data.GameTimeFrames = data.GameTimeFrames or 0
    data.costUnlocks = data.costUnlocks or
                           {AzusaS = false, Kei = false, AliceU = false, LARGE = false,
                            HEAVY = false, DEVUPG = false}
    data.costFreeze = data.costFreeze or {}
    data.costReloadPenalty = data.costReloadPenalty or {}
    data.orbitalProjectileTeams = data.orbitalProjectileTeams or {}
    data.phantomMoveOrigins = data.phantomMoveOrigins or {}
    data.phantomRevertSources = data.phantomRevertSources or {}
    data.phantomRevertTemps = data.phantomRevertTemps or {}
    data.lastPhysicsFrame = data.lastPhysicsFrame or 0
    data.World = GetWorldExtents()
    local teams = BA_GetActualTeamIds() -- 当前实例进入时重新发现的实际队伍列表
    for index = 1, #teams do Cost_EnsureTeam(teams[index]) end
end

-- ---------- 3.7 COST 扣费、技能触发与装填惩罚 ----------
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
local BA_SHOCKENAUGH_COST_SWAPS = {
    Momoi = "MomoiM",
    Midori = "MidoriM",
    Alice = "AliceM",
    AliceM = "AliceA",
    Hoshino = "HoshinoS",
    HoshinoS = "HoshinoA",
}
function Cost_GetActualWeaponCost(teamId, saveName) -- 计算折扣系统（多来源乘算）与Seia状态共同作用后的本次真实COST
    local costSaveName = saveName
    local shockenaughKey = teamId % (MAX_SIDES or 100)
    if data.shockenaughActive and data.shockenaughActive[shockenaughKey] and
        data.shockenaughActive[shockenaughKey] > (data.lastPhysicsFrame or 0) then
        local swappedSaveName = BA_SHOCKENAUGH_COST_SWAPS[saveName]
        if swappedSaveName and costweapons[swappedSaveName] then
            costSaveName = swappedSaveName
        end
    end
    local originalCost = costweapons[costSaveName] -- 武器基础COST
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
    projectileNodeId = BA_RandomEventTrySwapAriusProjectile(teamId, saveName, weaponId, projectileNodeId)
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
        if not isFrozen and not BA_RandomEventIsCostLocked(teamId) then
            teamaaddbcost(teamId, data.costrate[teamId] or 0)
        end
    end
end

-- ---------- 3.8 COST 界面（本地 / 观察者） ----------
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
            local rateValue = BA_RandomEventIsCostLocked(teamId) and 0 or (data.costrate[teamId] or 0) -- 当前观察队伍恢复速度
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
                           string.format("%+.2f", BA_RandomEventIsCostLocked(teamId) and 0 or (data.costrate[teamId] or 0)))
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

-- ==================== 四、角色与开火表现 ====================
STUData = {
    "Mika", "Azusa", "Suzumi", "Hanako", "Nagisa", "Yuuka", "Hare", "Momoi",
    "Midori", "Hinata", "Karin", "Alice", "Kei", "Seia", "Kayoko", "Junko",
    "Iori", "Mutsuki", "Hina", "Sena", "Iroha", "Ibuki", "Shiroko", "Hoshino",
    "Serika", "Ayane", "Miyako", "Saki", "Miyu", "Niko", "Kurumi", "Otogi",
    "Hikari", "Nozomi", "Maki", "Koharu", "AzusaS", "Mari", "BA_Ui", "Reisa",
    "Atsuko", "Yuzu", "YuzuM", "SerikaS", "HoshinoS", "HoshinoA", "AliceA",
    "AliceU","Hibiki","Rei","Nonomi","AzusaA","MikaW","Misaki","Saori"
} -- 全部角色武器SaveName列表

function HasDeviceInTeam(teamId, deviceName) -- 检查完整队伍中是否存在一个已经完成的指定设备
    if not teamId or teamId <= 0 or not deviceName or deviceName == "" then
        return false
    end
    return FindDeviceInstance(deviceName, teamId, false, 0) ~= -1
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
            index = 57,
            image = path .. "/ui/textures/character/Azusa.png",
            size = Vec3(520, 700, 0),
            offset = {125, 65},
            cn = "梓"
        },
        -- 梓（阿里乌斯）AzusaA：立绘独立为防毒面具梓，沿用原圣三一梓的 Vanitas 语音与台词
        ["AzusaA"] = {
            index = 2,
            image = path .. "/ui/textures/character/AzusaA.png",
            size = Vec3(522, 700, 0),
            offset = {125, 65},
            cn = "梓（阿里乌斯）"
        },
        ["MikaW"] = {
            index = 56,
            voice = "MikaW",
            image = path .. "/ui/textures/character/MikaW.png",
            size = Vec3(495, 800, 0),
            offset = {200, 20},
            cn = "未花（魔女）"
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
        -- 戒野 美咲 Misaki
        ["Misaki"] = {
            index = 58,
            image = path .. "/ui/textures/character/Misaki.png",
            size = Vec3(495.2, 740, 0),
            offset = {169, 80},
            cn = "美咲"
        },
        -- 锭前 纱织 Saori
        ["Saori"] = {
            index = 59,
            image = path .. "/ui/textures/character/Saori.png",
            size = Vec3(433.05, 740, 0),
            offset = {217, 80},
            cn = "纱织"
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
function BA_GetVoiceLine(name, voiceIndex) -- 取开火台词文本
    local index = getIndex(name)
    local list = index > 0 and BA_STRINGS.Language[language].wTList[index] or nil
    return (list and list[voiceIndex]) or ""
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
function BAFireEffect_control(suffix, offset) -- 兼容旧接口并由OnUpdate动画器统一接管角色立绘移动
    return
end
function warning_end(serial) -- 清理本地开火警告文本；带批次号时仅清理该批，防止旧字幕的定时清理误删新字幕
    if serial ~= nil and serial ~= BAWarningSerial then return end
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
    BAWarningSerial = BAWarningSerial + 1
    local warningSerial = BAWarningSerial -- 本次开火字幕批次号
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
    local textValue = BA_GetVoiceLine(name, voiceIndex) -- 当前角色开火提示文本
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
    ScheduleCall(5, warning_end, warningSerial)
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

-- ==================== 五、解锁与升级闸门 ====================
-- 定时解锁武器分组（开局 Enabled=false 隐藏，到点由 EnableWeapon 放出）
BA_LARGE_WEAPONS = {"Iroha", "HoshinoS", "MomoiM", "Nozomi", "MidoriM", "AliceM", "Rei", "Nonomi", "YuzuM", "Hina", "Saori"} -- 大型武器（12 分钟）
BA_HEAVY_WEAPONS = {"Otogi", "Mika", "AliceA", "Karin", "HoshinoA"} -- 重型武器（18 分钟，王女单独 40 分钟）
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
    if BA_RandomEventTotalAssaultTriggered then unlocked = unlocked or BA_RandomEventTotalAssaultTriggered() end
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
    local unlocked = data.costUnlocks and data.costUnlocks.AliceU == true and not BA_RandomEventIsTriggered()
    if BA_RandomEventTotalAssaultTriggered and BA_RandomEventTotalAssaultTriggered() then
        local seconds = tonumber(BA_RANDOM_EVENT_CONFIG.totalAssaultAliceUUnlockSeconds) or 1500
        unlocked = (data.GameTimeFrames or 0) >= seconds * FrameRate
    end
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
        elseif name ~= BA_AZUSA_ARIUS_SAVE and name ~= BA_MIKA_WITCH_SAVE and
            (not BA_RandomEventIsTriggered() or BA_RandomEventWeaponAllowed(name)) and
            (type(BA_RandomEventIsWeaponBuildBlocked) ~= "function" or not BA_RandomEventIsWeaponBuildBlocked(name)) and
            (type(BA_RandomEventIsWeaponEventBlocked) ~= "function" or not BA_RandomEventIsWeaponEventBlocked(name)) then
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
local BA_TEST_RANDOM_EVENT = false -- true = 随机事件走下面的测试秒数/概率覆盖值；false = 完全走正式 BA_RANDOM_EVENT_CONFIG
local BA_TEST_RANDOM_EVENT_CONFIG = {
    probability = 1, -- 伊甸园条约开局触发概率
    treatyResolveSeconds = 150, -- 2:30 条约判定
    treatySuccessProbability = 0, -- 0 = 必失败（放出阿里乌斯小队且不抑制后续小事件）；1 = 必成功（抑制 1000s/1200s）
    azusaBetraySeconds = 120, -- 2:00 梓叛变
    azusaBetrayProbability = 1,
    nagisaHinaSeconds = 180, -- 3:00 渚/日奈牺牲
    nagisaHinaDeathProbability = 1,
    mikaWitchSeconds = 200, -- 3:20 未花魔女化
    mikaWitchProbability = 1
}
local function BA_RandomEventParam(key) -- 取随机事件时间/概率参数（测试开关开启时优先用测试覆盖值）
    if BA_TEST_RANDOM_EVENT and BA_TEST_RANDOM_EVENT_CONFIG[key] ~= nil then
        return BA_TEST_RANDOM_EVENT_CONFIG[key]
    end
    return BA_RANDOM_EVENT_CONFIG[key]
end
-- ==================== [测试开关] 结束 ====================
-- 串联式解锁提示：同一时刻右上角只显示一条，倒计时到点原地换成解锁信息停留 10 秒后再切下一条
local BA_UNLOCK_HINT_HOLD = 10 -- 解锁信息停留秒数
local BA_UNLOCK_HINT_NAME = "unlock_hint_current" -- 串联提示固定控件名（同名 Show 会先立即删除旧控件再重建，无滑出残留）
local BA_UNLOCK_HINTS_NORMAL = {
    {key = "AzusaS", seconds = 600, hintKey = "BA_HINT_AZUSAS", unlockKey = "BA_UNLOCK_AZUSA",
     colour = Colour(230, 230, 230, 255)},
    {key = "DEVUPG", seconds = 600, hintKey = "BA_HINT_DEVUPG", unlockKey = "BA_UNLOCK_DEVUPG",
     colour = Colour(140, 220, 150, 255)},
    {key = "LARGE", seconds = 720, hintKey = "BA_HINT_LARGE", unlockKey = "BA_UNLOCK_LARGE",
     colour = Colour(120, 200, 255, 255)},
    {key = "HEAVY", seconds = 1080, hintKey = "BA_HINT_HEAVY", unlockKey = "BA_UNLOCK_HEAVY",
     colour = Colour(255, 150, 80, 255)},
    {key = "COMPOSITE", seconds = 1200, hintKey = "BA_HINT_COMPOSITE", unlockKey = "BA_UNLOCK_COMPOSITE",
     colour = Colour(175, 220, 245, 255)},
    {key = "KeyStone", seconds = 1800, hintKey = "BA_HINT_KEYSTONE", unlockKey = "BA_UNLOCK_KEYSTONE",
     colour = Colour(255, 190, 90, 255)},
    {key = "AliceU", seconds = 2400, hintKey = "BA_HINT_ALICEU", unlockKey = "BA_UNLOCK_AliceU",
     colour = Colour(230, 51, 70, 255)}
}
-- 随机事件「伊甸园条约」进行中：阿里乌斯科技开局解锁（学生暂锁），12:00 大型组只放行伊吕波（阿里乌斯 500s/750s 判定无倒计时行）
local BA_UNLOCK_HINTS_EVENT_EDEN = {
    {key = "AzusaS", seconds = 600, hintKey = "BA_HINT_AZUSAS", unlockKey = "BA_UNLOCK_AZUSA",
     colour = Colour(230, 230, 230, 255)},
    {key = "DEVUPG", seconds = 600, hintKey = "BA_HINT_DEVUPG", unlockKey = "BA_UNLOCK_DEVUPG",
     colour = Colour(140, 220, 150, 255)},
    {key = "LARGE", seconds = 720, hintKey = "BA_HINT_EVENT_IROHA", unlockKey = "BA_UNLOCK_EVENT_IROHA",
     colour = Colour(120, 200, 255, 255)},
    {key = "HEAVY", seconds = 1080, hintKey = "BA_HINT_EVENT_HEAVY", unlockKey = "BA_UNLOCK_EVENT_HEAVY",
     colour = Colour(255, 150, 80, 255)},
    {key = "COMPOSITE", seconds = 1200, hintKey = "BA_HINT_COMPOSITE", unlockKey = "BA_UNLOCK_COMPOSITE",
     colour = Colour(175, 220, 245, 255)},
    {key = "KeyStone", seconds = 1800, hintKey = "BA_HINT_KEYSTONE", unlockKey = "BA_UNLOCK_KEYSTONE",
     colour = Colour(255, 190, 90, 255)}
}
local BA_UNLOCK_HINTS_EVENT_TOTAL_ASSAULT = {
    {key = "COMPOSITE", seconds = 900, eventSecondsKey = "totalAssaultMaterialUnlockSeconds",
     hintKey = "BA_HINT_COMPOSITE", unlockKey = "BA_UNLOCK_COMPOSITE", colour = Colour(175, 220, 245, 255)},
    {key = "AliceU", seconds = 1500, eventSecondsKey = "totalAssaultAliceUUnlockSeconds",
     hintKey = "BA_HINT_ALICEU", unlockKey = "BA_UNLOCK_AliceU", colour = Colour(230, 51, 70, 255)}
}
local BA_UNLOCK_HINT_MODE = nil -- 当前提示表模式：normal / event / total_assault
local BA_UNLOCK_HINT_DONE = {} -- key -> true：已播过或已跳过的解锁节点（跨模式共用 key 不重复提示）
local BA_UNLOCK_HINT_CURRENT_KEY = nil -- 当前正在显示的条目 key
local BA_UNLOCK_HINT_PHASE = nil -- "countdown" / "hold"
local BA_UNLOCK_HINT_HOLD_END = 0 -- hold 阶段结束的游戏帧
local BA_UNLOCK_HINT_LAST_TEXT = nil -- 上次发送的文本（文本未变不重发跨脚本调用）
local BA_UNLOCK_HINT_ACTIVE = false -- 当前是否已经有一条存活的倒计时/解锁提示控件（存活时用 Update 原地改字，不重播滑入动画）
local function BA_ClearUnlockHintCurrent() -- 撤掉当前串联提示行并清空本地显示状态
    if BA_UNLOCK_HINT_ACTIVE then DynamicUI_Kill(BA_UNLOCK_HINT_NAME) end
    BA_UNLOCK_HINT_CURRENT_KEY = nil
    BA_UNLOCK_HINT_PHASE = nil
    BA_UNLOCK_HINT_HOLD_END = 0
    BA_UNLOCK_HINT_LAST_TEXT = nil
    BA_UNLOCK_HINT_ACTIVE = false
end
local function BA_UnlockHintSetText(text, duration, colour, allowUpdate)
    if allowUpdate and BA_UNLOCK_HINT_ACTIVE then
        local ok, res = pcall(DynamicUI_Update, BA_UNLOCK_HINT_NAME, text)
        if ok and res ~= -1 then
            BA_UNLOCK_HINT_LAST_TEXT = text
            return
        end
        BA_UNLOCK_HINT_ACTIVE = false
    end
    local shown = DynamicUI_Show("HUD", BA_UNLOCK_HINT_NAME, text, duration, colour)
    BA_UNLOCK_HINT_ACTIVE = not (type(shown) == "number" and shown < 0)
    BA_UNLOCK_HINT_LAST_TEXT = text
end
function BA_ResetUnlockHints() -- 重开战斗时清理提示状态
    BA_ClearUnlockHintCurrent()
    BA_UNLOCK_HINT_DONE = {}
    BA_UNLOCK_HINT_MODE = nil
end
local function BA_UnlockHintFormatCountdown(template, remainSeconds)
    return string.format(template, string.format("%d:%02d",
                                                 math.floor(remainSeconds / 60),
                                                 remainSeconds % 60))
end
local function BA_UnlockHintFindHint(hints, key) -- 在当前模式表中找指定 key 的条目
    for index = 1, #hints do
        if hints[index].key == key then return hints[index] end
    end
    return nil
end
local function BA_UnlockHintSeconds(hint, mode) -- 取提示条目对应解锁秒数
    if mode == "total_assault" then
        return tonumber(BA_RandomEventParam(hint.eventSecondsKey or "totalAssaultAliceUUnlockSeconds")) or hint.seconds
    end
    return BA_UnlockSeconds(hint.key, hint.seconds)
end
function BA_UpdateUnlockHints() -- 串联刷新：先出一条倒计时，到点换成解锁信息停 10 秒，再换下一条
    local frames = data.GameTimeFrames or 0
    local scripts = BA_STRINGS.Language[language].scripts
    local mode = BA_RandomEventIsTriggered() and "event" or "normal"
    if mode == "normal" and BA_RandomEventTotalAssaultTriggered() then mode = "total_assault" end
    local hints = BA_UNLOCK_HINTS_NORMAL
    if mode == "event" then hints = BA_UNLOCK_HINTS_EVENT_EDEN
    elseif mode == "total_assault" then hints = BA_UNLOCK_HINTS_EVENT_TOTAL_ASSAULT end
    if BA_UNLOCK_HINT_MODE ~= mode then
        BA_UNLOCK_HINT_MODE = mode
        BA_ClearUnlockHintCurrent()
        for index = 1, #hints do
            local h = hints[index]
            if not BA_UNLOCK_HINT_DONE[h.key] and
                frames >= BA_UnlockHintSeconds(h, mode) * FrameRate then
                BA_UNLOCK_HINT_DONE[h.key] = true
            end
        end
    end
    if BA_UNLOCK_HINT_CURRENT_KEY and
        not BA_UnlockHintFindHint(hints, BA_UNLOCK_HINT_CURRENT_KEY) then
        BA_ClearUnlockHintCurrent()
    end
    if BA_UNLOCK_HINT_PHASE == "hold" and frames >= BA_UNLOCK_HINT_HOLD_END then
        BA_ClearUnlockHintCurrent()
    end
    if BA_UNLOCK_HINT_PHASE == "countdown" and BA_UNLOCK_HINT_CURRENT_KEY then
        local hint = BA_UnlockHintFindHint(hints, BA_UNLOCK_HINT_CURRENT_KEY)
        local unlockFrames = BA_UnlockHintSeconds(hint, mode) * FrameRate
        if frames >= unlockFrames then
            BA_UNLOCK_HINT_DONE[hint.key] = true
            BA_UnlockHintSetText(scripts[hint.unlockKey],
                                 BA_UNLOCK_HINT_HOLD + 2, hint.colour, true)
            BA_UNLOCK_HINT_PHASE = "hold"
            BA_UNLOCK_HINT_HOLD_END = frames + BA_UNLOCK_HINT_HOLD * FrameRate
            return
        end
        local text = BA_UnlockHintFormatCountdown(scripts[hint.hintKey],
                                                 math.ceil((unlockFrames - frames) / FrameRate))
        if text ~= BA_UNLOCK_HINT_LAST_TEXT or not BA_UNLOCK_HINT_ACTIVE then
            BA_UnlockHintSetText(text, 999999, hint.colour, true)
        end
        return
    end
    local readyHint, readyFrames = nil, 0
    local nextHint, nextFrames = nil, 0
    for index = 1, #hints do
        local h = hints[index]
        if not BA_UNLOCK_HINT_DONE[h.key] then
            local unlockFrames = BA_UnlockHintSeconds(h, mode) * FrameRate
            if unlockFrames <= frames then
                if not readyHint or unlockFrames < readyFrames then
                    readyHint = h
                    readyFrames = unlockFrames
                end
            else
                if not nextHint or unlockFrames < nextFrames then
                    nextHint = h
                    nextFrames = unlockFrames
                end
            end
        end
    end
    if readyHint then
        BA_UNLOCK_HINT_DONE[readyHint.key] = true
        BA_UnlockHintSetText(scripts[readyHint.unlockKey],
                             BA_UNLOCK_HINT_HOLD + 2, readyHint.colour, false)
        BA_UNLOCK_HINT_CURRENT_KEY = readyHint.key
        BA_UNLOCK_HINT_PHASE = "hold"
        BA_UNLOCK_HINT_HOLD_END = frames + BA_UNLOCK_HINT_HOLD * FrameRate
        return
    end
    if nextHint then
        local text = BA_UnlockHintFormatCountdown(scripts[nextHint.hintKey],
                                                 math.ceil((nextFrames - frames) / FrameRate))
        BA_UnlockHintSetText(text, 999999, nextHint.colour, false)
        BA_UNLOCK_HINT_CURRENT_KEY = nextHint.key
        BA_UNLOCK_HINT_PHASE = "countdown"
        return
    end
    BA_ClearUnlockHintCurrent()
end
-- 解锁时间表（B12）：key 用于存档与测试开关；names 对两个阵营同时放出；popup 为可选弹窗
local BA_UNLOCK_SCHEDULE = {
    {key = "AzusaS", seconds = 600, names = {"AzusaS"}},
    {key = "DEVUPG", seconds = 600, names = {}, deviceUpgrades = true},
    {key = "LARGE", seconds = 720, names = BA_LARGE_WEAPONS},
    {key = "HEAVY", seconds = 1080, names = BA_HEAVY_WEAPONS},
    {key = "COMPOSITE", seconds = 1200, names = {"BA_composite", "BA_compositeDoor"}},
    {key = "Kei", seconds = 1440, names = {"Kei"}, eventBlocked = true,
     popup = {id = "KEI_UNLOCK", textKey = "BA_UNLOCK_KEI", seconds = 8,
              colour = Colour(230, 51, 230, 255)}},
    {key = "KeyStone", seconds = 1800, names = {"KeyStone"}},
    {key = "AliceU", seconds = 2400, names = {}, weaponUpgrades = true, eventBlocked = true}
}

function Cost_UpdateUnlocks() -- 在物理帧中按帧计数推进共享解锁状态
    local frames = data.GameTimeFrames or 0
    local eventActive = BA_RandomEventIsTriggered()
    if BA_RandomEventTotalAssaultTriggered and BA_RandomEventTotalAssaultTriggered() then
        local materialSeconds = tonumber(BA_RandomEventParam("totalAssaultMaterialUnlockSeconds")) or 900
        if not data.costUnlocks.COMPOSITE and frames >= materialSeconds * FrameRate then
            data.costUnlocks.COMPOSITE = true
            BA_EnableWeaponGroup({"BA_composite", "BA_compositeDoor"})
        end
        return
    end
    for index = 1, #BA_UNLOCK_SCHEDULE do
        local entry = BA_UNLOCK_SCHEDULE[index] -- 当前解锁条目
        if not data.costUnlocks[entry.key] and
            frames >= BA_UnlockSeconds(entry.key, entry.seconds) * FrameRate then
            data.costUnlocks[entry.key] = true
            if not (eventActive and entry.eventBlocked) then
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
end

-- ==================== 随机事件：伊甸园条约 ====================
-- 抽中后：只解锁格黑娜 + 圣三一 + 阿里乌斯科技（阿里乌斯学生 Atsuko/Hiyori 开关 off）；500s 判定梓叛变；750s 判定阿里乌斯小队（5% 签约成功恢复全部 / 95% 失败放出 Atsuko+Hiyori）
local BA_RANDOM_EVENT_EDEN_ALLOWED_WEAPONS = {
    DFL = true,
    Suzumi = true, Koharu = true, Mari = true, Hinata = true, Azusa = true, AzusaS = true,
    Hanako = true, BA_Ui = true, Reisa = true, Seia = true, Nagisa = true, Mika = true,
    Junko = true, Iori = true, Sena = true, Kayoko = true, Ibuki = true, Iroha = true,
    Iroha2 = true, Mutsuki = true, Hina = true, Hina2 = true,
    Atsuko = true, Hiyori = true, HiyoriS = true, Misaki = true, Saori = true
}
-- 抽中后锁掉的其他学院 BA 武器 + 原版白名单武器（格黑娜/圣三一/DFL 不在内；阿里乌斯学生单独由 DELAYED_WEAPONS 管）
local BA_RANDOM_EVENT_EDEN_LOCKED_WEAPONS = {
    "Maki", "Yuuka", "Hare", "Momoi", "Midori", "MomoiM", "MidoriM", "Yuzu", "YuzuM",
    "Alice", "AliceM", "AliceA", "AliceU", "Kei", "Hibiki", "Rei", "Karin",
    "Serika", "Serika2", "Ayane", "Shiroko", "Hoshino", "SerikaS", "HoshinoS", "HoshinoA", "Nonomi",
    "Miyako", "Saki", "Miyu", "Niko", "Kurumi", "Otogi", "Hikari", "Nozomi",
    "machinegun", "sniper", "laser", "magnabeam", "firebeam", "flak", "shotgun",
    "lightningbeam", "emp_beam"
}
local BA_RANDOM_EVENT_EDEN_ARIUS_STUDENT_WEAPONS = {"Atsuko", "Hiyori", "Misaki"} -- 阿里乌斯默认启用学生菜单武器：科技开局开，学生开关平时 off，750s 失败才 on（Saori 默认隐藏、走12分钟大型组，单独按条约状态开关以免重开被强制 on）
local BA_RANDOM_EVENT_EDEN_LOCKED_TECH = {
    "BA_Millennium", "BA_AbydosHighSchool", "BA_SRTSchool", "BA_HighlanderSchool"
}
local BA_RANDOM_EVENT_EDEN_ALLOWED_TECH = {"BA_Threeinone", "BA_Gehenna", "BA_AriusSatelliteSchool"}
-- 学校判定：只列学生武器；DFL 与原版白名单武器不在任何学院表里（school = "Other"）
local BA_RANDOM_EVENT_SCHOOL_LISTS = {
    Trinity = {"Suzumi", "Koharu", "Mari", "Hinata", "Azusa", "AzusaS", "Hanako", "BA_Ui", "Reisa", "Seia", "Nagisa", "Mika", "MikaW"},
    Gehenna = {"Junko", "Iori", "Sena", "Kayoko", "Ibuki", "Iroha", "Iroha2", "Mutsuki", "Hina", "Hina2"},
    Arius = {"Atsuko", "Hiyori", "HiyoriS", "AzusaA", "Misaki", "Saori"},
    Millennium = {"Maki", "Yuuka", "Hare", "Momoi", "Midori", "MomoiM", "MidoriM", "Yuzu", "YuzuM", "Alice", "AliceM", "AliceA", "AliceU", "Kei", "Hibiki", "Rei", "Karin"},
    Abydos = {"Serika", "Serika2", "Ayane", "Shiroko", "Hoshino", "SerikaS", "HoshinoS", "HoshinoA", "Nonomi"},
    SRT = {"Miyako", "Saki", "Miyu", "Niko", "Kurumi", "Otogi"},
    Highlander = {"Hikari", "Nozomi"}
}
local BA_RANDOM_EVENT_WEAPON_SCHOOL = {}
for school, list in pairs(BA_RANDOM_EVENT_SCHOOL_LISTS) do
    for index = 1, #list do BA_RANDOM_EVENT_WEAPON_SCHOOL[list[index]] = school end
end
local BA_RANDOM_EVENT_BADGE_NAME = "ba_random_event_active"
local BA_RANDOM_EVENT_BADGE_COLOUR = Colour(255, 210, 110, 255)
local BA_RANDOM_EVENT_INTRO_NAMES = {
    "BA_RandomEventIntro_Title", "BA_RandomEventIntro_Line1", "BA_RandomEventIntro_Line2"
}
local BA_RANDOM_EVENT_INTRO_TOKEN = 0 -- 开场文本的本地批次号，防止旧的定时清理误删新提示
local BA_RANDOM_EVENT_LOCAL_UI_SHOWN = false
local BA_RANDOM_EVENT_BADGE_PENDING = false
local BA_RANDOM_EVENT_BADGE_ID = nil -- 常驻提示的 DynamicUI 数字 id，用于结算后原地改字
local BA_RANDOM_EVENT_BUILD_BLOCKS_APPLIED = false
local BA_RANDOM_EVENT_MENU_SWITCH_KEY = nil -- 本地缓存：已下发的菜单开关组合键（避免每帧重复 EnableWeapon/EnableDevice）
local ReplacedProjectileMap = {} -- 开火原弹节点号 -> 替换后的强化弹节点号（本地映射，供后续 OnWeaponFired 处理器拿到有效新弹节点）

-- 主事件登记表：按顺序各做一次独立概率判定，先命中者生效；未配置/为 0 的事件不耗随机数
local BA_RANDOM_EVENT_TOTAL_ASSAULT_WEAPONS = {
    "Suzumi", "Koharu", "Mari", "Hinata", "Azusa", "AzusaS", "Hanako", "BA_Ui", "Reisa", "Seia", "Nagisa", "Mika", "MikaW",
    "Maki", "Yuuka", "Hare", "Momoi", "Midori", "MomoiM", "MidoriM", "Yuzu", "YuzuM", "Alice", "AliceM", "AliceA", "Kei", "Hibiki", "Rei", "Karin",
    "Junko", "Iori", "Sena", "Kayoko", "Ibuki", "Iroha", "Mutsuki", "Hina",
    "Serika", "Ayane", "Shiroko", "Hoshino", "SerikaS", "HoshinoS", "HoshinoA", "Nonomi",
    "Miyako", "Saki", "Miyu", "Niko", "Kurumi", "Otogi",
    "Hikari", "Nozomi",
    "Atsuko", "Hiyori", "AzusaA", "Misaki", "Saori",
    "DFL"
}
local BA_RANDOM_EVENT_TOTAL_ASSAULT_DEVICES = {
    "BA_Z", "BA_PX", "BA_PXR", "BA_APbattery", "BA_sensei", "BA_Millennium", "BA_Threeinone", "BA_Gehenna",
    "BA_AbydosHighSchool", "BA_SRTSchool", "BA_HighlanderSchool", "BA_AriusSatelliteSchool", "BA_Arona", "BA_Plana",
    "BA_BaseTile", "UltimateSkillBook", "MaterialBook", "KeyStone"
}
local BA_RANDOM_EVENT_TOTAL_ASSAULT_DFL_CAP_NORMAL = 2
local BA_RANDOM_EVENT_MAIN_ORDER = {BA_RANDOM_EVENT_TOTAL_ASSAULT_ID, BA_RANDOM_EVENT_KAISER_DEBT_ID, BA_RANDOM_EVENT_CONFIG.id}
local BA_RANDOM_EVENT_MAIN_EVENTS = {
    [BA_RANDOM_EVENT_NONE_ID] = {
        introTitleKey = "BA_RANDOM_EVENT_NORMAL_TITLE",
        introLine1Key = "BA_RANDOM_EVENT_NORMAL_LINE1",
        introLine2Key = "BA_RANDOM_EVENT_NORMAL_LINE2",
        badgeKey = "BA_RANDOM_EVENT_NORMAL_BADGE",
        titleColour = Colour(150, 220, 255, 255)
    },
    [BA_RANDOM_EVENT_CONFIG.id] = {
        probabilityKey = "probability",
        rollTag = "BA_RandomEvent_EdenTreatyRoll",
        introTitleKey = "BA_RANDOM_EVENT_EDEN_TITLE",
        introLine1Key = "BA_RANDOM_EVENT_EDEN_LINE1",
        introLine2Key = "BA_RANDOM_EVENT_EDEN_LINE2",
        badgeKey = "BA_RANDOM_EVENT_EDEN_BADGE",
        titleColour = Colour(255, 210, 110, 255)
    },
    [BA_RANDOM_EVENT_KAISER_DEBT_ID] = {
        probabilityKey = "kaiserDebtProbability",
        rollTag = "BA_RandomEvent_KaiserDebtRoll",
        introTitleKey = "BA_RANDOM_EVENT_KAISER_DEBT_TITLE",
        introLine1Key = "BA_RANDOM_EVENT_KAISER_DEBT_LINE1",
        introLine2Key = "BA_RANDOM_EVENT_KAISER_DEBT_LINE2",
        badgeKey = "BA_RANDOM_EVENT_KAISER_DEBT_BADGE",
        titleColour = Colour(255, 170, 90, 255)
    },
    [BA_RANDOM_EVENT_TOTAL_ASSAULT_ID] = {
        probabilityKey = "totalAssaultProbability",
        rollTag = "BA_RandomEvent_TotalAssaultRoll",
        introTitleKey = "BA_RANDOM_EVENT_TOTAL_ASSAULT_TITLE",
        introLine1Key = "BA_RANDOM_EVENT_TOTAL_ASSAULT_LINE1",
        introLine2Key = "BA_RANDOM_EVENT_TOTAL_ASSAULT_LINE2",
        badgeKey = "BA_RANDOM_EVENT_TOTAL_ASSAULT_BADGE",
        titleColour = Colour(120, 220, 255, 255)
    }
}

function BA_RandomEventTreatyTriggered() -- 本局是否抽中了「伊甸园条约」随机事件（无论后续成功/失败）
    local config = BA_RANDOM_EVENT_CONFIG
    if not config.enabled then return false end
    local state = data.baRandomEvent
    return state ~= nil and state.id == config.id and state.rolled == true and state.triggered == true
end

function BA_RandomEventMainTriggered() -- 本局是否抽中了任一主事件（不含旧小分支）
    local state = data.baRandomEvent
    return state ~= nil and state.rolled == true and state.triggered == true
end

function BA_RandomEventTotalAssaultTriggered() -- 本局是否抽中了「总力战」
    local config = BA_RANDOM_EVENT_CONFIG
    if not config.enabled then return false end
    local state = data.baRandomEvent
    return state ~= nil and state.id == BA_RANDOM_EVENT_TOTAL_ASSAULT_ID and state.rolled == true and state.triggered == true
end

function BA_RandomEventIsTriggered() -- 事件限制是否仍在生效：抽中后、且尚未走向“签约成功恢复普通对局”
    if not BA_RandomEventTreatyTriggered() then return false end
    return data.baRandomEvent.result ~= "success"
end

function BA_AriusEliteSquadActive() -- 阿里乌斯精英小队是否登场（伊甸园条约 95% 失败线）
    if not BA_RandomEventTreatyTriggered() then return false end
    return data.baRandomEvent.result == "failure"
end

function BA_RandomEventSmallResults() -- 各小分支的共享结果表（同队/双方共用一局结果，不重 roll）
    if type(data.baSmallRandomEvents) ~= "table" then data.baSmallRandomEvents = {} end
    return data.baSmallRandomEvents
end

function BA_RandomEventSmallResult(key) -- "azusa" / "mika" / "nagisa_hina"：nil=未判定/未产生结果
    local events = data.baSmallRandomEvents
    local state = events and events[key]
    return state and state.result or nil
end

function BA_RandomEventWeaponAllowed(saveName) -- 事件期间该武器是否仍允许由解锁流程放出
    return BA_RANDOM_EVENT_EDEN_ALLOWED_WEAPONS[saveName] == true
end

function BA_RandomEventGetSchool(saveName) -- 武器当前学校归属：AzusaA 恒属阿里乌斯；MikaW 恒属圣三一；梓叛变后原梓与梓（泳装）逻辑上归入阿里乌斯
    if (saveName == "Azusa" or saveName == "AzusaS") and BA_RandomEventSmallResult("azusa") == "betrayed" then
        return "Arius"
    end
    return BA_RANDOM_EVENT_WEAPON_SCHOOL[saveName] or "Other"
end

function BA_RandomEventIsAriusStudent(saveName)
    return BA_RandomEventGetSchool(saveName) == "Arius"
end

local function BA_RandomEventSetWeaponEnabled(saveName, enabled, side)
    if type(EnableWeapon) == "function" then pcall(EnableWeapon, saveName, enabled, side) end
end

local function BA_RandomEventSetDeviceEnabled(saveName, enabled, side)
    if type(EnableDevice) == "function" then pcall(EnableDevice, saveName, enabled, side) end
end

-- 签约成功恢复普通对局时，需要重新放出的“原本数据表默认启用”的武器（其余定时武器仍等各自时间表）
local BA_RANDOM_EVENT_NORMAL_DEFAULT_WEAPONS = {
    "Maki", "Yuuka", "Hare", "Momoi", "Midori", "Yuzu", "Alice", "Hibiki",
    "Serika", "Ayane", "Shiroko", "Hoshino", "SerikaS", "Miyako", "Saki", "Miyu", "Niko", "Kurumi", "Hikari",
    "machinegun", "sniper", "laser", "magnabeam", "firebeam", "flak", "shotgun", "lightningbeam", "emp_beam"
}
local function BA_RandomEventSetWeaponEnabledList(list, enabled, side)
    for index = 1, #list do BA_RandomEventSetWeaponEnabled(list[index], enabled, side) end
end
local function BA_RandomEventSetDeviceEnabledList(list, enabled, side)
    for index = 1, #list do BA_RandomEventSetDeviceEnabled(list[index], enabled, side) end
end

local function BA_RandomEventRestoreNormalRoster() -- 签约成功：恢复全部学院科技、默认武器、原版白名单（已过12分钟的完整大型组补发）
    for side = 1, 2 do
        BA_RandomEventSetWeaponEnabledList(BA_RANDOM_EVENT_NORMAL_DEFAULT_WEAPONS, true, side)
        if BA_LARGE_WEAPONS then BA_RandomEventSetWeaponEnabledList(BA_LARGE_WEAPONS, true, side) end
        BA_RandomEventSetWeaponEnabledList(BA_RANDOM_EVENT_EDEN_ARIUS_STUDENT_WEAPONS, true, side)
        BA_RandomEventSetDeviceEnabledList(BA_RANDOM_EVENT_EDEN_LOCKED_TECH, true, side)
        BA_RandomEventSetDeviceEnabledList(BA_RANDOM_EVENT_EDEN_ALLOWED_TECH, true, side)
    end
end

local function BA_RandomEventApplyMenuSwitches(force) -- 按当前共享状态统一下发菜单 EnableWeapon/EnableDevice 开关
    local treatyTriggered = BA_RandomEventTreatyTriggered()
    local treatyResult = treatyTriggered and data.baRandomEvent.result or nil
    local azusaResult = BA_RandomEventSmallResult("azusa")
    local mikaResult = BA_RandomEventSmallResult("mika")
    local nagisaHinaResult = BA_RandomEventSmallResult("nagisa_hina")
    local totalAssault = BA_RandomEventTotalAssaultTriggered()
    local stateKey = tostring(treatyTriggered) .. "|" .. tostring(treatyResult) .. "|" ..
        tostring(azusaResult) .. "|" .. tostring(mikaResult) .. "|" .. tostring(nagisaHinaResult) .. "|" .. tostring(totalAssault)
    local dedup = not force and BA_RANDOM_EVENT_MENU_SWITCH_KEY == stateKey
    if dedup and type(GetDeviceEnabled) ~= "function" then return end
    BA_RANDOM_EVENT_MENU_SWITCH_KEY = stateKey

    local azusaBetrayed = azusaResult == "betrayed"
    local mikaAwakened = mikaResult == "awakened"
    local nagisaFallen = nagisaHinaResult == "fallen"
    local treatyNormal = treatyTriggered and treatyResult == "success"
    local ariusSquadOut = treatyTriggered and treatyResult == "failure"
    local canSet = type(GetDeviceEnabled) == "function"
    local function setWeaponChecked(name, enabled, side)
        if not dedup or not canSet or GetDeviceEnabled(name, side) ~= enabled then
            BA_RandomEventSetWeaponEnabled(name, enabled, side)
        end
    end
    local function setDeviceChecked(name, enabled, side)
        if not dedup or not canSet or GetDeviceEnabled(name, side) ~= enabled then
            BA_RandomEventSetDeviceEnabled(name, enabled, side)
        end
    end

    for side = 1, 2 do
        if totalAssault then
            for i = 1, #BA_RANDOM_EVENT_TOTAL_ASSAULT_WEAPONS do
                setWeaponChecked(BA_RANDOM_EVENT_TOTAL_ASSAULT_WEAPONS[i], true, side)
            end
        else
            setWeaponChecked(BA_AZUSA_ARIUS_SAVE, azusaBetrayed, side)
            if mikaAwakened then
                setWeaponChecked(BA_MIKA_TRINITY_SAVE, false, side)
                setWeaponChecked(BA_MIKA_WITCH_SAVE, true, side)
            else
                setWeaponChecked(BA_MIKA_WITCH_SAVE, false, side)
            end

            if treatyTriggered and not treatyNormal then
                for i = 1, #BA_RANDOM_EVENT_EDEN_ALLOWED_TECH do
                    setDeviceChecked(BA_RANDOM_EVENT_EDEN_ALLOWED_TECH[i], true, side)
                end
                for i = 1, #BA_RANDOM_EVENT_EDEN_LOCKED_TECH do
                    setDeviceChecked(BA_RANDOM_EVENT_EDEN_LOCKED_TECH[i], false, side)
                end
                for i = 1, #BA_RANDOM_EVENT_EDEN_LOCKED_WEAPONS do
                    setWeaponChecked(BA_RANDOM_EVENT_EDEN_LOCKED_WEAPONS[i], false, side)
                end
                for i = 1, #BA_RANDOM_EVENT_EDEN_ARIUS_STUDENT_WEAPONS do
                    setWeaponChecked(BA_RANDOM_EVENT_EDEN_ARIUS_STUDENT_WEAPONS[i], ariusSquadOut, side)
                end
                if not ariusSquadOut then
                    setWeaponChecked("Saori", false, side)
                elseif data.costUnlocks and data.costUnlocks.LARGE then
                    setWeaponChecked("Saori", true, side)
                end
                setWeaponChecked("DFL", true, side)
                setWeaponChecked("Azusa", not azusaBetrayed, side)
            else
                setWeaponChecked("Azusa", not azusaBetrayed, side)
            end

            if nagisaFallen then
                setWeaponChecked("Nagisa", false, side)
                setWeaponChecked("Hina", false, side)
            end
        end
    end
    if not dedup and treatyNormal then BA_RandomEventRestoreNormalRoster() end
end

local BA_RANDOM_EVENT_KNOWN_WEAPONS = {}
for _, list in pairs(BA_RANDOM_EVENT_SCHOOL_LISTS) do
    for i = 1, #list do BA_RANDOM_EVENT_KNOWN_WEAPONS[list[i]] = true end
end
for _, name in ipairs({"DFL", "Iroha2", "Hina2", "Serika2", "AliceU"}) do
    BA_RANDOM_EVENT_KNOWN_WEAPONS[name] = true
end
for name in pairs({machinegun = true, sniper = true, laser = true, magnabeam = true, firebeam = true,
                   flak = true, shotgun = true, lightningbeam = true, emp_beam = true}) do
    BA_RANDOM_EVENT_KNOWN_WEAPONS[name] = true
end

local function BA_RandomEventIsWeaponEventBlocked(saveName) -- 仅判断武器是否被当前事件规则禁止（绝不拦截任何科技/资源装置）
    if BA_RandomEventTotalAssaultTriggered() then return false end
    if not BA_RANDOM_EVENT_KNOWN_WEAPONS[saveName] then return false end
    if saveName == "Hina2" or saveName == "Iroha2" or saveName == "Serika2" or saveName == "AliceU" then return false end
    if saveName == BA_AZUSA_ARIUS_SAVE then return BA_RandomEventSmallResult("azusa") ~= "betrayed" end
    if saveName == BA_MIKA_WITCH_SAVE then return BA_RandomEventSmallResult("mika") ~= "awakened" end
    if saveName == BA_AZUSA_TRINITY_SAVE and BA_RandomEventSmallResult("azusa") == "betrayed" then return true end
    if saveName == BA_MIKA_TRINITY_SAVE and BA_RandomEventSmallResult("mika") == "awakened" then return true end
    if BA_RandomEventSmallResult("nagisa_hina") == "fallen" and (saveName == "Nagisa" or saveName == "Hina") then return true end
    if BA_RandomEventIsTriggered() then
        if saveName == "Hiyori" or saveName == "Atsuko" or saveName == "Misaki" or saveName == "Saori" then
            if data.baRandomEvent.result ~= "failure" then return true end
        elseif not BA_RANDOM_EVENT_EDEN_ALLOWED_WEAPONS[saveName] then
            if saveName == "Mika" and data.costUnlocks and data.costUnlocks.HEAVY then return false end
            return true
        end
    end
    return false
end
local function BA_RandomEventEnforceBuildGate(deviceId, saveName, upgradedId)
    if not saveName or not deviceId then return false end
    if not BA_RandomEventIsWeaponEventBlocked(saveName) then return false end
    if type(DeleteDeviceById) ~= "function" then return false end
    if DeviceExists(deviceId) then
        Cost_DetachContributor(deviceId)
        if data.costReloadPenalty then data.costReloadPenalty[deviceId] = nil end
        pcall(DeleteDeviceById, deviceId)
    end
    return true
end

local function BA_RandomEventApplyEdenRestrictions() -- 本地首帧下发事件闸门（与菜单开关一起）
    BA_RandomEventApplyMenuSwitches(true)
end

-- 删除场上所有指定 SaveName 的装置/武器（含在建）：立即移除且不走回收过程
local function BA_RandomEventRemoveExistingDevices(saveNames)
    if type(DeleteDeviceById) ~= "function" or type(GetDeviceCount) ~= "function" then return end
    local target = type(saveNames) == "table" and saveNames or {saveNames}
    local lookup = {}
    for i = 1, #target do lookup[target[i]] = true end
    local teams = BA_GetActualTeamIds()
    for t = 1, #teams do
        local teamId = teams[t]
        local count = GetDeviceCount(teamId) or 0
        local ids = {}
        for i = 0, count - 1 do
            local did = GetDeviceId(teamId, i)
            if did and did > 0 and DeviceExists(did) and lookup[GetDeviceType(did)] then
                ids[#ids + 1] = did
            end
        end
        for i = 1, #ids do
            local did = ids[i]
            if DeviceExists(did) then
                if type(IsWeapon) == "function" and IsWeapon(did) and type(EndFireWeapon) == "function" then
                    pcall(EndFireWeapon, did)
                end
                Cost_DetachContributor(did)
                data.costReloadPenalty[did] = nil
                local ok = pcall(DeleteDeviceById, did)
                if not ok and type(DestroyDeviceById) == "function" then
                    pcall(DestroyDeviceById, did)
                end
            end
        end
    end
    Cost_RefreshAllTeams()
end
local BA_RANDOM_EVENT_REMOVED_TAG = "baRandomEventRemoved"
local function BA_RandomEventRemoveDevicesOnce(flagKey, saveNames)
    data[BA_RANDOM_EVENT_REMOVED_TAG] = data[BA_RANDOM_EVENT_REMOVED_TAG] or {}
    if data[BA_RANDOM_EVENT_REMOVED_TAG][flagKey] then return end
    BA_RandomEventRemoveExistingDevices(saveNames)
    data[BA_RANDOM_EVENT_REMOVED_TAG][flagKey] = true
end

-- ---------- 阿里乌斯精英强化弹替换（条约 750s 失败后强化主攻：Hiyori / HiyoriS / Misaki / Saori；辅助 Atsuko 不强化） ----------
function BA_RandomEventTrySwapAriusProjectile(teamId, saveName, weaponId, projectileNodeId)
    if not BA_AriusEliteSquadActive() then return projectileNodeId end
    local spec = BA_ARIUS_ELITE_PROJECTILE_SWAP[saveName]
    if not spec or not projectileNodeId or projectileNodeId <= 0 then return projectileNodeId end
    if not NodeExists(projectileNodeId) or not IsNodeProjectile(projectileNodeId) or
        GetNodeProjectileSaveName(projectileNodeId) ~= spec.from then
        return projectileNodeId
    end
    local pos = NodePosition(projectileNodeId)
    local vel = NodeVelocity(projectileNodeId)
    if not pos or not vel then return projectileNodeId end
    local ageTrigger = nil
    if spec.keepAgeTrigger and type(GetNodeProjectileAgeTrigger) == "function" then
        ageTrigger = GetNodeProjectileAgeTrigger(projectileNodeId)
    end
    local vx, vy = vel.x, vel.y
    local speed = math.sqrt(vx * vx + vy * vy)
    if speed < 1 and not spec.preserveVelocity then
        local angle = math.rad(GetDeviceAngle(weaponId) or 0)
        vx, vy = math.cos(angle) * 12000, math.sin(angle) * 12000
        speed = 12000
    end
    local spawnOffset = spec.spawnOffset or 100
    local forwardX, forwardY = 0, 0
    if speed > 0 then
        forwardX, forwardY = vx / speed, vy / speed
    end
    local spawnX = pos.x + forwardX * spawnOffset
    local spawnY = pos.y + forwardY * spawnOffset
    local velCopy = Vec3(vx, vy, 0)
    local newProj = dlc2_CreateProjectile(spec.to, "TANK_EXP", teamId,
                                          Vec3(spawnX, spawnY, 0), velCopy, spec.life)
    if type(newProj) == "number" and newProj > 0 and NodeExists(newProj) then
        if ageTrigger ~= nil and ageTrigger > 0 and type(SetNodeProjectileAgeTrigger) == "function" then
            pcall(SetNodeProjectileAgeTrigger, newProj, ageTrigger)
        end
        DestroyProjectile(projectileNodeId)
        ReplacedProjectileMap[projectileNodeId] = newProj
        return newProj
    end
    Log("BA Arius elite projectile swap failed for " .. tostring(spec.to) .. ", keeping original")
    return projectileNodeId
end
function BA_GetReplacedProjectileNodeId(oldNodeId) -- 供 StatBoost.lua 的 OnWeaponFired 把旧弹节点号映射到新强化弹
    return ReplacedProjectileMap[oldNodeId]
end

local function BA_RandomEventDeleteIntroControls()
    for index = 1, #BA_RANDOM_EVENT_INTRO_NAMES do
        local name = BA_RANDOM_EVENT_INTRO_NAMES[index]
        if ControlExists("", name) then DeleteControl("", name) end
    end
end

local BA_RANDOM_EVENT_SMALL_UI_NAMES = {
    azusa = "ba_small_event_azusa", mika = "ba_small_event_mika", nagisa_hina = "ba_small_event_nagisa_hina"
}
local BA_RANDOM_EVENT_RESULT_COLOURS = {
    bad = Colour(255, 110, 110, 255), purple = Colour(205, 130, 255, 255)
}

local function BA_RandomEventClearLocalUI() -- 清理本客户端的事件开场文本、常驻提示、一次性结果提示与本地缓存
    BA_RANDOM_EVENT_INTRO_TOKEN = BA_RANDOM_EVENT_INTRO_TOKEN + 1
    BA_RandomEventDeleteIntroControls()
    DynamicUI_Kill(BA_RANDOM_EVENT_BADGE_NAME)
    for _, name in pairs(BA_RANDOM_EVENT_SMALL_UI_NAMES) do DynamicUI_Kill(name) end
    BA_RANDOM_EVENT_LOCAL_UI_SHOWN = false
    BA_RANDOM_EVENT_BADGE_PENDING = false
    BA_RANDOM_EVENT_BADGE_ID = nil
    BA_RANDOM_EVENT_BUILD_BLOCKS_APPLIED = false
    BA_RANDOM_EVENT_MENU_SWITCH_KEY = nil
    ReplacedProjectileMap = {}
end

local function BA_RandomEventBadgeText()
    local scripts = BA_STRINGS.Language[language].scripts
    local state = data.baRandomEvent
    if state and state.rolled then
        if state.triggered and state.id == BA_RANDOM_EVENT_CONFIG.id then
            if state.result == "success" then return scripts.BA_RANDOM_EVENT_EDEN_BADGE_SUCCESS end
            if state.result == "failure" then return scripts.BA_RANDOM_EVENT_EDEN_BADGE_FAILURE end
            return scripts.BA_RANDOM_EVENT_EDEN_BADGE
        end
        local definition = BA_RANDOM_EVENT_MAIN_EVENTS[state.id]
        if definition and definition.badgeText then
            local text = definition.badgeText(state)
            if text then return text end
        end
        if definition and definition.badgeKey then return scripts[definition.badgeKey] end
    end
    return scripts.BA_RANDOM_EVENT_EDEN_BADGE
end

local function BA_RandomEventRefreshBadge() -- 结果变化时原地更新常驻 DUI（尚在开场/未挂出时由 Update 补挂）
    if not BA_RandomEventMainTriggered() then return end
    if BA_RANDOM_EVENT_BADGE_PENDING or not BA_RANDOM_EVENT_LOCAL_UI_SHOWN then return end
    local text = BA_RandomEventBadgeText()
    if type(BA_RANDOM_EVENT_BADGE_ID) == "number" and BA_RANDOM_EVENT_BADGE_ID > 0 then
        local ok, result = pcall(DynamicUI_Update, BA_RANDOM_EVENT_BADGE_ID, text)
        if ok and (result == 1 or result == true) then return end
    end
    local result = DynamicUI_Show("HUD", BA_RANDOM_EVENT_BADGE_NAME, text, 999999, BA_RANDOM_EVENT_BADGE_COLOUR)
    if not (type(result) == "number" and result < 0) then BA_RANDOM_EVENT_BADGE_ID = result end
end

local function BA_RandomEventShowTransient(key, textKey, colour) -- 小随机事件结果：仅右上角 DUI，不常驻，不显示判定过程/倒计时
    local scripts = BA_STRINGS.Language[language].scripts
    local text = scripts[textKey]
    if not text then return end
    DynamicUI_Show("HUD", BA_RANDOM_EVENT_SMALL_UI_NAMES[key], text,
                   BA_RANDOM_EVENT_CONFIG.resultHoldSeconds, colour or BA_RANDOM_EVENT_RESULT_COLOURS.bad)
end

function BA_RandomEventIsWeaponBuildBlocked(saveName) -- 阻止定时解锁/菜单开关重新放出被事件替换或禁造的武器
    if BA_RandomEventTotalAssaultTriggered() then return false end
    if saveName == BA_AZUSA_ARIUS_SAVE then return BA_RandomEventSmallResult("azusa") ~= "betrayed" end
    if saveName == BA_MIKA_WITCH_SAVE then return BA_RandomEventSmallResult("mika") ~= "awakened" end
    if saveName == BA_AZUSA_TRINITY_SAVE and BA_RandomEventSmallResult("azusa") == "betrayed" then return true end
    if saveName == BA_MIKA_TRINITY_SAVE and BA_RandomEventSmallResult("mika") == "awakened" then return true end
    return BA_RandomEventSmallResult("nagisa_hina") == "fallen" and (saveName == "Nagisa" or saveName == "Hina")
end

function BA_RandomEventIntroEnd(token) -- ScheduleCall 回调必须是全局函数；开场文本结束后挂出右上角常驻 DUI
    if token ~= BA_RANDOM_EVENT_INTRO_TOKEN then return end
    BA_RandomEventDeleteIntroControls()
    BA_RANDOM_EVENT_BADGE_PENDING = true
end

local function BA_RandomEventAddCenteredText(name, text, y, style, colour)
    if ControlExists("", name) then DeleteControl("", name) end
    AddTextControl("", name, text, ANCHOR_TOP_CENTER, Vec3(0, y, 0), false, style)
    SetControlColour("", name, colour)
    if type(CenterControl) == "function" then
        CenterControl("", name, true, false)
    end
end

local function BA_RandomEventShowIntro()
    local scripts = BA_STRINGS.Language[language].scripts
    local config = BA_RANDOM_EVENT_CONFIG
    local token = BA_RANDOM_EVENT_INTRO_TOKEN
    local state = data.baRandomEvent
    local definition = state and BA_RANDOM_EVENT_MAIN_EVENTS[state.id] or BA_RANDOM_EVENT_MAIN_EVENTS[config.id]
    BA_RandomEventAddCenteredText(BA_RANDOM_EVENT_INTRO_NAMES[1],
                                  scripts[definition.introTitleKey], 235,
                                  "Heading", definition.titleColour)
    BA_RandomEventAddCenteredText(BA_RANDOM_EVENT_INTRO_NAMES[2],
                                  scripts[definition.introLine1Key], 310,
                                  "Normal", Colour(245, 240, 225, 255))
    BA_RandomEventAddCenteredText(BA_RANDOM_EVENT_INTRO_NAMES[3],
                                  scripts[definition.introLine2Key], 340,
                                  "Normal", Colour(245, 240, 225, 255))
    ScheduleCall(config.introSeconds, BA_RandomEventIntroEnd, token)
end

local function BA_RandomEventChance(probability, tag) -- 同步随机判定：0/1 必不/必中，中间值走确定性 GetRandomFloat
    local value = tonumber(probability) or 0
    if value <= 0 then return false end
    if value >= 1 then return true end
    return GetRandomFloat(0, 1, tag) < value
end

local function BA_KaiserDebtCostBonus(successfulPayments) -- 第 n 次成功还债后的总基础加成，不随失败清零或重计
    local count = tonumber(successfulPayments) or 0
    if count <= 0 then return 0 end
    return math.sqrt(1 + count) / 10
end

function BA_RandomEventGetCostEffects(teamId) -- COST 曲线读取的主事件修正：基础恢复加成、是否封锁恢复与上限
    local state = data.baRandomEvent
    if not (state and state.triggered and state.id == BA_RANDOM_EVENT_KAISER_DEBT_ID) then return 0, false end
    local debt = state.kaiserDebt
    local teamState = type(debt) == "table" and type(debt.teams) == "table" and debt.teams[teamId] or nil
    if type(teamState) ~= "table" then return 0, false end
    if teamState.defaulted == true then return 0, true end
    return BA_KaiserDebtCostBonus(teamState.successfulPayments), false
end

function BA_RandomEventIsCostLocked(teamId)
    local _, locked = BA_RandomEventGetCostEffects(teamId)
    return locked
end

function BA_RandomEventStartKaiserDebt(state)
    state.kaiserDebt = { teams = {} }
end

local function BA_KaiserDebtRequiredMetal(period)
    local amounts = BA_RandomEventParam("kaiserDebtAmounts")
    if type(amounts) ~= "table" or #amounts == 0 then return nil end
    local amount = tonumber(amounts[period] or amounts[#amounts])
    if amount == nil or amount < 0 then return nil end
    return amount
end

local function BA_KaiserDebtDueSeconds(period)
    local firstSeconds = tonumber(BA_RandomEventParam("kaiserDebtFirstCheckSeconds"))
    local intervalSeconds = tonumber(BA_RandomEventParam("kaiserDebtIntervalSeconds"))
    if firstSeconds == nil or intervalSeconds == nil or firstSeconds <= 0 or intervalSeconds <= 0 then return nil end
    return firstSeconds + (period - 1) * intervalSeconds
end

local function BA_KaiserDebtFormatMetal(amount)
    if amount == math.floor(amount) then return string.format("%.0f", amount) end
    return string.format("%.2f", amount)
end

local function BA_KaiserDebtFormatDueTime(dueSeconds)
    local totalSeconds = math.max(0, math.floor(dueSeconds + 0.5))
    return string.format("%d:%02d", math.floor(totalSeconds / 60), totalSeconds % 60)
end

local function BA_RandomEventKaiserDebtBadgeText(state)
    local scripts = BA_STRINGS.Language[language].scripts
    local debt = state and state.kaiserDebt
    local completed = type(debt) == "table" and tonumber(debt.checksCompleted) or 0
    local nextPeriod = completed + 1
    local amount = BA_KaiserDebtRequiredMetal(nextPeriod)
    local dueSeconds = BA_KaiserDebtDueSeconds(nextPeriod)
    local template = scripts.BA_RANDOM_EVENT_KAISER_DEBT_BADGE_NEXT
    if amount == nil or dueSeconds == nil or type(template) ~= "string" then
        return scripts.BA_RANDOM_EVENT_KAISER_DEBT_BADGE
    end
    return string.format(template, BA_KaiserDebtFormatMetal(amount), BA_KaiserDebtFormatDueTime(dueSeconds))
end

local function BA_RandomEventShowKaiserDebtResult(notice) -- 只向本地参战队伍提示自己的结算结果
    if not notice then return end
    local scripts = BA_STRINGS.Language[language].scripts
    local template
    local colour
    if notice.outcome == "paid" then
        template = scripts.BA_RANDOM_EVENT_KAISER_DEBT_PAID
        colour = Colour(140, 230, 170, 255)
    elseif notice.outcome == "recovered" then
        template = scripts.BA_RANDOM_EVENT_KAISER_DEBT_RECOVERED
        colour = Colour(255, 210, 110, 255)
    else
        template = scripts.BA_RANDOM_EVENT_KAISER_DEBT_DEFAULT
        colour = BA_RANDOM_EVENT_RESULT_COLOURS.bad
    end
    if type(template) ~= "string" then return end
    local text
    if notice.outcome == "defaulted" then
        text = string.format(template, notice.period)
    else
        text = string.format(template, notice.period, BA_KaiserDebtFormatMetal(notice.required), notice.bonus)
    end
    DynamicUI_Show("HUD", "ba_event_kaiser_debt_result", text, BA_RANDOM_EVENT_CONFIG.resultHoldSeconds, colour)
end

function BA_RandomEventUpdateKaiserDebt(gameFrames, state)
    if not (state and state.triggered and state.id == BA_RANDOM_EVENT_KAISER_DEBT_ID) then return end
    if BA_KaiserDebtRequiredMetal(1) == nil or BA_KaiserDebtDueSeconds(1) == nil then return end
    local debt = state.kaiserDebt
    if type(debt) ~= "table" then
        debt = {}
        state.kaiserDebt = debt
    end
    debt.teams = type(debt.teams) == "table" and debt.teams or {}
    local completed = tonumber(debt.checksCompleted) or 0
    local period = completed + 1
    local dueSeconds = BA_KaiserDebtDueSeconds(period)
    if dueSeconds == nil then return end
    local dueFrames = dueSeconds * FrameRate
    if gameFrames < dueFrames then return end
    local required = BA_KaiserDebtRequiredMetal(period)
    if required == nil then return end
    debt.checksCompleted = period

    local teams = BA_GetActualTeamIds()
    local localTeamId = GetLocalTeamId()
    local newlyLocked = {}
    local recovered = {}
    local notice = nil
    local changed = false
    for index = 1, #teams do
        local teamId = teams[index]
        local teamState = debt.teams[teamId]
        if type(teamState) ~= "table" then
            teamState = {successfulPayments = 0, defaulted = false}
            debt.teams[teamId] = teamState
        end
        local resources = GetTeamResources(teamId) or {}
        local metal = tonumber(resources.metal) or 0
        local energy = tonumber(resources.energy) or 0
        if metal >= required then
            if required > 0 then
                AddResources(teamId, {metal = -required}, false, Vec3(0, 0, 0))
            end
            local wasDefaulted = teamState.defaulted == true
            teamState.successfulPayments = (tonumber(teamState.successfulPayments) or 0) + 1
            teamState.defaulted = false
            if wasDefaulted then recovered[#recovered + 1] = teamId end
            changed = true
            if teamId == localTeamId then
                notice = {outcome = wasDefaulted and "recovered" or "paid", period = period, required = required,
                          bonus = BA_KaiserDebtCostBonus(teamState.successfulPayments)}
            end
        else
            if metal > 0 or energy > 0 then
                AddResources(teamId, {metal = -math.max(0, metal), energy = -math.max(0, energy)}, false, Vec3(0, 0, 0))
            end
            if teamState.defaulted ~= true then
                local rawLimit = tonumber(data.costlimit[teamId]) or 0
                local computedLimit = tonumber(data.costComputedLimit and data.costComputedLimit[teamId]) or 0
                teamState.heldLimitBonus = math.max(0, rawLimit - computedLimit)
                teamState.defaulted = true
                newlyLocked[#newlyLocked + 1] = teamId
                changed = true
            end
            if teamId == localTeamId then
                notice = {outcome = "defaulted", period = period, required = required}
            end
        end
    end
    if changed then Cost_RefreshAllTeams() end
    for index = 1, #newlyLocked do
        local teamId = newlyLocked[index]
        data.costlimit[teamId] = 0
        data.cost[teamId] = 0
    end
    for index = 1, #recovered do
        local teamId = recovered[index]
        local teamState = debt.teams[teamId]
        local held = tonumber(teamState.heldLimitBonus) or 0
        teamState.heldLimitBonus = nil
        if held > 0 then teamaaddbcostlimit(teamId, held) end
    end
    BA_RandomEventShowKaiserDebtResult(notice)
    BA_RandomEventRefreshBadge()
end

BA_RANDOM_EVENT_MAIN_EVENTS[BA_RANDOM_EVENT_KAISER_DEBT_ID].onStart = BA_RandomEventStartKaiserDebt
BA_RANDOM_EVENT_MAIN_EVENTS[BA_RANDOM_EVENT_KAISER_DEBT_ID].onUpdate = BA_RandomEventUpdateKaiserDebt
BA_RANDOM_EVENT_MAIN_EVENTS[BA_RANDOM_EVENT_KAISER_DEBT_ID].badgeText = BA_RandomEventKaiserDebtBadgeText
BA_RANDOM_EVENT_MAIN_EVENTS[BA_RANDOM_EVENT_KAISER_DEBT_ID].isReady = function()
    return BA_KaiserDebtRequiredMetal(1) ~= nil
end

local function BA_TotalAssaultSetDflCap(cap)
    if type(SetDevicePopulationCap) ~= "function" then return false end
    local ok = true
    for side = 1, 2 do
        if not pcall(SetDevicePopulationCap, "DFL", side, cap) then ok = false end
    end
    return ok
end

function BA_RandomEventStartTotalAssault(state)
    BA_RandomEventApplyMenuSwitches(true)
    for side = 1, 2 do
        for index = 1, #BA_RANDOM_EVENT_TOTAL_ASSAULT_DEVICES do
            BA_RandomEventSetDeviceEnabled(BA_RANDOM_EVENT_TOTAL_ASSAULT_DEVICES[index], true, side)
        end
    end
    BA_SetDeviceUpgradeGate(true)
    local dflCap = tonumber(BA_RandomEventParam("totalAssaultDflCap")) or 4
    BA_TotalAssaultSetDflCap(dflCap)
    local materialSeconds = tonumber(BA_RandomEventParam("totalAssaultMaterialUnlockSeconds")) or 900
    if (data.GameTimeFrames or 0) >= materialSeconds * FrameRate then
        BA_EnableWeaponGroup({"BA_composite", "BA_compositeDoor"})
    end
    BA_ApplyAliceUUpgradeGate(true)
end

BA_RANDOM_EVENT_MAIN_EVENTS[BA_RANDOM_EVENT_TOTAL_ASSAULT_ID].onStart = BA_RandomEventStartTotalAssault
BA_RANDOM_EVENT_MAIN_EVENTS[BA_RANDOM_EVENT_TOTAL_ASSAULT_ID].onResume = BA_RandomEventStartTotalAssault

local function BA_RandomEventResetShared()
    local state = data.baRandomEvent
    if state and state.id == BA_RANDOM_EVENT_TOTAL_ASSAULT_ID and state.triggered == true then
        BA_TotalAssaultSetDflCap(BA_RANDOM_EVENT_TOTAL_ASSAULT_DFL_CAP_NORMAL)
    end
    local debt = state and state.kaiserDebt
    if type(debt) == "table" and type(debt.teams) == "table" then
        for teamId, teamState in pairs(debt.teams) do
            if type(teamState) == "table" and teamState.defaulted == true and (tonumber(teamState.heldLimitBonus) or 0) > 0 then
                data.costlimit[teamId] = (data.costlimit[teamId] or 0) + teamState.heldLimitBonus
            end
        end
    end
    data.baRandomEvent = nil
    data.baSmallRandomEvents = nil
    data[BA_RANDOM_EVENT_REMOVED_TAG] = nil
end

function BA_RandomEventOnLoad(gameStart) -- 新战斗清空共享结果；中途加入/重连保留已有结果，只清本地旧界面
    if gameStart then
        BA_RandomEventResetShared()
        BA_ResetUnlockHints()
    end
    BA_RandomEventClearLocalUI()
    BA_RandomEventApplyMenuSwitches(true)
    if not gameStart then
        local state = data.baRandomEvent
        local definition = state and state.rolled and BA_RANDOM_EVENT_MAIN_EVENTS[state.id] or nil
        if definition then
            if state.triggered and definition.onResume then definition.onResume(state) end
            BA_RANDOM_EVENT_LOCAL_UI_SHOWN = true
            BA_RANDOM_EVENT_BADGE_PENDING = true
        end
    end
end

function BA_RandomEventOnRestart() -- 真正重开战斗才允许重新判定
    BA_RandomEventResetShared()
    BA_RandomEventClearLocalUI()
    for side = 1, 2 do
        BA_RandomEventSetWeaponEnabled(BA_AZUSA_ARIUS_SAVE, false, side)
        BA_RandomEventSetWeaponEnabled(BA_MIKA_WITCH_SAVE, false, side)
        BA_RandomEventSetWeaponEnabled(BA_AZUSA_TRINITY_SAVE, true, side)
        BA_RandomEventSetWeaponEnabledList(BA_RANDOM_EVENT_EDEN_ARIUS_STUDENT_WEAPONS, true, side)
        if data.costUnlocks and data.costUnlocks.LARGE then
            BA_RandomEventSetWeaponEnabled("Saori", true, side)
        else
            BA_RandomEventSetWeaponEnabled("Saori", false, side)
        end
        BA_RandomEventSetDeviceEnabledList(BA_RANDOM_EVENT_EDEN_LOCKED_TECH, true, side)
        BA_RandomEventSetDeviceEnabledList(BA_RANDOM_EVENT_EDEN_ALLOWED_TECH, true, side)
    end
end

local function BA_RandomEventResolveTreaty(gameFrames)
    local state = data.baRandomEvent
    if not (state and state.triggered and state.id == BA_RANDOM_EVENT_CONFIG.id) or state.result then return end
    if gameFrames < BA_RandomEventParam("treatyResolveSeconds") * FrameRate then return end
    local success = BA_RandomEventChance(BA_RandomEventParam("treatySuccessProbability"), "BA_RandomEvent_EdenTreatyResolve")
    state.result = success and "success" or "failure"
    BA_RandomEventApplyMenuSwitches(true)
    BA_RandomEventRefreshBadge()
end

local function BA_RandomEventUpdateAzusa(gameFrames)
    local events = BA_RandomEventSmallResults()
    if events.azusa or gameFrames < BA_RandomEventParam("azusaBetraySeconds") * FrameRate then return end
    local betrayed = BA_RandomEventChance(BA_RandomEventParam("azusaBetrayProbability"), "BA_RandomEvent_AzusaBetray")
    events.azusa = {rolled = true, result = betrayed and "betrayed" or "loyal"}
    BA_RandomEventApplyMenuSwitches(true)
    if betrayed then
        BA_RandomEventRemoveDevicesOnce("azusa_removed", {BA_AZUSA_TRINITY_SAVE})
        BA_RandomEventShowTransient("azusa", "BA_RANDOM_EVENT_AZUSA_BETRAYED", BA_RANDOM_EVENT_RESULT_COLOURS.purple)
    end
end

local function BA_RandomEventUpdateNagisaHina(gameFrames, treatySuccess)
    local events = BA_RandomEventSmallResults()
    if events.nagisa_hina or gameFrames < BA_RandomEventParam("nagisaHinaSeconds") * FrameRate then return end
    if treatySuccess then
        events.nagisa_hina = {rolled = true, skipped = true, result = "suppressed"}
        return
    end
    local fallen = BA_RandomEventChance(BA_RandomEventParam("nagisaHinaDeathProbability"), "BA_RandomEvent_NagisaHina")
    events.nagisa_hina = {rolled = true, result = fallen and "fallen" or "morale_up"}
    if fallen then
        BA_RandomEventApplyMenuSwitches(true)
        BA_RandomEventRemoveDevicesOnce("nagisa_hina_removed", {"Nagisa", "Hina"})
        BA_RandomEventShowTransient("nagisa_hina", "BA_RANDOM_EVENT_NAGISA_HINA_FALLEN", BA_RANDOM_EVENT_RESULT_COLOURS.bad)
    end
end

local function BA_RandomEventUpdateMika(gameFrames, treatySuccess)
    local events = BA_RandomEventSmallResults()
    if events.mika or gameFrames < BA_RandomEventParam("mikaWitchSeconds") * FrameRate then return end
    if treatySuccess then
        events.mika = {rolled = true, skipped = true, result = "suppressed"}
        return
    end
    local awakened = BA_RandomEventChance(BA_RandomEventParam("mikaWitchProbability"), "BA_RandomEvent_MikaWitch")
    events.mika = {rolled = true, result = awakened and "awakened" or "normal"}
    if awakened then
        BA_RandomEventApplyMenuSwitches(true)
        BA_RandomEventRemoveDevicesOnce("mika_removed", {BA_MIKA_TRINITY_SAVE})
        BA_RandomEventShowTransient("mika", "BA_RANDOM_EVENT_MIKA_AWAKENED", BA_RANDOM_EVENT_RESULT_COLOURS.purple)
    end
end

local function BA_RandomEventSelectMainEvent() -- 一次累计权重抽样；总权重不足1的余量即常规对局
    local forced = BA_RandomEventParam("forcedMainEventId")
    if forced ~= nil then
        if BA_RANDOM_EVENT_MAIN_EVENTS[tostring(forced)] then return tostring(forced) end
        return nil
    end
    local eligible = {}
    local totalWeight = 0
    for index = 1, #BA_RANDOM_EVENT_MAIN_ORDER do
        local eventId = BA_RANDOM_EVENT_MAIN_ORDER[index]
        local definition = BA_RANDOM_EVENT_MAIN_EVENTS[eventId]
        local ready = definition.isReady == nil or definition.isReady()
        local weight = ready and tonumber(BA_RandomEventParam(definition.probabilityKey)) or nil
        if weight ~= nil and weight > 0 then
            totalWeight = totalWeight + weight
            eligible[#eligible + 1] = {id = eventId, weight = weight}
        end
    end
    if totalWeight <= 0 then return nil end
    local roll = GetRandomFloat(0, math.max(1, totalWeight), "BA_RandomEvent_MainEventRoll")
    local cumulative = 0
    for index = 1, #eligible do
        cumulative = cumulative + eligible[index].weight
        if roll < cumulative then return eligible[index].id end
    end
    if totalWeight >= 1 then return eligible[#eligible].id end
    return nil
end

function BA_RandomEventUpdate(frame) -- 同步物理帧：事件抽选、隐藏时间判定、结果 DUI 与客户端补播
    local config = BA_RANDOM_EVENT_CONFIG
    if not config.enabled then return end
    local state = data.baRandomEvent
    if not state then
        state = {}
        data.baRandomEvent = state
    end
    local gameFrames = data.GameTimeFrames or 0
    if not state.rolled then
        if gameFrames < (config.rollFrames or 1) then return end
        local eventId = BA_RandomEventSelectMainEvent()
        state.id = eventId or BA_RANDOM_EVENT_NONE_ID
        state.rolled = true
        state.triggered = eventId ~= nil
        state.result = nil
        local definition = eventId and BA_RANDOM_EVENT_MAIN_EVENTS[eventId]
        if definition and definition.onStart then definition.onStart(state) end
    end
    BA_RandomEventResolveTreaty(gameFrames)
    if state.triggered then
        local definition = BA_RANDOM_EVENT_MAIN_EVENTS[state.id]
        if definition and definition.onUpdate then definition.onUpdate(gameFrames, state) end
    end
    local totalAssault = state.triggered and state.id == BA_RANDOM_EVENT_TOTAL_ASSAULT_ID
    if not totalAssault then
        local treatySuccess = BA_RandomEventTreatyTriggered() and state.result == "success"
        BA_RandomEventUpdateAzusa(gameFrames)
        BA_RandomEventUpdateNagisaHina(gameFrames, treatySuccess)
        BA_RandomEventUpdateMika(gameFrames, treatySuccess)
        if BA_RandomEventSmallResult("nagisa_hina") == "fallen" and not BA_RANDOM_EVENT_BUILD_BLOCKS_APPLIED then
            BA_RANDOM_EVENT_BUILD_BLOCKS_APPLIED = true
            BA_RandomEventApplyMenuSwitches(true)
        end
    end
    BA_RandomEventApplyMenuSwitches(false)
    local definition = state.rolled and BA_RANDOM_EVENT_MAIN_EVENTS[state.id] or nil
    if not definition then return end
    if not BA_RANDOM_EVENT_LOCAL_UI_SHOWN then
        BA_RANDOM_EVENT_LOCAL_UI_SHOWN = true
        BA_RandomEventApplyEdenRestrictions()
        BA_RandomEventShowIntro()
    end
    if BA_RANDOM_EVENT_BADGE_PENDING then
        local result = DynamicUI_Show("HUD", BA_RANDOM_EVENT_BADGE_NAME, BA_RandomEventBadgeText(), 999999,
                                      BA_RANDOM_EVENT_BADGE_COLOUR)
        if not (type(result) == "number" and result < 0) then
            BA_RANDOM_EVENT_BADGE_PENDING = false
            BA_RANDOM_EVENT_BADGE_ID = result
        end
    end
end

-- ==================== 六、轨道射弹与特效生成 ====================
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

orbital_Config = {} -- 外部脚本可扩展的通用轨道射弹配置列表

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

-- ==================== 七、背景音乐 ====================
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

function startmusic() -- 播放进入战斗时的开场「Blue Archive」喊声（与 BA_MUSIC 的 BGM 开关无关）
    StartStream("mods/BlueArchive/effects/StartMusic", 1)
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

-- ==================== 八、设置框架（MSF） ====================
-- ===================== _MSF 设置框架接入 =====================
function BA_RegisterMSFSettings()
    if BA_MSF_REGISTERED then return end
    BA_MSF_REGISTERED = true
    -- 设置目标路径（本地 _MSF 目录名），幂等；发布到工坊后需改成对应 PublishedFileId
    MSFClient.RegisterMod({
        sourceId = "BlueArchive_Re",
        name = "BlueArchive_Re",
        display = { chinese = "碧蓝档案：重构Re", english = "Blue Archive: Re" },
        version = "v1.1",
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

-- ==================== 九、补丁注入（DLC3 闪电 / 复合装甲） ====================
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

-- ==================== 十、主生命周期与事件处理 ====================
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
end

function BA_T()
    DynamicUI_ShowW("HUD", "BA_TITLE_VERSION", DisplayName[language], 10, Colour(200, 200, 200, 255))
    DynamicUI_Show("HUD", "BA_STEAMID_VERSION", "BA STEAM ID:"..PublishedFileId, 10, Colour(200, 200, 200, 255))
end

function BA_MainLoad(gameStart) -- 初始化主脚本本地界面并按新战斗或中途加入恢复共享状态
    BA_RegisterMSFSettings() -- 注册设置项到 _MSF 框架
    BA_RegisterModGuide()
    BA_RandomEventOnLoad(gameStart)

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

function BA_MainRestart() -- 战斗真正重开时重置主COST共享状态并重建本地界面
    CharacterDeathShown = {}
    data.burstFireFrame = {}
    data.phantomMoveOrigins = {}
    data.phantomRevertSources = {}
    data.phantomRevertTemps = {}
    BA_RandomEventOnRestart()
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
    BA_RandomEventUpdate(frame)
    Cost_UpdateUnlocks()
    if frame % FrameRate == 0 then
        Cost_RefreshAllTeams() -- 每秒校正一次学生/科技/奥秘之书曲线
        BA_ApplyAliceUUpgradeGate() -- 前置装置建成/摧毁后同步王女升级按钮
        BA_RandomEventApplyMenuSwitches(false) -- 每秒按实时状态复查一次，防止外部开关覆盖事件锁定
    end
    BA_UpdateUnlockHints() -- 刷新右上角各解锁节点的倒计时与到点解锁信息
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
    if type(BA_RandomEventEnforceBuildGate) == "function" and
        BA_RandomEventEnforceBuildGate(deviceId, saveName, upgradedId) then
        return
    end
    if upgradedId and upgradedId > 0 then
        Cost_MigrateDeviceState(upgradedId, deviceId)
        Cost_DetachContributor(upgradedId)
    end
    Cost_AttachContributor(deviceId, teamId, saveName)
    CharacterDeathShown[deviceId] = nil
    if type(GetDeviceMovingId) == "function" then
        local sourceId = GetDeviceMovingId(deviceId) -- 移动事务创建临时装置时的源武器ID
        if sourceId and sourceId > 0 then BA_PhantomOnMoveCreated(teamId, deviceId, sourceId) end
    end
end
function BA_MainOnGroundDeviceCreated(teamId, deviceId, saveName, pos,
                                      upgradedId) -- 地面装置创建或升级后重新绑定COST贡献和主系统设备引用
    if type(BA_RandomEventEnforceBuildGate) == "function" and
        BA_RandomEventEnforceBuildGate(deviceId, saveName, upgradedId) then
        return
    end
    if upgradedId and upgradedId > 0 then
        Cost_MigrateDeviceState(upgradedId, deviceId)
        Cost_DetachContributor(upgradedId)
    end
    Cost_AttachContributor(deviceId, teamId, saveName)
    CharacterDeathShown[deviceId] = nil
    if type(GetDeviceMovingId) == "function" then
        local sourceId = GetDeviceMovingId(deviceId) -- 移动事务创建临时地面装置时的源装置ID
        if sourceId and sourceId > 0 then BA_PhantomOnMoveCreated(teamId, deviceId, sourceId) end
    end
end
function BA_IsWeaponStateLockedForMove(deviceId) -- 查询武器是否处于眩晕或混乱状态（幻影移动规则第四条）
    if not deviceId or deviceId <= 0 then return false end
    if BA_IsWeaponStunned and BA_IsWeaponStunned(deviceId) then return true end
    local chaosInfo = data.chaosWeapons and data.chaosWeapons[deviceId] -- 当前武器混乱记录
    return chaosInfo ~= nil and (chaosInfo.expireFrame or 0) > (data.lastPhysicsFrame or 0)
end
function BA_PhantomIsCommander(teamId) -- 判断指定队伍当前指挥官是否为幻影
    local sideKey = (teamId or 0) % (MAX_SIDES or 100) -- 当前移动武器所属阵营键
    return data.commanderKey ~= nil and data.commanderKey[sideKey] == "commander-cf-phantom"
end
local function BA_PhantomCaptureMoveOrigin(teamId, movedId, sourceId) -- 移动事务开始时记录源武器原始位置与开移时的锁定状态
    if not sourceId or sourceId <= 0 or not DeviceExists(sourceId) then return nil end
    local record = {teamId = teamId, sourceId = sourceId}
    local nodeA = GetDevicePlatformA and GetDevicePlatformA(sourceId) or nil
    local nodeB = GetDevicePlatformB and GetDevicePlatformB(sourceId) or nil
    local linkT = GetDeviceLinkPosition and GetDeviceLinkPosition(sourceId) or nil
    if nodeA and nodeA > 0 and nodeB and nodeB > 0 and linkT ~= nil then
        record.nodeA = nodeA
        record.nodeB = nodeB
        record.linkT = linkT
    else
        local pos = GetDevicePosition(sourceId)
        if not pos then return nil end
        record.ground = true
        record.posX = pos.x
        record.posY = pos.y
        record.posZ = pos.z or 0
        record.angle = math.deg(GetDeviceAngle(sourceId) or 0)
    end
    record.lockedAtStart = BA_IsWeaponStateLockedForMove(sourceId) or
                               BA_IsWeaponStateLockedForMove(movedId)
    return record
end
function BA_PhantomOnMoveCreated(teamId, deviceId, sourceId) -- 移动事务创建临时装置时记录原位并识别本模组的归位移动
    data.phantomMoveOrigins = data.phantomMoveOrigins or {}
    data.phantomRevertTemps = data.phantomRevertTemps or {}
    if data.phantomRevertSources and data.phantomRevertSources[sourceId] then
        data.phantomRevertTemps[deviceId] = sourceId
        return
    end
    local record = BA_PhantomCaptureMoveOrigin(teamId, deviceId, sourceId)
    if record then data.phantomMoveOrigins[deviceId] = record end
end
function BA_PhantomRevertPlatformMove(deviceId, nodeA, nodeB, linkT) -- 把被错误移动的眩晕/混乱武器移回原平台位置
    if not DeviceExists(deviceId) or type(MoveDevice) ~= "function" then return end
    data.phantomRevertSources = data.phantomRevertSources or {}
    data.phantomRevertSources[deviceId] = true
    local result = MoveDevice(deviceId, nodeA, nodeB, linkT)
    if not result or result < 0 then
        data.phantomRevertSources[deviceId] = nil
        BALog("幻影移回原位失败 MoveDevice=" .. tostring(result))
    end
end
function BA_PhantomRevertGroundMove(deviceId, posX, posY, posZ, angle) -- 把被错误移动的眩晕/混乱地面武器移回原位置
    if not DeviceExists(deviceId) or type(MoveGroundDevice) ~= "function" then return end
    data.phantomRevertSources = data.phantomRevertSources or {}
    data.phantomRevertSources[deviceId] = true
    local result = MoveGroundDevice(deviceId, Vec3(posX, posY, posZ), angle)
    if not result or result < 0 then
        data.phantomRevertSources[deviceId] = nil
        BALog("幻影移回原位失败 MoveGroundDevice=" .. tostring(result))
    end
end
function BA_PhantomOnMoveCompleted(teamId, deviceId, temporaryDeviceId) -- 移动完成后校验眩晕/混乱状态，违规移动改为移回原位而不再销毁
    local tempId = temporaryDeviceId or 0 -- 以防事件参数为空导致表索引报错
    data.phantomMoveOrigins = data.phantomMoveOrigins or {}
    data.phantomRevertTemps = data.phantomRevertTemps or {}
    local revertSource = data.phantomRevertTemps[tempId] or data.phantomRevertTemps[deviceId]
    if not revertSource and data.phantomRevertSources then
        if data.phantomRevertSources[tempId] then
            revertSource = tempId
        elseif data.phantomRevertSources[deviceId] then
            revertSource = deviceId
        end
    end
    if revertSource then
        data.phantomRevertTemps[tempId] = nil
        data.phantomRevertTemps[deviceId] = nil
        if data.phantomRevertSources then
            data.phantomRevertSources[revertSource] = nil
            data.phantomRevertSources[tempId] = nil
            data.phantomRevertSources[deviceId] = nil
        end
        data.phantomMoveOrigins[tempId] = nil
        data.phantomMoveOrigins[deviceId] = nil
        BALog("幻影已将禁止移动的武器移回原位")
        return
    end
    local record = data.phantomMoveOrigins[tempId] or data.phantomMoveOrigins[deviceId]
    data.phantomMoveOrigins[tempId] = nil
    data.phantomMoveOrigins[deviceId] = nil
    if not BA_PhantomIsCommander(teamId) then return end
    local locked = (record and record.lockedAtStart) or BA_IsWeaponStateLockedForMove(deviceId) or
                       BA_IsWeaponStateLockedForMove(tempId)
    if not locked then return end
    if not record then
        BALog("幻影移动拦截缺少原位置记录，未销毁武器 deviceId=" .. tostring(deviceId))
        return
    end
    LogW(BA_STRINGS_UTF16.Language[language].scripts.BA_DS_MOVE_WEAPONS)
    if record.ground then
        ScheduleCall(0, BA_PhantomRevertGroundMove, deviceId, record.posX, record.posY, record.posZ, record.angle)
    else
        ScheduleCall(0, BA_PhantomRevertPlatformMove, deviceId, record.nodeA, record.nodeB, record.linkT)
    end
    BALog("幻影移动拦截: 眩晕/混乱武器已安排移回原位 deviceId=" .. tostring(deviceId))
end
function BA_MainOnDeviceMoved(teamId, deviceId, temporaryDeviceId, saveName) -- 在设备移动完成后把COST贡献和延迟任务迁移到最终设备ID
    if temporaryDeviceId and temporaryDeviceId > 0 then
        Cost_MigrateDeviceState(temporaryDeviceId, deviceId)
        Cost_DetachContributor(temporaryDeviceId)
    end
    Cost_AttachContributor(deviceId, teamId, saveName)
    BA_PhantomOnMoveCompleted(teamId, deviceId, temporaryDeviceId)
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

-- ==================== 十一、护盾 HUD ====================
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

-- ==================== 十二、子模块加载 ====================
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
