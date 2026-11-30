dofile("effects/device_explode_util.lua")
SoundEvent = "mods/BlueArchive/effects/Hit_H"

LifeSpan = 20.0

Effects = {
    {
        -- SPARKS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 1,
        LocalPosition = {x = 0, y = 0, z = -0.5}, -- how to place the origin relative to effect position and direction (0, 0)
        Sprite = path .. "/effects/media/WhiteDot1",

        Gravity = 900, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -60, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 60, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = -180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.4,
                ScaleStdDev = 0.15,
                SpeedStretch = 0,
                SpeedMean = 700,
                SpeedStdDev = 400,
                Drag = 3,
                RotationMean = 45,
                RotationStdDev = 10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 0.7,
                AgeStdDev = 0.2,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {200, 50, 50, 255} -- ORANGE

            }, {
                Angle = 180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.4,
                ScaleStdDev = 0.05,
                SpeedStretch = 0,
                SpeedMean = 200,
                SpeedStdDev = 100,
                Drag = 3,
                RotationMean = -45,
                RotationStdDev = -10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 3,
                AgeStdDev = 1,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {200, 50, 50, 255} -- ORANGE

            }
        }
    }, {
        -- SPARKS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 1,
        LocalPosition = {x = 0, y = 0, z = -0.5}, -- how to place the origin relative to effect position and direction (0, 0)
        Sprite = path .. "/effects/media/WhiteDot1",

        Gravity = 900, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -60, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 60, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = -180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.4,
                ScaleStdDev = 0.15,
                SpeedStretch = 0,
                SpeedMean = 700,
                SpeedStdDev = 400,
                Drag = 3,
                RotationMean = 45,
                RotationStdDev = 10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 0.7,
                AgeStdDev = 0.2,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {200, 200, 50, 255} -- ORANGE

            }, {
                Angle = 180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.4,
                ScaleStdDev = 0.05,
                SpeedStretch = 0,
                SpeedMean = 200,
                SpeedStdDev = 100,
                Drag = 3,
                RotationMean = -45,
                RotationStdDev = -10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 3,
                AgeStdDev = 1,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {200, 200, 50, 255} -- ORANGE

            }
        }
    }, {
        -- SPARKS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 1,
        LocalPosition = {x = 0, y = 0, z = -0.5}, -- how to place the origin relative to effect position and direction (0, 0)
        Sprite = path .. "/effects/media/WhiteDot1",

        Gravity = 900, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -60, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 60, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = -180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.4,
                ScaleStdDev = 0.15,
                SpeedStretch = 0,
                SpeedMean = 700,
                SpeedStdDev = 400,
                Drag = 3,
                RotationMean = 45,
                RotationStdDev = 10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 0.7,
                AgeStdDev = 0.2,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {50, 50, 200, 255} -- ORANGE

            }, {
                Angle = 180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.4,
                ScaleStdDev = 0.05,
                SpeedStretch = 0,
                SpeedMean = 200,
                SpeedStdDev = 100,
                Drag = 3,
                RotationMean = -45,
                RotationStdDev = -10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 3,
                AgeStdDev = 1,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {50, 50, 200, 255} -- ORANGE

            }
        }
    }, {
        -- SPARKS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 1,
        LocalPosition = {x = 0, y = 0, z = -0.5}, -- how to place the origin relative to effect position and direction (0, 0)
        Sprite = path .. "/effects/media/WhiteDot1",

        Gravity = 900, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -60, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 60, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = -180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.4,
                ScaleStdDev = 0.15,
                SpeedStretch = 0,
                SpeedMean = 700,
                SpeedStdDev = 400,
                Drag = 3,
                RotationMean = 45,
                RotationStdDev = 10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 0.7,
                AgeStdDev = 0.2,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {50, 200, 50, 255} -- ORANGE

            }, {
                Angle = 180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.4,
                ScaleStdDev = 0.05,
                SpeedStretch = 0,
                SpeedMean = 200,
                SpeedStdDev = 100,
                Drag = 3,
                RotationMean = -45,
                RotationStdDev = -10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 3,
                AgeStdDev = 1,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {50, 200, 50, 255} -- ORANGE

            }
        }
    }, {
        -- SPARKS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 1,
        LocalPosition = {x = 0, y = 0, z = -0.5}, -- how to place the origin relative to effect position and direction (0, 0)
        Sprite = path .. "/effects/media/WhiteDot1",

        Gravity = 900, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -60, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 60, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = -180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.4,
                ScaleStdDev = 0.15,
                SpeedStretch = 0,
                SpeedMean = 700,
                SpeedStdDev = 400,
                Drag = 3,
                RotationMean = 45,
                RotationStdDev = 10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 0.7,
                AgeStdDev = 0.2,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {148, 0, 211, 255} -- ORANGE

            }, {
                Angle = 180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.4,
                ScaleStdDev = 0.05,
                SpeedStretch = 0,
                SpeedMean = 200,
                SpeedStdDev = 100,
                Drag = 3,
                RotationMean = -45,
                RotationStdDev = -10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 3,
                AgeStdDev = 1,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {148, 0, 211, 255} -- ORANGE

            }
        }
    }

}

