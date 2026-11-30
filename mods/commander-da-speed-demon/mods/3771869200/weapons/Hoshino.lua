-- 飓风主动期：基础 65 秒（属于 ≤70 档）×2/3（叠加指挥官全局 ×1/2）
if active and type(ReloadTime) == "number" and ReloadTime > 0 then
	ReloadTime = ReloadTime * (2/3)
end
