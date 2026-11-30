SoundEvent = "mods/BlueArchive/effects/Hit"
--  age (in seconds) at which the explosion actor deletes itself
--  make sure this exceedes the age of all effects
LifeSpan = 3
-- SoundEvent = "effects/cannon_trail.lua"
Effects =
{
	{
		Type = "sprite",
		PlayForEnemy = true,
		TimeToTrigger = 0,
		LocalPosition = { x = 0, y = 0, z = 0 },
		LocalVelocity = { x = 0, y = 0, z = 0 },
		Acceleration = { x = 0, y = 0, z = 0 },
		Drag = 0.0,
		Sprite = path .. "/weapons/Halo/Saki.dds",
		Additive = false,
		TimeToLive = 3,
		InitialSize = 0.01,
		ExpansionRate = 400,
		Angle = 0,
		AngleMaxDeviation = 1,
		AngularVelocity = 50,
		RandomAngularVelocityMagnitude = 5,
		Colour1 = { 242, 230, 127, 255 },
		Colour2 = { 242, 230, 127, 255 },
	},
}
