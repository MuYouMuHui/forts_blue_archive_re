-- 飓风主动期：基础 28 秒 ×3/4（叠加指挥官全局 ×1/2 后约 10.5 秒）
if active and type(ReloadTime) == "number" and ReloadTime > 0 then
	ReloadTime = ReloadTime * (3/4)
end
