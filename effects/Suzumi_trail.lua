
--  age (in seconds) at which the explosion actor deletes itself
--  make sure this exceedes the age of all effects
LifeSpan = 5.0
SoundEvent = "effects/missile_trail.lua"
Effects =
{
	{
		Type = "trail",
		Texture = path .. "/effects/media/SnowBalltrail.tga",
		LocalPosition = { x = 0, y = 0, z = 13.0 },
		Colour = { 255, 255, 255, 128 },
		Width = 10,
		Length = 0.3,
		Keyframes = 20,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
	},
}
