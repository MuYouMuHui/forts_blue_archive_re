-- Seep 主动技能:所有子弹速度 +64%(Min/MaxFireSpeed ×1.64)
-- SeepBASpeedMark 标记保证同一 pass 内重复求值(同名合并双加载)只应用一次
-- 弹体级强化(分裂子弹速度/冲击力)见本指挥官 common/weapons/projectile_list.lua
if active and SeepBASpeedMark ~= true then
	SeepBASpeedMark = true
	MinFireSpeed = 1.64*MinFireSpeed
	MaxFireSpeed = 1.64*MaxFireSpeed
end
