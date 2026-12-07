LifeSpan = 50.0

Effects =
{

	  {
        Keyframes = {
            {
                Drag = 0.1,
                RotationMean = 0,
                AlphaKeys = {0.1, 0.5},
                AgeStdDev = 0,
                AgeMean = 1,
                Angle = -180,
                ScaleStdDev = 0.06,
				colour = { 255, 255, 255, 255 }, -- Colour used to modulate the sprite

                RadialOffsetMin = 0,
                RadialOffsetMax = 900,
                ScaleKeys = {0.1, 0.2},
                SpeedStretch = 0,
                SpeedMean = 5,
                RotationStdDev = 70,
                SpeedStdDev = 5,
                RotationalSpeedMean = 0,
                ScaleMean = 0.5,
                RotationalSpeedStdDev = 15
            }, {
                Drag = 0.1,
                RotationMean = 0,
                AlphaKeys = {0.1, 0.5},
                AgeStdDev = 0,
                AgeMean = 1,
                Angle = 180,
                ScaleStdDev = 0.06,
				colour = { 255, 255, 255, 255 }, -- Colour used to modulate the sprite

                RadialOffsetMin = 0,
                RadialOffsetMax = 900,
                ScaleKeys = {0.1, 0.2},
                SpeedStretch = 0,
                SpeedMean = 5,
                RotationStdDev = 70,
                SpeedStdDev = 5,
                RotationalSpeedMean = 0,
                ScaleMean = 0.5,
                RotationalSpeedStdDev = 15
            }
        },
        Type = "sparks",
        EvenDistribution = {Min = -180, Scatter = true, Max = 180},
        LocalPosition = {y = 0, x = 0, z = 0},
        SparkCount = 2000,
        TimeToStop = 50,
        Gravity = -300,
        BurstPeriod = 0.12,
        PlayForEnemy = true,
        TimeToTrigger = 0,
        SparksPerBurst = 1,
		Sprite = path .. "/weapons/media/ssz",
    },
}