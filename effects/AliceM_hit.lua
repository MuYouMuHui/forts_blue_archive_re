SoundEvent = "mods/BlueArchive/effects/Alice_hit"

LifeSpan = 10.0

Effects = {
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
			StdDev = 0,						-- standard deviation at each iteration in degrees (zero will make them space perfectly even)
		},

		Keyframes =							
		{
			{
				Angle = 0,
				RadialOffsetMin = 0,
				RadialOffsetMax = 20,
				ScaleMean = 350,
				ScaleStdDev = 0,
				SpeedStretch = 0,
				SpeedMean = 50,
				SpeedStdDev = 0,
				Drag = 0.1,
				RotationMean = 0,
				RotationStdDev = 0,
				RotationalSpeedMean = 0,
				RotationalSpeedStdDev = 0,	
				AgeMean = 3,
				AgeStdDev = 0,
				AlphaKeys = { 0.1, 1 },
				ScaleKeys = { 0.1, 0.2 },
				-- colour = { 55, 55, 255, 55 }, --BLUE
                colour = {51, 200, 255, 150}

			},
		},
	},
    {
        Type = "sprite",
        PlayForEnemy = true,
        TimeToTrigger = 0,
        LocalPosition = {x = 0, y = 100, z = 0},
        LocalVelocity = {x = 0, y = 0, z = 0},
        Acceleration = {x = 0, y = 0, z = 0},
        Drag = 0.0,
        Sprite = path .. "/effects/media/flashbang.tga",
        Additive = false,
        TimeToLive = 2.8,
        InitialSize = 0.1,
        ExpansionRate = 12500,
        Angle = 0,
        AngleMaxDeviation = 0,
        AngularVelocity = 0,
        RandomAngularVelocityMagnitude = 0,
        Colour1 = {51, 200, 255, 255},
        Colour2 = {51, 200, 255, 5}
    }, 
	
	
	{
        -- FIREBALL
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 3,
        LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0) 
        Texture = "effects/media/ripple",

        Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -70, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 70, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 20 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = 0,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 4,
                ScaleStdDev = 1,
                SpeedStretch = 0,
                SpeedMean = 10,
                SpeedStdDev = 2,
                Drag = 0.2,
                RotationMean = 0,
                RotationStdDev = 45,
                RotationalSpeedMean = -180,
                RotationalSpeedStdDev = 0,
                AgeMean = 0.5,
                AgeStdDev = 0.1,
                AlphaKeys = {0.1, 0.1},
                ScaleKeys = {0.1, 0.01},
                colour = {51, 200, 255, 150}

            }
        }
    },{
        -- GLOW LARGE
        Type = "sparks",
        TimeToTrigger = 0.0,
        SparkCount = 1,
        -- BurstPeriod = 0.15,
        -- SparksPerBurst = 3,
        LocalPosition = {x = 0, y = 0, z = -80},
        Sprite = "effects/media/glow32x32",

        Gravity = 0,
        Additive = true,

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Mean = 0, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 45 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = 0,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 300,
                ScaleStdDev = 0.25,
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
                AlphaKeys = {0.1, 1},
                ScaleKeys = {0.1, 0.2},
                colour = {51, 200, 255, 150}

            }
        }
    }, {
        Type = "sprite",
        TimeToTrigger = 0,
        LocalPosition = {x = 0, y = 450, z = 0},
        LocalVelocity = {x = 0, y = 0, z = 0},
        Acceleration = {x = 0, y = 0, z = 0},
        Drag = 0,
        Sprite = "BA_impact_explosion",
        Additive = false,
        TimeToLive = 1,
        InitialSize = 10, -- 45
        ExpansionRate = 1,
        Angle = -90,
        AngularVelocity = 0,
        RandomAngularVelocityMagnitude = 0,
        Colour1 = {51, 200, 255, 255},
        Colour2 = {51, 200, 255, 255}
    }, {
        -- SECONDARY FLAMES
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 50,
        LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0) 
        Texture = path .. "/effects/media/Steam.dds",

        Gravity = 50, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -35, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 35, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 15 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = -35,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 1,
                ScaleStdDev = 0.2,
                SpeedStretch = 0.02,
                SpeedMean = 1500,
                SpeedStdDev = 1500,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45, -- standard deviation of initial rotation in degrees (zero will make them start at the same angle)
                RotationalSpeedMean = 180, -- mean rotational speed in degrees per second (e.g. -180, 45, 0) (normal distribution)
                RotationalSpeedStdDev = 0, -- standard deviation of rotational speed in degrees per second (zero will make them rotate at the same rate)
                AgeMean = 3,
                AgeStdDev = 0.05,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {51, 200, 255, 125} -- ORANGE

            }, {
                Angle = 35,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 1,
                ScaleStdDev = 0.1,
                SpeedStretch = 0,
                SpeedMean = 1500,
                SpeedStdDev = 150,
                Drag = 1,
                RotationMean = 0,
                RotationStdDev = 45, -- standard deviation of initial rotation in degrees (zero will make them start at the same angle)
                RotationalSpeedMean = 180, -- mean rotational speed in degrees per second (e.g. -180, 45, 0) (normal distribution)
                RotationalSpeedStdDev = 0, -- standard deviation of rotational speed in degrees per second (zero will make them rotate at the same rate)
                AgeMean = 3,
                AgeStdDev = 0.05,
                AlphaKeys = {0, 0.5},
                ScaleKeys = {0, 0.5},
                colour = {51, 200, 255, 125} -- ORANGE
            }
        }
    }, {
        -- DUST CLOUDS
        Type = "sparks",
        TimeToTrigger = 0.15,
        SparkCount = 45,
        LocalPosition = {x = 0, y = 0}, -- how to place the origin relative to effect position and direction (0, 0) 
        Texture = path .. "/effects/media/Steam.dds",

        Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -70, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 70, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 15 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = -70, -- angle of keyframe in degrees (e.g. -180, 45, 0)
                RadialOffsetMin = 0, -- minimum distance from effect origin
                RadialOffsetMax = 20, -- maximum distance from effect origin
                ScaleMean = 1, -- mean scale (normal distribution)
                ScaleStdDev = 0.2, -- standard deviation of scale (0 will make them all the same size)
                SpeedStretch = 0, -- factor of speed by which to elongate the spark in the direction of travel (avoid using with rotation)
                SpeedMean = 1000, -- mean speed of sparks at emission (normal distribution)
                SpeedStdDev = 1000, -- standard deviation of spark speed at emission
                Drag = 0.2, -- drag of sparks (zero will make them continue at same speed)
                RotationMean = 0, -- mean initial rotation in degrees (e.g. -180, 45, 0) (normal distribution)
                RotationStdDev = 45, -- standard deviation of initial rotation in degrees (zero will make them start at the same angle)
                RotationalSpeedMean = -180, -- mean rotational speed in degrees per second (e.g. -180, 45, 0) (normal distribution)
                RotationalSpeedStdDev = 0, -- standard deviation of rotational speed in degrees per second (zero will make them rotate at the same rate)
                AgeMean = 3, -- mean age in seconds (normal distribution)
                AgeStdDev = 0.25, -- standard deviation of age in seconds (zero makes them last the same length of time)
                AlphaKeys = {0.25, 0.5}, -- fractions of life span between which the spark reaches full alpha (fade in -> full alpha -> fade out)
                ScaleKeys = {0.1, 0.5},
                colour = {51, 200, 255, 125} -- ORANGE
            }, {
                Angle = 0, -- angle of keyframe in degrees (e.g. -180, 45, 0)
                RadialOffsetMin = 0, -- minimum distance from effect origin
                RadialOffsetMax = 20, -- maximum distance from effect origin
                ScaleMean = 1.2, -- mean scale (normal distribution)
                ScaleStdDev = 0.5, -- standard deviation of scale (0 will make them all the same size)
                SpeedStretch = 0, -- factor of speed by which to elongate the spark in the direction of travel (avoid using with rotation)
                SpeedMean = 3000, -- mean speed of sparks at emission (normal distribution)
                SpeedStdDev = 3000, -- standard deviation of spark speed at emission
                Drag = 1, -- drag of sparks (zero will make them continue at same speed)
                RotationMean = 0, -- mean initial rotation in degrees (e.g. -180, 45, 0) (normal distribution)
                RotationStdDev = 45, -- standard deviation of initial rotation in degrees (zero will make them start at the same angle)
                RotationalSpeedMean = 5, -- mean rotational speed in degrees per second (e.g. -180, 45, 0) (normal distribution)
                RotationalSpeedStdDev = 0, -- standard deviation of rotational speed in degrees per second (zero will make them rotate at the same rate)
                AgeMean = 3, -- mean age in seconds (normal distribution)
                AgeStdDev = 0.5, -- standard deviation of age in seconds (zero makes them last the same length of time)
                AlphaKeys = {0.25, 0.5}, -- fractions of life span between which the spark reaches full alpha (fade in -> full alpha -> fade out)
                ScaleKeys = {0.1, 0.5},
                colour = {51, 200, 255, 125} -- ORANGE
            }, {
                Angle = 70, -- angle of keyframe in degrees (e.g. -180, 45, 0)
                RadialOffsetMin = 0, -- minimum distance from effect origin
                RadialOffsetMax = 20, -- maximum distance from effect origin
                ScaleMean = 1.3, -- mean scale (normal distribution)
                ScaleStdDev = 0.2, -- standard deviation of scale (0 will make them all the same size)
                SpeedStretch = 0, -- factor of speed by which to elongate the spark in the direction of travel (avoid using with rotation)
                SpeedMean = 1000, -- mean speed of sparks at emission (normal distribution)
                SpeedStdDev = 1000, -- standard deviation of spark speed at emission
                Drag = 0.2, -- drag of sparks (zero will make them continue at same speed)
                RotationMean = 0, -- mean initial rotation in degrees (e.g. -180, 45, 0) (normal distribution)
                RotationStdDev = 45, -- standard deviation of initial rotation in degrees (zero will make them start at the same angle)
                RotationalSpeedMean = 180, -- mean rotational speed in degrees per second (e.g. -180, 45, 0) (normal distribution)
                RotationalSpeedStdDev = 0, -- standard deviation of rotational speed in degrees per second (zero will make them rotate at the same rate)
                AgeMean = 3, -- mean age in seconds (normal distribution)
                AgeStdDev = 0.25, -- standard deviation of age in seconds (zero makes them last the same length of time)
                AlphaKeys = {0.25, 0.5}, -- fractions of life span between which the spark reaches full alpha (fade in -> full alpha -> fade out)
                ScaleKeys = {0.1, 0.5},
                colour = {51, 200, 255, 125} -- ORANGE
            }
        }
    }, {
        Type = "shake",
        PlayForEnemy = true,
        FalloffStart = 200000,
        FalloffEnd = 1000000,
        TimeToTrigger = 0,
        TimeToLive = 1.5,
        Magnitude = 18
    }, {
        Type = "sprite",
        PlayForEnemy = true,
        TimeToTrigger = 0,
        LocalPosition = {x = 0, y = 100, z = 0},
        LocalVelocity = {x = 0, y = 0, z = 0},
        Acceleration = {x = 0, y = 0, z = 0},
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
        Colour1 = {51, 200, 255, 255},
        Colour2 = {51, 200, 255, 0}
    }
}
