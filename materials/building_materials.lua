dofile("ui/uihelper.lua")

StandardMinLength = 35
StandardMaxLength = 165
StandardMaxLinkLength = 230


local b = FindMaterial("bracing")
if b then
	b.Stiffness = b.Stiffness * 3
	 b.HitPoints = b.HitPoints * 1.8
	b.MetalBuildCost = b.MetalBuildCost / 4
	b.EnergyBuildCost = b.EnergyBuildCost / 4
end
local bb = FindMaterial("backbracing")
if bb then
	bb.Stiffness = bb.Stiffness * 3
	 bb.HitPoints = bb.HitPoints * 1.8
	bb.MetalBuildCost = bb.MetalBuildCost / 4
	bb.EnergyBuildCost = bb.EnergyBuildCost / 4
end
local ar = FindMaterial("armour")
if ar then
	ar.Stiffness = ar.Stiffness * 3
	ar.HitPoints = ar.HitPoints * 1.8
	ar.MetalBuildCost = ar.MetalBuildCost / 4
	ar.EnergyBuildCost = ar.EnergyBuildCost / 4
	ar.MetalRepairCost = ar.MetalRepairCost / 4
	ar.MetalReclaim = ar.MetalReclaim / 4
	ar.EnergyRepairCost = ar.EnergyRepairCost / 4
	ar.FullExtrusion = true
end
local dor = FindMaterial("door")
if dor then
	dor.Stiffness = dor.Stiffness * 3
	dor.HitPoints = dor.HitPoints * 1.8
	dor.MetalBuildCost = dor.MetalBuildCost / 4
	dor.EnergyBuildCost = dor.EnergyBuildCost / 4
    dor.MetalRepairCost = dor.MetalRepairCost / 4
	dor.MetalReclaim = dor.MetalReclaim / 4
	dor.EnergyRepairCost = dor.EnergyRepairCost / 4
	dor.FullExtrusion = true
end



local function ButtonSpriteMaterials(name)
    table.insert(Sprites,
    {
        Name = "hud-"..name.."-icon",
        States =
        {
            Normal = { Frames = {{ texture = path .. "/ui/textures/icons/"..name.."-A.dds", bottom = 0.664 },},},
            Rollover = { Frames = {{ texture = path .. "/ui/textures/icons/"..name.."-R.dds", bottom = 0.664 },},},
            Pressed = { Frames = {{ texture = path .. "/ui/textures/icons/"..name.."-S.dds", bottom = 0.664 },},},
            Disabled = { Frames = {{ texture = path .. "/ui/textures/icons/"..name.."-D.dds", bottom = 0.664 },},},
        },
    })
end
-- RegisterApplyMod(function()
--     for k, v in ipairs(Sprites) do
--         Log(v)
--     end
-- end)


local function buildSprites(name)
    table.insert(Sprites, {
        Name = name,
        States = {
            Normal = {
                Frames = {
                    {
                        texture = path .. "/materials/"..name..".dds",
                        duration = 0.05
                    },
                    {
                        texture = path .. "/materials/"..name.."_damaged_1.dds",
                        duration = 0.3
                    },
                    {
                        texture = path .. "/materials/"..name.."_damaged_2.dds",
                        duration = 0.3
                    },
                    {
                        texture = path .. "/materials/"..name.."_damaged_3.dds",
                        duration = 0.351
                    },
                    mipmap = true,
                    repeatS = true
                }
            }
        }
    })
end

local ArmorTemplate = {
    KeySpriteByDamage = true,
    Stiffness = 500000,
    MaxCompression = 0.9,
    MaxExpansion = 1.1,
    MinLength = StandardMinLength,
    MaxLength = StandardMaxLength,
    MaxLinkLength = StandardMaxLinkLength,
    Mass = 0.5,
    AirDrag = 6.4,
    HitPoints = 1500,
    AbsorptionMomentumThreshold = 100,
    ReflectionMomentumThreshold = 3200,
    PenetrationMomentumThreshold = 8000,
    BeamPenetrationBlockDist = 180,
    RicochetVariationFactor = 0.02,
    SpeedLossFactor = 0.95,
    MetalBuildCost = 2.8/3.8,
    MetalRepairCost = 0.1,
    MetalReclaim = 0,
    EnergyBuildCost = 2.0/3.8,
    EnergyRepairCost = 0.2,
    EnergyReclaim = 0.0,
    EnergyRunCost = 0.0,
    BuildTime = 8,
    ScrapTime = 4,
    SupportsDevices = true,
    ReflectsBeams = false,
    Node = StandardNode,
    IsBehindDevices = false,
    AttachesCladding = true,
    FullExtrusion = true, -- 批量建造
    BuildEffect = "effects/build_armor.lua",
    DestroyEffect = "effects/armor_destroy.lua",
    IsFogOfWarArmour = true,
    NodeImpacts = {
        ["foundations"] = "effects/bounce_metal.lua",
        ["rocks01"] = "effects/bounce_metal.lua",
        ["default"] = "effects/bounce_metal.lua"
    }
}
local DoorTemplate = {
    KeySpriteByDamage = true,
    Stiffness = 500000,
    MaxCompression = 0.9,
    MaxExpansion = 1.1,
    MinLength = StandardMinLength,
    MaxLength = StandardMaxLength,
    MaxLinkLength = StandardMaxLinkLength,
    Mass = 0.5,
    AirDrag = 6.4,
    HitPoints = 1500,
    AbsorptionMomentumThreshold = 100,
    ReflectionMomentumThreshold = 3200,
    PenetrationMomentumThreshold = 8000,
    BeamPenetrationBlockDist = 180,
    RicochetVariationFactor = 0.02,
    SpeedLossFactor = 0.95,
    MetalBuildCost = 2.9/3.7,
    MetalRepairCost = 0.1,
    MetalReclaim = 0.0,
    EnergyBuildCost = 2.2/3.7,
    EnergyRepairCost = 0.2,
    EnergyReclaim = 0.0,
    EnergyRunCost = 0.0,
    BuildTime = 8,
    ScrapTime = 4,
    SupportsDevices = true,
    ReflectsBeams = false,
    Node = StandardNode,
    IsBehindDevices = false,
    AttachesCladding = true,
    FullExtrusion = true, -- 批量建造
    BuildEffect = "effects/build_armor.lua",
    DestroyEffect = "effects/armor_destroy.lua",
    IsFogOfWarArmour = true,
    NodeImpacts = {
        ["foundations"] = "effects/bounce_metal.lua",
        ["rocks01"] = "effects/bounce_metal.lua",
        ["default"] = "effects/bounce_metal.lua"
    }
}
buildSprites("BA_armor")
buildSprites("BA_armor1")
buildSprites("BA_armor2")
buildSprites("BA_armor3")
buildSprites("BA_armor4")

ButtonSpriteMaterials("BA_armor")
ButtonSpriteMaterials("BA_armor1")
ButtonSpriteMaterials("BA_armor2")
ButtonSpriteMaterials("BA_armor3")
ButtonSpriteMaterials("BA_armor4")
ButtonSpriteMaterials("BA_door")
ButtonSpriteMaterials("BA_door1")
ButtonSpriteMaterials("BA_door2")
ButtonSpriteMaterials("BA_door3")
ButtonSpriteMaterials("BA_door4")


--背景
buildSprites("BA_armor_b")
ButtonSpriteMaterials("BA_armor_b")


table.insert(Materials, IndexOfMaterial("shield"),
             InheritMaterial(ArmorTemplate, {
    SaveName = "BA_armor",
    Icon = "hud-BA_armor-icon",
    Sprite = "BA_armor",
    Detail = "hud-detail-armor",
    HitPoints = 1500 / 1.2,
    RenderOrder = 5,
    DoorTargetSaveName = "bracing",
    ForegroundTargetSaveName = "bracing",
    FogOfWarTargetSaveName = "bracing",
    PostCreateTargetSaveName = "bracing",
    RecessionTargetSaveName = "backbracing",
    WeaponRecession = true, -- only recess the armor into a door when in the way of a weapon
    DoorOnClearanceOverlap = true,
    SelectEffect = "ui/hud/materials/ui_materials"
}))

table.insert(Materials, IndexOfMaterial("shield"),
             InheritMaterial(ArmorTemplate, {

    SaveName = "BA_armor_b",
    Icon = "hud-BA_armor_b-icon",
    Detail = "hud-detail-armor",
    Sprite = "BA_armor_b",
    RenderOrder = 5,
    DoorTargetSaveName = "BA_door",
    ForegroundTargetSaveName = "BA_armor",
    FogOfWarTargetSaveName = "BA_armor",
    HitPoints = 500,
    Mass = 0.3,
    MetalBuildCost = 2.8/4,
    EnergyBuildCost = 2.2/4,
    WeaponRecession = true,
    DoorOnClearanceOverlap = true,
    SupportsDevices = false,
    PoweredByDeviceOverlap = true,
    CollidesWithFriendlyProjectiles = false,
    CollidesWithEnemyProjectiles = false,
    CollidesWithFriendlyBeams = false,
    CollidesWithEnemyBeams = true,
    IsBehindDevices = true,
    AttachesCladding = true,
    BackgroundCladding = true,
    CollidesWithWind = false,
    ConductsPower = true,
    FullExtrusion = true,
    SelectEffect = "ui/hud/materials/ui_materials"
}))
table.insert(Materials, IndexOfMaterial("shield"),
             InheritMaterial(DoorTemplate, {
    SaveName = "BA_door",
    Icon = "hud-BA_door-icon",
    Detail = "hud-detail-door",
    Sprite = "door-rail",
    SpriteDoor = "BA_armor",
    RenderOrder = 6,
    IsDoor = true,
    DoorSpeed = 50,
    DoorCap = "materials/door_cap.dds",
    HitPoints = 1500 / 1.2,
    MinLength = 49,
    BackgroundCladding = true,
    IsBehindDevices = false,
    RepairRateMultiplier = 1.5, 
    PostCreateMaterialAlways = true, 
    PostCreateTargetSaveName = "bracing",
    RecessionTargetSaveName = "backbracing",
    DoorTargetSaveName = "door",
    WeaponRecession = true,
    ArmorRemovalTargetSaveName = "bracing",
    FogOfWarTargetSaveName = "bracing",
    BuildEffect = "effects/build_door.lua",
    OpenEffect = "effects/operate_door.lua",
    CloseEffect = "effects/operate_door.lua",
    SelectEffect = "ui/hud/materials/ui_materials"
}))
table.insert(Materials, IndexOfMaterial("shield"),
             InheritMaterial(ArmorTemplate, {
    SaveName = "BA_armor1",
    Icon = "hud-BA_armor1-icon",
    Sprite = "BA_armor1",
    Detail = "hud-detail-armor",
    RenderOrder = 5,
    DoorTargetSaveName = "bracing",
    ForegroundTargetSaveName = "bracing",
    FogOfWarTargetSaveName = "bracing",
    PostCreateTargetSaveName = "bracing",
    RecessionTargetSaveName = "backbracing",
    WeaponRecession = true, -- only recess the armor into a door when in the way of a weapon
    DoorOnClearanceOverlap = true,
    SelectEffect = "ui/hud/materials/ui_materials"
}))
table.insert(Materials, IndexOfMaterial("shield"),
             InheritMaterial(DoorTemplate, {
    SaveName = "BA_door1",
    Icon = "hud-BA_door1-icon",
    Detail = "hud-detail-door",
    Sprite = "door-rail",
    SpriteDoor = "BA_armor1",
    RenderOrder = 6,
    IsDoor = true,
    DoorSpeed = 50,
    DoorCap = "materials/door_cap.dds",
    MinLength = 49,
    BackgroundCladding = true,
    IsBehindDevices = false,
    RepairRateMultiplier = 1.5, 
    PostCreateMaterialAlways = true, 
    PostCreateTargetSaveName = "bracing",
    RecessionTargetSaveName = "backbracing",
    DoorTargetSaveName = "door",
    WeaponRecession = true,
    ArmorRemovalTargetSaveName = "bracing",
    FogOfWarTargetSaveName = "bracing",
    BuildEffect = "effects/build_door.lua",
    OpenEffect = "effects/operate_door.lua",
    CloseEffect = "effects/operate_door.lua",
    SelectEffect = "ui/hud/materials/ui_materials"
}))

table.insert(Materials, IndexOfMaterial("shield"),
             InheritMaterial(ArmorTemplate, {
    SaveName = "BA_armor2",
    Icon = "hud-BA_armor2-icon",
    Sprite = "BA_armor2",
    Detail = "hud-detail-armor",
    RenderOrder = 5,
    DoorTargetSaveName = "bracing",
    ForegroundTargetSaveName = "bracing",
    FogOfWarTargetSaveName = "bracing",
    PostCreateTargetSaveName = "bracing",
    RecessionTargetSaveName = "backbracing",
    WeaponRecession = true, -- only recess the armor into a door when in the way of a weapon
    DoorOnClearanceOverlap = true,
    SelectEffect = "ui/hud/materials/ui_materials"
}))
table.insert(Materials, IndexOfMaterial("shield"),
             InheritMaterial(DoorTemplate, {
    SaveName = "BA_door2",
    Icon = "hud-BA_door2-icon",
    Detail = "hud-detail-door",
    Sprite = "door-rail",
    SpriteDoor = "BA_armor2",
    RenderOrder = 6,
    IsDoor = true,
    DoorSpeed = 50,
    DoorCap = "materials/door_cap.dds",
    MinLength = 49,
    BackgroundCladding = true,
    IsBehindDevices = false,
    RepairRateMultiplier = 1.5, 
    PostCreateMaterialAlways = true, 
    PostCreateTargetSaveName = "bracing",
    RecessionTargetSaveName = "backbracing",
    DoorTargetSaveName = "door",
    WeaponRecession = true,
    ArmorRemovalTargetSaveName = "bracing",
    FogOfWarTargetSaveName = "bracing",
    BuildEffect = "effects/build_door.lua",
    OpenEffect = "effects/operate_door.lua",
    CloseEffect = "effects/operate_door.lua",
    SelectEffect = "ui/hud/materials/ui_materials"
}))


table.insert(Materials, IndexOfMaterial("shield"),
             InheritMaterial(ArmorTemplate, {
    SaveName = "BA_armor3",
    Icon = "hud-BA_armor3-icon",
    Sprite = "BA_armor3",
    Detail = "hud-detail-armor",
    RenderOrder = 5,
    MetalBuildCost = 2.8/4,
    EnergyBuildCost = 2.0/4,
    DoorTargetSaveName = "bracing",
    ForegroundTargetSaveName = "bracing",
    FogOfWarTargetSaveName = "bracing",
    PostCreateTargetSaveName = "bracing",
    RecessionTargetSaveName = "backbracing",
    WeaponRecession = true, -- only recess the armor into a door when in the way of a weapon
    DoorOnClearanceOverlap = true,
    SelectEffect = "ui/hud/materials/ui_materials"
}))
table.insert(Materials, IndexOfMaterial("shield"),
             InheritMaterial(DoorTemplate, {
    SaveName = "BA_door3",
    Icon = "hud-BA_door3-icon",
    Detail = "hud-detail-door",
    Sprite = "door-rail",
    SpriteDoor = "BA_armor3",
    RenderOrder = 6,
    IsDoor = true,
    DoorSpeed = 50,
    DoorCap = "materials/door_cap.dds",
    MinLength = 49,
    MetalBuildCost = 2.9/4,
    EnergyBuildCost = 2.2/4,
    BackgroundCladding = true,
    IsBehindDevices = false,
    RepairRateMultiplier = 1.5, 
    PostCreateMaterialAlways = true, 
    PostCreateTargetSaveName = "bracing",
    RecessionTargetSaveName = "backbracing",
    DoorTargetSaveName = "door",
    WeaponRecession = true,
    ArmorRemovalTargetSaveName = "bracing",
    FogOfWarTargetSaveName = "bracing",
    BuildEffect = "effects/build_door.lua",
    OpenEffect = "effects/operate_door.lua",
    CloseEffect = "effects/operate_door.lua",
    SelectEffect = "ui/hud/materials/ui_materials"
}))


table.insert(Materials, IndexOfMaterial("shield"),
             InheritMaterial(ArmorTemplate, {
    SaveName = "BA_armor4",
    Icon = "hud-BA_armor4-icon",
    Sprite = "BA_armor4",
    Detail = "hud-detail-armor",
    RenderOrder = 5,
    DoorTargetSaveName = "bracing",
    ForegroundTargetSaveName = "bracing",
    FogOfWarTargetSaveName = "bracing",
    PostCreateTargetSaveName = "bracing",
    RecessionTargetSaveName = "backbracing",
    WeaponRecession = true, -- only recess the armor into a door when in the way of a weapon
    DoorOnClearanceOverlap = true,
    SelectEffect = "ui/hud/materials/ui_materials"
}))
table.insert(Materials, IndexOfMaterial("shield"),
             InheritMaterial(DoorTemplate, {
    SaveName = "BA_door4",
    Icon = "hud-BA_door4-icon",
    Detail = "hud-detail-door",
    Sprite = "door-rail",
    SpriteDoor = "BA_armor4",
    RenderOrder = 6,
    IsDoor = true,
    DoorSpeed = 50,
    DoorCap = "materials/door_cap.dds",
    MinLength = 49,
    BackgroundCladding = true,
    IsBehindDevices = false,
    RepairRateMultiplier = 1.5, 
    PostCreateMaterialAlways = true, 
    PostCreateTargetSaveName = "bracing",
    RecessionTargetSaveName = "backbracing",
    DoorTargetSaveName = "door",
    WeaponRecession = true,
    ArmorRemovalTargetSaveName = "bracing",
    FogOfWarTargetSaveName = "bracing",
    BuildEffect = "effects/build_door.lua",
    OpenEffect = "effects/operate_door.lua",
    CloseEffect = "effects/operate_door.lua",
    SelectEffect = "ui/hud/materials/ui_materials"
}))
























-- ============================================================================
--  BACU Ree —— AT力场门 / Shield Door
-- ----------------------------------------------------------------------------
--  新增材料，不修改原版 door / shield。
--
--  设计（Q2 = B）：门的开合与护盾互相独立，护盾恒开（断电除外）。
--                 开门时护盾仍在工作，只是物理上让出了通路，起不到防护作用。
--                 OpenEffect/CloseEffect 归滑门使用，指向 shield 的
--                 disable/warmup 脚本，让开关门带护盾上/下线的音画。
--                 充能时间见下方 WarmUpTime / WarmUpTimeDisabled。
--
--  贴图来自原版 door / shield，经「明度梯度映射」生成紫色，alpha 逐字节保留。
-- ============================================================================

if not Materials then
	Log("BACU Ree: Materials table missing, Shield Door not registered")
	return
end

-- ---------------------------------------------------------------------------
--  可调常量
-- ---------------------------------------------------------------------------

-- 门速：原版门 DoorSpeed = 50，175% -> 87.5
-- 注：db/constants.lua 有 FastDoorSpeedMinimum = 80，87.5 会跨过该阈值被归为
--     "fast door"（ai.lua 用 FIREFLAG_IGNOREFASTDOORS / RAY_EXCLUDE_FASTDOORS 处理）。
--     工坊成品盾门用的是 DoorSpeed = 100，同样跨阈值且正常发布运行，故此处照用。
--     若进游戏发现 AI 行为异常，改成 79 即可，无需改动其它地方。
local SHIELDDOOR_SPEED = 87.5

-- ---------------------------------------------------------------------------
--  取值总规则（你指定的字段优先，其余按下列规则）：
--    · 防御特性   -> 取原版 shield
--    · 运动特性   -> 取原版 door
--    · 其余未指定 -> 沿用原版 door（它继承自 Armor 基类）
-- ---------------------------------------------------------------------------

-- ============================================================================
--  精灵定义
--  注意区分：Sprite / SpriteDoor 必须是「精灵名」（原版带 repeatS 平铺），
--             DoorCap / SpriteDeactivated / SpriteDoorDeactivated 是「裸贴图路径」。
--  参考的工坊 mod 把 Sprite 写成了裸路径，会丢失 repeatS，轨道会被拉伸而不平铺，
--  这里按原版结构写成正规精灵。
-- ============================================================================

table.insert(Sprites,
{
	-- 轨道：对应原版 door-rail 精灵（单帧 + repeatS）
	Name = "shielddoor-rail",
	States =
	{
		Normal =
		{
			Frames =
			{
				{ texture = path .. "/materials/shielddoor_rail.png", duration = 1 },
				mipmap = true,
				repeatS = true,
			},
			NextState = "Normal",
		},
	},
})

table.insert(Sprites,
{
	-- 门板：紫色能量场，对应原版 energy_shield 精灵
	-- 5 帧乒乓循环 01->02->03->02->01，与原版 shield 完全一致
	Name = "shielddoor-energy",
	States =
	{
		Normal =
		{
			Frames =
			{
				{ texture = path .. "/materials/shielddoor_energy_01.png" },
				{ texture = path .. "/materials/shielddoor_energy_02.png" },
				{ texture = path .. "/materials/shielddoor_energy_03.png" },
				{ texture = path .. "/materials/shielddoor_energy_02.png" },
				{ texture = path .. "/materials/shielddoor_energy_01.png" },

				duration = 0.21,
				blendColour = false,
				blendCoordinates = false,
				mipmap = true,
				repeatS = true,
			},
			NextState = "Normal",
		},
	},
})

-- ============================================================================
--  HUD 图标 / detail 图
--
--  这里手动写精灵而不用 uihelper 的 ButtonSprite / DetailSprite，
--  原因是那两个辅助函数把扩展名硬编码成 ".dds"：
--      texture = path .. filename .. "-A.dds"
--  而本 mod 输出的是 .png（引擎按 basename 找图，已验证可行）。
--  UV 参数与原版逐字段对齐：
--      bottom = 0.664                      —— 同原版 hud-door-icon / hud-armor-icon
--      bottom = 0.9218, right = 0.748      —— 同 uihelper.lua 的 DetailSprite
-- ============================================================================

table.insert(Sprites,
{
	Name = "hud-shielddoor-icon",
	States =
	{
		Normal   = { Frames = {{ texture = path .. "/ui/textures/HUD/Materials-ShieldDoor-A.png", bottom = 0.664 },},},
		Rollover = { Frames = {{ texture = path .. "/ui/textures/HUD/Materials-ShieldDoor-R.png", bottom = 0.664 },},},
		Pressed  = { Frames = {{ texture = path .. "/ui/textures/HUD/Materials-ShieldDoor-S.png", bottom = 0.664 },},},
		Disabled = { Frames = {{ texture = path .. "/ui/textures/HUD/Materials-ShieldDoor-D.png", bottom = 0.664 },},},
	},
})

table.insert(Sprites,
{
	Name = "hud-detail-shielddoor",
	States =
	{
		Normal = { Frames = {{ texture = path .. "/ui/textures/HUD/detail/HUD-Details-ShieldDoor.png", bottom = 0.9218, right = 0.748 },},},
	},
})

-- ============================================================================
--  材料定义
-- ============================================================================

local shielddoor =
{
	-- ======================= 身份 =======================
	SaveName     = "shielddoor",
	Prerequisite = "BA_Z",                     -- 与 MaterialBook 同一个科技（什亭之匣）

	Icon         = "hud-shielddoor-icon",
	Detail       = "hud-detail-shielddoor",

	-- 按 Q17：不加 Context，因此不出现在右键转换环里
	-- （原版 solar / rope / fuse 同样是这个状态）

	-- ======================= 渲染 =======================
	RenderOrder        = 4.5,                  -- 原版 shield=4 / armour=5，取中间
	Sprite             = "shielddoor-rail",    -- 轨道（紫色化门轨）
	SpriteDoor         = "shielddoor-energy",  -- 门板（紫色能量场，3 帧流动）
	DoorCap            = path .. "/materials/shielddoor_cap.png",

	-- 断电贴图：两个字段分管不同部位，缺一不可
	SpriteDeactivated     = path .. "/materials/shielddoor_deactivated.png",
	SpriteDoorDeactivated = path .. "/materials/shielddoor_deactivated.png",

	KeySpriteByDamage  = true,
	AttachesCladding   = true,
	BackgroundCladding = true,
	IsBehindDevices    = false,
	IsFogOfWarArmour   = true,

	-- 物理外形：不做完整挤出。两个成品盾门 mod
	-- （月光指挥官 commander-cf-moonshine、紫色烟雾 2757168278）都设了 false。
	FullExtrusion      = false,

	-- ======================= 门特性（取门） =======================
	IsDoor                   = true,
	DoorSpeed                = SHIELDDOOR_SPEED,
	DoorSpeedClose           = SHIELDDOOR_SPEED,

	-- 减小门帽的阻挡体积。原版 door 不写这个字段；
	-- 依据：月光指挥官 commander-cf-moonshine 给三种盾门都设了 10，
	--       skirmish mod 也给 vanilla door 设了 10，注释为 "so cap has reduced obstruction"。
	DoorOpenMax              = 10,
	MinLength                = 40,             -- 你指定（原 50）
	MaxLength                = 180,            -- 你指定（原 150）
	MaxLinkLength            = 218,
	RepairRateMultiplier     = 4.29,           -- 修复时间 -65% -> 速率 /0.35（原 1.5）
	WeaponRecession          = true,
	DoorTargetSaveName       = "door",
	PostCreateMaterialAlways = true,
	PostCreateTargetSaveName = "bracing",
	RecessionTargetSaveName  = "backbracing",
	ArmorRemovalTargetSaveName = "bracing",
	FogOfWarTargetSaveName   = "bracing",
	-- ⚠ AbsorptionMomentumThreshold 是【死字段】：它不存在于 Forts.exe 的符号表里
	-- （原版和约 490 个工坊文件都写了它，但引擎没有读取者）。
	-- 保留仅为与周边材料写法一致，改它不会有任何效果。
	AbsorptionMomentumThreshold  = 50,
	PenetrationMomentumThreshold = 100000,     -- 原 4000；加农炮 Impact=20000 会被穿透，抬高以免炮弹直接穿过去
	BeamPenetrationBlockDist     = 90,

	-- 角度应力免疫（Q21=A）。原版 rope / fuse 用同样的 360 表示「不会因形变断裂」；
	-- 原版 door 没有这两个字段，所以普通门会被应力扯断。
	AngleStressPrimaryThreshold   = 360,
	AngleStressSecondaryThreshold = 360,

	-- ======================= 盾特性（取盾） =======================
	ReflectsBeams               = true,
	ConductsPower               = true,
	CollidesWithWind            = false,

	-- ---- 光束/弹射物通行规则（QA1）----
	-- 开盾时：弹射物【双方都拦】（不设这两个字段 = 默认全碰撞）
	--         友方激光【穿过】
	--         敌方激光【碰撞 -> 被 ReflectsBeams 反射】
	-- 断电时：全部穿过（由引擎的护盾失效逻辑处理，见 QA2）
	-- 这个组合照抄原版 backbracing（building_materials.lua:703-704）的成熟写法。
	CollidesWithFriendlyBeams   = false,
	CollidesWithEnemyBeams      = true,

	-- 不可被点燃（你指定）。显式写 false：
	-- 本材料不是从 Armor 基类 InheritMaterial 出来的，不能指望继承默认值。
	CatchesFire                 = false,
	SpeedLossFactor             = 0.85,
	RicochetVariationFactor     = 0.01,
	ReflectionMomentumThreshold = 400,         -- 盾=400，门=1600，按「防御取盾」
	EnergyRunCost               = 0.4,         -- 你指定（原版盾 0.2）

	-- ---- 充能时间 ----
	-- WarmUpTime        : 预热时间
	-- WarmUpTimeDisabled: 被禁用后的预热时间
	--
	-- ⚠ 实测结论（第 2 轮诊断）：
	--     把 WarmUpTime=10 / WarmUpTimeDisabled=1 错开取值后，
	--     【断电恢复】和【破盾恢复】两个触发点都变成了 10 秒
	--     => 两者都由 WarmUpTime 管，WarmUpTimeDisabled 对这个材料不起作用。
	--     所以无法给两个触发点分别设值，只能取一个折中值 1.5 秒。
	--     WarmUpTimeDisabled 保留写入但不生效，仅作记录。
	--
	-- EMP 时长的额外限制见 weapons/projectile_list.lua。
	--
	-- 副作用：充能期间链接处于 LINK_WARMUP，引擎按 LinkWarmUpAlpha = 0.3
	-- （db/constants.lua:1241-1243）半透明绘制，可直接目视计时。
	WarmUpTime                  = 1.5,         -- 折中值：断电恢复 + 破盾恢复共用
	WarmUpTimeDisabled          = 1.5,         -- 实测不生效，保留仅为记录

	-- ======================= 数值（你指定） =======================
	HitPoints       = 1300,                    -- 你指定（原 800，本次加强）
	Stiffness       = 400000,                  -- 40W
	Mass            = 0.1,
	MetalBuildCost  = 0.8,
	EnergyBuildCost = 1,
	BuildTime       = 8,                       -- 原 9，你指定缩短到 8 秒

	-- ======================= 未指定，沿用门 =======================
	MaxCompression   = 0.90,
	MaxExpansion     = 1.10,
	AirDrag          = 6.4,
	MetalRepairCost  = 1.2,                    -- 原 1.0，你指定 +20%
	MetalReclaim     = 1.0,
	EnergyRepairCost = 4.2,                    -- 原 3.5，你指定 +20%
	EnergyReclaim    = 0.0,
	ScrapTime        = 4,
	SupportsDevices  = false,

	Node = StandardNode,

	-- ======================= 效果 / 音效 =======================
	-- 全部对齐原版 shield（building_materials.lua:889-895），
	-- 音效由这些脚本触发 FMOD bank，字段一致 => 音效一致。
	--
	-- 语义映射（Q2=B：护盾恒开，门的开合独立）：
	--    关门 -> shield_warmup  护盾上线（"激活时"）
	--    开门 -> shield_disable 护盾下线（"未激活时"）
	-- 注意：原版 door 的 OpenEffect/CloseEffect 指向 operate_door.lua，
	--       而那个文件是空的（Effects = {}，仅有一段注释掉的 door_open 音效），
	--       所以换掉它不会丢失任何门的原有音效。
	--       同时 DestroyEffect 由 armor_destroy（金属碎裂）换成 shield_destroy
	--       （能量爆散 + 震屏），这也正是你要的"摧毁时跟盾一致"。
	BuildEffect   = "effects/build_shield.lua",
	DestroyEffect = "effects/shield_destroy.lua",
	OpenEffect    = "effects/shield_disable.lua",
	CloseEffect   = "effects/shield_warmup.lua",
	EnableEffect  = "effects/shield_enable.lua",
	DisableEffect = "effects/shield_disable.lua",
	WarmupEffect  = "effects/shield_warmup.lua",
	SelectEffect  = "ui/hud/materials/ui_materials",

	NodeImpacts =
	{
		["foundations"] = "effects/bounce_metal.lua",
		["rocks01"]     = "effects/bounce_metal.lua",
		["default"]     = "effects/bounce_metal.lua",
	},
}

table.insert(Materials, shielddoor)
