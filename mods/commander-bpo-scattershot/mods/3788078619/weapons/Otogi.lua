-- 散射大师主动技能:技能开启期间单轮单发武器一次开火射出 2 发
-- 引擎按 队伍x技能状态 预构建 4 套武器定义,if active 只写入
-- 技能开启的变体;技能关闭的 pass 保持基础定义,不动
if active then
	ProjectilesEachRound = (ProjectilesEachRound or 1) * 2
	ScattershotDoubled = true
end