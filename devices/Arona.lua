ConstructEffect = "effects/device_construct.lua"
CompleteEffect = "effects/device_complete.lua"
Scale = 1.0
SelectionWidth = 40.0
SelectionHeight = 90.0
SelectionOffset = { 0.0, -90.5 }
Mass = 1.0
HitPoints = 100.0
EnergyProductionRate = 200
MetalProductionRate = 5
EnergyStorageCapacity = 2000
MetalStorageCapacity = 100
MinWindEfficiency = 1
MaxWindHeight = 0
MaxRotationalSpeed = 0
DeviceSplashDamage = 0
DeviceSplashDamageMaxRadius = 0
DeviceSplashDamageDelay = 0
IgnitePlatformOnDestruct = true
StructureSplashDamage = 0
StructureSplashDamageMaxRadius = 0
IncendiaryRadius = 120
IncendiaryRadiusHeated = 150
StructureSplashDamage = 0
StructureSplashDamageMaxRadius = 0
IgnitePlatformOnDestruct = true
Repairable = true

dofile("effects/device_smoke.lua")
SmokeEmitter = StandardDeviceSmokeEmitter


Root =
{
	Name = "BA_Arona",
	Angle = 0,
	Pivot = { 0, 0 },
	PivotOffset = { 0, -0.51 },
	Sprite = "BA_Arona",
	Scale = 0.42,
}