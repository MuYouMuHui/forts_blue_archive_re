
--------------------------------------------------------------------
-- 散射大师:BA 武器弹数强化(被动)+ 精准模式(主动)
-- 本文件注册自 bacu ree 的 weapons/projectile_list.lua
--
-- 引擎事实(多局日志实测):
--   * 射弹定义(Projectiles)只在加载 pass 中可见可改:每局按
--     队伍×主动状态 共 4 个 pass,pass 从缓存的原始定义重建,
--     所以回调每次执行都要重新应用(幂等标记只在单 pass 内有效)。
--   * 运行时(Update/Load 事件)任何 Mod 环境 Projectiles 都是 nil;
--     指挥官环境同样看不到;指挥官子 Mod 的 weapons/ 文件夹从不
--     被扫描。唯一有效入口:被激活 Mod 的 weapons/ 特殊文件
--     (projectile_list.lua)里注册的 RegisterApplyMod 回调——
--     BA 自己的 projectile_list.lua 就是这么跑的(每局 4 次)。
--   * bacu ree 激活顺序在 BA 之前:本回调先于 BA 的变体生成执行,
--     直接修改基础 BA_ 射弹,BA 随后 DeepCopy 出的变体继承修改。
--
-- 同一份逻辑在 weapon_list.lua 再注册一次(那个上下文能看到
-- Weapons 表):靠幂等标记保证只收敛不叠加,哪个上下文缺哪个表
-- 就由另一个补上。
--
-- ==== 下面 16 张 Effects.Age 覆盖表的写法约定 ====
-- 这些覆盖表是逐字核对 BA 原弹链后手写的,绝大多数是"固定间隔、
-- 同一个值"的重复项。凡是这种纯等差的段,一律用下面两个生成器
-- 写,不再逐个 t 键罗列;夹杂异类项(标记弹、异形子射弹、不均匀
-- 间隔、跨多个值的)的表保持显式书写,以免把差异藏进循环里。
--
-- 保持语义严格不变:生成器只负责"起点 + 步长 + 个数 -> t键"的
-- 机械展开,值与终止项仍在各自块里显式写出。
local function ageStep(t0, step, n, value)
	local age = {}
	for i = 0, n - 1 do
		age["t" .. (t0 + i * step)] = value
	end
	return age
end

-- 两段等差的合并(BA_Mika 用:3600 起 5 发,跳过空档后 4400 起 7 发)
local function ageStep2(t0, step1, n1, value1, t1, step2, n2, value2)
	local age = ageStep(t0, step1, n1, value1)
	for i = 0, n2 - 1 do
		age["t" .. (t1 + i * step2)] = value2
	end
	return age
end

--
-- 分类规则:
--   多轮单发(EX 上限型:日奈/伊吕波/芹香)          → EX 射击上限 +1
--   多轮单发(Age 多轮型:白子/伊吹/胡桃/伊织/梓/米卡/绿)→ 追加 1 轮
--   单轮单发(爱丽丝/花凛等 14 把,见 SCSHOT_DOUBLE_WEAPONS)
--                                                → 一次开火 2 发
--   多发(桃井/真纪/花子/星野/妮可/毒雾)           → 总弹数 ×1.1
--       平均分到各轮,向上取整
--------------------------------------------------------------------

local function sLog(msg)
	if Log then
		Log("Scattershot: " .. msg)
	end
end

--sLog("bacu ree weapons/projectile_list.lua evaluated")

local SCSHOT_STDMULT = 0.35

-- 支援链根名(射弹 SaveName 含这些子串即跳过,连同它们的变体)
local SCSHOT_SUPPORT_ROOTS = {
	"BA_Mari", "BA_MARIR2", "BA_Yuuka", "BA_Seia", "BA_Kei", "BA_Ui",
	"BA_Hikari", "BA_Ayane", "BA_Sena", "BA_Miyu", "BA_MikaW",
}

-- 双发武器(武器定义 ProjectilesEachRound ×2)的链根:
-- 整条链随武器级双发放大,不再参与 Age 级缩放,避免叠加
local SCSHOT_DOUBLE_ROOTS = {
	"BA_Suzumi", "BA_Koharu", "BA_Junko", "BA_Kayoko", "BA_Otogi",
	"BA_Alice", "BA_Nozomi", "BA_Karin", "BA_Mutsuki", "BA_Miyako",
	"BA_Hare", "BA_Nagisa", "BA_Hinata", "BA_Saki", "BA_Misaki",
}

-- 单轮单发武器:一次开火 2 发(改武器定义 ProjectilesEachRound)
local SCSHOT_DOUBLE_WEAPONS = {
	"Suzumi", "Koharu", "Junko", "Kayoko", "Otogi", "Alice", "Nozomi",
	"Karin", "Mutsuki", "Miyako", "Hare", "Nagisa", "Hinata", "Saki",
	"Hiyori", "HiyoriS", "Misaki",
}

local function scshotContainsAny(saveName, roots)
	for _, root in ipairs(roots) do
		if string.find(saveName, root, 1, true) then
			return true
		end
	end
	return false
end

local function scshotIsBA(saveName)
	if type(saveName) ~= "string" then
		return false
	end
	return string.sub(saveName, 1, 3) == "BA_" or saveName == "uraniumProjectile_BA"
end

local function scshotParseTick(key)
	return tonumber(string.match(tostring(key), "^t(%d+)$"))
end

local function scshotCopyEntry(tbl)
	if DeepCopy then
		return DeepCopy(tbl)
	end
	local out = {}
	for k, v in pairs(tbl) do
		out[k] = v
	end
	return out
end

-- 多轮单发:追加 1 轮。优先把载体的纯自毁触发器({Terminate=true} 且
-- 不生成子弹)改造成"临终前再吐一轮";没有就克隆最后一轮插到空档。
local function scshotAddRound(age, list)
	local last = list[#list]

	for key, entry in pairs(age) do
		local t = scshotParseTick(key)
		if t and t > last.tick and type(entry) == "table"
			and entry.Terminate and entry.Projectile == nil then
			entry.Effect = last.entry.Effect
			entry.Offset = last.entry.Offset
			entry.Projectile = scshotCopyEntry(last.entry.Projectile)
			entry.Terminate = true
			entry.ScattershotExtraRound = true
			return true
		end
	end

	local nextTick = nil
	for key in pairs(age) do
		local t = scshotParseTick(key)
		if t and t > last.tick and (nextTick == nil or t < nextTick) then
			nextTick = t
		end
	end

	local step = last.tick - list[#list - 1].tick
	if not step or step <= 0 then
		step = 100
	end
	local candidate = last.tick + step
	if nextTick and candidate >= nextTick then
		candidate = nextTick - 1
	end
	while candidate > last.tick and age["t" .. candidate] do
		candidate = candidate - 1
	end
	if candidate > last.tick then
		local clone = scshotCopyEntry(last.entry)
		clone.ScattershotExtraRound = true
		age["t" .. candidate] = clone
		return true
	end
	return false
end

local function scshotScaleAgeEffects(proj)
	local age = proj.Effects.Age
	if type(age) ~= "table" then
		return false
	end

	-- 按"分裂出的射弹类型"分组,同一类型的触发器构成一个多轮组
	local groups = {}
	for key, entry in pairs(age) do
		local t = scshotParseTick(key)
		if t and type(entry) == "table" and type(entry.Projectile) == "table"
			and type(entry.Projectile.Type) == "string" then
			local typ = entry.Projectile.Type
			groups[typ] = groups[typ] or {}
			table.insert(groups[typ], { tick = t, entry = entry, spawn = entry.Projectile })
		end
	end

	local changed = false
	for _, list in pairs(groups) do
		if #list >= 2 then
			table.sort(list, function(a, b) return a.tick < b.tick end)
		end

		local rounds = #list
		local total = 0
		local allSingle = true
		local hasExtraRound = false
		local uniqueSpawns = {}
		for _, it in ipairs(list) do
			if it.entry.ScattershotExtraRound then
				hasExtraRound = true
			end
			if it.spawn.ScattershotOrigCount == nil then
				it.spawn.ScattershotOrigCount = it.spawn.Count or 1
			end
			local c = it.spawn.ScattershotOrigCount
			total = total + c
			if c ~= 1 then
				allSingle = false
			end
			uniqueSpawns[it.spawn] = true
		end

		if allSingle then
			-- 多轮单发:轮次 +1(单轮的终结弹/标记弹由双发规则处理)
			if rounds >= 2 and not hasExtraRound and scshotAddRound(age, list) then
				changed = true
			end
		else
			-- 多发:总弹数 ×1.1 平均分到各轮,向上取整
			local perRound = math.ceil(total * 1.1 / rounds)
			for spawn in pairs(uniqueSpawns) do
				spawn.Count = perRound
			end
			changed = true
		end
	end
	return changed
end

-- 精准模式:压缩 BA 射弹分裂散布(载体弹 Effects.Age 分裂子射弹的
-- StdDev)。|StdDev| >= 360 是全向环状散布(宫子 EMP 环、绿毒雾),
-- 属于武器几何设计,不压缩。
local function scshotPrecisionSet(on)
	for _, proj in ipairs(Projectiles) do
		if proj.Effects and scshotIsBA(proj.SaveName) then
			local spawns = {}
			local function collect(tbl)
				for _, v in pairs(tbl) do
					if type(v) == "table" then
						if type(v.StdDev) == "number" then
							if math.abs(v.StdDev) < 360 then
								table.insert(spawns, v)
							end
						else
							collect(v)
						end
					end
				end
			end
			collect(proj.Effects)
			for _, spawn in ipairs(spawns) do
				if on then
					if spawn.ScattershotOrigStdDev == nil then
						spawn.ScattershotOrigStdDev = spawn.StdDev
					end
					spawn.StdDev = spawn.ScattershotOrigStdDev * SCSHOT_STDMULT
				else
					if spawn.ScattershotOrigStdDev ~= nil then
						spawn.StdDev = spawn.ScattershotOrigStdDev
						spawn.ScattershotOrigStdDev = nil
					end
				end
			end
		end
	end
end

local function scshotRefresh()
	-- EX 射击上限 +1(日奈 3→4、伊吕波 5→6、芹香 999→1000)
	local exBoosted = 0
	if type(GENERIC_UPGRADE_CONFIG) == "table" then
		for _, key in ipairs({ "Hina", "Iroha", "Serika" }) do
			local cfg = GENERIC_UPGRADE_CONFIG[key]
			if cfg and type(cfg.max_shots) == "number" then
				if cfg.ScattershotBaseShots == nil then
					cfg.ScattershotBaseShots = cfg.max_shots
				end
				cfg.max_shots = cfg.ScattershotBaseShots + 1
				exBoosted = exBoosted + 1
			end
		end
	end

	-- 单轮单发:武器定义一次开火 2 发
	--
	-- 【必须带 active 守卫】ScattershotDoubled 是"一次性"标记,不是"状态"标记:
	-- 它只记录"这层表已经改过",不记录"当前该不该是双发"。若本块在
	-- active=false 的 pass 里先执行,标记会被置上,随后真正 active=true 的
	-- pass 会因标记而跳过 —— 结果是技能开启后完全拿不到双发。反之若本块
	-- 在 active=true 且早于 weapon_list 执行,则会把同一批武器再翻一倍(×4)。
	-- 两个后果都源于缺少 active 守卫,所以这里与 weapon_list.lua:255 对齐。
	local doubled = 0
	if active == true and type(Weapons) == "table" then
		local byName = {}
		for _, w in ipairs(Weapons) do
			if type(w) == "table" and type(w.SaveName) == "string" then
				byName[w.SaveName] = w
			end
		end
		for _, name in ipairs(SCSHOT_DOUBLE_WEAPONS) do
			local w = byName[name]
			if w and not w.ScattershotDoubled then
				w.ScattershotDoubled = true
				w.ProjectilesEachRound = (w.ProjectilesEachRound or 1) * 2
				doubled = doubled + 1
			end
		end
	end

	-- Age 多轮链:+1 轮 / ×1.1 平均分轮
	local chains = 0
	if type(Projectiles) == "table" then
		-- 十六夜 野宫：主动期 5 轮 × 5 发齐射；被动期 55 发扫射
		for _, proj in ipairs(Projectiles) do
			if proj.SaveName == "BA_Nonomi_Shell" then
				if active == true then
					proj.NonomiScattershot = true
				else
					proj.NonomiScattershotPassive = true
				end
				break
			end
		end
		for _, proj in ipairs(Projectiles) do
			if type(proj.SaveName) == "string" and scshotIsBA(proj.SaveName)
				and not scshotContainsAny(proj.SaveName, SCSHOT_SUPPORT_ROOTS)
				and not scshotContainsAny(proj.SaveName, SCSHOT_DOUBLE_ROOTS)
				and type(proj.Effects) == "table" then
				if scshotScaleAgeEffects(proj) then
					chains = chains + 1
				end
			end
		end

		-- 精准模式:active pass 中压缩散布(与官方指挥官武器补丁
		-- 的 if active 同机制;该全局在此上下文不可用时保持关闭)
		scshotPrecisionSet(active == true)
	end

--	sLog(string.format("projectile_list pass: active=%s, ex=%d, doubled=%d, chains=%d",
--		tostring(active), exBoosted, doubled, chains))
end

if RegisterApplyMod then
	RegisterApplyMod(function()
		local ok, err = pcall(scshotRefresh)
		if not ok then
			sLog("apply error: " .. tostring(err))
		end
	end)
else
	sLog("RegisterApplyMod not available in this context!")
end

-- BA_Mika
local mika = FindProjectile("BA_Mika")
if mika then
    mika.Effects.Age = ageStep2(3475, 85, 5, mikax1, 4500, 115, 7, mikax1)
    mika.Effects.Age.t6000 = mikax2
else
    Log("error NULL BA_Mika")
end

-- BA_MikaW（随机事件魔女化弹链：散射被动保持原 12 发轮射，散射主动改为 5 发×3 轮均匀 0.02 展开）
local function applyMikaWScatterAge(isActive)
    local mikaW = FindProjectile("BA_MikaW")
    if not mikaW then return end
    local mwAge = {}
    if isActive then
        local mikaWScatterSalvo = {
            Effect = path .. "/effects/Mika_fire.lua",
            Projectile = {Count = 5, Type = "BA_MikaW_s", Speed = 13000, StdDev = 0, AngleOffset = 0.02},
            Offset = 0,
            Terminate = false
        }
        for round = 0, 2 do
            mwAge["t" .. (3600 + round * 300)] = mikaWScatterSalvo
        end
        mwAge.t4201 = {Terminate = true}
    else
        local mikaWNormalSalvo = {
            Effect = path .. "/effects/Mika_fire.lua",
            Projectile = {Count = 1, Type = "BA_MikaW_s", Speed = 13000, StdDev = 0},
            Offset = 0,
            Terminate = false
        }
        for shot = 0, 11 do
            mwAge["t" .. (3600 + shot * 300)] = mikaWNormalSalvo
        end
        mwAge.t6901 = {Terminate = true}
    end
    mikaW.Effects.Age = mwAge
end

if RegisterApplyMod then
    RegisterApplyMod(function()
        applyMikaWScatterAge(active == true)
    end)
end

-- BA_Azusa3
local azusa3 = FindProjectile("BA_Azusa3")
if azusa3 then
    azusa3.Effects.Age = ageStep(100, 175, 12, AzusaL)
    azusa3.Effects.Age.t3500 = {
        Effect = nil,
        Projectile = {
            Count = 1,
            Type = "BA_Azusa_b",
            Speed = 5000,
            StdDev = 0
        },
        Offset = -100,
        Terminate = true
    }
else
    Log("error NULL BA_Azusa3")
end

-- BA_AzusaA3
local azusaA3 = FindProjectile("BA_AzusaA3")
if azusaA3 then
    azusaA3.Effects.Age = ageStep(100, 175, 12, AzusaAL)
    azusaA3.Effects.Age.t3500 = {
        Effect = nil,
        Projectile = {
            Count = 1,
            Type = "BA_AzusaA_b",
            Speed = 5000,
            StdDev = 0
        },
        Offset = -100,
        Terminate = true
    }
else
    Log("error NULL BA_AzusaA3")
end

-- BA_Hanako
local hanako = FindProjectile("BA_Hanako")
if hanako then
    hanako.Effects.Age = ageStep(1100, 1, 4, HanakoEffect)
    hanako.Effects.Age.t1505 = { Terminate = true }
else
    Log("error NULL BA_Hanako")
end

-- BA_Yuuka
local yuuka = FindProjectile("BA_Yuuka")
if yuuka then
    yuuka.Effects.Age = {
        t1200 = YuukaDetonation
    }
else
    Log("error NULL BA_Yuuka")
end


-- BA_Midori
local midori = FindProjectile("BA_Midori")
if midori then
    midori.Effects.Age = ageStep(3600, 300, 7, Midori1)
    midori.Effects.Age.t5401 = { Terminate = true }
end

-- BA_Iori
local iori = FindProjectile("BA_Iori")
if iori then
    iori.Effects.Age = ageStep(3500, 1800, 4, Iori1)
    iori.Effects.Age.t10701 = { Terminate = true }
end

-- BA_Ibuki
local ibuki = FindProjectile("BA_Ibuki")
if ibuki then
    ibuki.Effects.Age = ageStep(3600, 90, 40, Ibuki1)
    ibuki.Effects.Age.t7201 = { Terminate = true }
end

-- BA_Shiroko
local shiro = FindProjectile("BA_Shiroko")
if shiro then
    shiro.Effects.Age = {
        t800 = Shiroko1,
        t1200 = Shiroko1,
        t1800 = Shiroko1,
        t2200 = Shiroko1,
        t2800 = Shiroko1,
        t3200 = Shiroko1,
        t3800 = Shiroko1,
        t4200 = Shiroko1,
		t4600 = Shiroko1,
		t5000 = Shiroko1,
        t5500 = {
            Effect = nil,
            Projectile = {
                Count = 1,
                Type = "BA_Shiroko3",
                Speed = 1,
                StdDev = 0
            },
            Offset = 0,
            Terminate = true
        }
    }
end

-- BA_Hoshino
local hoshino = FindProjectile("BA_Hoshino")
if hoshino then
    hoshino.Effects.Age = {
        t1000 = {
            Effect = nil,
            Projectile = {
                Count = 1,
                Type = "BA_Hoshino3R",
                StdDev = 0,
                Speed = 0
            },
            Terminate = false
        },
        t3600 = Hoshino1,
        t3601 = Hoshino1,
        t4800 = Hoshino1,
        t4801 = Hoshino1,
		t7000 = Hoshino2,
		t7001 = Hoshino2,
        t7002 = {Terminate = true}
    }
end

-- BA_HoshinoA
local hoshino = FindProjectile("BA_HoshinoA")
if hoshino then
    hoshino.Effects.Age = {
            t1000 = HoshinoABigShield,
            t1200 = HoshinoASmallShield,
            t3600 = HoshinoAFire,
            t3601 = HoshinoAFire,
            t5000 = HoshinoAFire,
            t5001 = HoshinoAFire,
            t7000 = HoshinoABuckShot,
            t7001 = HoshinoABuckShot,
            t7002 = {Terminate = true}
        }
end
-- BA_Niko
local niko = FindProjectile("BA_Niko")
if niko then
    niko.Effects.Age = {
        t3600 = Niko1Detonation,
        t4300 = Niko2Detonation
    }
end

-- BA_Kurumi
local Kurumi = FindProjectile("BA_Kurumi")
if Kurumi then
    Kurumi.Effects.Age = ageStep(3600, 90, 40, Kurumi1)
    Kurumi.Effects.Age.t1000 = {
        Effect = nil,
        Projectile = {
            Count = 1,
            Type = "BA_Kurumi3R",
            StdDev = 0,
            Speed = 0
        },
        Terminate = false
    }
    Kurumi.Effects.Age.t7201 = { Terminate = true }
end

-- BA_Maki（循环递进版，按原 lua 的 40 次循环顺序，从 t3300 起每次 +80，第 40 次后 +1 Terminate）
local maki = FindProjectile("BA_Maki")
if maki then
    local makers = { Maki1, Maki5, Maki3, Maki4, Maki2,
                     Maki1, Maki2, Maki1, Maki2, Maki1,
                     Maki4, Maki5, Maki2, Maki3, Maki1,
                     Maki4, Maki2, Maki5, Maki3, Maki1,
                     Maki5, Maki2, Maki3, Maki1, Maki4,
                     Maki5, Maki2, Maki3, Maki4, Maki5,
					 Maki1, Maki5, Maki3, Maki4, Maki2,
					 Maki1, Maki5, Maki3, Maki4, Maki2,}
    local age = {}
    local t = 3300
    for i = 1, 30 do
        age["t" .. t] = makers[i]
        t = t + 80
    end
    age["t" .. t] = { Terminate = true }
    maki.Effects.Age = age
else
    Log("error NULL BA_Maki")
end

-- BA_Reisa：Reisa1 弹丸数 40 -> 45，其余不变，且不影响全局 Reisa1
local reisa = FindProjectile("BA_Reisa")
if reisa and reisa.Effects and reisa.Effects.Age then
    local newReisa = DeepCopy(Reisa1)        -- 深拷贝，隔离全局
    newReisa.Projectile.Count = 30           -- 只改弹丸数量

    for k, v in pairs(reisa.Effects.Age) do
        if v == Reisa1 then                  -- 只替换引用 Reisa1 的那些时间点
            reisa.Effects.Age[k] = newReisa
        end
    end
else
    Log("error NULL BA_Reisa")
end

--BA_momoim
-- 同名分皮肤:桃井有两个皮肤,原皮 BA_Momoi(模板 Momoi1,发射 BA_Momoi_s),
-- 女仆 BA_MomoiM(模板 BA_Momoi1M,发射 BA_Momoi1M_s)。旧写法里的 momoim2 /
-- BA_Momoi2 在 BA 包里都不存在,这里按女仆皮肤绑定到 BA_Momoi1M。
local momoim2 = BA_Momoi1M
local momoim = FindProjectile("BA_MomoiM")
-- 深拷贝必须活到下面的 ageStep:Age 表会被整张重建,只有把拷贝本身喂给
-- ageStep,「每轮 5 发」才会真正写进弹链;喂原始模板就还是 3 发。
local newmomoim
if momoim2 then
	newmomoim = DeepCopy(momoim2)
	newmomoim.Projectile.Count = 5
end
if newmomoim and momoim and momoim.Effects and momoim.Effects.Age then
	for k,v in pairs(momoim.Effects.Age) do
		if v == momoim2 then
			momoim.Effects.Age[k] = newmomoim
		end
	end
end
if momoim and newmomoim then
    momoim.Effects.Age = ageStep(3600, 350, 2, newmomoim)
    momoim.Effects.Age.t4301 = { Terminate = true }
end

-- BA_Momoi
-- 同名分皮肤:原皮桃井的模板是 Momoi1(旧写法 momoi1,BA 包里不存在)。
local momoi1 = Momoi1
local momoi = FindProjectile("BA_Momoi")
-- 同上:深拷贝要喂给 ageStep 才生效,每轮 12 发 × 10 轮。
local newmomoi
if momoi1 then
	newmomoi = DeepCopy(momoi1)
	newmomoi.Projectile.Count = 12
end
if newmomoi and momoi and momoi.Effects and momoi.Effects.Age then
	for k,v in pairs(momoi.Effects.Age) do
		if v == momoi1 then
			momoi.Effects.Age[k] = newmomoi
		end
	end
end
if momoi and newmomoi then
    momoi.Effects.Age = ageStep(3600, 150, 10, newmomoi)
    momoi.Effects.Age.t5101 = { Terminate = true }
end

--BA_midori
local midorim = FindProjectile("BA_MidoriM")
if midorim then
    midorim.Effects.Age = ageStep(3600, 300, 4, Midori1M)
    midorim.Effects.Age.t4501 = { Terminate = true }
end

-- ===== Count 批量修改（四舍五入） =====
-- 每条：{ 原对象, 所属子弹 SaveName, 倍率 }；倍率省略时默认 +10%
local CountBumpList = {
    { HanakoEffect,     "BA_Hanako" },              -- +10%  15 -> 17
    { Hoshino1,         "BA_Hoshino" },             -- +10%  20 -> 22
    { Hoshino2,         "BA_Hoshino" },             -- +10%  40 -> 44
    { HoshinoAFire,     "BA_HoshinoA", 0.7 },       -- -30%  20 -> 14
    { HoshinoABuckShot, "BA_HoshinoA", 0.7 },       -- -30%  40 -> 28
}

local countBumpCache = {}   -- 避免同一对象被重复 DeepCopy

for _, entry in ipairs(CountBumpList) do
    local obj, saveName = entry[1], entry[2]
    local mult = entry[3] or 1.1
    local p = FindProjectile(saveName)

    if p and p.Effects and p.Effects.Age then
        -- 同一对象只拷贝一次，多个引用共用同一份新表
        local newObj = countBumpCache[obj]
        if not newObj then
            newObj = DeepCopy(obj)
            newObj.Projectile.Count =
                math.floor(newObj.Projectile.Count * mult + 0.5)
            countBumpCache[obj] = newObj
        end

        -- 把该子弹 Age 里所有指向原对象的引用换成新对象
        for k, v in pairs(p.Effects.Age) do
            if v == obj then
                p.Effects.Age[k] = newObj
            end
        end
    else
        Log("error NULL " .. saveName)
    end
end

-- ===== 星野（泳装）水弹分裂数 +10%（四舍五入）=====
-- BA_HoshinoS_Shell 的 Age.t200 里内联生成水弹，不是共享对象，
-- 只能单独处理：5 -> 6
local hoshinoShell = FindProjectile("BA_HoshinoS_Shell")
if hoshinoShell and hoshinoShell.Effects and hoshinoShell.Effects.Age then
    local waterSplit = hoshinoShell.Effects.Age.t200
    if waterSplit and waterSplit.Projectile then
        waterSplit.Projectile.Count =
            math.floor(waterSplit.Projectile.Count * 1.1 + 0.5)
    end
end

-- ===== 芹香（泳装）水弹分裂数 +10%（四舍五入）=====
-- BA_SerikaS 的 Age.t1 里内联生成水弹，不是共享对象，同样单独处理
local serikaShell = FindProjectile("BA_SerikaS")
if serikaShell and serikaShell.Effects and serikaShell.Effects.Age then
    local serikaSplit = serikaShell.Effects.Age.t1
    if serikaSplit and serikaSplit.Projectile then
        serikaSplit.Projectile.Count =
            math.floor(serikaSplit.Projectile.Count * 1.1 + 0.5)
    end
end
-- ===== 爱丽丝（临战）AliceA：4 发改为 2×2（t3600/3601、t4000/4001）=====
local alicea = FindProjectile("BA_AliceA")
if alicea then
    alicea.Effects.Age = {
        t3600 = AliceAshot,
        t3601 = AliceAshot,
        t4000 = AliceAshot,
        t4001 = AliceAshot,
        t4201 = AliceACharge,
        t6500 = AliceAlaser,
        t10001 = {Terminate = true}
    }
else
    Log("error NULL BA_AliceA")
end

-- 锭前 纱织：散射主动期连射增加 2 发（1+5+1），最后一发大威力弹仍与连射最后一发间隔 1s（t5400 -> t6400）
-- 注册在 scshotRefresh 的 ApplyMod 之后，每次直接赋新表，切换主动/被动可逆；同时覆盖条约失败强化载体 BA_Saori_Elite
local function applySaoriScatterAge(isActive)
    for _, pair in ipairs({
        {carrier = "BA_Saori", heavy = SaoriHeavySalvo, burst = SaoriBurstSalvo},
        {carrier = "BA_Saori_Elite", heavy = SaoriEliteHeavySalvo, burst = SaoriEliteBurstSalvo}
    }) do
        local saori = FindProjectile(pair.carrier)
        if saori and pair.heavy and pair.burst then
            local saAge = {}
            if isActive then
                saAge.t3600 = pair.heavy
                saAge.t4600 = pair.burst
                saAge.t4800 = pair.burst
                saAge.t5000 = pair.burst
                saAge.t5200 = pair.burst
                saAge.t5400 = pair.burst
                saAge.t6400 = pair.heavy
                saAge.t6401 = {Terminate = true}
            else
                saAge.t3600 = pair.heavy
                saAge.t4600 = pair.burst
                saAge.t4800 = pair.burst
                saAge.t5000 = pair.burst
                saAge.t6000 = pair.heavy
                saAge.t6001 = {Terminate = true}
            end
            saori.Effects.Age = saAge
        end
    end
end

if RegisterApplyMod then
    RegisterApplyMod(function()
        applySaoriScatterAge(active == true)
    end)
end