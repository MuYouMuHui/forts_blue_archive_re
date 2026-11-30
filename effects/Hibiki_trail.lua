-- 猫冢 响：迫击炮弹尾迹（半透明白色细长轨迹）
LifeSpan = 2.0

Effects =
{
    {
        Type = "trail",
        Texture = path .. "/effects/media/trail.dds",
        LocalPosition = { x = 0, y = 0, z = 9.0 },
        Colour = { 255, 255, 255, 110 },
        Width = 5,
        Length = 0.45,
        Keyframes = 20,
        KeyframePeriod = 0.01,
        RepeatRate = 0.001,
        ScrollRate = 0,
        FattenRate = 0,
    },
    {
        Type = "trail",
        Texture = path .. "/effects/media/trail.dds",
        LocalPosition = { x = 0, y = 0, z = 9.0 },
        Colour = { 255, 255, 255, 45 },
        Width = 12,
        Length = 0.6,
        Keyframes = 20,
        KeyframePeriod = 0.01,
        RepeatRate = 0.001,
        ScrollRate = 0,
        FattenRate = 0,
    },
}
