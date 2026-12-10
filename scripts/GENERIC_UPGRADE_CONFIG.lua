-- ===================== 通用升级模板 =====================
-- 用法: 在脚本顶部定义 GENERIC_UPGRADE_CONFIG 表，然后调用入口函数即可。
-- ========================================================

GENERIC_UPGRADE_CONFIG = {
    ["Hina"] = {
        upgrade_save = "Hina2",
        duration = 15,
        max_shots = 3,
        text_color = Colour(150, 100, 255, 255),
        text_fmt = BA_STRINGS.Language[language].scripts.BA_HINA_FIRE_EX,
        effect_path = path .. "/effects/Hina_aura.lua",
        effect_interval = 25
    },
    ["Iroha"] = {
        upgrade_save = "Iroha2",
        duration = 45,
        max_shots = 5,
        text_color = Colour(153, 51, 102, 255),
        text_fmt = BA_STRINGS.Language[language].scripts.BA_IROHA_FIRE_EX,
        effect_path = path .. "/effects/Iroha_aura.lua",
        effect_interval = 25
    },
    ["Serika"] = {
        upgrade_save = "Serika2",
        duration = 30,
        max_shots = 999,
        text_color = Colour(90, 90, 250, 255),
        text_fmt = BA_STRINGS.Language[language].scripts.BA_SERIKA_FIRE_EX,
        effect_path = path .. "/effects/Serika_aura.lua",
        effect_interval = 25
    }
}

local function GetSide(teamId) return teamId % 100 end

data.genericTrackers = data.genericTrackers or {}
local IS_REVERTING = false
local Generic_FailureLogged = {} -- 方向+武器+错误码 -> true，同一失败每局只记一条，避免每次开火刷日志

local function Generic_UpgradeCodeName(code) -- 引擎错误码转符号名；UD 表只在游戏侧存在，取不到就退回数值
    if type(UD) == "table" and UD[code] ~= nil then return tostring(UD[code]) end
    return tostring(code)
end

local function Generic_LogUpgradeFailure(direction, saveName, code) -- 记录升级/降级失败（同一武器同一错误码每局只记一次）
    local key = tostring(direction) .. ":" .. tostring(saveName) .. ":" .. tostring(code)
    if Generic_FailureLogged[key] then return end
    Generic_FailureLogged[key] = true
    Log("BA Generic UpgradeDevice failed (" .. tostring(direction) .. ") " ..
            Generic_UpgradeCodeName(code) .. " for " .. tostring(saveName))
end

function Generic_EnterStage(weaponId, teamId, saveName, attempt)
    local config = GENERIC_UPGRADE_CONFIG[saveName]
    if not config then return false end
    if not weaponId or weaponId <= 0 then return false end
    if not DeviceExists(weaponId) then return false end

    if data.genericTrackers[weaponId] and data.genericTrackers[weaponId].active then
        return false
    end

    OnTrackerWeaponDestroyed(weaponId)

    local side = GetSide(teamId)
    EnableWeaponUpgrade(saveName, config.upgrade_save, side, true)
    local newId = UpgradeDevice(weaponId, config.upgrade_save)
    ScheduleCall(0.5, EnableWeaponUpgrade, saveName, config.upgrade_save, side, false)

    if newId <= 0 then
        local tries = attempt or 0
        if tries < 2 and DeviceExists(weaponId) then
            -- 武器还在射击/后摇状态时 UpgradeDevice 会拒绝，隔 0.6 秒再试，别把整次 EX 丢掉
            ScheduleCall(0.6, Generic_EnterStage, weaponId, teamId, saveName, tries + 1)
        else
            Generic_LogUpgradeFailure("enter", saveName, newId)
        end
        return false
    end

    local currentFrame = data.lastPhysicsFrame or 0
    data.genericTrackers[newId] = {
        active = true,
        teamId = teamId,
        base_save = saveName,
        config = config,
        shotsLeft = config.max_shots,
        expireFrame = currentFrame + config.duration * FrameRate,
        isReverting = false,
        retryCount = 0,
        waitingRevert = false,
        uiId = nil
    }

    -- 只有本地队伍才创建UI显示
    if teamId == GetLocalTeamId() then
        local uiText = string.format(config.text_fmt, config.duration, config.max_shots, config.max_shots)
        data.genericTrackers[newId].uiId = DynamicUI_Show(
            "", "GenericEX_" .. tostring(newId), uiText, 999999, config.text_color
        )
    end

    BALog(string.format("升级成功: %s -> %s", saveName, config.upgrade_save))
    return true
end

function Generic_DoRevert(weaponId)
    local info = data.genericTrackers[weaponId]
    if not info or not info.active or info.isReverting then return end

    info.isReverting = true
    IS_REVERTING = true

    if not DeviceExists(weaponId) then
        if info.uiId then DynamicUI_Kill(info.uiId) end
        data.genericTrackers[weaponId] = nil
        IS_REVERTING = false
        return
    end

    if IsWeapon(weaponId) then EndFireWeapon(weaponId) end

    local teamId = info.teamId
    local side = GetSide(teamId)
    local base_save = info.base_save
    local upgrade_save = info.config.upgrade_save

    EnableWeaponUpgrade(upgrade_save, base_save, side, true)
    local newId = UpgradeDevice(weaponId, base_save)
    ScheduleCall(0.5, EnableWeaponUpgrade, upgrade_save, base_save, side, false)

    if newId <= 0 then
        if newId == -8 and info.retryCount < 3 then
            info.retryCount = info.retryCount + 1
            info.isReverting = false
            IS_REVERTING = false
            ScheduleCall(0.5, Generic_DoRevert, weaponId)
            return
        else
            Generic_LogUpgradeFailure("revert", base_save, newId)
            if info.uiId then DynamicUI_Kill(info.uiId) end
            data.genericTrackers[weaponId] = nil
            IS_REVERTING = false
            return
        end
    end

    SetWeaponReloadTime(newId, 0)
    if info.uiId then DynamicUI_Kill(info.uiId) end
    data.genericTrackers[weaponId] = nil
    IS_REVERTING = false
    BALog("降级完毕")
end

RegisterEventHandler("Update", function(frame)
    data.lastPhysicsFrame = frame

    for weaponId, info in pairs(data.genericTrackers) do
        if info.active and not info.isReverting then
            if frame >= info.expireFrame then
                Generic_DoRevert(weaponId)
                break
            end

            local config = info.config
            if frame % (config.effect_interval or 25) == 0 then
                local pos = GetDevicePosition(weaponId)
                if pos and config.effect_path then
                    SpawnEffect(config.effect_path, pos)
                end
            end

            if frame % BA_UPDATE_RATE == 0 and info.teamId == GetLocalTeamId() then
                local remainSec = math.max(0, (info.expireFrame - frame) / FrameRate)
                local text = string.format(config.text_fmt, remainSec, info.shotsLeft, config.max_shots)

                if info.uiId then
                    local result = DynamicUI_Update(info.uiId, text)
                    if result == -1 then
                        info.uiId = DynamicUI_Show(
                            "", "GenericEX_" .. tostring(weaponId), text, 999999, config.text_color
                        )
                    end
                end
            end
        end
    end
end)

RegisterEventHandler("Load", function(gameStart)
    GENERIC_UPGRADE_CONFIG["Hina"].text_fmt = BA_STRINGS.Language[language].scripts.BA_HINA_FIRE_EX
    GENERIC_UPGRADE_CONFIG["Iroha"].text_fmt = BA_STRINGS.Language[language].scripts.BA_IROHA_FIRE_EX
    GENERIC_UPGRADE_CONFIG["Serika"].text_fmt = BA_STRINGS.Language[language].scripts.BA_SERIKA_FIRE_EX

    data.genericTrackers = {}
    IS_REVERTING = false
    Generic_FailureLogged = {}
end)

RegisterEventHandler("OnRestart", function()
    for _, info in pairs(data.genericTrackers) do
        if info.uiId then DynamicUI_Kill(info.uiId) end
    end
    data.genericTrackers = {}
    IS_REVERTING = false
end)

RegisterEventHandler("OnWeaponFired", function(teamId, saveName, weaponId, projId, from)
    local config = GENERIC_UPGRADE_CONFIG[saveName]
    local info = data.genericTrackers[weaponId]

    -- 首次开火时延迟 0.35 秒再升级，等待武器退出 UD_FIRING 状态（0.1 秒实测常被拒绝，见日志 -8）
    if config and (not info or not info.active) then
        ScheduleCall(0.35, Generic_EnterStage, weaponId, teamId, saveName)
        return
    end

    if info and info.active then
        if info.shotsLeft > 0 then
            info.shotsLeft = info.shotsLeft - 1
            if info.shotsLeft == 0 then
                info.waitingRevert = true
            end
        else
            if projId and NodeExists(projId) then
                DestroyProjectile(projId)
            end
        end
    end
end)

RegisterEventHandler("OnDeviceCreated", function(teamId, deviceId, saveName, nodeA, nodeB, t, upgradedId)
    local config = GENERIC_UPGRADE_CONFIG[saveName]
    if not config then return end
    if IS_REVERTING then return end
    if upgradedId and upgradedId ~= 0 then return end

    -- 阶段一：检查是否已有同名 tracker 处于激活状态
    local hasStage = false
    for wid, info in pairs(data.genericTrackers) do
        if info.active and info.teamId == teamId and info.base_save == saveName then
            hasStage = true
            break
        end
    end

    -- 阶段二：检查同队场上是否已经存在基础武器或升级版武器
    if not hasStage then
        local upgrade_save = config.upgrade_save
        local count = GetDeviceCount(teamId)
        for i = 0, count - 1 do
            local did = GetDeviceId(teamId, i)
            if did and did > 0 and did ~= deviceId and DeviceExists(did) then
                local ds = GetDeviceType(did)
                if ds == saveName or ds == upgrade_save then
                    hasStage = true
                    break
                end
            end
        end
    end

    if hasStage then
        if DeviceExists(deviceId) then DeleteDeviceById(deviceId) end
        return
    end
end)

RegisterEventHandler("OnDeviceMoved", function(teamId, deviceId, temporaryDeviceId, saveName)
    local baseName = split(saveName, "2")[1]
    if GENERIC_UPGRADE_CONFIG[baseName] == nil then return end

    LogW(BA_STRINGS_UTF16.Language[language].scripts.BA_DS_MOVE_WEAPONS)

    if DeviceExists(deviceId) then DeleteDeviceById(deviceId) end
    if temporaryDeviceId and temporaryDeviceId ~= 0 and DeviceExists(temporaryDeviceId) then
        DeleteDeviceById(temporaryDeviceId)
    end
    OnTrackerWeaponDestroyed(deviceId)
    OnTrackerWeaponDestroyed(temporaryDeviceId)
    BALog("检测到移动白名单武器，源+目标双装置已摧毁")
end)

function OnTrackerWeaponDestroyed(deviceId)
    local info = data.genericTrackers[deviceId]
    if info then
        if info.uiId then DynamicUI_Kill(info.uiId) end
        data.genericTrackers[deviceId] = nil
    end
end

RegisterEventHandler("OnDeviceDestroyed", function(teamId, deviceId, saveName, nodeA, nodeB, t)
    OnTrackerWeaponDestroyed(deviceId)
end)

RegisterEventHandler("OnDeviceDeleted", function(teamId, deviceId, saveName, nodeA, nodeB, t)
    OnTrackerWeaponDestroyed(deviceId)
end)

RegisterEventHandler("OnDeviceTeamUpdated", function(oldTeamId, newTeamId, deviceId, saveName)
    local baseName = split(saveName, "2")[1]
    if GENERIC_UPGRADE_CONFIG[baseName] ~= nil then
        ApplyDamageToDevice(deviceId, 1000000)
    end
end)

Log("Blue Archive:RegisterGENERIC_UPGRADE_CONFIG")