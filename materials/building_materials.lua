dofile("ui/uihelper.lua")

StandardMinLength = 35
StandardMaxLength = 165
StandardMaxLinkLength = 230


local b = FindMaterial("bracing")
if b then
	b.Stiffness = b.Stiffness * 3
	 b.HitPoints = b.HitPoints * 1.8
	b.MetalBuildCost = b.MetalBuildCost / 3
	b.EnergyBuildCost = b.EnergyBuildCost / 3
end
local bb = FindMaterial("backbracing")
if bb then
	bb.Stiffness = bb.Stiffness * 3
	 bb.HitPoints = bb.HitPoints * 1.8
	bb.MetalBuildCost = bb.MetalBuildCost / 3
	bb.EnergyBuildCost = bb.EnergyBuildCost / 3
end
local ar = FindMaterial("armour")
if ar then
	ar.Stiffness = ar.Stiffness * 3
	ar.HitPoints = ar.HitPoints * 2
	ar.MetalBuildCost = ar.MetalBuildCost / 3
	ar.EnergyBuildCost = ar.EnergyBuildCost / 3
	ar.MetalRepairCost = ar.MetalRepairCost / 3
	ar.MetalReclaim = ar.MetalReclaim / 3
	ar.EnergyRepairCost = ar.EnergyRepairCost / 3
	ar.FullExtrusion = true
end
local dor = FindMaterial("door")
if dor then
	dor.Stiffness = dor.Stiffness * 3
	dor.HitPoints = dor.HitPoints * 2
	dor.MetalBuildCost = dor.MetalBuildCost / 3
	dor.EnergyBuildCost = dor.EnergyBuildCost / 3
    dor.MetalRepairCost = dor.MetalRepairCost / 3
	dor.MetalReclaim = dor.MetalReclaim / 3
	dor.EnergyRepairCost = dor.EnergyRepairCost / 3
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


local function buildSprites(name, ext)
ext = ext or "dds"
    table.insert(Sprites, {
        Name = name,
        States = {
            Normal = {
                Frames = {
                    {
                        texture = path .. "/materials/"..name.."."..ext,
                        duration = 0.05
                    },
                    {
                        texture = path .. "/materials/"..name.."_damaged_1."..ext,
                        duration = 0.3
                    },
                    {
                        texture = path .. "/materials/"..name.."_damaged_2."..ext,
                        duration = 0.3
                    },
                    {
                        texture = path .. "/materials/"..name.."_damaged_3."..ext,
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
    AbsorptionMomentumThreshold = 120,
    ReflectionMomentumThreshold = 1000,
    PenetrationMomentumThreshold = 6000,
    BeamPenetrationBlockDist = 220,
    RicochetVariationFactor = 0.02,
    SpeedLossFactor = 0.9,
    MetalBuildCost = 1,
    MetalRepairCost = 0.25,
    MetalReclaim = 0.5,
    EnergyBuildCost = 0.9,
    EnergyRepairCost = 0.2,
    EnergyReclaim = 0,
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
    AbsorptionMomentumThreshold = 120,
    ReflectionMomentumThreshold = 1000,
    PenetrationMomentumThreshold = 6000,
    BeamPenetrationBlockDist = 220,
    RicochetVariationFactor = 0.02,
    SpeedLossFactor = 0.9,
    MetalBuildCost = 1.1,
    MetalRepairCost = 0.3,
    MetalReclaim = 0.55,
    EnergyBuildCost = 1,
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
-- 4 级钢板/门共 10 个图标名（B9）；BA_armor_b 单独处理
local BA_ARMOR_NAMES = {"BA_armor", "BA_armor1", "BA_armor2", "BA_armor3", "BA_armor4"}
local BA_DOOR_NAMES = {"BA_door", "BA_door1", "BA_door2", "BA_door3", "BA_door4", "BA_compositeDoor"}
for index = 1, #BA_ARMOR_NAMES do
    buildSprites(BA_ARMOR_NAMES[index])
end
for index = 1, #BA_ARMOR_NAMES do
    ButtonSpriteMaterials(BA_ARMOR_NAMES[index])
end
for index = 1, #BA_DOOR_NAMES do
    ButtonSpriteMaterials(BA_DOOR_NAMES[index])
end

-- 复合装甲材质纹理：未压缩 DDS + 完整 mip 链（精灵 mipmap=true，缺 mip 会花屏）
buildSprites("BA_composite")
ButtonSpriteMaterials("BA_composite")


--背景
buildSprites("BA_armor_b")
ButtonSpriteMaterials("BA_armor_b")


-- 材质详情卡：注册 hud-detail-<SaveName> 并返回该 sprite 名（贴图 ui/textures/HUD/detail/HUD-Details-<SaveName>.png）
function BA_MaterialDetail(saveName)
    local detailName = "hud-detail-" .. saveName
    table.insert(Sprites,
    {
        Name = detailName,
        States =
        {
            Normal = { Frames = {{ texture = path .. "/ui/textures/HUD/detail/HUD-Details-" .. saveName .. ".png", bottom = 0.9218, right = 0.748 },},},
        },
    })
    return detailName
end


table.insert(Materials, IndexOfMaterial("shield"),
             InheritMaterial(ArmorTemplate, {
    SaveName = "BA_armor",
    Icon = "hud-BA_armor-icon",
    Sprite = "BA_armor",
    Detail = BA_MaterialDetail("BA_armor"),
    HitPoints = 1500 / 1.2,
    RenderOrder = 5,
    MetalBuildCost = 0.8,
    EnergyBuildCost = 0.6,
    RepairRateMultiplier = 2,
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
    Detail = BA_MaterialDetail("BA_armor_b"),
    Sprite = "BA_armor_b",
    RenderOrder = 5,
    DoorTargetSaveName = "BA_door",
    ForegroundTargetSaveName = "BA_armor",
    FogOfWarTargetSaveName = "BA_armor",
    HitPoints = 750,
    Mass = 0.3,
    MetalBuildCost = 0.4,
    EnergyBuildCost = 0.3,
    RepairRateMultiplier = 2,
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
    Detail = BA_MaterialDetail("BA_door"),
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
    MetalBuildCost = 0.9,
    EnergyBuildCost = 0.7,
    RepairRateMultiplier = 2,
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
-- 4 级 BA 钢板 / 门（B9）：公共字段抽模板，等级只差名字
-- 注意：SaveName / Sprite / Icon / SpriteDoor 与旧定义完全一致，外部按名字引用
-- ============================================================================
local BA_ARMOR_TIER_COMMON = {
    RenderOrder = 5,
    MetalBuildCost = 1,
    EnergyBuildCost = 0.9,
    RepairRateMultiplier = 2,
    DoorTargetSaveName = "bracing",
    ForegroundTargetSaveName = "bracing",
    FogOfWarTargetSaveName = "bracing",
    PostCreateTargetSaveName = "bracing",
    RecessionTargetSaveName = "backbracing",
    WeaponRecession = true, -- only recess the armor into a door when in the way of a weapon
    DoorOnClearanceOverlap = true,
    SelectEffect = "ui/hud/materials/ui_materials"
}
local BA_DOOR_TIER_COMMON = {
    Sprite = "door-rail",
    RenderOrder = 6,
    IsDoor = true,
    DoorSpeed = 50,
    DoorCap = "materials/door_cap.dds",
    MinLength = 49,
    BackgroundCladding = true,
    IsBehindDevices = false,
    MetalBuildCost = 1.1,
    EnergyBuildCost = 1,
    RepairRateMultiplier = 2.5,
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
}
local BA_MATERIAL_TIERS = {"1", "2", "3", "4"}
for index = 1, #BA_MATERIAL_TIERS do
    local suffix = BA_MATERIAL_TIERS[index] -- 当前等级后缀（1/2/3/4）
    local armorOverride = {
        SaveName = "BA_armor" .. suffix,
        Icon = "hud-BA_armor" .. suffix .. "-icon",
        Sprite = "BA_armor" .. suffix,
        Detail = BA_MaterialDetail("BA_armor" .. suffix)
    }
    for key, value in pairs(BA_ARMOR_TIER_COMMON) do armorOverride[key] = value end
    table.insert(Materials, IndexOfMaterial("shield"),
                 InheritMaterial(ArmorTemplate, armorOverride))

    local doorOverride = {
        SaveName = "BA_door" .. suffix,
        Icon = "hud-BA_door" .. suffix .. "-icon",
        SpriteDoor = "BA_armor" .. suffix,
        Detail = BA_MaterialDetail("BA_door" .. suffix)
    }
    for key, value in pairs(BA_DOOR_TIER_COMMON) do doorOverride[key] = value end
    table.insert(Materials, IndexOfMaterial("shield"),
                 InheritMaterial(DoorTemplate, doorOverride))
end

if not Materials then
	Log("BACU Ree: Materials table missing, Shield Door not registered")
	return
end

-- 复合装甲（20 分钟解锁，军绿）：基准 = ArmorTemplate，带 * 的按系数放大
local BA_COMPOSITE_SHAPE = {
	Stiffness = 500000 * 1.4,
	Mass = 0.5 * 1.2,
	HitPoints = 1500 * 1.8,
	MetalBuildCost = 1 * 2,
	MetalRepairCost = 0.25 * 2,
	MetalReclaim = 0.5 * 2,
	EnergyBuildCost = 0.9 * 2,
	EnergyRepairCost = 0.2 * 2,
	BuildTime = 8 * 1.25,
	ScrapTime = 4 * 1.25,
}
local BA_COMPOSITE_ARMOR = {
	SaveName = "BA_composite",
	Icon = "hud-BA_composite-icon",
	Sprite = "BA_composite",
	Detail = BA_MaterialDetail("BA_composite"),
}
for key, value in pairs(BA_COMPOSITE_SHAPE) do BA_COMPOSITE_ARMOR[key] = value end
for key, value in pairs(BA_ARMOR_TIER_COMMON) do
	if BA_COMPOSITE_ARMOR[key] == nil then BA_COMPOSITE_ARMOR[key] = value end
end
table.insert(Materials, IndexOfMaterial("shield"), InheritMaterial(ArmorTemplate, BA_COMPOSITE_ARMOR))

local BA_COMPOSITE_DOOR = {
	SaveName = "BA_compositeDoor",
	Icon = "hud-BA_compositeDoor-icon",
	SpriteDoor = "BA_composite",
	Detail = BA_MaterialDetail("BA_compositeDoor"),
}
for key, value in pairs(BA_COMPOSITE_SHAPE) do BA_COMPOSITE_DOOR[key] = value end
for key, value in pairs(BA_DOOR_TIER_COMMON) do
	if BA_COMPOSITE_DOOR[key] == nil then BA_COMPOSITE_DOOR[key] = value end
end
table.insert(Materials, IndexOfMaterial("shield"), InheritMaterial(DoorTemplate, BA_COMPOSITE_DOOR))

-- 复合装甲的显示开关在 script.lua 的 BA_HideCompositeMaterials() 里（运行时 EnableMaterial，20 分钟解锁）

local SHIELDDOOR_SPEED = 87.5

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


local shielddoor =
{
	SaveName     = "shielddoor",
	Prerequisite = "BA_Z",                     -- 与 MaterialBook 同一个科技（什亭之匣）
	Icon         = "hud-shielddoor-icon",
	Detail       = "hud-detail-shielddoor",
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
	FullExtrusion      = false,
	IsDoor                   = true,
	DoorSpeed                = SHIELDDOOR_SPEED,
	DoorSpeedClose           = SHIELDDOOR_SPEED,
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
	AbsorptionMomentumThreshold  = 200,
	PenetrationMomentumThreshold = 12000,
	AngleStressPrimaryThreshold   = 360,
	AngleStressSecondaryThreshold = 360,

	-- ======================= 盾特性（取盾） =======================
	ReflectsBeams               = true,
	ConductsPower               = true,
	CollidesWithWind            = false,

	CollidesWithFriendlyBeams   = false,
	CollidesWithEnemyBeams      = true,

	CatchesFire                 = false,
	SpeedLossFactor             = 0.85,
	RicochetVariationFactor     = 0.01,
	ReflectionMomentumThreshold = 7000,
	EnergyRunCost               = 0.25,
	WarmUpTime                  = 1.5,
	WarmUpTimeDisabled          = 1.5,    

	HitPoints       = 750,
	Stiffness       = 400000,                  -- 40W
	Mass            = 0.1,
	MetalBuildCost  = 0.8,
	EnergyBuildCost = 1,
	BuildTime       = 8,                       -- 原 9，你指定缩短到 8 秒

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
