SoundEvent = "mods/BlueArchive/effects/StoreEnergy"

--  age (in seconds) at which the explosion actor deletes itself
--  make sure this exceedes the age of all effects
LifeSpan = 20.0
--SoundEvent = "effects/cannon_trail.lua"
Effects =
{
	{
		Type = "sprite",
		PlayForEnemy = true,
		TimeToTrigger = 0,
		LocalPosition = { x = 0, y = 100, z = 0 },
		LocalVelocity = { x = 0, y = 0, z = 0 },
		Acceleration = { x = 0, y = 0, z = 0 },
		Drag = 0.0,
		Sprite = path .. "/effects/media/Mika_shockwave.tga",
		Additive = false,
		TimeToLive = 4,
		InitialSize = 30,
		ExpansionRate = -2000,
		Angle = 0,
		AngleMaxDeviation = 0,
		AngularVelocity = 0,
		RandomAngularVelocityMagnitude = 0,
		Colour1 = { 255, 255, 255, 0 },
		Colour2 = { 255, 255, 255, 255 },
	},
}
