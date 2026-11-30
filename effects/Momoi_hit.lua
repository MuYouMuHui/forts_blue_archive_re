SoundEvent = "mods/BlueArchive/effects/Hit_PX3"
--  age (in seconds) at which the explosion actor deletes itself
--  make sure this exceedes the age of all effects
LifeSpan = 3
-- SoundEvent = "effects/cannon_trail.lua"
Effects = {
    -- {
    --     -- DUST CLOUDS
    --     Type = "sparks",
    --     TimeToTrigger = 0,
    --     SparkCount = 130,
    --     LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0)
    --     Texture = path .. "/weapons/media/Pixel",

    --     Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

    --     EvenDistribution = -- distribute sparks evenly between two angles with optional variation
    --     {
    --         Min = -180, -- minimum angle in degrees (e.g. -180, 45, 0)
    --         Max = 180,
    --         StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
    --     },

    --     Keyframes = {
    --         {
    --             Angle = 0,
    --             RadialOffsetMin = 0,
    --             RadialOffsetMax = 20,
    --             ScaleMean = 0.8,
    --             ScaleStdDev = 0.3,
    --             SpeedStretch = 0,
    --             SpeedMean = 2000,
    --             SpeedStdDev = 500,
    --             Drag = 1,
    --             RotationMean = 0,
    --             RotationStdDev = 45,
    --             RotationalSpeedMean = 5,
    --             RotationalSpeedStdDev = 0,
    --             AgeMean = 2,
    --             AgeStdDev = 0.5,
    --             AlphaKeys = {0.5, 0.5},
    --             colour = {255, 102, 153, 75},

    --             ScaleKeys = {0.1, 0.5}
    --         }, {
    --             Angle = 0,
    --             RadialOffsetMin = 0,
    --             RadialOffsetMax = 20,
    --             ScaleMean = 0.8,
    --             ScaleStdDev = 0.3,
    --             SpeedStretch = 0,
    --             SpeedMean = 200,
    --             SpeedStdDev = 100,
    --             Drag = 1,
    --             RotationMean = 0,
    --             RotationStdDev = 45,
    --             RotationalSpeedMean = 5,
    --             RotationalSpeedStdDev = 0,
    --             AgeMean = 4,
    --             AgeStdDev = 2,
    --             AlphaKeys = {0.5, 0.5},
    --             colour = {255, 102, 153, 100},

    --             ScaleKeys = {0.1, 0.5}
    --         }
    --     }
    -- }, {
    --     -- DUST CLOUDS
    --     Type = "sparks",
    --     TimeToTrigger = 0,
    --     SparkCount = 30,
    --     LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0)
    --     Texture = path .. "/weapons/media/Pixel",

    --     Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

    --     EvenDistribution = -- distribute sparks evenly between two angles with optional variation
    --     {
    --         Min = -180, -- minimum angle in degrees (e.g. -180, 45, 0)
    --         Max = 180,
    --         StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
    --     },

    --     Keyframes = {
    --         {
    --             Angle = 0,
    --             RadialOffsetMin = 0,
    --             RadialOffsetMax = 20,
    --             ScaleMean = 0.5,
    --             ScaleStdDev = 0.3,
    --             SpeedStretch = 0,
    --             SpeedMean = 1500,
    --             SpeedStdDev = 500,
    --             Drag = 1,
    --             RotationMean = 0,
    --             RotationStdDev = 45,
    --             RotationalSpeedMean = 5,
    --             RotationalSpeedStdDev = 0,
    --             AgeMean = 3,
    --             AgeStdDev = 0.5,
    --             AlphaKeys = {0.5, 0.5},
    --             colour = {255, 102, 153, 100},

    --             ScaleKeys = {0.1, 0.5}
    --         }, {
    --             Angle = 0,
    --             RadialOffsetMin = 0,
    --             RadialOffsetMax = 20,
    --             ScaleMean = 0.5,
    --             ScaleStdDev = 0.3,
    --             SpeedStretch = 0,
    --             SpeedMean = 200,
    --             SpeedStdDev = 100,
    --             Drag = 1,
    --             RotationMean = 0,
    --             RotationStdDev = 45,
    --             RotationalSpeedMean = 5,
    --             RotationalSpeedStdDev = 0,
    --             AgeMean = 4,
    --             AgeStdDev = 2,
    --             AlphaKeys = {0.5, 0.5},
    --             colour = {255, 102, 153, 125},

    --             ScaleKeys = {0.1, 0.5}
    --         }
    --     }
    -- }, {
    --     -- DUST CLOUDS
    --     Type = "sparks",
    --     TimeToTrigger = 0,
    --     SparkCount = 30,
    --     LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0)
    --     Texture = path .. "/effects/media/Steam",

    --     Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

    --     EvenDistribution = -- distribute sparks evenly between two angles with optional variation
    --     {
    --         Min = -180, -- minimum angle in degrees (e.g. -180, 45, 0)
    --         Max = 180,
    --         StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
    --     },

    --     Keyframes = {
    --         {
    --             Angle = 0,
    --             RadialOffsetMin = 0,
    --             RadialOffsetMax = 20,
    --             ScaleMean = 0.5,
    --             ScaleStdDev = 0.3,
    --             SpeedStretch = 0,
    --             SpeedMean = 1500,
    --             SpeedStdDev = 500,
    --             Drag = 1,
    --             RotationMean = 0,
    --             RotationStdDev = 45,
    --             RotationalSpeedMean = 5,
    --             RotationalSpeedStdDev = 0,
    --             AgeMean = 3,
    --             AgeStdDev = 0.5,
    --             AlphaKeys = {0.5, 0.5},
    --             colour = {255, 102, 153, 100},

    --             ScaleKeys = {0.1, 0.5}
    --         }, {
    --             Angle = 0,
    --             RadialOffsetMin = 0,
    --             RadialOffsetMax = 20,
    --             ScaleMean = 0.5,
    --             ScaleStdDev = 0.3,
    --             SpeedStretch = 0,
    --             SpeedMean = 200,
    --             SpeedStdDev = 100,
    --             Drag = 1,
    --             RotationMean = 0,
    --             RotationStdDev = 45,
    --             RotationalSpeedMean = 5,
    --             RotationalSpeedStdDev = 0,
    --             AgeMean = 4,
    --             AgeStdDev = 2,
    --             AlphaKeys = {0.5, 0.5},
    --             colour = {255, 102, 153, 95},

    --             ScaleKeys = {0.1, 0.5}
    --         }
    --     }
    -- }


    {

        Type = "sparks",
        TimeToTrigger = 0.1,
        SparkCount = 5,
        LocalPosition = {x = 0, y = 0, z = -0.25}, -- how to place the origin relative to effect position and direction (0, 0) 
        Texture = path .. "/weapons/media/Pixel",

        Gravity = 250, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -180, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 180, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = -180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 1,
                ScaleStdDev = 0.1,
                SpeedStretch = 0.2,
                SpeedMean = 500,
                SpeedStdDev = 450,
                Drag = 3,
                RotationMean = 45,
                RotationStdDev = 10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 0.5,
                AgeStdDev = 0.05,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {255, 102, 153, 95},
            }, {
                Angle = 180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 1.1,
                ScaleStdDev = 0.05,
                SpeedStretch = 0,
                SpeedMean = 500,
                SpeedStdDev = 450,
                Drag = 3,
                RotationMean = -45,
                RotationStdDev = -10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 0.5,
                AgeStdDev = 0.05,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {255, 102, 153, 95},
            }
        }
    },{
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
                ScaleMean = 50,
                ScaleStdDev = 0.25,
                SpeedStretch = 0,
                SpeedMean = 10,
                SpeedStdDev = 2,
                Drag = 0.1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 0,
                RotationalSpeedStdDev = 15,
                AgeMean = 1,
                AgeStdDev = .025,
                AlphaKeys = {0.1, 1},
                ScaleKeys = {0.1, 0.2},
					colour = { 255, 102, 153, 100 },

            }
        }
    }

}
