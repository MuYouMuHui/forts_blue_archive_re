SoundEvent = "mods/BlueArchive/effects/Hit"
--  age (in seconds) at which the explosion actor deletes itself
--  make sure this exceedes the age of all effects
LifeSpan = 1
-- SoundEvent = "effects/cannon_trail.lua"
Effects =
{
	{
		Type = "sprite",
		TimeToTrigger = 0,
		LocalPosition = { x = 0, y = 100, z = 0 },
		LocalVelocity = { x = 0, y = 0, z = 0 },
		Acceleration = { x = 0, y = 0, z = 0 },
		Drag = 0.0,
		Sprite = "BA_impact_medium",
		Additive = false,
		TimeToLive = 2,
		InitialSize = 3,
		Angle = -90,
		ExpansionRate = 0,
		AngularVelocity = 0,
		RandomAngularVelocityMagnitude = 0,
		Colour1 = { 255, 255, 255, 255 },
		Colour2 = { 255, 255, 255, 255 },
	},
	{
		Type = "sprite",
		PlayForEnemy = true,
		TimeToTrigger = 0,
		LocalPosition = { x = 0, y = 0, z = 0 },
		LocalVelocity = { x = 0, y = 0, z = 0 },
		Acceleration = { x = 0, y = 0, z = 0 },
		Drag = 0.0,
		Sprite = path .. "/effects/media/Azusa_shockwave.tga",
		Additive = false,
		TimeToLive = 1,
		InitialSize = 0.1,
		ExpansionRate = 1200,
		Angle = 0,
		AngleMaxDeviation = 0,
		AngularVelocity = 0,
		RandomAngularVelocityMagnitude = 0,
		Colour1 = { 255, 255, 255, 255 },
		Colour2 = { 255, 255, 255, 0 },
	},
	 {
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
                ScaleMean = 50,
                ScaleStdDev = 0.5,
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
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.2},
                -- colour = { 55, 55, 255, 55 }, --BLUE
                colour = {255, 255, 255, 20} -- ORANGE
            }
        }
    },
        {
        -- GLOW LARGE
        Type = "sparks",
        TimeToTrigger = 0.0,
        SparkCount = 10,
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
                SpeedMean = 700,
                SpeedStdDev = 200,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 0,
                RotationalSpeedStdDev = 15,
                AgeMean = 2,
                AgeStdDev = .25,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.05, 0.15},
                -- colour = { 55, 55, 255, 55 }, --BLUE
                colour = {255, 255, 255, 100} -- ORANGE
            }
        }
    },
}
