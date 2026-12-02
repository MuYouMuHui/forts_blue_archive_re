-- DLC2 轨道激光：SweepBeamTable / FocusBeamTable 的伤害列（第 3 列）×2
-- 本文件按同路径追加在 mods/dlc2/weapons/projectile_list.lua 之后执行
local function BA_ScaleBeamDamage(beamTable, factor, flag) -- 只放大伤害列（第 3 列）
    if type(beamTable) ~= "table" or beamTable[flag] then return end
    beamTable[flag] = true
    for i = 1, #beamTable do
        local keyframe = beamTable[i]
        if type(keyframe) == "table" and type(keyframe[3]) == "number" then
            keyframe[3] = keyframe[3] * factor
        end
    end
end

BA_ScaleBeamDamage(SweepBeamTable, 2, "BA_Damage2x")
BA_ScaleBeamDamage(FocusBeamTable, 2, "BA_Damage2x")
