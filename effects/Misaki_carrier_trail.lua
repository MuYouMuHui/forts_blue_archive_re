-- 美咲空爆母弹：蓝白三层拖尾，代替不可见的母弹贴图描出飞行轨迹
LifeSpan = 2.8

Effects =
{
    {
        Type = "trail",
        Texture = path .. "/effects/media/LightAndShadowRendering.dds",
        LocalPosition = {x = 0, y = 0, z = 7.0},
        Colour = {70, 145, 255, 105},
        Width = 68,
        Length = 0.5,
        Keyframes = 8,
        KeyframePeriod = 0.01,
        RepeatRate = 0.001,
        ScrollRate = 0,
        FattenRate = 0,
    },
    {
        Type = "trail",
        Texture = path .. "/effects/media/CFX_T_Bolt.dds",
        LocalPosition = {x = 0, y = 0, z = 10.0},
        Colour = {120, 195, 255, 235},
        Width = 40,
        Length = 0.42,
        Keyframes = 18,
        KeyframePeriod = 0.015,
        RepeatRate = 0.01,
        ScrollRate = 0,
        FattenRate = 0,
    },
    {
        Type = "trail",
        Texture = path .. "/effects/media/Mikatrail_1.dds",
        LocalPosition = {x = 0, y = 0, z = 11.0},
        Colour = {235, 248, 255, 255},
        Width = 20,
        Length = 0.38,
        Keyframes = 14,
        KeyframePeriod = 0.01,
        RepeatRate = 0.001,
        ScrollRate = 0,
        FattenRate = 0,
    },
}
