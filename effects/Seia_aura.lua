-- SoundEvent = "mods/BlueArchive/effects/Alice_empower"
LifeSpan = 4.0

Effects = {
    {
        Type = "sprite",
        PlayForEnemy = true,
        TimeToTrigger = 0,
        LocalPosition = {x = 0, y = 100, z = 0},
        LocalVelocity = {x = 0, y = 0, z = 0},
        Acceleration = {x = 0, y = 0, z = 0},
        Drag = 0.0,
        Sprite = path .. "/effects/media/Azusa_shockwave.tga",
        Additive = false,
        TimeToLive = 1,
        InitialSize = 0.1,
        ExpansionRate = 1000,
        Angle = 0,
        AngleMaxDeviation = 0,
        AngularVelocity = 0,
        RandomAngularVelocityMagnitude = 0,
        Colour1 = {230, 230, 0, 255},
        Colour2 = {230, 230, 0, 0}
    }, {
        Keyframes = {
            {
                Drag = 0.1,
                RotationMean = 0,
                AlphaKeys = {0.1, 0.5},
                AgeStdDev = 1,
                AgeMean = 1,
                Angle = -180,
                ScaleStdDev = 0.06,
                colour = {255, 255, 255, 230}, -- Colour used to modulate the sprite

                RadialOffsetMin = 0,
                RadialOffsetMax = 500,
                ScaleKeys = {0.1, 0.2},
                SpeedStretch = 0,
                SpeedMean = 5,
                RotationStdDev = 45,
                SpeedStdDev = 5,
                RotationalSpeedMean = 0,
                ScaleMean = 0.3,
                RotationalSpeedStdDev = 15
            }, {
                Drag = 0.1,
                RotationMean = 0,
                AlphaKeys = {0.1, 0.5},
                AgeStdDev = 1,
                AgeMean = 1,
                Angle = 180,
                ScaleStdDev = 0.06,
                colour = {255, 255, 255, 230}, -- Colour used to modulate the sprite

                RadialOffsetMin = 0,
                RadialOffsetMax = 500,
                ScaleKeys = {0.1, 0.2},
                SpeedStretch = 0,
                SpeedMean = 5,
                RotationStdDev = 45,
                SpeedStdDev = 5,
                RotationalSpeedMean = 0,
                ScaleMean = 0.3,
                RotationalSpeedStdDev = 15
            }
        },
        Type = "sparks",
        EvenDistribution = {Min = -180, Scatter = true, Max = 180},
        LocalPosition = {y = 0, x = 0, z = 0},
        SparkCount = 2000,
        TimeToStop = 50,
        Gravity = -300,
        BurstPeriod = 0.4,
        PlayForEnemy = true,
        TimeToTrigger = 0,
        SparksPerBurst = 1,
        Sprite = path .. "/weapons/media/ssz"
    }
}
