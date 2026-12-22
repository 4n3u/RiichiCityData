-- 序章

return {
    title = "story_800501_title",
    desc = "story_800501_desc",
    chapter_id = "800501",
    lan_set = {
        ["en"] = true,
        ["ko"] = true,
        ["cn"] = true,
        ["chs"] = true,
    },
    Controller = "DRCtrl",
    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        [10031] = {
            role_id = 10031,
            model = 0,
            name = "story_role_name_800502",
            sex = 1
        },
        [10032] = {
            role_id = 10032,
            model = 0,
            name = "story_role_name_800504",
            sex = 1
        },
        [10033] = {
            role_id = 10033,
            model = 0,
            name = "story_role_name_800503",
            sex = 1
        },
        [20006] = {
            role_id = 20006,
            model = 0,
            name = "story_role_name_800501",
            sex = 2
        },
        [10021] = {
            role_id = 10021,
            model = 0,
            name = "story_role_name_800506",
            sex = 1
        },
        [30000] = {
            role_id = 0,
            model = 0,
            name = "story_role_name_800508",
            custom = "npc_30000",
            sex = 2,
        },
        [10016] = {
            role_id = 10016,
            model = 0,
            name = "story_role_name_800505", -- 店员
            sex = 1
        },
        -- 以下为黑白熊拆分
        [40100] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊stand_15_01
            sex = 2,
            custom = "npc_40100",
        },
        [40101] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊stand_15_03
            sex = 2,
            custom = "npc_40101",
        },
        [40102] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊stand_15_04
            sex = 2,
            custom = "npc_40102",
        },
        [40103] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊stand_15_07
            sex = 2,
            custom = "npc_40103",
        },
        [40104] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊stand_15_10
            sex = 2,
            custom = "npc_40104",
        },
        [40105] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊stand_15_12
            sex = 2,
            custom = "npc_40105",
        },
        [40106] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊stand_15_05
            sex = 2,
            custom = "npc_40106",
        },
        [40107] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊stand_15_08
            sex = 2,
            custom = "npc_40107",
        },
        -- 成绩纸
        [40236] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊stand_15_08
            sex = 2,
            custom = "npc_40236",
        },
        -- 秘籍
        [40238] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊stand_15_08
            sex = 2,
            custom = "npc_40238",
        },
        -- 以下为旁白头像
        [40399] = {
            model = 0,
            sex = 2,
            custom = "npc_40399",
        },
        -- 替换用,主要是用于抵消掉黑白熊表情切换时的阴影效果
        -- 请勿删除,会使用到
        [140101] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊stand_15_03
            sex = 2,
            custom = "npc_40101",
        },
        [140102] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊stand_15_03
            sex = 2,
            custom = "npc_40102",
        },
        [140103] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊stand_15_03
            sex = 2,
            custom = "npc_40103",
        },
        [140104] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊stand_15_03
            sex = 2,
            custom = "npc_40104",
        },
    },
    -- 角色ID暂用：
    -- 10031：雾切
    -- 10032：瑟蕾丝
    -- 10033：江之岛
    -- 20006：苗木
    -- 10021：小仓奏
    -- 30000：DoraDora
    -- 10016：店员
    -- 40100：黑白熊
    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    scene = "dr_prologue_bg01",
                    transition = "blur",
                    time = 1.5
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "DRSayDialog"
                },
                {
                    delay = 1.8
                },
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_doubt",
                    time = 2,
                    auto = true
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 进场结束,对话开始展开
        {
            role = 30000, -- doradora解说，不露脸
            say = "story_800501_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
            }
        },
        {
            role = 30000,
            say = "story_800501_002"
        },
        {
            role = 30000,
            say = "story_800501_003"
        },
        {
            role = 30000,
            say = "story_800501_004"
        },
        {
            role = 30000,
            say = "story_800501_005"
        },
        {
            role = 30000,
            say = "story_800501_006"
        },
        {
            role = 30000,
            say = "story_800501_007"
        },
        {
            role = 30000,
            say = "story_800501_008",
            gray = "none",
            commends = {
                {
                    fadeIn = 0.5,
                    role = 40238,
                    fadePos = "center",
                },
            }
        },
        {
            role = 30000,
            say = "story_800501_009",
            gray = "none",
        },
        {
            role = 30000,
            say = "story_800501_010",
            gray = "none",
        },
        {
            role = 30000,
            say = "story_800501_011",
            gray = "none",
        },
        {
            role = 30000,
            say = "story_800501_012",
            commends = {
                {
                    fadeOut = 0.5,
                    role = 40238,
                },
            }
        },
        {
            role = 30000,
            say = "story_800501_013"
        },
        {
            role = 30000,
            say = "story_800501_014"
        },
        {
            role = 40399,
            say = "story_800501_015"
        },
        {
            role = 40399,
            say = "story_800501_016",

        },
        {
            role = 40399,
            say = "story_800501_017"
        },
        -- 切换场景：黑屏 & 暂时消除UI
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 1.8
                },
                {
                    uiDisplay = false,
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 40399,
            say = "story_800501_018"
        },
        {
            role = 40399,
            say = "story_800501_019"
        },
        {
            role = 40399,
            say = "story_800501_020"
        },
        -- 角色入场：苗木诚
        {
            commends = {
                {
                    uiDisplay = true
                },
                {
                    sayDisplay = true
                },
                {
                    fadeIn = 0.7,
                    role = 20006,
                    state = "normal",
                    fadePos = "center",
                },
                {
                    delay = 1
                },
            }
        },
        {
            role = 20006,
            say = "story_800501_021"
        },
        {
            role = 20006,
            say = "story_800501_022"
        },
        {
            role = 20006,
            say = "story_800501_023"
        },
        {
            role = 20006,
            say = "story_800501_024"
        },
        {
            role = 20006,
            say = "story_800501_025"
        },
        {
            role = 20006,
            say = "story_800501_026"
        },
        {
            role = 20006,
            say = "story_800501_027"
        },
        {
            role = 20006,
            say = "story_800501_028"
        },
        {
            role = 20006,
            say = "story_800501_029"
        },
        -- 苗木诚立绘不再显示
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 20006
                },
            },
        },
        {
            role = 20006,
            say = "story_800501_030",
        },
        -- 切换场景：天和市
        {
            commends = {
                {
                    scene = "dr_prologue_bg02",
                    transition = "black",
                    time = 2,
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 20006,
            say = "story_800501_031",
        },
        {
            role = 20006,
            say = "story_800501_032"
        },
        -- 切换场景：东方雀庄
        {
            commends = {
                {
                    scene = "dr_prologue_bg03",
                    transition = "blur",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 1.8
                },
            }
        },
        -- 角色入场：店员
        {
            role = 20006,
            say = "story_800501_033",
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10016,
                    fadePos = "center",
                },
            }
        },
        {
            role = 20006,
            say = "story_800501_034"
        },
        {
            role = 20006,
            say = "story_800501_035"
        },
        {
            role = 10016,
            say = "story_800501_036"
        },
        {
            role = 10016,
            say = "story_800501_037"
        },
        {
            role = 10016,
            say = "story_800501_038"
        },
        {
            role = 10016,
            say = "story_800501_039"
        },
        -- 角色出场：店员
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 10016
                },
                {
                    delay = 0.7
                }
            },
        },
        {
            role = 20006,
            say = "story_800501_040"
        },
        {
            role = 20006,
            say = "story_800501_041"
        },
        {
            role = 20006,
            say = "story_800501_042"
        },
        {
            role = 20006,
            say = "story_800501_043"
        },
        -- 切换场景：赛场
        {
            commends = {
                {
                    scene = "dr_prologue_bg01",
                    transition = "black",
                    time = 1.5,
                    roleOut = false
                },
                {
                    delay = 2
                },

            }
        },
        {
            role = 20006,
            say = "story_800501_044"
        },
        {
            role = 20006,
            say = "story_800501_045"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 40236,
                    fadePos = "center",
                },
                {
                    delay = 0.7,
                }
            },
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800501_046"
        },
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 40236,
                },
                {
                    delay = 0.5,
                }
            },
        },
        {
            role = 20006,
            say = "story_800501_047"
        },
        {
            role = 20006,
            say = "story_800501_048"
        },
        {
            role = 20006,
            say = "story_800501_049"
        },
        {
            role = 20006,
            say = "story_800501_050"
        },
        {
            role = 20006,
            say = "story_800501_051"
        },
        {
            role = 20006,
            say = "story_800501_052"
        },
        {
            role = 20006,
            say = "story_800501_053",
            commends = {
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 0.4 },
                    time = 1,
                    layer = "forward"
                },
                {
                    delay = 1
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 20006,
            say = "story_800501_054",
            commends = {
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 0.7 },
                    time = 1,
                    layer = "forward"
                },
                {
                    delay = 1
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 20006,
            say = "story_800501_055",
            commends = {
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 1,
                    roleOut = false
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    delay = 3
                },
            }
        },
        {
            role = 20006,
            say = "story_800501_056",
        },
        -- 故意延时
        {
            commends = {
                {
                    delay = 2
                }
            }
        },
        -- 耳鸣音效
        {
            role = 20006,
            say = "story_800501_057",
        },
        {
            role = 20006,
            say = "story_800501_058"
        },
        {
            role = 20006,
            say = "story_800501_059"
        },
        -- 切换场景：未打光的房间
        {
            commends = {
                {
                    scene = "dr_prologue_bg04",
                    transition = "black",
                    time = 2,
                },
                {
                    delay = 1.8
                },
                {
                    bgm = "bgm_question",
                    time = 3
                }
            }
        },
        {
            role = 20006,
            say = "story_800501_060"
        },
        {
            role = 20006,
            say = "story_800501_061",
            commends = {
                {
                    roleVoice = "8001",
                    role = 20006
                },
            }
        },
        -- 角色入场：雾切
        {
            commends = {
                {
                    fadeIn = 0.7,
                    role = 10031,
                    fadePos = "center",
                },
                {
                    delay = 1.2
                },
            }
        },
        {
            sayRoleName = "story_role_name_0",
            role = 10031,
            state = "however",
            say = "story_800501_062",
            commends = {
                {
                    roleVoice = "8003",
                    role = 10031
                },
            }
        },
        {
            role = 20006,
            say = "story_800501_063"
        },
        {
            role = 20006,
            say = "story_800501_064"
        },
        {
            role = 20006,
            say = "story_800501_065"
        },
        {
            role = 20006,
            say = "story_800501_066"
        },
        {
            role = 10031,
            sayRoleName = "story_role_name_800502",
            state = "normal",
            say = "story_800501_067"
        },
        {
            role = 20006,
            say = "story_800501_068"
        },
        {
            role = 20006,
            say = "story_800501_069"
        },
        {
            role = 20006,
            say = "story_800501_070"
        },
        {
            role = 10031,
            state = "however",
            say = "story_800501_071"
        },
        {
            role = 20006,
            say = "story_800501_072"
        },
        {
            role = 10031,
            say = "story_800501_073"
        },
        {
            role = 20006,
            say = "story_800501_074"
        },
        {
            role = 20006,
            say = "story_800501_075"
        },
        {
            role = 20006,
            say = "story_800501_076"
        },
        -- 角色退场：雾切
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 10031
                },
            },
        },
        -- 切换场景：打光的房间
        {
            commends = {
                {
                    scene = "dr_prologue_bg05",
                    transition = "blur",
                    time = 1.5,
                    roleOut = false
                },
                {
                    delay = 1.8
                },

            }
        },
        {
            role = 20006,
            say = "story_800501_077"
        },
        {
            role = 20006,
            say = "story_800501_078"
        },
        -- 角色入场：雾切
        {
            commends = {
                {
                    fadeIn = 0.7,
                    role = 10031,
                    fadePos = "left_2",
                },
                {
                    delay = 1.2
                },
            }
        },
        {
            role = 20006,
            say = "story_800501_079"
        },
        -- 角色退场：雾切
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 10031
                },
                {
                    delay = 0.7
                }
            },
        },
        -- 角色入场：瑟蕾丝
        {
            commends = {
                {
                    fadeIn = 0.7,
                    role = 10032,
                    fadePos = "center",
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 20006,
            say = "story_800501_080"
        },
        {
            role = 20006,
            say = "story_800501_081"
        },
        {
            role = 10032,
            say = "story_800501_082",
            commends = {
                {
                    roleVoice = "8007",
                    role = 10032
                },
            }
        },
        {
            role = 10032,
            state = "smile",
            say = "story_800501_083"
        },
        {
            role = 20006,
            say = "story_800501_084"
        },
        {
            role = 10032,
            say = "story_800501_085"
        },
        {
            role = 20006,
            say = "story_800501_086"
        },
        {
            role = 20006,
            say = "story_800501_087"
        },
        -- 角色退场：瑟蕾丝
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10032
                },
                {
                    delay = 0.5
                }
            },
        },
        -- 角色入场：小仓奏
        {
            commends = {
                {
                    fadeIn = 0.7,
                    role = 10021,
                    state = "JINGHUANG",
                    fadePos = "center",
                },
                {
                    delay = 1.2
                },
            }
        },
        {
            role = 20006,
            say = "story_800501_088"
        },
        {
            role = 20006,
            say = "story_800501_089"
        },
        {
            role = 20006,
            say = "story_800501_090"
        },
        {
            role = 10021,
            sayRoleName = "story_role_name_0",
            say = "story_800501_091",
            commends = {
                {
                    roleVoice = "ganga",
                    role = 10021
                },
            }
        },
        -- 没错。我们都是这场比赛的参加者……如果没有猜错的话，你应该也是吧。
        {
            commends = {
                {
                    move = "right_2",
                    role = 10021,
                    time = 0.7
                },
                {
                    fadeIn = 0,
                    role = 10032,
                    fadePos = "left_4"
                },
                {
                    move = "center",
                    time = 0.7,
                    role = 10032
                },
                {
                    delay = 0.1
                },
                {
                    fadeIn = 0,
                    role = 10031,
                    fadePos = "left_4"
                },
                {
                    move = "left_2",
                    role = 10031,
                    time = 0.6
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10032,
            say = "story_800501_092"
        },
        {
            role = 10021,
            sayRoleName = "story_role_name_0",
            state = "normal",
            say = "story_800501_093",
            commends = {
                {
                    roleVoice = "ei",
                    role = 10021
                },
            }
        },
        {
            role = 10021,
            sayRoleName = "story_role_name_800506",
            say = "story_800501_094"
        },
        {
            role = 20006,
            say = "story_800501_095"
        },
        {
            role = 20006,
            say = "story_800501_096"
        },
        -- 切换场景：打光并显示屏幕的房间
        {
            commends = {
                {
                    scene = "dr_prologue_bg06",
                    transition = "blur",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 1.8
                },
                {
                    fadeIn = 0,
                    role = 10032,
                    state = "normal",
                },
                {
                    role = 20006,
                    say = "story_800501_097"
                },
            }
        },
        -- 角色退场：全员
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10032
                },
                {
                    fadeOut = 0.3,
                    role = 10031
                },
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    delay = 0.5
                }
            },
        },
        {
            role = 20006,
            say = "story_800501_098"
        },
        {
            role = 20006,
            say = "story_800501_099"
        },
        -- 角色入场：黑白熊
        {
            commends = {
                {
                    fadeIn = 0.7,
                    role = 40100,
                    fadePos = "center",
                },
                {
                    delay = 1.2
                },
            }
        },
        {
            role = 40100,
            sayRoleName = "story_role_name_0",
            say = "story_800501_100"
        },
        {
            role = 10031,
            say = "story_800501_101",
            commends = {
                {
                    roleVoice = "8005",
                    role = 10031
                },
            }
        },
        --切换表情：黑白熊
        -- 因表情拆分需要，会重复入场和出场动作
        -- 表情切换
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 40100
                },
                {
                    fadeIn = 0,
                    role = 40104,
                    fadePos = "center",
                },
                {
                    role = 40104,
                    sayRoleName = "story_role_name_0",
                    say = "story_800501_102"
                },
            },
        },
        -- 表情切换
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 40104
                },
                {
                    fadeIn = 0,
                    role = 40100,
                    fadePos = "center",
                },
                {
                    delay = 0.1
                }
            },
        },
        {
            role = 40100,
            sayRoleName = "story_role_name_800507",
            say = "story_800501_103",
        },
        {
            role = 20006,
            say = "story_800501_104"
        },
        {
            role = 20006,
            say = "story_800501_105"
        },
        {
            role = 20006,
            say = "story_800501_106"
        },
        {
            role = 10032,
            state = "however",
            say = "story_800501_107",
            commends = {
                {
                    roleVoice = "8001",
                    role = 10032
                },
            }
        },
        -- 表情切换
        {
            role = 40103,
            sayRoleName = "story_role_name_800507",
            say = "story_800501_108",
            commends = {
                {
                    fadeOut = 0,
                    role = 40100,
                },
                {
                    fadeIn = 0,
                    role = 40103,
                    fadePos = "center",
                },
            },
        },
        {
            role = 20006,
            say = "story_800501_109"
        },
        {
            role = 10021,
            state = "JINGHUANG",
            say = "story_800501_110",
            commends = {
                {
                    roleVoice = "kending",
                    role = 10021
                },
            }
        },
        -- 表情切换
        {
            role = 40101,
            sayRoleName = "story_role_name_800507",
            say = "story_800501_111",
            commends = {
                {
                    fadeOut = 0,
                    role = 40103,
                },
                {
                    fadeIn = 0,
                    role = 40101,
                    fadePos = "center",
                },
            },
        },
        {
            role = 20006,
            say = "story_800501_112"
        },
        {
            role = 20006,
            say = "story_800501_113",
            commends = {
                {
                    roleVoice = "8002",
                    role = 20006
                },
            }
        },
        {
            role = 40101,
            say = "story_800501_114"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40101,
                },
                {
                    delay = 0.5
                }
            },
        },
        {
            role = 20006,
            say = "story_800501_115"
        },
        {
            role = 20006,
            say = "story_800501_116"
        },
        {
            role = 20006,
            say = "story_800501_117"
        },
        {
            role = 20006,
            say = "story_800501_118"
        },
        -- 角色入场：雾切、瑟蕾丝、小仓同屏
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10031,
                    fadePos = "left_2",
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10032,
                    fadePos = "center",
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "right_2",
                    state = "angry",
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10032,
            say = "story_800501_119",
        },
        {
            role = 10031,
            say = "story_800501_120",
            commends = {
                {
                    roleVoice = "8004",
                    role = 10031
                },
            }
        },
        -- 角色退场：3人
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10031
                },
                {
                    fadeOut = 0.3,
                    role = 10032
                },
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    delay = 0.5
                }
            },
        },
        -- 角色入场：黑白熊
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 40101,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                },
            }
        },
        -- 表情切换
        {
            role = 40102,
            say = "story_800501_121",
            commends = {
                {
                    fadeOut = 0,
                    role = 40101,
                },
                {
                    fadeIn = 0,
                    role = 40102,
                    fadePos = "center",
                },
            },
        },
        -- 表情切换
        -- 其实你们赌上命运的这场新人王战，已经在刚刚结束了！
        {
            role = 140103,
            say = "story_800501_122",
            commends = {
                {
                    fadeOut = 0,
                    role = 40102,
                },
                {
                    fadeIn = 0,
                    role = 140103,
                    fadePos = "center",
                },
            }
        },
        {
            role = 140103,
            say = "story_800501_123"
        },
        {
            role = 20006,
            say = "story_800501_124"
        },
        -- 角色退场：黑白熊
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 140103
                },
                {
                    delay = 0.5
                }
            },
        },
        -- 切换场景：大会场（回忆效果）
        {
            commends = {
                {
                    scene = "dr_prologue_bg01",
                    transition = "black",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 1.2
                },
                {
                    filter = "white",
                    layer = "forward",
                    time = 0,
                    color = { 240, 135, 25, 0.2 }
                },
            }
        },
        {
            role = 20006,
            say = "story_800501_125"
        },
        {
            role = 20006,
            say = "story_800501_126"
        },
        {
            role = 20006,
            say = "story_800501_127"
        },
        {
            role = 20006,
            say = "story_800501_128"
        },
        {
            role = 20006,
            say = "story_800501_129"
        },
        -- 切换场景：打光并显示屏幕的房间
        {
            commends = {
                {
                    scene = "dr_prologue_bg06",
                    transition = "black",
                    time = 2,
                    roleOut = false
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2
                },

            }
        },
        -- 角色入场：雾切、瑟蕾丝、小仓同屏
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10031,
                    fadePos = "left_2",
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10032,
                    fadePos = "center",
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "right_2",
                    state = "angry",
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 20006,
            say = "story_800501_130"
        },
        {
            role = 10021,
            state = "angry",
            say = "story_800501_131"
        },
        -- 角色退场：雾切
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10031
                },
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    fadeOut = 0.3,
                    role = 10032
                },
                {
                    delay = 0.5
                }
            },
        },
        -- 角色入场：黑白熊
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 40107,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 40107,
            say = "story_800501_132"
        },
        -- 表情切换
        {
            role = 40102,
            say = "story_800501_133",
            commends = {
                {
                    fadeOut = 0,
                    role = 40107,
                },
                {
                    fadeIn = 0,
                    role = 40102,
                    fadePos = "center",
                },
            },
        },
        {
            role = 10032,
            say = "story_800501_134",
            commends = {
                {
                    roleVoice = "8002",
                    role = 10032
                },
            }
        },
        -- 表情切换
        -- 唔噗噗，但是我不想让盛宴这样无聊地落幕啊。
        {
            role = 140101,
            say = "story_800501_135",
            commends = {
                {
                    fadeOut = 0,
                    role = 40102,
                },
                {
                    fadeIn = 0,
                    role = 140101,
                    fadePos = "center",
                },
            },
        },
        {
            role = 140101,
            say = "story_800501_136"
        },
        -- 表情切换
        -- 接下来，你们需要推理出刚刚的决胜战的真相。
        {
            role = 140104,
            sayRoleName = "story_role_name_800507",
            say = "story_800501_137",
            commends = {
                {
                    fadeOut = 0,
                    role = 140101,
                },
                {
                    fadeIn = 0,
                    role = 140104,
                    fadePos = "center",
                },
            },
        },
        {
            role = 140104,
            say = "story_800501_138"
        },
        {
            role = 140104,
            say = "story_800501_139"
        },
        {
            role = 140104,
            say = "story_800501_140"
        },
        {
            role = 20006,
            say = "story_800501_141",
            commends = {
                {
                    roleVoice = "8002",
                    role = 20006
                },
            }
        },
        -- 表情切换
        {
            role = 40105,
            say = "story_800501_142",
            commends = {
                {
                    fadeOut = 0,
                    role = 140104,
                },
                {
                    fadeIn = 0,
                    role = 40105,
                    fadePos = "center",
                },
            },
        },
        -- 表情切换
        -- 目睹这场对局的第4名，因为自己要遭到惩罚，而落入绝望的那个最高的瞬间啦！
        {
            role = 140102,
            say = "story_800501_143",
            commends = {
                {
                    fadeOut = 0,
                    role = 40105,
                },
                {
                    fadeIn = 0,
                    role = 140102,
                    fadePos = "center",
                },
            },
        },
        {
            role = 20006,
            say = "story_800501_144"
        },
        {
            role = 10032,
            say = "story_800501_145",
            commends = {
                {
                    roleVoice = "8008",
                    role = 10032
                },
            }
        },
        -- 表情切换
        {
            role = 40106,
            name = "story_role_name_800507",
            say = "story_800501_146",
            commends = {
                {
                    fadeOut = 0,
                    role = 140102,
                },
                {
                    fadeIn = 0,
                    role = 40106,
                    fadePos = "center",
                },
            },
        },
        -- 表情切换
        {
            role = 40104,
            sayRoleName = "story_role_name_800507",
            say = "story_800501_147",
            commends = {
                {
                    fadeOut = 0,
                    role = 40106,
                },
                {
                    fadeIn = 0,
                    role = 40106,
                    fadePos = "center",
                },
            },
        },
        -- 表情切换
        {
            role = 40106,
            say = "story_800501_148",
            commends = {
                {
                    fadeOut = 0,
                    role = 40104,
                },
                {
                    fadeIn = 0,
                    role = 40106,
                    fadePos = "center",
                },
            },
        },
        {
            role = 20006,
            say = "story_800501_149"
        },
        -- 所有角色退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40106
                },
                {
                    delay = 0.5
                }
            },
        },
        {
            role = 20006,
            say = "story_800501_150"
        },
        {
            role = 20006,
            say = "story_800501_151"
        },
        {
            role = 20006,
            say = "story_800501_152"
        },
        -- 角色入场：雾切、黑白熊
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10031,
                    fadePos = "left_1",
                    state = "normal",
                },
                {
                    fadeIn = 0.5,
                    role = 40100,
                    fadePos = "right_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10031,
            say = "story_800501_153",
            commends = {
                {
                    roleVoice = "8009",
                    role = 10031
                },
            }
        },
        {
            role = 40100,
            say = "story_800501_154"
        },
        -- 表情切换
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 40100,
                },
                {
                    fadeIn = 0,
                    role = 40107,
                    fadePos = "right_1",
                },
                {
                    delay = 0.3
                }
            },
        },
        {
            role = 40107,
            say = "story_800501_155"
        },
        {
            role = 10021,
            state = "JINGHUANG",
            say = "story_800501_156"
        },
        {
            role = 40107,
            say = "story_800501_157"
        },
        {
            role = 40107,
            say = "story_800501_158"
        },
        {
            role = 10031,
            say = "story_800501_159",
            commends = {
                {
                    roleVoice = "8005",
                    role = 10031
                },
            }
        },
        -- 角色退场：黑白熊
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40107
                },
                {
                    delay = 0.5
                }
            },
        },
        -- 切换场景：息屏
        {
            commends = {
                {
                    scene = "dr_prologue_bg05",
                    transition = "blur",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 20006,
            say = "story_800501_160"
        },
        {
            role = 20006,
            say = "story_800501_161"
        },
        {
            role = 20006,
            say = "story_800501_162"
        },
        {
            role = 20006,
            say = "story_800501_163"
        },
        -- 角色入场：塞蕾丝、小仓奏
        -- 同时雾切移动到L2
        {
            commends = {
                {
                    move = "left_2",
                    role = 10031,
                    time = 0.5
                },
                {
                    delay = 0.1
                },
                {
                    fadeIn = 0.5,
                    role = 10032,
                    fadePos = "center",
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "right_2",
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10032,
            state = "however",
            say = "story_800501_164",
            commends = {
                {
                    roleVoice = "8002",
                    role = 10032
                },
            }
        },
        {
            role = 10032,
            state = "normal",
            say = "story_800501_165",
            commends = {
                {
                    roleVoice = "8005",
                    role = 10032
                },
            }
        },
        {
            role = 10021,
            state = "normal",
            say = "story_800501_166",
            commends = {
                {
                    roleVoice = "kunao",
                    role = 10021
                },
            }
        },
        {
            role = 10031,
            say = "story_800501_167"
        },
        {
            role = 20006,
            say = "story_800501_168"
        },
        -- 所有角色退场
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 10032
                },
                {
                    delay = 0.2
                }
            },
        },
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 10021
                },
                {
                    delay = 0.2
                }
            },
        },
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 10031
                },
                {
                    delay = 1
                }
            },
        },
        {
            role = 20006,
            say = "story_800501_169"
        },
        {
            role = 20006,
            say = "story_800501_170"
        },
        {
            role = 20006,
            say = "story_800501_171"
        },
        {
            role = 20006,
            say = "story_800501_172"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    scene = "",
                    transition = "black",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        }
    }
}
