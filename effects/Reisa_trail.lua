
LifeSpan = 5

Effects =
{
		{
		Type = "trail",
		Texture = path .. "/effects/media/Mikatrail_1.tga",
		LocalPosition = { x = 0, y = 0, z = 9.0 },
		Colour = { 230, 236, 252, 255 },
		Width = 70,
		Length = 0.2,
		Keyframes = 20,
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
		Keyframes = 20,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
	},
	{
		Type = "sparks",
		TimeToTrigger = 0.0,
		SparkCount = 200,
		BurstPeriod = 0.1,
		SparksPerBurst = 1,
		LocalPosition = { x = 0, y = 0, z = -265 },
        Texture = path .. "/effects/media/star",
		Gravity = 0,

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
				ScaleMean = 4,
				ScaleStdDev = 0.15,
				SpeedStretch = 0,
				SpeedMean = 50,
				SpeedStdDev = 5,
				Drag = 0.1,
				RotationMean = 0,
				RotationStdDev = 45,
				RotationalSpeedMean = 0,
				RotationalSpeedStdDev = 15,
				AgeMean = 0.25,
				AgeStdDev = 0.25,
				AlphaKeys = { 0.1, 1 },
				ScaleKeys = { 0.1, 0.2 },
                colour = {230, 236, 252, 255}

			},
		},
	},
	{
		Type = "sparks",
		TimeToTrigger = 0.0,
		SparkCount = 200,
		BurstPeriod = 0.1,
		SparksPerBurst = 1,
		LocalPosition = { x = 0, y = 0, z = -265 },
        Texture = path .. "/effects/media/star",

		Gravity = 0,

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
				ScaleMean = 4,
				ScaleStdDev = 0.15,
				SpeedStretch = 0,
				SpeedMean = 50,
				SpeedStdDev = 5,
				Drag = 0.1,
				RotationMean = 0,
				RotationStdDev = 45,
				RotationalSpeedMean = 0,
				RotationalSpeedStdDev = 15,
				AgeMean = 0.25,
				AgeStdDev = 0.25,
				AlphaKeys = { 0.1, 1 },
				ScaleKeys = { 0.1, 0.2 },
                colour = {208, 176, 220, 255}
			},
		},
		
	},

}
