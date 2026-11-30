Scale = 1.2

SelectionWidth = 60.0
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

FireEffect = path .. "/effects/Hibiki_fire.lua"
ConstructEffect = "effects/device_upgrade.lua"
CompleteEffect = "effects/device_complete.lua"
DestroyEffect = "mods/BlueArchive/effects/Hibiki/Hibiki_explosion"
ReloadEffectOffset = -.5
Projectile = "BA_Hibiki_Shell"
BarrelLength = 100.0
MinFireClearance = 500
FireClearanceOffsetInner = 20
FireClearanceOffsetOuter = 40
ReloadTime = 45 --发射cd
ReloadTimeIncludesBurst = false
MinFireSpeed = 1000.0
MaxFireSpeed = 5400.0
MinFireRadius = 200.0
MaxFireRadius = 1000.0
MinVisibility = 0.3
MaxVisibilityHeight = 1000
MinFireAngle = 50
MaxFireAngle = 85
MouseSensitivityFactor = 0.6
KickbackMean = 50
KickbackStdDev = 7
PanDuration = 0
FireStdDev = 0.012 --子弹摇摆力度最大
FireStdDevAuto = 0.01 --子弹摇摆力度最小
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
ShowFireSpeed = true
RoundsEachBurst = 5--发射次数
RoundPeriod = 0.4--发射间隔
ProjectilesEachRound = 1--每一次发射几发子弹
RetriggerFireEffect = true -- 每发重播开火特效

LaserScale = 1.2
LaserSightSolid = "laser_sight"
LaserSightDashed = "laser_sight_dashed"
DoorCloseDelay = 6
FireDelay = 0
dofile("effects/device_smoke.lua")
SmokeEmitter =
StandardDeviceSmokeEmitter


Sprites =
{
	{
		Name = "Hibiki-base",
		States =
		{
			Normal = { Frames = { { texture = path .. "/weapons/Halo/Hibiki.dds" }, mipmap = true, }, },
			Idle = Normal,
		},
	},
}

Root =
{
	Name = "Hibiki",
	Scale = 0.75,
	Angle = 0,
	Pivot = { 0.0, -0.4 },
	PivotOffset = { 0, 0 },
	Sprite = "Hibiki-base",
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
