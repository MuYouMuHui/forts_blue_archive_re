local function ClampDistanceFalloffConstant(value) -- 将距离衰减常数限制到0到1范围
    local falloffConstant = tonumber(value) or 0 -- 当前配置使用的距离衰减常数
    if falloffConstant < 0 then
        return 0
    end
    if falloffConstant > 1 then
        return 1
    end
    return falloffConstant
end
local function EnsureProjectileStructureDamageMultiplierState() -- 初始化或恢复动态射弹结构伤害倍率系统的持久状态
    if type(data.ProjectileStructureDamageMultiplierState) ~= "table" then
        data.ProjectileStructureDamageMultiplierState = {}
    end
    local state = data.ProjectileStructureDamageMultiplierState -- 当前动态射弹结构伤害倍率系统的持久状态表
    if type(state.NextId) ~= "number" or state.NextId < 1 then
        state.NextId = 1 -- 当前系统下一个可分配的伤害倍率Id
    end
    if type(state.ConfigsById) ~= "table" then
        state.ConfigsById = {} -- 当前系统按伤害倍率Id索引的配置表
    end
    if type(state.TeamDamageHandlers) ~= "table" then
        state.TeamDamageHandlers = {} -- 当前系统按队伍Id索引的受击监听处理配置表
    end
    return state
end
local function IsValidTeamIdForHandler(teamId) -- 判断给定队伍Id是否可以作为受击监听处理的键
    if type(teamId) ~= "number" then
        return false
    end
    if teamId == TEAM_ANY or teamId == TEAM_NEUTRAL or teamId == TEAM_OBS then
        return false
    end
    return true
end
function AddProjectileStructureDamageMultiplier(projectileSaveName, damageMultiplier, distanceFalloffConstant, teamId) -- 公共接口 为指定射弹和指定队伍动态添加结构伤害倍率配置并返回唯一Id 失败返回-1
    if type(projectileSaveName) ~= "string" or projectileSaveName == "" then
        return -1
    end
    local normalizedDamageMultiplier = tonumber(damageMultiplier) -- 当前准备添加的标准化伤害倍率 允许为负数和零
    local normalizedDistanceFalloffConstant = tonumber(distanceFalloffConstant) -- 当前准备添加的标准化距离衰减常数
    if normalizedDamageMultiplier == nil or normalizedDistanceFalloffConstant == nil then
        return -1
    end
    if teamId == nil then
        teamId = TEAM_ANY -- 未指定队伍时默认对所有队伍生效
    end
    if type(teamId) ~= "number" then
        return -1
    end
    local state = EnsureProjectileStructureDamageMultiplierState() -- 当前动态射弹结构伤害倍率系统状态
    for _, existingConfig in pairs(state.ConfigsById) do -- 循环变量用于按确定范围遍历当前数据
        if existingConfig.ProjectileSaveName == projectileSaveName and existingConfig.TeamId == teamId then
            return -1
        end
    end
    local multiplierId = state.NextId -- 当前新配置分配到的唯一伤害倍率Id
    local config = {Id = multiplierId, ProjectileSaveName = projectileSaveName, TeamId = teamId, DamageMultiplier = normalizedDamageMultiplier, DistanceFalloffConstant = ClampDistanceFalloffConstant(normalizedDistanceFalloffConstant)} -- 当前新添加的完整伤害倍率配置
    state.NextId = multiplierId + 1
    state.ConfigsById[multiplierId] = config
    return multiplierId
end
function RemoveProjectileStructureDamageMultiplier(multiplierId) -- 公共接口 根据添加接口返回的Id移除结构伤害倍率配置 成功返回1 失败返回-1
    local normalizedId = tonumber(multiplierId) -- 当前准备移除的标准化伤害倍率Id
    if normalizedId == nil then
        return -1
    end
    local state = EnsureProjectileStructureDamageMultiplierState() -- 当前动态射弹结构伤害倍率系统状态
    local config = state.ConfigsById[normalizedId] -- 当前Id对应的伤害倍率配置 不存在时为nil
    if type(config) ~= "table" then
        return -1
    end
    state.ConfigsById[normalizedId] = nil
    return 1
end
function GetProjectileStructureDamageMultiplierConfig(multiplierId) -- 公共接口 根据伤害倍率Id获取对应配置 不存在时返回nil
    local normalizedId = tonumber(multiplierId) -- 当前准备查询的标准化伤害倍率Id
    if normalizedId == nil then
        return nil
    end
    local state = EnsureProjectileStructureDamageMultiplierState() -- 当前动态射弹结构伤害倍率系统状态
    local config = state.ConfigsById[normalizedId] -- 当前Id对应的内部伤害倍率配置 不存在时为nil
    if type(config) ~= "table" then
        return nil
    end
    local configCopy = {Id = config.Id, ProjectileSaveName = config.ProjectileSaveName, TeamId = config.TeamId, DamageMultiplier = config.DamageMultiplier, DistanceFalloffConstant = config.DistanceFalloffConstant} -- 当前返回给调用方的配置副本 防止外部直接修改内部状态
    return configCopy
end
function AddTeamDamageTakenHandler(teamId, damageReduction) -- 公共接口 为指定队伍添加受击监听处理 处理方式为根据减免比例回复血量 成功返回1 失败返回-1
    if not IsValidTeamIdForHandler(teamId) then
        return -1
    end
    local normalizedDamageReduction = tonumber(damageReduction) -- 当前准备添加的标准化减免比例 0.3表示减免30% 负值表示增伤 大于1表示治疗
    if normalizedDamageReduction == nil then
        return -1
    end
    local state = EnsureProjectileStructureDamageMultiplierState() -- 当前动态射弹结构伤害倍率系统状态
    if state.TeamDamageHandlers[teamId] ~= nil then
        return -1
    end
    state.TeamDamageHandlers[teamId] = {TeamId = teamId, DamageReduction = normalizedDamageReduction} -- 当前新添加的队伍受击监听处理配置
    return 1
end
function RemoveTeamDamageTakenHandler(teamId) -- 公共接口 移除指定队伍的受击监听处理 成功返回1 未找到返回-1
    if not IsValidTeamIdForHandler(teamId) then
        return -1
    end
    local state = EnsureProjectileStructureDamageMultiplierState() -- 当前动态射弹结构伤害倍率系统状态
    if state.TeamDamageHandlers[teamId] == nil then
        return -1
    end
    state.TeamDamageHandlers[teamId] = nil
    return 1
end
function HasTeamDamageTakenHandler(teamId) -- 公共接口 判断指定队伍是否存在受击监听处理
    if not IsValidTeamIdForHandler(teamId) then
        return false
    end
    local state = EnsureProjectileStructureDamageMultiplierState() -- 当前动态射弹结构伤害倍率系统状态
    return state.TeamDamageHandlers[teamId] ~= nil
end
function GetTeamDamageTakenHandler(teamId) -- 公共接口 获取指定队伍的受击监听处理配置副本 不存在时返回nil
    if not IsValidTeamIdForHandler(teamId) then
        return nil
    end
    local state = EnsureProjectileStructureDamageMultiplierState() -- 当前动态射弹结构伤害倍率系统状态
    local handler = state.TeamDamageHandlers[teamId] -- 当前队伍的受击监听处理配置
    if type(handler) ~= "table" then
        return nil
    end
    return {TeamId = handler.TeamId, DamageReduction = handler.DamageReduction}
end
function OverrideTeamDamageTakenHandler(teamId, damageReduction) -- 公共接口 覆盖指定队伍的受击监听处理配置 若不存在则创建 成功返回1 失败返回-1
    if not IsValidTeamIdForHandler(teamId) then
        return -1
    end
    local normalizedDamageReduction = tonumber(damageReduction) -- 当前准备覆盖的标准化减免比例
    if normalizedDamageReduction == nil then
        return -1
    end
    local state = EnsureProjectileStructureDamageMultiplierState() -- 当前动态射弹结构伤害倍率系统状态
    state.TeamDamageHandlers[teamId] = {TeamId = teamId, DamageReduction = normalizedDamageReduction} -- 当前覆盖后的队伍受击监听处理配置
    return 1
end
local function FindProjectileStructureDamageConfig(projectileSaveName, teamId) -- 根据射弹SaveName和队伍Id查找当前动态注册的额外结构伤害配置 优先精确匹配队伍 其次匹配通用配置
    local state = EnsureProjectileStructureDamageMultiplierState() -- 当前动态射弹结构伤害倍率系统状态
    local exactConfig = nil -- 当前查找到的精确匹配指定队伍的配置
    local anyConfig = nil -- 当前查找到的通用配置
    for _, config in pairs(state.ConfigsById) do -- 循环变量用于按确定范围遍历当前数据
        if config.ProjectileSaveName == projectileSaveName then
            if config.TeamId == teamId then
                exactConfig = config
                break
            elseif config.TeamId == TEAM_ANY then
                anyConfig = config
            end
        end
    end
    if exactConfig then
        return exactConfig
    end
    return anyConfig
end
local function ResolveVictimTeamId(nodeIdA, nodeIdB) -- 根据材料两端节点解析被击中链接实际归属的队伍Id
    local teamIdA = NodeTeam(nodeIdA) -- 当前材料第一端节点所属队伍Id
    if teamIdA ~= TEAM_ANY and teamIdA ~= TEAM_NEUTRAL and teamIdA ~= TEAM_OBS then
        return teamIdA
    end
    local teamIdB = NodeTeam(nodeIdB) -- 当前材料第二端节点所属队伍Id
    if teamIdB ~= TEAM_ANY and teamIdB ~= TEAM_NEUTRAL and teamIdB ~= TEAM_OBS then
        return teamIdB
    end
    return TEAM_NEUTRAL
end
local function ApplyDamageToLinkWithTeamHandler(nodeIdA, nodeIdB, damage, sourceTeamId, breakType) -- 对材料连接施加伤害并按照被击中队伍的受击监听处理配置修正实际伤害
    if not NodeExists(nodeIdA) or not NodeExists(nodeIdB) then
        return false
    end
    if GetLinkMaterialSaveName(nodeIdA, nodeIdB) == "" then
        return false
    end
    dlc2_ApplyDamageToLink(nodeIdA, nodeIdB, damage, sourceTeamId, breakType)
    local state = EnsureProjectileStructureDamageMultiplierState() -- 当前动态射弹结构伤害倍率系统状态
    local victimTeamId = ResolveVictimTeamId(nodeIdA, nodeIdB) -- 当前被击中链接实际归属的队伍Id
    local handler = state.TeamDamageHandlers[victimTeamId] -- 当前被击中队伍对应的受击监听处理配置
    if type(handler) ~= "table" then
        return true
    end
    local damageReduction = tonumber(handler.DamageReduction) or 0 -- 当前被击中队伍的伤害减免比例
    if damageReduction == 0 then
        return true
    end
    local reductionAmount = damage * damageReduction -- 当前根据减免比例需要回复或额外施加的伤害量
    if reductionAmount == 0 then
        return true
    end
    if not NodeExists(nodeIdA) or not NodeExists(nodeIdB) then
        return true
    end
    if GetLinkMaterialSaveName(nodeIdA, nodeIdB) == "" then
        return true
    end
    dlc2_ApplyDamageToLink(nodeIdA, nodeIdB, -reductionAmount, sourceTeamId, breakType)
    return true
end
local function CalculateAdditionalLinkDamage(splashDamage, damageMultiplier, linkDistance, splashRadius, falloffConstant) -- 根据原始溅射伤害 配置倍率 距离和衰减常数计算额外连接伤害并支持零半径精确命中
    if splashRadius == 0 then
        if linkDistance == 0 then
            return splashDamage * damageMultiplier
        end
        return 0
    end
    local normalizedDistance = linkDistance / splashRadius -- 当前连接距离相对溅射半径的归一化距离
    if normalizedDistance > 1 then
        return 0
    end
    local distanceFactor = 1 - normalizedDistance * falloffConstant -- 当前距离对应的伤害保留比例 常数0时无衰减 常数1时线性衰减到边缘0伤害
    if distanceFactor < 0 then
        distanceFactor = 0
    end
    local additionalDamage = splashDamage * damageMultiplier * distanceFactor -- 当前连接最终需要额外施加的伤害 数值允许为负数
    return additionalDamage
end
local function BuildLinkKey(nodeIdA, nodeIdB) -- 为一条材料连接生成与节点遍历方向无关的唯一键
    local lowerNodeId = nodeIdA -- 当前连接中数值较小的节点Id
    local upperNodeId = nodeIdB -- 当前连接中数值较大的节点Id
    if lowerNodeId > upperNodeId then
        lowerNodeId = nodeIdB
        upperNodeId = nodeIdA
    end
    local linkKey = tostring(lowerNodeId) .. ":" .. tostring(upperNodeId) -- 当前连接用于防止重复伤害的唯一键
    return linkKey
end
local function CollectAdditionalStructureSplashDamage(damageTeamId, hitPos, splashRadius, splashDamage, damageMultiplier, falloffConstant) -- 枚举指定坐标附近材料连接并生成本次需要施加的结构溅射伤害列表
    local processedLinks = {} -- 本次溅射已经检查过的连接集合 防止从两个端点重复计算同一条材料
    local pendingDamage = {} -- 本次溅射完成枚举后需要按固定顺序施加的连接伤害列表
    for sideId = 0, 2 do -- 当前正在枚举的结构阵营Id
        local nodeCount = NodeCount(sideId) -- 当前阵营拥有的结构节点总数
        for nodeIndex = 0, nodeCount - 1 do -- 当前正在枚举的结构节点索引
            local nodeId = GetNodeId(sideId, nodeIndex) -- 当前枚举到的结构节点Id
            if nodeId > 0 and NodeExists(nodeId) then
                local linkCount = NodeLinkCount(nodeId) -- 当前节点连接的材料数量
                for linkIndex = 0, linkCount - 1 do -- 当前正在枚举的材料连接索引
                    local linkedNodeId = NodeLinkedNodeId(nodeId, linkIndex) -- 当前材料另一端的结构节点Id
                    if linkedNodeId > 0 and NodeExists(linkedNodeId) then
                        local linkKey = BuildLinkKey(nodeId, linkedNodeId) -- 当前材料连接用于去重的唯一键
                        if not processedLinks[linkKey] then
                            processedLinks[linkKey] = true
                            local nodePosA = NodePosition(nodeId) -- 当前材料第一端节点的世界坐标
                            local nodePosB = NodePosition(linkedNodeId) -- 当前材料第二端节点的世界坐标
                            local nearestPos = LineSegNearestToPoint(nodePosA, nodePosB, hitPos) -- 当前材料线段上距离溅射中心最近的位置
                            local linkDistance = distance(hitPos, nearestPos) -- 当前材料距离溅射中心的最短距离
                            if linkDistance <= splashRadius then
                                local additionalDamage = CalculateAdditionalLinkDamage(splashDamage, damageMultiplier, linkDistance, splashRadius, falloffConstant) -- 当前材料根据距离衰减后需要额外施加的伤害
                                if additionalDamage ~= 0 then
                                    pendingDamage[#pendingDamage + 1] = {nodeIdA = nodeId, nodeIdB = linkedNodeId, damage = additionalDamage, teamId = damageTeamId}
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return pendingDamage
end
local function ApplyPendingStructureDamage(pendingDamage) -- 在完成结构枚举后按确定顺序对收集到的材料连接施加额外伤害
    local damageCount = #pendingDamage -- 本次命中需要施加伤害的材料连接数量
    for damageIndex = 1, damageCount do -- 当前正在处理的待伤害记录索引
        local damageEntry = pendingDamage[damageIndex] -- 当前需要施加的材料连接伤害记录
        ApplyDamageToLinkWithTeamHandler(damageEntry.nodeIdA, damageEntry.nodeIdB, damageEntry.damage, damageEntry.teamId, LINKBREAK_SPLASH)
    end
end
function CreateStructureSplashDamage(position, splashDamage, splashRadius, distanceFalloffConstant) -- 公共接口 在指定世界坐标创建结构溅射伤害 伤害允许为负数 半径不允许为负数 成功返回受影响材料数量 参数无效返回-1
    local normalizedSplashDamage = tonumber(splashDamage) -- 当前准备施加的标准化溅射伤害 数值允许为负数和零
    local normalizedSplashRadius = tonumber(splashRadius) -- 当前准备使用的标准化溅射范围 数值必须大于等于零
    local normalizedDistanceFalloffConstant = tonumber(distanceFalloffConstant) -- 当前准备使用的标准化距离衰减常数
    if position == nil or normalizedSplashDamage == nil or normalizedSplashRadius == nil or normalizedDistanceFalloffConstant == nil then
        return -1
    end
    if normalizedSplashRadius < 0 then
        return -1
    end
    if normalizedSplashDamage == 0 then
        return 0
    end
    local falloffConstant = ClampDistanceFalloffConstant(normalizedDistanceFalloffConstant) -- 当前经过限制后实际使用的距离衰减常数
    local damageTeamId = TEAM_NEUTRAL -- 当前4参数公共接口固定使用的中立伤害来源队伍Id 避免引入本地队伍差异
    local pendingDamage = CollectAdditionalStructureSplashDamage(damageTeamId, position, normalizedSplashRadius, normalizedSplashDamage, 1, falloffConstant) -- 当前坐标范围内按照距离计算出的待施加材料伤害列表
    ApplyPendingStructureDamage(pendingDamage)
    return #pendingDamage
end
local function ApplyAdditionalStructureSplashDamage(projectileSaveName, projectileTeamId, hitPos, config) -- 读取射弹原始溅射参数并执行动态配置要求的额外结构伤害
    local splashRadius = GetProjectileValue(projectileSaveName, projectileTeamId, COMMANDER_CURRENT, "ProjectileSplashDamageMaxRadius", 0) -- 当前射弹配置中的最大溅射半径
    local splashDamage = GetProjectileValue(projectileSaveName, projectileTeamId, COMMANDER_CURRENT, "ProjectileSplashDamage", 0) -- 当前射弹配置中的原始溅射伤害
    local damageMultiplier = tonumber(config.DamageMultiplier) or 0 -- 当前射弹配置的额外伤害倍率 允许使用负数
    local falloffConstant = ClampDistanceFalloffConstant(config.DistanceFalloffConstant) -- 当前射弹配置经过限制后的距离衰减常数
    if type(splashRadius) ~= "number" or splashRadius <= 0 then
        return
    end
    if type(splashDamage) ~= "number" or splashDamage == 0 then
        return
    end
    if damageMultiplier == 0 then
        return
    end
    local pendingDamage = CollectAdditionalStructureSplashDamage(projectileTeamId, hitPos, splashRadius, splashDamage, damageMultiplier, falloffConstant) -- 当前命中根据半径和距离计算出的待施加材料伤害列表
    ApplyPendingStructureDamage(pendingDamage)
end
local function ProjectileStructureDamage_OnLoad(gameStart) -- 在脚本Load阶段初始化或恢复动态伤害倍率状态并保留中途加入时恢复的数据
    if gameStart then data.ProjectileStructureDamageMultiplierState = nil end
    EnsureProjectileStructureDamageMultiplierState()
end
local function ProjectileStructureDamage_OnRestart() -- 在真正战斗重启时重置动态射弹结构伤害倍率系统的持久状态
    data.ProjectileStructureDamageMultiplierState = data.ProjectileStructureDamageMultiplierState or {} -- 当前动态射弹结构伤害倍率系统的持久状态表
    local state = data.ProjectileStructureDamageMultiplierState -- 当前动态射弹结构伤害倍率系统的持久状态表
    state.NextId = 1 -- 当前系统下一个可分配的伤害倍率Id
    state.ConfigsById = {} -- 当前系统按伤害倍率Id索引的配置表
    state.TeamDamageHandlers = {} -- 当前系统按队伍Id索引的受击监听处理配置表
end
local function ProjectileStructureDamage_OnLinkHit(nodeIdA, nodeIdB, objectId, objectTeamId, objectSaveName, damage, pos, reflectedByEnemy) -- 处理动态配置射弹命中材料事件并触发额外结构溅射伤害
    local config = FindProjectileStructureDamageConfig(objectSaveName, objectTeamId) -- 当前命中射弹对应的动态额外结构伤害配置
    if not config then
        return
    end
    ApplyAdditionalStructureSplashDamage(objectSaveName, objectTeamId, pos, config)
end
RegisterEventHandler("Load", ProjectileStructureDamage_OnLoad)
RegisterEventHandler("OnRestart", ProjectileStructureDamage_OnRestart)
RegisterEventHandler("OnLinkHit", ProjectileStructureDamage_OnLinkHit)
Log("Blue Archive:RegisterProjectileStructureDamageMultiplier")
