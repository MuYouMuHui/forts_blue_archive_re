-- ============================================================================
-- 樋永 日和（泳装） (HiyoriS)  |  阿里乌斯分校 · 阿里乌斯小队 · 贯穿属性 · STRIKER
-- ============================================================================

Scale = 1.2

SelectionWidth = 60.0
SelectionHeight = 50
SelectionOffset = { 0.0, -50.5 }

RecessionBox =
{
   Size = { 200, 25 },

   Offset = { -300, -50 },

}
WeaponMass = 35.0
HitPoints = 300.0 --生命值
EnergyProductionRate = 0.0
MetalProductionRate = 0.0
EnergyStorageCapacity = 0.0
MetalStorageCapacity = 0.0
MinWindEfficiency = 1
MaxWindHeight = 0
MaxRotationalSpeed = 0

FireEffect = nil
ConstructEffect = "effects/device_upgrade.lua"
CompleteEffect = "effects/device_complete.lua"
DestroyEffect = "mods/BlueArchive/effects/Hiyori/Hiyori_explosion"
ReloadEffectOffset = -.5
Projectile = "BA_HiyoriS"
BarrelLength = 100.0
MinFireClearance = 500
FireClearanceOffsetInner = 20
FireClearanceOffsetOuter = 40
ReloadTime = 6 --发射cd
ReloadTimeIncludesBurst = false
MinFireSpeed = 11000.0
MaxFireSpeed = 11001.0
MinFireRadius = 250.0
MaxFireRadius = 2700.0
MinVisibility = 0.3
MaxVisibilityHeight = 1000
MinFireAngle = -25
MaxFireAngle = 50
MouseSensitivityFactor = 0.6
KickbackMean = 50
KickbackStdDev = 7
PanDuration = 0
FireStdDev = 0.002 --子弹摇摆力度最大
FireStdDevAuto = 0.001 --子弹摇摆力度最小
Recoil = 80000
EnergyFireCost = 0.0 --发射电
MetalFireCost = 0 --发射矿
--爆炸造成伤害
StructureSplashDamage = 1 --伤害结构
StructureSplashDamageMaxRadius = 1 --结构伤害最大
DeviceSplashDamage = 1 --伤害设备
DeviceSplashDamageMaxRadius = 1 --设备伤害最大
DeviceSplashDamageDelay = 0.1 --爆炸延迟

ShowFireAngle = true
ShowFireSpeed = true
RoundsEachBurst = 1--发射次数（FireEffect 为 nil 时只能 1）
RoundPeriod = 0.02--发射间隔
ProjectilesEachRound = 1--每一次发射几发子弹

LaserScale = 1.2
LaserSightSolid = "laser_sight"
LaserSightDashed = "laser_sight_dashed"
DoorCloseDelay = 2.2
FireDelay = 0
dofile("effects/device_smoke.lua")
SmokeEmitter =
StandardDeviceSmokeEmitter


Sprites =
{
	{
		Name = "HiyoriS-base",
		States =
		{
			Normal = { Frames = { { texture = path .. "/weapons/Halo/HiyoriS.dds" }, mipmap = true, }, },
			Idle = Normal,
		},
	},
}

Root =
{
	Name = "HiyoriS",
	Scale = 0.75,
	Angle = 0,
	Pivot = { 0.0, -0.4 },
	PivotOffset = { 0, 0 },
	Sprite = "HiyoriS-base",
	UserData = 0,

	ChildrenBehind =
	{
		{
			Name = "Head",
			Angle = 0,
			Pivot = { 0.0, 0.15 },
			PivotOffset = { 0.0, 0 },
			Sprite = "BA_NULL",
			UserData = 50,

			ChildrenBehind =
			{
				{
					Name = "Barrel",
					Angle = 0,
					Pivot = { 0.0,-0.1 },
					PivotOffset = { 0, 0 },
					Sprite = "BA_NULL",
					UserData = 100,

				},
				{
					Name = "Hardpoint0",
					Angle = 90,
					Pivot = { 0, 0 },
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
					Pivot = { 0.0, 0.0 },
					PivotOffset = { 0, 0 },
				},
			},
		},
	},
}
