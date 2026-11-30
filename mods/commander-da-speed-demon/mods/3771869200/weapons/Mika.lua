-- 飓风主动期：基础 205 秒 ×2/5（叠加指挥官全局 ×1/2）
if active and type(ReloadTime) == "number" and ReloadTime > 0 then
	ReloadTime = ReloadTime * (2/5)
end
