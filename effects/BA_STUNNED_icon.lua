-- dofile("effects/commander_highlight_util.lua")
LifeSpan = 100.0
Effects =
{
	{
		Type = "sprite",
		TimeToTrigger = 1.02,
		KillParticleOnEffectExpire = true,
		LocalPosition = { x = 0, y = 70, z = -400 },
		LocalVelocity = { x = 0, y = 0, z = 0 },
		Acceleration = { x = 0, y = 0, z = 0 },
		Drag = 0.0,
		Sprite = path .. "/effects/media/STUNNED.png",
		Additive = false,
		TimeToLive = duration or 120,
		InitialSize = 2,
		ExpansionRate = 0,
		AngularVelocity = 0,
		RandomAngularVelocityMagnitude = 0,
		Colour1 = { 255, 255, 255, 255 },
		Colour2 = { 255, 255, 255, 255 },
	},
	{
		Type = "sparks",
		TimeToTrigger = 1.02,
		SparkCount = 13,
		BurstPeriod = 0.08,
		SparksPerBurst = 1,
		NoDirectionRotation = true,
		LocalPosition = { x = 0, y = 50, z = -201 },
		Sprite = "effects/media/StarParticle",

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
				RadialOffsetMin = 50,
				RadialOffsetMax = 50,
				ScaleMean = 0.5,
				ScaleStdDev = 0.1,
				SpeedStretch = 0,
				SpeedMean = 50,
				SpeedStdDev = 5,
				Drag = 0.5,
				RotationMean = 0,
				RotationStdDev = 45,
				RotationalSpeedMean = 0,
				RotationalSpeedStdDev = 15,	
				AgeMean = 1,
				AgeStdDev = .025,
				AlphaKeys = { 0.1, 1 },
				ScaleKeys = { 0.1, 0.2 },
				colour = { 255, 255, 255, 255 },
			},
		},
	}

	-- HighlightIntro(),
	-- HighlightIcon(path .. "/ui/STUNNED.png"),
	-- HighlightSparkle(),
}
