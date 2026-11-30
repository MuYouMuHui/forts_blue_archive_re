-- 飓风主动期：基础 109.25 秒 ×3/5（叠加指挥官全局 ×1/2）
if active and type(ReloadTime) == "number" and ReloadTime > 0 then
	ReloadTime = ReloadTime * (3/5)
end
