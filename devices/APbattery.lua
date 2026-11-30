ConstructEffect = "effects/device_construct.lua"
CompleteEffect = "effects/device_complete.lua"

Scale = 1.0
SelectionWidth = 30
SelectionHeight = 30
SelectionOffset = { 0.0, -40.5}
Mass = 45.0
HitPoints = 140.0 --生命值

EnergyProductionRate = 0.0 --电生产
MetalProductionRate = 0.0 --矿生产
EnergyStorageCapacity = 5500.0 --电储存
MetalStorageCapacity = 0.0 --矿储存

MaxRotationalSpeed = 0
MinTestDistance = 0
MaxTestDistance = 0

MinWindEfficiency = 0.5
MinWindCrossFlow = 0.5
MinWindNoCrossFlow = 0.5

NoReclaim = false
IgnitePlatformOnDestruct = true

StructureSplashDamage = 100
StructureSplashDamageMaxRadius = 150
DeviceSplashDamage = 60
DeviceSplashDamageMaxRadius = 125
DeviceSplashDamageDelay = 0.2

MaxRotationalSpeed = 0

dofile("effects/device_smoke.lua")
SmokeEmitter = StandardDeviceSmokeEmitter

Sprites =
{
	{
		Name = "APbattery-base",
		States =
		{
			Normal = { Frames = { { texture = path.."/devices/APbattery/base.png" }, mipmap = true, }, },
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
	Name = "APbattery",
	Angle = 0,
	Pivot = { 0, -0.105 },
	Scale = 0.22,
	PivotOffset = { 0, 0 },
	Sprite = "APbattery-base",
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

}