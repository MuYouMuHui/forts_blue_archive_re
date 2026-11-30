
LifeSpan = 120.0

Effects = {
    {
        Keyframes = {
            {
                Drag = 0.1,
                RotationMean = 0,
                AlphaKeys = {0.1, 0.5},
                AgeStdDev = 0.025,
                AgeMean = 2,
                Angle = -180,
                ScaleStdDev = 0.06,
                colour = {255, 255, 255, 255},
                RadialOffsetMin = 0,
                RadialOffsetMax = 400,
                ScaleKeys = {0.1, 0.2},
                SpeedStretch = 0,
                SpeedMean = 5,
                RotationStdDev = 45,
                SpeedStdDev = 5,
                RotationalSpeedMean = 0,
                ScaleMean = 1,
                RotationalSpeedStdDev = 15
            }, {
                Drag = 0.1,
                RotationMean = 0,
                AlphaKeys = {0.1, 0.5},
                AgeStdDev = 0.025,
                AgeMean = 2,
                Angle = 180,
                ScaleStdDev = 0.06,
                colour = {255, 153,255, 255},
                RadialOffsetMin = 0,
                RadialOffsetMax = 400,
                ScaleKeys = {0.1, 0.2},
                SpeedStretch = 0,
                SpeedMean = 5,
                RotationStdDev = 45,
                SpeedStdDev = 5,
                RotationalSpeedMean = 0,
                ScaleMean = 1,
                RotationalSpeedStdDev = 15
            }
        },
        Type = "sparks",
        EvenDistribution = {Min = -180, Scatter = true, Max = 180},
        LocalPosition = {y = 0, x = 0, z = 0},
        SparkCount = 80,
        TimeToStop = 12,
        Gravity = 0,
        BurstPeriod = 0.1,
        PlayForEnemy = false,
        TimeToTrigger = 0,
        SparksPerBurst = 3,
        Texture = path .. "/effects/media/Steam"
    }
}
