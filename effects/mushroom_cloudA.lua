LifeSpan = 15
IgnoreHidden = true
SoundEvent = "effects/mushroom_cloud.lua"
Sprites = {}

function Cloud(delay, extent, sparks, speed, outerSpeed, col, maxAge, scale, depth, scaleInEnd, scaleOutStart, fadeInEnd, fadeOutStart, sprite)
  return {
    Type = "sparks",
    TimeToTrigger = delay,
    TimeToStop = delay,
    SparkCount = sparks,
    BurstPeriod = 10,
    SparksPerBurst = sparks,
    LocalPosition = {
      x = 0,
      y = 20,
      z = depth
    },
    Sprite = sprite or "effects/media/ExplosionMedium",
    Gravity = 0,
    EvenDistribution = {
      Mean = 0,
      Min = -extent,
      Max = extent,
      StdDev = 1
    },
    Keyframes = {
      {
        Angle = -extent,
        RadialOffsetMin = 0,
        RadialOffsetMax = 0,
        ScaleMean = scale,
        ScaleStdDev = 0.3,
        SpeedStretch = 0,
        SpeedMean = speed + outerSpeed,
        SpeedStdDev = 1,
        Drag = 0.1,
        RotationMean = -50,
        RotationStdDev = 0,
        RotationalSpeedMean = -30,
        RotationalSpeedStdDev = 0,
        AgeMean = maxAge,
        AgeStdDev = 0.05 * maxAge,
        AlphaKeys = {fadeInEnd, fadeOutStart},
        ScaleKeys = {scaleInEnd, scaleOutStart},
        colour = col
      },
      {
        Angle = 0,
        RadialOffsetMin = 0,
        RadialOffsetMax = 0,
        ScaleMean = scale * 0.9,
        ScaleStdDev = 0.3,
        SpeedStretch = 0,
        SpeedMean = speed,
        SpeedStdDev = 1,
        Drag = 0.1,
        RotationMean = 0,
        RotationStdDev = 0,
        RotationalSpeedMean = 0,
        RotationalSpeedStdDev = 0,
        AgeMean = maxAge,
        AgeStdDev = 0.05 * maxAge,
        AlphaKeys = {fadeInEnd, fadeOutStart},
        ScaleKeys = {scaleInEnd, scaleOutStart},
        colour = col
      },
      {
        Angle = extent,
        RadialOffsetMin = 0,
        RadialOffsetMax = 0,
        ScaleMean = scale,
        ScaleStdDev = 0.3,
        SpeedStretch = 0,
        SpeedMean = speed + outerSpeed,
        SpeedStdDev = 1,
        Drag = 0.1,
        RotationMean = 50,
        RotationStdDev = 0,
        RotationalSpeedMean = 30,
        RotationalSpeedStdDev = 0,
        AgeMean = maxAge,
        AgeStdDev = 0.05 * maxAge,
        AlphaKeys = {fadeInEnd, fadeOutStart},
        ScaleKeys = {scaleInEnd, scaleOutStart},
        colour = col
      }
    }
  }
end

function Streamers(delay, count)
  return {
    Type = "sparks",
    TimeToTrigger = delay,
    TimeToStop = delay,
    SparkCount = count,
    SparksPerBurst = count,
    LocalPosition = {
      x = 0,
      y = 0,
      z = StreamersDepth
    },
    Texture = "effects/media/flame.tga",
    TrailEffect = "effects/missile_streams.lua",
    Gravity = 100,
    EvenDistribution = {
      Min = -60,
      Max = 60,
      StdDev = 15
    },
    Keyframes = {
      {
        Angle = -70,
        RadialOffsetMin = 0,
        RadialOffsetMax = 20,
        ScaleMean = 1,
        ScaleStdDev = 0.2,
        SpeedStretch = 0.05,
        SpeedMean = 1500,
        SpeedStdDev = 250,
        Drag = 0.2,
        RotationMean = 0,
        RotationStdDev = 0,
        RotationalSpeedMean = 0,
        RotationalSpeedStdDev = 0,
        AgeMean = 0.7,
        AgeStdDev = 0.2,
        AlphaKeys = {0, 0.5},
        ScaleKeys = {0, 0.5}
      },
      {
        Angle = 0,
        RadialOffsetMin = 0,
        RadialOffsetMax = 20,
        ScaleMean = 1,
        ScaleStdDev = 0.1,
        SpeedStretch = 0.05,
        SpeedMean = 2000,
        SpeedStdDev = 250,
        Drag = 0.2,
        RotationMean = 0,
        RotationStdDev = 0,
        RotationalSpeedMean = 0,
        RotationalSpeedStdDev = 0,
        AgeMean = 2,
        AgeStdDev = 0.3,
        AlphaKeys = {0.1, 0.5},
        ScaleKeys = {0.1, 0.5}
      },
      {
        Angle = 70,
        RadialOffsetMin = 0,
        RadialOffsetMax = 20,
        ScaleMean = 1,
        ScaleStdDev = 0.2,
        SpeedStretch = 0.05,
        SpeedMean = 1500,
        SpeedStdDev = 250,
        Drag = 0.2,
        RotationMean = 0,
        RotationStdDev = 0,
        RotationalSpeedMean = 0,
        RotationalSpeedStdDev = 0,
        AgeMean = 0.7,
        AgeStdDev = 0.2,
        AlphaKeys = {0.1, 0.5},
        ScaleKeys = {0.1, 0.5}
      }
    }
  }
end

function Stem(delay, duration, age, depth, col)
  return {
    Type = "sparks",
    TimeToTrigger = delay,
    TimeToStop = delay + duration,
    SparkCount = 20,
    BurstPeriod = 0.6,
    SparksPerBurst = 1,
    LocalPosition = {
      x = 0,
      y = -50,
      z = depth
    },
    Sprite = "effects/media/ExplosionMedium",
    Gravity = 0,
    NormalDistribution = {
      Mean = 0,
      Min = -25,
      Max = 25,
      StdDev = 3
    },
    Keyframes = {
      {
        Angle = 0,
        RadialOffsetMin = 0,
        RadialOffsetMax = 0,
        ScaleMean = 5,
        ScaleStdDev = 0.2,
        SpeedStretch = 0,
        SpeedMean = 80,
        SpeedStdDev = 1,
        Drag = 0,
        RotationMean = 0,
        RotationStdDev = 50,
        RotationalSpeedMean = 0,
        RotationalSpeedStdDev = 10,
        AgeMean = age,
        AgeStdDev = 0.5,
        AlphaKeys = {0.5, 0.5},
        ScaleKeys = {0.2, 1},
        colour = col
      }
    }
  }
end

Background = 1
StemDepthMain = -1
StemDepth = -1.1
StemDepthLight = -1.2
CloudDepth = -2
CloudDepthMid = -1.5
CloudDepthLower = -0.25
StreamersDepth = -3
FrontCloudDepth0 = -4
FrontCloudDepth1 = -5
FrontCloudDepth2 = -6
FrontCloudDepth3 = -7
FrontCloudDepth4 = -8
BackRingDepth = -0.5
FrontRingDepth = -9
ShockwaveDepth = -10
GlowDepthFollow = -900
GlowDepth = -1000
Effects = {
  Stem(0, 7, 9, StemDepthMain, {
51, 200, 255
  }),
  Stem(2, 2, 5, StemDepthLight, {
51, 200, 255
  }),
  Stem(4, 3, 6, StemDepth, {
51, 200, 255
  }),
  Cloud(0, 22, 8, 125, -10, {
51, 200, 255
  }, 14, 9, CloudDepth, 0.1, 1, 0.2, 0.8),
  Cloud(0, 10, 5, 95, 0, {
51, 200, 255
  }, 12, 8, CloudDepthMid, 0.1, 0.9, 0.2, 0.8),
  Cloud(0, 15, 7, 80, 7, {
51, 200, 255
  }, 14, 8, CloudDepthLower, 0.1, 1, 0.2, 0.8),
  Cloud(0, 85, 7, -10, 30, {
51, 200, 255
  }, 13, 12, FrontCloudDepth0, 1, 1, 0.2, 0.8),
  Cloud(0, 5, 3, 95, -5, {
51, 200, 255
  }, 8, 6, FrontCloudDepth3, 0.3, 1, 0.3, 0.6, "effects/media/AdditiveLarge"),
  Cloud(0, 18, 6, 90, -5, {
51, 200, 255
  }, 12, 6.5, FrontCloudDepth1, 0.3, 0.5, 0.3, 0.7, "effects/media/AdditiveLarge"),
  Cloud(3, 30, 6, 70, -6, {
255,255,255
  }, 10, 4, FrontRingDepth, 0.1, 1, 0.5, 0.5),
  Cloud(3, 30, 6, 48, 6, {
51, 200, 255
  }, 10, 4, BackRingDepth, 0.1, 1, 0.5, 0.5),
  Streamers(1, 4),
  Streamers(1.2, 5),



      	{
		Type = "sprite",
		PlayForEnemy = true,
		TimeToTrigger = 0,
		LocalPosition = { x = 0, y = 100, z = 0 },
		LocalVelocity = { x = 0, y = 0, z = 0 },
		Acceleration = { x = 0, y = 0, z = 0 },
		Drag = 0.0,
		Sprite = path .. "/effects/media/Azusa_shockwave.tga",
		Additive = false,
		TimeToLive = 1,
		InitialSize = 0.1,
		ExpansionRate = 900,
		Angle = 0,
		AngleMaxDeviation = 0,
		AngularVelocity = 0,
		RandomAngularVelocityMagnitude = 0,
		Colour1 = { 51, 200, 255, 255 },
		Colour2 = { 51, 200, 255, 255 },
	},
    {
        -- DEBRIS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 100,
        LocalPosition = {x = 0, y = 0, z = 0}, -- how to place the origin relative to effect position and direction (0, 0) 
        Texture = path .. "/effects/media/CFX_T_Bolt",

        Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -360, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 360, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 0 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = -180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 1,
                ScaleStdDev = 0.1,
                SpeedStretch = 0.2,
                SpeedMean = 1000,
                SpeedStdDev = 200,
                Drag = 3,
                RotationMean = 45,
                RotationStdDev = 10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 8,
                AgeStdDev = 0.05,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {51, 200, 255, 150} -- Colour used to modulate the sprite

            }
        }
    }, {
        -- DEBRIS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 100,
        LocalPosition = {x = 0, y = 0, z = 0}, -- how to place the origin relative to effect position and direction (0, 0) 
        Texture = path .. "/effects/media/Lightning1.dds",

        Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -360, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 360, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 0 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = -180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 1,
                ScaleStdDev = 0.1,
                SpeedStretch = 0.2,
                SpeedMean = 1000,
                SpeedStdDev = 200,
                Drag = 3,
                RotationMean = 45,
                RotationStdDev = 10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 8,
                AgeStdDev = 0.05,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {51, 200, 255, 150} -- Colour used to modulate the sprite

            }
        }
    }, {
        -- DEBRIS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 100,
        LocalPosition = {x = 0, y = 0, z = 0}, -- how to place the origin relative to effect position and direction (0, 0) 
        Texture = path .. "/effects/media/Lightning2.dds",

        Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -360, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 360, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 0 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = -180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 1,
                ScaleStdDev = 0.1,
                SpeedStretch = 0.2,
                SpeedMean = 1000,
                SpeedStdDev = 200,
                Drag = 3,
                RotationMean = 45,
                RotationStdDev = 10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 8,
                AgeStdDev = 0.05,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {51, 200, 255, 150} -- Colour used to modulate the sprite

            }
        }
    }, {
        -- DEBRIS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 100,
        LocalPosition = {x = 0, y = 0, z = 0}, -- how to place the origin relative to effect position and direction (0, 0) 
        Texture = path .. "/effects/media/Lightning3.dds",

        Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -360, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 360, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 0 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = -180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 1,
                ScaleStdDev = 0.1,
                SpeedStretch = 0.2,
                SpeedMean = 1000,
                SpeedStdDev = 200,
                Drag = 3,
                RotationMean = 45,
                RotationStdDev = 10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 8,
                AgeStdDev = 0.05,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {51, 200, 255, 150} -- Colour used to modulate the sprite

            }
        }
    }, {
        -- DEBRIS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 100,
        LocalPosition = {x = 0, y = 0, z = 0}, -- how to place the origin relative to effect position and direction (0, 0) 
        Texture = path .. "/effects/media/Lightning4.dds",

        Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -360, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 360, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 0 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = -180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 1,
                ScaleStdDev = 0.1,
                SpeedStretch = 0.2,
                SpeedMean = 1000,
                SpeedStdDev = 200,
                Drag = 3,
                RotationMean = 45,
                RotationStdDev = 10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 8,
                AgeStdDev = 0.05,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {51, 200, 255, 150} -- Colour used to modulate the sprite

            }
        }
    },
 {
        -- DEBRIS
        Type = "sparks",
        TimeToTrigger = 0,
        SparkCount = 250,
        LocalPosition = {x = 0, y = 0, z = 0}, -- how to place the origin relative to effect position and direction (0, 0) 
        Texture = path .. "/effects/media/Steam.dds",

        Gravity = 0, -- gravity applied to particle (981 is earth equivalent)

        EvenDistribution = -- distribute sparks evenly between two angles with optional variation
        {
            Min = -360, -- minimum angle in degrees (e.g. -180, 45, 0)
            Max = 360, -- maximum angle in degrees (e.g. -180, 45, 0)
            StdDev = 0 -- standard deviation at each iteration in degrees (zero will make them space perfectly even)
        },

        Keyframes = {
            {
                Angle = -180,
                RadialOffsetMin = 0,
                RadialOffsetMax = 20,
                ScaleMean = 0.4,
                ScaleStdDev = 0.1,
                SpeedStretch = 0.2,
                SpeedMean = 1000,
                SpeedStdDev = 200,
                Drag = 3,
                RotationMean = 45,
                RotationStdDev = 10,
                RotationalSpeedMean = 10,
                RotationalSpeedStdDev = 5,
                AgeMean = 8,
                AgeStdDev = 0.05,
                AlphaKeys = {0.1, 0.5},
                ScaleKeys = {0.1, 0.5},
                colour = {51, 200, 255, 150} -- Colour used to modulate the sprite

            }
        }
    },
    
  {
    Type = "shake",
    TimeToTrigger = 0,
    TimeToLive = 8,
    Magnitude = 28
  }
}
