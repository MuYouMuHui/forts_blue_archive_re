-- 模组指南数据：script.lua 的 BA_MainLoad 调 BA_RegisterModGuide() 逐条注册到
-- 「模组指南框架」（工坊 3810614148）。内容区 720x431，坐标相对内容区左上角；
-- 框架不支持中文自动换行，所以一行一句话，行距统一 26。

local GUIDE_A1 = path .. "/ui/MG/A1/"
local GUIDE_A2 = path .. "/ui/MG/A2/"
local GUIDE_T1 = path .. "/ui/MG/T1/"
local GUIDE_T2 = path .. "/ui/MG/T2/"
local GUIDE_T3 = path .. "/ui/MG/T3/"

local function Txt(chinese, english)
    return { Chinese = chinese, English = english }
end

local function Image(spritePath, x, y, w, h)
    return { kind = "image", path = spritePath, x = x, y = y, w = w, h = h }
end

local function Lines(x, y, width, rows)
    local items = {}
    for index = 1, #rows do
        local row = rows[index]
        items[index] = {
            kind = "text", text = Txt(row[1], row[2]),
            x = x, y = y + (index - 1) * 26, w = width, Colour = row[3]
        }
    end
    return items
end

local function Join(list, more)
    for index = 1, #more do list[#list + 1] = more[index] end
    return list
end

local BASICS = {
    id = "ba_basics",
    name = Txt("入门", "Basics"),
    tutorials = {
        {
            id = "overview",
            name = Txt("模组总览", "Mod Overview"),
            items = Join({ Image(path .. "/preview.jpg", 0, 0, 320, 180) }, Lines(0, 192, 660, {
                { "碧蓝档案：基沃托斯攻防战是以《蔚蓝档案》为原型的要塞模组。",
                  "Blue Archive: Kivotos Siege is a Forts mod built on the Blue Archive setting." },
                { "新增角色武器、装置、科技、COST 与属性克制等一整套系统。",
                  "It adds character weapons, devices, tech, COST and a type-advantage system." },
                { "开局先造什亭之匣，再点学院科技，才能解锁角色武器。",
                  "Start with the Shittim Chest, then research a school tech to unlock weapons." },
                { "本模组需要「起航远洋」DLC，并会一并加载武器包。",
                  "This mod needs the High Seas DLC and also loads the weapon pack." },
                { "左侧其余条目按系统逐个说明。",
                  "The other topics on the left cover each system in turn." },
            }))
        },
        {
            id = "cost",
            name = Txt("COST 蓝条", "The COST Bar"),
            items = Join({ Image(GUIDE_A1 .. "E1.png", 0, 0, 564, 96) }, Lines(0, 108, 660, {
                { "COST 是开火资源：武器简介里写着每次开火要花多少。",
                  "COST is the firing resource; each tooltip lists what a shot costs." },
                { "COST 不足时武器打不出去，还会多等 1 秒装填。",
                  "Without enough COST the weapon will not fire and waits 1 extra second to reload." },
                { "COST 上限由装置提供；恢复来自装置与场上学生武器。",
                  "COST capacity comes from devices; regen comes from devices and student weapons on the field." },
                { "学生武器按档位产 COST/s：小 0.02 / 中 0.04 / 大 0.06 / 重 0.08。",
                  "Student weapons generate COST/s by class: Light 0.02 / Medium 0.04 / Large 0.06 / Heavy 0.08." },
                { "辅助 0.01（四名拐 0.02~0.05）；学院科技再乘 1.2/1.1/1.0。",
                  "Support 0.01 (four buffers 0.02-0.05); school tech multiplies it by 1.2/1.1/1.0." },
                { "奥秘之书每本 +8% 恢复倍率（上限 +120%），精通证书每本 -15%。",
                  "Each UltimateSkillBook adds +8% regen (cap +120%); each MaterialBook -15%." },
                { "COST 装置被打掉，上限会立刻跟着下降。",
                  "Lose a COST device and your capacity drops immediately." },
                { "选中武器时，COST 条上方会显示它的价格与当前折扣。",
                  "Selecting a weapon shows its price and any discount above the COST bar." },
            }))
        },
        {
            id = "shittim",
            name = Txt("什亭之匣与学院科技", "Chest and School Tech"),
            items = Join({ Image(GUIDE_A2 .. "schools.png", 0, 0, 408, 236) }, Lines(0, 248, 660, {
                { "什亭之匣是全部科技与装置的前置，开局就能造。",
                  "The Shittim Chest unlocks every tech and device and can be built at once." },
                { "它提供 COST 上限 +10 与每秒 0.1 的恢复。",
                  "It gives +10 COST capacity and 0.1 regen per second." },
                { "七座学院科技各自解锁本院学生，并提升本院学生 COST 恢复（+20%/+10%/+0%）。",
                  "Seven school techs unlock their students and boost their COST regen (+20%/+10%/+0%)." },
                { "三一：治疗与支援。千年：数量最多，含大型与王女。",
                  "Trinity: healing and support. Millennium: the biggest roster, incl. Large and Princess." },
                { "格黑娜：持续输出。阿比多斯：直射与抛射。SRT：防空与狙击。",
                  "Gehenna: sustained fire. Abydos: direct and lobbed. SRT: AA and snipers." },
                { "海兰德：增益。阿里乌斯：狙击与减伤。",
                  "Highlander: buffs. Arius: snipers and damage reduction." },
            }))
        },
        {
            id = "unlock",
            name = Txt("定时解锁与拱心石", "Timed Unlocks and KeyStone"),
            items = Join({ Image(path .. "/devices/KeyStone/base.png", 0, 0, 110, 110) }, Lines(0, 122, 660, {
                { "部分内容开局隐藏，到点自动出现在建造菜单：",
                  "Some content starts hidden and appears in the build menu on schedule:" },
                { "10 分钟：梓（泳装）与三组装置升级", "10 min: Azusa (Swimsuit) and the three device upgrades" },
                { "12 分钟：全部大型武器", "12 min: every Large weapon" },
                { "18 分钟：全部重型武器", "18 min: every Heavy weapon" },
                { "20 分钟：复合装甲", "20 min: composite armour" },
                { "24 分钟：凯伊", "24 min: Kei" },
                { "30 分钟：拱心石", "30 min: KeyStone" },
                { "40 分钟：爱丽丝可升级为王女（需千禧年/匣子/凯伊）",
                  "40 min: Alice can upgrade to Princess (needs Millennium / Chest / Kei)" },
                { "拱心石拿资源换 COST：上限 +10、恢复 +0.3/秒。",
                  "The KeyStone buys COST with resources: +10 cap, +0.3/s regen." },
                { "代价：金属 -150/秒、电力 -2500/秒，上限 -7500/-125000。",
                  "Cost: -150 metal/s, -2500 power/s, and caps -7500/-125000." },
                { "解锁的武器仍要造对应学院科技，否则只显示为锁定。",
                  "Unlocked weapons still need their school tech, or the icon stays locked." },
            }))
        },
        {
            id = "type",
            name = Txt("属性克制", "Type Advantage"),
            items = Join({ Image(GUIDE_A1 .. "E3.png", 0, 0, 600, 301) }, Lines(0, 313, 660, {
                { "四种属性：爆炸、贯穿、神秘、振动，简介里用颜色标注。",
                  "Four types: Explosive, Piercing, Mystic, Vibration, marked by colour in tooltips." },
                { "打中克制的装甲最多 200% 伤害，被抗只剩 50%。",
                  "Hitting a weak armour deals up to 200%; resisted hits deal only 50%." },
                { "同一种装甲对不同属性差别很大，混搭武器才拆得动各种要塞。",
                  "Each armour reacts very differently per type — mix weapons to crack any base." },
                { "详情卡上的色块表示这把武器克制哪种装甲。",
                  "The colour block on a detail card shows which armour that weapon counters." },
            }))
        },
    }
}

local WEAPONS = {
    id = "ba_weapons",
    name = Txt("武器", "Weapons"),
    tutorials = {
        {
            id = "classes",
            name = Txt("武器类别与编组", "Classes and Grouping"),
            items = Join({ Image(GUIDE_A2 .. "groups.png", 0, 0, 496, 68) }, Lines(0, 80, 660, {
                { "武器分五档：小型、中型、大型、重型、辅助。",
                  "Five classes: Light, Medium, Large, Heavy and Support." },
                { "档位越高，造价与体型越大，点选框也越大。",
                  "Higher classes cost more, look bigger and have a larger selection box." },
                { "每把学生武器属于一个学院（DFL 例外），建造菜单按学院分组显示。",
                  "Each student weapon belongs to a school (DFL excepted); the build menu groups them by that." },
                { "顶部分组按钮可把同学院的多把武器编成一组。",
                  "The group button on top binds several same-school weapons into one group." },
                { "一组最多 3 把，组内武器一起开火，各自扣自己的 COST。",
                  "Up to 3 per group; they fire together and each pays its own COST." },
                { "大型与重型开局隐藏，要等解锁时间（见「定时解锁与拱心石」）。",
                  "Large and Heavy weapons stay hidden until their unlock time." },
                { "辅助武器不直接打伤害，负责治疗、护盾、增益与减伤。",
                  "Support weapons deal no damage; they heal, shield, buff and reduce damage." },
                { "换学院就等于换打法，各学院的组合思路差别很大。",
                  "Switching schools changes your whole plan — their mixes play very differently." },
            }))
        },
        {
            id = "ex",
            name = Txt("模式武器（EX）", "Mode Weapons (EX)"),
            items = Join({ Image(GUIDE_A1 .. "E8A2.png", 0, 0, 446, 209) }, Lines(0, 221, 660, {
                { "日奈、伊吕波、芹香开火后会进入 EX 形态。",
                  "Hina, Iroha and Serika enter an EX form after firing." },
                { "形态里可打的次数有限，右上角会显示剩余次数与剩余时间。",
                  "The form allows only a few shots; the top-right hint shows shots and time left." },
                { "每次射击仍然照常消耗 COST。",
                  "Every shot still spends COST as usual." },
                { "次数用完或时间结束，武器会自动回到普通形态。",
                  "When the shots or the timer run out, it reverts on its own." },
                { "日奈 3 次（15 秒）、伊吕波 5 次（45 秒），芹香 30 秒内可打 999 次。",
                  "Hina 3 shots (15s), Iroha 5 (45s), and Serika up to 999 shots in 30s." },
                { "日和（泳装）不是 EX：由日和升级（1200 金属、15000 电力、21.25 秒）。",
                  "Hiyori (Swimsuit) is not EX — it upgrades from Hiyori (1200 metal, 15000 power, 21.25s)." },
            }))
        },
        {
            id = "aura",
            name = Txt("强化光环", "Enhancement Aura"),
            items = Join({ Image(GUIDE_A1 .. "E6.png", 0, 0, 400, 246) }, Lines(0, 258, 660, {
                { "光、梓（泳装）、凯伊开火时放出光环，强化范围内的友方射弹。",
                  "Hikari, Azusa (Swimsuit) and Kei cast an aura that upgrades friendly shots inside it." },
                { "强化后的子弹会额外复制出子射弹，伤害与效果随之变化。",
                  "Enhanced shots spawn child projectiles with extra damage and effects." },
                { "光环持续 15~20 秒，冷却 60~120 秒，要挑时机开。",
                  "The aura lasts 15-20s while the cooldown is 60-120s, so pick your moment." },
                { "三个光环能同时存在，一发子弹可被多条光环依次改造。",
                  "All three can stack; one shot can be reworked by several auras in turn." },
                { "光附带 EMP，梓附带混乱，凯伊只加伤害与溅射。",
                  "Hikari adds EMP, Azusa adds Chaos, Kei only adds damage and splash." },
                { "女仆绿、女仆爱丽丝、临战爱丽丝只吃凯伊强化且每次 1 发；爱丽丝三源均可。",
                  "MidoriM, AliceM and AliceA only take Kei at 1 copy; Alice takes all three." },
            }))
        },
        {
            id = "shield",
            name = Txt("护盾武器", "Shield Weapons"),
            items = Join({
                Image(GUIDE_A1 .. "E4.png", 0, 0, 290, 256),
                Image(GUIDE_A1 .. "E5.png", 300, 0, 77, 96),
            }, Lines(0, 268, 660, {
                { "优香与玛丽是纯护盾：开火后展开一个球形力场。",
                  "Yuuka and Mari are pure shields: firing raises a spherical field." },
                { "力场会拦停穿过的射弹，并吃掉落在罩内的溅射。",
                  "It stops projectiles passing through and swallows splash inside it." },
                { "罩子有耐久，越接近破碎越透明，打光才消失。",
                  "The dome has hit points, fades as they drop and vanishes when spent." },
                { "右上角提示会显示护盾剩余耐久与剩余时间。",
                  "A top-right hint shows the shield's hit points and time left." },
                { "胡桃、星野（泳装）与星野（临战）的护盾是「边打边守」，没有力场。",
                  "Kurumi, Hoshino (Swimsuit) and Hoshino (Armed) fight while defending and have no field." },
            }))
        },
    }
}

local DEVICES = {
    id = "ba_devices",
    name = Txt("装置与材料", "Devices and Materials"),
    tutorials = {
        {
            id = "resources",
            name = Txt("资源与科技装置", "Resource and Tech Devices"),
            items = Join({ Image(GUIDE_A2 .. "devices.png", 0, 0, 333, 256) }, Lines(0, 268, 660, {
                { "青辉石矿井与矿仓提供金属，并能升级成神名文字版。",
                  "Pyroxene mines and storage supply metal and upgrade into Eleph versions." },
                { "AP 电池提供 5500 电力储量；升级版 11000 并发电 50/秒。",
                  "AP-batteries hold 5500 power; the upgraded one holds 11000 and makes 50/s." },
                { "先生发电机 +120 电/秒，但 -1 金属/秒。",
                  "Sensei makes +120 power/s at the cost of -1 metal/s." },
                { "奥秘之书：每秒 -10 金属/-100 电力，COST 上限 +0.2、恢复 +8%。",
                  "UltimateSkillBook: -10 metal/-100 power per second, +0.2 COST cap and +8% regen." },
                { "精通证书：每秒 +12 金属/+150 电力，COST 上限 -1、恢复 -15%。",
                  "MaterialBook: +12 metal/+150 power per second, -1 COST cap and -15% regen." },
                { "阿罗娜与普拉娜各 +200 电/秒、+5 金属/秒。",
                  "Arona and Plana each give +200 power/s and +5 metal/s." },
            }))
        },
        {
            id = "upgrade",
            name = Txt("装置升级链", "Device Upgrades"),
            items = Join({ Image(path .. "/devices/PX2/base.png", 0, 0, 92, 149) }, Lines(105, 0, 595, {
                { "10 分钟后三组装置能在升级中心里升级：", "Three device lines upgrade at the Upgrade Centre after 10 minutes:" },
                { "青辉石矿井 → 神名文字矿井（450 金属/5000 电力）", "Pyroxene mine to Eleph mine (450 metal/5000 power)" },
                { "青辉石矿仓 → 神名文字矿仓（400 金属/3500 电力）", "Pyroxene storage to Eleph storage (400 metal/3500 power)" },
                { "AP 电池 → AP 电池 EX（375 金属/5000 电力）", "AP-battery to AP-battery EX (375 metal/5000 power)" },
                { "升级版产量与储量更高、造价更高；只有 AP 电池爆炸伤害更大。",
                  "Upgrades produce and store more and cost more; only the AP-battery explodes harder." },
                { "升级只替换原有装置，不会在建造菜单里多出一项。",
                  "The upgrade replaces the old entry; it never adds a second build option." },
            }))
        },
        {
            id = "basetile",
            name = Txt("占领据点", "Base Tile"),
            items = Join({ Image(path .. "/devices/BaseTile/base.png", 0, 0, 110, 220) }, Lines(125, 0, 575, {
                { "「占领据点」是可以随身携带的临时核心。",
                  "The Base Tile is a portable temporary core." },
                { "把它建进失去核心的要塞，那座要塞立刻归你。",
                  "Build it into a fort that lost its core and that fort becomes yours at once." },
                { "它同时是小型反应堆与矿井（+400 电/秒、+20 金属/秒）。",
                  "It doubles as a small reactor and mine (+400 power/s, +20 metal/s)." },
                { "耐久只有 50，被打掉会爆炸并点燃周围。",
                  "It has only 50 hit points; destroyed, it explodes and sets the area alight." },
                { "每队限一座，且需要什亭之匣科技。",
                  "One per team, and it needs the Shittim Chest tech." },
            }))
        },
        {
            id = "materials",
            name = Txt("钢板与门", "Plates and Doors"),
            items = Join({ Image(GUIDE_A2 .. "materials.png", 0, 0, 370, 276) }, Lines(0, 288, 660, {
                { "本模组新增普通/背景钢板、1~4 级装甲与门、复合装甲。",
                  "New here: plain steel, a background plate, armour tiers 1-4 with doors, and composite armour." },
                { "1~4 级装甲耐久相同：轻装甲抗贯穿弱爆炸，重装甲抗神秘/振动弱贯穿。",
                  "Tiers 1-4 share HP: Light resists Piercing, weak to Explosive; Heavy resists Mystic/Vibration, weak to Piercing." },
                { "特殊装甲抗爆炸弱神秘（振动 150%），弹力装甲抗爆炸弱振动。",
                  "Special resists Explosive and is weak to Mystic (Vibration 150%); Elastic resists Explosive and is weak to Vibration." },
                { "复合装甲耐久 2700、抗神秘/振动，20 分钟解锁。",
                  "Composite has 2700 hit points, resists Mystic/Vibration, and unlocks at 20 minutes." },
                { "盾门需电力维持（每秒 0.25），可反弹光束；拆板按比例返还。",
                  "The shield door needs 0.25 power/s, reflects beams, and plates refund part of their cost when scrapped." },
            }))
        },
    }
}

local COMPAT = {
    id = "ba_compat",
    name = Txt("兼容与设置", "Compatibility and Options"),
    tutorials = {
        {
            id = "commander",
            name = Txt("指挥官兼容", "Commander Support"),
            items = Lines(0, 6, 660, {
                { "本模组的武器已接入大部分指挥官，按各自说明生效。",
                  "Most commanders are wired into the mod's weapons and work as described." },
                { "散射大师：连发型 +10% 炮弹、扩散 -65%；飓风：回收 +300%、维修 +50%。",
                  "Scattershot: +10% burst rounds and -65% spread; Speed Demon: +300% reclaim and +50% repair." },
                { "建筑师：建造 +200%、容器 +25~30%；神速：强化资源装置、可降级回收 75%。",
                  "Builder: +200% build speed, +25-30% container capacity; Overclocker: boosts resource devices, refunds 75% on downgrade." },
                { "火鸟：加农炮/20mm 点燃；疣猪：装弹 -15%、BA 伤害/溅射 +10%。",
                  "Fireman: cannons and 20mm ignite structures; Heavy Weapons: -15% reload and +10% BA damage/splash." },
                { "鹰眼：激光瞄准、溅射 +20%；终结者：地基免费、碎片、对钢板门 +10%。",
                  "Marksman: laser sights and +20% splash; Buster: free foundations, shards, +10% vs plates and doors." },
                { "雷枭：擦身而过的弹会放电，护盾与治疗弹不参与。",
                  "Fulminator zaps from near misses; shields and healing shots are excluded." },
                { "渗透只挂图标，幽灵给弹道预览，守财奴武器开火 COST -50%。",
                  "Seep only marks icons, Spy adds trajectory previews, Miser cuts weapon firing COST by 50%." },
                { "指挥官效果与模组系统乘算叠加，具体以游戏内为准。",
                  "Commander effects multiply with mod systems — trust the numbers shown in game." },
            })
        },
        {
            id = "lightning",
            name = Txt("DLC3 闪电", "DLC3 Lightning"),
            items = Lines(0, 6, 660, {
                { "DLC3 的闪电光束会把高伤射弹变成一大串电弧。",
                  "DLC3 lightning beams turn high-damage projectiles into long chains of arcs." },
                { "本模组限制了电弧的规模与递归深度，避免多弹武器把整局拖垮。",
                  "We cap how far those arcs chain so multi-projectile weapons cannot stall a match." },
                { "雷枭的近失闪电打的是装置，不看板材。",
                  "Fulminator's near-miss lightning hits devices directly and ignores plates." },
                { "被力场盾罩住的目标，闪电打不进去。",
                  "Targets inside a shield field cannot be zapped." },
                { "遇到异常卡顿，先看是否同时开了多把高弹数武器。",
                  "If a match stutters, check whether several high-shot-count weapons fired at once." },
            })
        },
        {
            id = "options",
            name = Txt("设置与画面提示", "Options and Hints"),
            items = Lines(0, 6, 660, {
                { "按 F9 打开模组设置，可调性能模式、COST 条位置与动画开关。",
                  "Press F9 for mod options: performance mode, COST bar position and animation toggles." },
                { "设置里还能开关 COST 动画、立绘动画与主播模式。",
                  "You can also toggle COST animation, portrait animation and streamer mode." },
                { "右上角提示会显示解锁倒计时、护盾耐久与 EX 剩余次数。",
                  "Top-right hints show unlock countdowns, shield hit points and EX shots left." },
                { "选中武器时，COST 条上方也会显示它的 COST 与折扣。",
                  "Selecting a weapon also shows its COST and discount above the COST bar." },
                { "指南与设置分别由两个公共框架提供，两个都要启用。",
                  "This guide and the options come from two shared frameworks; enable both." },
                { "画面太花时，先把性能模式调到「流畅」、关掉立绘动画。",
                  "If the screen feels busy, set performance mode to Fast and turn portraits off." },
            })
        },
    }
}

local TACTICS = {
    id = "ba_tactics",
    name = Txt("战术打法", "Tactics"),
    tutorials = {
        {
            id = "opening",
            name = Txt("开局发育（0~3 分钟）", "Opening (0-3 min)"),
            items = Join({ Image(GUIDE_T1 .. "takeoff.png", 0, 0, 589, 258) }, Lines(0, 270, 660, {
                { "先造什亭之匣：它是全部科技与装置的前置。",
                  "Start with the Shittim Chest - it is the prerequisite for every tech and device." },
                { "接着造阿罗娜与普拉娜两座小型支援装置，抬初期产能。",
                  "Then build Arona and Plana, two compact support devices, to lift early output." },
                { "铺 2~4 座青辉石矿井，再补一座青辉石矿仓与一座 AP 电池。",
                  "Lay 2-4 Pyroxene mines, then add one Pyroxene storage and one AP-battery." },
                { "把矿井铺满 8 座，随后建升级中心。",
                  "Fill the line up to eight mines, then put up the Upgrade Centre." },
                { "补齐 3 座矿仓与 AP 电池；电力吃紧时再加 4~8 座先生发电机。",
                  "Add the remaining storage and batteries; if power runs short, build 4-8 Sensei generators." },
                { "有余量就先升级 4 座 AP 电池与矿仓，约需 4800 金属与 50000 电力。",
                  "With spare resources, upgrade four batteries and stores - roughly 4800 metal and 50000 power." },
            }))
        },
        {
            id = "growth",
            name = Txt("发育路线（中大图 7 分钟）", "Development Route"),
            items = Join({ Image(GUIDE_T1 .. "route_growth.png", 0, 0, 430, 243) }, Lines(0, 255, 660, {
                { "中大图约 7 分钟、官方小图约 9 分钟后转入发育路线。",
                  "On big maps the switch comes around 7 minutes; on official small maps around 9." },
                { "按手上资源继续补矿井、矿仓与电池，并把已建的逐个升级。",
                  "Keep adding mines, storage and batteries from what you have, upgrading as you go." },
                { "目标是矿井铺满，矿仓与电池顶到各自上限。",
                  "Aim to max out the mines and to cap the storage and batteries." },
                { "产能稳定后一次性补齐七座学院科技，前中期武器就全开了。",
                  "Once income is stable, research all seven school techs in one go; the mid-game roster opens up." },
                { "之后按对手阵容补攻击武器，同时保持防线完整。",
                  "Then add attack weapons to answer their lineup while keeping your walls intact." },
                { "发育更稳，但对手速攻时要提前备好护盾与治疗。",
                  "Development is safer, but against a rush you need shields and healing early." },
            }))
        },
        {
            id = "rush",
            name = Txt("速攻路线（12 分钟前）", "Rush Route (before 12 min)"),
            items = Join({
                Image(GUIDE_T1 .. "route_rush_tech.png", 0, 0, 656, 60),
                Image(GUIDE_T1 .. "route_rush_units.png", 0, 68, 199, 105),
            }, Lines(0, 185, 660, {
                { "速攻的目标是在大型武器解锁前把攻击力压出来。",
                  "A rush aims to field real firepower before Large weapons unlock." },
                { "先补阿里乌斯与阿拜多斯两座学院科技。",
                  "Build the Arius and Abydos school techs first." },
                { "出日和、星野与白子；资源够就把日和升成泳装，穿甲极强。",
                  "Field Hiyori, Hoshino and Shiroko; upgrade Hiyori to Swimsuit when you can - its penetration is excellent." },
                { "格黑娜学院的学生前期同样强势：伊织、伊吹、睦月都能直接上。",
                  "Gehenna students are just as strong early: Iori, Ibuki and Mutsuki all work." },
                { "武器就位后立刻补防御，不要把资源全压在进攻上。",
                  "Fortify as soon as the weapons are up; do not sink everything into offence." },
                { "速攻也要守资源底线，见「共同目标与辅助位」。",
                  "A rush still has to hit the income floor - see the shared targets topic." },
            }))
        },
        {
            id = "shared",
            name = Txt("共同目标与辅助位", "Shared Targets and Supports"),
            items = Join({ Image(GUIDE_T1 .. "shared_supports.png", 0, 0, 295, 180) }, Lines(0, 192, 660, {
                { "两条路线的底线一样：12 分钟前把产能拉起来。",
                  "Both routes share one floor: get your income up before the 12-minute mark." },
                { "储量目标：金属 12000 以上、电力 99999 以上。",
                  "Storage targets: at least 12000 metal and 99999 power." },
                { "产量目标：金属每秒 100 以上、电力每秒 2500 以上。",
                  "Output targets: at least 100 metal and 2500 power per second." },
                { "至少备好几门能开火的武器，并把防御补完整（见「钢板与门」）。",
                  "Have several weapons actually firing, and finish your defences (see Plates and Doors)." },
                { "辅助位首选优香与玛丽：两座护盾，关键时刻挡下齐射。",
                  "For support, Yuuka and Mari bring two shields that stop a volley when it counts." },
                { "亚津子提供减伤，濑名负责回血，续航全靠这两位。",
                  "Atsuko cuts incoming damage and Sena heals - they carry your sustain." },
                { "辅助不占输出位，但决定劣势时能不能撑住。",
                  "Support adds no damage, but it decides whether you survive a bad trade." },
            }))
        },
        {
            id = "mid_defence",
            name = Txt("中期：清位与防线", "Mid-game: Slots and Defences"),
            items = Join({ Image(GUIDE_T2 .. "mid_defence.png", 0, 0, 289, 200) }, Lines(0, 212, 660, {
                { "12~18 分钟是中期：先把多余的武器位空出来，只留前期还能用的。",
                  "Minutes 12-18 are the mid-game: clear surplus weapon slots and keep only early weapons still worth it." },
                { "前线要至少做到 3×2×2，也就是两层 3×2 的门。",
                  "Bring the front wall to at least 3x2x2 - two layers of 3x2 doors." },
                { "这是为了扛住女仆爱丽丝这类大范围溅射，也包括莱依这类高穿深弹。",
                  "That is what stops wide splash such as AliceM, and deep penetrators such as Rei." },
                { "最外层建议用盾门，它能把一部分来袭弹反弹回去。",
                  "Build the outermost layer from shield doors - they reflect part of the incoming fire." },
                { "梓（泳装）此时已解锁，光与梓至少要造出一个当拐。",
                  "Azusa (Swimsuit) is unlocked by now; build at least one buffer - Hikari or Azusa." },
                { "拐决定后面两条流派打不打得出伤害，不能省。",
                  "The buffer is what makes either route deal damage; do not skip it." },
            }))
        },
        {
            id = "mid_builds",
            name = Txt("中期：两条流派", "Mid-game: Two Builds"),
            items = Join({ Image(GUIDE_T2 .. "mid_routes.png", 0, 0, 336, 200) }, Lines(0, 212, 660, {
                { "溅射流：用大范围覆盖压制，对手阵型越密集越好用。",
                  "Splash build: blanket the base with area damage; the tighter their layout, the better." },
                { "核心是女仆桃井（3×3 高爆）、泳装星野（高冲击）与响（高抛）。",
                  "Core is MomoiM (3x3 high-explosive), HoshinoS (high impact) and Hibiki (high arc)." },
                { "再补柚子（小伤害榴弹）、睦月（抛射）与白子（破盾）。",
                  "Fill in with Yuzu (light grenade), Mutsuki (lobbed) and Shiroko (shield breaker)." },
                { "高伤流：用单体爆发拆要塞，对手防线薄但关键点多时更好用。",
                  "Damage build: burst single targets; best when their wall is thin but has key nodes." },
                { "核心是女仆爱丽丝（破防兼破盾）与莱依（高穿）。",
                  "Core is AliceM (breaks armour and shields) and Rei (high penetration)." },
                { "再配望（空中打击）、伊吕波与伊吹（双人配合、高抛定位）与女仆绿（高爆）。",
                  "Add Nozomi (air strike), Iroha and Ibuki (a paired, lobbed duo) plus MidoriM (high-explosive)." },
                { "两条流派可以按对手混搭，不必死守一种。",
                  "Mix the two against different opponents; no need to lock into one." },
            }))
        },
        {
            id = "mid_economy",
            name = Txt("中期：资源与操作", "Mid-game: Resources and Play"),
            items = Join({ Image(GUIDE_T2 .. "mid_economy.png", 0, 0, 252, 180) }, Lines(0, 192, 660, {
                { "主力攻击期要舍得资源：多造奥秘之书，把 COST 恢复堆起来。",
                  "In the main attack phase, spend freely: stack UltimateSkillBooks to push COST regen up." },
                { "武器开火消耗的是 COST 而不是资源，别把资源留着不用。",
                  "Weapons fire with COST, not resources - do not sit on unspent metal and power." },
                { "参考配置：主力武器若干，外加 5 本以上奥秘之书，COST 恢复做到每秒 0.4 以上。",
                  "Reference setup: your main weapons plus five or more UltimateSkillBooks, for 0.4 COST per second or better." },
                { "优香是可以移动的护盾，玛丽再补一面，两座都随时可用。",
                  "Yuuka is a shield you can move; Mari adds a second, and both stay available." },
                { "亚津子的减伤要一直开着，它是中期续航的主要来源。",
                  "Keep Atsuko's damage reduction on; it is your main sustain in the mid-game." },
                { "集火时先开拐再一起开火，强化子射弹让这一轮伤害高一档。",
                  "For a focused hit, fire the buffer first then volley together; the enhanced child projectiles lift that round." },
                { "中期没有万能解，对方换流派就跟着换。",
                  "There is no universal answer in the mid-game - follow their switch." },
            }))
        },
        {
            id = "late_mid",
            name = Txt("中后期（18~30 分钟）", "Late Mid-game (18-30 min)"),
            items = Join({ Image(GUIDE_T3 .. "late_heavy.png", 0, 0, 555, 200) }, Lines(0, 212, 660, {
                { "18 分钟起重型武器解锁：先腾出重型武器位，再按顺序补装备。",
                  "Heavy weapons unlock at 18 minutes: free their slots first, then fill them in order." },
                { "顺序是先造武器、后补奥秘之书；反过来就凑不出补武器与布防的资源。",
                  "Build weapons first and the UltimateSkillBooks after; reversed, nothing is left for weapons or walls." },
                { "这个阶段什么顺手就用什么，每把重型武器都有自己的打法。",
                  "At this stage use whatever suits you - every Heavy weapon plays differently." },
                { "24 分钟凯伊解锁，记得补上一把，它是重要的增益来源。",
                  "Kei unlocks at 24 minutes - add one, it is a major buff source." },
                { "25 分钟前应该拿得出熟练的重型武器，并有一套成型的要塞与防御。",
                  "By about 25 minutes you should have a Heavy weapon you trust and a finished fort with real defences." },
                { "防线不达标的话，光靠重型武器也守不住打下来的收益。",
                  "If the wall is not up to it, Heavy damage alone will not hold the ground you take." },
            }))
        },
        {
            id = "late",
            name = Txt("后期（30~40 分钟）", "Late Game (30-40 min)"),
            items = Join({ Image(GUIDE_T3 .. "late_keystone.png", 0, 0, 273, 160) }, Lines(0, 172, 660, {
                { "30 分钟拱心石解锁：它拿大量资源换 COST 上限与恢复。",
                  "The KeyStone unlocks at 30 minutes; it trades huge resources for COST capacity and regen." },
                { "先确认要塞成型、防御机制齐全，再建拱心石。",
                  "Confirm the fort is finished and its defences work before placing the KeyStone." },
                { "建好之后资源会持续流失，换来的是几乎用不完的 COST。",
                  "Once built it drains resources continuously in exchange for near-unlimited COST." },
                { "这个阶段拼的是意识与操作，没有固定套路可教。",
                  "From here it is about awareness and APM - there is no fixed script to teach." },
                { "就算要塞建得再大，拐加上重型武器也能把它轰成渣。",
                  "No matter how big a fort is, a buffer plus Heavy weapons can flatten it outright." },
                { "保持进攻节奏，别把资源全压在防守上。",
                  "Keep the pressure on; do not sink everything into defence." },
            }))
        },
        {
            id = "endgame",
            name = Txt("大后期（40 分钟以上）", "Endgame (40 min+)"),
            items = Join({ Image(GUIDE_T3 .. "late_princess.png", 0, 0, 477, 170) }, Lines(0, 182, 660, {
                { "40 分钟爱丽丝可升级为王女（需千禧年/匣子/凯伊），它是本模组的最终武器。",
                  "At 40 minutes Alice can upgrade to Princess (needs Millennium / Chest / Kei), the mod's final weapon." },
                { "升级要 200 秒（1000 金属、9000 电力），开火要 10000 金属与 99999 电力。",
                  "Upgrading takes 200s (1000 metal, 9000 power); firing costs 10000 metal and 99999 power." },
                { "先确认双方已打成互相破不了防的僵局，再考虑出王女。",
                  "Get to a stalemate where neither side can break through, then consider fielding her." },
                { "王女血量极厚，要保护的重点是它下方的支撑板。",
                  "She has enormous hit points; what you must protect is the bracing underneath her." },
                { "开火前储备 10000 金属、99999 电力与 10 点 COST。",
                  "Before firing, bank 10000 metal, 99999 power and 10 COST." },
                { "这种局里谁先打出第一发，谁就赢。",
                  "In these match-ups whoever lands the first shot wins." },
            }))
        },
    }
}

BA_GUIDE_CATEGORIES = { BASICS, WEAPONS, DEVICES, COMPAT, TACTICS }

-- HUD 上那个入口按钮的文案写死在框架自己的 L10N 里、没有对外接口，
-- 只能注进它的脚本环境改；副作用是同一框架下所有模组的入口按钮共用这一份文案。
local BA_GUIDE_TOGGLE_CODE = [=[
    if type(L10N) == "table" then
        L10N.toggle = { Chinese = "新手必读！", English = "Must-Read!" }
    end
]=]

local function BA_ApplyGuideToggle()
    if type(ExecuteInScript) ~= "function" then return end
    local targets = { "3810614148/script.lua", "mods/3810614148/script.lua" }
    for index = 1, #targets do
        pcall(ExecuteInScript, targets[index], TEAM_ANY, BA_GUIDE_TOGGLE_CODE)
    end
end

function BA_RegisterModGuide()
    if type(CallScript) ~= "function" then return 0 end
    if BA_GUIDE_REGISTERED then return 0 end
    BA_ApplyGuideToggle()
    local registered = 0
    for index = 1, #BA_GUIDE_CATEGORIES do
        local ok = pcall(CallScript, "3810614148/script.lua", TEAM_ANY, "addModGuide",
                         { BA_GUIDE_CATEGORIES[index] }, false)
        if ok then registered = registered + 1 end
    end
    BA_GUIDE_REGISTERED = true
    return registered
end
