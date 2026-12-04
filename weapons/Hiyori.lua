-- ============================================================================
-- 樋永 日和 (Hiyori)  |  阿里乌斯分校 · 阿里乌斯小队 · 爆炸属性 · STRIKER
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
WeaponMass = 30.0
HitPoints = 250.0 --生命值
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
Projectile = "BA_Hiyori"
BarrelLength = 100.0
MinFireClearance = 500
FireClearanceOffsetInner = 20
FireClearanceOffsetOuter = 40
ReloadTime = 3.2 --发射cd
ReloadTimeIncludesBurst = false
MinFireSpeed = 12000
MaxFireSpeed = 12000.1
MinFireRadius = 300.0
MaxFireRadius = 3000.0
MinVisibility = 0.3
MaxVisibilityHeight = 1000
MinFireAngle = -35
MaxFireAngle = 55
MouseSensitivityFactor = 0.6
KickbackMean = 50
KickbackStdDev = 7
PanDuration = 0
FireStdDev = 0 --子弹摇摆力度最大
FireStdDevAuto = 0 --子弹摇摆力度最小
Recoil = 60000
EnergyFireCost = 0.0 --发射电
MetalFireCost = 0 --发射矿
--爆炸造成伤害
StructureSplashDamage = 1 --伤害结构
StructureSplashDamageMaxRadius = 1 --结构伤害最大
DeviceSplashDamage = 1 --伤害设备
DeviceSplashDamageMaxRadius = 1 --设备伤害最大
DeviceSplashDamageDelay = 0.1 --爆炸延迟

ShowFireAngle = true
ShowFireSpeed = false
RoundsEachBurst = 1--发射次数（FireEffect 为 nil 时只能 1）
RoundPeriod = 0.02--发射间隔
ProjectilesEachRound = 1--每一次发射几发子弹

LaserScale = 1.2
LaserSightSolid = "laser_sight"
LaserSightDashed = "laser_sight_dashed"
DoorCloseDelay = 1.5
FireDelay = 0
dofile("effects/device_smoke.lua")
SmokeEmitter =
StandardDeviceSmokeEmitter


Sprites =
{
	{
		Name = "Hiyori-base",
		States =
		{
			Normal = { Frames = { { texture = path .. "/weapons/Halo/Hiyori.dds" }, mipmap = true, }, },
			Idle = Normal,
		},
	},
}

Root =
{
	Name = "Hiyori",
	Scale = 0.75,
	Angle = 0,
	Pivot = { 0.0, -0.4 },
	PivotOffset = { 0, 0 },
	Sprite = "Hiyori-base",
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
