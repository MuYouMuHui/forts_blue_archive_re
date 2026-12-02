-- ============================================================================
-- 原版 等离子激光束（Plasma Laser，武器 SaveName = "laser"）强化补丁
-- 激光伤害走「时间算伤表」BeamTable：
--   第 1 列 = 时间关键帧；第 2 列 = 该时刻光束粗细；第 3 列 = 该时刻伤害。
--   引擎在关键帧之间按线性插值、逐帧结算伤害（总伤 = 对时间的积分）。
-- 这里把伤害列（第 3 列）全部 ×3，使整条激光的「总伤害」×3；粗细列保持不变。
-- 本文件与 base 的 weapons/beamlaser.lua 同路径追加执行（base 先执行、本文件后执行），
-- 所以能拿到 base 定义的全局 BeamTable / BeamDamage。每次加载都会对新的 BeamTable
-- 生效一次，用 BA_DamageTripled 标记防止同一次加载里被重复放大。
-- ============================================================================
if type(BeamTable) == "table" and not BeamTable.BA_DamageTripled then
    BeamTable.BA_DamageTripled = true
    for i = 1, #BeamTable do
        local keyframe = BeamTable[i]
        if type(keyframe) == "table" and type(keyframe[3]) == "number" then
            keyframe[3] = keyframe[3] * 3
        end
    end
end

-- ----------------------------------------------------------------------------
-- DLC2「轨道激光」是另一套全局光束表（SweepBeamTable / FocusBeamTable），
-- 定义在 mods/dlc2/weapons/projectile_list.lua 里，比本文件晚加载，
-- 所以它的倍率补丁放在同路径：mods/dlc2/weapons/projectile_list.lua（伤害 ×2）。
-- ----------------------------------------------------------------------------
