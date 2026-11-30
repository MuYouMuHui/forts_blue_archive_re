ConstructEffect = "effects/device_construct.lua"
CompleteEffect = "effects/device_complete.lua"

Scale = 1.0
SelectionWidth = 40
SelectionHeight = 40
SelectionOffset = { 0.0, -40.5}
Mass = 55.0
HitPoints = 175.0 --生命值

EnergyProductionRate = 0.0 --电生产
MetalProductionRate = 0.0 --矿生产
EnergyStorageCapacity = 0.0 --电储存
MetalStorageCapacity = 600.0 --矿储存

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
		Name = "PXR-base",
		States =
		{
			Normal = { Frames = { { texture = path.."/devices/PXR/base.png" }, mipmap = true, }, },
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
	Name = "PXR",
	Angle = 0,
	Pivot = { 0, -0.145 },
	Scale = 0.25,
	PivotOffset = { 0, 0 },
	Sprite = "PXR-base",
}
--[[
	ChildrenBehind =
	{
		{
			Name = "Wheel",
			Angle = 0,
			Pivot = { 0.07, -0.33 },
			PivotOffset = { 0, 0 },
			Sprite = "wheel_anim",
			UserData = 50,
		},
	},

]]
