SoundEvent = "mods/BlueArchive/effects/Fire"
--  age (in seconds) at which the explosion actor deletes itself
--  make sure this exceedes the age of all effects
LifeSpan = 20.0
-- SoundEvent = "effects/cannon_trail.lua"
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
        ExpansionRate = 4000,
        Angle = 0,
        AngleMaxDeviation = 0,
        AngularVelocity = 0,
        RandomAngularVelocityMagnitude = 0,
        Colour1 = {51, 200, 255, 150},
        Colour2 = {51, 200, 255, 0}
    }, {
        -- DUST CLOUDS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 10,
        LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0)
        Texture = path .. "/effects/media/Steam",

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
                ScaleMean = 1.8,
                ScaleStdDev = 0.7,
                SpeedStretch = 0,
                SpeedMean = 1500,
                SpeedStdDev = 1000,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 5,
                RotationalSpeedStdDev = 0,
                AgeMean = 1.5,
                AgeStdDev = 0.5,
                AlphaKeys = {0.5, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {51, 200, 255, 150}

            }
        }
    }, {
        -- DUST CLOUDS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 20,
        LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0)
        Texture = path .. "/effects/media/Lightning1.dds",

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
                ScaleMean = 1.8,
                ScaleStdDev = 0.7,
                SpeedStretch = 0,
                SpeedMean = 1500,
                SpeedStdDev = 1000,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 5,
                RotationalSpeedStdDev = 0,
                AgeMean = 1.5,
                AgeStdDev = 0.5,
                AlphaKeys = {0.5, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {51, 200, 255, 150}

            }
        }
    }, {
        -- DUST CLOUDS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 20,
        LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0)
        Texture = path .. "/effects/media/Lightning2.dds",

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
                ScaleMean = 1.8,
                ScaleStdDev = 0.7,
                SpeedStretch = 0,
                SpeedMean = 1500,
                SpeedStdDev = 1000,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 5,
                RotationalSpeedStdDev = 0,
                AgeMean = 1.5,
                AgeStdDev = 0.5,
                AlphaKeys = {0.5, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {51, 200, 255, 150}

            }
        }
    }, {
        -- DUST CLOUDS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 20,
        LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0)
        Texture = path .. "/effects/media/Lightning3.dds",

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
                ScaleMean = 1.8,
                ScaleStdDev = 0.7,
                SpeedStretch = 0,
                SpeedMean = 1500,
                SpeedStdDev = 1000,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 5,
                RotationalSpeedStdDev = 0,
                AgeMean = 1.5,
                AgeStdDev = 0.5,
                AlphaKeys = {0.5, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {51, 200, 255, 150}

            }
        }
    }, {
        -- DUST CLOUDS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 20,
        LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0)
        Texture = path .. "/effects/media/Lightning4.dds",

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
                ScaleMean = 1.8,
                ScaleStdDev = 0.7,
                SpeedStretch = 0,
                SpeedMean = 1500,
                SpeedStdDev = 1000,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 5,
                RotationalSpeedStdDev = 0,
                AgeMean = 1.5,
                AgeStdDev = 0.5,
                AlphaKeys = {0.5, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {51, 200, 255, 150}

            }
        }
    }, {
        -- GLOW LARGE
        Type = "sparks",
        TimeToTrigger = 0.0,
        SparkCount = 1,
        -- BurstPeriod = 0.15,
        -- SparksPerBurst = 3,
        LocalPosition = {x = 0, y = 0, z = -80},
        Sprite = "effects/media/glow32x32",

        Gravity = 0,
        Additive = true,

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Mean = 0, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 45 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = 0,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 200,
                ScaleStdDev = 0.25,
                SpeedStretch = 0,
                SpeedMean = 10,
                SpeedStdDev = 2,
                Drag = 0.1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 0,
                RotationalSpeedStdDev = 15,
                AgeMean = 2,
                AgeStdDev = .025,
                AlphaKeys = {0.1, 1},
                ScaleKeys = {0.1, 0.2},
                colour = {51, 200, 255, 150}

            }
        }
    }
}
