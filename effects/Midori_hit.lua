SoundEvent = "mods/BlueArchive/effects/Hit_PX4"
--  age (in seconds) at which the explosion actor deletes itself
--  make sure this exceedes the age of all effects
LifeSpan = 2.5
-- SoundEvent = "effects/cannon_trail.lua"
Effects = {

    {

        Type = "sparks",
        TimeToTrigger = 0.1,
        SparkCount = 20,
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
                colour = {102, 255, 102, 95},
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
                colour = {102, 255, 102, 95},
            }
        }
    },

	{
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
                ScaleMean = 100,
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
					colour = { 102, 255, 102, 100 },

            }
        }
    }

}
