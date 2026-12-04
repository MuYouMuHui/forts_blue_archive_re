cgp = {
    id = "stock",
    name = {Chinese = "碧蓝档案RE", English = "Blue Archive Re"},
    tutorials = {
        {
            id = "strat",
            name = {
                Chinese = "碧蓝档案RE介绍",
                English = "Blue Archive Re Introduction"
            },
            items = {
                {
                    kind = "image",
                    path = {
                        Chinese = path .. "/preview.jpg",
                        English = path .. "/preview.jpg"
                    },
                    x = 0,
                    y = 0,
                    w = 370,
                    h = 200
                }, {
                    kind = "text",
                    text = {
                        Chinese = "欢迎游玩碧蓝档案Re，本介绍将指导你如何一步一步游玩本模组！",
                        English = "Welcome to Blue Archive Re! This introduction will guide you step by step on how to play this mod!"
                    },
                    x = 0,
                    y = 210,
                    w = 560,
                    h = 80
                }, {
                    kind = "text",
                    text = {
                        Chinese = "本模组以碧蓝档案为原型进行二创，其中包含多种角色音频",
                        English = "This mod is a fan-made derivative based on Blue Archive and features audio from various characters."
                    },
                    x = 0,
                    y = 230,
                    w = 560,
                    h = 80
                }, {
                    kind = "text",
                    text = {
                        Chinese = "本模组从碧蓝档案v0.6.0（开发版）版本分裂出去 作为一个全新的模组分支",
                        English = "This mod was forked from Blue Archive v0.6.0 (development version) as a brand-new mod branch."
                    },
                    x = 0,
                    y = 250,
                    w = 560,
                    h = 80
                }, {
                    kind = "text",
                    text = {
                        Chinese = "本模组由多人协助开发 errorsa 蛋花不是啖花 锦瑟琴落...",
                        English = "This mod is developed with assistance from multiple people: errorsa, Danhua Bu Shi Danhua, Jinshe Qinluo..."
                    },
                    x = 0,
                    y = 280,
                    w = 560,
                    h = 80
                }, {
                    kind = "text",
                    text = {
                        Chinese = "目前主要开发者: 溪沐 JuniOr_hh 柠檬_Lemon（DIE）",
                        English = "Current main developers: Ximu,JuniOr_hh, Lemon(DIE)"
                    },
                    x = 0,
                    y = 300,
                    w = 560,
                    h = 80
                },
            }
        }, {
            id = "costBar",
            name = {Chinese = "Cost蓝条？", English = "The blue Cost bar?"},
            items = {
                {
                    kind = "image",
                    path = {
                        English = path .. "/ui/MG/A1/E1.png"
                    },
                    x = 0,
                    y = 0,
                    w = 500,
                    h = 80
                }, {
                    kind = "text",
                    text = {
                        Chinese = "Cost蓝条作为本模组机制 用途是在武器发射时需要消耗对应的数量的蓝条才允许开火",
                        English = "As a mod mechanic, the blue Cost bar must be spent to fire a weapon."
                    },
                    x = 0,
                    y = 100,
                    w = 560,
                    h = 80
                }
            }
        }, {
            id = "Shittim_Chest",
            name = {
                Chinese = "什亭之匣",
                English = "Shittim Chest"
            },
            items = {
                {
                    kind = "image",
                    path = {
                        English = path .. "/ui/MG/A1/E2.png"
                    },
                    x = 0,
                    y = 0,
                    w = 420,
                    h = 230
                }, {
                    kind = "text",
                    text = {
                        Chinese = "什亭之匣作为本模组全部科技的前置",
                        English = "The Shittim Chest is the prerequisite for all technologies in this mod."
                    },
                    x = 0,
                    y = 235,
                    w = 560,
                    h = 80
                }, {
                    kind = "text",
                    text = {
                        Chinese = "他会提供你最基础的资源和Cost容量和产量",
                        English = "It will provide you with the most basic resources, as well as Cost capacity and production."
                    },
                    x = 0,
                    y = 255,
                    w = 560,
                    h = 80
                }, {
                    kind = "text",
                    text = {
                        Chinese = "如果他被摧毁 你所持有的Cost容量和产量都会变成0",
                        English = "If it is destroyed, both your Cost capacity and production will become 0."
                    },
                    x = 0,
                    y = 275,
                    w = 560,
                    h = 80,
                    Colour = {230, 230, 0}
                }

            }
        }, {
            id = "Type_advantage",
            name = {Chinese = "属性克制", English = "Type advantage"},
            items = {
                {
                    kind = "image",
                    path = {
                        English = path .. "/ui/MG/A1/E3.png"
                    },
                    x = 0,
                    y = 0,
                    w = 500,
                    h = 250
                }, {
                    kind = "text",
                    text = {
                        Chinese = "不同武器和材料的属性是互相克制的 混合搭配不同的武器才能发挥最大伤害",
                        English = "Weapon/material attributes counter each other; mix different weapons for max damage."
                    },
                    x = 0,
                    y = 260,
                    w = 560,
                    h = 80
                }, {
                    kind = "text",
                    text = {
                        Chinese = "不同的属性在材料或武器简介内会用高亮颜色标记",
                        English = "Different attributes are highlighted with colors in the descriptions of materials or weapons."
                    },
                    x = 0,
                    y = 280,
                    w = 560,
                    h = 80
                }, {
                    kind = "text",
                    text = {
                        Chinese = "在部分情况下 属性克制最高达到200%的伤害加成",
                        English = "In some cases, attribute advantage can grant up to a 200% damage bonus."
                    },
                    x = 0,
                    y = 300,
                    w = 560,
                    h = 80
                }

            }
        },{
            id = "Shield_Weapon",
            name = {Chinese = "护盾武器", English = "Shield Weapon"},
            items = {
                {
                    kind = "image",
                    path = {
                        English = path .. "/ui/MG/A1/E4.png"
                    },
                    x = 0,
                    y = 0,
                    w = 240,
                    h = 200
                }, {
                    kind = "text",
                    text = {
                        Chinese = "部分武器是可以展开一个护盾进行范围防御的 在关键时刻会派上大用场",
                        English = "Some weapons can deploy a shield for area defense, which can come in very handy at critical moments."
                    },
                    x = 0,
                    y = 220,
                    w = 560,
                    h = 80
                }, 
                
                {
                    kind = "image",
                    path = {
                        English = path .. "/ui/MG/A1/E5.png"
                    },
                    x = 0,
                    y = 250,
                    w = 80,
                    h = 100
                }, 
                {
                    kind = "text",
                    text = {
                        Chinese = "比如优香(只需要花费4Cost即可展开一个护盾)",
                        English = "For example, Yuuka (only costs 4 Cost to deploy a shield)."
                    },
                    x = 85,
                    y = 255,
                    w = 560,
                    h = 80
                }, {
                    kind = "text",
                    text = {
                        Chinese = "不同武器会携带不同的护盾和射击方式",
                        English = "Different weapons come with different shields and firing modes."
                    },
                    x = 85,
                    y = 275,
                    w = 560,
                    h = 80
                }
            }
        },{
            id = "Damage_buff",
            name = {Chinese = "伤害强化BUFF", English = "Damage Buff"},
            items = {
                {
                    kind = "image",
                    path = {
                        English = path .. "/ui/MG/A1/E6.png"
                    },
                    x = 0,
                    y = 0,
                    w = 350,
                    h = 200
                }, {
                    kind = "text",
                    text = {
                        Chinese = "本模组引入了一个全新的武器强化机制-伤害强化BUFF",
                        English = "This mod introduces a brand-new weapon enhancement mechanic — the Damage Enhancement Buff."
                    },
                    x = 0,
                    y = 210,
                    w = 560,
                    h = 80
                }, {
                    kind = "text",
                    text = {
                        Chinese = "本模组允许您使用多个武器花费Cost启用范围伤害强化 不同强化允许叠加使用",
                        English = "This mod allows you to use multiple weapons and spend Cost to activate area damage enhancements."
                    },
                    x = 0,
                    y = 230,
                    w = 560,
                    h = 80
                }, {
                    kind = "text",
                    text = {
                        Chinese = "启用伤害强化BUFF时 该武器会出现不同的光圈 每秒同步出现",
                        English = "When the Damage Enhancement Buff is enabled, the weapon will display different halos."
                    },
                    x = 0,
                    y = 250,
                    w = 560,
                    h = 80
                }, 
                {
                    kind = "image",
                    path = {
                        English = path .. "/ui/MG/A1/E7A1.png"
                    },
                    x = 0,
                    y = 270,
                    w = 80,
                    h = 100
                }, 
                {
                    kind = "text",
                    text = {
                        Chinese = "默认解锁",
                        English = "Unlocked by default."
                    },
                    x = 0,
                    y = 375,
                    w = 560,
                    h = 80
                }, 
                {
                    kind = "text",
                    text = {
                        Chinese = "橘 光",
                        English = "Hikari"
                    },
                    x = 0,
                    y = 390,
                    w = 560,
                    h = 80
                }, 
                {
                    kind = "text",
                    text = {
                        Chinese = "强化弹伤害 60%，额外赋予EMP",
                        English = "Child projectile deals 60% damage, plus EMP"
                    },
                    x = 0,
                    y = 405,
                    w = 560,
                    h = 80
                }, 
                {
                    kind = "image",
                    path = {
                        English = path .. "/ui/MG/A1/E7A2.png"
                    },
                    x = 200,
                    y = 270,
                    w = 80,
                    h = 100
                }, 
                {
                    kind = "text",
                    text = {
                        Chinese = "10分钟解锁",
                        English = "Unlocks in 10 minutes."
                    },
                    x = 200,
                    y = 375,
                    w = 560,
                    h = 80
                }, 
                {
                    kind = "text",
                    text = {
                        Chinese = "白洲 梓(泳装)",
                        English = "Azusa"
                    },
                    x = 200,
                    y = 390,
                    w = 560,
                    h = 80
                }, 
                {
                    kind = "text",
                    text = {
                        Chinese = "强化弹伤害 125%，赋予混乱",
                        English = "Child projectile deals 125% damage, plus Chaos"
                    },
                    x = 200,
                    y = 405,
                    w = 560,
                    h = 80
                }, 
                {
                    kind = "image",
                    path = {
                        English = path .. "/ui/MG/A1/E7A3.png"
                    },
                    x = 400,
                    y = 270,
                    w = 80,
                    h = 100
                }, 
                {
                    kind = "text",
                    text = {
                        Chinese = "20分钟解锁",
                        English = "Unlocks in 20 minutes."
                    },
                    x = 400,
                    y = 375,
                    w = 560,
                    h = 80
                }, 
                {
                    kind = "text",
                    text = {
                        Chinese = "凯伊",
                        English = "Kei"
                    },
                    x = 400,
                    y = 390,
                    w = 560,
                    h = 80
                }, 
                {
                    kind = "text",
                    text = {
                        Chinese = "强化弹伤害 125%，溅射 150%、范围 120%",
                        English = "Child projectile deals 125% damage (splash 150%, radius 120%)"
                    },
                    x = 400,
                    y = 405,
                    w = 560,
                    h = 80
                }, 
            }
        },{
            id = "Model_Weapon",
            name = {Chinese = "模式武器", English = "Mode Weapon"},
            items = {
                {
                    kind = "image",
                    path = {
                        English = path .. "/ui/MG/A1/E8A1.png"
                    },
                    x = 0,
                    y = 0,
                    w = 200,
                    h = 300
                }, {
                    kind = "text",
                    text = {
                        Chinese = "模式武器",
                        English = "Mode weapons: "
                    },
                    x = 220,
                    y = 10,
                    w = 560,
                    h = 80
                }, {
                    kind = "text",
                    text = {
                        Chinese = "花费Cost后武器可以按照右上角提示进行次数射击",
                        English = "Spend Cost to fire the shots shown in the upper-right."
                    },
                    x = 220,
                    y = 30,
                    w = 560,
                    h = 80
                }, 
                {
                    kind = "image",
                    path = {
                        English = path .. "/ui/MG/A1/E8A2.png"
                    },
                    x = 250,
                    y = 100,
                    w = 400,
                    h = 170
                }, 
            }
        },{
            id = "Stunned_State",
            name = {Chinese = "眩晕状态", English = "Stunned State"},
            items = {
                {
                    kind = "image",
                    path = {
                        English = path .. "/ui/MG/A1/E9.png"
                    },
                    x = 0,
                    y = 0,
                    w = 300,
                    h = 200
                }, {
                    kind = "text",
                    text = {
                        Chinese = "眩晕状态会导致武器不允许开火",
                        English = "The Stunned state prevents the weapon from firing."
                    },
                    x = 0,
                    y = 210,
                    w = 560,
                    h = 80
                }
            }
        },
        {
            id = "Chaos_State",
            name = {Chinese = "混乱状态", English = "Chaos State"},
            items = {
                {
                    kind = "image",
                    path = {
                        English = path .. "/ui/MG/A1/E10.png"
                    },
                    x = 0,
                    y = 0,
                    w = 300,
                    h = 200
                }, {
                    kind = "text",
                    text = {
                        Chinese = "混乱状态会导致武器射弹以非常不稳定的姿态飞行",
                        English = "The Chaos state causes weapon projectiles to fly in a very unstable manner."
                    },
                    x = 0,
                    y = 210,
                    w = 560,
                    h = 80
                }
            }
        },
        
        

    }
}
