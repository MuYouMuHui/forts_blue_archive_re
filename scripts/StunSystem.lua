-- Blue Archive 眩晕系统
local STUN_UI_CONFIG = {SelectedTextStyle = "Normal"} -- 眩晕选中提示配置
local STUN_EFFECT_PATH = path .. "/effects/BA_STUNNED_icon.lua" -- 眩晕状态世界特效路径
local STUN_CONFIGS = {
    {
        ProjectileSaveName = "BA_Suzumi",
        StunRadius = 1200,
        StunDuration = 10,
        Stackable = false
    }, {
        ProjectileSaveName = "BA_Miyako2",
        StunRadius = 1200,
        StunDuration = 10,
        Stackable = false
    }, {
        ProjectileSaveName = "BA_Miyako3",
        StunRadius = 700,
        StunDuration = 3,
        Stackable = true
    }, {
        ProjectileSaveName = "BA_KEI_BA_Miyako2",
        StunRadius = 2000,
        StunDuration = 10,
        Stackable = true
    }, {
        ProjectileSaveName = "BA_KEI_BA_Miyako3",
        StunRadius = 1000,
        StunDuration = 5,
        Stackable = true
    }, {
        ProjectileSaveName = "BA_Saki3",
        StunRadius = 500,
        StunDuration = 0.1,
        Stackable = true
    }, {
        ProjectileSaveName = "BA_Kurumi2",
        StunRadius = 100,
        StunDuration = 1,
        Stackable = true
    }, {
        ProjectileSaveName = "BA_Kurumi3",
        StunRadius = 3000,
        StunDuration = 10,
        Stackable = false
    },{
        ProjectileSaveName = "BA_Maki3R",
        StunRadius = 100,
        StunDuration = 1,
        Stackable = true
    }, {
        ProjectileSaveName = "BA_Maki3G",
        StunRadius = 100,
        StunDuration = 1,
        Stackable = true
    }, {
        ProjectileSaveName = "BA_Maki3B",
        StunRadius = 100,
        StunDuration = 1,
        Stackable = true
    }, {
        ProjectileSaveName = "BA_Maki3Y",
        StunRadius = 100,
        StunDuration = 1,
        Stackable = true
    }, {
        ProjectileSaveName = "BA_Maki3P",
        StunRadius = 100,
        StunDuration = 1,
        Stackable = true
    }
} -- 射弹对应眩晕参数表并保留原脚本首个BA_Maki3P实际生效配置
local StunEffectIds = {} -- 本地实例中的眩晕特效ID表
local StunSelectedUIId = nil -- 本地选中眩晕武器时的提示UI编号
local StunSelectedDeviceId = nil -- 本地当前选中的眩晕武器ID
function SetStunSelectedTextPos(pos) -- 兼容旧接口并记录眩晕提示位置配置
    STUN_UI_CONFIG.SelectedTextPos = pos
end
local function FindStunConfig(projectileSaveName) -- 查找指定射弹对应的眩晕配置
    for index = 1, #STUN_CONFIGS do -- 循环变量用于按确定范围遍历当前数据
        local config = STUN_CONFIGS[index] -- 当前遍历的眩晕配置
        if config.ProjectileSaveName == projectileSaveName then
            return config
        end
    end
    return nil
end
local function RemoveStunEffect(deviceId) -- 删除指定装置的本地眩晕世界特效
    local effectId = StunEffectIds[deviceId] -- 当前装置的本地特效ID
    if effectId then CancelEffect(effectId) end
    StunEffectIds[deviceId] = nil
end
local function EnsureStunEffect(deviceId) -- 为仍处于眩晕状态的装置建立本地世界特效
    if StunEffectIds[deviceId] or not DeviceExists(deviceId) then return end
    local position = GetDevicePosition(deviceId) -- 当前装置世界位置
    if position then
        local effectId = SpawnEffect(STUN_EFFECT_PATH, position) -- 新创建的本地特效ID
        if effectId and effectId > 0 then
            StunEffectIds[deviceId] = effectId
        end
    end
end
local function ClearStunState(deviceId) -- 清理指定装置的共享眩晕状态和本地表现
    if data.stunnedDevices then data.stunnedDevices[deviceId] = nil end
    RemoveStunEffect(deviceId)
    if StunSelectedDeviceId == deviceId then
        StunSelectedDeviceId = nil
        if StunSelectedUIId then DynamicUI_Kill(StunSelectedUIId) end
        StunSelectedUIId = nil
    end
end
local function StunDeviceWithConfig(deviceId, config) -- 按配置对目标武器施加或叠加眩晕时间
    if not DeviceExists(deviceId) then return end
    local currentFrame = data.lastPhysicsFrame or 0 -- 当前同步物理帧
    local durationFrames = math.max(1, math.floor(
                                        (config.StunDuration or 0) * FrameRate +
                                            0.5)) -- 本次眩晕持续帧数
    local currentInfo = data.stunnedDevices[deviceId] -- 当前已有眩晕记录
    local newExpireFrame = currentFrame + durationFrames -- 默认新的结束帧
    if currentInfo then
        if config.Stackable then
            local baseFrame = math.max(currentFrame,
                                       currentInfo.expireFrame or currentFrame) -- 叠加计时的基准帧
            newExpireFrame = baseFrame + durationFrames
        else
            newExpireFrame = math.max(currentInfo.expireFrame or 0,
                                      newExpireFrame)
        end
    end
    data.stunnedDevices[deviceId] = {expireFrame = newExpireFrame}
end
local function ApplyStunAround(hitPos, config) -- 对命中点半径内的COST武器施加眩晕
    if not hitPos or not config then return end
    local radius = config.StunRadius or 0 -- 眩晕作用半径
    local totalDevices = GetTotalDeviceCount() -- 当前世界全部装置数量
    for deviceIndex = 0, totalDevices - 1 do -- 循环变量用于按确定范围遍历当前数据
        local deviceId = GetTotalDeviceId(deviceIndex) -- 当前遍历装置ID
        if deviceId > 0 and DeviceExists(deviceId) then
            local deviceSaveName = GetDeviceType(deviceId) -- 当前遍历装置SaveName
            if costweapons and costweapons[deviceSaveName] ~= nil then
                local devicePos = GetDevicePosition(deviceId) -- 当前遍历装置位置
                if devicePos and distance(hitPos, devicePos) <= radius then
                    StunDeviceWithConfig(deviceId, config)
                end
            end
        end
    end
end
local function HandleStunHit(projectileSaveName, hitPos) -- 根据命中射弹类型触发范围眩晕
    local config = FindStunConfig(projectileSaveName) -- 当前命中射弹对应配置
    if config then ApplyStunAround(hitPos, config) end
end
function BA_IsWeaponStunned(weaponId) -- 查询指定武器在当前同步帧是否仍处于眩晕状态
    local info = data.stunnedDevices and data.stunnedDevices[weaponId] -- 当前武器眩晕记录
    if not info then return false end
    local currentFrame = data.lastPhysicsFrame or 0 -- 当前同步物理帧
    return (info.expireFrame or 0) > currentFrame
end
local function MigrateStunState(oldId, newId) -- 在升级或移动导致设备ID变化时迁移眩晕状态
    if not oldId or oldId <= 0 or not newId or newId <= 0 or oldId == newId then
        return
    end
    if data.stunnedDevices[oldId] then
        data.stunnedDevices[newId] = data.stunnedDevices[oldId]
        data.stunnedDevices[oldId] = nil
    end
    if StunEffectIds[oldId] then
        RemoveStunEffect(oldId)
        EnsureStunEffect(newId)
    end
    if StunSelectedDeviceId == oldId then StunSelectedDeviceId = newId end
end
local function UpdateStunSelectedUI(frame) -- 更新本地选中眩晕武器的剩余时间提示
    if not StunSelectedDeviceId or not BA_IsWeaponStunned(StunSelectedDeviceId) or
        not DeviceExists(StunSelectedDeviceId) then
        if StunSelectedUIId then DynamicUI_Kill(StunSelectedUIId) end
        StunSelectedUIId = nil
        StunSelectedDeviceId = nil
        return
    end
    if GetDeviceTeamIdActual(StunSelectedDeviceId) ~= GetLocalTeamId() then
        return
    end
    local info = data.stunnedDevices[StunSelectedDeviceId] -- 当前选中武器眩晕记录
    local remainSec = math.max(0, (info.expireFrame - frame) / FrameRate) -- 当前剩余眩晕秒数
    local textValue = string.format("眩晕剩余 %d 秒", math.ceil(remainSec)) -- 当前提示文本（2026-12-10：不显示小数）
    if StunSelectedUIId then
        local result = DynamicUI_Update(StunSelectedUIId, textValue) -- UI更新结果
        if result == -1 then
            StunSelectedUIId = DynamicUI_Show("", "StunSelectedText", textValue,
                                              999999, Colour(255, 255, 255, 255))
        end
    else
        StunSelectedUIId = DynamicUI_Show("", "StunSelectedText", textValue,
                                          999999, Colour(255, 255, 255, 255))
    end
end
local function Stun_Update(frame) -- 在同步物理帧中维护眩晕到期与同步特效生成路径
    data.lastPhysicsFrame = frame
    local ids = BA_SortedNumericKeys(data.stunnedDevices) -- 按ID排序的眩晕设备列表
    for index = 1, #ids do -- 循环变量用于按确定范围遍历当前数据
        local deviceId = ids[index] -- 当前眩晕设备ID
        local info = data.stunnedDevices[deviceId] -- 当前眩晕设备记录
        if not info or frame >= (info.expireFrame or 0) or
            not DeviceExists(deviceId) then
            ClearStunState(deviceId)
        else
            EnsureStunEffect(deviceId)
            local effectId = StunEffectIds[deviceId] -- 当前本地特效ID
            local position = GetDevicePosition(deviceId) -- 当前眩晕装置位置
            if effectId and position then
                SetEffectPosition(effectId, position)
            end
        end
    end
    if frame % FrameRate == 0 then UpdateStunSelectedUI(frame) end -- 2026-12-10：1 秒一更
end
local function Stun_ResetSharedState() -- 清空全部共享眩晕状态
    data.stunnedDevices = {}
end
local function Stun_ResetLocalState() -- 清理全部本地眩晕特效与提示UI
    for deviceId, _ in pairs(StunEffectIds) do RemoveStunEffect(deviceId) end
    StunEffectIds = {}
    if StunSelectedUIId then DynamicUI_Kill(StunSelectedUIId) end
    StunSelectedUIId = nil
    StunSelectedDeviceId = nil
end
RegisterEventHandler("Load",
                     function(gameStart) -- 初始化或恢复眩晕系统
    if gameStart then Stun_ResetSharedState() end
    data.stunnedDevices = data.stunnedDevices or {}
    Stun_ResetLocalState()
end)
RegisterEventHandler("OnRestart",
                     function() -- 战斗重开时重置眩晕系统
    Stun_ResetLocalState()
    Stun_ResetSharedState()
end)
RegisterEventHandler("Update", Stun_Update)
RegisterEventHandler("OnDeviceHit",
                     function(teamId, deviceId, saveName, newHealth,
                              projectileNodeId, projectileTeamId, pos,
                              reflectedByEnemy) -- 射弹命中装置时触发眩晕检测
    local projectileSaveName = GetNodeProjectileSaveName(projectileNodeId) -- 实际命中射弹SaveName
    if projectileSaveName and projectileSaveName ~= "" then
        HandleStunHit(projectileSaveName, pos)
    end
end)
RegisterEventHandler("OnLinkHit",
                     function(nodeA, nodeB, objectId, objectTeamId,
                              objectSaveName, damage, pos, reflectedByEnemy) -- 射弹命中结构时触发眩晕检测
    HandleStunHit(objectSaveName, pos)
end)
RegisterEventHandler("OnTerrainHit",
                     function(terrainId, damage, projectileNodeId,
                              projectileSaveName, surfaceType, pos, normal,
                              reflectedByEnemy) -- 射弹命中地形时触发眩晕检测
    HandleStunHit(projectileSaveName, pos)
end)
RegisterEventHandler("OnDeviceCreated",
                     function(teamId, deviceId, saveName, nodeA, nodeB, t,
                              upgradedId) -- 装置升级后迁移旧设备眩晕状态
    if upgradedId and upgradedId > 0 then
        MigrateStunState(upgradedId, deviceId)
    end
end)
RegisterEventHandler("OnDeviceMoved",
                     function(teamId, deviceId, temporaryDeviceId, saveName) -- 装置移动后迁移临时设备眩晕状态
    MigrateStunState(temporaryDeviceId, deviceId)
end)
RegisterEventHandler("OnDeviceDestroyed",
                     function(teamId, deviceId, saveName, nodeA, nodeB, t) -- 装置摧毁时清理眩晕状态
    ClearStunState(deviceId)
end)
RegisterEventHandler("OnDeviceDeleted",
                     function(teamId, deviceId, saveName, nodeA, nodeB, t) -- 装置删除时清理眩晕状态
    ClearStunState(deviceId)
end)
RegisterEventHandler("OnGroupMemberSelected",
                     function(deviceId) -- 本地选中眩晕武器时建立剩余时间提示
    if deviceId > 0 and BA_IsWeaponStunned(deviceId) and
        GetDeviceTeamIdActual(deviceId) == GetLocalTeamId() then
        StunSelectedDeviceId = deviceId
    end
end)
RegisterEventHandler("OnGroupMemberDeselected",
                     function(deviceId) -- 本地取消选中眩晕武器时清理提示
    if StunSelectedDeviceId == deviceId then
        StunSelectedDeviceId = nil
        if StunSelectedUIId then DynamicUI_Kill(StunSelectedUIId) end
        StunSelectedUIId = nil
    end
end)
Log("Blue Archive:RegisterStunSystem")
