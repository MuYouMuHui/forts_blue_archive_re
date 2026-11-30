-- 飓风主动期：基础 7.2 秒 ×4/5（叠加指挥官全局 ×1/2）
if active and type(ReloadTime) == "number" and ReloadTime > 0 then
	ReloadTime = ReloadTime * (4/5)
end
