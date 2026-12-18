-- Blue Archive 角色技能统一系统

-- ==================== 一、配置数据（角色技能配置） ====================
local IROHA_CONFIG = {
    trigger_save = "Iroha2",
    ibuki_save = "Ibuki",
    mark_projectiles = {BA_Iroha2 = true},
    child_projectile = "BA_Iroha3",
    child_speed = 1000,
    child_life = 0.5,
    text_color = Colour(255, 200, 100, 255),
    effect_interval = 25
} -- Iroha联动配置
local IBUKI_CONFIG = {
    trigger_save = "Ibuki",
    iroha_save = "Iroha",
    iroha_upgrade_save = "Iroha2",
    mark_projectiles = "BA_Ibuki2",
    child_projectile = "BA_Ibuki3",
    child_speed = 1000,
    child_life = 0.5,
    text_color = Colour(102, 250, 102, 255)
} -- Ibuki联动配置, mark_projectiles为被标记的射弹SaveName字符串
local SNIPER_CONFIG = {
    height_offset = -30000,
    bullet_speed = 5000,
    bullet_life = 40,
    bullet_type = "BA_Karin3",
    trigger_projectile = "BA_Karin2",
    text_color = Colour(51, 230, 230, 255),
    sprite_color = Colour(51, 230, 230, 200),
    font_style = "Heading",
    sprite_name = "BA_Karin_Sniper",
    sprite_size = Vec3(88, 70, 70),
    text_offset_x = 0,
    text_offset_y = 40,
    sprite_offset_x = -40,
    sprite_offset_y = -30,
    update_interval = 2
} -- Karin狙击配置
local KAYOKO_CONFIG = {
    duration = 30,
    bullet_type = "BA_Kayoko2",
    text_color = Colour(255, 50, 50, 255)
} -- Kayoko COST冻结配置
SEIA_CONFIG = {
    duration = 30,
    cost_multiplier = 0.9,
    cost_rate_bonus = 0.05,
    bullet_type = "BA_Seia",
    text_color = Colour(230, 230, 0, 255),
    effect_path = path .. "/effects/Seia_aura.lua",
    effect_interval = 25,
    EX = 0.8
} -- Seia COST强化配置
local SENA_CONFIG = {
    trigger_save = "Sena",
    projectile_save = "BA_Sena2",
    duration = 32,
    spawn_interval = 20,
    text_color = Colour(100, 255, 100, 255),
    effect_path = path .. "/effects/Sena_aura.lua",
    effect_interval = 20,
    projectile_speed = 1000,
    projectile_life = 5,
    range_radius = 1000,
    fire_extinguish_interval = 15
} -- Sena治疗配置
local ALICE_CONFIG = {
    empower_time = 35,
    max_empower_stacks = 2,
    bullet_type = "BA_Alice",
    bullet_type2 = "BA_Alice2",
    bullet_speed = 5000,
    bullet_life = 5,
    spawn_delay = 0.1,
    empower_effect = path .. "/effects/Alice_empower.lua",
    text_color = Colour(51, 230, 230, 255),
    charge_duration = 1.5
} -- Alice蓄力配置
local NONOMI_CONFIG = {
    trigger_save = "Nonomi",
    bullet_type = "BA_Nonomi_Shell",
    bullet_speed = 6000,
    bullet_life = 5,
    sweep_half_angle = 3.6,
    sweep_start_delay = 3.6,
    sweep_interval = 0.08,
    sweep_count = 50,
    scattershot_passive_count = 55,
    spawn_forward = 100,
    scattershot_rounds = 5,
    scattershot_shots_per_round = 5,
    scattershot_round_interval = 0.4
} -- 野宫加特林扫射配置

-- ==================== 二、共享状态与本地 UI 变量 ====================
BA_CHARACTER_WHITELIST = {
    Alice = true,
    Sena = true,
    Seia = true,
    Iroha = true,
    Iroha2 = true,
    Ibuki = true,
    Karin = true,
    Kayoko = true
} -- 需要迁移角色状态的武器白名单
local IrohaHintUIId = nil -- 本地Iroha联动提示UI编号
local IbukiHintUIId = nil -- 本地Ibuki联动提示UI编号
local KayokoHintUIId = nil -- 本地Kayoko冻结提示UI编号
local SeiaHintUIId = nil -- 本地Seia光环提示UI编号
local SelectedWeaponUIId = nil -- 本地Alice或Sena选中提示UI编号
local KarinLocalTrackers = {} -- Karin狙击弹对应的本地UI与线条记录

-- ==================== 三、通用提示工具 ====================
local function Character_ClearDynamicUI(uiId) -- 清理一个有效的动态UI编号
    if uiId then DynamicUI_Kill(uiId) end
end
-- ==================== 通用 DynamicUI 提示（B13 抽取） ====================
-- 用法：调用处把 id 传进来、把返回值存回原变量即可（模块局部变量与 data.xxx 都适用）。
-- 2026-12-10：加文本缓存 —— 文本没变就不发 DynamicUI_Update（每次都是跨脚本 CallScript）
local BA_HintLastText = {} -- uiId -> 上一次已发送的文本
function BA_HintUpdate(uiId, text) -- 更新已存在的提示；失效时返回 nil
    if not uiId then return nil end
    if BA_HintLastText[uiId] == text then return uiId end
    if DynamicUI_Update(uiId, text) == -1 then
        BA_HintLastText[uiId] = nil
        return nil
    end
    BA_HintLastText[uiId] = text
    return uiId
end
function BA_HintSet(uiId, name, text, colour) -- 更新或创建提示，返回当前 id
    uiId = BA_HintUpdate(uiId, text)
    if not uiId then
        uiId = DynamicUI_Show("", name, text, 999999, colour)
        if uiId then BA_HintLastText[uiId] = text end
    end
    return uiId
end
function BA_HintClear(uiId) -- 清除提示并返回 nil（方便 uiId = BA_HintClear(uiId)）
    if uiId then BA_HintLastText[uiId] = nil end -- uiId 可能是 nil，nil 当键会报 table index is nil
    Character_ClearDynamicUI(uiId)
    return nil
end

-- ==================== 四、野宫扫射系统 ====================
function BA_SpawnNonomiShell(weaponId, teamId, posX, posY, velX, velY, life) -- 生成一发野宫扫射炮弹
    local projId = dlc2_CreateProjectile(NONOMI_CONFIG.bullet_type, "TANK_EXP", teamId,
                                         Vec3(posX, posY, 0), Vec3(velX, velY, 0), life)
    if projId and projId > 0 and StatBoost_MarkProjectileFromWeapon then
        StatBoost_MarkProjectileFromWeapon(projId, weaponId, teamId)
    end
end
local function Nonomi_QueryProjectileFlag(teamId, paramName) -- 读取指挥官补丁写在弹体表上的布尔标记（兼容完整队伍ID / side id）
    if type(GetProjectileParamBool) ~= "function" then return false end
    local ids = {teamId, teamId % (MAX_SIDES or 100)}
    for index = 1, #ids do
        local ok, value = pcall(GetProjectileParamBool, NONOMI_CONFIG.bullet_type, ids[index],
                                paramName, false)
        if ok and value == true then return true end
    end
    return false
end
local function Nonomi_QueryProjectileNumber(teamId, paramName, default) -- 读取指挥官补丁写在弹体表上的数值（兼容完整队伍ID / side id）
    if type(GetProjectileParamFloat) ~= "function" then return default end
    local ids = {teamId, teamId % (MAX_SIDES or 100)}
    for index = 1, #ids do
        local ok, value = pcall(GetProjectileParamFloat, NONOMI_CONFIG.bullet_type, ids[index],
                                paramName, 0)
        if ok and type(value) == "number" and value > 0 then return value end
    end
    return default
end
local function Nonomi_GetShotDirection(weaponId, projectileNodeId) -- 获取野宫开火时的同步方向
    if projectileNodeId and NodeExists(projectileNodeId) then
        local velocity = NodeVelocity(projectileNodeId) -- 野宫载体射弹速度
        if velocity then
            local length = math.sqrt(velocity.x * velocity.x + velocity.y * velocity.y) -- 速度长度
            if length > 0.001 then
                return velocity.x / length, velocity.y / length
            end
        end
    end
    if DeviceExists(weaponId) then
        local angle = math.rad(GetDeviceAngle(weaponId)) -- 野宫武器角度弧度
        return math.cos(angle), math.sin(angle)
    end
    return 1, 0
end
function BA_ScattershotModeSet(teamIdArg, activeArg) -- 供散射大师指挥官脚本通过 CallScript 写入是否选中散射大师
    local targetTeam = tonumber(teamIdArg) or 0
    if targetTeam <= 0 then return 0 end
    data.scattershotMode = data.scattershotMode or {}
    local teamKey = targetTeam % (MAX_SIDES or 100)
    data.scattershotMode[teamKey] = (tonumber(activeArg) == 1)
    return 1
end
function BA_ScattershotActiveSet(teamIdArg, activeArg) -- 供散射大师指挥官脚本通过 CallScript 写入主动技能状态
    local targetTeam = tonumber(teamIdArg) or 0
    if targetTeam <= 0 then return 0 end
    data.scattershotActive = data.scattershotActive or {}
    local teamKey = targetTeam % (MAX_SIDES or 100)
    data.scattershotActive[teamKey] = (tonumber(activeArg) == 1)
    return 1
end
function Nonomi_Activate(weaponId, teamId, saveName, projectileNodeId) -- 野宫开火后延迟 3.6 秒启动 ±4° 正弦扫射
    if saveName ~= NONOMI_CONFIG.trigger_save then return false end
    if not DeviceExists(weaponId) then return false end
    local origin = nil -- 扫射起点
    if projectileNodeId and NodeExists(projectileNodeId) then
        origin = NodePosition(projectileNodeId)
    end
    if not origin then origin = GetDevicePosition(weaponId) end
    if not origin then return false end
    local dirX, dirY = Nonomi_GetShotDirection(weaponId, projectileNodeId) -- 本次开火基准方向
    local baseAngle = math.atan2(dirY, dirX) -- 本次开火基准角度
    local teamKey = teamId % (MAX_SIDES or 100) -- 指挥官传的是 side id，这里统一成 side 键
    local scattershotSelected = data.scattershotMode and data.scattershotMode[teamKey] == true -- 当前已选中散射大师（CallScript 通道）
    local scattershotActive = scattershotSelected and data.scattershotActive and data.scattershotActive[teamKey] == true -- 散射主动技能期间
    if not scattershotSelected and not scattershotActive then -- CallScript 未落地时退回弹体参数标记
        scattershotActive = Nonomi_QueryProjectileFlag(teamId, "NonomiScattershot")
        scattershotSelected = scattershotActive or Nonomi_QueryProjectileFlag(teamId, "NonomiScattershotPassive")
    end
    local sweepInterval = Nonomi_QueryProjectileNumber(teamId, "NonomiSweepInterval",
                                                       NONOMI_CONFIG.sweep_interval) -- 实际单发间隔（飓风兼容会改为 0.05）
    local function scheduleShot(delay, angle) -- 按指定延迟与发射角度排一发子弹
        local dirShotX, dirShotY = math.cos(angle), math.sin(angle) -- 当前发射方向单位向量
        local spawnX = origin.x + dirShotX * NONOMI_CONFIG.spawn_forward -- 子弹生成点向前偏移，避免打到自己
        local spawnY = origin.y + dirShotY * NONOMI_CONFIG.spawn_forward
        local velX = dirShotX * NONOMI_CONFIG.bullet_speed -- 当前射弹X速度
        local velY = dirShotY * NONOMI_CONFIG.bullet_speed -- 当前射弹Y速度
        ScheduleCall(delay, BA_SpawnNonomiShell, weaponId, teamId, spawnX, spawnY, velX, velY,
                     NONOMI_CONFIG.bullet_life)
    end
    if scattershotActive then -- 散射主动：5 轮 × 每轮同时齐射 5 发，不摆动
        for round = 0, NONOMI_CONFIG.scattershot_rounds - 1 do
            local delay = NONOMI_CONFIG.sweep_start_delay
                              + round * NONOMI_CONFIG.scattershot_round_interval
            for shot = 0, NONOMI_CONFIG.scattershot_shots_per_round - 1 do
                scheduleShot(delay, baseAngle)
            end
        end
    else
        local sweepCount = NONOMI_CONFIG.sweep_count -- 普通 50 发，散射被动 55 发
        if scattershotSelected then
            sweepCount = NONOMI_CONFIG.scattershot_passive_count
        end
        local sweepSign = dirX >= 0 and -1 or 1 -- 先向上偏转的旋转方向
        for index = 0, sweepCount - 1 do
            local phase = 2 * math.pi * index / (sweepCount - 1) -- 正弦第一个周期的相位
            local offset = sweepSign * math.rad(NONOMI_CONFIG.sweep_half_angle) * math.sin(phase) -- 相对基准线的角度偏移
            scheduleShot(NONOMI_CONFIG.sweep_start_delay + index * sweepInterval,
                         baseAngle + offset)
        end
    end
    return true
end

-- ==================== 五、伊吕波 / 伊吹 联动 ====================
function ShouldMarkProjectile_Iroha(projectileSaveName) -- 判断射弹是否属于Iroha联动标记类型
    return IROHA_CONFIG.mark_projectiles[projectileSaveName] == true
end
function FireChildProjectile_Iroha(weaponId, teamId, targetPos) -- 从Iroha联动源武器方向在命中点生成子射弹
    if not DeviceExists(weaponId) or not targetPos then return end
    local weaponPos = GetDevicePosition(weaponId) -- Iroha源武器位置
    if not weaponPos then return end
    local dx = targetPos.x - weaponPos.x -- 源武器到命中点X差值
    local dy = targetPos.y - weaponPos.y -- 源武器到命中点Y差值
    local length = math.sqrt(dx * dx + dy * dy) -- 源武器到命中点距离
    local velocity = Vec3(0, -IROHA_CONFIG.child_speed, 0) -- 默认子射弹速度
    if length > 0.001 then
        velocity = Vec3(dx / length * IROHA_CONFIG.child_speed,
                        dy / length * IROHA_CONFIG.child_speed, 0)
    end
    dlc2_CreateProjectile(IROHA_CONFIG.child_projectile, "TANK_EXP", teamId,
                          Vec3(targetPos.x, targetPos.y, 0), velocity,
                          IROHA_CONFIG.child_life)
end
function OnMarkedHit_Iroha(pos, teamId, projectileId) -- 处理Iroha标记射弹命中并生成同队子射弹
    local info = data.irohaMarkedMap[projectileId] -- 当前Iroha标记记录
    if not info then return end
    FireChildProjectile_Iroha(info.weaponId, info.teamId, pos)
    data.irohaMarkedMap[projectileId] = nil
end
function MarkProjectile_Iroha(projectileId, weaponId, teamId) -- 登记Iroha联动射弹的源武器与归属队伍
    if projectileId and projectileId > 0 then
        data.irohaMarkedMap[projectileId] = {
            weaponId = weaponId,
            teamId = teamId
        }
    end
end
function ShouldMarkProjectile_Ibuki(projectileSaveName) -- 判断射弹是否属于Ibuki联动标记类型, 与配置字符串精确匹配
    return projectileSaveName == IBUKI_CONFIG.mark_projectiles
end
function FireChildProjectile_Ibuki(weaponX, teamId, targetPos) -- 在命中点按开火时武器位置到命中点的X方向生成子射弹, Y速度恒为0
    if not targetPos or weaponX == nil then return end
    local vx = IBUKI_CONFIG.child_speed -- Ibuki子射弹X速度, 武器在左向右, 在右向左
    if targetPos.x < weaponX then vx = -IBUKI_CONFIG.child_speed end
    dlc2_CreateProjectile(IBUKI_CONFIG.child_projectile, "TANK_EXP", teamId,
                          Vec3(targetPos.x, targetPos.y, 0),
                          Vec3(vx, 0, 0),
                          IBUKI_CONFIG.child_life)
end
function OnMarkedHit_Ibuki(pos, teamId, projectileId) -- 处理Ibuki标记射弹命中并生成同队子射弹
    local info = data.ibukiMarkedMap[projectileId] -- 当前Ibuki标记记录
    if not info then return end
    local hasIroha = HasDeviceInTeam(info.teamId, IBUKI_CONFIG.iroha_save)
    local hasIroha2 = HasDeviceInTeam(info.teamId, IBUKI_CONFIG.iroha_upgrade_save)
    if not (hasIroha or hasIroha2) then
        data.ibukiMarkedMap[projectileId] = nil
        return
    end
    FireChildProjectile_Ibuki(info.weaponX, info.teamId, pos)
    data.ibukiMarkedMap[projectileId] = nil
end
function MarkProjectile_Ibuki(projectileId, weaponId, teamId, weaponX) -- 登记Ibuki联动射弹的源武器开火位置与归属队伍
    if not projectileId or projectileId <= 0 then return end
    if weaponX == nil then
        local weaponPos = GetDevicePosition(weaponId) -- Ibuki源武器当前位置
        if not weaponPos then return end
        weaponX = weaponPos.x
    end
    data.ibukiMarkedMap[projectileId] = {
        weaponId = weaponId,
        weaponX = weaponX,
        teamId = teamId
    }
end

-- ==================== 六、卡琳狙击 ====================
local function Karin_ClearLocalTracker(projectileId) -- 清理指定Karin狙击弹的本地UI和辅助线
    local tracker = KarinLocalTrackers[projectileId] -- 当前Karin本地追踪记录
    if not tracker then return end
    if tracker.textName and ControlExists("", tracker.textName) then
        DeleteControl("", tracker.textName)
    end
    if tracker.spriteName and ControlExists("", tracker.spriteName) then
        DeleteControl("", tracker.spriteName)
    end
    if tracker.lineId then CancelEffect(tracker.lineId) end
    KarinLocalTrackers[projectileId] = nil
end
local function Karin_CreateLocalTracker(projectileId, sharedInfo) -- 为同步生成的Karin狙击弹创建本地距离UI与辅助线
    if KarinLocalTrackers[projectileId] or not sharedInfo then return end
    local textName = "SniperText_" .. tostring(projectileId) -- Karin距离文本控件名称
    local spriteName = "SniperSprite_" .. tostring(projectileId) -- Karin准星精灵控件名称
    local lineId = SpawnLine(Vec3(sharedInfo.spawnX, sharedInfo.spawnY, -100),
                             Vec3(sharedInfo.targetX, sharedInfo.targetY, -100),
                             Colour(255, 255, 255, 150),
                             SNIPER_CONFIG.bullet_life + 10) -- Karin同步命中路径辅助线特效ID
    AddTextControl("", textName, "Distance: 0.0", ANCHOR_TOP_CENTER,
                   Vec3(0, 0, 1000), false, SNIPER_CONFIG.font_style)
    SetControlColour("", textName, SNIPER_CONFIG.text_color)
    AddSpriteControl("", spriteName, SNIPER_CONFIG.sprite_name, ANCHOR_TOP_LEFT,
                     SNIPER_CONFIG.sprite_size, Vec3(0, 0, 0), false)
    SetControlColour("", spriteName, SNIPER_CONFIG.sprite_color)
    KarinLocalTrackers[projectileId] = {
        textName = textName,
        spriteName = spriteName,
        lineId = lineId
    }
end
function TriggerSniper(impactPos, teamId, projectileNodeId) -- 把Karin标记弹替换为从对侧天空射向命中点的狙击弹
    if not impactPos or not projectileNodeId or projectileNodeId <= 0 or
        not teamId or teamId <= 0 then return end
    if NodeExists(projectileNodeId) then DestroyProjectile(projectileNodeId) end
    local world = data.World or GetWorldExtents() -- 当前世界边界数据
    data.World = data.World or
                     {
            MinX = world.MinX,
            MaxX = world.MaxX,
            MinY = world.MinY,
            MaxY = world.MaxY
        }
    local midX = (world.MinX + world.MaxX) * 0.5 -- 世界水平中心
    local rangeMin = world.MinX -- Karin天空生成X随机区间下限
    local rangeMax = midX -- Karin天空生成X随机区间上限
    if impactPos.x <= midX then
        rangeMin = midX
        rangeMax = world.MaxX
    end
    local spawnX = GetRandomFloat(rangeMin, rangeMax, "BA Karin sniper spawn x") -- Karin狙击弹确定性生成X坐标
    local spawnY = impactPos.y + SNIPER_CONFIG.height_offset -- Karin狙击弹生成Y坐标
    local dx = impactPos.x - spawnX -- 生成点到目标X差值
    local dy = impactPos.y - spawnY -- 生成点到目标Y差值
    local length = math.sqrt(dx * dx + dy * dy) -- 生成点到目标距离
    local velocity = Vec3(0, -SNIPER_CONFIG.bullet_speed, 0) -- Karin狙击弹默认速度
    if length > 0.001 then
        velocity = Vec3(dx / length * SNIPER_CONFIG.bullet_speed,
                        dy / length * SNIPER_CONFIG.bullet_speed, 0)
    end
    local newProjectileId = dlc2_CreateProjectile(SNIPER_CONFIG.bullet_type,
                                                  "TANK_EXP", teamId,
                                                  Vec3(spawnX, spawnY, 0),
                                                  velocity,
                                                  SNIPER_CONFIG.bullet_life) -- 新Karin狙击弹节点ID
    if newProjectileId and newProjectileId > 0 then
        data.karinSniperTargets[newProjectileId] = {
            targetX = impactPos.x,
            targetY = impactPos.y,
            spawnX = spawnX,
            spawnY = spawnY
        }
        Karin_CreateLocalTracker(newProjectileId,
                                 data.karinSniperTargets[newProjectileId])
    end
end

-- ==================== 七、佳代子 COST 冻结 ====================
function ApplyCostFreeze(teamId, currentFrame) -- 对目标队伍施加或刷新Kayoko COST冻结
    if not teamId or teamId <= 0 then return end
    data.costFreeze[teamId] = currentFrame + KAYOKO_CONFIG.duration * FrameRate
end

-- ==================== 八、圣娅 COST 强化 ====================
function ActivateSeiaEffect(teamId, weaponId, projectileId, currentFrame) -- 激活Seia队伍COST恢复强化状态
    if not teamId or teamId <= 0 then return false end
    local oldInfo = data.seiaTrackers[teamId] -- 当前队伍已有Seia状态
    if oldInfo and oldInfo.active then DeactivateSeiaEffect(teamId, oldInfo) end
    data.seiaTrackers[teamId] = {
        weaponId = weaponId,
        bulletId = projectileId,
        active = true,
        expireFrame = currentFrame + SEIA_CONFIG.duration * FrameRate,
        startFrame = currentFrame
    }
    teamaaddbcostrate(teamId, SEIA_CONFIG.cost_rate_bonus)
    return true
end
function Seia_Activate(teamId, weaponId, projectileId) -- 在COST支付成功后激活Seia技能
    if not projectileId or projectileId <= 0 then return false end
    local projectileSaveName = GetNodeProjectileSaveName(projectileId) -- Seia本次实际射弹SaveName
    if projectileSaveName ~= SEIA_CONFIG.bullet_type then return false end
    return ActivateSeiaEffect(teamId, weaponId, projectileId,
                              data.lastPhysicsFrame or 0)
end
function DeactivateSeiaEffect(teamId, info, destroyBullet) -- 停用Seia状态并撤销其COST恢复加成且可选择是否销毁关联射弹
    local currentInfo = info or data.seiaTrackers[teamId] -- 当前队伍Seia状态
    if not currentInfo or not currentInfo.active then return end
    currentInfo.active = false
    teamaaddbcostrate(teamId, -SEIA_CONFIG.cost_rate_bonus)
    if destroyBullet ~= false and currentInfo.bulletId and
        NodeExists(currentInfo.bulletId) then
        DestroyProjectile(currentInfo.bulletId)
    end
    data.seiaTrackers[teamId] = nil
end
function BA_IsSeiaActive(teamId) -- 查询指定队伍是否存在仍有效的Seia状态
    local info = data.seiaTrackers and data.seiaTrackers[teamId] -- 当前队伍Seia状态
    return info ~= nil and info.active == true and (info.expireFrame or 0) >
               (data.lastPhysicsFrame or 0)
end

-- ==================== 九、濑名治疗 ====================
function Sena_Activate(weaponId, teamId, saveName) -- 在COST支付成功后激活Sena持续治疗与灭火技能
    if saveName ~= SENA_CONFIG.trigger_save or not DeviceExists(weaponId) then
        return false
    end
    local currentFrame = data.lastPhysicsFrame or 0 -- 当前同步物理帧
    data.senaTrackers[weaponId] = {
        active = true,
        teamId = teamId,
        expireFrame = currentFrame + SENA_CONFIG.duration * FrameRate,
        lastSpawn = currentFrame
    }
    return true
end

-- ==================== 十、爱丽丝蓄力 ====================
local function Alice_GetShotDirection(weaponId, projectileNodeId) -- 获取Alice本次主射弹的同步方向向量
    if projectileNodeId and NodeExists(projectileNodeId) then
        local velocity = NodeVelocity(projectileNodeId) -- Alice主射弹当前速度
        if velocity then
            local length = math.sqrt(velocity.x * velocity.x + velocity.y *
                                         velocity.y) -- 主射弹速度长度
            if length > 0.001 then
                return velocity.x / length, velocity.y / length
            end
        end
    end
    if DeviceExists(weaponId) then
        local angle = math.rad(GetDeviceAngle(weaponId)) -- Alice武器设备角度弧度
        return math.cos(angle), math.sin(angle)
    end
    return 1, 0
end
function Alice_Activate(weaponId, teamId, saveName, projectileNodeId) -- 在Alice成功支付COST开火后消耗蓄力层数并记录命中追加弹参数
    if saveName ~= "Alice" or not DeviceExists(weaponId) or not projectileNodeId or
        projectileNodeId <= 0 then return false end
    local info = data.aliceTrackers[weaponId] -- 当前Alice蓄力记录
    if not info then
        info = {
            teamId = teamId,
            stacks = 0,
            lastShotFrame = data.lastPhysicsFrame or 0,
            firingUntilFrame = 0
        }
        data.aliceTrackers[weaponId] = info
    end
    local stacks = info.stacks or 0 -- 本次开火消耗的Alice蓄力层数
    info.stacks = 0
    info.lastShotFrame = data.lastPhysicsFrame or 0
    info.firingUntilFrame = (data.lastPhysicsFrame or 0) +
                                math.max(1, math.floor(
                                             ALICE_CONFIG.charge_duration *
                                                 FrameRate + 0.5))
    local dirX, dirY = Alice_GetShotDirection(weaponId, projectileNodeId) -- 本次Alice追加弹单位方向
    data.aliceWeaponMap[projectileNodeId] = {
        weaponId = weaponId,
        teamId = teamId,
        stacks = stacks,
        dirX = dirX,
        dirY = dirY
    }
    return true
end
function FinishAliceFire(deviceId, savedStacks) -- 兼容旧接口并立即结束Alice开火锁定阶段
    local info = data.aliceTrackers[deviceId] -- 当前Alice蓄力记录
    if info then info.firingUntilFrame = data.lastPhysicsFrame or 0 end
end
function StartAliceFire(deviceId, teamId, targetPos, stacks) -- 兼容旧接口并开始Alice开火锁定阶段
    local info = data.aliceTrackers[deviceId] -- 当前Alice蓄力记录
    if info then
        info.firingUntilFrame = (data.lastPhysicsFrame or 0) +
                                    math.max(1, math.floor(
                                                 ALICE_CONFIG.charge_duration *
                                                     FrameRate + 0.5))
    end
end
function UpdateAliceEmpower(deviceId, currentFrame) -- 在Alice可用且未开火时按固定物理帧累计蓄力层数
    local info = data.aliceTrackers[deviceId] -- 当前Alice蓄力记录
    if not info or not DeviceExists(deviceId) then return end
    if currentFrame < (info.firingUntilFrame or 0) then return end
    local ready =
        IsDeviceFullyBuilt(deviceId) and IsWeaponReadyToFire(deviceId) and
            not DeviceDisabled(deviceId) -- Alice当前是否可继续蓄力
    if not ready then
        info.lastShotFrame = currentFrame
        return
    end
    if not info.lastShotFrame or info.lastShotFrame <= 0 then
        info.lastShotFrame = currentFrame
    end
    local requiredFrames = math.max(1, math.floor(
                                        ALICE_CONFIG.empower_time * FrameRate +
                                            0.5)) -- 每层蓄力需要的物理帧数
    if currentFrame - info.lastShotFrame >= requiredFrames and
        (info.stacks or 0) < ALICE_CONFIG.max_empower_stacks then
        info.stacks = (info.stacks or 0) + 1
        info.lastShotFrame = currentFrame
        local position = GetDevicePosition(deviceId) -- Alice蓄力完成时武器位置
        if position and ALICE_CONFIG.empower_effect then
            SpawnEffect(ALICE_CONFIG.empower_effect, position)
        end
    end
end
function SpawnAliceChildShot(projectileSaveName, teamId, pos, velX, velY, life) -- 延迟生成一个Alice追加射弹
    dlc2_CreateProjectile(projectileSaveName, "TANK_EXP", teamId, pos,
                          Vec3(velX, velY, 0), life)
end
function OnAliceBulletHit(pos, teamId, projectileId) -- Alice主射弹命中后按已消耗蓄力层数生成追加射弹
    local mapped = data.aliceWeaponMap[projectileId] -- 当前Alice主射弹记录
    if not mapped then return end
    local stacks = mapped.stacks or 0 -- 本次应生成的Alice追加射弹数量
    if stacks > 0 then
        local velX = (mapped.dirX or 1) * ALICE_CONFIG.bullet_speed -- Alice追加射弹X速度
        local velY = (mapped.dirY or 0) * ALICE_CONFIG.bullet_speed -- Alice追加射弹Y速度
        for index = 1, stacks do
            ScheduleCall((index - 1) * ALICE_CONFIG.spawn_delay,
                         SpawnAliceChildShot, ALICE_CONFIG.bullet_type2,
                         mapped.teamId, Vec3(pos.x, pos.y, 0), velX, velY,
                         ALICE_CONFIG.bullet_life)
        end
    end
    data.aliceWeaponMap[projectileId] = nil
end

-- ==================== 十一、追踪状态清理与迁移 ====================
function BA_CleanupTracker(deviceId) -- 清理指定角色武器关联的全部共享技能追踪状态
    data.aliceTrackers[deviceId] = nil
    data.senaTrackers[deviceId] = nil
    for projectileId, info in pairs(data.aliceWeaponMap) do
        if info.weaponId == deviceId then
            data.aliceWeaponMap[projectileId] = nil
        end
    end
    for projectileId, info in pairs(data.irohaMarkedMap) do
        if info.weaponId == deviceId then
            data.irohaMarkedMap[projectileId] = nil
        end
    end
    for projectileId, info in pairs(data.ibukiMarkedMap) do
        if info.weaponId == deviceId then
            data.ibukiMarkedMap[projectileId] = nil
        end
    end
    local seiaTeamIds = BA_SortedNumericKeys(data.seiaTrackers) -- 按队伍ID排序的Seia共享状态列表
    for index = 1, #seiaTeamIds do -- 循环变量用于按确定顺序清理Seia状态
        local teamId = seiaTeamIds[index] -- 当前检查的Seia队伍ID
        local info = data.seiaTrackers[teamId] -- 当前队伍Seia共享状态
        if info and info.weaponId == deviceId then
            DeactivateSeiaEffect(teamId, info)
        end
    end
end
function BA_MigrateTrackerData(oldId, newId) -- 在角色武器升级或移动导致ID变化时迁移全部技能引用
    if not oldId or oldId <= 0 or not newId or newId <= 0 or oldId == newId then
        return
    end
    if data.aliceTrackers[oldId] then
        data.aliceTrackers[newId] = data.aliceTrackers[oldId]
        data.aliceTrackers[oldId] = nil
    end
    if data.senaTrackers[oldId] then
        data.senaTrackers[newId] = data.senaTrackers[oldId]
        data.senaTrackers[oldId] = nil
    end
    for _, info in pairs(data.aliceWeaponMap) do
        if info.weaponId == oldId then info.weaponId = newId end
    end
    for _, info in pairs(data.irohaMarkedMap) do
        if info.weaponId == oldId then info.weaponId = newId end
    end
    for _, info in pairs(data.ibukiMarkedMap) do
        if info.weaponId == oldId then info.weaponId = newId end
    end
    for _, info in pairs(data.seiaTrackers) do
        if info.weaponId == oldId then info.weaponId = newId end
    end
end

-- ==================== 十二、事件处理 ====================
local function Character_UpdateKarinTrackers(frame) -- 更新Karin狙击弹的本地距离文本和准星位置
    if frame % SNIPER_CONFIG.update_interval ~= 0 then return end
    local ids = BA_SortedNumericKeys(data.karinSniperTargets) -- 当前Karin狙击弹ID列表
    local alive = {} -- 本帧仍有效的Karin狙击弹集合
    for index = 1, #ids do -- 循环变量用于按确定范围遍历当前数据
        local projectileId = ids[index] -- 当前Karin狙击弹ID
        local sharedInfo = data.karinSniperTargets[projectileId] -- 当前Karin同步目标信息
        if sharedInfo and NodeExists(projectileId) and
            IsNodeProjectile(projectileId) then
            alive[projectileId] = true
            Karin_CreateLocalTracker(projectileId, sharedInfo)
            local tracker = KarinLocalTrackers[projectileId] -- 当前Karin本地UI追踪记录
            local currentPos = NodePosition(projectileId) -- 当前Karin狙击弹位置
            if tracker and currentPos then
                local target = Vec3(sharedInfo.targetX, sharedInfo.targetY, 0) -- 当前Karin狙击目标位置
                local screenPos = WorldToScreen(target) -- 当前目标屏幕坐标
                local range = distance(currentPos, target) -- 当前Karin狙击弹到目标距离
                if ControlExists("", tracker.textName) then
                    SetControlAbsolutePos("", tracker.textName,
                                          Vec3(
                                              screenPos.x +
                                                  SNIPER_CONFIG.text_offset_x,
                                              screenPos.y +
                                                  SNIPER_CONFIG.text_offset_y, 0))
                    SetControlText("", tracker.textName,
                                   string.format("%.0f", range / 10) .. "m")
                end
                if ControlExists("", tracker.spriteName) then
                    SetControlAbsolutePos("", tracker.spriteName,
                                          Vec3(
                                              screenPos.x +
                                                  SNIPER_CONFIG.sprite_offset_x,
                                              screenPos.y +
                                                  SNIPER_CONFIG.sprite_offset_y,
                                              0))
                end
            end
        else
            data.karinSniperTargets[projectileId] = nil
            Karin_ClearLocalTracker(projectileId)
        end
    end
    for projectileId, _ in pairs(KarinLocalTrackers) do
        if not alive[projectileId] and not data.karinSniperTargets[projectileId] then
            Karin_ClearLocalTracker(projectileId)
        end
    end
end
local function Character_UpdateHints(frame) -- 根据本地选择与共享技能状态更新所有角色提示UI
    if frame % (BA_UPDATE_RATE or 3) ~= 0 then return end
    local localTeam = GetLocalTeamId() -- 当前本地队伍ID
    local selectedId = GetLocalSelectedDeviceId() -- 当前本地选中设备ID
    local selectedSave = nil -- 当前本地选中设备SaveName
    local selectedTeam = 0 -- 当前本地选中设备队伍ID
    if selectedId and selectedId > 0 and DeviceExists(selectedId) then
        selectedSave = GetDeviceType(selectedId)
        selectedTeam = GetDeviceTeamIdActual(selectedId)
    end
    local showIroha = selectedTeam == localTeam and selectedSave ==
                          IROHA_CONFIG.trigger_save and
                          HasDeviceInTeam(selectedTeam, IROHA_CONFIG.ibuki_save) -- 是否显示Iroha联动提示
    if showIroha then
        local textValue = BA_STRINGS.Language[language].scripts.BA_IROHA_EX -- Iroha联动提示文本
        IrohaHintUIId = BA_HintSet(IrohaHintUIId, "Iroha_Hint", textValue,
                                   IROHA_CONFIG.text_color)
    else
        IrohaHintUIId = BA_HintClear(IrohaHintUIId)
    end
    local showIbuki = selectedTeam == localTeam and selectedSave ==
                          IBUKI_CONFIG.trigger_save and
                          (HasDeviceInTeam(selectedTeam, IBUKI_CONFIG.iroha_save) or
                              HasDeviceInTeam(selectedTeam,
                                              IBUKI_CONFIG.iroha_upgrade_save)) -- 是否显示Ibuki联动提示
    if showIbuki then
        local textValue = BA_STRINGS.Language[language].scripts.BA_IBUKI_EX -- Ibuki联动提示文本
        IbukiHintUIId = BA_HintSet(IbukiHintUIId, "Ibuki_Hint", textValue,
                                   IBUKI_CONFIG.text_color)
    else
        IbukiHintUIId = BA_HintClear(IbukiHintUIId)
    end
    local freezeExpire = data.costFreeze[localTeam] -- 本地队伍Kayoko冻结结束帧
    if localTeam > 0 and freezeExpire and freezeExpire > frame then
        local remainSec = math.max(0, (freezeExpire - frame) / FrameRate) -- Kayoko冻结剩余秒数
        local textValue = string.format(BA_STRINGS.Language[language].scripts
                                            .BA_KAYOKO_HIT_EX, remainSec) -- Kayoko冻结提示文本
        KayokoHintUIId = BA_HintSet(KayokoHintUIId, "Kayoko_Hint", textValue,
                                    KAYOKO_CONFIG.text_color)
    else
        KayokoHintUIId = BA_HintClear(KayokoHintUIId)
    end
    local seiaText = nil -- 当前Seia本地提示文本
    if selectedTeam == localTeam and selectedSave and costweapons[selectedSave] and
        BA_IsSeiaActive(selectedTeam) then
        local seiaTracker = data.seiaTrackers[selectedTeam] -- 当前队伍Seia状态
        local seiaRemain = 0 -- 当前剩余整秒（2026-12-10：显示秒数、不显示小数）
        if seiaTracker and seiaTracker.expireFrame then
            seiaRemain = math.max(0,
                                  math.ceil((seiaTracker.expireFrame - frame) /
                                                FrameRate))
        end
        if selectedSave == "Seia" then
            seiaText = string.format(BA_STRINGS.Language[language].scripts
                                         .BA_SEIA_EX, seiaRemain)
        else
            local discountedCost = math.floor(
                                       costweapons[selectedSave] *
                                           SEIA_CONFIG.EX * 100 + 0.5) / 100 -- 当前Seia折扣后的COST
            seiaText = string.format(BA_STRINGS.Language[language].scripts
                                         .BA_SEIA_EX_IN_AURA_RANGE, seiaRemain,
                                     math.floor(discountedCost + 0.5))
        end
    end
    if seiaText then
        SeiaHintUIId = BA_HintSet(SeiaHintUIId, "Seia_Hint", seiaText,
                                  SEIA_CONFIG.text_color)
    else
        SeiaHintUIId = BA_HintClear(SeiaHintUIId)
    end
    local selectedText = nil -- Alice或Sena当前选中提示文本
    local selectedColour = Colour(255, 255, 255, 255) -- Alice或Sena当前选中提示颜色
    if selectedTeam == localTeam and selectedSave == "Alice" and
        data.aliceTrackers[selectedId] then
        local info = data.aliceTrackers[selectedId] -- 当前Alice蓄力记录
        selectedText = BA_STRINGS.Language[language].scripts.BA_ALICE_CHARGE ..
                           ": [" .. tostring(info.stacks or 0) .. "/" ..
                           tostring(ALICE_CONFIG.max_empower_stacks) .. "]"
        selectedColour = ALICE_CONFIG.text_color
    elseif selectedTeam == localTeam and selectedSave ==
        SENA_CONFIG.trigger_save and data.senaTrackers[selectedId] then
        local info = data.senaTrackers[selectedId] -- 当前Sena技能记录
        local remainSec = math.max(0, (info.expireFrame - frame) / FrameRate) -- 当前剩余整秒
        selectedText = string.format(BA_STRINGS.Language[language].scripts
                                         .BA_SENA_EX, math.ceil(remainSec))
        selectedColour = SENA_CONFIG.text_color
    end
    if selectedText then
        SelectedWeaponUIId = BA_HintSet(SelectedWeaponUIId, "SelectedWeaponUI",
                                        selectedText, selectedColour)
    else
        SelectedWeaponUIId = BA_HintClear(SelectedWeaponUIId)
    end
end
local function Character_UpdateShared(frame) -- 在同步物理帧中维护角色持续技能与射弹状态
    data.lastPhysicsFrame = frame
    for teamId, expireFrame in pairs(data.costFreeze) do
        if frame >= expireFrame then data.costFreeze[teamId] = nil end
    end
    local seiaTeams = BA_SortedNumericKeys(data.seiaTrackers) -- 按队伍ID排序的Seia状态列表
    for index = 1, #seiaTeams do -- 循环变量用于按确定范围遍历当前数据
        local teamId = seiaTeams[index] -- 当前Seia状态队伍ID
        local info = data.seiaTrackers[teamId] -- 当前Seia状态记录
        if info and info.active then
            if frame >= info.expireFrame or not DeviceExists(info.weaponId) or
                not NodeExists(info.bulletId) then
                DeactivateSeiaEffect(teamId, info)
            elseif frame % SEIA_CONFIG.effect_interval == 0 then
                local position = GetDevicePosition(info.weaponId) -- Seia光环源武器位置
                if position then
                    SpawnEffect(SEIA_CONFIG.effect_path, position)
                end
            end
        end
    end
    local senaIds = BA_SortedNumericKeys(data.senaTrackers) -- 按ID排序的Sena状态武器列表
    for index = 1, #senaIds do -- 循环变量用于按确定范围遍历当前数据
        local weaponId = senaIds[index] -- 当前Sena武器ID
        local info = data.senaTrackers[weaponId] -- 当前Sena技能记录
        if not info or frame >= info.expireFrame or not DeviceExists(weaponId) then
            data.senaTrackers[weaponId] = nil
        else
            local position = GetDevicePosition(weaponId) -- 当前Sena武器位置
            if position and frame - (info.lastSpawn or frame) >=
                SENA_CONFIG.spawn_interval then
                info.lastSpawn = frame
                dlc2_CreateProjectile(SENA_CONFIG.projectile_save, "TANK_EXP",
                                      info.teamId, position - Vec3(0, 100, 0),
                                      Vec3(0, SENA_CONFIG.projectile_speed, 0),
                                      SENA_CONFIG.projectile_life)
            end
            if position and frame % SENA_CONFIG.fire_extinguish_interval == 0 then
                local radius = SENA_CONFIG.range_radius -- Sena灭火范围半径
                HeatStructureInCapsule(position - Vec3(0, radius, 0),
                                       position + Vec3(0, radius, 0), radius,
                                       -100, -1)
            end
            if position and SENA_CONFIG.effect_path and frame %
                SENA_CONFIG.effect_interval == 0 then
                SpawnEffect(SENA_CONFIG.effect_path, position)
            end
        end
    end
    local aliceIds = BA_SortedNumericKeys(data.aliceTrackers) -- 按ID排序的Alice武器列表
    for index = 1, #aliceIds do -- 循环变量用于按确定范围遍历当前数据
        local deviceId = aliceIds[index] -- 当前Alice武器ID
        if DeviceExists(deviceId) then
            UpdateAliceEmpower(deviceId, frame)
        else
            data.aliceTrackers[deviceId] = nil
        end
    end
    for projectileId, _ in pairs(data.irohaMarkedMap) do
        if not NodeExists(projectileId) then
            data.irohaMarkedMap[projectileId] = nil
        end
    end
    for projectileId, _ in pairs(data.ibukiMarkedMap) do
        if not NodeExists(projectileId) then
            data.ibukiMarkedMap[projectileId] = nil
        end
    end
    Character_UpdateKarinTrackers(frame)
    Character_UpdateHints(frame)
end
local function Character_OnWeaponFired(teamId, saveName, weaponId, projectileId,
                                       projectileIdFrom) -- 处理角色联动射弹标记与二级射弹继承
    if not projectileId or projectileId <= 0 then return end
    local projectileSaveName = GetNodeProjectileSaveName(projectileId) -- 本次实际生成射弹SaveName
    if ShouldMarkProjectile_Iroha(projectileSaveName) and
        HasDeviceInTeam(teamId, IROHA_CONFIG.ibuki_save) then
        MarkProjectile_Iroha(projectileId, weaponId, teamId)
    end
    if ShouldMarkProjectile_Ibuki(projectileSaveName) then
        MarkProjectile_Ibuki(projectileId, weaponId, teamId)
    end
    if projectileIdFrom and projectileIdFrom ~= 0 then
        local irohaParent = data.irohaMarkedMap[projectileIdFrom] -- Iroha父射弹标记记录
        if irohaParent then
            MarkProjectile_Iroha(projectileId, irohaParent.weaponId,
                                 irohaParent.teamId)
        end
        local ibukiParent = data.ibukiMarkedMap[projectileIdFrom] -- Ibuki父射弹标记记录
        if ibukiParent then
            MarkProjectile_Ibuki(projectileId, ibukiParent.weaponId,
                                 ibukiParent.teamId, ibukiParent.weaponX)
        end
    end
end
function HandleAllHits(pos, projectileId, projectileTeamId, targetSaveName) -- 统一处理Iroha Ibuki Alice Karin的射弹命中技能
    if not projectileId or projectileId <= 0 then return end
    if data.irohaMarkedMap[projectileId] then
        OnMarkedHit_Iroha(pos, projectileTeamId, projectileId)
    end
    if data.ibukiMarkedMap[projectileId] then
        OnMarkedHit_Ibuki(pos, projectileTeamId, projectileId)
    end
    local projectileSaveName = GetNodeProjectileSaveName(projectileId) -- 当前命中射弹SaveName
    if data.aliceWeaponMap[projectileId] or projectileSaveName ==
        ALICE_CONFIG.bullet_type then
        OnAliceBulletHit(pos, projectileTeamId, projectileId)
    end
    if projectileSaveName == SNIPER_CONFIG.trigger_projectile then
        TriggerSniper(pos, projectileTeamId, projectileId)
    end
end
local function Character_ResetLocalState() -- 清理全部角色技能本地UI和Karin辅助表现
    Character_ClearDynamicUI(IrohaHintUIId)
    IrohaHintUIId = nil
    Character_ClearDynamicUI(IbukiHintUIId)
    IbukiHintUIId = nil
    Character_ClearDynamicUI(KayokoHintUIId)
    KayokoHintUIId = nil
    Character_ClearDynamicUI(SeiaHintUIId)
    SeiaHintUIId = nil
    Character_ClearDynamicUI(SelectedWeaponUIId)
    SelectedWeaponUIId = nil
    for projectileId, _ in pairs(KarinLocalTrackers) do
        Karin_ClearLocalTracker(projectileId)
    end
    KarinLocalTrackers = {}
end
local function Character_ResetSharedState() -- 清空全部角色技能共享战斗状态
    data.irohaMarkedMap = {}
    data.ibukiMarkedMap = {}
    data.karinSniperTargets = {}
    data.costFreeze = {}
    data.seiaTrackers = {}
    data.senaTrackers = {}
    data.aliceTrackers = {}
    data.aliceWeaponMap = {}
end

-- ==================== 十三、事件注册与日志 ====================
RegisterEventHandler("Load",
                     function(gameStart) -- 初始化新战斗或恢复中途加入的角色技能状态
    if gameStart then Character_ResetSharedState() end
    data.irohaMarkedMap = data.irohaMarkedMap or {}
    data.ibukiMarkedMap = data.ibukiMarkedMap or {}
    data.karinSniperTargets = data.karinSniperTargets or {}
    data.costFreeze = data.costFreeze or {}
    data.seiaTrackers = data.seiaTrackers or {}
    data.senaTrackers = data.senaTrackers or {}
    data.aliceTrackers = data.aliceTrackers or {}
    data.aliceWeaponMap = data.aliceWeaponMap or {}
    Character_ResetLocalState()
end)
RegisterEventHandler("OnRestart",
                     function() -- 战斗重开时重置全部角色技能状态
    Character_ResetLocalState()
    Character_ResetSharedState()
end)
RegisterEventHandler("Update", Character_UpdateShared)
RegisterEventHandler("OnWeaponFired", Character_OnWeaponFired)
RegisterEventHandler("OnDeviceHit",
                     function(teamId, deviceId, saveName, newHealth,
                              projectileId, projectileTeamId, pos,
                              reflectedByEnemy) -- 射弹命中装置时处理冻结和角色命中技能
    local projectileSaveName = GetNodeProjectileSaveName(projectileId) -- 当前命中射弹SaveName
    if projectileSaveName == KAYOKO_CONFIG.bullet_type then
        ApplyCostFreeze(teamId, data.lastPhysicsFrame or 0)
    end
    HandleAllHits(pos, projectileId, projectileTeamId, saveName)
end)
RegisterEventHandler("OnLinkHit",
                     function(nodeA, nodeB, objectId, objectTeamId,
                              objectSaveName, damage, pos, reflectedByEnemy) -- 射弹命中结构时处理冻结和角色命中技能
    if objectSaveName == KAYOKO_CONFIG.bullet_type then
        local targetTeamId = NodeTeam(nodeA) -- 被命中结构所属队伍ID
        if targetTeamId <= 0 then targetTeamId = NodeTeam(nodeB) end
        if targetTeamId > 0 then
            ApplyCostFreeze(targetTeamId, data.lastPhysicsFrame or 0)
        end
    end
    HandleAllHits(pos, objectId, objectTeamId, objectSaveName)
end)
RegisterEventHandler("OnTerrainHit",
                     function(terrainId, damage, projectileId,
                              projectileSaveName, surfaceType, pos, normal,
                              reflectedByEnemy) -- 射弹命中地形时处理角色命中技能
    local projectileTeamId =
        NodeExists(projectileId) and NodeTeam(projectileId) or 0 -- 当前射弹所属队伍ID
    HandleAllHits(pos, projectileId, projectileTeamId, projectileSaveName)
end)
RegisterEventHandler("OnExecuteProjectileAction",
                     function(nodeId, saveName, pos, normal, hitType, hitTeamId,
                              hitSaveName) -- 射弹动作执行时处理射弹互撞类角色技能
    local projectileTeamId = NodeExists(nodeId) and NodeTeam(nodeId) or 0 -- 当前主动射弹所属队伍ID
    HandleAllHits(pos, nodeId, projectileTeamId, hitSaveName)
end)
RegisterEventHandler("OnProjectileDestroyed",
                     function(nodeId, teamId, saveName, structureIdHit,
                              destroyType) -- 射弹销毁时清理角色技能射弹追踪
    data.irohaMarkedMap[nodeId] = nil
    data.ibukiMarkedMap[nodeId] = nil
    data.aliceWeaponMap[nodeId] = nil
    if data.karinSniperTargets[nodeId] then
        data.karinSniperTargets[nodeId] = nil
        Karin_ClearLocalTracker(nodeId)
    end
    if saveName == SEIA_CONFIG.bullet_type then
        local seiaTeamIds = BA_SortedNumericKeys(data.seiaTrackers) -- 按队伍ID排序的Seia共享状态列表
        for index = 1, #seiaTeamIds do -- 循环变量用于按确定顺序匹配技能射弹
            local seiaTeamId = seiaTeamIds[index] -- 当前检查的Seia队伍ID
            local info = data.seiaTrackers[seiaTeamId] -- 当前队伍Seia共享状态
            if info and info.bulletId == nodeId then
                info.bulletId = nil
                DeactivateSeiaEffect(seiaTeamId, info, false)
                break
            end
        end
    end
end)
RegisterEventHandler("OnDeviceCompleted",
                     function(teamId, deviceId, saveName) -- Alice建造完成后建立初始蓄力追踪状态
    if saveName == "Alice" and not data.aliceTrackers[deviceId] then
        data.aliceTrackers[deviceId] = {
            teamId = teamId,
            stacks = 0,
            lastShotFrame = data.lastPhysicsFrame or 0,
            firingUntilFrame = 0
        }
    end
end)
RegisterEventHandler("OnDeviceCreated",
                     function(teamId, deviceId, saveName, nodeA, nodeB, t,
                              upgradedId) -- 角色武器升级创建新ID时迁移旧状态
    if upgradedId and upgradedId > 0 then
        BA_MigrateTrackerData(upgradedId, deviceId)
    end
end)
RegisterEventHandler("OnDeviceMoved",
                     function(teamId, deviceId, temporaryDeviceId, saveName) -- 角色武器移动完成后迁移临时设备状态
    if BA_CHARACTER_WHITELIST[saveName] then
        BA_MigrateTrackerData(temporaryDeviceId, deviceId)
    end
end)
RegisterEventHandler("OnDeviceTeamUpdated",
                     function(oldTeamId, newTeamId, deviceId, saveName) -- 角色武器换队后迁移技能归属而不销毁装置
    local aliceInfo = data.aliceTrackers[deviceId] -- 当前Alice状态记录
    if aliceInfo then aliceInfo.teamId = newTeamId end
    local senaInfo = data.senaTrackers[deviceId] -- 当前Sena状态记录
    if senaInfo then senaInfo.teamId = newTeamId end
    local oldSeiaInfo = data.seiaTrackers[oldTeamId] -- 旧队伍Seia状态记录
    if oldSeiaInfo and oldSeiaInfo.weaponId == deviceId then
        local remainingFrames = math.max(0, oldSeiaInfo.expireFrame -
                                             (data.lastPhysicsFrame or 0)) -- Seia换队时剩余持续帧数
        local migratingBulletId = oldSeiaInfo.bulletId -- Seia换队时需要延续追踪的技能射弹ID
        DeactivateSeiaEffect(oldTeamId, oldSeiaInfo, false)
        if remainingFrames > 0 and newTeamId and newTeamId > 0 then
            local destinationInfo = data.seiaTrackers[newTeamId] -- 新队伍原有的Seia共享状态
            if destinationInfo and destinationInfo.active then
                DeactivateSeiaEffect(newTeamId, destinationInfo)
            end
            data.seiaTrackers[newTeamId] = {
                weaponId = deviceId,
                bulletId = migratingBulletId,
                active = true,
                expireFrame = (data.lastPhysicsFrame or 0) + remainingFrames,
                startFrame = data.lastPhysicsFrame or 0
            }
            teamaaddbcostrate(newTeamId, SEIA_CONFIG.cost_rate_bonus)
        end
    end
end)
RegisterEventHandler("OnDeviceDestroyed",
                     function(teamId, deviceId, saveName, nodeA, nodeB, t) -- 角色武器摧毁时清理关联状态
    BA_CleanupTracker(deviceId)
end)
RegisterEventHandler("OnDeviceDeleted",
                     function(teamId, deviceId, saveName, nodeA, nodeB, t) -- 角色武器删除时清理关联状态
    BA_CleanupTracker(deviceId)
end)
Log("Blue Archive:RegisterBA_Characters")
