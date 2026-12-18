local barreltempDevice = FindDevice("barreltemp")
if barreltempDevice then
	barreltempDevice.ScrapPeriod = 70
	barreltempDevice.EnergyCost = -4000
end
