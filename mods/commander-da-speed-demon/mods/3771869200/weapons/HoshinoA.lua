-- 飓风主动期：基础 135 秒（属于 ≤160 档）×1/2（叠加指挥官全局 ×1/2）
if active and type(ReloadTime) == "number" and ReloadTime > 0 then
	ReloadTime = ReloadTime * (1/2)
end
