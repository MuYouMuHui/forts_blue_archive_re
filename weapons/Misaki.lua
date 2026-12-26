Scale = 1.1
SelectionWidth = 60
SelectionHeight = 50
SelectionOffset = { 0.0, -50.5 }

RecessionBox =
{
   Size = { 200, 25 },

   Offset = { -300, -50 },

}
WeaponMass = 40.0
HitPoints = 500.0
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
DestroyEffect = "mods/BlueArchive/effects/Misaki/Misaki_explosion"
ReloadEffectOffset = -.5
Projectile = "BA_Misaki"
BarrelLength = 380.0
MinFireClearance = 500
FireClearanceOffsetInner = 20
FireClearanceOffsetOuter = 40
ReloadTime = 90
ReloadTimeIncludesBurst = false
MinFireSpeed = 1200
MaxFireSpeed = 3400
MinFireRadius = 350.0
MaxFireRadius = 2000.0
MinVisibility = 0.3
MaxVisibilityHeight = 1000
MinFireAngle = -35
MaxFireAngle = 45
MouseSensitivityFactor = 0.6
KickbackMean = 50
KickbackStdDev = 7
PanDuration = 0
FireStdDev = 0
FireStdDevAuto = 0
Recoil = 50000
EnergyFireCost = 0.0
MetalFireCost = 0
StructureSplashDamage = 40
StructureSplashDamageMaxRadius = 50
DeviceSplashDamage = 35
DeviceSplashDamageMaxRadius = 35
DeviceSplashDamageDelay = 0.2

ShowFireAngle = true
ShowFireSpeed = true
RoundsEachBurst = 1
RoundPeriod = 0.02
ProjectilesEachRound = 1
TriggerProjectileAgeAction = true
MinAgeTrigger = 1.5
MaxAgeTrigger = 3.5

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
		Name = "Misaki-base",
		States =
		{
			Normal = { Frames = { { texture = path .. "/weapons/Halo/Misaki.dds" }, mipmap = true, }, },
			Idle = Normal,
		},
	},
}

Root =
{
	Name = "Misaki",
	Scale = 0.75,
	Angle = 0,
	Pivot = { 0.0, -0.4 },
	PivotOffset = { 0, 0 },
	Sprite = "Misaki-base",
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
