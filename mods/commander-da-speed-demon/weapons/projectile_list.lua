-- BA_Mika
local mika = FindProjectile("BA_Mika")
if mika then
    mika.Effects.Age = {
        t3600 = mikax1,
        t3670 = mikax1,
        t3740 = mikax1,
        t3810 = mikax1,

        t4200 = mikax1,
        t4270 = mikax1,
        t4340 = mikax1,
        t4410 = mikax1,
        t4480 = mikax1,
        t4550 = mikax1,

        t5000 = mikax2
    }
else
    Log("error NULL BA_Mika")
end

-- BA_MikaW（随机事件魔女化弹链：无大爆炸，加快发弹间隔为 200ms 一发）
local mikaW = FindProjectile("BA_MikaW")
if mikaW then
    local mwAge = {}
    for shot = 0, 11 do
        mwAge["t" .. (3600 + shot * 200)] = MikaWSalvo
    end
    mwAge.t5801 = {Terminate = true}
    mikaW.Effects.Age = mwAge
end

-- BA_Azusa3
local azusa3 = FindProjectile("BA_Azusa3")
if azusa3 then
    azusa3.Effects.Age = {
        t100 = AzusaL,
        t210 = AzusaL,
        t320 = AzusaL,
        t430 = AzusaL,
        t540 = AzusaL,
        t650 = AzusaL,
        t760 = AzusaL,
        t870 = AzusaL,
        t980 = AzusaL,
        t1090 = AzusaL,
        t1200 = AzusaL,
        t1310 = AzusaL,
        t1550 = {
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
    }
else
    Log("error NULL BA_Azusa3")
end

-- BA_AzusaA3
local azusaA3 = FindProjectile("BA_AzusaA3")
if azusaA3 then
    azusaA3.Effects.Age = {
        t100 = AzusaAL,
        t210 = AzusaAL,
        t320 = AzusaAL,
        t430 = AzusaAL,
        t540 = AzusaAL,
        t650 = AzusaAL,
        t760 = AzusaAL,
        t870 = AzusaAL,
        t980 = AzusaAL,
        t1090 = AzusaAL,
        t1200 = AzusaAL,
        t1310 = AzusaAL,
        t1550 = {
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
    }
else
    Log("error NULL BA_AzusaA3")
end

-- BA_Hanako
local hanako = FindProjectile("BA_Hanako")
if hanako then
    hanako.Effects.Age = {
        t1000 = HanakoEffect,
        t1070 = HanakoEffect,
        t1140 = HanakoEffect,
        t1141 = {Terminate = true}
    }
else
    Log("error NULL BA_Hanako")
end

-- yuuka
local yuuka = FindProjectile("BA_Yuuka")
if yuuka then
    yuuka.Effects.Age = {t1 = YuukaDetonation}
else
    Log("error NULL BA_Yuuka")
end

-- Momoi
local momoi = FindProjectile("BA_Momoi")
if momoi then
    momoi.Effects.Age ={
            t3300 = Momoi1,
            t3375 = Momoi1,
            t3450 = Momoi1,
            t3525 = Momoi1,
            t3600 = Momoi1,
            t3675 = Momoi1,
            t3750 = Momoi1,
            t3825 = Momoi1,
            t3900 = Momoi1,
            t3975 = Momoi1,
            t4050 = Momoi1,
            t4125 = Momoi1,
            t4200 = Momoi1,
            t4275 = Momoi1,
            t4350 = Momoi1,
            t4425 = Momoi1,
            t4500 = Momoi1,
            t4550 = Momoi1,
            t4551 = {Terminate = true}
    }
end

-- Midori
local midori = FindProjectile("BA_Midori")
if midori then
    midori.Effects.Age = {
            t3300 = Midori1,
            t3475 = Midori1,
            t3650 = Midori1,
            t3825 = Midori1,
            t4000 = Midori1,
            t4001 = {Terminate = true}
    }
end

-- Iori
local iori = FindProjectile("BA_Iori")
if iori then
    iori.Effects.Age = {
            t3600 = Iori1,
            t4500 = Iori1,
            t5400 = Iori1,
            t5401 = {Terminate = true}
    }
end

-- Ibuki
local ibuki = FindProjectile("BA_Ibuki")
if ibuki then
    ibuki.Effects.Age = {
            t3000 = Ibuki1,
            t3060 = Ibuki1,
            t3120 = Ibuki1,
            t3180 = Ibuki1,
            t3240 = Ibuki1,
            t3300 = Ibuki1,
            t3360 = Ibuki1,
            t3420 = Ibuki1,
            t3480 = Ibuki1,
            t3540 = Ibuki1,
            t3600 = Ibuki1,
            t3660 = Ibuki1,
            t3720 = Ibuki1,
            t3780 = Ibuki1,
            t3840 = Ibuki1,
            t3900 = Ibuki1,
            t3960 = Ibuki1,
            t4020 = Ibuki1,
            t4080 = Ibuki1,
            t4140 = Ibuki1,
            t4200 = Ibuki1,
            t4260 = Ibuki1,
            t4320 = Ibuki1,
            t4380 = Ibuki1,
            t4440 = Ibuki1,
            t4500 = Ibuki1,
            t4560 = Ibuki1,
            t4620 = Ibuki1,
            t4680 = Ibuki1,
            t4740 = Ibuki1,
            t4800 = Ibuki1,
            t4801 = {Terminate = true}
    }
end

-- shiroko
local shiro = FindProjectile("BA_Shiroko")
if shiro then
    shiro.Effects.Age = {
        t800 = Shiroko1,
        t1000 = Shiroko1,
        t1200 = Shiroko1,
        t1400 = Shiroko1,
        t1600 = Shiroko1,
        t1800 = Shiroko1,
        t2000 = Shiroko1,
        t2200 = Shiroko1,
        t2600 = {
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

-- Hoshino
local hoshino = FindProjectile("BA_Hoshino")
if hoshino then
    hoshino.Effects.Age = {
            t1 = {
                Effect = nil,
                Projectile = {
                    Count = 1,
                    Type = "BA_Hoshino3R",
                    StdDev = 0,
                    Speed = 0
                },
                Terminate = false
            },
            t3000 = Hoshino1,
            t3300 = Hoshino1,
            t3600 = Hoshino1,
            t3900 = Hoshino1,
            t4200 = Hoshino1,
            t4500 = Hoshino2,
            t4501 = {Terminate = true}
    }
end

-- Niko
local niko = FindProjectile("BA_Niko")
if niko then
    niko.Effects.Age = {
            t3000 = Niko1Detonation,
            t3001 = Niko2Detonation
    }
end

-- Kurumi
local Kurumi = FindProjectile("BA_Kurumi")
if Kurumi then
    Kurumi.Effects.Age = {
        t1 = {
            Effect = nil,
            Projectile = {
                Count = 1,
                Type = "BA_Kurumi3R",
                StdDev = 0,
                Speed = 0
            },
            Terminate = false
        },
        t3300 = Kurumi1,
        t3340 = Kurumi1,
        t3380 = Kurumi1,
        t3420 = Kurumi1,
        t3460 = Kurumi1,
        t3500 = Kurumi1,
        t3540 = Kurumi1,
        t3580 = Kurumi1,
        t3620 = Kurumi1,
        t3660 = Kurumi1,
        t3700 = Kurumi1,
        t3740 = Kurumi1,
        t3780 = Kurumi1,
        t3820 = Kurumi1,
        t3860 = Kurumi1,
        t3900 = Kurumi1,
        t3940 = Kurumi1,
        t3980 = Kurumi1,
        t4020 = Kurumi1,
        t4060 = Kurumi1,
        t4100 = Kurumi1,
        t4140 = Kurumi1,
        t4180 = Kurumi1,
        t4220 = Kurumi1,
        t4260 = Kurumi1,
        t4261 = {Terminate = true}
    }
end

-- maki
local maki = FindProjectile("BA_Maki")
if maki then
    local makers = { Maki1, Maki2, Maki3, Maki4, Maki5 }  -- 循环顺序
    local age = {}
    local t = 3000
    for i = 1, 40 do
        age["t" .. t] = makers[((i - 1) % 5) + 1]
        t = t + 50
    end
    age["t" .. t] = { Terminate = true }   -- 第40次之后再 +1
    maki.Effects.Age = age
else
    Log("error NULL BA_Maki")
end


--BA_momoim
local momoim = FindProjectile("BA_MomoiM")
if momoim then
    momoim.Effects.Age = {
            t3300 = BA_Momoi1M,
            t3450 = BA_Momoi1M,
            t3600 = BA_Momoi1M,
            t3601 = {Terminate = true}

    }
end

--BA_midori
local midorim = FindProjectile("BA_MidoriM")
if midorim then
    midorim.Effects.Age = {
            t3300 = Midori1M,
            t3450 = Midori1M,
            t3600 = Midori1M,
            t3601 = {Terminate = true}

    }
end

--BA_HoshinoS
local hoshinos = FindProjectile("BA_HoshinoS")
if hoshinos then
    hoshinos.Effects.Age = {
        t1000 = HoshinoSShieldDetonation,
        t3300 = HoshinoSSalvo,
        t3800 = HoshinoSSalvo,
        t4300 = HoshinoSSalvo,
        t4800 = HoshinoSSalvo,
        t5300 = HoshinoSSalvo,
        t5800 = HoshinoSSalvo,
        t5801 = {Terminate = true}
    }
end

--BA_HoshinoA
local hoshinoa = FindProjectile("BA_HoshinoA")
if hoshinoa then
    hoshinoa.Effects.Age = {
        t1000 = HoshinoABigShield,
        t1200 = HoshinoASmallShield,
        t3600 = HoshinoAFire,
        t4000 = HoshinoAFire,
        t4500 = HoshinoAFire,
        t4900 = HoshinoAFire,
        t6250 = HoshinoABuckShot,
        t6500 = HoshinoABuckShot,
        t6501 = {Terminate = true}
    }
end
-- ===== 爱丽丝（临战）AliceA：射击提前到 t3300~t3600（每 100ms 一发），激光提前到 t6000 =====
local alicea = FindProjectile("BA_AliceA")
if alicea then
    alicea.Effects.Age = {
        t3300 = AliceAshot,
        t3400 = AliceAshot,
        t3500 = AliceAshot,
        t3600 = AliceAshot,
        t3601 = AliceACharge,
        t5900 = AliceAlaser,
        t5901 = {Terminate = true}
    }
end

-- 十六夜 野宫：扫射间隔 0.08s -> 0.05s（脚本读取该字段）
RegisterApplyMod(function()
    local nonomiShell = FindProjectile("BA_Nonomi_Shell")
    if nonomiShell then
        nonomiShell.NonomiSweepInterval = 0.05
    end
end)

-- 锭前 纱织：飓风主动期首发提前到 t3200，之后各段间隔 -40%（首段 1000->600ms，连射间隔 200->120ms，末段 1000->600ms）
-- 同时覆盖条约失败强化载体 BA_Saori_Elite（用强化 salvo 表）
for _, pair in ipairs({
    {carrier = "BA_Saori", heavy = SaoriHeavySalvo, burst = SaoriBurstSalvo},
    {carrier = "BA_Saori_Elite", heavy = SaoriEliteHeavySalvo, burst = SaoriEliteBurstSalvo}
}) do
    local saoriCarrier = FindProjectile(pair.carrier)
    if saoriCarrier and pair.heavy and pair.burst then
        saoriCarrier.Effects.Age = {
            t3200 = pair.heavy,
            t3800 = pair.burst,
            t3920 = pair.burst,
            t4040 = pair.burst,
            t4640 = pair.heavy,
            t4641 = {Terminate = true}
        }
    end
end