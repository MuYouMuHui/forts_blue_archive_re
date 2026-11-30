table.insert(Sprites, Sprite("BA_NULL", path .. "/weapons/NULL.dds"))


table.insert(Sprites, Sprite("BA_P", path .. "/ui/p.png"))
table.insert(Sprites, Sprite("BA_R", path .. "/ui/r.png"))

table.insert(Sprites, Sprite("BA_Karin_Sniper", path .. "/ui/Sniper.png"))

-- table.insert(Sprites, Sprite("BA_Tips", path .. "/ui/tips.png"))

table.insert(Sprites, Sprite("BA_Arona", path .. "/ui/Arona.png"))
table.insert(Sprites, Sprite("BA_Plana", path .. "/ui/Plana.png"))

-- table.insert(Sprites, Sprite("BA_STUNNED", path .. "/ui/STUNNED.png"))




table.insert(Sprites,
{
		Name = "BA_impact_medium",

		States =
		{
			Normal =
			{
				Frames =
				{
					{ texture = path .. "/effects/media/impact medium01.dds" },
					{ texture = path .. "/effects/media/impact medium02.dds" },
					{ texture = "effects/media/impact medium03.dds" },
					{ texture = "effects/media/impact medium04.dds" },
					{ texture = "effects/media/impact medium05.dds" },
					{ texture = "effects/media/impact medium06.dds" },
					{ texture = "effects/media/impact medium07.dds" },
					{ texture = "effects/media/impact medium08.dds" },
					{ texture = "effects/media/impact medium09.dds" },
					{ texture = "effects/media/impact medium10.dds" },
					{ texture = "effects/media/impact medium11.dds" },
					{ texture = "effects/media/impact medium11.dds", colour = { 1, 1, 1, 0.0 }, duration = 2 }, -- just makes a blank frame long enough to last the rest of the effect

					duration = 0.1,
					blendColour = false,
					blendCoordinates = false,
				},
				--RandomPlayLength = 2,
				NextState = "Normal",
			},
		},
})



table.insert(Sprites,
{
    Name = "BA_Glaser_sight",
    States = {
        Normal = {
            Frames = {
              {
                texture = path .. "/effects/media/Glaser_sight01.dds"
              },
              {
                texture = path .. "/effects/media/Glaser_sight02.dds"
              },
              {
                texture = path .. "/effects/media/Glaser_sight03.dds"
              },
              {
                texture = path .. "/effects/media/Glaser_sight04.dds"
              },
              duration = 0.25,
              blendColour = false,
              blendCoordinates = false,
              repeatS = true,
            },
            NextState = "Normal"
        },
    },
})

table.insert(Sprites, {
    Name = "BA_impact_explosion",

    States = {
        Normal = {
            Frames = {
                {texture = path .. "/effects/media/impact explosion01.dds"},
                {texture = path .. "/effects/media/impact explosion02.dds"},
                {texture = path .. "/effects/media/impact explosion03.dds"},
                {texture = path .. "/effects/media/impact explosion04.dds"},
                {texture = path .. "/effects/media/impact explosion05.dds"},
                {texture = path .. "/effects/media/impact explosion06.dds"},
                {texture = "effects/media/impact explosion07.dds"},
                {texture = "effects/media/impact explosion08.dds"},
                {texture = "effects/media/impact explosion09.dds"},
                {
                    texture = "effects/media/impact explosion09.dds",
                    colour = {1, 1, 1, 0.0},
                    duration = 2
                }, -- just makes a blank frame long enough to last the rest of the effect

                duration = 0.1,
                blendColour = false,
                blendCoordinates = false
            },
            -- RandomPlayLength = 2,
            NextState = "Normal"
        }
    }
})

table.insert(Sprites, {
    Name = "BA_wlaser_sight",
    States = {
        Normal = {
            Frames = {
                {texture = path .. "/effects/media/wlaser_sight01.dds"},
                {texture = path .. "/effects/media/wlaser_sight02.dds"},
                {texture = path .. "/effects/media/wlaser_sight03.dds"},
                {texture = path .. "/effects/media/wlaser_sight04.dds"},
                duration = 0.25,
                blendColour = false,
                blendCoordinates = false,
                repeatS = true
            },
            NextState = "Normal"
        }
    }
})
table.insert(Sprites, {

    Name = "BA_lightning",

    States = {
        Normal = {
            Frames = {
                -- { texture = path .. "/effects/media/RocketEMP00.png" },
                {texture = path .. "/effects/media/RocketEMP01.png"},
                {texture = path .. "/effects/media/RocketEMP02.png"},
                {texture = path .. "/effects/media/RocketEMP03.png"},
                {texture = path .. "/effects/media/RocketEMP04.png"},
                {texture = path .. "/effects/media/RocketEMP05.png"},
                {texture = path .. "/effects/media/RocketEMP06.png"},
                {texture = path .. "/effects/media/RocketEMP07.png"},
                {texture = path .. "/effects/media/RocketEMP08.png"},
                {texture = path .. "/effects/media/RocketEMP09.png"},
                {texture = path .. "/effects/media/RocketEMP10.png"},
                {texture = path .. "/effects/media/RocketEMP11.png"},
                {
                    texture = path .. "/effects/media/RocketEMP12.png",
                    colour = {1, 1, 1, 0.0},
                    duration = 2
                }, -- just makes a blank frame long enough to last the rest of the effect

                duration = 0.04,
                blendColour = false,
                blendCoordinates = false
            },
            -- RandomPlayLength = 2,
            NextState = "Normal"
        }
    }

})
table.insert(Sprites, {

    Name = "SF_rocket_explosion",

    States = {
        Normal = {
            Frames = {
                {texture = path .. "/effects/media/RocketExplosion01.dds"},
                {texture = path .. "/effects/media/RocketExplosion02.dds"},
                {texture = path .. "/effects/media/RocketExplosion03.dds"},
                {texture = path .. "/effects/media/RocketExplosion04.dds"},
                {texture = "mods/weapon_pack/effects/media/RocketExplosion05.dds"},
                {texture = "mods/weapon_pack/effects/media/RocketExplosion06.dds"},
                {texture = "mods/weapon_pack/effects/media/RocketExplosion07.dds"},
                {texture = "mods/weapon_pack/effects/media/RocketExplosion08.dds"},
                {texture = "mods/weapon_pack/effects/media/RocketExplosion09.dds"},
                {texture = "mods/weapon_pack/effects/media/RocketExplosion10.dds"},
                {texture = "mods/weapon_pack/effects/media/RocketExplosion11.dds"},
                {texture = "mods/weapon_pack/effects/media/RocketExplosion12.dds"},
                {
                    texture = "mods/weapon_pack/effects/media/RocketExplosion12.dds",
                    colour = {1, 1, 1, 0.0},
                    duration = 2
                }, -- just makes a blank frame long enough to last the rest of the effect

                duration = 0.1,
                blendColour = false,
                blendCoordinates = false,
                mipmap = true
            },
            -- RandomPlayLength = 2,
            NextState = "Normal"
        }
    }
})
