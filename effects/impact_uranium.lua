SoundEvent = "mods/BlueArchive/effects/impact_uranium"
LifeSpan = 2.5


Effects =
{
    {
        Keyframes = 
        {
            {
                Drag = 1,
                RotationMean = 0,
                AlphaKeys = 
                {
                    [1] = 0.5,
                    [2] = 0.5,
                },
                AgeStdDev = 0.5,
                AgeMean = 1.5,
                Angle = 0,
                ScaleStdDev = 0.25,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleKeys = 
                {
                    0.1,
                    0.5,
                },
                SpeedStretch = 0,
                SpeedMean = 500,
                RotationStdDev = 45,
                SpeedStdDev = 50,
                RotationalSpeedMean = 5,
                ScaleMean = 2,
                RotationalSpeedStdDev = 0,
            },
        },
        Type = "sparks",
        Gravity = 400,
        EvenDistribution = 
        {
            Min = -20,
            StdDev = 5,
            Max = 20,
        },
        Texture = path .. "/effects/media/uranium_steam.dds",
        TimeToTrigger = 0.15,
        LocalPosition = 
        {
            y = 0,
            x = 0,
        },
        SparkCount = 5,
    },
    {
        Keyframes = 
        {
            {
                Drag = 1,
                RotationMean = 45,
                AlphaKeys = 
                {
                    0.1,
                    0.8,
                },
                AgeStdDev = 0.5,
                AgeMean = 1,
                Angle = -35,
                ScaleStdDev = 0.25,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleKeys = 
                {
                    0.1,
                    1,
                },
                SpeedStretch = 0,
                SpeedMean = 500,
                RotationStdDev = 180,
                SpeedStdDev = 200,
                RotationalSpeedMean = 10,
                ScaleMean = 0.5,
                RotationalSpeedStdDev = 5,
            },
            {
                Drag = 1,
                RotationMean = -45,
                AlphaKeys = 
                {
                    0.1,
                    0.8,
                },
                AgeStdDev = 0.5,
                AgeMean = 1,
                Angle = 35,
                ScaleStdDev = 0.25,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleKeys = 
                {
                    0.1,
                    1,
                },
                SpeedStretch = 0,
                SpeedMean = 500,
                RotationStdDev = -180,
                SpeedStdDev = 200,
                RotationalSpeedMean = 10,
                ScaleMean = 0.5,
                RotationalSpeedStdDev = 5,
            },
        },
        Type = "sparks",
        Gravity = 981,
        EvenDistribution = 
        {
            Min = -35,
            StdDev = 5,
            Max = 35,
        },
        Texture = path .. "/effects/media/uranium_steam.dds",
        TimeToTrigger = 0.1,
        LocalPosition = 
        {
            y = 0,
            x = 0,
        },
        SparkCount = 12,
    },
    {
        Type = "shake",
        FalloffEnd = 5000,
        Magnitude = 20,
        PlayForEnemy = true,
        TimeToTrigger = 0,
        TimeToLive = 1,
        FalloffStart = 1000,
    },
}