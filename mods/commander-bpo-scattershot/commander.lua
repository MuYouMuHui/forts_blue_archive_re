dofile("scripts/forts.lua")

Faction = "BPO"
StringGroup = "Scattershot"

DescPassive =
{
	"BurstIncrease",
}

DescActive =
{
	"DeviationDecrease",
	"TrajectoryPreview",
	"SnipersTwoShot",
	"Cannon20mm",
}

CommanderActivationDuration = 22

GaugeDamageHitpoints = 27000
GaugeAttackHitpoints = 45000

if MarkDevicesOnActive then
	WeaponsToMark =
	{
	"Hibiki",
	"Rei",
	"machinegun",
	"minigun",
	"sniper",
	"sniper2",
	"Alice",
	"Ayane",
	"Azusa",
	"Hanako",
	"Hare",
	"Hina",
	"Hina2",
	"Hinata",
	"Hoshino",
	"Ibuki",
	"Iori",
	"Iroha",
	"Iroha2",
	"Junko",
	"Karin",
	"Kayoko",
	"Midori",
	"Mika",
	"Momoi",
	"Mutsuki",
    "Nagisa",
	"Sena",
	"Serika",
	"Serika2",
	"Shiroko",
	"Suzumi",
	"Miyako",
	"Saki",
	"Niko",
	"Kurumi",
	"Otogi",
	"Nozomi",
	"Maki",
	"Koharu",
	"MomoiM",
	"MidoriM",
	"SerikaS",
	"HoshinoA",
	"HoshinoS",
	"Yuzu",
	"YuzuM",
	"AliceA",
	"Hiyori",
	"HiyoriS",
	}

	MarkDevicesOnActive(WeaponsToMark, path .. "/effects/focus_icon.lua")
end

TrajectoryPreviewExclude = {}

--------------------------------------------------------------------
-- 载体武器的伤害弹链:预览模拟伤害弹而非慢速载体弹。
-- 这些武器(MinFireSpeed≈1)先发射慢速隐形载体,载体在炮口附近按
-- Age 触发器抛出真正的高速伤害弹;伤害弹继承瞄准方向、以链速飞行,
-- 起点约在炮口(载体仅以速度 1 爬行数像素,偏移可忽略)。
-- 链数据取自 BA mod 的 projectile_list.lua 各载体触发器(Type/Speed
-- 已逐一核对)。天降系(渚/日向/咲/望/花凛)预览到标记弹落点,
-- 天降垂直段不画,属信息取舍。
-- 本链只为两类武器而写:①载体武器(预览伤害弹而非载体);②需要强制
-- 直线预览的弹体(导弹类 g 置 0)。**直接发射的抛物线武器不要写进来**
-- (如响 Hibiki,力度 1000~5400 可调),链会把初速改写成固定链速,
-- 预览反而偏离真实弹道。
--------------------------------------------------------------------
ScattershotPreviewChains =
{
	Otogi   = { ammo = "BA_Otogi2",   speed = 8000 },
	Hanako  = { ammo = "BA_Hanako_1", speed = 9000 },  -- Gravity=900,轻微下垂
	Azusa   = { ammo = "BA_Azusa2",   speed = 10000 },
	Karin   = { ammo = "BA_Karin2",   speed = 10000 },
	Junko   = { ammo = "BA_Junko2",   speed = 10000 },
	Midori  = { ammo = "BA_Midori_s", speed = 8000 },
	Ibuki   = { ammo = "BA_Ibuki2",   speed = 8000 },
	Kurumi  = { ammo = "BA_Kurumi2",  speed = 8000 },
	Nozomi  = { ammo = "BA_Nozomi2",  speed = 8000 },
	Nagisa  = { ammo = "BA_Nagisa2",  speed = 10000 },
	Hinata  = { ammo = "BA_Hinata2",  speed = 10000 },
	Saki    = { ammo = "BA_Saki2",   speed = 10000 },
	Niko    = { ammo = "BA_Niko2",    speed = 8000 },
	Mika    = { ammo = "BA_Mika_s",   speed = 8000 },
	Iori    = { ammo = "BA_Iori2",   speed = 8000 },
	Hoshino = { ammo = "BA_Hoshino2", speed = 8000 },
	Kayoko  = { ammo = "BA_Kayoko2",  speed = 10000 },
	Maki    = { ammo = "BA_Maki3R",   speed = 6000 },
	Hare    = { ammo = "BA_HareA",   speed = 8000 }, 
	Reisa   = { ammo = "BA_Reisa2",  speed = 8000 },-- 追踪导弹,直线近似
	Momoi  = { ammo = "BA_Momoi_s", speed = 8000 },
	MomoiM  = { ammo = "BA_Momoi1M_s", speed = 8000 },
	MidoriM  = { ammo = "BA_MidoriM_s", speed = 8000 },
	Miyako  = { ammo = "BA_Miyako2", speed = 8000 },
	Miyu  = { ammo = "BA_Miyu2", speed = 8000 },
	HoshinoA = { ammo = "BA_HoshinoA_Shell", speed = 10000},
	AliceA = { ammo = "BA_AliceA_Laser", speed = 10000}
}

--------------------------------------------------------------------
-- 事件处理器必须显式定义:当前引擎版本(1.38.2)对指挥官脚本里
-- 未定义的事件处理器分派时会走回退链无限递归(stack overflow)。
-- 指挥官环境访问不到 Projectiles/Weapons 全局表,BA 武器的弹数
-- 强化与精准模式实现在集合 Mod 的 weapons/projectile_list.lua 与
-- weapons/weapon_list.lua 里(被激活 Mod 的特殊文件,加载 pass 执行)。
--------------------------------------------------------------------
function Load(gameStart) end
function OnActivation(active) end
function OnUpdate(timeDelta) end
function OnDeviceTeamUpdated(oldTeamId, newTeamId, deviceId, saveName) end
function OnDeviceCompleted(deviceTeamId, deviceId, saveName) end
function OnDeviceCreated(teamId, deviceId, saveName, nodeA, nodeB, t, upgradedId) end
function OnDeviceDestroyed(deviceTeamId, deviceId, saveName, nodeA, nodeB, t) end
function OnDeviceDeleted(deviceTeamId, deviceId, saveName, nodeA, nodeB, t) end
function OnDeviceHit(deviceTeamId, deviceId, saveName, newHealth, projectileNodeId, projectileTeamId, pos)
	-- 记录 Iroha 弹体命中装置的坐标,用于核对预览终点
	if IROHA_PROBE then
		pcall(Log, string.format(
			"[IrohaHit] device save=%s id=%d pos=%s projectileNode=%s",
			tostring(saveName), deviceId,
			pos and string.format("(%.0f,%.0f)", pos.x, pos.y) or "nil",
			tostring(projectileNodeId)))
	end
end
function OnLinkHit(nodeIdA, nodeIdB, sourceId, sourceTeamId, sourceSaveName, damage, pos)
	-- 记录 Iroha 弹体命中结构的坐标
	if IROHA_PROBE then
		pcall(Log, string.format(
			"[IrohaHit] link save=%s nodeA=%s nodeB=%s pos=%s",
			tostring(sourceSaveName), tostring(nodeIdA), tostring(nodeIdB),
			pos and string.format("(%.0f,%.0f)", pos.x, pos.y) or "nil"))
	end
end
function OnProjectileDestroyed(projectileNodeId, weaponTeamId, saveName, structureIdHit, destroyType)
	-- 只记录 Iroha 弹体的销毁事件(纯 ASCII),采样输出由 Update 负责
	if IROHA_PROBE and (saveName == "BA_Iroha" or saveName == "BA_Iroha2" or saveName == "BA_Iroha3") then
		pcall(Log, string.format(
			"[IrohaGone] save=%s nodeId=%d team=%s hitStructure=%s destroyType=%s",
			tostring(saveName), projectileNodeId, tostring(weaponTeamId),
			tostring(structureIdHit), tostring(destroyType)))
	end
end
function OnWeaponFired(weaponTeamId, saveName, weaponId, projectileNodeId, projectileNodeIdFrom)
	pcall(IrohaNoteWeaponFired, saveName, projectileNodeId)
end
function OnWeaponFiredEnd(weaponTeamId, saveName, weaponId) end

function ReactorPositions(sideId)
	local reactorPositions = {}
	local count = GetDeviceCountSide(sideId)
	for i = 0, count - 1 do
		local id = GetDeviceIdSide(sideId, i)
		if GetDeviceType(id) == "reactor" then
			table.insert(reactorPositions, GetDevicePosition(id))
		end
	end
	return reactorPositions
end

function Update()
	pcall(IrohaShellTrackUpdate, data.updateDelta)
	if not data.TrajectorySteps and teamId%MAX_SIDES == GetLocalTeamId()%MAX_SIDES then
		local team1reactors = ReactorPositions(TEAM_1)
		local team2reactors = ReactorPositions(TEAM_2)

		local minDist = 1e11
		for i = 1,#team1reactors do
			for j = 1,#team2reactors do
				local dist = Vec3Dist(team1reactors[i], team2reactors[j])
				if dist < minDist then
					minDist = dist
				end
			end
		end

		data.TrajectorySteps = 0.66*(minDist / 100)
	end
end

--------------------------------------------------------------------
-- 伊吕波 Iroha 专用弹道预览
--
-- 为什么单独开一个函数:通用预览用的是解析抛物线 y = 0.5·g·t²,它建立在
-- "无阻力"的前提上,而 Iroha 的弹体在这两点上与解析解不符:
--   1) Gravity = 0 读出来分不清"真的为零"还是"没这个字段"。原版迫击炮
--      (mortar / mortar2)根本没有 Gravity 字段,靠 ProjectileType 的默认
--      重力下落;而 GetProjectileParamInt 对缺失字段返回默认值 0,于是
--      Iroha 的预览被画成一条不下坠的直线,实弹却在持续下坠
--      —— 这就是"预览比实弹轻"的主因。
--   2) ProjectileMass = 20000、ProjectileDrag = 2 的"重弹"配置,说明它
--      是刻意为"沉、慢、下坠明显"调的;实测若仍有偏差,可在此函数顶部
--      单独调参,不会影响其它武器。
--
-- 本函数用离散步进(半隐式欧拉)重现"沉"的手感:
--     pos += vel * dt                 先用当前速度推进
--     vel.y += SIGN * gravity * dt    再加重力(y 增大为下,SIGN 见下方常量)
--     vel *= (1 - drag * dt)          再衰减速度,水平与垂直同时减速
-- 所有可调参数集中在下面 IROHA_PREVIEW_* 常量里。
--------------------------------------------------------------------

-- 需要走专用弹道的武器存档名(升级后存档名会变成 Iroha2)
IROHA_PREVIEW_SAVES = { Iroha = true, Iroha2 = true }

-- 【关键可调项】兜底重力:当"弹体自身没有有效重力"且"类型重力也读不到/
-- 为 0"时才使用这个值。正常情况下引擎会给出该 ProjectileType 的默认重力
-- (原版迫击炮 mortar/mortar2 根本没写 Gravity 字段,就是靠类型重力下落的),
-- 所以这里通常用不上,留作最后保险。
IROHA_PREVIEW_GRAVITY_FALLBACK = 900

-- 【关键可调项】炮口初速倍率。预览以 GetFireVel 为准;若实测发现弹体
-- 出膛速度比预览慢(看起来更慢更沉),把这个值调小(如 0.5)。
IROHA_PREVIEW_SPEED_MULT = 1.0

-- 【关键可调项】重力方向符号。
-- 实测 15 发弹体的出膛 vy 全为负数(-732 ~ -2538),而玩家是朝上瞄准射击的,
-- 故 vy 为负 = 朝上 => y 增大方向为"下",重力在数值上取正号。
-- 预览循环用 v.y = v.y + SIGN * gravity * dt。
-- 若弧线方向仍然相反,把这里改成 -1 即可(其余逻辑不用动)。
IROHA_PREVIEW_GRAVITY_SIGN = 1

-- 【已实测校准】阻力换算系数。
-- 引擎给的 ProjectileDrag 不是"每秒衰减率":BA_Iroha2 的 ProjectileDrag = 2。
-- 用两轮共 26 发实弹(出膛点+出膛速度+命中点,全部来自游戏日志)做分档拟合:
--     线性阻力 v *= (1 - k*dt)   -> 全样本 RMS 31    (模型正确)
--     二次阻力 v *= (1 - k*|v|*dt) -> 全样本 RMS 644 (模型错误,排除)
-- 且平缓组(<30 度, 18 发)最优 k=0.118、陡峭组(>=30 度, 8 发)最优 k=0.108,
-- 两组只差 9%,说明单一的线性阻力率可以同时描述平射与高抛。
-- 全样本最优 k = 0.110。之前误用 0.137(偏大 25%),导致高抛时减速过多、
-- 预览落点偏近(陡峭组平均偏差 +382 单位);改用 0.110 后降到 +12 单位。
-- 故:有效衰减率 = ProjectileDrag * IROHA_PREVIEW_DRAG_SCALE = 2 * 0.055
IROHA_PREVIEW_DRAG_SCALE = 0.055

-- 读不到 ProjectileDrag 字段时直接使用的有效衰减率(同上,0.110/秒)
IROHA_PREVIEW_DRAG_FALLBACK = 0.110

-- 物理步长(秒)与单帧最大步数(限制预览开销)
IROHA_PREVIEW_DT = 0.03
IROHA_PREVIEW_MAX_STEPS = 1200

-- 没有 MaxAge 字段时的预览时长上限(秒)。实测这些弹体都是"命中才消失",
-- 最大飞行时间约 3 秒;给足余量即可,射线检测会先一步结束弹道。
IROHA_PREVIEW_MAX_TIME = 20

-- 弹体 MaxAge 的时间单位换算(1 = 按秒;若引擎按帧计则改成 FrameRate)
IROHA_PREVIEW_MAXAGE_PER_SECOND = 1

-- 排查开关:已校准完成,默认关闭(开启后每 120 次预览打一行参数)
IROHA_PREVIEW_LOGGING = false

--------------------------------------------------------------------
-- 实弹弹道记录器(仅排查用,不改变任何游戏行为)
--
-- 目的:把"引擎到底怎么让这颗弹飞"测出来,而不是继续猜模型。
-- 每物理帧记录一次 t / |v| / vx / vy / x / y,弹体消失或满 30 帧时
-- 输出一段纯 ASCII 日志:
--
--   [IrohaShell] save=BA_Iroha2 frames=30 flight=0.483s
--   [IrohaShell]   dx=0 dy=0 |v|=5745.0 vx=5745.0 vy=0.0
--   [IrohaShell]   dx=96 dy=-1 |v|=5730.2 vx=5740.0 vy=-10.3
--   ...
--
-- 从这段曲线可以直接读出两个关键量,不用再猜:
--   * 速度衰减: |v| 逐帧掉多少 -> 阻力的真实算法(线性/指数、量纲)
--   * 竖直加速度: vy 逐帧变化量 / 帧间隔 -> 真实重力
-- 另有 [IrohaHit] 记录命中点坐标,用来核对预览终点。
-- 全部输出用 ASCII,避免日志乱码。
--------------------------------------------------------------------
-- 排查开关:已用两轮 26 发实弹校准完成,默认关闭(关掉后零开销、零日志)。
-- 需要重新校准时改成 true,进游戏开几炮即可在日志里看到
-- [IrohaFired](出膛状态,含出膛仰角 elev 与预览终点 previewEnd)
-- 与 [IrohaHit](命中点) 两组纯 ASCII 数据。
IROHA_PROBE = false

-- 每条记录最多采样多少帧(60fps 下 30 帧 = 0.5 秒,足够看出斜率)
IROHA_PROBE_MAX_FRAMES = 30

local function IrohaRecord(x, y)
	if data.IrohaProbeList == nil then
		data.IrohaProbeList = {}
	end
	local id = #data.IrohaProbeList + 1
	data.IrohaProbeList[id] = { x = x, y = y }
	return id
end

local function IrohaProbeFlush(rec, tag)
	local list = data.IrohaProbeList
	if list then
		for i = 1, #list do
			if list[i] == rec then
				list[i] = list[#list]
				list[#list] = nil
				break
			end
		end
	end

	local n = rec.n or 0
	local dt = (data.updateDelta and data.updateDelta > 0) and data.updateDelta or (1 / 60)
	Log(string.format("[IrohaShell] save=%s tag=%s frames=%d flight=%.3fs",
	                  tostring(rec.saveName), tostring(tag), n, n * dt))

	local limit = n
	if limit > 6 then
		limit = 6
	end
	for i = 1, limit do
		local px = rec.x[i] - rec.x1
		local py = rec.y[i] - rec.y1
		Log(string.format(
			"[IrohaShell]   t=%.3f dx=%.1f dy=%.1f |v|=%.1f vx=%.1f vy=%.1f",
			i * dt, px, py, rec.sp[i], rec.vx[i], rec.vy[i]))
	end
	if n > 6 then
		Log(string.format(
			"[IrohaShell]   last t=%.3f dx=%.1f dy=%.1f |v|=%.1f vx=%.1f vy=%.1f",
			n * dt, rec.x[n] - rec.x1, rec.y[n] - rec.y1, rec.sp[n], rec.vx[n],
			rec.vy[n]))
	end
end

-- 由具名函数 OnWeaponFired 调用:登记候选弹体,并立刻验证 node 是否有效
function IrohaNoteWeaponFired(saveName, projectileNodeId)
	if not IROHA_PROBE then
		return
	end
	if saveName ~= "Iroha" and saveName ~= "Iroha2" then
		return
	end
	if not projectileNodeId or projectileNodeId <= 0 then
		Log(string.format("[IrohaFired] weapon=%s nodeId=%s (invalid)",
		                  tostring(saveName), tostring(projectileNodeId)))
		return
	end

	local exists = NodeExists(projectileNodeId)
	local pos = exists and NodePosition(projectileNodeId) or nil
	local vel = exists and NodeVelocity(projectileNodeId) or nil
	local speed = 0
	local elevDeg = 0
	if vel then
		speed = math.sqrt(vel.x * vel.x + vel.y * vel.y)
		-- 出膛仰角:y 增大为下,故 vy 为负表示朝上 => 仰角 = atan2(-vy, |vx|)
		if speed > 0.001 then
			elevDeg = math.deg(math.atan(-vel.y, math.abs(vel.x)))
		end
	end

	-- 带上"预览此刻算出的终点",这样日志里可以直接对比 预览终点 vs 实测命中点
	local pv = data.IrohaPreviewEndpoint
	local pvText = "nil"
	if pv then
		pvText = string.format("(%.0f,%.0f)", pv.x, pv.y)
	end

	Log(string.format(
		"[IrohaFired] weapon=%s nodeId=%d exists=%s pos=%s vel=%s |v|=%.1f elev=%.1fdeg previewEnd=%s",
		tostring(saveName), projectileNodeId, tostring(exists),
		pos and string.format("(%.0f,%.0f)", pos.x, pos.y) or "nil",
		vel and string.format("(%.1f,%.1f)", vel.x, vel.y) or "nil", speed,
		elevDeg, pvText))

	if not exists then
		return
	end

	local rec = { nodeId = projectileNodeId, saveName = saveName, n = 0 }
	rec.trackId = IrohaRecord(rec)
end

-- 由具名函数 Update 调用:每个物理帧采样一次
function IrohaShellTrackUpdate(timeDelta)
	if not IROHA_PROBE then
		return
	end
	local list = data.IrohaProbeList
	if not list then
		return
	end
	for i = #list, 1, -1 do
		local rec = list[i]
		if not NodeExists(rec.nodeId) then
			if rec.n > 0 then
				IrohaProbeFlush(rec, "destroyed")
			else
				list[i] = list[#list]
				list[#list] = nil
			end
		elseif rec.n >= IROHA_PROBE_MAX_FRAMES then
			IrohaProbeFlush(rec, "timeout")
		else
			local pos = NodePosition(rec.nodeId)
			local vel = NodeVelocity(rec.nodeId)
			if pos and vel then
				local n = rec.n + 1
				rec.n = n
				rec.x[n] = pos.x
				rec.y[n] = pos.y
				rec.vx[n] = vel.x
				rec.vy[n] = vel.y
				rec.sp[n] = math.sqrt(vel.x * vel.x + vel.y * vel.y)
				if n == 1 then
					rec.x1 = pos.x
					rec.y1 = pos.y
				end
			end
		end
	end
end

function IrohaPreviewTrajectory(deviceId, deviceTeamId, aimVel, hardpointPos)
	if not hardpointPos then
		ClearTrajectory()
		return
	end

	local projectileSaveName = GetWeaponAmmo(deviceId)
	if not projectileSaveName then
		ClearTrajectory()
		return
	end

	local team = GetLocalTeamId()

	-- 重力:实弹用引擎给的类型重力(实测 981)。
	-- 弹体自身 Gravity 字段读到 0 无法区分"显式为零"与"没写",而实测实弹
	-- 明显在自由落体,所以 0 一律视为"没有有效值",回落到类型重力。
	local gravity = 0
	local okG, ownG = pcall(GetProjectileParamInt, projectileSaveName, team, "Gravity", 0)
	if okG and type(ownG) == "number" and ownG > 0 then
		gravity = ownG
	else
		local okT, typeG = pcall(GetProjectileTypeGravity, projectileSaveName, team)
		if okT and type(typeG) == "number" and typeG > 0 then
			gravity = typeG
		else
			gravity = IROHA_PREVIEW_GRAVITY_FALLBACK
		end
	end

	-- 阻力:引擎的 ProjectileDrag 不是"每秒衰减率"。
	-- 实测 14 发(见 IROHA_PREVIEW_DRAG_SCALE 注释)反解出的有效衰减率为
	-- 0.137/秒,而引擎给该弹体的 ProjectileDrag = 2,故换算系数 0.0685。
	local drag = IROHA_PREVIEW_DRAG_FALLBACK
	local okD, ownD = pcall(GetProjectileParamInt, projectileSaveName, team, "ProjectileDrag", 0)
	if not (okD and type(ownD) == "number") then
		okD, ownD = pcall(GetProjectileParamFloat, projectileSaveName, team, "ProjectileDrag", 0)
	end
	if okD and type(ownD) == "number" and ownD > 0 then
		drag = ownD * IROHA_PREVIEW_DRAG_SCALE
	end

	-- 寿命:实测这些弹体都是"命中才消失"(destroyType=5/6),没有一发是到
	-- 寿命消失的,所以预览不该拿 MaxAge 去截断弹道——交给射线检测决定终点。
	-- 这里仍读一次用于调试输出,并保留一个宽松上限防止死循环。
	local maxAge = IROHA_PREVIEW_MAX_TIME
	local okA, ownA = pcall(GetProjectileParamInt, projectileSaveName, team, "MaxAge", 0)
	if okA and type(ownA) == "number" and ownA > 0 then
		maxAge = ownA / IROHA_PREVIEW_MAXAGE_PER_SECOND
	end
	if maxAge < 1 then
		maxAge = IROHA_PREVIEW_MAX_TIME
	end

	local dt = IROHA_PREVIEW_DT
	local maxSteps = math.floor(maxAge / dt) + 1
	if maxSteps > IROHA_PREVIEW_MAX_STEPS then
		dt = maxAge / IROHA_PREVIEW_MAX_STEPS
		maxSteps = IROHA_PREVIEW_MAX_STEPS
	end
	if maxSteps < 1 then
		maxSteps = 1
	end

	-- 让脚本/日志能看到本次预览用的参数,便于对着实弹微调
	data.IrohaPreviewDebug = {
		ammo = projectileSaveName,
		gravity = gravity,
		drag = drag,
		maxAge = maxAge,
		dt = dt,
		steps = maxSteps,
		speed = math.sqrt(aimVel.x * aimVel.x + aimVel.y * aimVel.y)
	}

	-- 限频日志:每 120 次预览打印一行,进游戏瞄一下即可看到实际参数。
	-- 排查完把 IROHA_PREVIEW_LOGGING 改成 false 即可关闭。
	if IROHA_PREVIEW_LOGGING then
		data.IrohaPreviewLogCount = (data.IrohaPreviewLogCount or 0) + 1
		if data.IrohaPreviewLogCount % 120 == 1 then
			Log(string.format(
				"[IrohaPreview] ammo=%s g=%.1f drag=%.3f maxAge=%.2f steps=%d dt=%.4f speed=%.1f viewScale=%s",
				tostring(projectileSaveName), gravity, drag, maxAge, maxSteps, dt,
				data.IrohaPreviewDebug.speed, tostring(IROHA_PREVIEW_SPEED_MULT)))
		end
	end

	local px, py = hardpointPos.x, hardpointPos.y
	local vx = aimVel.x * IROHA_PREVIEW_SPEED_MULT
	local vy = aimVel.y * IROHA_PREVIEW_SPEED_MULT

	local rayNothing = RAY_HIT_NOTHING or 0
	local rayFlags = RAY_EXCLUDE_CONSTRUCTION or 0

	if data.trajectory == nil then
		data.trajectory = {}
	end
	local index = 1

	for _ = 1, maxSteps do
		-- 1) 先用当前速度推进位置
		local nx = px + vx * dt
		local ny = py + vy * dt

		-- 2) 再更新速度:重力 + 阻力(两个分量同时衰减)
		-- 符号由 IROHA_PREVIEW_GRAVITY_SIGN 决定(y 增大向下 => 取 +1)
		vy = vy + IROHA_PREVIEW_GRAVITY_SIGN * gravity * dt
		if drag > 0 then
			local damp = 1 - drag * dt
			if damp < 0 then damp = 0 end
			vx = vx * damp
			vy = vy * damp
		end

		local dir = Vec3(nx - px, ny - py)
		Vec3Unit(dir)

		-- 射线检测:打中地形/结构就在命中点收尾(前几段跳过,避免撞到自己)
		local stopHere = false
		if index > 3 then
			local okRay, hitType
			if CastRayFromDevice then
				okRay, hitType = pcall(CastRayFromDevice, deviceId, Vec3(px, py), Vec3(nx, ny), rayFlags, 0)
			else
				okRay, hitType = pcall(CastRay, Vec3(px, py), Vec3(nx, ny), rayFlags, 0)
			end
			if okRay and hitType ~= nil and hitType ~= rayNothing then
				local okPos, hitPos = pcall(GetRayHitPosition)
				if okPos and hitPos then
					nx = hitPos.x
					ny = hitPos.y
					stopHere = true
				end
			end
		end

		local ePos = Vec3(nx, ny)
		local e = data.trajectory[index]
		if not e or not SetEffectPosition(e, ePos) then
			e = SpawnEffect("effects/dash_bold.lua", ePos)
			data.trajectory[index] = e
		else
			SetEffectDirection(e, dir)
			AddToEffectLifeSpan(e, data.updateDelta / 4)
		end
		index = index + 1

		px = nx
		py = ny
		if stopHere then
			break
		end
	end

	-- 记下本帧预览算出的终点,供开火日志对比"预览终点 vs 实测命中点"
	data.IrohaPreviewEndpoint = { x = px, y = py }

	ClearTrajectory(index)
end

function OnDraw()
	if GetLocalTeamId()%MAX_SIDES ~= teamId then
		return
	end

	local id = GetLocalSelectedDeviceId()
	if id > 0 and IsCommanderActive(teamId) and IsDeviceFullyBuilt(id) and GetMouseAiming() and not TrajectoryPreviewExclude[GetDeviceType(id)] then
		local projSaveName = GetWeaponSelectedAmmo(id)
		if GetProjectileParamBool(projSaveName, teamId, "ScattershotNoTrajectory", false) then
			data.FireVel = {}
			ClearTrajectory()
			return
		end

		-- 激光等无弹道初速的武器拿不到 FireVel,直接不画预览
		local fireVel = GetFireVel(id)
		if not fireVel then
			ClearTrajectory()
			return
		end

		AddFireVel(fireVel)
		local vel = FilteredFireVel()
		-- 初速过小(如刚切换目标)或垂直朝上时,抛物线解会除零,跳过本帧
		if not vel or math.abs(vel.x) < 0.0001 then
			ClearTrajectory()
			return
		end

		-- ===== 伊吕波 Iroha 专用弹道(见文件上方 IrohaPreviewTrajectory) =====
		-- 只对 Iroha / Iroha2 生效,命中后立即返回,不改动下面通用流程。
		-- pcall 兜底:专用弹道出错时也不能影响别的武器预览。
		if IROHA_PREVIEW_SAVES[GetDeviceType(id)] then
			pcall(IrohaPreviewTrajectory, id, teamId, vel, GetWeaponHardpointPosition(id))
			return
		end

		local pos = GetWeaponHardpointPosition(id)
		local df = 100

		local projectileSaveName = GetWeaponAmmo(id)
		if not projectileSaveName then
			ClearTrajectory()
			return
		end

		-- 载体武器:预览伤害弹而非载体弹。链表按武器 SaveName 索引
		-- (GetDeviceType(id) 即武器存档名);方向=瞄准向量,速度=链速
		local chain = ScattershotPreviewChains[GetDeviceType(id)]
		if chain then
			projectileSaveName = chain.ammo
			local mag = math.sqrt(vel.x*vel.x + vel.y*vel.y)
			if chain.speed and mag > 0.001 then
				local s = chain.speed / mag
				vel = Vec3(vel.x*s, vel.y*s)
			end
		end

		local g = GetProjectileTypeGravity(projectileSaveName, GetLocalTeamId())
		-- 优先读射弹自身的 Gravity 字段(此处已是伤害弹):原版武器多数
		-- 未定义该字段,读取会返回这里的默认值(即类型重力),行为不变。
		-- 该接口已被创意工坊 3029076187 用于同目的,签名四参带默认值。
		local okG, ownG = pcall(GetProjectileParamInt, projectileSaveName, GetLocalTeamId(), "Gravity", g)
		if okG and type(ownG) == "number" then
			g = ownG
		end
		if chain then
			-- 链武器的伤害弹若是导弹类(靠推力飞行,无弹道重力),
			-- 按无重力直线预览(参考 FFA Patch 的处理,仅链武器生效)
			local okT, ptype = pcall(GetProjectileParamString, projectileSaveName, GetLocalTeamId(), "ProjectileType", "")
			if okT and ptype == "missile" then
				g = 0.00001
			end
		end
		if g == 0 then g = 0.00001 end
		local a = 0.5*g/(vel.x*vel.x)
		local dydx = vel.y/vel.x;
		local x = pos.x
		local y = pos.y
		local b = dydx - 2*a*x
		local c = y - (a*x*x + b*x)

		local i = pos.x
		local p1 = a*i*i + b*i + c

		if data.trajectory == nil then
			data.trajectory = {}
		end
		local index = 1
		local stepDist = 100

		if vel.x < 0 then
			stepDist = -stepDist
			df = -df
		end

		-- 射线检测:每段弹道做一次 Cast,打中地形/结构(含敌方要塞)就
		-- 在命中点收尾;CastRayFromDevice 是原版 AI 视线检测用的接口,
		-- 会排除射手自身;引擎没有时退回通用 CastRay
		local rayNothing = RAY_HIT_NOTHING or 0
		local rayFlags = RAY_EXCLUDE_CONSTRUCTION or 0
		local maxSteps = 600

		while index <= maxSteps do
			local j = i + stepDist
			local p2 = a*j*j + b*j + c
			local dy = p2 - p1
			local d = Vec3(stepDist, dy)
			local dLen = Vec3Length(d)
			local angle = math.atan(d.y/d.x)
			local dx = df*math.cos(angle)

			local prevX, prevY = i, p1
			i = i + dx
			p2 = a*i*i + b*i + c

			Vec3Unit(d)
			local ePos = Vec3(i, p2)

			-- 前几段跳过检测,避免弹道起点撞到自己脚下的结构
			local stopHere = false
			if index > 3 then
				local from = Vec3(prevX, prevY)
				local to = Vec3(i, p2)
				local okRay, hitType
				if CastRayFromDevice then
					okRay, hitType = pcall(CastRayFromDevice, id, from, to, rayFlags, 0)
				else
					okRay, hitType = pcall(CastRay, from, to, rayFlags, 0)
				end
				if okRay and hitType ~= nil and hitType ~= rayNothing then
					local okPos, hitPos = pcall(GetRayHitPosition)
					if okPos and hitPos then
						ePos = Vec3(hitPos.x, hitPos.y)
						stopHere = true
					end
				end
			end

			local e = data.trajectory[index]
			if not e or not SetEffectPosition(e, ePos) then
				e = SpawnEffect("effects/dash_bold.lua", ePos)
				data.trajectory[index] = e
			else
				SetEffectDirection(e, d)
				AddToEffectLifeSpan(e, data.updateDelta/4)
			end
			index = index + 1

			p1 = p2
			if stopHere then
				break
			end
		end

		ClearTrajectory(index)
	else
		data.FireVel = {}
		ClearTrajectory()
	end
end

function ClearTrajectory(fromIndex)
	if data.trajectory and #data.trajectory > 0 then
		for index = (fromIndex or 1),#data.trajectory do
			CancelEffect(data.trajectory[index])
			data.trajectory[index] = nil
		end
	end
end

function AddFireVel(vel)
	if not data.FireVel then
		data.FireVel = {}
	end

	if #data.FireVel == 30 then
		table.remove(data.FireVel, 1)
	end

	table.insert(data.FireVel, vel)
end

function FilteredFireVel()
	local vel = Vec3(0,0,0)
	local count = #data.FireVel
	for i=1,count do
		vel.x = vel.x + data.FireVel[i].x
		vel.y = vel.y + data.FireVel[i].y
	end
	vel.x = vel.x / count
	vel.y = vel.y / count
	return vel
end
