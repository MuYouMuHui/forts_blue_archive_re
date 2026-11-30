-- 散射大师主动期：响改成"一轮 6 发齐射"（原 5 轮 × 1 发 → 1 轮 × 6 发）
-- 照原版指挥官对 20mmcannon 的写法：ProjectilesEachRound 拉满，RoundsEachBurst 用 ceil 压成 1 轮
-- 引擎按 队伍×技能状态 预构建 4 套武器定义，if active 只写入技能开启的变体
if active then
	ProjectilesEachRound = 6
	RoundsEachBurst = math.ceil((RoundsEachBurst or 5) / ProjectilesEachRound)

	FireStdDevSpray = FireStdDev
	FireStdDev = 0.024
	FireStdDevAuto = 0.024

	-- 力度越大扩散越大（FireSpreadMultiplier × 当前射速），MinFireSpread 是最小扩散
	MinFireSpread = 2
	FireSpreadMultiplier = 0.03

	UniformSpray = true
end
