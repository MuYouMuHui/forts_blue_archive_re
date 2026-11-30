--  age (in seconds) at which the explosion deletes itself
--  make sure this exceedes the age of all effects
LifeSpan = 10

Effects =
{
	{
	--SPARKS SMALL
		Type = "sparks",
		TimeToTrigger = 0,
		SparkCount = 8,
		-- BurstPeriod = 0.15,
		-- SparksPerBurst = 8,
		LocalPosition = { x = 0, y = 0, z = -101 },	-- how to place the origin relative to effect position and direction (0, 0) 
		Texture = "effects/media/glow03",
		
		Gravity = 0,						-- gravity applied to particle (981 is earth equivalent)
		Additive = true,
		
		EvenDistribution =					-- distribute sparks evenly between two angles with optional variation
		{
			Min = -35,						-- minimum angle in degrees (e.g. -180, 45, 0)
			Max = 35,						-- maximum angle in degrees (e.g. -180, 45, 0)
			StdDev = 5,						-- standard deviation at each iteration in degrees (zero will make them space perfectly even)
		},

		Keyframes =							
		{
			{
				Angle = -5,
				RadialOffsetMin = 0,
				RadialOffsetMax = 20,
				ScaleMean = 0.2,
				ScaleStdDev = 0.1,
				SpeedStretch = 0,
				SpeedMean = 300,
				SpeedStdDev = 20,
				Drag = 1,
				RotationMean = 45,
				RotationStdDev = 180,
				RotationalSpeedMean = 10,
				RotationalSpeedStdDev = 5,
				AgeMean = 0.5,
				AgeStdDev = 2,
				AlphaKeys = { 0.1, 0.5 },
				ScaleKeys = { 0.1, 0.5 },
				Colour1 = { 100, 255, 100, 255 },
				Colour2 = { 100, 255, 100, 255 },
			},
			{
				Angle = 5,
				RadialOffsetMin = 0,
				RadialOffsetMax = 20,
				ScaleMean = 0.2,
				ScaleStdDev = 0.1,
				SpeedStretch = 0,
				SpeedMean = 400,
				SpeedStdDev = 20,
				Drag = 1,
				RotationMean = -45,
				RotationStdDev = -180,
				RotationalSpeedMean = 10,
				RotationalSpeedStdDev = 5,
				AgeMean = 0.5,
				AgeStdDev = 2,
				AlphaKeys = { 0.1, 0.5 },
				ScaleKeys = { 0.1, 0.5 },
				Colour1 = { 100, 255, 100, 255 },
				Colour2 = { 100, 255, 100, 255 },
			},
		},
	},
	{
	--DUST CLOUDS
		Type = "sparks",
		TimeToTrigger = 0.2,
		SparkCount = 20,
		LocalPosition = { x = 0, y = 0,z = -101 },	-- how to place the origin relative to effect position and direction (0, 0) 
		Texture = "effects/media/steam",

		Gravity = 0,						-- gravity applied to particle (981 is earth equivalent)
		
		EvenDistribution =					-- distribute sparks evenly between two angles with optional variation
		{
			Min = -10,						-- minimum angle in degrees (e.g. -180, 45, 0)
			Max = 10,						-- maximum angle in degrees (e.g. -180, 45, 0)
			StdDev = 2,						-- standard deviation at each iteration in degrees (zero will make them space perfectly even)
		},

		Keyframes =							
		{
			{
				Angle = 0,
				RadialOffsetMin = 0,
				RadialOffsetMax = 20,
				ScaleMean = 0.3,
				ScaleStdDev = 0.1,
				SpeedStretch = 0,
				SpeedMean = 300,	
				SpeedStdDev = 100,
				Drag = 3,
				RotationMean = 0,
				RotationStdDev = 45,
				RotationalSpeedMean = 5,
				RotationalSpeedStdDev = 0,
				AgeMean = 2,
				AgeStdDev = 0.25,
				AlphaKeys = { 1, 0.5 },
				ScaleKeys = { 0.1, 0.5 },
			},
		},
	},

}
