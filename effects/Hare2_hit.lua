
SoundEvent = "mods/weapon_pack/effects/impact_emp.lua"
LifeSpan = 10.0

Effects =
{

	{
		Type = "sprite",
		TimeToTrigger = 0,
		LocalPosition = { x = 0, y = 180, z = 0 },
		LocalVelocity = { x = 0, y = 0, z = 0 },
		Acceleration = { x = 0, y = 0, z = 0 },
		Drag = 0,
		Sprite = "BA_lightning",
		Additive = false,
		TimeToLive = 1,
		InitialSize = 4,	--45
		ExpansionRate = 0.5,
		Angle = -90,
		AngularVelocity = 0,
		RandomAngularVelocityMagnitude = 0,
		Colour1 = { 255, 255, 255, 255 },
		Colour2 = { 255, 255, 255, 255 },
	},
	{
	--GLOW LARGE
		Type = "sparks",
		TimeToTrigger = 0.0,
		SparkCount = 1,
		-- BurstPeriod = 0.15,
		-- SparksPerBurst = 3,
		LocalPosition = { x = 0, y = 0, z = -80 },
		Sprite = "effects/media/glow32x32",

		Gravity = 0,
		Additive = true,

		EvenDistribution =					-- distribute sparks evenly between two angles with optional variation
		{
			Mean = 0,					-- maximum angle in degrees (e.g. -180, 45, 0)
			StdDev = 45,						-- standard deviation at each iteration in degrees (zero will make them space perfectly even)
		},

		Keyframes =							
		{
			{
				Angle = 0,
				RadialOffsetMin = 0,
				RadialOffsetMax = 20,
				ScaleMean = 250,
				ScaleStdDev = 0.25,
				SpeedStretch = 0,
				SpeedMean = 10,
				SpeedStdDev = 2,
				Drag = 0.1,
				RotationMean = 0,
				RotationStdDev = 45,
				RotationalSpeedMean = 0,
				RotationalSpeedStdDev = 15,	
				AgeMean = 0.5,
				AgeStdDev = .025,
				AlphaKeys = { 0.1, 1 },
				ScaleKeys = { 0.1, 0.2 },
				-- colour = { 55, 55, 255, 55 }, --BLUE
				colour = { 255, 255, 255, 100 }, --ORANGE
			},
		},
	},
}
