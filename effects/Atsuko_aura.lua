-- SoundEvent = "mods/BlueArchive/effects/Alice_empower"

LifeSpan = 3.0 -- 性能调优：5.0 → 3.0（缩短存活时间，减少同时叠加的光环实例数）

Effects =
{
	  {
        Keyframes = {
            {
                Drag = 0.1,
                RotationMean = 0,
                AlphaKeys = {0.1, 0.5},
                AgeStdDev = 1.5,
                AgeMean = 1.5,
                Angle = -180,
                ScaleStdDev = 0.06,
				colour = { 181, 126, 220, 200 }, -- Colour used to modulate the sprite

                RadialOffsetMin = 0,
                RadialOffsetMax = 1000,
                ScaleKeys = {0.1, 0.2},
                SpeedStretch = 0,
                SpeedMean = 5,
                RotationStdDev = 45,
                SpeedStdDev = 5,
                RotationalSpeedMean = 0,
                ScaleMean = 6,
                RotationalSpeedStdDev = 15
            }, {
                Drag = 0.1,
                RotationMean = 0,
                AlphaKeys = {0.1, 0.5},
                AgeStdDev = 1.75,
                AgeMean = 1.75,
                Angle = 180,
                ScaleStdDev = 0.06,
				colour = { 181, 126, 220, 200 }, -- Colour used to modulate the sprite

                RadialOffsetMin = 0,
                RadialOffsetMax = 1000,
                ScaleKeys = {0.1, 0.2},
                SpeedStretch = 0,
                SpeedMean = 5,
                RotationStdDev = 45,
                SpeedStdDev = 5,
                RotationalSpeedMean = 0,
                ScaleMean = 6,
                RotationalSpeedStdDev = 15
            }
        },
        Type = "sparks",
        EvenDistribution = {Min = -180, Scatter = true, Max = 180},
        LocalPosition = {y = 0, x = 0, z = 0},
        SparkCount = 1000, -- 性能调优：2000 → 1000（粒子数减半，未超过 50% 削减上限）
        TimeToStop = 50,
        Gravity = -100,
        BurstPeriod = 0.4, -- 性能调优：0.3 → 0.4（降低爆发频率，与其它角色光环一致）
        PlayForEnemy = true,
        TimeToTrigger = 0,
        SparksPerBurst = 1,
		Sprite = "effects/media/ExplosionLarge.tga",
    },
}
