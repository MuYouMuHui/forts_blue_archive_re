-- 什克诺夫：BA 武器（DFL 除外）编组上限提高到 4，并可跨学院自由编组
RegisterApplyMod(function()
	local groupableNames = {}
	for index = 1, #Weapons do
		local weapon = Weapons[index]
		if weapon and weapon.BA_Weapon then
			weapon.MaxWeaponGroupSize = 4
			if weapon.SaveName ~= "DFL" then
				groupableNames[#groupableNames + 1] = weapon.SaveName
			end
		end
	end
	for index = 1, #Weapons do
		local weapon = Weapons[index]
		if weapon and weapon.BA_Weapon and weapon.SaveName ~= "DFL" then
			local compatible = {}
			for peerIndex = 1, #groupableNames do
				if groupableNames[peerIndex] ~= weapon.SaveName then
					compatible[#compatible + 1] = groupableNames[peerIndex]
				end
			end
			weapon.CompatibleGroupTypes = compatible
		end
	end
end)
