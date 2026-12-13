-- 守财奴：本装置的正产量 ×1.5（负产量不动）
if type(EnergyProductionRate) == "number" and EnergyProductionRate > 0 then
	EnergyProductionRate = EnergyProductionRate * 1.5
end
if type(MetalProductionRate) == "number" and MetalProductionRate > 0 then
	MetalProductionRate = MetalProductionRate * 1.5
end
