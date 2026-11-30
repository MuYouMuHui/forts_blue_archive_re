

LifeSpan = 100.0
Effects =
{
    {
        Keyframes = 
        {
            [1] = 
            {
                Drag = 0.1,
                RotationMean = 0,
                AlphaKeys = 
                {
                    [1] = 0.1,
                    [2] = 1,
                },
                AgeStdDev = 0.025,
                AgeMean = 9,
                Angle = -180,
                ScaleStdDev = 0.015,
                colour = 
                {
                    [1] = 255,
                    [2] = 255,
                    [3] = 255,
                    [4] = 255,
                },
                RadialOffsetMin = 0,
                RadialOffsetMax = 150,
                ScaleKeys = 
                {
                    [1] = 0.1,
                    [2] = 0.2,
                },
                SpeedStretch = 0,
                SpeedMean = 12,
                RotationStdDev = 45,
                SpeedStdDev = 5,
                RotationalSpeedMean = 0,
                ScaleMean = 4,
                RotationalSpeedStdDev = 15,
            },
            [2] = 
            {
                Drag = 0.1,
                RotationMean = 0,
                AlphaKeys = 
                {
                    [1] = 0.1,
                    [2] = 1,
                },
                AgeStdDev = 0.025,
                AgeMean = 8,
                Angle = 180,
                ScaleStdDev = 0.015,
                colour = 
                {
                    [1] = 255,
                    [2] = 255,
                    [3] = 255,
                    [4] = 255,
                },
                RadialOffsetMin = 0,
                RadialOffsetMax = 150,
                ScaleKeys = 
                {
                    [1] = 0.1,
                    [2] = 0.2,
                },
                SpeedStretch = 0,
                SpeedMean = 10,
                RotationStdDev = 45,
                SpeedStdDev = 5,
                RotationalSpeedMean = 0,
                ScaleMean = 3,
                RotationalSpeedStdDev = 15,
            },
        },
        Type = "sparks",
        EvenDistribution = 
        {
            Min = -180,
            Scatter = true,
            Max = 180,
        },
        LocalPosition = 
        {
            y = 0,
            x = 0,
            z = 0,
        },
        SparkCount = 400,
        Sprite = path .. "/effects/media/uranium_steam",
        BurstPeriod = 0.2,
        TimeToTrigger = 0,
        Gravity = 0,
        SparksPerBurst = 2,
    },
}