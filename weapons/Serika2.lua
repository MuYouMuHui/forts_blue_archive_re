Scale = 1
SelectionWidth = 60
SelectionHeight = 50
SelectionOffset = { 0.0, -50.5 }

RecessionBox =
{
   Size = { 200, 25 },

   Offset = { -300, -50 },

}
WeaponMass = 40.0
HitPoints = 500.0 --生命值
EnergyProductionRate = 0.0
MetalProductionRate = 0.0
EnergyStorageCapacity = 0.0
MetalStorageCapacity = 0.0
MinWindEfficiency = 1
MaxWindHeight = 0
MaxRotationalSpeed = 0

FireEffect = path .. "/effects/Serika_fire.lua"
RetriggerFireEffect = true
ConstructEffect = "effects/device_upgrade.lua"
CompleteEffect = "effects/device_complete.lua"
DestroyEffect = "mods/BlueArchive/effects/Serika/Serika_explosion"
ReloadEffectOffset = -.5
Projectile = "BA_Serika2"
BarrelLength = 100.0
MinFireClearance = 500
FireClearanceOffsetInner = 20
FireClearanceOffsetOuter = 40
ReloadTime = 0.04 --发射cd（引擎下限 0.04，写 0 会被夹断并写警告）
ReloadTimeIncludesBurst = false
MinFireSpeed = 6000.0
MaxFireSpeed = 6000.0
MinFireRadius = 500.0
MaxFireRadius = 1750.0
MinVisibility = 0.3
MaxVisibilityHeight = 1000
MinFireAngle = -25
MaxFireAngle = 35
MouseSensitivityFactor = 0.6
KickbackMean = 0
KickbackStdDev = 0
PanDuration = 0
FireStdDev = 0.03 --子弹摇摆力度最大
FireStdDevAuto = 0 --子弹摇摆力度最小
Recoil = 50000
EnergyFireCost = 0.0 --发射电
MetalFireCost = 0 --发射矿
--爆炸造成伤害
StructureSplashDamage = 40 --伤害结构
StructureSplashDamageMaxRadius = 50--结构伤害最大
DeviceSplashDamage = 35--伤害设备
DeviceSplashDamageMaxRadius = 35 --设备伤害最大
DeviceSplashDamageDelay = 0.2 --爆炸延迟

ShowFireAngle = true
-- ShowFireSpeed = true
RoundsEachBurst = 3--发射次数
RoundPeriod = 0.05--发射间隔
ProjectilesEachRound = 1--每一次发射几发子弹

CanOverheat = true
HeatPeriod = 1.8
CoolPeriod = 5
CoolPeriodOverheated = 7

LaserScale = 1.2
LaserSightSolid = "laser_sight"
LaserSightDashed = "laser_sight_dashed"
DoorCloseDelay = 6
FireDelay = 0
dofile("effects/device_smoke.lua")
SmokeEmitter = 
StandardDeviceSmokeEmitter


Root =
{
	Name = "Serika",
	Scale = 0.7,
	Angle = 0,
	Pivot = { 0.0, -0.4 },
	PivotOffset = { 0, 0 },
	Sprite = "Serika-base",
	UserData = 0,

	ChildrenBehind =
	{
		{
			Name = "Head",
			Angle = 0,
			Pivot = { 0.0, 0.075 },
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