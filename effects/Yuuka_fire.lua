SoundEvent = "mods/BlueArchive/effects/Hit"
--  age (in seconds) at which the explosion actor deletes itself
--  make sure this exceedes the age of all effects
LifeSpan = 1.1
-- SoundEvent = "effects/cannon_trail.lua"
Effects =
{
	{
		Type = "sprite",
		PlayForEnemy = true,
		TimeToTrigger = 0,
		LocalPosition = { x = -20, y = -100, z = 10 },
		LocalVelocity = { x = 0, y = 0, z = 0 },
		Acceleration = { x = 0, y = 0, z = 0 },
		Drag = 0.0,
		Sprite = path .. "/weapons/media/hd.dds",
		Additive = false,
		TimeToLive = 1.1,
		InitialSize = 0,
		ExpansionRate = 1000,
		Angle = 0,
		AngleMaxDeviation = 0,
		AngularVelocity = 0,
		RandomAngularVelocityMagnitude = 0,
		Colour1 = { 17, 147, 237, 255 },
		Colour2 = { 17, 147, 237, 255 },
	},
}
