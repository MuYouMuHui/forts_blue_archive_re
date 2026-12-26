dofile("scripts/forts.lua")

Faction = "Russia"
StringGroup = "Spy"

DescPassive =
{
	"SeeResources",
	"SeeDevice",
	"SeeReactor",
	"SeeCommander",
}

DescActive =
{
	"SeeInside",
	"StealResources",
}

GaugeDamageHitpoints = 27900
GaugeAttackHitpoints = 46800
CommanderActivationDuration = 24

-- 偷取参数
StealInterval = 4                 -- 每 4 秒偷一次
StealFractionM = 0.15              -- 每次偷当前金属的 15%
StealFractionE = 0.30              -- 每次偷当前能源的 30%

ReactorStartX = nil
ReactorStartY = nil

function FindMatchingTeam(sideId)
	if ReactorStartX == nil or ReactorStartY == nil then
		return nil
	end

	local reactors = {}
	local teamId = nil
	local count = GetDeviceCountSide(sideId)

	for i = 0, count - 1 do
		local id = GetDeviceIdSide(sideId, i)
		if GetDeviceType(id) == "reactor" then
			local position = math.abs(GetDevicePosition(id).x - ReactorStartX)
			table.insert(reactors, { position, id })
		end
	end

	local func = function(r1, r2) return r1[1] < r2[1] end
	table.sort(reactors, func)

	for k, v in pairs(reactors) do
		local id = v[2]
		local position = GetDevicePosition(id)
		if ReactorStartY + 5 > position.y and ReactorStartY - 5 < position.y then
			return GetDeviceTeamIdActual(id) -- return first aligned reactor
		end
		if not teamId then
			teamId = GetDeviceTeamIdActual(id) -- fallback to first found reactor
		end
	end
	return teamId
end

function DiscoverTeams(sideId)
	local teamFound = {}
	local teams = {}
	local count = GetDeviceCountSide(sideId)
	for i = 0, count - 1 do
		local id = GetDeviceIdSide(sideId, i)
		local currTeam = GetDeviceTeamIdActual(id)
		if not teamFound[currTeam] and GetDeviceType(id) == "reactor" then
			teamFound[currTeam] = true
			table.insert(teams, currTeam)
		end
	end
	return teams
end

function UpdateEnemyCommander()
	if GetLocalTeamId()%MAX_SIDES == teamId%MAX_SIDES then
		ShowEnemyCommander(true)
	end
end

local SPY_COST_SCRIPT_PATHS = {
	"mods/blue_archive_re/script.lua",
	"blue_archive_re/script.lua",
	"mods/3771869200/script.lua",
	"3771869200/script.lua",
}
local function NotifyCommanderCostMultiplier()
	for index = 1, #SPY_COST_SCRIPT_PATHS do
		local ok, ret = pcall(CallScript, SPY_COST_SCRIPT_PATHS[index], TEAM_ANY, "BA_CommanderCostMultiplierSet", {teamId, "commander-iba-spy"}, -1)
		if ok and ret == 1 then return true end
	end
	return false
end

function Load(gameStart)
	UpdateEnemyCommander()
	NotifyCommanderCostMultiplier()
end

function OnRestart()
	NotifyCommanderCostMultiplier()
end

CommanderApplyModBase = function()
	SetButtonCallback("ResourcePanelEnemy", "SpyNext", 0)
	SetControlTextW("ResourcePanelEnemy", "LastDevice", L"")

	data.enemySideId = 1
	if teamId%MAX_SIDES == 1 then
		data.enemySideId = 2
	end
end
RegisterApplyMod(CommanderApplyModBase)

-- =====================================================================
-- 偷取逻辑：每次偷每个敌方队伍当前资源的 StealFraction 
-- =====================================================================
function StealResources()
	local localTeamId = GetLocalTeamId()
	local localSpy = localTeamId%MAX_SIDES == teamId%MAX_SIDES

	local teams = DiscoverTeams(data.enemySideId)
	if #teams == 0 then return end

	local stolenAmount = Value()

	for i, team in ipairs(teams) do
		local enemy = GetTeamResources(team)
		local wantMetal  = enemy.metal  * StealFractionM
		local wantEnergy = enemy.energy * StealFractionE
		local teamAmount = TransferResources(team, teamId, wantMetal, wantEnergy, true)
		stolenAmount = stolenAmount + teamAmount
	end

	if localSpy and (stolenAmount.metal > 0 or stolenAmount.energy > 0) then
		ShowStolenResources(stolenAmount)
	end
end

function Update()
	UpdateEnemyCommander()

	local localTeamId = GetLocalTeamId()
	if not ReactorStartY then
		local count = GetDeviceCount(localTeamId)
		for i = 0, count - 1 do
			local id = GetDeviceId(localTeamId, i)
			if GetDeviceType(id) == "reactor" then
				local position = GetDevicePosition(id)
				ReactorStartX = position.x
				ReactorStartY = position.y
				break
			end
		end
	end

	if not data.currentTeam and teamId%MAX_SIDES == localTeamId%MAX_SIDES then
		data.currentTeam = FindMatchingTeam(data.enemySideId)
		if data.currentTeam then
			ConfigureDeviceNodeEffect(data.currentTeam, "reactor", "Core", true, true, false)
			SetInspectedEnemyTeamId(data.currentTeam)
		end
	end

	-- ▼▼▼ 每 4 秒偷一次 ▼▼▼
	if data.stealTimer then
		data.stealTimer = data.stealTimer + data.updateDelta
		if data.stealTimer >= StealInterval then
			data.stealTimer = data.stealTimer - StealInterval
			StealResources()
		end
	end
	-- ▲▲▲ 新增结束 ▲▲▲
end

function OnTeamDefeated(teamId)
	if data.currentTeam == teamId then
		data.currentTeam = nil
	end
end

function OnActivation(active)
	--Log("Spy OnActivation " .. tostring(active))

	EnableFogOfWar(teamId, not active)

	if active then
		-- 激活瞬间先偷一次
		StealResources()

		-- 启动每 4 秒一次的计时器
		data.stealTimer = 0
	else
		-- 技能结束，停止偷取
		data.stealTimer = nil
	end
end

function OnControlActivated(name)
	if name == "SpyNext" and GetLocalTeamId()%MAX_SIDES == teamId%MAX_SIDES then
		--Log("SpyNext hit")
	
		local teams = DiscoverTeams(data.enemySideId)
		local teamIndex = 1
		for i,team in ipairs(teams) do
			if team == data.currentTeam then
				teamIndex = i + 1
			end
		end
		if teamIndex > #teams then
			teamIndex = 1
		end

		if #teams > 0 and data.currentTeam ~= teams[teamIndex] then
			ConfigureDeviceNodeEffect(data.currentTeam, "reactor", "Core", false, true)
			data.currentTeam = teams[teamIndex]
			ConfigureDeviceNodeEffect(data.currentTeam, "reactor", "Core", true, true)
			SetInspectedEnemyTeamId(data.currentTeam)
		end
	end
end

function OnDeviceCreated(deviceTeamId, deviceId, saveName, nodeAId, nodeBId, t, upgradedId)
	if deviceTeamId%MAX_SIDES == data.enemySideId and GetDeviceMovingId(deviceId) == -1 then
		ActOnDeviceCreation(deviceTeamId, deviceId, saveName)
	end
end

function OnGroundDeviceCreated(deviceTeamId, deviceId, saveName, pos)
	if deviceTeamId%MAX_SIDES == data.enemySideId and GetDeviceMovingId(deviceId) == -1 then
		ActOnDeviceCreation(deviceTeamId, deviceId, saveName)
	end
end

function ActOnDeviceCreation(deviceTeamId, deviceId, saveName)
	if data.currentTeam and deviceTeamId%MAX_SIDES == data.enemySideId then
		if deviceTeamId == data.currentTeam then
			if IsWeapon(deviceId) then
				SetControlText("ResourcePanelEnemy", "LastDevice", "$Weapon." .. saveName)
			else
				SetControlText("ResourcePanelEnemy", "LastDevice", "$Device." .. saveName)
			end
		end
	end
end

--------------------------------------------------------------------
-- 弹道预览(被动):复刻 commander-bpo-scattershot 的弹道预览,但有两点
-- 差异——不要求技能激活(选中武器即显示),且只画完整弹道的前一半
-- (完整弹道 = 炮口沿抛物线到射线命中点,取其中点截断)。
--------------------------------------------------------------------
TrajectoryPreviewExclude = {}

--------------------------------------------------------------------
-- 载体武器的伤害弹链:预览模拟伤害弹而非慢速载体弹。
-- 这些武器(MinFireSpeed≈1)先发射慢速隐形载体,载体在炮口附近按
-- Age 触发器抛出真正的高速伤害弹;伤害弹继承瞄准方向、以链速飞行。
-- 链数据取自 BA mod 的 projectile_list.lua 各载体触发器(与
-- scattershot 相同,因为两个指挥官面对同一批武器)。
--------------------------------------------------------------------
SpyPreviewChains =
{
	Otogi   = { ammo = "BA_Otogi2",   speed = 8000 },
	Hanako  = { ammo = "BA_Hanako_1", speed = 9000 },  -- Gravity=900,轻微下垂
	Azusa   = { ammo = "BA_Azusa2",   speed = 10000 },
	AzusaA  = { ammo = "BA_AzusaA2",  speed = 10000 },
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
	MikaW   = { ammo = "BA_MikaW_s",  speed = 13000 },
	Iori    = { ammo = "BA_Iori2",   speed = 8000 },
	Hoshino = { ammo = "BA_Hoshino2", speed = 8000 },
	Kayoko  = { ammo = "BA_Kayoko2",  speed = 10000 },
	Maki    = { ammo = "BA_Maki3R",   speed = 6000 },
	Hare    = { ammo = "BA_HareA",   speed = 8000 },
	Reisa   = { ammo = "BA_Reisa2",  speed = 8000 },-- 追踪导弹,直线近似
	Momoi   = { ammo = "BA_Momoi_s", speed = 8000 },
	MomoiM  = { ammo = "BA_Momoi1M_s", speed = 8000 },
	MidoriM  = { ammo = "BA_MidoriM_s", speed = 8000 },
	Miyako  = { ammo = "BA_Miyako2", speed = 8000 },
	Miyu  = { ammo = "BA_Miyu2", speed = 8000 },
	HoshinoA = { ammo = "BA_HoshinoA_Shell", speed = 10000},
	AliceA = { ammo = "BA_AliceA_Laser", speed = 10000},
	Saori   = { ammo = "BA_Saori_Heavy", speed = 11000 },
	-- 响（Hibiki）是直接发射的抛物线弹（力度 1000~5400 可调），
	-- 弹道本来就正确，不要写进本链：链会把初速改写成固定值，预览反而画错。
}

--------------------------------------------------------------------
-- 事件处理器必须显式定义:当前引擎版本(1.38.2)对指挥官脚本里
-- 未定义的事件处理器分派时会走回退链无限递归(stack overflow)。
-- 文件上方已有实现的(Load/Update/OnActivation/OnDeviceCreated 等)
-- 不在此列。
--------------------------------------------------------------------
function OnUpdate(timeDelta) end
function OnDeviceTeamUpdated(oldTeamId, newTeamId, deviceId, saveName) end
function OnDeviceCompleted(deviceTeamId, deviceId, saveName) end
function OnDeviceDestroyed(deviceTeamId, deviceId, saveName, nodeA, nodeB, t) end
function OnDeviceDeleted(deviceTeamId, deviceId, saveName, nodeA, nodeB, t) end
function OnDeviceHit(deviceTeamId, deviceId, saveName, newHealth, projectileNodeId, projectileTeamId, pos) end
function OnLinkHit(nodeIdA, nodeIdB, sourceId, sourceTeamId, sourceSaveName, damage, pos) end
function OnProjectileDestroyed(projectileNodeId, weaponTeamId, saveName, structureIdHit, destroyType) end
function OnWeaponFired(weaponTeamId, saveName, weaponId, projectileNodeId, projectileNodeIdFrom) end
function OnWeaponFiredEnd(weaponTeamId, saveName, weaponId) end

function OnDraw()
	if GetLocalTeamId()%MAX_SIDES ~= teamId%MAX_SIDES then
		return
	end

	-- 被动触发:与 scattershot 的唯一门控差异——不检查
	-- IsCommanderActive,只要选中已建成的武器并用鼠标瞄准就显示
	local id = GetLocalSelectedDeviceId()
	if id > 0 and IsDeviceFullyBuilt(id) and GetMouseAiming() and not TrajectoryPreviewExclude[GetDeviceType(id)] then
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
		local pos = GetWeaponHardpointPosition(id)
		local df = 100

		local projectileSaveName = GetWeaponAmmo(id)
		if not projectileSaveName then
			ClearTrajectory()
			return
		end

		-- 载体武器:预览伤害弹而非载体弹。链表按武器 SaveName 索引
		-- (GetDeviceType(id) 即武器存档名);方向=瞄准向量,速度=链速
		local chain = SpyPreviewChains[GetDeviceType(id)]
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
		local okG, ownG = pcall(GetProjectileParamInt, projectileSaveName, GetLocalTeamId(), "Gravity", g)
		if okG and type(ownG) == "number" then
			g = ownG
		end
		if chain then
			-- 链武器的伤害弹若是导弹类(靠推力飞行,无弹道重力),
			-- 按无重力直线预览(仅链武器生效)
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
		local stepDist = 100

		if vel.x < 0 then
			stepDist = -stepDist
			df = -df
		end

		local rayNothing = RAY_HIT_NOTHING or 0
		local rayFlags = RAY_EXCLUDE_CONSTRUCTION or 0
		local maxSteps = 40

		-- 第一遍:完整走一遍弹道(含射线检测),只收集轨迹点,不生成
		-- 特效。每步弧长约 100px(步进取 100*cosθ,弦长≈100),点数
		-- 即弹道长度,所以下面按点数减半等价于按长度减半
		local path = {}
		local index = 1
		local stopHere = false

		while index <= maxSteps and not stopHere do
			local j = i + stepDist
			local p2 = a*j*j + b*j + c
			local dy = p2 - p1
			local d = Vec3(stepDist, dy)
			local angle = math.atan(d.y/d.x)
			local dx = df*math.cos(angle)

			local prevX, prevY = i, p1
			i = i + dx
			p2 = a*i*i + b*i + c

			Vec3Unit(d)
			local ePos = Vec3(i, p2)

			-- 前几段跳过检测,避免弹道起点撞到自己脚下的结构;
			-- CastRayFromDevice 是原版 AI 视线检测用的接口,会排除
			-- 射手自身;引擎没有时退回通用 CastRay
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

			path[index] = { pos = ePos, dir = d }
			index = index + 1

			p1 = p2
		end

		-- 第二遍:只画完整弹道(炮口→命中点)的前一半
		local showCount = math.ceil(#path / 1)

		for index = 1, showCount do
			local node = path[index]
			local e = data.trajectory[index]
			if not e or not SetEffectPosition(e, node.pos) then
				e = SpawnEffect("effects/dash_bold.lua", node.pos)
				data.trajectory[index] = e
			else
				SetEffectDirection(e, node.dir)
				AddToEffectLifeSpan(e, data.updateDelta/4)
			end
		end

		ClearTrajectory(showCount + 1)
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