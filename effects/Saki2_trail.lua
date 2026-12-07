
--  age (in seconds) at which the explosion actor deletes itself
--  make sure this exceedes the age of all effects
LifeSpan = 20.0
SoundEvent = "effects/cannon_trail.lua"
Effects =
{
	{
		Type = "trail",
		Texture = path .. "/effects/media/trail.tga",
		LocalPosition = { x = 0, y = 0, z = 9.0 },
		Colour = { 255, 200, 100, 128 },
		Width = 20,
		Length = 0.2,
		Keyframes = 10,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
	},
	{
		Type = "trail",
		Texture = path .. "/effects/media/trail.tga",
		LocalPosition = { x = 0, y = 0, z = 9.0 },
		Width = 10,
		Length = 0.5,
		Keyframes = 10,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
	},
	{
		Type = "trail",
		Texture = path .. "/effects/media/trail.tga",
		LocalPosition = { x = 0, y = 0, z = 9.0 },
		Colour = { 255, 200, 100, 128 },
		Width = 15,
		Length = 0.35,
		Keyframes = 10,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
	},
}
