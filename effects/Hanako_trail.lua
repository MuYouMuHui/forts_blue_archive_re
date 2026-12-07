--  age (in seconds) at which the explosion deletes itself
--  make sure this exceedes the age of all effects
LifeSpan = 10

Effects =
{
	--[[
	{
		Type = "trail",
		Texture = path .. "/effects/media/MassacreTrail.tga",
		LocalPosition = { x = 0, y = 0, z = 9.0 },
		Colour = { 255, 255, 255, 128 },
		Width = 12,
		Length = 0.7,
		Keyframes = 10,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
	},
	]]
	{
		Type = "trail",
		Texture = path .. "/effects/media/HanakoTrail.tga",
		LocalPosition = { x = 0, y = 0, z = 9.0 },
		Width = 15,
		Length = 0.4,
		Keyframes = 10,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
	},
	{
		Type = "sparks",
		TimeToTrigger = 0.0,
		SparkCount = 200,
		BurstPeriod = 0.12,
		SparksPerBurst = 1,
		LocalPosition = { x = 0, y = 0, z = -265 },
		Sprite = path .. "/effects/media/BlueDot1",

		Gravity = 100,

		NormalDistribution =					-- distribute sparks evenly between two angles with optional variation
		{
			Mean = 0,
			StdDev = 15,						-- standard deviation at each iteration in degrees (zero will make them space perfectly even)
		},

		Keyframes =
		{
			{
				Angle = 0,
				RadialOffsetMin = 0,
				RadialOffsetMax = 20,
				ScaleMean = 0.4,
				ScaleStdDev = 0.15,
				SpeedStretch = 0,
				SpeedMean = 50,
				SpeedStdDev = 5,
				Drag = 0.1,
				RotationMean = 0,
				RotationStdDev = 45,
				RotationalSpeedMean = 0,
				RotationalSpeedStdDev = 15,
				AgeMean = 2,
				AgeStdDev = 1,
				AlphaKeys = { 0.1, 1 },
				ScaleKeys = { 0.1, 0.2 },
				colour = { 255, 255, 255, 255 },
			},
		},
	},
	{
		Type = "sparks",
		TimeToTrigger = 0.0,
		SparkCount = 200,
		BurstPeriod = 0.12,
		SparksPerBurst = 1,
		LocalPosition = { x = 0, y = 0, z = -265 },
		Sprite = path .. "/effects/media/BlueDot2",

		Gravity = 100,

		NormalDistribution =					-- distribute sparks evenly between two angles with optional variation
		{
			Mean = 0,
			StdDev = 15,						-- standard deviation at each iteration in degrees (zero will make them space perfectly even)
		},

		Keyframes =
		{
			{
				Angle = 0,
				RadialOffsetMin = 0,
				RadialOffsetMax = 20,
				ScaleMean = 0.4,
				ScaleStdDev = 0.15,
				SpeedStretch = 0,
				SpeedMean = 50,
				SpeedStdDev = 5,
				Drag = 0.1,
				RotationMean = 0,
				RotationStdDev = 45,
				RotationalSpeedMean = 0,
				RotationalSpeedStdDev = 15,
				AgeMean = 2,
				AgeStdDev = 1,
				AlphaKeys = { 0.1, 1 },
				ScaleKeys = { 0.1, 0.2 },
				colour = { 255, 255, 255, 255 },
			},
		},
		
	},
	{
		Type = "sparks",
		TimeToTrigger = 0.0,
		SparkCount = 200,
		BurstPeriod = 0.12,
		SparksPerBurst = 1,
		LocalPosition = { x = 0, y = 0, z = -265 },
		Sprite = path .. "/effects/media/WhiteDot1",

		Gravity = 100,

		NormalDistribution =					-- distribute sparks evenly between two angles with optional variation
		{
			Mean = 0,
			StdDev = 15,						-- standard deviation at each iteration in degrees (zero will make them space perfectly even)
		},

		Keyframes =
		{
			{
				Angle = 0,
				RadialOffsetMin = 0,
				RadialOffsetMax = 20,
				ScaleMean = 0.4,
				ScaleStdDev = 0.15,
				SpeedStretch = 0,
				SpeedMean = 50,
				SpeedStdDev = 5,
				Drag = 0.1,
				RotationMean = 0,
				RotationStdDev = 45,
				RotationalSpeedMean = 0,
				RotationalSpeedStdDev = 15,
				AgeMean = 2,
				AgeStdDev = 1,
				AlphaKeys = { 0.1, 1 },
				ScaleKeys = { 0.1, 0.2 },
				colour = { 255, 255, 255, 255 },
			},
		},
		
	},

}
