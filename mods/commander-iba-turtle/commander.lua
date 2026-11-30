dofile("scripts/forts.lua")

Faction = "Russia"
StringGroup = "Armourdillo"

DescPassive =
{
	"ArmourCost",
	"ShieldRunCost",
	"DoorSpeed",
	"ArmourMass",
	"APMinigun",
	"RepairStation",
	"IncreasedRepairField",
}

DescActive =
{
	"RepairCost",
	"FastRepair",
	"APSniper",
	"SeeHiddenArmour",
	"SeeHiddenPortals",
}

CommanderActivationDuration = 30

GaugeDamageHitpoints = 40500
GaugeAttackHitpoints = 32400

function OnActivation(active)
	EnableFogOfWarShowArmour(teamId, active)
	
	if active then
		linkRepairCount = 0
		EnumerateLinks(teamId, "RepairEnumeratedLink", 0.9999, 0.9999, "", true)
	end
end

function RepairEnumeratedLink(nodeA, nodeB, saveName, relativeHealth, stress, segmentsOnFire, deviceId)
	RepairLink(nodeA, nodeB)
	linkRepairCount = linkRepairCount + 1

	if deviceId > 0
		and IsDeviceRepairable(deviceId)
		and IsDeviceAvailable(deviceId) then
		RepairDevice(deviceId)
	end
	
	-- continue enumeration
	return true
end
