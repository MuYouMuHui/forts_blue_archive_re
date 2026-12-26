-- 幻影指挥官：可移动武器规则
-- 在共享的 Weapons 表上打标记，主武器表的 ApplyMod 看到后不再统一设 CanMove=false
-- （全局变量在数据脚本环境间不一定共享，表对象是引擎共享的）

-- 禁止移动的武器：
-- 1. 所有辅助类（除优香盾）：Ayane/Mari/Seia/BA_Ui/Atsuko/Sena/Miyu/Hikari/AzusaS/Kei
-- 2. 主战开火升级类：Hina/Hina2/Iroha/Iroha2/Serika/Serika2（移动会丢失绑定导致无限开火）
-- 3. 攻击期间产生盾牌：Hoshino/HoshinoS/HoshinoA/Kurumi（Mari 已在辅助类，Yuuka 例外）
-- 4. 眩晕/混乱状态由 script.lua 在移动事务里识别并移回原位
-- 可移动 BA 武器移动时间（秒）：{ passive = 非主动, active = 主动期间 }；原版武器与装置不改
local BA_PHANTOM_MOVE_CLASSES = {
    { passive = 5, active = 3, names = { "Shiroko", "Hanako", "Reisa", "Hinata", "Junko", "Suzumi", "Niko", "Koharu", "Miyako", "Hiyori", "HiyoriS" } },
    { passive = 7, active = 5, names = { "Iori", "Nagisa", "Ibuki", "Maki", "SerikaS", "Hare", "Saki", "Momoi", "Azusa", "AzusaA", "Midori", "Kayoko", "Mutsuki", "Alice", "Hibiki", "Yuzu", "Misaki" } },
    { passive = 10, active = 7, names = { "MomoiM", "Nozomi", "MidoriM", "AliceM", "Rei", "Nonomi", "YuzuM", "Saori" } },
    { passive = 15, active = 10, names = { "Otogi", "Mika", "MikaW", "AliceA", "AliceU", "Karin" } },
    { passive = 8, active = 4, names = { "DFL" } },
    { passive = 2, active = 1, names = { "Yuuka" } }, -- 优香盾牌设计，单独 2/1 秒
}
local BA_PHANTOM_MOVE_TIME = {}
for index = 1, #BA_PHANTOM_MOVE_CLASSES do
    local group = BA_PHANTOM_MOVE_CLASSES[index]
    for nameIndex = 1, #group.names do
        BA_PHANTOM_MOVE_TIME[group.names[nameIndex]] = group
    end
end

local BA_PHANTOM_IMMOVABLE = {
    Ayane = true,
    Mari = true,
    Seia = true,
    BA_Ui = true,
    Atsuko = true,
    Sena = true,
    Miyu = true,
    Hikari = true,
    AzusaS = true,
    Kei = true,
    Hina = true,
    Hina2 = true,
    Iroha = true,
    Iroha2 = true,
    Serika = true,
    Serika2 = true,
    Hoshino = true,
    HoshinoS = true,
    HoshinoA = true,
    Kurumi = true,
}

RegisterApplyMod(function()
    Weapons.BA_PhantomMovementRules = true
    for index = 1, #Weapons do
        local weapon = Weapons[index]
        if weapon then
            if BA_PHANTOM_IMMOVABLE[weapon.SaveName] or weapon.NoReclaim then
                weapon.CanMove = false
            else
                weapon.CanMove = true
                local moveTimes = weapon.BA_Weapon and BA_PHANTOM_MOVE_TIME[weapon.SaveName]
                if moveTimes then
                    weapon.MovePeriod = active and moveTimes.active or moveTimes.passive
                end
            end
        end
    end
end)
