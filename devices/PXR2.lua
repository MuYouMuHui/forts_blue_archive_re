-- 神名文字矿仓：青辉石矿仓（BA_PXR）的升级版
-- 获取方式：原版式升级 —— 源条目 BA_PXR 的 Upgrades 表 + 本条目 Enabled=false + Prerequisite="upgrade"
-- 升级时长：未在 Upgrades 里写 BuildDuration，因此使用本文件的 BuildTimeComplete（40 秒）
-- 贴图结构：照原版矿仓（devices/metal_store.lua）的插入方式 —— 箱体 base + 矿堆 head 两层精灵
ConstructEffect = "effects/device_upgrade.lua" -- 升级施工特效（与原版 mine2 一致）
CompleteEffect = "effects/device_complete.lua"

Scale = 1.0
SelectionWidth = 40.0
SelectionHeight = 40.0
SelectionOffset = { 0.0, -40.5 }
Mass = 75.0
HitPoints = 225.0 --生命值

EnergyProductionRate = 0.0 --电生产
MetalProductionRate = 0.0 --矿生产
EnergyStorageCapacity = 0.0 --电储存
MetalStorageCapacity = 1200.0 --矿储存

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
		Name = "PXR2-base",
		States =
		{
			Normal = { Frames = { { texture = path.."/devices/PXR2/base.png" }, mipmap = true, }, },
		},
	},
	{
		Name = "PXR2-head",
		States =
		{
			Normal = { Frames = { { texture = path.."/devices/PXR2/head.png" }, mipmap = true, }, },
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
	Name = "PXR2",
	Angle = 0,
	Pivot = { 0, -0.55 },
	PivotOffset = { 0, 0 },
	Sprite = "PXR2-base",

	ChildrenBehind =
	{
		{
			Name = "Head",
			Angle = 0,
			Pivot = { 0, 0 },
			PivotOffset = { 0, 0 },
			Offset = { 0, -0.8 }, -- 与原版矿仓一致（抬高过度会与箱体分层，别乱调）
			Sprite = "PXR2-head",
			UserData = 100,
		},
	},
	ChildrenInFront =
	{
	},
}
