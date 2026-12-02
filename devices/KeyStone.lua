ConstructEffect = "effects/device_construct.lua"
CompleteEffect = "effects/device_complete.lua"

Scale = 0.8
SelectionWidth = 75
SelectionHeight = 30
SelectionOffset = { 0.0, -60.5}
Mass = 200.0
HitPoints = 1000.0 --生命值

EnergyProductionRate = -1500.0 --电生产（负值 = 持续消耗）
MetalProductionRate = -100.0 --矿生产（负值 = 持续消耗）
EnergyStorageCapacity = -50000.0 --电储存（负值 = 降低队伍上限）
MetalStorageCapacity = -5000.0 --矿储存（负值 = 降低队伍上限）

MaxRotationalSpeed = 0
MinTestDistance = 0
MaxTestDistance = 0

MinWindEfficiency = 0.5
MinWindCrossFlow = 0.5
MinWindNoCrossFlow = 0.5

NoReclaim = false
IgnitePlatformOnDestruct = true

StructureSplashDamage = 270
StructureSplashDamageMaxRadius = 250
DeviceSplashDamage = 200
DeviceSplashDamageMaxRadius = 250
DeviceSplashDamageDelay = 0.2
IncendiaryRadius = 250 --爆炸带火
IncendiaryRadiusHeated = 250

MaxRotationalSpeed = 0

dofile("effects/device_smoke.lua")
SmokeEmitter = StandardDeviceSmokeEmitter

Sprites =
{
	{
		Name = "KeyStone-base",
		States =
		{
			Normal = { Frames = { { texture = path.."/devices/KeyStone/base.png" }, mipmap = true, }, },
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
	Name = "KeyStone",
	Angle = 0,
	Pivot = { 0, -0.45 },
	PivotOffset = { 0, 0 },
	Sprite = "KeyStone-base",

}
