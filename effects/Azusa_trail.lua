
--  age (in seconds) at which the explosion actor deletes itself
--  make sure this exceedes the age of all effects
LifeSpan = 20.0
SoundEvent = "effects/cannon_trail.lua"
Effects =
{
	{
		Type = "trail",
		Texture = path .. "/effects/media/Mikatrail_1.tga",
		LocalPosition = { x = 0, y = 0, z = 9.0 },
		Colour = { 255, 255, 255, 128 },
		Width = 70,
		Length = 0.2,
		Keyframes = 10,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
	},
	{
		Type = "trail",
		Texture = path .. "/effects/media/Mikatrail_2.tga",
		LocalPosition = { x = 0, y = 0, z = 9.0 },
		Width = 10,
		Length = 0.5,
		Keyframes = 10,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
	},
	-- {
	-- 	Type = "sparks",
	-- 	TimeToTrigger = 0.0,
	-- 	SparkCount = 200,
	-- 	BurstPeriod = 0.12,
	-- 	SparksPerBurst = 1,
	-- 	LocalPosition = { x = 0, y = 0, z = -265 },
	-- 	Sprite = path .. "/effects/media/annihilation",

	-- 	Gravity = 10,

	-- 	NormalDistribution =					-- distribute sparks evenly between two angles with optional variation
	-- 	{
	-- 		Mean = 0,
	-- 		StdDev = 15,						-- standard deviation at each iteration in degrees (zero will make them space perfectly even)
	-- 	},

	-- 	Keyframes =
	-- 	{
	-- 		{
	-- 			Angle = 0,
	-- 			RadialOffsetMin = 0,
	-- 			RadialOffsetMax = 20,
	-- 			ScaleMean = 0.8,
	-- 			ScaleStdDev = 0.3,
	-- 			SpeedStretch = 0,
	-- 			SpeedMean = 50,
	-- 			SpeedStdDev = 5,
	-- 			Drag = 0.1,
	-- 			RotationMean = 0,
	-- 			RotationStdDev = 45,
	-- 			RotationalSpeedMean = 0,
	-- 			RotationalSpeedStdDev = 15,
	-- 			AgeMean = 4,
	-- 			AgeStdDev = 3,
	-- 			AlphaKeys = { 0.1, 1 },
	-- 			ScaleKeys = { 0.1, 0.2 },
	-- 			colour = { 255, 255, 255, 255 },
	-- 		},
	-- 	},
	-- },

	 {
        -- GLOW LARGE
        Type = "sparks",
        TimeToTrigger = 0.0,
        SparkCount = 400,
        BurstPeriod = 0.12,
        SparksPerBurst = 1,
        LocalPosition = {x = 0, y = 0, z = -10},
        Sprite = path .. "/effects/media/feather",

        Gravity = 0,
        Additive = true,

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Mean = 0,
            StdDev = 5 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = 0,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 3,
                ScaleStdDev = 0.5,
                SpeedStretch = 0,
                SpeedMean = 200,
                SpeedStdDev = 2,
                Drag = 0.1,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = 0,
                RotationalSpeedStdDev = 15,
                AgeMean = 0.4 ,
                AgeStdDev = .25,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.6, 0.9},
                -- colour = { 55, 55, 255, 55 }, --BLUE
                colour = {255, 255, 255, 100} -- ORANGE
            }
        }
    },
}
