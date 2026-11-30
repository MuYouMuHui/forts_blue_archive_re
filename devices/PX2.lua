-- 神名文字矿井：青辉石矿井（BA_PX）的升级版
-- 获取方式：原版式升级 —— 源条目 BA_PX 的 Upgrades 表 + 本条目 Enabled=false + Prerequisite="upgrade"
-- 升级时长：未在 Upgrades 里写 BuildDuration，因此使用本文件的 BuildTimeComplete（40 秒）
ConstructEffect = "effects/device_upgrade.lua" -- 升级施工特效（与原版 mine2 一致）
CompleteEffect = "effects/device_complete.lua"

Scale = 1.0
SelectionWidth = 56.5
SelectionHeight = 50
SelectionOffset = { 0.0, 0.0}
Mass = 70.0
HitPoints = 360.0 --生命值

EnergyProductionRate = -15.0 --电生产
MetalProductionRate = 10.0 --矿生产
EnergyStorageCapacity = 0.0 --电储存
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

dofile("effects/device_smoke.lua")
SmokeEmitter = StandardDeviceSmokeEmitter

Sprites =
{
	{
		Name = "PX2-base",
		States =
		{
			-- 原版矿井底图 + 神名文字宝石覆盖矿堆（devices/PX2/base.png）
			Normal = { Frames = { { texture = path.."/devices/PX2/base.png" }, mipmap = true, }, },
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
	Name = "PX2",
	Angle = 0,
	Pivot = { 0, 0.05 },
	PivotOffset = { 0, 0 },
	Sprite = "PX2-base",

	ChildrenBehind =
	{
		{
			Name = "Wheel",
			Angle = 0,
			Pivot = { 0.07, -0.33 },
			PivotOffset = { 0, 0 },
			Sprite = "wheel_anim", -- 复用原版矿井的转轮动画精灵（原版 mine.lua 定义）
			UserData = 50,
		},
	},

}
