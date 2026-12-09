--------------------------------------------------------------------
-- DLC3 闪电光束 × 射弹：爆栈修复（2026-12-09）
--
-- 问题：lightningbeam / lightningbeam2 被射弹穿过时走
--   dlc3/script.lua 的 OnProjectileHitBeam → LightningBeamProjectileCollision
--   → LightningBolt(...)。LightningBolt 内部对每次 strike 递归调用自己，
--   并且把"可用充能"以 1 的形式一路传下去 —— 只要还找得到目标就会一直往下钻，
--   没有深度上限。原版武器弹数少、充能低，几乎碰不到；BA 武器一轮几十颗弹，
--   日志里已经出现：`OnProjectileHitBeam ... stack overflow in file mods/dlc3/script.lua
--   ... BA_Hoshino2 ... lightningbeam2`，之后就是掉线。
--
-- 修法（只包一层，不改原版文件）：
--   1) BA_ 前缀的弹触发时，把 strikeCount 夹到 2（原版武器保持原样）；
--   2) 给 LightningBolt 加递归深度硬上限（所有弹种生效），超限直接返回 RAY_HIT_NOTHING。
--------------------------------------------------------------------

local BA_BOLT_MAX_STRIKES_FOR_BA = 2 -- BA 弹一次撞光束最多 2 次 strike
local BA_BOLT_MAX_DEPTH = 4 -- LightningBolt 递归深度硬上限

if LightningBolt and LightningBeamProjectileCollision then
    local BA_vanillaLightningBolt = LightningBolt
    local BA_vanillaBeamCollision = LightningBeamProjectileCollision
    local BA_boltDepth = 0
    local BA_clampStrikes = nil

    function LightningBolt(fromPos, teamId, clientId, targetTeam, direction,
                           maxAngle, charges, maxStrikes, impactSuffix)
        if BA_boltDepth >= BA_BOLT_MAX_DEPTH then
            return RAY_HIT_NOTHING -- 深度超限：不再往下递归，避免栈溢出
        end
        if BA_clampStrikes then
            if maxStrikes and maxStrikes > BA_clampStrikes then
                maxStrikes = BA_clampStrikes
            end
            if charges and charges > BA_clampStrikes then
                charges = BA_clampStrikes
            end
        end
        BA_boltDepth = BA_boltDepth + 1
        local result = BA_vanillaLightningBolt(fromPos, teamId, clientId,
                                               targetTeam, direction,
                                               maxAngle, charges, maxStrikes,
                                               impactSuffix)
        BA_boltDepth = BA_boltDepth - 1
        return result
    end

    function LightningBeamProjectileCollision(nodeId, saveName, weaponId, arg4,
                                              arg5, arg6)
        local isBAProjectile = type(saveName) == "string" and
                                   string.sub(saveName, 1, 3) == "BA_"
        if isBAProjectile then
            BA_clampStrikes = BA_BOLT_MAX_STRIKES_FOR_BA
        end
        local result = BA_vanillaBeamCollision(nodeId, saveName, weaponId, arg4,
                                               arg5, arg6)
        BA_clampStrikes = nil
        return result
    end
end
