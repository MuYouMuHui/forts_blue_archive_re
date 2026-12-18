-- Blue Archive COST折扣系统
DISCOUNT_CONFIG = {
    {weapon_save = "BA_Ui", discount = 0.5, duration = 30, max_uses = 2, ui_color = Colour(50, 50, 200, 255), ui_text_fmt = "降价中 剩余 %.1f秒 次数 %s"},
    {weapon_save = "BA_Miser", discount = 0.5, duration = 24, max_uses = -1, ui_color = Colour(220, 160, 60, 255), ui_text_fmt = "守财奴：COST -50% 剩余 %.1f秒"},
} -- 折扣来源配置（BA_Ui 为武器触发，BA_Miser 为指挥官主动触发）
local DiscountUIIds = {} -- 本地折扣提示UI编号表
local function GetConfigByWeaponSave(weaponSave) -- 根据武器SaveName查找折扣配置
    if not weaponSave then return nil end
    for index = 1, #DISCOUNT_CONFIG do -- 循环变量用于按确定范围遍历当前数据
        local config = DISCOUNT_CONFIG[index] -- 当前遍历折扣配置
        if config.weapon_save == weaponSave then return config end
    end
    return nil
end
local function EnsureTeamState(teamId) -- 确保指定队伍拥有折扣共享状态表
    data.discountState[teamId] = data.discountState[teamId] or {}
    return data.discountState[teamId]
end
function DiscountSystem_Activate(teamId, weaponSave, durationOverride, usesOverride) -- 激活指定折扣来源的持续时间与可用次数
    local config = GetConfigByWeaponSave(weaponSave) -- 当前折扣来源配置
    if not config or not teamId or teamId <= 0 then return false end
    local teamState = EnsureTeamState(teamId) -- 当前队伍折扣状态表
    local currentFrame = data.lastPhysicsFrame or 0 -- 当前同步物理帧
    local duration = durationOverride or config.duration -- 本次折扣持续秒数
    local maxUses = usesOverride -- 变量maxUses用于当前函数的状态保存或计算
    if maxUses == nil then maxUses = config.max_uses end
    if maxUses == nil then maxUses = -1 end
    teamState[weaponSave] = {active = true, expiresFrame = currentFrame + duration * FrameRate, usesLeft = maxUses, maxUses = maxUses, discount = config.discount}
    return true
end
function DiscountSystem_ActivateEx(teamId, sourceId, discount, duration, uses, uiFmt) -- 通用激活入口（不依赖DISCOUNT_CONFIG，供指挥官主动使用）
    if not teamId or teamId <= 0 or not sourceId then return false end
    local teamState = EnsureTeamState(teamId) -- 当前队伍折扣状态表
    local currentFrame = data.lastPhysicsFrame or 0 -- 当前同步物理帧
    local useCount = uses
    if useCount == nil then useCount = -1 end
    teamState[sourceId] = {active = true, expiresFrame = currentFrame + (duration or 0) * FrameRate, usesLeft = useCount, maxUses = useCount, discount = discount or 0, uiFmt = uiFmt}
    return true
end
function DiscountSystem_Deactivate(teamId, sourceId) -- 关闭指定来源的折扣
    if not teamId or teamId <= 0 or not sourceId then return end
    local teamState = data.discountState and data.discountState[teamId] -- 当前队伍折扣状态表
    if teamState and teamState[sourceId] then
        teamState[sourceId].active = false
    end
end
function DiscountSystem_GetCombinedMultiplier(teamId) -- 返回多个有效折扣乘算后的系数与来源列表
    if not teamId or teamId <= 0 then return 1, {} end
    local teamState = data.discountState[teamId] -- 当前队伍折扣状态表
    if not teamState then return 1, {} end
    local frame = data.lastPhysicsFrame or 0 -- 当前同步物理帧
    local multiplier = 1 -- 乘算后的系数
    local sources = {} -- 本次生效的折扣来源
    for sourceSave, state in pairs(teamState) do -- 循环变量用于按确定范围遍历当前数据
        if state and state.active and state.usesLeft ~= 0 and (state.expiresFrame or 0) > frame then
            local discount = state.discount or 0 -- 当前来源折扣比例
            if discount > 0 then
                multiplier = multiplier * (1 - discount)
                table.insert(sources, sourceSave)
            end
        end
    end
    table.sort(sources, function(a, b) return tostring(a) < tostring(b) end)
    return multiplier, sources
end
function BA_MiserDiscountSet(teamIdArg, activeArg) -- 供指挥官脚本通过 CallScript 调用
    local targetTeam = tonumber(teamIdArg) or 0
    if targetTeam <= 0 then
        return 0
    end
    data.miserDiscount = data.miserDiscount or {}
    BA_MISER_ACTIVE = BA_MISER_ACTIVE or {}
    local teamKey = targetTeam % (MAX_SIDES or 100) -- 指挥官传的是 side id，这里统一成 side 键
    if tonumber(activeArg) == 1 then
        data.miserDiscount[teamKey] = true
        BA_MISER_ACTIVE[teamKey] = true
    else
        data.miserDiscount[teamKey] = nil
        BA_MISER_ACTIVE[teamKey] = nil
    end
    return 1
end
function BA_ShockenaughCostPenaltySet(casterTeamIdArg, activeArg, durationArg) -- 什克诺夫主动：敌方COST产出固定 -0.3/s（指挥官脚本经 CallScript 调用）
    local casterSide = tonumber(casterTeamIdArg) or 0
    if casterSide <= 0 then return 0 end
    casterSide = casterSide % (MAX_SIDES or 100)
    local enemySide = 3 - casterSide
    if enemySide < 1 or enemySide > 2 then return 0 end
    data.shockenaughCostPenalty = data.shockenaughCostPenalty or {}
    data.shockenaughActive = data.shockenaughActive or {}
    if tonumber(activeArg) == 1 then
        local duration = tonumber(durationArg) or 10
        local expiresFrame = (data.lastPhysicsFrame or 0) + math.max(1, math.floor(duration * FrameRate + 0.5))
        data.shockenaughCostPenalty[enemySide] = {
            casterSide = casterSide,
            expiresFrame = expiresFrame
        }
        data.shockenaughActive[casterSide] = expiresFrame
    else
        local info = data.shockenaughCostPenalty[enemySide]
        if info and info.casterSide == casterSide then
            data.shockenaughCostPenalty[enemySide] = nil
        end
        data.shockenaughActive[casterSide] = nil
    end
    if Cost_RefreshAllTeams and data.cost and data.costrate and data.costlimit then
        Cost_RefreshAllTeams()
    end
    return 1
end
function DiscountSystem_GetBestDiscount(teamId, weaponSave) -- 返回指定队伍当前有效的最高折扣
    if not teamId or teamId <= 0 then return nil end
    local teamState = data.discountState[teamId] -- 当前队伍折扣状态表
    if not teamState then return nil end
    local bestWeaponSave = nil -- 当前最高折扣来源SaveName
    local bestDiscount = 0 -- 当前最高折扣比例
    for sourceSave, state in pairs(teamState) do -- 循环变量用于按确定范围遍历当前数据
        if state and state.active and state.usesLeft ~= 0 and (state.expiresFrame or 0) > (data.lastPhysicsFrame or 0) then
            local discount = state.discount or 0 -- 当前来源折扣比例
            if discount > bestDiscount or (discount == bestDiscount and discount > 0 and (bestWeaponSave == nil or tostring(sourceSave) < tostring(bestWeaponSave))) then
                bestDiscount = discount
                bestWeaponSave = sourceSave
            end
        end
    end
    if bestWeaponSave then return {weaponSave = bestWeaponSave, discount = bestDiscount} end
    return nil
end
function DiscountSystem_NotifyUsed(teamId, weaponSave) -- 在一次折扣被实际消费后扣减可用次数
    if not teamId or teamId <= 0 or not weaponSave then return end
    local teamState = data.discountState[teamId] -- 当前队伍折扣状态表
    local state = teamState and teamState[weaponSave] -- 指定折扣来源状态
    if not state or not state.active then return end
    if state.usesLeft and state.usesLeft > 0 then
        state.usesLeft = state.usesLeft - 1
        if state.usesLeft <= 0 then state.active = false end
    end
end
function DiscountSystem_Success(teamId, saveName) -- 在折扣来源武器成功开火后激活对应折扣
    local config = GetConfigByWeaponSave(saveName) -- 当前武器对应折扣配置
    if not config then return end
    local teamState = data.discountState[teamId] -- 当前队伍折扣状态表
    local state = teamState and teamState[saveName] -- 当前来源已有状态
    if state and state.active and (state.expiresFrame or 0) > (data.lastPhysicsFrame or 0) then return end
    DiscountSystem_Activate(teamId, saveName)
end
local function DiscountSystem_ClearUI(weaponSave) -- 清理指定折扣来源的本地提示UI
    local uiId = DiscountUIIds[weaponSave] -- 当前折扣来源UI编号
    if uiId then DynamicUI_Kill(uiId) end
    DiscountUIIds[weaponSave] = nil
end
function DiscountSystem_UpdateUI(frame) -- 更新本地队伍全部折扣来源的剩余时间与次数提示
    local localTeam = GetLocalTeamId() -- 当前本地队伍ID
    if localTeam <= 0 then
        for weaponSave, _ in pairs(DiscountUIIds) do DiscountSystem_ClearUI(weaponSave) end
        return
    end
    for index = 1, #DISCOUNT_CONFIG do -- 循环变量用于按确定范围遍历当前数据
        local config = DISCOUNT_CONFIG[index] -- 当前折扣配置
        local weaponSave = config.weapon_save -- 当前折扣来源SaveName
        local state = data.discountState[localTeam] and data.discountState[localTeam][weaponSave] -- 当前本地队伍折扣状态
        if state and state.active and (state.expiresFrame or 0) > frame then
            local remainSec = math.max(0, (state.expiresFrame - frame) / FrameRate) -- 当前折扣剩余秒数
            local usesText = "∞" -- 当前折扣剩余次数文本
            if state.maxUses and state.maxUses > 0 then usesText = string.format("%d/%d", state.usesLeft or 0, state.maxUses) end
            local textValue = string.format(config.ui_text_fmt or "降价中 剩余 %.1f秒 次数 %s", remainSec, usesText) -- 当前折扣提示文本
            local uiId = DiscountUIIds[weaponSave] -- 已存在的本地提示UI编号
            if uiId then
                local result = DynamicUI_Update(uiId, textValue) -- UI更新结果
                if result == -1 then DiscountUIIds[weaponSave] = DynamicUI_Show("", "DiscountUI_" .. weaponSave, textValue, 999999, config.ui_color) end
            else
                DiscountUIIds[weaponSave] = DynamicUI_Show("", "DiscountUI_" .. weaponSave, textValue, 999999, config.ui_color)
            end
        else
            DiscountSystem_ClearUI(weaponSave)
        end
    end
end
local function DiscountSystem_Update(frame) -- 在同步物理帧中处理折扣到期并更新本地显示
    data.lastPhysicsFrame = frame
    local shockPenalty = data.shockenaughCostPenalty
    if shockPenalty then
        local expired = false
        for sideKey, info in pairs(shockPenalty) do
            if frame >= (info.expiresFrame or 0) then
                if data.shockenaughActive and data.shockenaughActive[info.casterSide] == info.expiresFrame then
                    data.shockenaughActive[info.casterSide] = nil
                end
                shockPenalty[sideKey] = nil
                expired = true
            end
        end
        if expired and Cost_RefreshAllTeams and data.cost and data.costrate and data.costlimit then
            Cost_RefreshAllTeams()
        end
    end
    for teamId, teamState in pairs(data.discountState) do -- 循环变量用于按确定范围遍历当前数据
        for weaponSave, state in pairs(teamState) do -- 循环变量用于按确定范围遍历当前数据
            if state and state.active and frame >= (state.expiresFrame or 0) then state.active = false end
        end
    end
    -- 守财奴专用折扣提示：按队伍标记显示/关闭
    local localTeam = GetLocalTeamId()
    local localKey = localTeam % (MAX_SIDES or 100)
    if localTeam > 0 and data.miserDiscount and data.miserDiscount[localKey] then
        local miserText = "Miser: COST -50%"
        if BA_STRINGS and BA_STRINGS.Language and BA_STRINGS.Language[language or "Chinese"]
            and BA_STRINGS.Language[language or "Chinese"].scripts
            and BA_STRINGS.Language[language or "Chinese"].scripts.BA_MISER_UI_STATIC then
            miserText = BA_STRINGS.Language[language or "Chinese"].scripts.BA_MISER_UI_STATIC
        end
        data.__miserUIId = BA_HintSet(data.__miserUIId, "MiserDiscountUI", miserText,
                                      Colour(220, 160, 60, 255))
    else
        data.__miserUIId = BA_HintClear(data.__miserUIId)
    end
    local shockText = nil
    local shockColour = Colour(220, 80, 80, 255)
    if localTeam > 0 and shockPenalty then
        local info = shockPenalty[localKey]
        if info and frame < (info.expiresFrame or 0) then
            local remainSec = math.max(0, math.ceil((info.expiresFrame - frame) / FrameRate))
            local template = BA_STRINGS.Language[language or "Chinese"].scripts.BA_SHOCKENAUGH_COST_UI_SELF
            shockText = string.format(template or "Shockenaugh: own COST production -0.3/s, Remaining: %d s", remainSec)
        else
            for sideKey, entry in pairs(shockPenalty) do
                if entry.casterSide == localKey and frame < (entry.expiresFrame or 0) then
                    local remainSec = math.max(0, math.ceil((entry.expiresFrame - frame) / FrameRate))
                    local template = BA_STRINGS.Language[language or "Chinese"].scripts.BA_SHOCKENAUGH_COST_UI_ENEMY
                    shockText = string.format(template or "Shockenaugh: enemy COST production -0.3/s, Remaining: %d s", remainSec)
                    shockColour = Colour(220, 160, 60, 255)
                    break
                end
            end
        end
    end
    if shockText then
        data.__shockenaughCostUIId = BA_HintSet(data.__shockenaughCostUIId, "ShockenaughCostUI", shockText, shockColour)
    else
        data.__shockenaughCostUIId = BA_HintClear(data.__shockenaughCostUIId)
    end
    if frame % (BA_UPDATE_RATE or 3) == 0 then DiscountSystem_UpdateUI(frame) end
end
local function DiscountSystem_ResetSharedState() -- 清空全部共享折扣状态
    data.discountState = {}
end
local function DiscountSystem_ResetLocalState() -- 清理全部本地折扣提示UI
    for weaponSave, _ in pairs(DiscountUIIds) do DiscountSystem_ClearUI(weaponSave) end
    DiscountUIIds = {}
end
RegisterEventHandler("Load", function(gameStart) -- 初始化或恢复折扣系统
    if gameStart then DiscountSystem_ResetSharedState() end
    data.discountState = data.discountState or {}
    data.miserDiscount = data.miserDiscount or {}
    data.shockenaughCostPenalty = data.shockenaughCostPenalty or {}
    data.shockenaughActive = data.shockenaughActive or {}
    data.__miserUIId = nil
    data.__shockenaughCostUIId = nil
    DiscountSystem_ResetLocalState()
    local currentLanguage = language or "Chinese" -- 当前本地语言
    if currentLanguage ~= "Chinese" then currentLanguage = "English" end
    local scripts = BA_STRINGS.Language[currentLanguage].scripts -- 当前语言脚本文本表
    if scripts.BA_UI_EX then DISCOUNT_CONFIG[1].ui_text_fmt = scripts.BA_UI_EX end
    if scripts.BA_MISER_UI then
        for index = 1, #DISCOUNT_CONFIG do
            if DISCOUNT_CONFIG[index].weapon_save == "BA_Miser" then
                DISCOUNT_CONFIG[index].ui_text_fmt = scripts.BA_MISER_UI
            end
        end
    end
end)
RegisterEventHandler("OnRestart", function() -- 战斗重开时重置折扣系统
    DiscountSystem_ResetLocalState()
    DiscountSystem_ResetSharedState()
    data.miserDiscount = {}
    data.shockenaughCostPenalty = {}
    data.shockenaughActive = {}
    if data.__miserUIId then
        DynamicUI_Kill(data.__miserUIId)
        data.__miserUIId = nil
    end
    if data.__shockenaughCostUIId then
        data.__shockenaughCostUIId = BA_HintClear(data.__shockenaughCostUIId)
    end
end)
RegisterEventHandler("Update", DiscountSystem_Update)
Log("Blue Archive:RegisterDiscountSystem")
