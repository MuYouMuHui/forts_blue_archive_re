ConstructEffect = "effects/device_construct.lua"
CompleteEffect = "effects/device_complete.lua"

Scale = 0.8
SelectionWidth = 50
SelectionHeight = 40
SelectionOffset = { 0.0, -50}
Mass = 25.0
HitPoints = 275.0 --生命值

EnergyProductionRate = 150.0 --电生产
MetalProductionRate = 12.0 --矿生产
EnergyStorageCapacity = 2000.0 --电储存
MetalStorageCapacity = 250.0 --矿储存

MaxRotationalSpeed = 0
MinTestDistance = 0
MaxTestDistance = 0

MinWindEfficiency = 0.5
MinWindCrossFlow = 0.5
MinWindNoCrossFlow = 0.5

NoReclaim = false
IgnitePlatformOnDestruct = true

StructureSplashDamage = 180
StructureSplashDamageMaxRadius = 300
DeviceSplashDamage = 120
DeviceSplashDamageMaxRadius = 250
DeviceSplashDamageDelay = 0.01

MaxRotationalSpeed = 0

dofile("effects/device_smoke.lua")
SmokeEmitter = StandardDeviceSmokeEmitter

Sprites =
{
	{
		Name = "MaterialBook-base",
		States =
		{
			Normal = { Frames = { { texture = path.."/devices/MaterialBook/base.png" }, mipmap = true, }, },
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
	Name = "MaterialBook",
	Angle = 0,
	Pivot = { 0, -0.45 },
	PivotOffset = { 0, 0 },
	Sprite = "MaterialBook-base",

}
