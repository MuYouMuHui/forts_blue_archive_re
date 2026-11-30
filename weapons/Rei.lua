-- ============================================================================
-- 野正 莱依 (Rei)  |  千年科学学园 · 振动属性 · STRIKER
-- 已定（2026-11-30）：大型武器 | 建造 110s / 5400 金属 / 55000 能源 | 开火 COST 4 | 装填 28s
-- 设计原型：原版加农炮（高直伤 + 中等溅射）
-- EX「千年的第四棒!」：对圆形范围内的敌方造成攻击力 401% 的伤害
-- 台词：EX1 集中精神，能行！呜哇！ / EX2 放马过来！呜哇！ / EX3 就是这里！为什么！
-- 待定：
--   1) 射界 / 力度 / 伤害数值（直伤、溅射、半径）
--   2) 射弹 BA_Rei 还没写进 weapons/projectile_list.lua（含 Mat_type(...,5) 振动）
--   3) 光环贴图 weapons/Halo/Rei.dds、HUD 四态未做（立绘 ui/textures/character/Rei.png 已就位）
--   4) 特效 effects/Rei_fire|hit|trail 未建；FireEffect 暂为 nil（RoundsEachBurst 必须保持 1）
-- ============================================================================

Scale = 1.2

SelectionWidth = 60.0
SelectionHeight = 50
SelectionOffset = { 0.0, -50.5 }

RecessionBox =
{
   Size = { 200, 25 },

   Offset = { -300, -50 },

}
WeaponMass = 50.0
HitPoints = 700.0 --生命值
EnergyProductionRate = 0.0
MetalProductionRate = 0.0
EnergyStorageCapacity = 0.0
MetalStorageCapacity = 0.0
MinWindEfficiency = 1
MaxWindHeight = 0
MaxRotationalSpeed = 0

FireEffect = nil
ConstructEffect = "effects/device_upgrade.lua"
CompleteEffect = "effects/device_complete.lua"
DestroyEffect = "mods/BlueArchive/effects/Rei/Rei_explosion"
ReloadEffectOffset = -.5
Projectile = "BA_Rei"
BarrelLength = 100.0
MinFireClearance = 500
FireClearanceOffsetInner = 20
FireClearanceOffsetOuter = 40
ReloadTime = 28 --发射cd
ReloadTimeIncludesBurst = false
MinFireSpeed = 7000.0
MaxFireSpeed = 7001.0
MinFireRadius = 250.0
MaxFireRadius = 1000.0
MinVisibility = 0.3
MaxVisibilityHeight = 1000
MinFireAngle = -20
MaxFireAngle = 40
MouseSensitivityFactor = 0.6
KickbackMean = 50
KickbackStdDev = 7
PanDuration = 0
FireStdDev = 0.006 --子弹摇摆力度最大
FireStdDevAuto = 0.002 --子弹摇摆力度最小
Recoil = 50000
EnergyFireCost = 0.0 --发射电
MetalFireCost = 0 --发射矿
--爆炸造成伤害
StructureSplashDamage = 180 --伤害结构
StructureSplashDamageMaxRadius = 200--结构伤害最大
DeviceSplashDamage = 120--伤害设备
DeviceSplashDamageMaxRadius = 150 --设备伤害最大
DeviceSplashDamageDelay = 0.1 --爆炸延迟

ShowFireAngle = true
ShowFireSpeed = true
RoundsEachBurst = 1--发射次数（FireEffect 为 nil 时只能 1）
RoundPeriod = 0.02--发射间隔
ProjectilesEachRound = 1--每一次发射几发子弹

LaserScale = 1.2
LaserSightSolid = "laser_sight"
LaserSightDashed = "laser_sight_dashed"
DoorCloseDelay = 6
FireDelay = 0
dofile("effects/device_smoke.lua")
SmokeEmitter =
StandardDeviceSmokeEmitter


Sprites =
{
	{
		Name = "Rei-base",
		States =
		{
			Normal = { Frames = { { texture = path .. "/weapons/Halo/Rei.dds" }, mipmap = true, }, },
			Idle = Normal,
		},
	},
}

Root =
{
	Name = "Rei",
	Scale = 0.75,
	Angle = 0,
	Pivot = { 0.0, -0.4 },
	PivotOffset = { 0, 0 },
	Sprite = "Rei-base",
	UserData = 0,

	ChildrenBehind =
	{
		{
			Name = "Head",
			Angle = 0,
			Pivot = { 0.0, 0.15 },
			PivotOffset = { 0.0, 0 },
			Sprite = "BA_NULL",
			UserData = 50,

			ChildrenBehind =
			{
				{
					Name = "Barrel",
					Angle = 0,
					Pivot = { 0.0,-0.1 },
					PivotOffset = { 0, 0 },
					Sprite = "BA_NULL",
					UserData = 100,

				},
				{
					Name = "Hardpoint0",
					Angle = 90,
					Pivot = { 0, 0 },
					PivotOffset = { 0, 0 },
				},
				{
					Name = "LaserSight",
					Angle = 90,
					Pivot = { 0.0, 0.0 },
					PivotOffset = { 0, 0 },
				},
				{
					Name = "Chamber",
					Angle = 0,
					Pivot = { 0.0, 0.0 },
					PivotOffset = { 0, 0 },
				},
			},
		},
	},
}
