-- 飓风主动期：基础 110 秒（属于 ≤110 档）×3/5（叠加指挥官全局 ×1/2）
if active and type(ReloadTime) == "number" and ReloadTime > 0 then
	ReloadTime = ReloadTime * (3/5)
end
