
LifeSpan = 3.0

Effects = {
	{
		Type = "trail",
		Texture = path .. "/effects/media/Mikatrail_1.tga",
		LocalPosition = { x = 0, y = 0, z = 9.0 },
		Colour = { 51, 230, 230, 255 },
		Width = 125,
		Length = 0.5,
		Keyframes = 20,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
	},
	{
		Type = "trail",
		Texture = path .. "/effects/media/Mikatrail_1.tga",
		LocalPosition = { x = 0, y = 0, z = 6.0 },
		Width = 120,
		Length = 0.8,
		Keyframes = 20,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
		Colour = { 153, 20, 255, 255 },

	},

    {
		Type = "trail",
		Texture = path .. "/effects/media/Mikatrail_1.tga",
		LocalPosition = { x = 0, y = 0, z = 9.0 },
		Colour = { 51, 230, 230, 255 },
		Width = 250,
		Length = 0.3,
		Keyframes = 20,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
	},
	{
		Type = "trail",
		Texture = path .. "/effects/media/Mikatrail_1.tga",
		LocalPosition = { x = 0, y = 0, z = 9.0 },
		Width = 85,
		Length = 0.7,
		Keyframes = 20,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
	},
	{
		Type = "trail",
		Texture = path .. "/effects/media/Mikatrail_1.tga",
		LocalPosition = { x = 0, y = 0, z = 9.0 },
		Colour = { 153, 20, 255, 255 },
		Width = 120,
		Length = 0.5,
		Keyframes = 20,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
	},
	-- {
	-- 	Type = "trail",
	-- 	Texture = path .. "/effects/media/trail.tga",
	-- 	LocalPosition = { x = 0, y = 0, z = 9.0 },
	-- 	Colour = { 51, 230, 230, 255},
	-- 	Width = 50,
	-- 	Length = 0.35,
	-- 	Keyframes = 20,
	-- 	KeyframePeriod = 0.01,
	-- 	RepeatRate = 0.001,
	-- 	ScrollRate = 0,
	-- 	FattenRate = 0,
	-- },


    -- {
    --     Type = "sparks",
    --     TimeToTrigger = 0.0,
    --     SparkCount = 500,
    --     BurstPeriod = 0.03,
    --     SparksPerBurst = 1,
    --     LocalPosition = {x = 0, y = 0, z = -1000}, -- how to place the origin relative to effect position and direction (0, 0) 
    --     Sprite = path .. "/effects/media/Lightning1.dds",

    --     Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

    --     NormalDistribution = -- distribute sparks evenly between two angles with optional variation
    --     {
    --         Mean = 100,
    --         StdDev = 500 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
    --     },

    --     Keyframes = {
    --         {
    --             Angle = 0, -- angle of keyframe in degrees (e.g. -180, 45, 0)
    --             RadialOffsetMin = 0, -- minimum distance from effect origin
    --             RadialOffsetMax = 40, -- maximum distance from effect origin
    --             ScaleMean = 4, -- mean scale (normal distribution)
    --             ScaleStdDev = 0.1, -- standard deviation of scale (0 will make them all the same size)
    --             SpeedStretch = 0, -- factor of speed by which to elongate the spark in the direction of travel (avoid using with rotation)
    --             SpeedMean = 50, -- mean speed of sparks at emission (normal distribution)
    --             SpeedStdDev = 5, -- standard deviation of spark speed at emission
    --             Drag = 0.1, -- drag of sparks (zero will make them continue at same speed)
    --             RotationMean = 0, -- mean initial rotation in degrees (e.g. -180, 45, 0) (normal distribution)
    --             RotationStdDev = 60, -- standard deviation of initial rotation in degrees (zero will make them start at the same angle)
    --             RotationalSpeedMean = 0, -- mean rotational speed in degrees per second (e.g. -180, 45, 0) (normal distribution)
    --             RotationalSpeedStdDev = 25, -- standard deviation of rotational speed in degrees per second (zero will make them rotate at the same rate)
    --             AgeMean = 2, -- mean age in seconds (normal distribution)
    --             AgeStdDev = .05, -- standard deviation of age in seconds (zero makes them last the same length of time)
    --             AlphaKeys = {0.1, 0.5}, -- fractions of life span between which the spark reaches full alpha (fade in -> full alpha -> fade out)
    --             ScaleKeys = {0.1, 0.2}, -- fractions of life span between which the spark reaches full scale (balloon in -> full scale -> shrink out)
    --             colour = {51, 200, 255, 150} -- Colour used to modulate the sprite
    --         }
    --     }
    -- }, {
    --     Type = "sparks",
    --     TimeToTrigger = 0.0,
    --     SparkCount = 700,
    --     BurstPeriod = 0.05,
    --     SparksPerBurst = 1,
    --     LocalPosition = {x = 0, y = 0, z = -1000}, -- how to place the origin relative to effect position and direction (0, 0) 
    --     Sprite = path .. "/effects/media/Lightning2.dds",

    --     Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

    --     NormalDistribution = -- distribute sparks evenly between two angles with optional variation
    --     {
    --         Mean = 100,
    --         StdDev = 500 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
    --     },

    --     Keyframes = {
    --         {
    --             Angle = 0, -- angle of keyframe in degrees (e.g. -180, 45, 0)
    --             RadialOffsetMin = 0, -- minimum distance from effect origin
    --             RadialOffsetMax = 60, -- maximum distance from effect origin
    --             ScaleMean = 2, -- mean scale (normal distribution)
    --             ScaleStdDev = 0.1, -- standard deviation of scale (0 will make them all the same size)
    --             SpeedStretch = 0, -- factor of speed by which to elongate the spark in the direction of travel (avoid using with rotation)
    --             SpeedMean = 80, -- mean speed of sparks at emission (normal distribution)
    --             SpeedStdDev = 30, -- standard deviation of spark speed at emission
    --             Drag = 0.1, -- drag of sparks (zero will make them continue at same speed)
    --             RotationMean = 0, -- mean initial rotation in degrees (e.g. -180, 45, 0) (normal distribution)
    --             RotationStdDev = 60, -- standard deviation of initial rotation in degrees (zero will make them start at the same angle)
    --             RotationalSpeedMean = 0, -- mean rotational speed in degrees per second (e.g. -180, 45, 0) (normal distribution)
    --             RotationalSpeedStdDev = 25, -- standard deviation of rotational speed in degrees per second (zero will make them rotate at the same rate)
    --             AgeMean = 1.5, -- mean age in seconds (normal distribution)
    --             AgeStdDev = .05, -- standard deviation of age in seconds (zero makes them last the same length of time)
    --             AlphaKeys = {0.1, 0.5}, -- fractions of life span between which the spark reaches full alpha (fade in -> full alpha -> fade out)
    --             ScaleKeys = {0.1, 0.2}, -- fractions of life span between which the spark reaches full scale (balloon in -> full scale -> shrink out)
    --             colour = {51, 200, 255, 180} -- Colour used to modulate the sprite
    --         }
    --     }
    -- }, {
    --     Type = "sparks",
    --     TimeToTrigger = 0.0,
    --     SparkCount = 700,
    --     BurstPeriod = 0.05,
    --     SparksPerBurst = 3,
    --     LocalPosition = {x = 0, y = -100, z = -1000}, -- how to place the origin relative to effect position and direction (0, 0) 
    --     Sprite = path .. "/effects/media/Lightning3.dds",

    --     Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

    --     NormalDistribution = -- distribute sparks evenly between two angles with optional variation
    --     {
    --         Mean = 100,
    --         StdDev = 500 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
    --     },

    --     Keyframes = {
    --         {
    --             Angle = 0, -- angle of keyframe in degrees (e.g. -180, 45, 0)
    --             RadialOffsetMin = 0, -- minimum distance from effect origin
    --             RadialOffsetMax = 60, -- maximum distance from effect origin
    --             ScaleMean = 4, -- mean scale (normal distribution)
    --             ScaleStdDev = 0.1, -- standard deviation of scale (0 will make them all the same size)
    --             SpeedStretch = 0, -- factor of speed by which to elongate the spark in the direction of travel (avoid using with rotation)
    --             SpeedMean = 80, -- mean speed of sparks at emission (normal distribution)
    --             SpeedStdDev = 20, -- standard deviation of spark speed at emission
    --             Drag = 0.1, -- drag of sparks (zero will make them continue at same speed)
    --             RotationMean = 0, -- mean initial rotation in degrees (e.g. -180, 45, 0) (normal distribution)
    --             RotationStdDev = 60, -- standard deviation of initial rotation in degrees (zero will make them start at the same angle)
    --             RotationalSpeedMean = 0, -- mean rotational speed in degrees per second (e.g. -180, 45, 0) (normal distribution)
    --             RotationalSpeedStdDev = 25, -- standard deviation of rotational speed in degrees per second (zero will make them rotate at the same rate)
    --             AgeMean = 0.8, -- mean age in seconds (normal distribution)
    --             AgeStdDev = .05, -- standard deviation of age in seconds (zero makes them last the same length of time)
    --             AlphaKeys = {0.1, 0.5}, -- fractions of life span between which the spark reaches full alpha (fade in -> full alpha -> fade out)
    --             ScaleKeys = {0.1, 0.2}, -- fractions of life span between which the spark reaches full scale (balloon in -> full scale -> shrink out)
    --             colour = {51, 200, 255, 210} -- Colour used to modulate the sprite
    --         }
    --     }
    -- }, {
    --     Type = "sparks",
    --     TimeToTrigger = 0.0,
    --     SparkCount = 700,
    --     BurstPeriod = 0.05,
    --     SparksPerBurst = 3,
    --     LocalPosition = {x = 0, y = -100, z = -1000}, -- how to place the origin relative to effect position and direction (0, 0) 
    --     Sprite = path .. "/effects/media/Lightning4.dds",

    --     Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

    --     NormalDistribution = -- distribute sparks evenly between two angles with optional variation
    --     {
    --         Mean = 100,
    --         StdDev = 500 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
    --     },

    --     Keyframes = {
    --         {
    --             Angle = 0, -- angle of keyframe in degrees (e.g. -180, 45, 0)
    --             RadialOffsetMin = 0, -- minimum distance from effect origin
    --             RadialOffsetMax = 60, -- maximum distance from effect origin
    --             ScaleMean = 4, -- mean scale (normal distribution)
    --             ScaleStdDev = 0.1, -- standard deviation of scale (0 will make them all the same size)
    --             SpeedStretch = 0, -- factor of speed by which to elongate the spark in the direction of travel (avoid using with rotation)
    --             SpeedMean = 80, -- mean speed of sparks at emission (normal distribution)
    --             SpeedStdDev = 10, -- standard deviation of spark speed at emission
    --             Drag = 0.1, -- drag of sparks (zero will make them continue at same speed)
    --             RotationMean = 0, -- mean initial rotation in degrees (e.g. -180, 45, 0) (normal distribution)
    --             RotationStdDev = 60, -- standard deviation of initial rotation in degrees (zero will make them start at the same angle)
    --             RotationalSpeedMean = 0, -- mean rotational speed in degrees per second (e.g. -180, 45, 0) (normal distribution)
    --             RotationalSpeedStdDev = 25, -- standard deviation of rotational speed in degrees per second (zero will make them rotate at the same rate)
    --             AgeMean = 0.8, -- mean age in seconds (normal distribution)
    --             AgeStdDev = .05, -- standard deviation of age in seconds (zero makes them last the same length of time)
    --             AlphaKeys = {0.1, 0.5}, -- fractions of life span between which the spark reaches full alpha (fade in -> full alpha -> fade out)
    --             ScaleKeys = {0.1, 0.2}, -- fractions of life span between which the spark reaches full scale (balloon in -> full scale -> shrink out)
    --             colour = {51, 200, 255, 230} -- Colour used to modulate the sprite
    --         }
    --     }
    -- }, {
    --     Type = "sparks",
    --     TimeToTrigger = 0.0,
    --     SparkCount = 700,
    --     BurstPeriod = 0.08,
    --     SparksPerBurst = 3,
    --     LocalPosition = {x = 0, y = -100, z = -1}, -- how to place the origin relative to effect position and direction (0, 0) 
    --     Sprite = path .. "/effects/media/Steam.dds",

    --     Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

    --     NormalDistribution = -- distribute sparks evenly between two angles with optional variation
    --     {
    --         Mean = 100,
    --         StdDev = 500 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
    --     },

    --     Keyframes = {
    --         {
    --             Angle = 0, -- angle of keyframe in degrees (e.g. -180, 45, 0)
    --             RadialOffsetMin = 0, -- minimum distance from effect origin
    --             RadialOffsetMax = 60, -- maximum distance from effect origin
    --             ScaleMean = 0.5, -- mean scale (normal distribution)
    --             ScaleStdDev = 0.1, -- standard deviation of scale (0 will make them all the same size)
    --             SpeedStretch = 0, -- factor of speed by which to elongate the spark in the direction of travel (avoid using with rotation)
    --             SpeedMean = 80, -- mean speed of sparks at emission (normal distribution)
    --             SpeedStdDev = 13, -- standard deviation of spark speed at emission
    --             Drag = 0.1, -- drag of sparks (zero will make them continue at same speed)
    --             RotationMean = 0, -- mean initial rotation in degrees (e.g. -180, 45, 0) (normal distribution)
    --             RotationStdDev = 60, -- standard deviation of initial rotation in degrees (zero will make them start at the same angle)
    --             RotationalSpeedMean = 0, -- mean rotational speed in degrees per second (e.g. -180, 45, 0) (normal distribution)
    --             RotationalSpeedStdDev = 25, -- standard deviation of rotational speed in degrees per second (zero will make them rotate at the same rate)
    --             AgeMean = 0.8, -- mean age in seconds (normal distribution)
    --             AgeStdDev = .05, -- standard deviation of age in seconds (zero makes them last the same length of time)
    --             AlphaKeys = {0.1, 0.5}, -- fractions of life span between which the spark reaches full alpha (fade in -> full alpha -> fade out)
    --             ScaleKeys = {0.1, 0.2}, -- fractions of life span between which the spark reaches full scale (balloon in -> full scale -> shrink out)
    --             colour = {51, 200, 255, 230} -- Colour used to modulate the sprite
    --         }
    --     }
    -- }
}
