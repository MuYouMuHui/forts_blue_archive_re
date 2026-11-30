-- SoundEvent = "mods/BlueArchive/effects/Alice_empower"

LifeSpan = 4.0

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
		Sprite = path .. "/effects/media/Azusa_shockwave.tga",
		Additive = false,
		TimeToLive = 1,
		InitialSize = 0.1,
		ExpansionRate = 3500,
		Angle = 0,
		AngleMaxDeviation = 0,
		AngularVelocity = 0,
		RandomAngularVelocityMagnitude = 0,
		Colour1 = { 100, 230, 100, 255 },
		Colour2 = { 100, 230, 100, 0 },
	},
}
