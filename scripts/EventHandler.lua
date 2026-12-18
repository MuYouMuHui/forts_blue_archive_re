-- Blue Archive 统一事件注册与分发系统
BA_DEBUG_MODE = BA_DEBUG_MODE or false -- 事件系统调试日志开关
GlobalEventHandlers = GlobalEventHandlers or {} -- 保存全部事件回调列表
local BA_EVENT_NAMES = {"Load","OnRestart","Update","OnUpdate","OnKey","OnControlActivated","OnGroupMemberSelected","OnGroupMemberDeselected","OnDeviceCreated","OnDeviceCompleted","OnDeviceDestroyed","OnDeviceDeleted","OnDeviceTeamUpdated","OnGroundDeviceCreated","OnWeaponFired","OnWeaponFiredEnd","OnLinkHit","OnLinkHitBeam","OnTerrainHit","OnTerrainHitBeam","OnDeviceHit","OnDeviceHitBeam","OnExecuteProjectileAction","OnDeviceMoved","OnProjectileDestroyed","OnProjectileCollision","OnNodeBroken","OnNodeCreated","OnNodeDestroyed","OnLinkCreated","OnLinkDestroyed"} -- 需要转发的Forts事件名称
for _, eventName in ipairs(BA_EVENT_NAMES) do -- 循环变量用于按确定范围遍历当前数据
    GlobalEventHandlers[eventName] = GlobalEventHandlers[eventName] or {}
end
function BALog(message, level) -- 输出受调试开关控制的事件日志
    if not BA_DEBUG_MODE then return end
    local finalLevel = level or "INFO" -- 日志等级文本
    Log("[BA][" .. tostring(finalLevel) .. "] " .. tostring(message))
end
function RegisterEventHandler(eventName, callback) -- 注册指定事件的回调函数并保持注册顺序
    if type(eventName) ~= "string" or type(callback) ~= "function" then return false end
    local handlers = GlobalEventHandlers[eventName] -- 指定事件的处理器列表
    if not handlers then
        handlers = {}
        GlobalEventHandlers[eventName] = handlers
    end
    table.insert(handlers, callback)
    return true
end
local function DispatchEvent(eventName, ...) -- 按注册顺序执行指定事件的全部回调
    local handlers = GlobalEventHandlers[eventName] -- 当前事件处理器列表
    if not handlers then return nil end
    local firstResult = nil -- 保存第一个非空返回值
    for index = 1, #handlers do -- 循环变量用于按确定范围遍历当前数据
        local result = handlers[index](...) -- 当前处理器返回值
        if firstResult == nil and result ~= nil then firstResult = result end
    end
    return firstResult
end
function Load(gameStart) -- 转发Forts脚本加载事件
    return DispatchEvent("Load", gameStart)
end
function OnRestart() -- 转发战斗重新开始事件
    return DispatchEvent("OnRestart")
end
function Update(frame) -- 转发物理帧同步更新事件
    return DispatchEvent("Update", frame)
end
function OnUpdate(timeDelta) -- 转发显示帧本地更新事件
    return DispatchEvent("OnUpdate", timeDelta)
end
function OnKey(key, down) -- 转发本地按键输入事件
    return DispatchEvent("OnKey", key, down)
end
function OnControlActivated(name, code, doubleClick) -- 转发界面控件激活事件
    DispatchEvent("OnControlActivated", name, code, doubleClick)
end
function OnGroupMemberSelected(deviceId) -- 转发本地组选中事件
    DispatchEvent("OnGroupMemberSelected", deviceId)
end
function OnGroupMemberDeselected(deviceId) -- 转发本地组取消选中事件
    DispatchEvent("OnGroupMemberDeselected", deviceId)
end
function OnDeviceCreated(teamId, deviceId, saveName, nodeA, nodeB, t, upgradedId) -- 转发平台装置创建事件
    DispatchEvent("OnDeviceCreated", teamId, deviceId, saveName, nodeA, nodeB, t, upgradedId)
end
function OnDeviceCompleted(teamId, deviceId, saveName) -- 转发装置建造完成事件
    DispatchEvent("OnDeviceCompleted", teamId, deviceId, saveName)
end
function OnDeviceDestroyed(teamId, deviceId, saveName, nodeA, nodeB, t) -- 转发装置被摧毁事件
    DispatchEvent("OnDeviceDestroyed", teamId, deviceId, saveName, nodeA, nodeB, t)
end
function OnDeviceDeleted(teamId, deviceId, saveName, nodeA, nodeB, t) -- 转发装置被回收删除事件
    DispatchEvent("OnDeviceDeleted", teamId, deviceId, saveName, nodeA, nodeB, t)
end
function OnDeviceTeamUpdated(oldTeamId, newTeamId, deviceId, saveName) -- 转发装置队伍变化事件
    DispatchEvent("OnDeviceTeamUpdated", oldTeamId, newTeamId, deviceId, saveName)
end
function OnGroundDeviceCreated(teamId, deviceId, saveName, pos, upgradedId) -- 转发地面装置创建事件
    DispatchEvent("OnGroundDeviceCreated", teamId, deviceId, saveName, pos, upgradedId)
end
function OnDeviceMoved(teamId, temporaryDeviceId, deviceId, saveName) -- 转发装置移动完成事件（引擎实际顺序：临时装置ID在前，保留的持久设备ID在后）
    DispatchEvent("OnDeviceMoved", teamId, deviceId, temporaryDeviceId, saveName)
end
function OnWeaponFired(teamId, saveName, weaponId, projectileNodeId, projectileNodeIdFrom) -- 转发武器生成射弹事件
    DispatchEvent("OnWeaponFired", teamId, saveName, weaponId, projectileNodeId, projectileNodeIdFrom)
end
function OnWeaponFiredEnd(teamId, saveName, weaponId) -- 转发武器结束开火事件
    DispatchEvent("OnWeaponFiredEnd", teamId, saveName, weaponId)
end
function OnLinkHit(nodeIdA, nodeIdB, objectId, objectTeamId, objectSaveName, damage, pos, reflectedByEnemy) -- 转发射弹命中结构事件
    DispatchEvent("OnLinkHit", nodeIdA, nodeIdB, objectId, objectTeamId, objectSaveName, damage, pos, reflectedByEnemy)
end
function OnLinkHitBeam(nodeIdA, nodeIdB, weaponId, weaponTeamId, projectileSaveName, damage, pos, normal) -- 转发光束命中结构事件
    DispatchEvent("OnLinkHitBeam", nodeIdA, nodeIdB, weaponId, weaponTeamId, projectileSaveName, damage, pos, normal)
end
function OnTerrainHit(terrainId, damage, projectileNodeId, projectileSaveName, surfaceType, pos, normal, reflectedByEnemy) -- 转发射弹命中地形事件
    DispatchEvent("OnTerrainHit", terrainId, damage, projectileNodeId, projectileSaveName, surfaceType, pos, normal, reflectedByEnemy)
end
function OnTerrainHitBeam(terrainId, damage, weaponId, projectileSaveName, surfaceType, pos, normal) -- 转发光束命中地形事件
    DispatchEvent("OnTerrainHitBeam", terrainId, damage, weaponId, projectileSaveName, surfaceType, pos, normal)
end
function OnDeviceHit(teamId, deviceId, saveName, newHealth, projectileNodeId, projectileTeamId, pos, reflectedByEnemy) -- 转发射弹命中装置事件
    DispatchEvent("OnDeviceHit", teamId, deviceId, saveName, newHealth, projectileNodeId, projectileTeamId, pos, reflectedByEnemy)
end
function OnDeviceHitBeam(teamId, deviceId, saveName, newHealth, weaponId, projectileSaveName, pos) -- 转发光束命中装置事件
    DispatchEvent("OnDeviceHitBeam", teamId, deviceId, saveName, newHealth, weaponId, projectileSaveName, pos)
end
function OnExecuteProjectileAction(nodeId, saveName, pos, normal, hitType, hitTeamId, hitSaveName) -- 转发射弹动作执行事件
    DispatchEvent("OnExecuteProjectileAction", nodeId, saveName, pos, normal, hitType, hitTeamId, hitSaveName)
end
function OnProjectileDestroyed(nodeId, teamId, saveName, structureIdHit, destroyType) -- 转发射弹销毁事件
    DispatchEvent("OnProjectileDestroyed", nodeId, teamId, saveName, structureIdHit, destroyType)
end
function OnProjectileCollision(teamIdA, nodeIdA, saveNameA, teamIdB, nodeIdB, saveNameB) -- 转发射弹互撞事件
    DispatchEvent("OnProjectileCollision", teamIdA, nodeIdA, saveNameA, teamIdB, nodeIdB, saveNameB)
end
function OnNodeBroken(nodeId, nodeIdNew) -- 转发节点断裂事件
    DispatchEvent("OnNodeBroken", nodeId, nodeIdNew)
end
function OnNodeCreated(nodeId, teamId, pos, foundation, selectable, extrusion) -- 转发结构节点创建事件
    DispatchEvent("OnNodeCreated", nodeId, teamId, pos, foundation, selectable, extrusion)
end
function OnNodeDestroyed(nodeId, selectable) -- 转发结构节点销毁事件
    DispatchEvent("OnNodeDestroyed", nodeId, selectable)
end
function OnLinkCreated(teamId, saveName, nodeA, nodeB, pos1, pos2, extrusion) -- 转发结构连接创建事件
    DispatchEvent("OnLinkCreated", teamId, saveName, nodeA, nodeB, pos1, pos2, extrusion)
end
function OnLinkDestroyed(teamId, saveName, nodeA, nodeB, breakType) -- 转发结构连接销毁事件
    DispatchEvent("OnLinkDestroyed", teamId, saveName, nodeA, nodeB, breakType)
end
Log("Blue Archive:RegisterEventHandler")
