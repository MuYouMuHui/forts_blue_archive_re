-- Blue Archive 弱点射弹碰撞系统
WEAK_CONFIG = {BA_Miyu3 = {child_count = 3, child_speed = 10000, child_life = 0.1, angle_spread = 0, effect_path = nil, child_name_prefix = "BA_MIYU_"}} -- 弱点触发射弹配置
local function FindWeakConfig(projectileSaveName) -- 根据实际射弹SaveName查找弱点配置
    return projectileSaveName and WEAK_CONFIG[projectileSaveName] or nil
end
function WeakSpawnSingleProjectile(teamId, spawnPos, baseAngle, offset, projectileSaveName, childSpeed, childLife) -- 延迟生成一个弱点子射弹
    if not spawnPos or not IsFinite(spawnPos) then return end
    local angle = baseAngle + offset -- 当前子射弹发射角度
    local velocity = Vec3(math.cos(angle) * childSpeed, math.sin(angle) * childSpeed, 0) -- 当前子射弹速度向量
    if not IsFinite(velocity) then return end
    dlc2_CreateProjectile(projectileSaveName, "TANK_EXP", teamId, spawnPos, velocity, childLife)
end
local function SpawnWeakProjectiles(weaponId, teamId, hitPos, otherProjectileSaveName, config) -- 在射弹碰撞点按源武器方向生成一组弱点子射弹
    if not DeviceExists(weaponId) or not hitPos or not IsFinite(hitPos) then return end
    local weaponPos = GetDevicePosition(weaponId) -- 触发射弹源武器位置
    if not weaponPos or not IsFinite(weaponPos) then return end
    local baseAngle = math.atan2(hitPos.y - weaponPos.y, hitPos.x - weaponPos.x) -- 源武器指向碰撞点的基础角度
    local count = math.max(1, config.child_count or 1) -- 子射弹数量
    local spread = math.rad(config.angle_spread or 0) -- 子射弹总角度间距基准
    local finalSaveName = (config.child_name_prefix or "BA_CHILD_") .. tostring(otherProjectileSaveName) -- 根据被碰撞射弹构造的子射弹SaveName
    local interval = 0.1 -- 子射弹之间的固定延迟秒数
    for index = 1, count do -- 循环变量用于按确定范围遍历当前数据
        local offset = 0 -- 当前子射弹相对基础角度偏移
        if count > 1 then offset = (index - (count + 1) / 2) * spread * 2 / (count - 1) end
        ScheduleCall(interval * (index - 1), WeakSpawnSingleProjectile, teamId, hitPos, baseAngle, offset, finalSaveName, config.child_speed or 1000, config.child_life or 1)
    end
    if config.effect_path and config.effect_path ~= "" then SpawnEffect(config.effect_path, hitPos) end
end
local function CleanupByWeaponId(weaponId) -- 清理所有引用指定源武器的弱点触发射弹记录
    for projectileId, info in pairs(data.triggerProjectileTracker) do -- 循环变量用于按确定范围遍历当前数据
        if info.weaponId == weaponId then data.triggerProjectileTracker[projectileId] = nil end
    end
end
local function MigrateWeakWeaponReference(oldId, newId) -- 在源武器升级或移动后迁移触发射弹引用ID
    if not oldId or oldId <= 0 or not newId or newId <= 0 or oldId == newId then return end
    for _, info in pairs(data.triggerProjectileTracker) do -- 循环变量用于按确定范围遍历当前数据
        if info.weaponId == oldId then info.weaponId = newId end
    end
end
local function HandleWeakCollision(triggerProjectileId, triggerSaveName, triggerTeamId, otherSaveName, hitPos) -- 处理一次触发射弹与其他射弹的碰撞
    local config = FindWeakConfig(triggerSaveName) -- 当前触发射弹配置
    if not config then return end
    local info = data.triggerProjectileTracker[triggerProjectileId] -- 当前触发射弹追踪记录
    if not info or not DeviceExists(info.weaponId) then return end
    SpawnWeakProjectiles(info.weaponId, info.teamId or triggerTeamId, hitPos, otherSaveName, config)
end
local function Weak_OnWeaponFired(teamId, saveName, weaponId, projectileNodeId, projectileNodeIdFrom) -- 武器生成射弹时按实际射弹SaveName登记弱点触发弹
    if not projectileNodeId or projectileNodeId <= 0 then return end
    if type(BA_GetReplacedProjectileNodeId) == "function" then
        local swapped = BA_GetReplacedProjectileNodeId(projectileNodeId)
        if swapped then projectileNodeId = swapped end
    end
    local projectileSaveName = GetNodeProjectileSaveName(projectileNodeId) -- 本次实际生成射弹SaveName
    if FindWeakConfig(projectileSaveName) then data.triggerProjectileTracker[projectileNodeId] = {weaponId = weaponId, teamId = teamId, projectileSaveName = projectileSaveName} end
end
local function Weak_OnProjectileCollision(teamIdA, nodeIdA, saveNameA, teamIdB, nodeIdB, saveNameB) -- 射弹互撞时识别弱点触发方并生成对应子射弹
    local configA = FindWeakConfig(saveNameA) -- A射弹弱点配置
    local configB = FindWeakConfig(saveNameB) -- B射弹弱点配置
    if not configA and not configB then return end
    local posA = NodeExists(nodeIdA) and NodePosition(nodeIdA) or nil -- A射弹碰撞时位置
    local posB = NodeExists(nodeIdB) and NodePosition(nodeIdB) or nil -- B射弹碰撞时位置
    local hitPos = nil -- 本次碰撞使用的中心位置
    if posA and posB and IsFinite(posA) and IsFinite(posB) then
        hitPos = Vec3((posA.x + posB.x) * 0.5, (posA.y + posB.y) * 0.5, 0)
    elseif posA and IsFinite(posA) then
        hitPos = posA
    elseif posB and IsFinite(posB) then
        hitPos = posB
    end
    if hitPos then
        if configA then HandleWeakCollision(nodeIdA, saveNameA, teamIdA, saveNameB, hitPos) end
        if configB then HandleWeakCollision(nodeIdB, saveNameB, teamIdB, saveNameA, hitPos) end
    end
    data.triggerProjectileTracker[nodeIdA] = nil
    data.triggerProjectileTracker[nodeIdB] = nil
end
local function Weak_ResetSharedState() -- 清空全部弱点触发射弹共享追踪记录
    data.triggerProjectileTracker = {}
end
RegisterEventHandler("Load", function(gameStart) -- 初始化或恢复弱点系统
    if gameStart then Weak_ResetSharedState() end
    data.triggerProjectileTracker = data.triggerProjectileTracker or {}
end)
RegisterEventHandler("OnRestart", function() -- 战斗重开时清空弱点系统
    Weak_ResetSharedState()
end)
RegisterEventHandler("OnWeaponFired", Weak_OnWeaponFired)
RegisterEventHandler("OnProjectileCollision", Weak_OnProjectileCollision)
RegisterEventHandler("OnProjectileDestroyed", function(nodeId, teamId, saveName, structureIdHit, destroyType) -- 射弹销毁时清理弱点触发记录
    data.triggerProjectileTracker[nodeId] = nil
end)
RegisterEventHandler("OnDeviceCreated", function(teamId, deviceId, saveName, nodeA, nodeB, t, upgradedId) -- 源武器升级时迁移弱点追踪引用
    if upgradedId and upgradedId > 0 then MigrateWeakWeaponReference(upgradedId, deviceId) end
end)
RegisterEventHandler("OnDeviceMoved", function(teamId, deviceId, temporaryDeviceId, saveName) -- 源武器移动时迁移弱点追踪引用
    MigrateWeakWeaponReference(temporaryDeviceId, deviceId)
end)
RegisterEventHandler("OnDeviceTeamUpdated", function(oldTeamId, newTeamId, deviceId, saveName) -- 源武器换队时保留已发射弱点弹原始队伍归属并仅保留武器ID引用
    return
end)
RegisterEventHandler("OnDeviceDestroyed", function(teamId, deviceId, saveName, nodeA, nodeB, t) -- 源武器摧毁时清理弱点射弹引用
    CleanupByWeaponId(deviceId)
end)
RegisterEventHandler("OnDeviceDeleted", function(teamId, deviceId, saveName, nodeA, nodeB, t) -- 源武器删除时清理弱点射弹引用
    CleanupByWeaponId(deviceId)
end)
Log("Blue Archive:RegisterWeak")
