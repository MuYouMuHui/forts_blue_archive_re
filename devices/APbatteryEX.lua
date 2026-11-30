-- AP 电池 EX：AP 电池（BA_APbattery）的升级版
-- 获取方式：原版式升级 —— 源条目 BA_APbattery 的 Upgrades 表 + 本条目 Enabled=false + Prerequisite="upgrade"
-- 升级时长：未在 Upgrades 里写 BuildDuration，因此使用本文件的 BuildTimeComplete（35 秒）
ConstructEffect = "effects/device_upgrade.lua" -- 升级施工特效（与原版 mine2 一致）
CompleteEffect = "effects/device_complete.lua"

Scale = 1.0
SelectionWidth = 30
SelectionHeight = 30
SelectionOffset = { 0.0, -40.5}
Mass = 65.0
HitPoints = 220.0 --生命值

EnergyProductionRate = 50.0 --电生产
MetalProductionRate = 0.0 --矿生产
EnergyStorageCapacity = 11000.0 --电储存
MetalStorageCapacity = 0.0 --矿储存

MaxRotationalSpeed = 0
MinTestDistance = 0
MaxTestDistance = 0

MinWindEfficiency = 0.5
MinWindCrossFlow = 0.5
MinWindNoCrossFlow = 0.5

NoReclaim = false
IgnitePlatformOnDestruct = true

StructureSplashDamage = 125
StructureSplashDamageMaxRadius = 200
DeviceSplashDamage = 100
DeviceSplashDamageMaxRadius = 175
DeviceSplashDamageDelay = 0.2

MaxRotationalSpeed = 0

dofile("effects/device_smoke.lua")
SmokeEmitter = StandardDeviceSmokeEmitter

Sprites =
{
	{
		Name = "APbatteryEX-base",
		States =
		{
			-- AP 电池底图：中央蓝色改神名文字主色，金属提亮（devices/APbatteryEX/base.png）
			Normal = { Frames = { { texture = path.."/devices/APbatteryEX/base.png" }, mipmap = true, }, },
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
	Name = "APbatteryEX",
	Angle = 0,
	Pivot = { 0, -0.105 },
	Scale = 0.22,
	PivotOffset = { 0, 0 },
	Sprite = "APbatteryEX-base",
}
