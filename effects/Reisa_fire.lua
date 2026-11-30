LifeSpan = 20.0
SoundEvent = "mods/BlueArchive/effects/Shotgun"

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
        TimeToLive = 0.6,
        InitialSize = 0.1,
        ExpansionRate = 2000,
        Angle = 0,
        AngleMaxDeviation = 0,
        AngularVelocity = 0,
        RandomAngularVelocityMagnitude = 0,
        Colour1 = {230, 236, 252, 255},
        Colour2 = {230, 236, 252, 0}
    }, {
        -- DUST CLOUDS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 40,
        LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0)
        Texture = path .. "/effects/media/star",

        Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -10, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 10, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = 0,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 4,
                ScaleStdDev = 0.5,
                SpeedStretch = 0,
                SpeedMean = 700,
                SpeedStdDev = 700,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 5,
                RotationalSpeedStdDev = 0,
                AgeMean = 1,
                AgeStdDev = 0.5,
                AlphaKeys = {0.5, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {230, 236, 252, 255}

            }
        }
    }, {
        -- DUST CLOUDS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 40,
        LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0)
        Texture = path .. "/effects/media/star",

        Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -10, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 10, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = 0,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 4,
                ScaleStdDev = 0.5,
                SpeedStretch = 0,
                SpeedMean = 700,
                SpeedStdDev = 700,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 5,
                RotationalSpeedStdDev = 0,
                AgeMean = 1,
                AgeStdDev = 0.5,
                AlphaKeys = {0.5, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {208, 176, 220, 255}

            }
        }
    }

}
