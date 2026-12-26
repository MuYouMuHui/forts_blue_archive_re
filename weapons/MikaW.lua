Scale = 1.3
SelectionWidth = 60
SelectionHeight = 50
SelectionOffset = { 0.0, -50.5 }

RecessionBox =
{
   Size = { 180, 25 },

   Offset = { -270, -50 },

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

FireEffect = nil
ConstructEffect = "effects/device_upgrade.lua"
CompleteEffect = "effects/device_complete.lua"
DestroyEffect = "mods/BlueArchive/effects/Mika/Mika_explosion1"
ReloadEffectOffset = -.5
Projectile = "BA_MikaW"
BarrelLength = 100.0
MinFireClearance = 500
FireClearanceOffsetInner = 20
FireClearanceOffsetOuter = 40
ReloadTime = 196 --发射cd
ReloadTimeIncludesBurst = false
MinFireSpeed = 1
MaxFireSpeed = 1.1
MinFireRadius = 380.0
MaxFireRadius = 1350.0
MinVisibility = 0.3
MaxVisibilityHeight = 1000
MinFireAngle = -25
MaxFireAngle = 45
MouseSensitivityFactor = 0.6
KickbackMean = 50
KickbackStdDev = 7
PanDuration = 0
FireStdDev = 0.015
FireStdDevAuto = 0.005
Recoil = 50000
EnergyFireCost = 0.0 --发射电
MetalFireCost = 0 --发射矿
StructureSplashDamage = 25
StructureSplashDamageMaxRadius = 25
DeviceSplashDamage = 25
DeviceSplashDamageMaxRadius = 25
DeviceSplashDamageDelay = 0.2

ShowFireAngle = true
RoundsEachBurst = 1--发射次数
RoundPeriod = 0.02--发射间隔
ProjectilesEachRound = 1--每一次发射几发子弹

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
		Name = "MikaW-base",
		States =
		{
			Normal = { Frames = { { texture = path .. "/weapons/Halo/MikaW.dds" }, mipmap = true, }, },
			Idle = Normal,
		},
	},
}

Root =
{
	Name = "MikaW",
	Scale = 1.35,
	Angle = 0,
	Pivot = { 0.0, -0.2 },
	PivotOffset = { 0, 0 },
	Sprite = "MikaW-base",
	UserData = 0,

	ChildrenBehind =
	{
		{
			Name = "Head",
			Angle = 0,
			Pivot = { 0.0, -0.025 },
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
