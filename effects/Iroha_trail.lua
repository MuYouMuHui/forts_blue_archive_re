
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
		Colour = { 200, 100, 150, 255 },
		Width = 200,
		Length = 0.2,
		Keyframes = 20,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
	},
	{
		Type = "trail",
		Texture = path .. "/effects/media/trail.tga",
		LocalPosition = { x = 0, y = 0, z = 9.0 },
		Width = 80,
		Length = 0.5,
		Keyframes = 20,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
	},
	{
		Type = "trail",
		Texture = path .. "/effects/media/trail.tga",
		LocalPosition = { x = 0, y = 0, z = 9.0 },
		Colour = { 200, 100, 150, 255},
		Width = 150,
		Length = 0.35,
		Keyframes = 20,
		KeyframePeriod = 0.01,
		RepeatRate = 0.001,
		ScrollRate = 0,
		FattenRate = 0,
	},
}
