ConstructEffect = "effects/device_construct.lua"
CompleteEffect = "effects/device_complete.lua"

Scale = 1.0
SelectionWidth = 40
SelectionHeight = 41
SelectionOffset = { 0.0, -41.5}
Mass = 60.0
HitPoints = 250.0 --生命值

EnergyProductionRate = 0.0 --电生产
MetalProductionRate = 0.0 --矿生产
EnergyStorageCapacity = 0.0 --电储存
MetalStorageCapacity = 0.0 --矿储存

MaxRotationalSpeed = 0
MinTestDistance = 0
MaxTestDistance = 0

MinWindEfficiency = 0.5
MinWindCrossFlow = 0.5
MinWindNoCrossFlow = 0.5

NoReclaim = false
IgnitePlatformOnDestruct = true

StructureSplashDamage = 1
StructureSplashDamageMaxRadius = 1
DeviceSplashDamage = 1
DeviceSplashDamageMaxRadius = 1
DeviceSplashDamageDelay = 0.2

MaxRotationalSpeed = 0

dofile("effects/device_smoke.lua")
SmokeEmitter = StandardDeviceSmokeEmitter

Sprites =
{
	{
		Name = "AriusSatelliteSchool-base",
		States =
		{
			Normal = { Frames = { { texture = path.."/devices/Tech/AriusSatelliteSchool.png" }, mipmap = true, }, },
		},
	},

}

NodeEffects =
{
	{
		NodeName = "Head",
		EffectPath = "effects/windturbine_ambient.lua",
	},
}

Root =
{
	Name = "AriusSatelliteSchool",
	Angle = 0,
	Scale = 0.63,
	Pivot = { 0, -0.37 },
	PivotOffset = { 0, 0 },
	Sprite = "AriusSatelliteSchool-base",

}
