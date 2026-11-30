ConstructEffect = "effects/device_construct.lua"
CompleteEffect = "effects/device_complete.lua"

Scale = 0.8
SelectionWidth = 55
SelectionHeight = 60
SelectionOffset = { 5.0, -60.5}
Mass = 60.0
HitPoints = 200.0 --生命值

EnergyProductionRate = -100.0 --电生产
MetalProductionRate = -10.0 --矿生产
EnergyStorageCapacity = -5000.0 --电储存
MetalStorageCapacity = -500.0 --矿储存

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
		Name = "UltimateSkillBook-base",
		States =
		{
			Normal = { Frames = { { texture = path.."/devices/UltimateSkillBook/base.png" }, mipmap = true, }, },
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
	Name = "UltimateSkillBook",
	Angle = 0,
	Pivot = { 0, -0.45 },
	PivotOffset = { 0, 0 },
	Sprite = "UltimateSkillBook-base",

}
