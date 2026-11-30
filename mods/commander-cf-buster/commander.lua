GaugeDamageHitpoints = 18888
GaugeAttackHitpoints = 28888
CommanderActivationDuration = 22

WeaponsToMark =
{
	"Hibiki",
	"Rei",
	"Alice",
	"Ayane",
	"Azusa",
	"Hanako",
	"Hare",
	"Hina",
	"Hina2",
	"Hinata",
	"Hoshino",
	"Ibuki",
	"Iori",
	"Iroha",
	"Iroha2",
	"Junko",
	"Karin",
	"Kayoko",
	"Midori",
	"Mika",
	"Momoi",
	"Mutsuki",
    "Nagisa",
	"Serika",
	"Serika2",
	"Shiroko",
	"Suzumi",
	"Miyako",
	"Saki",
	"Niko",
	"Kurumi",
	"Otogi",
	"Nozomi",
	"Maki",
	"Koharu",
	"Reisa",
	"MomoiM",
	"MidoriM",
	"SerikaS",
	"HoshinoA",
	"HoshinoS",
	"Yuzu",
	"YuzuM",
	"AliceA",
}

CommanderApplyModBase = function()
	for k,v in ipairs(WeaponsToMark) do
		AddDeviceNodeEffect(teamId, v, "Root", path .. "/effects/uranium_icon.lua", false)
	end
end