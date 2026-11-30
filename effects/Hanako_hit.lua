dofile("effects/device_explode_util.lua")
SoundEvent = "mods/BlueArchive/effects/Hit_H"
--  age (in seconds) at which the explosion actor deletes itself
--  make sure this exceedes the age of all effects
LifeSpan = 20.0

Effects = {
    {
        -- DUST CLOUDS
        Type = "sparks",
        TimeToTrigger = 0.15,
        SparkCount = 3,
        LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0) 
        Texture = path .. "/effects/media/cloud",

        Gravity = 400, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -10, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 10, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 2 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = 0,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 2.5,
                ScaleStdDev = 0.5,
                SpeedStretch = 0,
                SpeedMean = 500,
                SpeedStdDev = 100,
                Drag = 2,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 5,
                RotationalSpeedStdDev = 0,
                AgeMean = 0.5,
                AgeStdDev = 0.25,
                AlphaKeys = {0.5, 0.5},
                ScaleKeys = {0.1, 0.5}
            }
        }
    }, {
        -- SPARKS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 8,
        LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0) 
        Texture = "effects/media/flame.dds",

        Gravity = 981, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -35, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 35, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = -35,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.25,
                ScaleStdDev = 0.1,
                SpeedStretch = 0,
                SpeedMean = 1000,
                SpeedStdDev = 200,
                Drag = 1,
                RotationMean = 45,
                RotationStdDev = 180,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 0.25,
                AgeStdDev = 0.25,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5}
            }, {
                Angle = 35,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.25,
                ScaleStdDev = 0.1,
                SpeedStretch = 0,
                SpeedMean = 1000,
                SpeedStdDev = 200,
                Drag = 1,
                RotationMean = -45,
                RotationStdDev = -180,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 0.25,
                AgeStdDev = 0.25,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5}
            }
        }
    }, {
        -- DEBRIS
        Type = "sparks",
        TimeToTrigger = 0.1,
        SparkCount = 12,
        LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0) 
        Texture = "effects/media/debris",

        Gravity = 0981, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -35, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 35, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = -35,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.35,
                ScaleStdDev = 0.1,
                SpeedStretch = 0,
                SpeedMean = 500,
                SpeedStdDev = 200,
                Drag = 1,
                RotationMean = 45,
                RotationStdDev = 180,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 0.5,
                AgeStdDev = 0.5,
                AlphaKeys = {0.1, 1},
                ScaleKeys = {0.1, 1}
            }, {
                Angle = 35,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.35,
                ScaleStdDev = 0.1,
                SpeedStretch = 0,
                SpeedMean = 500,
                SpeedStdDev = 200,
                Drag = 1,
                RotationMean = -45,
                RotationStdDev = -180,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 0.5,
                AgeStdDev = 0.5,
                AlphaKeys = {0.1, 1},
                ScaleKeys = {0.1, 1}
            }
        }
    }, --[[
	{
		Type = "sound",
		TimeToTrigger = 0.0,
		LocalPosition = { x = 0, y = 0, z = 0 },
		Sound = path .. "/audio/sfx/explosions/explosion_small_01.wav",
		Volume = 0.7,
		Priority = 192,
	},
]] {
        Type = "sprite",
        TimeToTrigger = 0,
        LocalPosition = {x = 0, y = 80, z = 0},
        LocalVelocity = {x = 0, y = 0, z = 0},
        Acceleration = {x = 0, y = 0, z = 0},
        Drag = 0.0,
        Sprite = "impact_light",
        Additive = true,
        TimeToLive = 2,
        Angle = -90,
        InitialSize = 2,
        ExpansionRate = 0,
        AngularVelocity = 0,
        RandomAngularVelocityMagnitude = 0,
        Colour1 = {255, 255, 255, 255},
        Colour2 = {255, 255, 255, 255}
    }, {
        Type = "shake",
        PlayForEnemy = true,
        FalloffStart = 1000,
        FalloffEnd = 5000,
        TimeToTrigger = 0,
        TimeToLive = 0.7,
        Magnitude = 12
    }, {
        -- SPARKS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 10,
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
                ScaleKeys = {0.1, 0.5}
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
                ScaleKeys = {0.1, 0.5}
            }
        }
    }, {
        -- SPARKS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 10,
        LocalPosition = {x = 0, y = 0, z = -0.5}, -- how to place the origin relative to effect position and direction (0, 0)
        Sprite = path .. "/effects/media/BlueDot1",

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
                ScaleKeys = {0.1, 0.5}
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
                ScaleKeys = {0.1, 0.5}
            }
        }
    }, {
        -- SPARKS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 10,
        LocalPosition = {x = 0, y = 0, z = -0.5}, -- how to place the origin relative to effect position and direction (0, 0)
        Sprite = path .. "/effects/media/BlueDot2",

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
                ScaleKeys = {0.1, 0.5}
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
                ScaleKeys = {0.1, 0.5}
            }
        }
    }
}

--[[
function InitEffect()
	SFXVariants("/audio/sfx/explosions/explosion_small_", 4)
end
]]
