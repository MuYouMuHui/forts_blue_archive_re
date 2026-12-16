ConstructEffect = "effects/device_construct.lua"
CompleteEffect = "effects/device_complete.lua"

Scale = 1.2
SelectionWidth = 75
SelectionHeight = 50
SelectionOffset = { 0.0, -51.0}
Mass = 60.0
HitPoints = 500.0 --生命值

EnergyProductionRate = 50.0 --电生产
MetalProductionRate = 5.0 --矿生产
EnergyStorageCapacity = 1000.0 --电储存
MetalStorageCapacity = 100.0 --矿储存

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
		Name = "Z-base",
		States =
		{
			Normal = { Frames = { { texture = path.."/devices/Z/base.png" }, mipmap = true, }, },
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
	Name = "Z",
	Angle = 0,
	Pivot = { 0, -0.38 },
	PivotOffset = { 0, 0 },
	Sprite = "Z-base",

}
