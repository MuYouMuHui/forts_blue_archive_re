SoundEvent = "mods/BlueArchive/effects/Fire_H"

LifeSpan = 10.0
--SoundEvent = "effects/fire_cannon.lua"

Effects =
{
	{
	--DUST CLOUDS
		Type = "sparks",
		TimeToTrigger = 0,
		SparkCount = 25,
		LocalPosition = { x = 0, y = 0 },	-- how to place the origin relative to effect position and direction (0, 0)
		Texture = path .. "/effects/media/BlueDot1",

		Gravity = 500,						-- gravity applied to particle (981 is earth equivalent)

		EvenDistribution =					-- distribute sparks evenly between two angles with optional variation
		{
			Min = -20,						-- minimum angle in degrees (e.g. -180, 45, 0)
			Max = 20,						-- maximum angle in degrees (e.g. -180, 45, 0)
			StdDev = 5,						-- standard deviation at each iteration in degrees (zero will make them space perfectly even)
		},

		Keyframes =
		{
			{
				Angle = 0,
				RadialOffsetMin = 0,
				RadialOffsetMax = 20,
				ScaleMean = 1,
				ScaleStdDev = 0.1,
				SpeedStretch = 0,
				SpeedMean = 1000,
				SpeedStdDev = 800,
				Drag = 1,
				RotationMean = 0,
				RotationStdDev = 45,
				RotationalSpeedMean = 5,
				RotationalSpeedStdDev = 0,
				AgeMean = 1.5,
				AgeStdDev = 0.5,
				AlphaKeys = { 0.5, 0.5 },
				ScaleKeys = { 0.1, 0.5 },
			},
		},
	},
	{
		--DUST CLOUDS
			Type = "sparks",
			TimeToTrigger = 0,
			SparkCount = 25,
			LocalPosition = { x = 0, y = 0 },	-- how to place the origin relative to effect position and direction (0, 0)
			Texture = path .. "/effects/media/BlueDot2",
	
			Gravity = 500,						-- gravity applied to particle (981 is earth equivalent)
	
			EvenDistribution =					-- distribute sparks evenly between two angles with optional variation
			{
				Min = -20,						-- minimum angle in degrees (e.g. -180, 45, 0)
				Max = 20,						-- maximum angle in degrees (e.g. -180, 45, 0)
				StdDev = 5,						-- standard deviation at each iteration in degrees (zero will make them space perfectly even)
			},
	
			Keyframes =
			{
				{
					Angle = 0,
					RadialOffsetMin = 0,
					RadialOffsetMax = 20,
					ScaleMean = 1,
					ScaleStdDev = 0.1,
					SpeedStretch = 0,
					SpeedMean = 1000,
					SpeedStdDev = 800,
					Drag = 1,
					RotationMean = 0,
					RotationStdDev = 45,
					RotationalSpeedMean = 5,
					RotationalSpeedStdDev = 0,
					AgeMean = 1.5,
					AgeStdDev = 0.5,
					AlphaKeys = { 0.5, 0.5 },
					ScaleKeys = { 0.1, 0.5 },
				},
			},
		},
		{
			--DUST CLOUDS
				Type = "sparks",
				TimeToTrigger = 0,
				SparkCount = 25,
				LocalPosition = { x = 0, y = 0 },	-- how to place the origin relative to effect position and direction (0, 0)
				Texture = path .. "/effects/media/WhiteDot1",
		
				Gravity = 500,						-- gravity applied to particle (981 is earth equivalent)
		
				EvenDistribution =					-- distribute sparks evenly between two angles with optional variation
				{
					Min = -20,						-- minimum angle in degrees (e.g. -180, 45, 0)
					Max = 20,						-- maximum angle in degrees (e.g. -180, 45, 0)
					StdDev = 5,						-- standard deviation at each iteration in degrees (zero will make them space perfectly even)
				},
		
				Keyframes =
				{
					{
						Angle = 0,
						RadialOffsetMin = 0,
						RadialOffsetMax = 20,
						ScaleMean = 1,
						ScaleStdDev = 0.1,
						SpeedStretch = 0,
						SpeedMean = 1000,
						SpeedStdDev = 800,
						Drag = 1,
						RotationMean = 0,
						RotationStdDev = 45,
						RotationalSpeedMean = 5,
						RotationalSpeedStdDev = 0,
						AgeMean = 1.5,
						AgeStdDev = 0.5,
						AlphaKeys = { 0.5, 0.5 },
						ScaleKeys = { 0.1, 0.5 },
					},
				},
			},

--[[	{
	--SFX-BOOM!!!
		Type = "sparks",
		TimeToTrigger = 0,
		SparkCount = 1,
		LocalPosition = { x = 0, y = -100 },	-- how to place the origin relative to effect position and direction (0, 0)
		Texture = path .. "/effects/media/SFX-Cannon-BOOM!!!.tga",

		Gravity = 0,						-- gravity applied to particle (981 is earth equivalent)

		EvenDistribution =					-- distribute sparks evenly between two angles with optional variation
		{
			Min = 0,						-- minimum angle in degrees (e.g. -180, 45, 0)
			Max = 0,						-- maximum angle in degrees (e.g. -180, 45, 0)
			StdDev = 0,						-- standard deviation at each iteration in degrees (zero will make them space perfectly even)
		},

		Keyframes =
		{
			{
				Angle = 0,
				RadialOffsetMin = 0,
				RadialOffsetMax = 20,
				ScaleMean = 2,
				ScaleStdDev = 0,
				SpeedStretch = 0,
				SpeedMean = 1000,
				SpeedStdDev = 0,
				Drag = 1,
			DeviceExplodeSFX	RotationMean = 180,
				RotationStdDev = 0,
				RotationalSpeedMean = 0,
				RotationalSpeedStdDev = 0,
				AgeMean = 1,
				AgeStdDev = 0,
				AlphaKeys = { 0, 0.5 },
				ScaleKeys = { 1, 1 },
			},
		},
	},
]]
	{
		Type = "sprite",
		TimeToTrigger = 0,
		LocalPosition = { x = 0, y = 200, z = 0 },
		LocalVelocity = { x = 0, y = 0, z = 0 },
		Acceleration = { x = 0, y = 0, z = 0 },
		Drag = 0.0,
		Sprite = "cannon_fire",
		Additive = false,
		TimeToLive = 2,
		Angle = -90,
		InitialSize = 3,
		ExpansionRate = 0,
		AngularVelocity = 0,
		RandomAngularVelocityMagnitude = 0,
		Colour1 = { 255, 255, 255, 255 },
		Colour2 = { 255, 255, 255, 255 },
	},

--[[	{
		Type = "bullettime",
		TimeToTrigger = 0,
		TimeToContinue = 1.5,
		Speed = 0.5,
	},
]]

	{
		Type = "shake",
		PlayForEnemy = true,
		FalloffStart = 1500,
		FalloffEnd = 6000,
		TimeToTrigger = 0,
		TimeToLive = 0.7,
		Magnitude = 16,
	},

}
