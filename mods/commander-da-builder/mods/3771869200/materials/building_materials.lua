
function UpdateMaterial(material)
	material.CommanderReceiveDamageMultiplier = 1 -- receive reduced charge when our material is damaged by the enemy
end

RegisterApplyMod(CommanderApplyModBase)