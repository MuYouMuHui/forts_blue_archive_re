-- StatBoost.lua - 通用强化系统（配置表驱动）
-- 支持：光环范围标记、全队装弹加速、子弹标记强化、特效、UI、自动停用等
-- 混合强化：多个强化角色的效果可以同时叠加作用于同一武器/队伍
-- 范围提示：每个强化角色使用独立 DynamicUI 消息，自动排列

-- ===================== 通用配置表 =====================
STATBOOST_CONFIG = {
    ["Kei"] = {
        aura_radius = 1250,
        trigger_radius = 1250,
        active_duration = 15,
        effect_path = path .. "/effects/Kei_aura.lua",
        effect_interval = 25,
        mark_projectiles = true,
        child_prefix = "BA_KEI_",
        child_speed = 4000,
        child_life = 0.75,
        text_color = Colour(230, 51, 230, 255),
        filter_list = {
            ["Kei"] = true,
            ["Hinata"] = true,
            ["Yuuka"] = true,
            ["Nagisa"] = true,
            ["Karin"] = true,
            ["Saki"] = true,
            ["Miyu"] = true,
            ["Nozomi"] = true,
            ["Hikari"] = true,
            ["AzusaS"] = true,
            ["BA_Ui"] = true,
            ["Atsuko"] = true,
        },
        message_fmt = "",
        message_args = {},
        message_color = Colour(230, 51, 230, 255)
    },
    ["Hikari"] = {
        aura_radius = 750,
        trigger_radius = 750,
        active_duration = 20,
        effect_path = path .. "/effects/Hikari_aura.lua",
        effect_interval = 25,
        mark_projectiles = true,
        child_prefix = "BA_HIKARI_",
        child_speed = 4000,
        child_life = 0.75,
        reload_boost = true,
        boost_amount = 0.04,
        filter_list = {
            -- AliceM / AliceA / MidoriM：超高溅射射弹，禁止本拐标记（只保留凯伊的复制）
            ["AliceM"] = true,
            ["AliceA"] = true,
            ["MidoriM"] = true,
            ["Kei"] = true,
            ["Hinata"] = true,
            ["Yuuka"] = true,
            ["Nagisa"] = true,
            ["Karin"] = true,
            ["Saki"] = true,
            ["Miyu"] = true,
            ["Nozomi"] = true,
            ["Hikari"] = true,
            ["AzusaS"] = true,
            ["BA_Ui"] = true,
            ["Atsuko"] = true,
        },
        text_color = Colour(100, 255, 100, 255),
        message_fmt = "",
        message_args = {},
        message_color = Colour(100, 255, 100, 255)
    },
    ["AzusaS"] = {
        aura_radius = 1000,
        trigger_radius = 1000,
        active_duration = 15,
        effect_path = path .. "/effects/AzusaS_aura.lua",
        effect_interval = 25,
        mark_projectiles = true,
        child_prefix = "BA_AzusaS_",
        child_speed = 4000,
        child_life = 0.75,
        text_color = Colour(230, 230, 230, 255),
        filter_list = {
            -- AliceM / AliceA / MidoriM：超高溅射射弹，禁止本拐标记（只保留凯伊的复制）
            ["AliceM"] = true,
            ["AliceA"] = true,
            ["MidoriM"] = true,
            ["Kei"] = true,
            ["Hinata"] = true,
            ["Yuuka"] = true,
            ["Nagisa"] = true,
            ["Karin"] = true,
            ["Saki"] = true,
            ["Miyu"] = true,
            ["Nozomi"] = true,
            ["Hikari"] = true,
            ["AzusaS"] = true,
            ["BA_Ui"] = true,
            ["Atsuko"] = true,
        },
        message_fmt = "",
        message_args = {},
        message_color = Colour(230, 230, 230, 255)
    }
}

-- ===================== 射弹增强过滤表 =====================
-- 在此表中将射弹 SaveName 设为 true，该射弹不会被任何强化源标记，即无法被增强。
-- 同时该射弹生成时也不会继承父射弹的强化标记。
-- 示例：["BA_SomeProjectile"] = true,
STATBOOST_BLOCKED_PROJECTILES = {
    ["BA_Ibuki2"] = true,
    ["BA_Ibuki3"] = true,
}

-- ===================== 射弹级强化源排除表 =====================
-- 按「射弹 SaveName -> { 强化源 SaveName = true }」禁止某个源标记某个射弹。
-- 超高溅射射弹（AliceM / AliceA / MidoriM）只允许凯伊，光与梓（泳装）不得标记。
-- 注意：filter_list 是按「开火武器名」过滤，载体/Age 派生出来的子弹在事件里拿到的 saveName
-- 不一定等于武器名，会漏网；所以这类射弹必须再按射弹名拦一道。
STATBOOST_SOURCE_EXCLUDE = {
    ["BA_AliceM"] = {Hikari = true, AzusaS = true},
    ["BA_AliceA_Shot"] = {Hikari = true, AzusaS = true},
    ["BA_MidoriM_s"] = {Hikari = true, AzusaS = true},
}

-- ===================== 子射弹数量覆盖表（超高溅射武器专用）=====================
-- 默认每个强化源每次命中生成 child_per_trigger（=3）发子射弹；
-- 超高溅射射弹复制 3 发模组板子拦不住，这里按「射弹 SaveName -> { 强化源 SaveName -> 每触发发数 }」压低。
-- AliceM / AliceA / MidoriM 只允许凯伊生效且每次只复制 1 发（其他源已在 filter_list 里禁掉）。
-- 爱丽丝（BA_Alice）三个源都能标记，但光与梓（泳装）每次只复制 1 发，凯伊仍按默认 3 发。
STATBOOST_CHILD_COUNT_OVERRIDE = {
    ["BA_AliceM"] = {
        Kei = 1
    },
    ["BA_AliceA_Shot"] = {
        Kei = 1
    },
    ["BA_MidoriM_s"] = {
        Kei = 1
    },
    ["BA_Alice"] = {
        Hikari = 1,
        AzusaS = 1
    },
}
local function BA_ChildOverrideCount(projSave, sourceName) -- 返回覆盖发数；nil = 用默认值
    local entry = STATBOOST_CHILD_COUNT_OVERRIDE[projSave]
    if not entry then return nil end
    return entry[sourceName]
end

-- ===================== 层数与触发次数限制配置表 =====================
-- child_per_trigger 每个强化源每次命中固定生成 3 个子射弹，
-- 同一射弹被 N 个强化源标记，命中时累计生成 3*N 个（N=1→3，N=2→6，N=3→9）
STATBOOST_LIMIT_CONFIG = {
    ["Kei"] = {
        max_stacks = 15, -- 最大强化层数
        stack_per_hit = 1, -- 每次触发增加的强化层数
        max_triggers = 30, -- 本次激活期间最大触发次数
        trigger_interval_frames = 1, -- 两次触发之间最少物理帧间隔
        child_per_trigger = 3, -- 每个强化源每次命中固定生成的子射弹数量
        child_per_stack = 0, -- 每层强化额外增加的子射弹数量
        max_child_per_trigger = 20, -- 单次触发子射弹数量上限
        reset_on_activate = false, -- 再次成功开火激活时是否重置层数与触发次数
        stop_on_max_stacks = false, -- 达到最大层数后是否停止触发（false = 不限次数）
        stop_on_max_triggers = false, -- 达到最大触发次数后是否停止触发（false = 不限次数）
        remove_on_max_triggers = false -- 达到最大触发次数后是否直接停用强化
    },
    ["Hikari"] = {
        max_stacks = 15, -- 最大强化层数
        stack_per_hit = 1, -- 每次触发增加的强化层数
        max_triggers = 30, -- 本次激活期间最大触发次数
        trigger_interval_frames = 1, -- 两次触发之间最少物理帧间隔
        child_per_trigger = 3, -- 每个强化源每次命中固定生成的子射弹数量
        child_per_stack = 0, -- 每层强化额外增加的子射弹数量
        max_child_per_trigger = 20, -- 单次触发子射弹数量上限
        reset_on_activate = false, -- 再次成功开火激活时是否重置层数与触发次数
        stop_on_max_stacks = false, -- 达到最大层数后是否停止触发（false = 不限次数）
        stop_on_max_triggers = false, -- 达到最大触发次数后是否停止触发（false = 不限次数）
        remove_on_max_triggers = false -- 达到最大触发次数后是否直接停用强化
    },
    ["AzusaS"] = {
        max_stacks = 15, -- 最大强化层数
        stack_per_hit = 1, -- 每次触发增加的强化层数
        max_triggers = 30, -- 本次激活期间最大触发次数
        trigger_interval_frames = 1, -- 两次触发之间最少物理帧间隔
        child_per_trigger = 3, -- 每个强化源每次命中固定生成的子射弹数量
        child_per_stack = 0, -- 每层强化额外增加的子射弹数量
        max_child_per_trigger = 20, -- 单次触发子射弹数量上限
        reset_on_activate = false, -- 再次成功开火激活时是否重置层数与触发次数
        stop_on_max_stacks = false, -- 达到最大层数后是否停止触发（false = 不限次数）
        stop_on_max_triggers = false, -- 达到最大触发次数后是否停止触发（false = 不限次数）
        remove_on_max_triggers = false -- 达到最大触发次数后是否直接停用强化
    }
}
function GetStatBoostLimitConfig(saveName) -- 根据强化角色SaveName获取层数与触发次数限制配置
    return STATBOOST_LIMIT_CONFIG[saveName]
end

STATBOOST_WHITELIST = {}
for saveName, _ in pairs(STATBOOST_CONFIG) do
    STATBOOST_WHITELIST[saveName] = true
end

-- ===================== 内部状态 =====================
data.statBoostTrackers = data.statBoostTrackers or {}
data.statBoostMarkedMap = data.statBoostMarkedMap or {}
data.statBoostActiveProjectiles = data.statBoostActiveProjectiles or {}
data.statBoostMsgUI = data.statBoostMsgUI or {}
data.statBoostAuraUI = data.statBoostAuraUI or {}
data.statBoostRuntime = data.statBoostRuntime or {}

-- ===================== 通用函数 =====================
function GetStatBoostConfig(saveName) return STATBOOST_CONFIG[saveName] end

function GetTrackerConfig(deviceId)
    local tracker = data.statBoostTrackers[deviceId]
    if tracker and tracker.config then return tracker.config end
    return nil
end

function FireChildProjectile(weaponId, teamId, targetPos, originalSaveName, config)
    if not DeviceExists(weaponId) or not targetPos then return end
    local wpos = GetDevicePosition(weaponId)
    if not wpos then return end
    local dx, dy = targetPos.x - wpos.x, targetPos.y - wpos.y
    local dist = math.sqrt(dx * dx + dy * dy)
    local speed = config.child_speed or 1000
    local velX, velY = 0, -speed
    if dist > 0.001 then
        velX, velY = (dx / dist) * speed, (dy / dist) * speed
    else
        local angle = GetDeviceAngle(weaponId)
        local rad = math.rad(angle)
        velX, velY = math.cos(rad) * speed, math.sin(rad) * speed
    end
    local childName = (config.child_prefix or "BA_CHILD_") .. originalSaveName
    dlc2_CreateProjectile(childName, "TANK_EXP", teamId,
                          Vec3(targetPos.x, targetPos.y, 0),
                          Vec3(velX, velY, 0), config.child_life or 1)
end

function StatBoost_MarkProjectileFromWeapon(projId, weaponId, teamId) -- 让脚本生成的射弹按开火武器位置补上强化标记
    if not projId or projId <= 0 or not weaponId or not teamId then return end
    if not DeviceExists(weaponId) then return end
    local firePos = GetDevicePosition(weaponId)
    if not firePos then return end
    local saveName = GetDeviceType(weaponId)
    for ownerId, tracker in pairs(data.statBoostTrackers) do
        if tracker.active and tracker.config.mark_projectiles then
            local filterList = tracker.config.filter_list
            if not filterList or not filterList[saveName] then
                local auraRadius = tracker.config.aura_radius
                if auraRadius then
                    local ownerPos = GetDevicePosition(ownerId)
                    if ownerPos then
                        local dx = firePos.x - ownerPos.x
                        local dy = firePos.y - ownerPos.y
                        if math.sqrt(dx * dx + dy * dy) <= auraRadius then
                            MarkProjectile(projId, ownerId, teamId, saveName)
                        end
                    end
                elseif tracker.teamId == teamId then
                    MarkProjectile(projId, ownerId, teamId, saveName)
                end
            end
        end
    end
end
function MarkProjectile(projId, ownerDeviceId, teamId, shooterSaveName)
    local projSave = GetNodeProjectileSaveName(projId) -- 当前射弹SaveName
    if projSave and STATBOOST_BLOCKED_PROJECTILES[projSave] then return end
    local tracker = data.statBoostTrackers[ownerDeviceId] -- 标记来源（强化武器）
    local sourceName = tracker and tracker.saveName
    if sourceName == "AzusaS" and BA_RandomEventSmallResult("azusa") == "betrayed" then
        local shooter = shooterSaveName or (DeviceExists(ownerDeviceId) and GetDeviceType(ownerDeviceId)) or ""
        if not BA_RandomEventIsAriusStudent(shooter) then return end -- 梓泳装叛变后只强化阿里乌斯学生（AzusaA/Atsuko/Hiyori 等），非阿里乌斯不生成子射弹
    end
    if projSave and sourceName and STATBOOST_SOURCE_EXCLUDE[projSave] and
        STATBOOST_SOURCE_EXCLUDE[projSave][sourceName] then
        return
    end
    if not data.statBoostMarkedMap[projId] then
        data.statBoostMarkedMap[projId] = {}
    end
    local marks = data.statBoostMarkedMap[projId] -- 当前射弹已有的强化标记
    for _, info in ipairs(marks) do -- 同一强化源只标记一次，否则额度消耗与子射弹数量都会翻倍
        if info.weaponId == ownerDeviceId then return end
    end
    table.insert(data.statBoostMarkedMap[projId],
                 {weaponId = ownerDeviceId, teamId = teamId, shooterSave = shooterSaveName})
end

-- 命中处理：先清父射弹标记再生成子射弹，避免子射弹通过 OnWeaponFired 的 fromId 继承标记
-- 每次命中每个强化源固定生成 child_per_trigger（=3）个子射弹，
-- 单个射弹被 N 个强化源标记时总生成数量为 3*N（N=1→3，N=2→6，N=3→9）。
function OnMarkedHit(pos, teamId, projId, projSave)
    local marks = data.statBoostMarkedMap[projId]
    if not marks then return end
    data.statBoostMarkedMap[projId] = nil
    local frame = data.lastPhysicsFrame or 0 -- 当前同步物理帧
    for _, info in ipairs(marks) do
        local tracker = data.statBoostTrackers[info.weaponId] -- 当前强化武器追踪器
        if tracker and tracker.active then
            local config = tracker.config -- 当前强化配置
            local limit = tracker.limit -- 当前层数与触发限制配置
            local runtime = data.statBoostRuntime[info.weaponId] -- 当前强化运行时状态
            if config and config.mark_projectiles then
                if limit and runtime then
                    if limit.stop_on_max_triggers and runtime.triggers >= limit.max_triggers then
                        -- 达到最大触发次数，跳过
                    elseif limit.stop_on_max_stacks and runtime.stacks >= limit.max_stacks then
                        -- 达到最大层数，跳过
                    elseif frame - runtime.lastTriggerFrame < limit.trigger_interval_frames then
                        -- 触发间隔不足，跳过
                    else
                        runtime.triggers = runtime.triggers + 1
                        runtime.lastTriggerFrame = frame
                        if runtime.stacks < limit.max_stacks then
                            runtime.stacks = math.min(limit.max_stacks, runtime.stacks + limit.stack_per_hit)
                        end
                        local childCount = limit.child_per_trigger + runtime.stacks * limit.child_per_stack
                        if childCount > limit.max_child_per_trigger then childCount = limit.max_child_per_trigger end
                        local overrideCount = BA_ChildOverrideCount(projSave, tracker.saveName) -- 超高溅射射弹单独压低发数
                        if overrideCount ~= nil then childCount = overrideCount end
                        for i = 1, childCount do
                            FireChildProjectile(info.weaponId, teamId, pos, projSave, config)
                        end
                    end
                else
                    FireChildProjectile(info.weaponId, teamId, pos, projSave, config)
                end
            end
        end
    end
end

-- ===================== 消息显示系统（DynamicUI） =====================
function StatBoost_InitMessageConfig()
    local lang = language or "Chinese"
    if lang ~= "Chinese" then lang = "English" end
    local scripts = BA_STRINGS.Language[lang].scripts

    STATBOOST_CONFIG["Kei"].message_fmt = scripts.BA_KEI_EX
    STATBOOST_CONFIG["Kei"].message_args = {
        STATBOOST_CONFIG["Kei"].trigger_radius
    }
    STATBOOST_CONFIG["Hikari"].message_fmt = scripts.BA_HIKARI_EX
    STATBOOST_CONFIG["Hikari"].message_args = {
        STATBOOST_CONFIG["Hikari"].trigger_radius
    }
    STATBOOST_CONFIG["AzusaS"].message_fmt = scripts.BA_AZUSA_EX
    STATBOOST_CONFIG["AzusaS"].message_args = {
        STATBOOST_CONFIG["AzusaS"].trigger_radius
    }
end

function ShowStatBoostMessage(weaponId, teamId, config)
    if teamId ~= GetLocalTeamId() then return end
    local uiId = data.statBoostMsgUI[weaponId]
    if not uiId then
        local text = string.format(config.message_fmt or "强化中",
                                   config.active_duration or 30,
                                   unpack(config.message_args or {}))
        uiId = DynamicUI_Show("", "StatBoostMsg_" .. weaponId, text, 999999,
                              config.message_color or config.text_color or
                                  Colour(255, 255, 255, 255))
        data.statBoostMsgUI[weaponId] = uiId
    end
end

function UpdateStatBoostMessage(weaponId, tracker, frame)
    if tracker.teamId ~= GetLocalTeamId() then return end
    local config = tracker.config
    local remainSec = math.max(0, (tracker.expireFrame - frame) / FrameRate)
    local fmt = config.message_fmt
    if fmt == nil or fmt == "" then fmt = "强化中 剩余 %d 秒" end -- 2026-12-10：不显示小数
    local args = {math.ceil(remainSec)}
    if config.message_args then
        for _, v in ipairs(config.message_args) do table.insert(args, v) end
    end
    local text = string.format(fmt, unpack(args))
    local uiId = data.statBoostMsgUI[weaponId]
    if uiId then
        local result = DynamicUI_Update(uiId, text)
        if result == -1 then
            uiId = DynamicUI_Show("", "StatBoostMsg_" .. weaponId, text, 999999,
                                  config.message_color or config.text_color or
                                      Colour(255, 255, 255, 255))
            data.statBoostMsgUI[weaponId] = uiId
        end
    end
end

function HideStatBoostMessage(weaponId)
    local uiId = data.statBoostMsgUI[weaponId]
    if uiId then
        DynamicUI_Kill(uiId)
        data.statBoostMsgUI[weaponId] = nil
    end
end

function DeleteStatBoostMessage(weaponId) HideStatBoostMessage(weaponId) end

-- ===================== 激活/停用强化 =====================
function ActivateStatBoost(weaponId, teamId, saveName, projectileNodeId, currentFrame)
    local config = GetStatBoostConfig(saveName)
    if not config then return end

    local tracker = data.statBoostTrackers[weaponId]
    if not tracker then
        tracker = {
            active = false,
            teamId = teamId,
            expireFrame = 0,
            effectTimer = 0,
            config = config,
            saveName = saveName,
            limit = GetStatBoostLimitConfig(saveName)
        }
        data.statBoostTrackers[weaponId] = tracker
    else
        tracker.saveName = saveName
        tracker.limit = GetStatBoostLimitConfig(saveName)
    end

    local limit = tracker.limit
    if limit then
        if not data.statBoostRuntime[weaponId] or limit.reset_on_activate then
            data.statBoostRuntime[weaponId] = {stacks = 0, triggers = 0, lastTriggerFrame = -100000}
        end
    end

    tracker.active = true
    tracker.teamId = teamId
    tracker.config = config
    tracker.expireFrame = currentFrame + (config.active_duration or 30) * FrameRate
    tracker.effectTimer = 0

    if config.mark_projectiles then
        data.statBoostActiveProjectiles[weaponId] = {projectileNodeId}
    end
    BALog("StatBoost activated for " .. saveName .. " weapon " .. weaponId)
end

function DeactivateStatBoost(weaponId)
    local tracker = data.statBoostTrackers[weaponId]
    if not tracker then return end
    tracker.active = false
    DeleteStatBoostMessage(weaponId)
    for pid, marks in pairs(data.statBoostMarkedMap) do
        if type(marks) == "table" then
            for i, info in ipairs(marks) do
                if info.weaponId == weaponId then
                    table.remove(marks, i)
                    if #marks == 0 then
                        data.statBoostMarkedMap[pid] = nil
                    end
                    break
                end
            end
        end
    end
    data.statBoostTrackers[weaponId] = nil
    data.statBoostActiveProjectiles[weaponId] = nil
    data.statBoostRuntime[weaponId] = nil -- 每次激活一份预算：停用时清零层数/触发次数，否则累计到 15 层后永久失效
    BALog("StatBoost deactivated for weapon " .. weaponId)
end

-- 迁移函数（升级/移动）
function StatBoost_Migrate(oldId, newId)
    if not oldId or oldId <= 0 or not newId or newId <= 0 then return end
    if oldId == newId then return end

    if data.statBoostTrackers[oldId] then
        data.statBoostTrackers[newId] = data.statBoostTrackers[oldId]
        data.statBoostTrackers[oldId] = nil
    end
    if data.statBoostActiveProjectiles[oldId] then
        data.statBoostActiveProjectiles[newId] =
            data.statBoostActiveProjectiles[oldId]
        data.statBoostActiveProjectiles[oldId] = nil
    end
    for pid, marks in pairs(data.statBoostMarkedMap) do
        if type(marks) == "table" then
            for i, info in ipairs(marks) do
                if info.weaponId == oldId then
                    info.weaponId = newId
                end
            end
        end
    end
    if data.statBoostMsgUI[oldId] then
        data.statBoostMsgUI[newId] = data.statBoostMsgUI[oldId]
        data.statBoostMsgUI[oldId] = nil
    end
    if data.statBoostRuntime[oldId] then
        data.statBoostRuntime[newId] = data.statBoostRuntime[oldId]
        data.statBoostRuntime[oldId] = nil
    end
end

function StatBoost_Cleanup(deviceId)
    DeactivateStatBoost(deviceId)
    for pid, marks in pairs(data.statBoostMarkedMap) do
        if type(marks) == "table" then
            for i, info in ipairs(marks) do
                if info.weaponId == deviceId then
                    table.remove(marks, i)
                    if #marks == 0 then
                        data.statBoostMarkedMap[pid] = nil
                    end
                    break
                end
            end
        end
    end
    data.statBoostActiveProjectiles[deviceId] = nil
    data.statBoostRuntime[deviceId] = nil
end

-- ===================== 事件注册 =====================
RegisterEventHandler("Load", function(gameStart)
    StatBoost_InitMessageConfig()
    data.statBoostTrackers = data.statBoostTrackers or {}
    data.statBoostMarkedMap = data.statBoostMarkedMap or {}
    data.statBoostActiveProjectiles = data.statBoostActiveProjectiles or {}
    data.statBoostMsgUI = data.statBoostMsgUI or {}
    data.statBoostAuraUI = data.statBoostAuraUI or {}
    data.statBoostRuntime = data.statBoostRuntime or {}
    data.lastPhysicsFrame = data.lastPhysicsFrame or 0
end)

RegisterEventHandler("OnRestart", function()
    for weaponId in pairs(data.statBoostTrackers) do
        DeleteStatBoostMessage(weaponId)
    end
    for _, uiId in pairs(data.statBoostAuraUI) do
        if uiId then DynamicUI_Kill(uiId) end
    end
    data.statBoostTrackers = {}
    data.statBoostMarkedMap = {}
    data.statBoostActiveProjectiles = {}
    data.statBoostMsgUI = {}
    data.statBoostAuraUI = {}
    data.statBoostRuntime = {}
end)

-- ===================== Update 循环（状态驱动的范围提示 + 装弹加速） =====================
RegisterEventHandler("Update", function(frame)
    data.lastPhysicsFrame = frame

    -- 装弹加速：每帧每个队伍只聚合+应用一次（旧写法放在 tracker 循环里，
    -- 同队有多个「晴」时会把同一份 boost 叠加多次）
    local reloadBoostApplied = {}

    -- 遍历所有追踪器，处理超时、特效、装弹加速
    for weaponId, tracker in pairs(data.statBoostTrackers) do
        if tracker.active then
            local config = tracker.config
            if not DeviceExists(weaponId) then
                DeactivateStatBoost(weaponId)
            elseif frame >= tracker.expireFrame then
                DeactivateStatBoost(weaponId)
            else
                if config.effect_path and frame % (config.effect_interval or 25) == 0 then
                    local wpos = GetDevicePosition(weaponId)
                    if wpos then
                        SpawnEffect(config.effect_path, wpos)
                    end
                end
                if config.mark_projectiles then
                    local projList = data.statBoostActiveProjectiles[weaponId]
                    if type(projList) == "table" and #projList > 0 then
                        local allDead = true
                        for _, pid in ipairs(projList) do
                            if NodeExists(pid) then
                                allDead = false
                                break
                            end
                        end
                        if allDead then
                            DeactivateStatBoost(weaponId)
                        end
                    end
                end
                if config.reload_boost then
                    local teamId = tracker.teamId
                    if not reloadBoostApplied[teamId] then
                        reloadBoostApplied[teamId] = true
                        local maxBoost = 0
                        for _, t in pairs(data.statBoostTrackers) do
                            if t.active and t.config.reload_boost and t.teamId == teamId then
                                maxBoost = math.max(maxBoost, t.config.boost_amount or 0)
                            end
                        end
                        if maxBoost > 0 then
                            local weaponCount = GetWeaponCount(teamId)
                            for i = 0, weaponCount - 1 do
                                local wid = GetWeaponId(teamId, i)
                                if wid and DeviceExists(wid) and IsWeapon(wid) then
                                    local curReload = GetWeaponReloadTime(wid)
                                    local period = GetWeaponReloadPeriodById(wid)
                                    if curReload < period then
                                        local newTime = curReload + maxBoost
                                        if newTime > period then
                                            newTime = period
                                        end
                                        SetWeaponReloadTime(wid, newTime)
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    -- 选中武器弹幕更新与范围提示
    local selectedId = GetLocalSelectedDeviceId()
    local selectedIsLocal = false
    local selectedPos = nil
    local selectedSaveName = nil
    if selectedId ~= 0 and DeviceExists(selectedId) then
        local selectedTeam = GetDeviceTeamIdActual(selectedId)
        selectedIsLocal = (selectedTeam == GetLocalTeamId())
        if selectedIsLocal then
            selectedPos = GetDevicePosition(selectedId)
            selectedSaveName = GetDeviceType(selectedId)
        end
    end

    if selectedId ~= 0 and selectedIsLocal then
        local tracker = data.statBoostTrackers[selectedId]
        if tracker and tracker.active then
            ShowStatBoostMessage(selectedId, tracker.teamId, tracker.config)
            if frame % FrameRate == 0 then -- 2026-12-10：1 秒一更
                UpdateStatBoostMessage(selectedId, tracker, frame)
            end
        else
            HideStatBoostMessage(selectedId)
        end
    else
        if data.statBoostMsgUI then
            for weaponId, uiId in pairs(data.statBoostMsgUI) do
                if uiId then HideStatBoostMessage(weaponId) end
            end
        end
    end

    local activeAuraConfigs = {}
    if selectedIsLocal and selectedPos and selectedSaveName then
        for cfgName, config in pairs(STATBOOST_CONFIG) do
            local filterList = config.filter_list
            if not filterList or not filterList[selectedSaveName] then
                local radius = config.aura_radius or config.trigger_radius
                if radius then
                    local found = false
                    for ownerId, tracker in pairs(data.statBoostTrackers) do
                        if tracker.active and tracker.config == config then
                            local ownerPos = GetDevicePosition(ownerId)
                            if ownerPos and selectedPos then
                                local dist = distance(ownerPos, selectedPos)
                                if dist <= radius then
                                    found = true
                                    break
                                end
                            end
                        end
                    end
                    if found then
                        table.insert(activeAuraConfigs, cfgName)
                    end
                end
            end
        end
    end

    for cfgName, uiId in pairs(data.statBoostAuraUI) do
        if uiId then
            local shouldShow = false
            for _, name in ipairs(activeAuraConfigs) do
                if name == cfgName then
                    shouldShow = true
                    break
                end
            end
            if not shouldShow then
                DynamicUI_Kill(uiId)
                data.statBoostAuraUI[cfgName] = nil
            end
        end
    end
    for _, cfgName in ipairs(activeAuraConfigs) do
        if not data.statBoostAuraUI[cfgName] then
            local lang = language or "Chinese"
            if lang ~= "Chinese" then lang = "English" end
            local scripts = BA_STRINGS.Language[lang].scripts
            local config = STATBOOST_CONFIG[cfgName]
            local text = ""
            if cfgName == "Kei" then
                text = scripts.BA_KEI_EX_IN_AURA_RANGE
            elseif cfgName == "Hikari" then
                text = scripts.BA_HIKARI_EX_IN_AURA_RANGE
            elseif cfgName == "AzusaS" then
                text = scripts.BA_AZUSA_EX_IN_AURA_RANGE
            end
            if text and text ~= "" then
                local uiId = DynamicUI_Show("", "StatBoostAura_" .. cfgName,
                                            text, 999999, config.text_color or
                                                Colour(255, 255, 255, 255))
                data.statBoostAuraUI[cfgName] = uiId
            end
        end
    end
end)

-- ===================== 开火与命中事件 =====================
RegisterEventHandler("OnWeaponFired",
                     function(teamId, saveName, weaponId, projId, fromId)
    if type(BA_GetReplacedProjectileNodeId) == "function" and projId then
        local swappedProjId = BA_GetReplacedProjectileNodeId(projId)
        if swappedProjId then projId = swappedProjId end
    end
    for ownerId, tracker in pairs(data.statBoostTrackers) do
        if tracker.active and tracker.config.mark_projectiles then
            local filterList = tracker.config.filter_list
            if not filterList or not filterList[saveName] then
                local auraRadius = tracker.config.aura_radius
                if auraRadius then
                    local ownerPos = GetDevicePosition(ownerId)
                    local firePos = GetDevicePosition(weaponId)
                    if ownerPos and firePos then
                        local dx = firePos.x - ownerPos.x
                        local dy = firePos.y - ownerPos.y
                        if math.sqrt(dx * dx + dy * dy) <= auraRadius then
                            MarkProjectile(projId, ownerId, teamId, saveName)
                        end
                    end
                else
                    if tracker.teamId == teamId then
                        MarkProjectile(projId, ownerId, teamId, saveName)
                    end
                end
            end
        end
    end
    if fromId ~= 0 then
        if data.statBoostMarkedMap[fromId] then
            for _, info in ipairs(data.statBoostMarkedMap[fromId]) do
                MarkProjectile(projId, info.weaponId, info.teamId, info.shooterSave)
            end
        end
    end
end)

function HandleAllHits_StatBoost(pos, projId, targetTeam, targetSave)
    if data.statBoostMarkedMap[projId] then
        OnMarkedHit(pos, targetTeam, projId, GetNodeProjectileSaveName(projId))
    end
end

RegisterEventHandler("OnDeviceHit",
                     function(teamId, deviceId, saveName, newHealth, projId,
                              projTeam, pos, reflect)
    HandleAllHits_StatBoost(pos, projId, teamId, saveName)
end)
RegisterEventHandler("OnLinkHit",
                     function(a, b, objId, objTeam, save, damage, pos, reflect)
    HandleAllHits_StatBoost(pos, objId, objTeam, save)
end)
RegisterEventHandler("OnTerrainHit",
                     function(terrainId, damage, projId, projSave, surface, pos,
                              norm, reflect)
    HandleAllHits_StatBoost(pos, projId, 0, projSave)
end)
RegisterEventHandler("OnExecuteProjectileAction",
                     function(nodeId, save, pos, norm, hitType, hitTeam, hitSave)
    if hitType == HIT_PROJECTILE then
        HandleAllHits_StatBoost(pos, nodeId, hitTeam, hitSave)
    end
end)

RegisterEventHandler("OnProjectileDestroyed",
                     function(nodeId, teamId, saveName, structId, destroyType)
    data.statBoostMarkedMap[nodeId] = nil
    for weaponId, projList in pairs(data.statBoostActiveProjectiles) do
        if type(projList) == "table" then
            for i, pid in ipairs(projList) do
                if pid == nodeId then
                    table.remove(projList, i)
                    if #projList == 0 then
                        data.statBoostActiveProjectiles[weaponId] = nil
                    end
                    break
                end
            end
        end
    end
end)

RegisterEventHandler("OnDeviceDestroyed",
                     function(teamId, deviceId, saveName, nodeA, nodeB, t)
    StatBoost_Cleanup(deviceId)
end)
RegisterEventHandler("OnDeviceDeleted",
                     function(teamId, deviceId, saveName, nodeA, nodeB, t)
    StatBoost_Cleanup(deviceId)
end)

RegisterEventHandler("OnDeviceMoved",
                     function(teamId, deviceId, temporaryDeviceId, saveName)
    if STATBOOST_WHITELIST[saveName] then
        StatBoost_Migrate(temporaryDeviceId, deviceId)
        BALog("装置移动: 旧ID(" .. temporaryDeviceId .. ") -> 新ID(" .. deviceId .. ")")
    end
end)

RegisterEventHandler("OnDeviceTeamUpdated",
                     function(oldTeamId, newTeamId, deviceId, saveName)
    if STATBOOST_WHITELIST[saveName] then
        if DeviceExists(deviceId) then
            ApplyDamageToDevice(deviceId, 1000000)
        end
        StatBoost_Cleanup(deviceId)
        BALog("检测到白名单角色武器队伍变更，已直接摧毁")
    end
end)

RegisterEventHandler("OnDeviceCompleted",
                     function(teamId, deviceId, saveName) end)

function StatBoost_OnWeaponFiredSuccess(teamId, saveName, weaponId,
                                        projectileNodeId, projectileNodeIdFrom)
    local config = GetStatBoostConfig(saveName)
    if not config then return end
    ActivateStatBoost(weaponId, teamId, saveName, projectileNodeId,
                      data.lastPhysicsFrame or 0)
end

RegisterEventHandler("OnGroupMemberSelected", function(deviceId)
    local tracker = data.statBoostTrackers[deviceId]
    if tracker and tracker.active then
        if tracker.teamId == GetLocalTeamId() then
            ShowStatBoostMessage(deviceId, tracker.teamId, tracker.config)
            UpdateStatBoostMessage(deviceId, tracker, data.lastPhysicsFrame or 0)
        end
    end
end)

RegisterEventHandler("OnGroupMemberDeselected", function(deviceId)
    HideStatBoostMessage(deviceId)
    for _, uiId in pairs(data.statBoostAuraUI) do
        if uiId then DynamicUI_Kill(uiId) end
    end
    data.statBoostAuraUI = {}
end)

Log("Blue Archive:RegisterStatBoost")