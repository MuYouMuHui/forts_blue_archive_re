SoundEvent = "mods/BlueArchive/effects/splash"

LifeSpan = 3



Effects =
{
	{
		Type = "sparks",
		TimeToTrigger = 0,
		SparkCount = 1,
		LocalPosition = { x = 0, y = 0, z = -10 },	-- how to place the origin relative to effect position and direction (0, 0) 
		Texture = path .. "/weapons/media/ab",
		Gravity = 0,					-- gravity applied to particle (981 is earth equivalent)

		EvenDistribution =					-- distribute sparks evenly between two angles with optional variation
		{
			Min = 180,						-- minimum angle in degrees (e.g. -180, 45, 0)
			Max = 180,						-- maximum angle in degrees (e.g. -180, 45, 0)
			StdDev = 0,						-- standard deviation at each iteration in degrees (zero will make them space perfectly even)
		},

		Keyframes =		
		{
			{
				Angle = 0,					-- angle of keyframe in degrees (e.g. -180, 45, 0)
				RadialOffsetMin = 0,		-- minimum distance from effect origin
				RadialOffsetMax = 0,		-- maximum distance from effect origin
				ScaleMean = 10,			-- mean scale (normal distribution)
				ScaleStdDev = 0,			-- standard deviation of scale (0 will make them all the same size)
				SpeedStretch = 0,			-- factor of speed by which to elongate the spark in the direction of travel (avoid using with rotation)
				SpeedMean = 0.7,			-- mean speed of sparks at emission (normal distribution)
				SpeedStdDev = 0.1,			-- standard deviation of spark speed at emission
				Drag = 0.1,				-- drag of sparks (zero will make them continue at same speed)
				RotationMean = 0,			-- mean initial rotation in degrees (e.g. -180, 45, 0) (normal distribution)
				RotationStdDev = 0,		-- standard deviation of initial rotation in degrees (zero will make them start at the same angle)
				RotationalSpeedMean = 0,	-- mean rotational speed in degrees per second (e.g. -180, 45, 0) (normal distribution)
				RotationalSpeedStdDev = 0,	-- standard deviation of rotational speed in degrees per second (zero will make them rotate at the same rate)
				AgeMean = 1,				-- mean age in seconds (normal distribution)
				AgeStdDev = 0,				-- standard deviation of age in seconds (zero makes them last the same length of time)
				AlphaKeys = { 0, 0.1 },	-- fractions of life span between which the spark reaches full alpha (fade in -> full alpha -> fade out)
				ScaleKeys = { 1, 2 },		-- fractions of life span between which the spark reaches full scale (balloon in -> full scale -> shrink out)
				colour = { 255, 255, 255, 255 }, -- Colour used to modulate the sprite
			},
		},
	},
	{
		--DEBRIS
			Type = "sparks",
			TimeToTrigger = 0.1,
			SparkCount = 20,
			LocalPosition = { x = 0, y = 0 },	-- how to place the origin relative to effect position and direction (0, 0) 
			Texture = path .. "/weapons/media/ab",
	
			Gravity = 0981,						-- gravity applied to particle (981 is earth equivalent)
			
			EvenDistribution =					-- distribute sparks evenly between two angles with optional variation
			{
				Min = -35,						-- minimum angle in degrees (e.g. -180, 45, 0)
				Max = 35,						-- maximum angle in degrees (e.g. -180, 45, 0)
				StdDev = 5,						-- standard deviation at each iteration in degrees (zero will make them space perfectly even)
			},
	
			Keyframes =							
			{
				{
					Angle = -35,
					RadialOffsetMin = 0,
					RadialOffsetMax = 20,
					ScaleMean = 1,
					ScaleStdDev = 0.1,
					SpeedStretch = 0,
					SpeedMean = 500,
					SpeedStdDev = 200,
					Drag = 1,
					RotationMean = 45,
					RotationStdDev = 180,
					RotationalSpeedMean = 10,
					RotationalSpeedStdDev = 5,
					AgeMean = 1,
					AgeStdDev = 0.5,
					AlphaKeys = { 0.1, 1 },
					ScaleKeys = { 0.1, 1 },
				},
				{
					Angle = 35,
					RadialOffsetMin = 0,
					RadialOffsetMax = 20,
					ScaleMean = 1,
					ScaleStdDev = 0.1,
					SpeedStretch = 0,
					SpeedMean = 500,
					SpeedStdDev = 200,
					Drag = 1,
					RotationMean = -45,
					RotationStdDev = -180,
					RotationalSpeedMean = 10,
					RotationalSpeedStdDev = 5,
					AgeMean = 1,
					AgeStdDev = 0.5,
					AlphaKeys = { 0.1, 1 },
					ScaleKeys = { 0.1, 1 },
				},
			},
		},
	
	{
	--DEBRIS
		Type = "sparks",
		TimeToTrigger = 0.1,
		SparkCount = 18,
		LocalPosition = { x = 0, y = 0 },	-- how to place the origin relative to effect position and direction (0, 0) 
		Texture = path .. "/effects/media/debris",

		Gravity = 0981,						-- gravity applied to particle (981 is earth equivalent)
		
		EvenDistribution =					-- distribute sparks evenly between two angles with optional variation
		{
			Min = -35,						-- minimum angle in degrees (e.g. -180, 45, 0)
			Max = 35,						-- maximum angle in degrees (e.g. -180, 45, 0)
			StdDev = 5,						-- standard deviation at each iteration in degrees (zero will make them space perfectly even)
		},

		Keyframes =							
		{
			{
				Angle = -35,
				RadialOffsetMin = 0,
				RadialOffsetMax = 20,
				ScaleMean = 0.25,
				ScaleStdDev = 0.1,
				SpeedStretch = 0,
				SpeedMean = 500,
				SpeedStdDev = 200,
				Drag = 1,
				RotationMean = 45,
				RotationStdDev = 180,
				RotationalSpeedMean = 10,
				RotationalSpeedStdDev = 5,
				AgeMean = 2,
				AgeStdDev = 0.5,
				AlphaKeys = { 0.1, 0.5 },
				ScaleKeys = { 0.1, 0.5 },
			},
			{
				Angle = 35,
				RadialOffsetMin = 0,
				RadialOffsetMax = 20,
				ScaleMean = 0.25,
				ScaleStdDev = 0.1,
				SpeedStretch = 0,
				SpeedMean = 500,
				SpeedStdDev = 200,
				Drag = 1,
				RotationMean = -45,
				RotationStdDev = -180,
				RotationalSpeedMean = 10,
				RotationalSpeedStdDev = 5,
				AgeMean = 2,
				AgeStdDev = 0.5,
				AlphaKeys = { 0.1, 0.5 },
				ScaleKeys = { 0.1, 0.5 },
			},
		},
	},
	{
	--DEBRIS
		Type = "sparks",
		TimeToTrigger = 0.1,
		SparkCount = 30,
		LocalPosition = { x = 0, y = 0 },	-- how to place the origin relative to effect position and direction (0, 0) 
		Texture = path .. "/effects/media/bubble",

		Gravity = 0981,						-- gravity applied to particle (981 is earth equivalent)
		
		EvenDistribution =					-- distribute sparks evenly between two angles with optional variation
		{
			Min = -35,						-- minimum angle in degrees (e.g. -180, 45, 0)
			Max = 35,						-- maximum angle in degrees (e.g. -180, 45, 0)
			StdDev = 5,						-- standard deviation at each iteration in degrees (zero will make them space perfectly even)
		},

		Keyframes =							
		{
			{
				Angle = -35,
				RadialOffsetMin = 0,
				RadialOffsetMax = 20,
				ScaleMean = 0.25,
				ScaleStdDev = 0.1,
				SpeedStretch = 0,
				SpeedMean = 500,
				SpeedStdDev = 200,
				Drag = 1,
				RotationMean = 45,
				RotationStdDev = 180,
				RotationalSpeedMean = 10,
				RotationalSpeedStdDev = 5,
				AgeMean = 2,
				AgeStdDev = 0.5,
				AlphaKeys = { 0.1, 0.5 },
				ScaleKeys = { 0.1, 0.5 },
			},
			{
				Angle = 35,
				RadialOffsetMin = 0,
				RadialOffsetMax = 20,
				ScaleMean = 0.25,
				ScaleStdDev = 0.1,
				SpeedStretch = 0,
				SpeedMean = 500,
				SpeedStdDev = 200,
				Drag = 1,
				RotationMean = -45,
				RotationStdDev = -180,
				RotationalSpeedMean = 10,
				RotationalSpeedStdDev = 5,
				AgeMean = 2,
				AgeStdDev = 0.5,
				AlphaKeys = { 0.1, 0.5 },
				ScaleKeys = { 0.1, 0.5 },
			},
		},
	},
}

