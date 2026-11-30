-- Commander Architect (BACU) - Weapon build time
--
-- 原版主动：所有武器 BuildTimeComplete x 0.25（-75%）
-- 本文件主动再叠一层：
--   普通武器 x 0.5（与原版合计 0.125，即 -87.5%）
--   AliceU 改为 x 4，抵消原版 -75%，保持基础建造时间
-- 被动：所有武器 x 0.9（-10%）

multiplierWeaponBuildTimePassive = 0.9
multiplierWeaponBuildTimeActive = 0.5
BuildTimeBonus = 4
-- 不吃主动额外 -50% 的武器（终极武器：AliceU）
local buildTimeActiveExcluded =
{
	AliceU = true,
}

CommanderApplyModBase = function()
	for k, weapon in ipairs(Weapons) do
		if weapon.Prerequisite ~= "upgrade" then
			if active then
				if buildTimeActiveExcluded[weapon.SaveName] then
					weapon.BuildTimeComplete = BuildTimeBonus*(weapon.BuildTimeComplete or 1)
				else
					weapon.BuildTimeComplete = multiplierWeaponBuildTimeActive*(weapon.BuildTimeComplete or 1)
				end
			else
				weapon.BuildTimeComplete = multiplierWeaponBuildTimePassive*(weapon.BuildTimeComplete or 1)
			end
		end
	end
end
RegisterApplyMod(CommanderApplyModBase)
