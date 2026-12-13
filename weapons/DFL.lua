dofile("scripts/interpolate.lua")
Scale = 1 --武器大小
SelectionWidth = 70.0 
SelectionHeight = 45 

SelectionOffset = { -40.0, -45.5 } --碰撞箱大小

RecessionBox =
{
   Size = { 200, 25 },

   Offset = { -300, -50 },

}
WeaponMass = 80.0 --武器重量
HitPoints = 500.0 --生命值
EnergyProductionRate = -5.0 --持续生产电
MetalProductionRate = 0.0 --持续生产矿
EnergyStorageCapacity = 0.0
MetalStorageCapacity = 0.0
MinWindEfficiency = 1
MaxWindHeight = 0
MaxRotationalSpeed = 0

FireEffect = "effects/fire_laser.lua"
FireEndEffect = "effects/laser_post_fire.lua"
ConstructEffect = "effects/device_construct.lua"
CompleteEffect = "effects/device_complete.lua"
DestroyEffect = "effects/beam_explode.lua"
DestroyUnderwaterEffect = "mods/dlc2/effects/device_explode_submerged_large.lua"
ReloadEffect = "effects/laser_reload.lua"
ReloadEffectOffset = -.5
Projectile = "DFL"
BarrelLength = 100.0
MinFireClearance = 500
FireClearanceOffsetInner = 20
FireClearanceOffsetOuter = 40
ReloadTime = 15 --发射cd
ReloadTimeIncludesBurst = false
MinFireSpeed = 10000.0 --子弹最小速度
MaxFireSpeed = 10000.1 --子弹最大速度
MinFireRadius = 450.0 --发射显示区最窄范围
MaxFireRadius = 1800.0 --发射显示区最广范围（发射角度）
MinVisibility = 0.3
MaxVisibilityHeight = 1000
MinFireAngle = -30 --发射角度（下）
MaxFireAngle = 50 --发射角度（上）
MouseSensitivityFactor = 0.6
KickbackMean = 50
KickbackStdDev = 7
PanDuration = 0
FireStdDev = 0 --子弹摇摆力度最大（偏差）
FireStdDevAuto = 0 --子弹摇摆力度最小
Recoil = 50000
BeamDuration = 3.5       --激光的时间，要和激光表最大时间相同
EnergyFireCost = 4500.0/BeamDuration --发射电
MetalFireCost = 0 --发射矿
ShowFireAngle = false --显示发射力度
ShowFireSpeed = false --显示发射角度
StructureSplashDamage = 25 --伤害结构
StructureSplashDamageMaxRadius = 26 --结构伤害最大
DeviceSplashDamage = 22--伤害设备
DeviceSplashDamageMaxRadius = 22 --设备伤害最大
DeviceSplashDamageDelay = 0.2 --爆炸延迟

ShowFireAngle = true

BeamTable =                             --激光表
{
	{ 0,	1,	0, },                 --{ 时间（秒）， 激光的宽度， 伤害}
	{ 0.5,  10, 100, },
	{ 1.5,	20, 200, },
	{ 2.0,  35, 350, },
	{ 2.5,	20, 200, },
	{ 3.0,	10, 100, },
	{ 3.5,	1,	0, },

}

function BeamThickness(t)
	return InterpolateTable(BeamTable, t, 2)
end

function BeamDamage(t)
--	return 0
	return InterpolateTable(BeamTable, t, 3) * 0.545
end


dofile("effects/device_smoke.lua")
SmokeEmitter = StandardDeviceSmokeEmitter
RoundsEachBurst = 1--发射次数
RoundPeriod = 0.0--发射间隔
ProjectilesEachRound = 1--每一次发射几发子弹




LaserScale = 1.2
LaserSightSolid = "laser_sight"
LaserSightDashed = "laser_sight_dashed"


Sprites =
{
	{
		Name = "DFL-base",
		States =
		{
			Normal = { Frames = { { texture = path .. "/weapons/DFL/base.png" }, mipmap = true, }, },
			Idle = Normal,
		},
	},
	{
		Name = "DFL-head",
		States =
		{
			Normal = { Frames = { { texture = path .. "/weapons/DFL/head.png" }, mipmap = true, }, },
			Idle = Normal,
		},
	},
	{
		Name = "DFL-barrel",
		States =
		{
			Normal = { Frames = { { texture = path .. "/weapons/DFL/barrel.png" }, mipmap = true, }, },
			Idle = Normal,
		},
	},

}

Root =
{
	Name = "DFL",
	Scale = 1.2,
	Angle = 0,
	Pivot = { 0.15, -0.68 },
	PivotOffset = { 0, 0 },
	Sprite = "DFL-base",
	UserData = 0,

	ChildrenBehind =
	{
		{
			Name = "Head",
			Angle = 0,
			Pivot = { -0.15, -0.12 },
			PivotOffset = { 0.0, 0 },
			Sprite = "DFL-head",
			UserData = 50,

			ChildrenBehind =
			{
				{
					Name = "Barrel",
					Angle = 0,
					Pivot = { 0.55, 0},
					PivotOffset = { 0, 0 },
					Sprite = "DFL-barrel",
					UserData = 100,

				},
				{
					Name = "Hardpoint0",
					Angle = 90,
					Pivot = { 0.2, 0 },
					PivotOffset = { 0, 0 },
				},
				{
					Name = "LaserSight",
					Angle = 90,
					Pivot = { 0.0, 0.0 },
					PivotOffset = { 0, 0 },
				},
				{
					Name = "Chamber",
					Angle = 0,
					Pivot = { -0.135, 0.0 },
					PivotOffset = { 0, 0 },
				},
			},
		},
	},
}