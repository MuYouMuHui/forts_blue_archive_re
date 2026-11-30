-- SoundEvent = "mods/weapon_pack/effects/flak_explode.lua"
SoundEvent = "effects/impact_mortar_incendiary_no_fire.lua"

LifeSpan = 10


Effects =
{
    {
        -- GLOW LARGE
        Type = "sparks",
        TimeToTrigger = 0.0,
        SparkCount = 100,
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
                SpeedMean = 2000,
                SpeedStdDev = 1800,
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
    {
        -- GLOW LARGE
        Type = "sparks",
        TimeToTrigger = 0.0,
        SparkCount = 3,
        -- BurstPeriod = 0.5,
        -- SparksPerBurst = 4,
        LocalPosition = {x = 0, y = 0, z = -10},
        Sprite = "effects/media/glow32x32",

        Gravity = 0,
        Additive = true,

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -1, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 1, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = 0,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 150,
                ScaleStdDev = 0.5,
                SpeedStretch = 0,
                SpeedMean = 10,
                SpeedStdDev = 2,
                Drag = 0.1,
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
		TimeToLive = 2,
		InitialSize = 0.1,
		ExpansionRate = 3000,
		Angle = 0,
		AngleMaxDeviation = 0,
		AngularVelocity = 0,
		RandomAngularVelocityMagnitude = 0,
		Colour1 = { 255, 255, 255, 255 },
		Colour2 = { 255, 255, 255, 0 },
	},
}