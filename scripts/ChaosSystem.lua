-- Blue Archive 混乱系统
CHAOS_CONFIG = {BA_Kayoko2 = {ChaosDuration = 15, ChaosRadius = 1200, ChaosStackable = true, ChaosEffectPath = path .. "/effects/BA_CHAOS_icon.lua"}} -- 内置混乱射弹配置
CHAOS_FORCE_CONFIG = {ForceMinX = -500000, ForceMaxX = 500000, ForceMinY = -500000, ForceMaxY = 500000, ApplyInterval = 1, Duration = 10, SelectedTextStyle = "Normal"} -- 混乱弹道随机力配置
local ChaosEffectIds = {} -- 本地混乱武器世界特效ID表
local ChaosSelectedDeviceId = nil -- 本地当前选中的混乱武器ID
local ChaosSelectedUIId = nil -- 本地混乱剩余时间提示UI编号
local function FindChaosConfig(projectileSaveName, projectileTeamId) -- 查询射弹自定义配置或内置混乱配置
    if not projectileSaveName or projectileSaveName == "" then return nil end
    local dynamicConfig = GetProjectileValue(projectileSaveName, projectileTeamId or 0, COMMANDER_CURRENT or 0, "Chaos", nil) -- 射弹数据库中的动态混乱配置
    if type(dynamicConfig) == "table" and (dynamicConfig.ChaosDuration or dynamicConfig.ChaosRadius or dynamicConfig.ChaosStackable ~= nil or dynamicConfig.ChaosEffectPath) then return dynamicConfig end
    return CHAOS_CONFIG[projectileSaveName]
end
local function RemoveChaosEffect(weaponId) -- 删除指定武器的本地混乱特效
    local effectId = ChaosEffectIds[weaponId] -- 当前武器的本地混乱特效ID
    if effectId then CancelEffect(effectId) end
    ChaosEffectIds[weaponId] = nil
end
local function EnsureChaosEffect(weaponId, effectPath) -- 为有效混乱武器建立本地世界特效
    if ChaosEffectIds[weaponId] or not effectPath or effectPath == "" or not DeviceExists(weaponId) then return end
    local position = GetDevicePosition(weaponId) -- 当前混乱武器世界位置
    if position then
        local effectId = SpawnEffect(effectPath, position) -- 新创建的本地混乱特效ID
        if effectId and effectId > 0 then ChaosEffectIds[weaponId] = effectId end
    end
end
local function RemoveChaosWeapon(weaponId) -- 清理指定武器的共享混乱状态与本地表现
    if data.chaosWeapons then data.chaosWeapons[weaponId] = nil end
    RemoveChaosEffect(weaponId)
    if ChaosSelectedDeviceId == weaponId then
        ChaosSelectedDeviceId = nil
        if ChaosSelectedUIId then DynamicUI_Kill(ChaosSelectedUIId) end
        ChaosSelectedUIId = nil
    end
end
local function ApplyChaosToWeapon(weaponId, config, currentFrame) -- 按配置对指定武器施加或叠加混乱时间
    if not weaponId or weaponId <= 0 or not DeviceExists(weaponId) then return end
    local durationFrames = math.max(1, math.floor((config.ChaosDuration or 15) * FrameRate + 0.5)) -- 本次混乱持续帧数
    local currentInfo = data.chaosWeapons[weaponId] -- 当前已有混乱记录
    local expireFrame = currentFrame + durationFrames -- 默认混乱结束帧
    if currentInfo then
        if config.ChaosStackable then
            expireFrame = math.max(currentFrame, currentInfo.expireFrame or currentFrame) + durationFrames
        else
            expireFrame = math.max(currentInfo.expireFrame or 0, expireFrame)
        end
    end
    data.chaosWeapons[weaponId] = {expireFrame = expireFrame, effectPath = config.ChaosEffectPath or path .. "/effects/BA_CHAOS_icon.lua"}
end
local function ApplyChaosAround(hitPos, config, currentFrame) -- 对命中点半径内的全部武器施加混乱
    if not hitPos or not config then return end
    local radius = config.ChaosRadius or 0 -- 混乱作用半径
    if radius <= 0 then return end
    local totalDevices = GetTotalDeviceCount() -- 当前世界全部装置数量
    for deviceIndex = 0, totalDevices - 1 do -- 循环变量用于按确定范围遍历当前数据
        local deviceId = GetTotalDeviceId(deviceIndex) -- 当前遍历装置ID
        if deviceId > 0 and DeviceExists(deviceId) and IsWeapon(deviceId) then
            local position = GetDevicePosition(deviceId) -- 当前遍历武器位置
            if position and distance(hitPos, position) <= radius then ApplyChaosToWeapon(deviceId, config, currentFrame) end
        end
    end
end
local function RegisterChaosProjectile(projectileNodeId, currentFrame) -- 把混乱武器新生成的射弹加入随机施力追踪
    if not projectileNodeId or projectileNodeId <= 0 then return end
    data.chaosProjectiles[projectileNodeId] = {lastApplyFrame = currentFrame, expireFrame = currentFrame + math.max(1, math.floor((CHAOS_FORCE_CONFIG.Duration or 10) * FrameRate + 0.5))}
end
local function RemoveChaosProjectile(projectileNodeId) -- 移除指定混乱射弹追踪记录
    if data.chaosProjectiles then data.chaosProjectiles[projectileNodeId] = nil end
end
local function MigrateChaosWeapon(oldId, newId) -- 在升级或移动导致ID变化时迁移混乱状态
    if not oldId or oldId <= 0 or not newId or newId <= 0 or oldId == newId then return end
    if data.chaosWeapons[oldId] then
        data.chaosWeapons[newId] = data.chaosWeapons[oldId]
        data.chaosWeapons[oldId] = nil
    end
    if ChaosEffectIds[oldId] then RemoveChaosEffect(oldId) end
    if ChaosSelectedDeviceId == oldId then ChaosSelectedDeviceId = newId end
end
local function Chaos_UpdateSelectedUI(frame) -- 更新本地选中混乱武器的剩余时间提示
    if not ChaosSelectedDeviceId then return end
    local info = data.chaosWeapons[ChaosSelectedDeviceId] -- 当前选中武器的混乱记录
    if not info or not DeviceExists(ChaosSelectedDeviceId) or GetDeviceTeamIdActual(ChaosSelectedDeviceId) ~= GetLocalTeamId() then
        ChaosSelectedDeviceId = nil
        if ChaosSelectedUIId then DynamicUI_Kill(ChaosSelectedUIId) end
        ChaosSelectedUIId = nil
        return
    end
    local remainSec = math.max(0, (info.expireFrame - frame) / FrameRate) -- 当前混乱剩余秒数
    local textValue = string.format(BA_STRINGS.Language[language].scripts.BA_CHAOS, math.ceil(remainSec)) -- 当前混乱提示文本（2026-12-10：不显示小数）
    if ChaosSelectedUIId then
        local result = DynamicUI_Update(ChaosSelectedUIId, textValue) -- UI更新结果
        if result == -1 then ChaosSelectedUIId = DynamicUI_Show("", "ChaosSelectedText", textValue, 999999, Colour(255, 255, 255, 255)) end
    else
        ChaosSelectedUIId = DynamicUI_Show("", "ChaosSelectedText", textValue, 999999, Colour(255, 255, 255, 255))
    end
end
local function Chaos_Update(frame) -- 在同步物理帧中维护混乱状态并按稳定ID顺序施加确定性随机力
    data.lastPhysicsFrame = frame
    local weaponIds = BA_SortedNumericKeys(data.chaosWeapons) -- 按ID排序的混乱武器列表
    for index = 1, #weaponIds do -- 循环变量用于按确定范围遍历当前数据
        local weaponId = weaponIds[index] -- 当前混乱武器ID
        local info = data.chaosWeapons[weaponId] -- 当前混乱状态记录
        if not info or frame >= (info.expireFrame or 0) or not DeviceExists(weaponId) then
            RemoveChaosWeapon(weaponId)
        else
            EnsureChaosEffect(weaponId, info.effectPath)
            local effectId = ChaosEffectIds[weaponId] -- 当前本地混乱特效ID
            local position = GetDevicePosition(weaponId) -- 当前混乱武器世界位置
            if effectId and position then SetEffectPosition(effectId, position) end
        end
    end
    local projectileIds = BA_SortedNumericKeys(data.chaosProjectiles) -- 按数值ID稳定排序的混乱射弹列表
    for index = 1, #projectileIds do -- 循环变量用于按确定范围遍历当前数据
        local projectileId = projectileIds[index] -- 当前混乱射弹ID
        local info = data.chaosProjectiles[projectileId] -- 当前混乱射弹追踪记录
        if not info or not NodeExists(projectileId) or frame >= (info.expireFrame or 0) then
            RemoveChaosProjectile(projectileId)
        elseif frame - (info.lastApplyFrame or frame) >= (CHAOS_FORCE_CONFIG.ApplyInterval or 1) then
            local forceX = GetRandomFloat(CHAOS_FORCE_CONFIG.ForceMinX, CHAOS_FORCE_CONFIG.ForceMaxX, "BA chaos force x") -- 当前射弹确定性X随机力
            local forceY = GetRandomFloat(CHAOS_FORCE_CONFIG.ForceMinY, CHAOS_FORCE_CONFIG.ForceMaxY, "BA chaos force y") -- 当前射弹确定性Y随机力
            dlc2_ApplyForce(projectileId, Vec3(forceX, forceY, 0))
            info.lastApplyFrame = frame
        end
    end
    if frame % FrameRate == 0 then Chaos_UpdateSelectedUI(frame) end -- 2026-12-10：1 秒一更
end
local function Chaos_ResetSharedState() -- 清空全部共享混乱状态
    data.chaosWeapons = {}
    data.chaosProjectiles = {}
end
local function Chaos_ResetLocalState() -- 清理全部本地混乱特效与提示UI
    for weaponId, _ in pairs(ChaosEffectIds) do RemoveChaosEffect(weaponId) end
    ChaosEffectIds = {}
    if ChaosSelectedUIId then DynamicUI_Kill(ChaosSelectedUIId) end
    ChaosSelectedUIId = nil
    ChaosSelectedDeviceId = nil
end
RegisterEventHandler("Load", function(gameStart) -- 初始化或恢复混乱系统
    if gameStart then Chaos_ResetSharedState() end
    data.chaosWeapons = data.chaosWeapons or {}
    data.chaosProjectiles = data.chaosProjectiles or {}
    Chaos_ResetLocalState()
end)
RegisterEventHandler("OnRestart", function() -- 战斗重开时重置混乱系统
    Chaos_ResetLocalState()
    Chaos_ResetSharedState()
end)
RegisterEventHandler("Update", Chaos_Update)
RegisterEventHandler("OnDeviceHit", function(teamId, deviceId, saveName, newHealth, projectileNodeId, projectileTeamId, pos, reflectedByEnemy) -- 射弹命中装置时触发混乱范围检测
    local projectileSaveName = GetNodeProjectileSaveName(projectileNodeId) -- 实际命中射弹SaveName
    local config = FindChaosConfig(projectileSaveName, projectileTeamId) -- 当前射弹混乱配置
    if config then ApplyChaosAround(pos, config, data.lastPhysicsFrame or 0) end
end)
RegisterEventHandler("OnLinkHit", function(nodeA, nodeB, objectId, objectTeamId, objectSaveName, damage, pos, reflectedByEnemy) -- 射弹命中结构时触发混乱范围检测
    local config = FindChaosConfig(objectSaveName, objectTeamId) -- 当前射弹混乱配置
    if config then ApplyChaosAround(pos, config, data.lastPhysicsFrame or 0) end
end)
RegisterEventHandler("OnTerrainHit", function(terrainId, damage, projectileNodeId, projectileSaveName, surfaceType, pos, normal, reflectedByEnemy) -- 射弹命中地形时触发混乱范围检测
    local projectileTeamId = NodeExists(projectileNodeId) and NodeTeam(projectileNodeId) or 0 -- 当前射弹所属队伍
    local config = FindChaosConfig(projectileSaveName, projectileTeamId) -- 当前射弹混乱配置
    if config then ApplyChaosAround(pos, config, data.lastPhysicsFrame or 0) end
end)
RegisterEventHandler("OnWeaponFired", function(teamId, saveName, weaponId, projectileNodeId, projectileNodeIdFrom) -- 混乱武器开火时标记新射弹
    if type(BA_GetReplacedProjectileNodeId) == "function" and projectileNodeId then
        local swapped = BA_GetReplacedProjectileNodeId(projectileNodeId)
        if swapped then projectileNodeId = swapped end
    end
    local info = data.chaosWeapons[weaponId] -- 当前开火武器混乱记录
    if info and (info.expireFrame or 0) > (data.lastPhysicsFrame or 0) then RegisterChaosProjectile(projectileNodeId, data.lastPhysicsFrame or 0) end
end)
RegisterEventHandler("OnProjectileDestroyed", function(nodeId, teamId, saveName, structureIdHit, destroyType) -- 射弹销毁时清理混乱射弹追踪
    RemoveChaosProjectile(nodeId)
end)
RegisterEventHandler("OnDeviceCreated", function(teamId, deviceId, saveName, nodeA, nodeB, t, upgradedId) -- 装置升级后迁移混乱状态
    if upgradedId and upgradedId > 0 then MigrateChaosWeapon(upgradedId, deviceId) end
end)
RegisterEventHandler("OnDeviceMoved", function(teamId, deviceId, temporaryDeviceId, saveName) -- 装置移动后迁移混乱状态
    MigrateChaosWeapon(temporaryDeviceId, deviceId)
end)
RegisterEventHandler("OnDeviceDestroyed", function(teamId, deviceId, saveName, nodeA, nodeB, t) -- 装置摧毁时清理混乱状态
    RemoveChaosWeapon(deviceId)
end)
RegisterEventHandler("OnDeviceDeleted", function(teamId, deviceId, saveName, nodeA, nodeB, t) -- 装置删除时清理混乱状态
    RemoveChaosWeapon(deviceId)
end)
RegisterEventHandler("OnGroupMemberSelected", function(deviceId) -- 本地选中混乱武器时显示剩余时间
    if deviceId > 0 and data.chaosWeapons[deviceId] and GetDeviceTeamIdActual(deviceId) == GetLocalTeamId() then ChaosSelectedDeviceId = deviceId end
end)
RegisterEventHandler("OnGroupMemberDeselected", function(deviceId) -- 本地取消选中混乱武器时清理提示
    if ChaosSelectedDeviceId == deviceId then
        ChaosSelectedDeviceId = nil
        if ChaosSelectedUIId then DynamicUI_Kill(ChaosSelectedUIId) end
        ChaosSelectedUIId = nil
    end
end)
Log("Blue Archive:RegisterChaosSystem")
