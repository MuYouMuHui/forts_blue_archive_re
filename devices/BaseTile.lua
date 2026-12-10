ConstructEffect = "effects/device_construct.lua"
CompleteEffect = "effects/device_complete.lua"

Scale = 0.8
SelectionWidth = 45
SelectionHeight = 50
SelectionOffset = { 0.0, -50.5 }
Mass = 75.0
HitPoints = 50.0 --生命值（占位）

ClaimsStructures = true -- 关键：本装置即该结构的归属者，可控制没有核心的要塞

EnergyProductionRate = 400.0
MetalProductionRate = 20.0
EnergyStorageCapacity = 5000.0
MetalStorageCapacity = 500.0

MinWindEfficiency = 1
MaxWindHeight = 0
MaxRotationalSpeed = 0

NoReclaim = false
IgnitePlatformOnDestruct = false

StructureSplashDamage = 200
StructureSplashDamageMaxRadius = 250
DeviceSplashDamage = 150
DeviceSplashDamageMaxRadius = 200
IncendiaryRadius = 300
IncendiaryRadiusHeated = 150
Repairable = true

dofile("effects/device_smoke.lua")
SmokeEmitter = StandardDeviceSmokeEmitter

Sprites =
{
	{
		Name = "BA_BaseTile-base",
		States =
		{
			Normal = { Frames = { { texture = path.."/devices/BaseTile/base.png" }, mipmap = true, }, },
		},
	},
}

Root =
{
	Name = "BA_BaseTile",
	Angle = 0,
	Pivot = { 0, -0.235 }, -- 与原版油桶一致（美术用的是同一张 256x512 画布）
	PivotOffset = { 0, 0 },
	Sprite = "BA_BaseTile-base",
}
