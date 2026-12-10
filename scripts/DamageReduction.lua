-- Blue Archive 队伍减伤与延迟回血系统
ATSUKO_DAMAGE_CONFIGS = {{weapon_save = "Atsuko", reduction = 1, duration = 60, heal_delay_frames = 10, ui_color = Colour(181, 126, 220, 255), text_key = "BA_ATSUKO_EX", display_name = "Atsuko", effect_path = path .. "/effects/Atsuko_aura.lua", effect_interval = 25}} -- 可触发减伤效果的武器配置
local DamageReductionUIIds = {} -- 本地队伍减伤提示UI编号表
local function GetCurrentFrame() -- 返回当前同步物理帧编号
    return data.lastPhysicsFrame or 0
end
function GetDamageConfigBySaveName(saveName) -- 根据武器SaveName查找减伤配置
    for index = 1, #ATSUKO_DAMAGE_CONFIGS do -- 循环变量用于按确定范围遍历当前数据
        local config = ATSUKO_DAMAGE_CONFIGS[index] -- 当前遍历减伤配置
        if config.weapon_save == saveName then return config end
    end
    return nil
end
local function GetHealDelayFrames() -- 返回所有减伤配置要求的最大延迟回血帧数
    local result = 0 -- 当前最大延迟帧数
    for index = 1, #ATSUKO_DAMAGE_CONFIGS do result = math.max(result, ATSUKO_DAMAGE_CONFIGS[index].heal_delay_frames or 0) end
    return result
end
local function HasOtherWeaponInTeam(teamId, saveName, excludeDeviceId) -- 检查指定队伍是否仍拥有另一个已经完成建造的对应减伤来源武器
    if not teamId or teamId <= 0 then return false end
    local count = GetDeviceCount(teamId) -- 当前队伍装置总数
    for index = 0, count - 1 do -- 循环变量用于稳定枚举队伍装置
        local deviceId = GetDeviceId(teamId, index) -- 当前枚举装置ID
        if deviceId and deviceId > 0 and deviceId ~= excludeDeviceId and DeviceExists(deviceId) and IsDeviceFullyBuilt(deviceId) and GetDeviceType(deviceId) == saveName then return true end
    end
    return false
end
local function GetTeamMaxReduction(teamId) -- 返回指定队伍当前有效的最高减伤比例
    if not teamId or teamId <= 0 then return 0 end
    local states = data.damageReductionStates[teamId] -- 当前队伍全部减伤来源状态
    if not states then return 0 end
    local currentFrame = GetCurrentFrame() -- 当前同步物理帧
    local result = 0 -- 当前最高有效减伤比例
    for _, state in pairs(states) do if (state.expireFrame or 0) > currentFrame then result = math.max(result, state.reduction or 0) end end
    return result
end
local function HasActiveReduction() -- 是否有任何队伍存在生效中的减伤 用于跳过全图结构扫描
    for teamId, _ in pairs(data.damageReductionStates or {}) do
        if GetTeamMaxReduction(teamId) > 0 then return true end
    end
    return false
end
local function SpawnWeaponEffect(teamId, weaponSave, config) -- 在减伤来源武器位置生成一次同步光环特效
    if not config or not config.effect_path then return end
    local weaponId = FindDeviceInstance(weaponSave, teamId, false, 0) -- 当前队伍第一个对应减伤武器ID
    if weaponId == -1 or not DeviceExists(weaponId) then return end
    local position = GetDevicePosition(weaponId) -- 当前减伤来源武器位置
    if position then SpawnEffect(config.effect_path, position) end
end
local function MakeLinkKey(nodeA, nodeB) -- 为无向结构连接生成稳定键名
    local a = nodeA -- 连接较小节点ID
    local b = nodeB -- 连接较大节点ID
    if a > b then a, b = b, a end
    return tostring(a) .. ":" .. tostring(b), a, b
end
local function SortedStringKeys(source) -- 返回按字符串升序排列的键列表
    local result = {} -- 排序后的字符串键列表
    for key, _ in pairs(source or {}) do table.insert(result, key) end
    table.sort(result)
    return result
end
local function QueueLinkHeal(nodeA, nodeB, healAmount, attackerTeamId, breakType) -- 把结构连接回血加入共享延迟队列并合并同一连接请求
    if not healAmount or healAmount <= 0 then return end
    local key, a, b = MakeLinkKey(nodeA, nodeB) -- 当前结构连接稳定键与排序节点ID
    local entry = data.damageReductionPendingLinkHeals[key] -- 当前连接已有延迟回血记录
    if entry then
        entry.amount = entry.amount + healAmount
        entry.readyFrame = math.max(entry.readyFrame, GetCurrentFrame() + GetHealDelayFrames())
        entry.attackerTeamId = attackerTeamId
        entry.breakType = breakType
    else
        data.damageReductionPendingLinkHeals[key] = {nodeA = a, nodeB = b, amount = healAmount, attackerTeamId = attackerTeamId, breakType = breakType, readyFrame = GetCurrentFrame() + GetHealDelayFrames()}
    end
end
local function QueueDeviceHeal(deviceId, healAmount) -- 把装置回血加入共享延迟队列并合并同一装置请求
    if not healAmount or healAmount <= 0 then return end
    local entry = data.damageReductionPendingDeviceHeals[deviceId] -- 当前装置已有延迟回血记录
    if entry then
        entry.amount = entry.amount + healAmount
        entry.readyFrame = math.max(entry.readyFrame, GetCurrentFrame() + GetHealDelayFrames())
    else
        data.damageReductionPendingDeviceHeals[deviceId] = {deviceId = deviceId, amount = healAmount, readyFrame = GetCurrentFrame() + GetHealDelayFrames()}
    end
end
local function ProcessPendingHeals(frame) -- 按稳定顺序执行已经到期的结构与装置负伤害回血
    local linkKeys = SortedStringKeys(data.damageReductionPendingLinkHeals) -- 按键排序的待回血结构连接列表
    for index = 1, #linkKeys do -- 循环变量用于按确定范围遍历当前数据
        local key = linkKeys[index] -- 当前待处理结构连接键
        local entry = data.damageReductionPendingLinkHeals[key] -- 当前结构连接回血记录
        if entry and frame >= entry.readyFrame then
            if NodeExists(entry.nodeA) and NodeExists(entry.nodeB) and GetLinkMaterialSaveName(entry.nodeA, entry.nodeB) ~= "" and GetLinkHealth(entry.nodeA, entry.nodeB) > 0 then dlc2_ApplyDamageToLink(entry.nodeA, entry.nodeB, -entry.amount, entry.attackerTeamId or 0, entry.breakType or LINKBREAK_PROJECTILE) end
            data.damageReductionPendingLinkHeals[key] = nil
        end
    end
    local deviceIds = BA_SortedNumericKeys(data.damageReductionPendingDeviceHeals) -- 按ID排序的待回血装置列表
    for index = 1, #deviceIds do -- 循环变量用于按确定范围遍历当前数据
        local deviceId = deviceIds[index] -- 当前待回血装置ID
        local entry = data.damageReductionPendingDeviceHeals[deviceId] -- 当前装置回血记录
        if entry and frame >= entry.readyFrame then
            if DeviceExists(deviceId) then
                local newHealth = ApplyDamageToDevice(deviceId, -entry.amount) -- 负伤害回血后装置绝对生命值
                if type(newHealth) == "number" then data.damageReductionDeviceHealth[deviceId] = newHealth end
            end
            data.damageReductionPendingDeviceHeals[deviceId] = nil
        end
    end
end
local function DamageReduction_ClearUI(teamId) -- 清理指定队伍的本地减伤提示UI
    local uiId = DamageReductionUIIds[teamId] -- 当前队伍减伤UI编号
    if uiId then DynamicUI_Kill(uiId) end
    DamageReductionUIIds[teamId] = nil
end
function UpdateDamageReductionUI(teamId) -- 更新本地队伍减伤提示的比例来源与剩余时间
    if teamId ~= GetLocalTeamId() or teamId <= 0 then return end
    local states = data.damageReductionStates[teamId] -- 当前本地队伍减伤状态表
    if not states or next(states) == nil then DamageReduction_ClearUI(teamId) return end
    local currentFrame = GetCurrentFrame() -- 当前同步物理帧
    local selectedSave = nil -- 当前用于显示的最高减伤来源SaveName
    local selectedReduction = -1 -- 当前用于显示的最高减伤比例
    local selectedExpire = 0 -- 当前用于显示的最晚结束帧
    for weaponSave, state in pairs(states) do -- 循环变量用于按确定范围遍历当前数据
        if (state.expireFrame or 0) > currentFrame and ((state.reduction or 0) > selectedReduction or ((state.reduction or 0) == selectedReduction and state.expireFrame > selectedExpire)) then
            selectedSave = weaponSave
            selectedReduction = state.reduction or 0
            selectedExpire = state.expireFrame
        end
    end
    if not selectedSave then DamageReduction_ClearUI(teamId) return end
    local config = GetDamageConfigBySaveName(selectedSave) -- 当前显示来源配置
    local remainSec = math.max(0, (selectedExpire - currentFrame) / FrameRate) -- 当前减伤剩余秒数
    local textValue = nil -- 当前减伤提示文本
    local remainWhole = math.ceil(remainSec) -- 2026-12-10：提示只显示整秒
    if config and config.ui_text_fmt then textValue = string.format(config.ui_text_fmt, remainWhole) else textValue = string.format("%s 减伤中 剩余 %ds", config and config.display_name or selectedSave, remainWhole) end
    local colour = config and config.ui_color or Colour(181, 126, 220, 255) -- 当前减伤提示颜色
    local uiId = DamageReductionUIIds[teamId] -- 当前减伤UI编号
    if uiId then
        local result = DynamicUI_Update(uiId, textValue) -- UI更新结果
        if result == -1 then DamageReductionUIIds[teamId] = nil end
    end
    if not DamageReductionUIIds[teamId] then DamageReductionUIIds[teamId] = DynamicUI_Show("", "DamageReductionUI_" .. tostring(teamId), textValue, 999999, colour) end
end
local function InitializeProtectedDeviceHealth(teamId) -- 在减伤激活时记录队伍全部装置的当前绝对生命值作为首击基线
    local count = GetDeviceCount(teamId) -- 当前队伍装置数量
    for index = 0, count - 1 do -- 循环变量用于按确定范围遍历当前数据
        local deviceId = GetDeviceId(teamId, index) -- 当前遍历装置ID
        if deviceId and deviceId > 0 and DeviceExists(deviceId) then data.damageReductionDeviceHealth[deviceId] = GetDeviceHitpoints(deviceId) end
    end
end
function ActivateDamageReduction(teamId, weaponSave) -- 在减伤来源武器成功支付COST开火后激活队伍减伤
    local config = GetDamageConfigBySaveName(weaponSave) -- 当前减伤来源配置
    if not config or not teamId or teamId <= 0 then return false end
    local currentFrame = GetCurrentFrame() -- 当前同步物理帧
    data.damageReductionStates[teamId] = data.damageReductionStates[teamId] or {}
    local oldState = data.damageReductionStates[teamId][weaponSave] -- 当前来源已有减伤状态
    local expireFrame = currentFrame + config.duration * FrameRate -- 本次减伤结束帧
    local reduction = config.reduction -- 本次减伤比例
    if oldState then
        expireFrame = math.max(expireFrame, oldState.expireFrame or 0)
        reduction = math.max(reduction, oldState.reduction or 0)
    end
    data.damageReductionStates[teamId][weaponSave] = {expireFrame = expireFrame, reduction = reduction}
    InitializeProtectedDeviceHealth(teamId)
    UpdateDamageReductionUI(teamId)
    return true
end
function DeactivateDamageReduction(teamId, weaponSave) -- 移除指定队伍的一个减伤来源
    local states = data.damageReductionStates[teamId] -- 当前队伍减伤状态表
    if not states then return end
    states[weaponSave] = nil
    if next(states) == nil then data.damageReductionStates[teamId] = nil end
    UpdateDamageReductionUI(teamId)
end
function RemoveAllDamageReductionForTeam(teamId) -- 移除指定队伍全部减伤来源并清理本地UI
    data.damageReductionStates[teamId] = nil
    DamageReduction_ClearUI(teamId)
end
local function HandleDeviceDamage(teamId, deviceId, newHealthRatio) -- 根据受击前后绝对生命差计算装置应恢复的减伤部分
    if not DeviceExists(deviceId) or not teamId or teamId <= 0 then return end
    local reduction = GetTeamMaxReduction(teamId) -- 当前受击队伍最高减伤比例
    local initialHealth = GetDeviceInitialHitpoints(deviceId) -- 当前装置初始绝对生命值
    if reduction <= 0 or not initialHealth or initialHealth <= 0 then
        if initialHealth and initialHealth > 0 then data.damageReductionDeviceHealth[deviceId] = newHealthRatio * initialHealth end
        return
    end
    local currentHealth = newHealthRatio * initialHealth -- 本次受击后的绝对生命值
    local previousHealth = data.damageReductionDeviceHealth[deviceId] -- 本次受击前缓存绝对生命值
    if not previousHealth then previousHealth = GetDeviceHitpoints(deviceId) end
    local lostHealth = math.max(0, (previousHealth or currentHealth) - currentHealth) -- 本次受击损失的绝对生命值
    data.damageReductionDeviceHealth[deviceId] = currentHealth
    if lostHealth > 0 then QueueDeviceHeal(deviceId, lostHealth * reduction) end
end
local function RequestSplashReduction(projectileNodeId, hitPos) -- 记录一枚射弹本帧首次命中的溅射减伤补偿请求
    if not HasActiveReduction() then return end
    if not hitPos or not projectileNodeId or projectileNodeId <= 0 or not NodeExists(projectileNodeId) or not IsNodeProjectile(projectileNodeId) then return end
    if data.damageReductionSplashProcessed[projectileNodeId] then return end
    data.damageReductionSplashProcessed[projectileNodeId] = true
    local attackerTeamId = NodeTeam(projectileNodeId) -- 当前射弹所属攻击队伍ID
    local projectileSaveName = GetNodeProjectileSaveName(projectileNodeId) -- 当前射弹SaveName
    if attackerTeamId <= 0 or not projectileSaveName or projectileSaveName == "" then return end
    table.insert(data.damageReductionPendingSplashes, {attackerTeamId = attackerTeamId, projectileSaveName = projectileSaveName, hitX = hitPos.x, hitY = hitPos.y})
end
-- 2026-12-10 二次优化：把"受保护队伍的结构连接"缓存起来（每 25 帧重建一次），
-- 帧内只做纯 Lua 的点-线段距离，不再每帧对全图节点/连接发引擎调用（大图主要卡点）。
local BA_PROTECTED_LINK_REFRESH = 25 -- 缓存重建间隔（帧）
local BA_PROTECTED_LINK_CACHE = {frame = -1, entries = {}}
local function RebuildProtectedLinkCache(frame) -- 遍历全图，挑出受保护队伍的结构连接
    local entries = {}
    local processedLinks = {}
    for sideId = 0, 2 do
        local nodeCount = NodeCount(sideId) -- 当前阵营结构节点数量
        for nodeIndex = 0, nodeCount - 1 do
            local nodeId = GetNodeId(sideId, nodeIndex) -- 当前遍历结构节点ID
            if nodeId > 0 and NodeExists(nodeId) then
                local victimTeamId = NodeTeam(nodeId) -- 当前结构节点所属队伍ID
                if GetTeamMaxReduction(victimTeamId) > 0 then
                    local linkCount = NodeLinkCount(nodeId) -- 当前节点连接数量
                    for linkIndex = 0, linkCount - 1 do
                        local linkedNodeId = NodeLinkedNodeId(nodeId, linkIndex) -- 当前连接另一端节点ID
                        if linkedNodeId > 0 and NodeExists(linkedNodeId) then
                            local key, a, b = MakeLinkKey(nodeId, linkedNodeId) -- 当前结构连接稳定键与排序节点
                            if not processedLinks[key] then
                                processedLinks[key] = true
                                local posA = NodePosition(a) -- 当前连接A端位置
                                local posB = NodePosition(b) -- 当前连接B端位置
                                if posA and posB and GetLinkMaterialSaveName(a, b) ~= "" and GetLinkHealth(a, b) > 0 then
                                    entries[#entries + 1] = {a = a, b = b, teamId = victimTeamId,
                                                             ax = posA.x, ay = posA.y,
                                                             bx = posB.x, by = posB.y}
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    BA_PROTECTED_LINK_CACHE.frame = frame
    BA_PROTECTED_LINK_CACHE.entries = entries
end
local function DistanceToSegment(px, py, ax, ay, bx, by) -- 点到线段最短距离（纯数值，避免 Vec3 分配）
    local dx, dy = bx - ax, by - ay
    local lengthSqr = dx * dx + dy * dy
    local t = 0
    if lengthSqr > 0 then
        t = ((px - ax) * dx + (py - ay) * dy) / lengthSqr
        if t < 0 then t = 0 elseif t > 1 then t = 1 end
    end
    local ex, ey = px - (ax + dx * t), py - (ay + dy * t)
    return math.sqrt(ex * ex + ey * ey)
end
local function ProcessPendingSplashes() -- 批量估算受保护结构连接遭受的射弹溅射伤害并加入回血队列
    local requests = data.damageReductionPendingSplashes -- 本帧待处理溅射请求列表
    if #requests == 0 then return end
    if not HasActiveReduction() then return end
    local resolved = {} -- 已取得实际溅射参数的请求列表
    for index = 1, #requests do -- 循环变量用于按确定范围遍历当前数据
        local request = requests[index] -- 当前溅射请求
        local splashDamage = GetProjectileValue(request.projectileSaveName, request.attackerTeamId, COMMANDER_CURRENT, "ProjectileSplashDamage", 0) -- 当前射弹最大溅射伤害
        local splashRadius = GetProjectileValue(request.projectileSaveName, request.attackerTeamId, COMMANDER_CURRENT, "ProjectileSplashDamageMaxRadius", 0) -- 当前射弹最大溅射半径
        if type(splashDamage) == "number" and splashDamage > 0 and type(splashRadius) == "number" and splashRadius > 0 then table.insert(resolved, {attackerTeamId = request.attackerTeamId, hitX = request.hitX, hitY = request.hitY, splashDamage = splashDamage, splashRadius = splashRadius}) end
    end
    if #resolved == 0 then return end
    local frame = GetCurrentFrame() -- 当前同步物理帧
    local cache = BA_PROTECTED_LINK_CACHE
    if cache.frame < 0 or frame - cache.frame >= BA_PROTECTED_LINK_REFRESH then
        RebuildProtectedLinkCache(frame)
        cache = BA_PROTECTED_LINK_CACHE
    end
    local entries = cache.entries
    for index = 1, #entries do -- 循环变量用于按确定范围遍历缓存连接
        local entry = entries[index] -- 当前缓存连接
        local reduction = GetTeamMaxReduction(entry.teamId) -- 当前结构所属队伍最高减伤比例
        if reduction > 0 then
            local totalHeal = 0 -- 当前连接需要补偿的总溅射伤害
            local attackerTeamId = 0 -- 最后一个有效溅射来源队伍ID
            for requestIndex = 1, #resolved do -- 循环变量用于按确定范围遍历当前数据
                local splash = resolved[requestIndex] -- 当前解析后的溅射请求
                local range = DistanceToSegment(splash.hitX, splash.hitY, entry.ax, entry.ay, entry.bx, entry.by) -- 当前连接到溅射中心距离
                if range <= splash.splashRadius then
                    local falloff = math.max(0, 1 - range / splash.splashRadius) -- 当前线性溅射衰减系数
                    totalHeal = totalHeal + splash.splashDamage * falloff * reduction
                    attackerTeamId = splash.attackerTeamId
                end
            end
            if totalHeal > 0 and attackerTeamId > 0 then QueueLinkHeal(entry.a, entry.b, totalHeal, attackerTeamId, LINKBREAK_SPLASH) end
        end
    end
end
local function DamageReduction_RefreshHealthBaselines() -- 刷新当前受保护队伍装置生命基线以兼容维修和其他治疗
    for teamId, _ in pairs(data.damageReductionStates) do -- 循环变量用于按确定范围遍历当前数据
        if GetTeamMaxReduction(teamId) > 0 then
            local count = GetDeviceCount(teamId) -- 当前受保护队伍装置数量
            for index = 0, count - 1 do -- 循环变量用于按确定范围遍历当前数据
                local deviceId = GetDeviceId(teamId, index) -- 当前遍历受保护装置ID
                if deviceId and deviceId > 0 and DeviceExists(deviceId) and not data.damageReductionPendingDeviceHeals[deviceId] then data.damageReductionDeviceHealth[deviceId] = GetDeviceHitpoints(deviceId) end
            end
        end
    end
end
local function DamageReduction_Update(frame) -- 在同步物理帧中处理溅射补偿 回血队列 状态到期和光环特效
    data.lastPhysicsFrame = frame
    ProcessPendingSplashes()
    data.damageReductionPendingSplashes = {}
    data.damageReductionSplashProcessed = {}
    ProcessPendingHeals(frame)
    local teamIds = BA_SortedNumericKeys(data.damageReductionStates) -- 按ID排序的减伤队伍列表
    for teamIndex = 1, #teamIds do -- 循环变量用于按确定范围遍历当前数据
        local teamId = teamIds[teamIndex] -- 当前减伤队伍ID
        local states = data.damageReductionStates[teamId] -- 当前队伍减伤来源表
        local sourceNames = SortedStringKeys(states) -- 当前队伍按名称排序的减伤来源列表
        for sourceIndex = 1, #sourceNames do -- 循环变量用于按确定范围遍历当前数据
            local weaponSave = sourceNames[sourceIndex] -- 当前减伤来源SaveName
            local state = states[weaponSave] -- 当前减伤来源状态
            local config = GetDamageConfigBySaveName(weaponSave) -- 当前减伤来源配置
            if not state or frame >= (state.expireFrame or 0) then
                states[weaponSave] = nil
            elseif config and config.effect_path and frame % (config.effect_interval or 25) == 0 then
                SpawnWeaponEffect(teamId, weaponSave, config)
            end
        end
        if next(states) == nil then data.damageReductionStates[teamId] = nil end
    end
    DamageReduction_RefreshHealthBaselines()
    if frame % FrameRate == 0 then -- 2026-12-10：1 秒一更（原 5 帧）
        local localTeam = GetLocalTeamId() -- 当前本地队伍ID
        if localTeam > 0 then UpdateDamageReductionUI(localTeam) end
    end
end
local function DamageReduction_ResetSharedState() -- 清空全部减伤共享战斗状态
    data.damageReductionStates = {}
    data.damageReductionDeviceHealth = {}
    data.damageReductionSplashProcessed = {}
    data.damageReductionPendingLinkHeals = {}
    data.damageReductionPendingDeviceHeals = {}
    data.damageReductionPendingSplashes = {}
end
local function DamageReduction_ResetLocalState() -- 清理全部本地减伤提示UI
    for teamId, _ in pairs(DamageReductionUIIds) do DamageReduction_ClearUI(teamId) end
    DamageReductionUIIds = {}
end
RegisterEventHandler("Load", function(gameStart) -- 初始化或恢复减伤系统
    if gameStart then DamageReduction_ResetSharedState() end
    data.damageReductionStates = data.damageReductionStates or {}
    data.damageReductionDeviceHealth = data.damageReductionDeviceHealth or {}
    data.damageReductionSplashProcessed = data.damageReductionSplashProcessed or {}
    data.damageReductionPendingLinkHeals = data.damageReductionPendingLinkHeals or {}
    data.damageReductionPendingDeviceHeals = data.damageReductionPendingDeviceHeals or {}
    data.damageReductionPendingSplashes = data.damageReductionPendingSplashes or {}
    DamageReduction_ResetLocalState()
    local currentLanguage = language or "Chinese" -- 当前本地语言
    if currentLanguage ~= "Chinese" then currentLanguage = "English" end
    local scripts = BA_STRINGS.Language[currentLanguage].scripts -- 当前语言脚本文本表
    for index = 1, #ATSUKO_DAMAGE_CONFIGS do -- 循环变量用于按确定范围遍历当前数据
        local config = ATSUKO_DAMAGE_CONFIGS[index] -- 当前减伤配置
        if config.text_key and scripts[config.text_key] then config.ui_text_fmt = scripts[config.text_key] end
    end
end)
RegisterEventHandler("OnRestart", function() -- 战斗重开时重置减伤系统
    DamageReduction_ResetLocalState()
    DamageReduction_ResetSharedState()
end)
RegisterEventHandler("Update", DamageReduction_Update)
RegisterEventHandler("OnLinkHit", function(nodeIdA, nodeIdB, objectId, objectTeamId, objectSaveName, damage, pos, reflectedByEnemy) -- 普通射弹命中结构时补偿直接伤害并登记溅射伤害
    local victimTeamId = NodeTeam(nodeIdA) -- 当前被击中结构所属队伍ID
    if victimTeamId <= 0 then victimTeamId = NodeTeam(nodeIdB) end
    local reduction = GetTeamMaxReduction(victimTeamId) -- 当前受击队伍最高减伤比例
    if reduction > 0 and damage and damage > 0 and NodeExists(nodeIdA) and NodeExists(nodeIdB) and GetLinkMaterialSaveName(nodeIdA, nodeIdB) ~= "" and GetLinkHealth(nodeIdA, nodeIdB) > 0 then QueueLinkHeal(nodeIdA, nodeIdB, damage * reduction, objectTeamId, LINKBREAK_PROJECTILE) end
    RequestSplashReduction(objectId, pos)
end)
RegisterEventHandler("OnLinkHitBeam", function(nodeIdA, nodeIdB, weaponId, weaponTeamId, projectileSaveName, damage, pos, normal) -- 光束命中结构时按实际伤害补偿减伤部分
    local victimTeamId = NodeTeam(nodeIdA) -- 当前被光束击中结构所属队伍ID
    if victimTeamId <= 0 then victimTeamId = NodeTeam(nodeIdB) end
    local reduction = GetTeamMaxReduction(victimTeamId) -- 当前受击队伍最高减伤比例
    if reduction > 0 and damage and damage > 0 and NodeExists(nodeIdA) and NodeExists(nodeIdB) and GetLinkMaterialSaveName(nodeIdA, nodeIdB) ~= "" and GetLinkHealth(nodeIdA, nodeIdB) > 0 then QueueLinkHeal(nodeIdA, nodeIdB, damage * reduction, weaponTeamId, LINKBREAK_BEAM) end
end)
RegisterEventHandler("OnDeviceHit", function(teamId, deviceId, saveName, newHealth, projectileNodeId, projectileTeamId, pos, reflectedByEnemy) -- 普通射弹命中装置时补偿减伤部分并登记溅射
    HandleDeviceDamage(teamId, deviceId, newHealth)
    RequestSplashReduction(projectileNodeId, pos)
end)
RegisterEventHandler("OnDeviceHitBeam", function(teamId, deviceId, saveName, newHealth, weaponId, projectileSaveName, pos) -- 光束命中装置时补偿减伤部分
    HandleDeviceDamage(teamId, deviceId, newHealth)
end)
RegisterEventHandler("OnTerrainHit", function(terrainId, damage, projectileNodeId, projectileSaveName, surfaceType, pos, normal, reflectedByEnemy) -- 射弹命中地形时登记溅射减伤请求
    RequestSplashReduction(projectileNodeId, pos)
end)
RegisterEventHandler("OnExecuteProjectileAction", function(nodeId, saveName, pos, normal, hitType, hitTeamId, hitSaveName) -- 射弹执行碰撞动作时登记溅射减伤请求
    RequestSplashReduction(nodeId, pos)
end)
RegisterEventHandler("OnProjectileDestroyed", function(nodeId, teamId, saveName, structureIdHit, destroyType) -- 射弹销毁时清理本帧溅射去重标记
    data.damageReductionSplashProcessed[nodeId] = nil
end)
RegisterEventHandler("OnDeviceCreated", function(teamId, deviceId, saveName, nodeA, nodeB, t, upgradedId) -- 装置升级时迁移减伤生命基线和待回血记录
    if upgradedId and upgradedId > 0 then
        if data.damageReductionDeviceHealth[upgradedId] then data.damageReductionDeviceHealth[deviceId] = data.damageReductionDeviceHealth[upgradedId] data.damageReductionDeviceHealth[upgradedId] = nil end
        if data.damageReductionPendingDeviceHeals[upgradedId] then data.damageReductionPendingDeviceHeals[deviceId] = data.damageReductionPendingDeviceHeals[upgradedId] data.damageReductionPendingDeviceHeals[deviceId].deviceId = deviceId data.damageReductionPendingDeviceHeals[upgradedId] = nil end
    end
    if DeviceExists(deviceId) and GetTeamMaxReduction(teamId) > 0 then data.damageReductionDeviceHealth[deviceId] = GetDeviceHitpoints(deviceId) end
end)
RegisterEventHandler("OnDeviceCompleted", function(teamId, deviceId, saveName) -- 新装置完成建造后立即建立减伤生命基线避免首次受击缺失历史值
    if DeviceExists(deviceId) and GetTeamMaxReduction(teamId) > 0 then data.damageReductionDeviceHealth[deviceId] = GetDeviceHitpoints(deviceId) end
end)
RegisterEventHandler("OnDeviceMoved", function(teamId, deviceId, temporaryDeviceId, saveName) -- 装置移动时迁移减伤生命基线和待回血记录
    if temporaryDeviceId and temporaryDeviceId > 0 then
        if data.damageReductionDeviceHealth[temporaryDeviceId] then data.damageReductionDeviceHealth[deviceId] = data.damageReductionDeviceHealth[temporaryDeviceId] data.damageReductionDeviceHealth[temporaryDeviceId] = nil end
        if data.damageReductionPendingDeviceHeals[temporaryDeviceId] then data.damageReductionPendingDeviceHeals[deviceId] = data.damageReductionPendingDeviceHeals[temporaryDeviceId] data.damageReductionPendingDeviceHeals[deviceId].deviceId = deviceId data.damageReductionPendingDeviceHeals[temporaryDeviceId] = nil end
    end
end)
RegisterEventHandler("OnDeviceDestroyed", function(teamId, deviceId, saveName, nodeA, nodeB, t) -- 装置摧毁时清理减伤生命记录并检查来源是否仍存在
    data.damageReductionDeviceHealth[deviceId] = nil
    data.damageReductionPendingDeviceHeals[deviceId] = nil
    local config = GetDamageConfigBySaveName(saveName) -- 当前摧毁装置是否为减伤来源配置
    if config and not HasOtherWeaponInTeam(teamId, saveName, deviceId) then DeactivateDamageReduction(teamId, saveName) end
end)
RegisterEventHandler("OnDeviceDeleted", function(teamId, deviceId, saveName, nodeA, nodeB, t) -- 装置删除时清理减伤生命记录并检查来源是否仍存在
    data.damageReductionDeviceHealth[deviceId] = nil
    data.damageReductionPendingDeviceHeals[deviceId] = nil
    local config = GetDamageConfigBySaveName(saveName) -- 当前删除装置是否为减伤来源配置
    if config and not HasOtherWeaponInTeam(teamId, saveName, deviceId) then DeactivateDamageReduction(teamId, saveName) end
end)
RegisterEventHandler("OnDeviceTeamUpdated", function(oldTeamId, newTeamId, deviceId, saveName) -- 装置换队后结束失去来源的旧队伍减伤并刷新新队伍生命基线
    local config = GetDamageConfigBySaveName(saveName) -- 当前换队装置是否为减伤来源配置
    if config and oldTeamId and oldTeamId > 0 and not HasOtherWeaponInTeam(oldTeamId, saveName, deviceId) then DeactivateDamageReduction(oldTeamId, saveName) end
    if DeviceExists(deviceId) and newTeamId and newTeamId > 0 and GetTeamMaxReduction(newTeamId) > 0 then data.damageReductionDeviceHealth[deviceId] = GetDeviceHitpoints(deviceId) else data.damageReductionDeviceHealth[deviceId] = nil end
end)
Log("Blue Archive:RegisterDamageReduction")
