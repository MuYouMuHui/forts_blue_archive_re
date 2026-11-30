SoundEvent = "mods/BlueArchive/effects/Hit"

--  age (in seconds) at which the explosion actor deletes itself
--  make sure this exceedes the age of all effects
LifeSpan = 20.0
-- SoundEvent = "effects/cannon_trail.lua"
Effects = {
    {
        Type = "sprite",
        TimeToTrigger = 0,
        LocalPosition = {x = 0, y = 100, z = 0},
        LocalVelocity = {x = 0, y = 0, z = 0},
        Acceleration = {x = 0, y = 0, z = 0},
        Drag = 0.0,
        Sprite = "BA_impact_medium",
        Additive = false,
        TimeToLive = 2,
        InitialSize = 5,
        Angle = -90,
        ExpansionRate = 0,
        AngularVelocity = 0,
        RandomAngularVelocityMagnitude = 0,
        Colour1 = {255, 255, 255, 255},
        Colour2 = {255, 255, 255, 255}
    }, {
        Type = "sprite",
        PlayForEnemy = true,
        TimeToTrigger = 0,
        LocalPosition = {x = 0, y = 0, z = 0},
        LocalVelocity = {x = 0, y = 0, z = 0},
        Acceleration = {x = 0, y = 0, z = 0},
        Drag = 0.0,
        Sprite = path .. "/effects/media/Azusa_shockwave.tga",
        Additive = false,
        TimeToLive = 1.3,
        InitialSize = 0.1,
        ExpansionRate = 4000,
        Angle = 0,
        AngleMaxDeviation = 0,
        AngularVelocity = 0,
        RandomAngularVelocityMagnitude = 0,
        Colour1 = {255, 255, 255, 255},
        Colour2 = {255, 255, 255, 0}
    }, {
        Type = "sprite",
        PlayForEnemy = true,
        TimeToTrigger = 0,
        LocalPosition = {x = 0, y = 0, z = 0},
        LocalVelocity = {x = 0, y = 0, z = 0},
        Acceleration = {x = 0, y = 0, z = 0},
        Drag = 0.0,
        Sprite = path .. "/effects/media/Azusa_shockwave.tga",
        Additive = false,
        TimeToLive = 1.3,
        InitialSize = 0.1,
        ExpansionRate = 2000,
        Angle = 0,
        AngleMaxDeviation = 0,
        AngularVelocity = 0,
        RandomAngularVelocityMagnitude = 0,
        Colour1 = {255, 255, 255, 255},
        Colour2 = {255, 255, 255, 0}
    }, {
        -- DUST CLOUDS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 130,
        LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0)
        Texture = path .. "/effects/media/annihilation",

        Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -180, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 180,
            StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = 0,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.8,
                ScaleStdDev = 0.3,
                SpeedStretch = 0,
                SpeedMean = 2000,
                SpeedStdDev = 500,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 5,
                RotationalSpeedStdDev = 0,
                AgeMean = 2,
                AgeStdDev = 0.5,
                AlphaKeys = {0.5, 0.5},
                ScaleKeys = {0.1, 0.5}
            }, {
                Angle = 0,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.8,
                ScaleStdDev = 0.3,
                SpeedStretch = 0,
                SpeedMean = 200,
                SpeedStdDev = 100,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 5,
                RotationalSpeedStdDev = 0,
                AgeMean = 4,
                AgeStdDev = 2,
                AlphaKeys = {0.5, 0.5},
                ScaleKeys = {0.1, 0.5}
            }
        }
    }, {
        -- DUST CLOUDS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 30,
        LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0)
        Texture = path .. "/effects/media/smoke",

        Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -180, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 180,
            StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = 0,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.5,
                ScaleStdDev = 0.3,
                SpeedStretch = 0,
                SpeedMean = 1500,
                SpeedStdDev = 500,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 5,
                RotationalSpeedStdDev = 0,
                AgeMean = 3,
                AgeStdDev = 0.5,
                AlphaKeys = {0.5, 0.5},
                ScaleKeys = {0.1, 0.5}
            }, {
                Angle = 0,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.5,
                ScaleStdDev = 0.3,
                SpeedStretch = 0,
                SpeedMean = 200,
                SpeedStdDev = 100,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 5,
                RotationalSpeedStdDev = 0,
                AgeMean = 4,
                AgeStdDev = 2,
                AlphaKeys = {0.5, 0.5},
                ScaleKeys = {0.1, 0.5}
            }
        }
    }, {
        -- DUST CLOUDS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 30,
        LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0)
        Texture = path .. "/effects/media/Steam",

        Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -180, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 180,
            StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = 0,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.5,
                ScaleStdDev = 0.3,
                SpeedStretch = 0,
                SpeedMean = 1500,
                SpeedStdDev = 500,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 5,
                RotationalSpeedStdDev = 0,
                AgeMean = 3,
                AgeStdDev = 0.5,
                AlphaKeys = {0.5, 0.5},
                ScaleKeys = {0.1, 0.5}
            }, {
                Angle = 0,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.5,
                ScaleStdDev = 0.3,
                SpeedStretch = 0,
                SpeedMean = 200,
                SpeedStdDev = 100,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 5,
                RotationalSpeedStdDev = 0,
                AgeMean = 4,
                AgeStdDev = 2,
                AlphaKeys = {0.5, 0.5},
                ScaleKeys = {0.1, 0.5}
            }
        }
    }, {
        -- GLOW LARGE
        Type = "sparks",
        TimeToTrigger = 0.0,
        SparkCount = 1,
        -- BurstPeriod = 0.15,
        -- SparksPerBurst = 3,
        LocalPosition = {x = 0, y = 0, z = -10},
        Sprite = "effects/media/glow32x32",

        Gravity = 0,
        Additive = true,

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -80, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 80, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = 0,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 500,
                ScaleStdDev = 0.5,
                SpeedStretch = 0,
                SpeedMean = 10,
                SpeedStdDev = 2,
                Drag = 0.1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 0,
                RotationalSpeedStdDev = 15,
                AgeMean = 3,
                AgeStdDev = .025,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.2},
                -- colour = { 55, 55, 255, 55 }, --BLUE
                colour = {255, 255, 255, 100} -- ORANGE
            }
        }
    },
           {
        -- GLOW LARGE
        Type = "sparks",
        TimeToTrigger = 0.0,
        SparkCount = 200,
        -- BurstPeriod = 0.1,
        -- SparksPerBurst = 100,
        LocalPosition = {x = 0, y = 0, z = -10},
        Sprite = path .. "/effects/media/feather",

        Gravity = 0,
        Additive = true,

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Mean = 0,
            StdDev = 360 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = 0,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 3,
                ScaleStdDev = 0.5,
                SpeedStretch = 0,
                SpeedMean = 1000,
                SpeedStdDev = 200,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 0,
                RotationalSpeedStdDev = 15,
                AgeMean = 5,
                AgeStdDev = .25,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.05, 0.15},
                -- colour = { 55, 55, 255, 55 }, --BLUE
                colour = {255, 255, 255, 100} -- ORANGE
            }
        }
    },
}
