-- 序章

return {
    title = "story_800514_title",
    desc = "story_800514_desc",
    chapter_id = "800514",
    Controller = "DRCtrl",
    lan_set = {
        ["en"] = true,
        ["ko"] = true,
        ["cn"] = true,
        ["chs"] = true,
    },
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
        [40102] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            custom = "npc_40100",
            sex = 2
        },
        -- 成绩纸
        [40235] = {
            model = 0,
            name = "story_role_name_800507",
            custom = "npc_40235",
            sex = 2
        },
        [40236] = {
            model = 0,
            name = "story_role_name_800507",
            custom = "npc_40236",
            sex = 2
        },
        -- 闪光
        [40237] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            custom = "npc_40237",
            sex = 2
        },
        [40399] = {
            model = 0,
            sex = 2,
            custom = "npc_40399",
        },
    },

    -- 角色ID暂用：
    -- 10031：雾切
    -- 10032：瑟蕾丝
    -- 10033：江之岛
    -- 20006：苗木
    -- 10021：小仓奏
    -- 30001：DoraDora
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
                    scene = "dr_prologue_bg06",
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
                    setOptionsDialog = "DROptionsDialog"
                },
                {
                    delay = 0.8
                },
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_rimei",
                    time = 3,
                    auto = true
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 进场结束,对话开始展开
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 10031,
                    state = "angry",
                    fadePos = "center",
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10031,
            say = "story_800514_001",
            commends = {
                {
                    sayDisplay = true,
                },
                {
                    uiDisplay = true
                }
            },
        },
        {
            role = 10031,
            say = "story_800514_002"
        },
        {
            role = 20006,
            say = "story_800514_003"
        },
        {
            role = 10031,
            state = "angry",
            say = "story_800514_004"
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 10031,
                },
                {
                    fadeIn = 0.3,
                    role = 10033,
                    state = "normal",
                    fadePos = "center",
                },
                {
                    delay = 0.3,
                }
            },
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800514_005"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800514_006"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800514_007"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10033,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10031,
                    fadePos = "left_1",
                },
                {
                    fadeIn = 0.3,
                    role = 10032,
                    fadePos = "right_1",
                },
                {
                    delay = 0.5,
                }
            },
        },
        {
            role = 40102,
            say = "story_800514_008"
        },
        {
            role = 40102,
            say = "story_800514_009"
        },
        {
            role = 10032,
            say = "story_800514_010",
            commends = {
                {
                    roleVoice = "8002",
                    role = 10032
                },
            }
        },
        {
            role = 20006,
            say = "story_800514_011"
        },
        {
            role = 10032,
            state = "smile",
            say = "story_800514_012",
            commends = {
                {
                    roleVoice = "8005",
                    role = 10032
                },
            }
        },
        {
            role = 10031,
            state = "normal",
            say = "story_800514_013",
            commends = {
                {
                    roleVoice = "8001",
                    role = 10031
                },
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10031,
                },
                {
                    fadeOut = 0.3,
                    role = 10032,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10021,
                    state = "JINGHUANG",
                    fadePos = "center",
                },
                {
                    delay = 0.3,
                }
            },
        },
        {
            role = 10021,
            say = "story_800514_014"
        },
        {
            role = 10021,
            say = "story_800514_015"
        },
        {
            role = 20006,
            say = "story_800514_016",
        },
        {
            role = 10021,
            state = "angry",
            say = "story_800514_017"
        },
        {
            role = 10021,
            state = "angry",
            say = "story_800514_018"
        },
        {
            role = 10021,
            state = "angry",
            say = "story_800514_019"
        },
        {
            role = 10021,
            say = "story_800514_020"
        },
        {
            role = 10033,
            sayRoleName = "story_role_name_0",
            say = "story_800514_021"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10021,
                },
                {
                    delay = 0.3
                }
            },
        },
        {
            role = 20006,
            say = "story_800514_022"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 10033,
                    fadePos = "center",
                },
                {
                    delay = 0.3
                }
            },
        },
        {
            role = 20006,
            say = "story_800514_023"
        },
        {
            role = 20006,
            say = "story_800514_024",
            commends = {
                {
                    scene = "dr_prologue_bg05",
                    roleOut = false
                }
            }
        },
        {
            role = 10031,
            say = "story_800514_025"
        },
        {
            role = 10033,
            sayRoleName = "story_role_name_800503",
            say = "story_800514_026",
            commends = {
                {
                    roleVoice = "8006",
                    role = 10033
                },
            }
        },
        {
            role = 10033,
            state = "happy",
            say = "story_800514_027",
            commends = {
                {
                    roleVoice = "8008",
                    role = 10033
                },
            }
        },
        {
            role = 10033,
            state = "happy",
            say = "story_800514_028"
        },
        {
            role = 10033,
            state = "normal",
            say = "story_800514_029"
        },
        {
            role = 10031,
            say = "story_800514_030"
        },
        {
            role = 10031,
            say = "story_800514_031",
            commends = {
                {
                    roleVoice = "8008",
                    role = 10031
                },
            }
        },
        {
            role = 10031,
            say = "story_800514_032"
        },
        {
            role = 10033,
            state = "smile",
            say = "story_800514_033",
            commends = {
                {
                    roleVoice = "8009",
                    role = 10033
                },
            }
        },
        {
            role = 10033,
            state = "however",
            say = "story_800514_034"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10033,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10032,
                    fadePos = "center",
                },
                {
                    delay = 0.3
                }
            },
        },
        {
            role = 10032,
            say = "story_800514_035"
        },
        {
            role = 10032,
            state = "smile",
            say = "story_800514_036",
            commends = {
                {
                    roleVoice = "8001",
                    role = 10032
                },
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10032,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 20006,
                    fadePos = "left_1",
                },
                {
                    fadeIn = 0.3,
                    role = 10033,
                    fadePos = "right_1",
                },
                {
                    delay = 0.3
                }
            },
        },
        -- err
        {
            role = 20006,
            say = "story_800514_037"
        },
        {
            role = 20006,
            say = "story_800514_038"
        },
        {
            role = 20006,
            state = "angry",
            say = "story_800514_039"
        },
        {
            role = 20006,
            state = "normal",
            say = "story_800514_040"
        },
        {
            role = 10033,
            state = "however",
            say = "story_800514_041",
            commends = {
                {
                    roleVoice = "8005",
                    role = 10033
                },
            }
        },
        {
            role = 10033,
            state = "normal",
            say = "story_800514_042"
        },
        {
            role = 10033,
            state = "normal",
            say = "story_800514_043"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20006,
                },
                {
                    fadeOut = 0.3,
                    role = 10033,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10032,
                    state = "however",
                    fadePos = "left_1",
                },
                {
                    fadeIn = 0.3,
                    role = 10021,
                    fadePos = "right_1",
                },
                {
                    delay = 0.3
                }
            },
        },
        {
            role = 10032,
            say = "story_800514_044",
            commends = {
                {
                    roleVoice = "8002",
                    role = 10032
                },
            }
        },
        {
            role = 10032,
            say = "story_800514_045"
        },
        {
            role = 10021,
            state = "JINGHUANG",
            say = "story_800514_046",
            commends = {
                {
                    roleVoice = "ganga",
                    role = 10021
                },
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10032,
                },
                {
                    fadeOut = 0.3,
                    role = 10021,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10031,
                    fadePos = "left_1",
                },
                {
                    fadeIn = 0.3,
                    role = 10033,
                    fadePos = "right_1",
                },
                {
                    delay = 0.3
                }
            },
        },
        {
            role = 10031,
            say = "story_800514_047",
            commends = {
                {
                    roleVoice = "8006",
                    role = 10031
                },
            }
        },
        {
            role = 10031,
            say = "story_800514_048"
        },
        {
            role = 10033,
            say = "story_800514_049",
            commends = {
                {
                    roleVoice = "8004",
                    role = 10033
                },
            }
        },
        {
            role = 10033,
            say = "story_800514_050",
            commends = {
                {
                    roleVoice = "8004",
                    role = 10033
                },
            }
        },
        {
            role = 10033,
            state = "smile",
            say = "story_800514_051",
            commends = {
                {
                    roleVoice = "8010",
                    role = 10033
                },
            }
        },
        {
            role = 10031,
            say = "story_800514_052"
        },
        {
            role = 10031,
            say = "story_800514_053"
        },
        {
            role = 10031,
            say = "story_800514_054"
        },
        {
            role = 10031,
            say = "story_800514_055"
        },
        {
            role = 10033,
            say = "story_800514_056",
            commends = {
                {
                    roleVoice = "8002",
                    role = 10033
                },
            }
        },
        {
            role = 10033,
            state = "normal",
            say = "story_800514_057"
        },
        {
            role = 10032,
            say = "story_800514_058"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 40237,
                    fadePos = "right_1",
                },
                {
                    delay = 0.7
                },
                {
                    fadeOut = 0.5,
                    role = 40237,
                },
                {
                    delay = 0.1
                },
            },    
        },
        {
            role = 20006,
            say = "story_800514_059"
        },
        {
            role = 20006,
            say = "story_800514_060"
        },
        {
            jump = "Story_q1"
        }
    },
    -- 插入首个问题
    Story_q1 = {
        {
            role = 20006,
            say = "story_800514_162"
        },
        {
            menu = {
                {
                    text = "story_800514_162_1",
                    jump = "Story_wrong_1"
                },
                {
                    text = "story_800514_162_2",
                    jump = "Story_wrong_1"
                },
                {
                    text = "story_800514_162_3",
                    jump = "Story_right_1"
                }
            }
        },
    },
    -- 答错问题播放后重新循环
    Story_wrong_1 = {
        {
            role = 20006,
            say = "story_800514_161"
        },
        {
            jump = "Story_q1",
        },
    },
    -- 答对问题继续剧情
    Story_right_1 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10031,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    state = "angry",
                    role = 20006,
                    fadePos = "left_1"
                },
                {
                    delay = 0.3
                }
            },
        },
        {
            role = 20006,
            say = "story_800514_061",
            commends = {
                {
                    roleVoice = "8009",
                    role = 20006
                },
            }
        },
        {
            role = 20006,
            say = "story_800514_062"
        },
        {
            role = 20006,
            say = "story_800514_063"
        },
        {
            role = 20006,
            say = "story_800514_064"
        },
        {
            role = 20006,
            say = "story_800514_065"
        },
        {
            role = 10033,
            say = "story_800514_066"
        },
        {
            role = 20006,
            say = "story_800514_067"
        },
        {
            role = 10033,
            state = "however",
            say = "story_800514_068",
            commends = {
                {
                    roleVoice = "8005",
                    role = 10033
                },
            }
        },
        {
            role = 10033,
            state = "shy",
            say = "story_800514_069",
            commends = {
                {
                    roleVoice = "8001",
                    role = 10033
                },
            }
        },
        {
            role = 10033,
            state = "normal",
            say = "story_800514_070"
        },
        {
            role = 20006,
            state = "angry",
            say = "story_800514_071"
        },
        {
            role = 10033,
            state = "shy",
            say = "story_800514_072"
        },
        {
            role = 20006,
            state = "angry",
            say = "story_800514_073"
        },
        {
            role = 10033,
            state = "happy",
            say = "story_800514_074"
        },
        {
            role = 10033,
            state = "happy",
            say = "story_800514_075",
            commends = {
                {
                    roleVoice = "8008",
                    role = 10033
                },
            }
        },
        {
            role = 10033,
            state = "however",
            say = "story_800514_076",
            commends = {
                {
                    roleVoice = "8009",
                    role = 10033
                },
            }
        },
        {
            role = 20006,
            state = "angry",
            say = "story_800514_077",
            commends = {
                {
                    roleVoice = "8001",
                    role = 20006
                },
            }
        },
        {
            role = 10032,
            say = "story_800514_078"
        },
        {
            role = 20006,
            say = "story_800514_079"
        },
        {
            role = 10031,
            say = "story_800514_080"
        },
        {
            role = 20006,
            say = "story_800514_081"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20006,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    state = "smile",
                    role = 10031,
                    fadePos = "left_1"
                },
                {
                    delay = 0.3
                }
            },
        },
        {
            role = 20006,
            say = "story_800514_082"
        },
        {
            role = 10031,
            say = "story_800514_083",
            commends = {
                {
                    roleVoice = "8002",
                    role = 10031
                },
            }
        },
        {
            role = 20006,
            say = "story_800514_084"
        },
        {
            role = 10031,
            say = "story_800514_085"
        },
        {
            role = 10033,
            state = "normal",
            say = "story_800514_086",
            commends = {
                {
                    roleVoice = "8006",
                    role = 10033
                },
            }
        },
        {
            role = 10033,
            state = "smile",
            say = "story_800514_087",
            commends = {
                {
                    roleVoice = "8004",
                    role = 10033
                },
            }
        },
        {
            role = 10033,
            state = "however",
            say = "story_800514_088",
            commends = {
                {
                    roleVoice = "8002",
                    role = 10033
                },
            }
        },
        {
            role = 10031,
            state = "normal",
            say = "story_800514_089"
        },
        {
            role = 20006,
            say = "story_800514_090"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10031,
                },
                {
                    fadeOut = 0.3,
                    role = 10033,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 40235,
                    fadePos = "center",
                },
                {
                    delay = 0.3
                },
            }
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800514_091"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800514_092"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800514_093"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800514_094"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800514_095"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800514_096"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800514_097"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800514_098"
        },
        {
            jump = "Story_q2"
        },
    },
    -- 插入第二个问题
    Story_q2 = {
        {
            role = 20006,
            gray = "none",
            say = "story_800514_163"
        },
        {
            menu = {
                {
                    text = "story_800514_163_1",
                    jump = "Story_wrong_2"
                },
                {
                    text = "story_800514_163_2",
                    jump = "Story_right_2"
                },
                {
                    text = "story_800514_163_3",
                    jump = "Story_wrong_2"
                }
            }
        },
    },
    -- 答错问题播放后重新循环
    Story_wrong_2 = {
        {
            role = 20006,
            gray = "none",
            say = "story_800514_161"
        },
        {
            jump = "Story_q2",
        },
    },
    -- 答对问题继续剧情
    Story_right_2 = {
        {
            role = 20006,
            gray = "none",
            say = "story_800514_099",
            commends = {
                {
                    roleVoice = "8010",
                    role = 20006
                },
            }
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800514_100"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40235,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    state = "angry",
                    role = 20006,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.3,
                    role = 10033,
                    fadePos = "right_1"
                },
                {
                    delay = 0.3
                }
            },
        },
        {
            role = 20006,
            say = "story_800514_101"
        },
        {
            role = 20006,
            say = "story_800514_102"
        },
        {
            role = 20006,
            say = "story_800514_103"
        },
        {
            role = 10033,
            state = "smile",
            say = "story_800514_104"
        },
        {
            role = 10033,
            state = "angry",
            say = "story_800514_105"
        },
        {
            role = 10033,
            state = "however",
            say = "story_800514_106",
            commends = {
                {
                    roleVoice = "8002",
                    role = 10033
                },
            }
        },
        {
            role = 10033,
            state = "happy",
            say = "story_800514_107",
            commends = {
                {
                    roleVoice = "8004",
                    role = 10033
                },
            }
        },
        {
            role = 10031,
            say = "story_800514_108"
        },
        {
            role = 10033,
            state = "however",
            say = "story_800514_109"
        },
        {
            role = 10033,
            state = "happy",
            say = "story_800514_110",
            commends = {
                {
                    roleVoice = "8007",
                    role = 10033
                },
            }
        },
        {
            role = 20006,
            state = "shy",
            say = "story_800514_111"
        },
        {
            role = 10033,
            state = "shy",
            say = "story_800514_112"
        },
        {
            role = 20006,
            say = "story_800514_113"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20006,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    state = "JINGHUANG",
                    role = 10021,
                    fadePos = "left_1"
                },
                {
                    delay = 0.3
                }
            },
        },
        {
            role = 10021,
            say = "story_800514_114",
            commends = {
                {
                    roleVoice = "nandaoshuo",
                    role = 10021
                },
            }
        },
        {
            role = 10033,
            state = "angry",
            say = "story_800514_115",
            commends = {
                {
                    roleVoice = "8002",
                    role = 10033
                },
            }
        },
        {
            role = 10033,
            say = "story_800514_116"
        },
        {
            role = 10033,
            say = "story_800514_117"
        },
        {
            role = 10021,
            state = "JINGHUANG",
            say = "story_800514_118"
        },
        {
            role = 10033,
            state = "however",
            say = "story_800514_119",
            commends = {
                {
                    roleVoice = "8005",
                    role = 10033
                },
            }
        },
        {
            role = 10033,
            state = "however",
            say = "story_800514_120",
            commends = {
                {
                    roleVoice = "8010",
                    role = 10033
                },
            }
        },
        {
            role = 20006,
            state = "however",
            say = "story_800514_121"
        },
        {
            role = 10021,
            state = "angry",
            say = "story_800514_122"
        },
        {
            role = 10033,
            state = "happy",
            say = "story_800514_123"
        },
        {
            role = 20006,
            state = "angry",
            say = "story_800514_124"
        },
        {
            role = 10033,
            say = "story_800514_125"
        },
        {
            role = 10031,
            say = "story_800514_126"
        },
        {
            role = 10032,
            say = "story_800514_127",
            commends = {
                {
                    roleVoice = "8001",
                    role = 10032
                },
            }
        },
        {
            role = 10033,
            state = "angry",
            say = "story_800514_128"
        },
        {
            role = 20006,
            say = "story_800514_129"
        },
        
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
            },    
        },
        {
            role = 20006,
            say = "story_800514_130",
            commends = {
                {
                    roleVoice = "8001",
                    role = 20006
                },
            }
        },
        {
            role = 20006,
            say = "story_800514_131"
        },
        {
            role = 20006,
            say = "story_800514_132"
        },
        {
            role = 20006,
            say = "story_800514_133"
        },
        {
            role = 20006,
            say = "story_800514_134"
        },
        -- 换歌
        {
            commends = {
                {
                    bgm = "bgm_nwo",
                    time = 3
                },
                {
                    delay = 0.5
                },
            },    
        },
        {
            role = 20006,
            say = "story_800514_135"
        },
        {
            role = 20006,
            say = "story_800514_136"
        },
        {
            role = 20006,
            say = "story_800514_137"
        },
        -- mark
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10033
                },
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    scene = "",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    scene = "dr_prologue_bg01",
                    transition = "black",
                    time = 2,
                    roleOut = false
                },
                {
                    filter = "white",
                    layer = "forward",
                    time = 2,
                    color = { 240, 135, 25, 0.2 }
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 20006,
            say = "story_800514_138"
        },
        {
            role = 20006,
            say = "story_800514_139"
        },
        {
            role = 20006,
            say = "story_800514_140"
        },
        {
            role = 20006,
            say = "story_800514_141"
        },
        {
            role = 20006,
            say = "story_800514_142"
        },
        {
            role = 20006,
            say = "story_800514_143"
        },
        {
            role = 20006,
            say = "story_800514_144"
        },
        {
            role = 20006,
            say = "story_800514_145"
        },
        {
            role = 20006,
            say = "story_800514_146"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 40236,
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 20006,
            say = "story_800514_147"
        },
        {
            role = 20006,
            say = "story_800514_148"
        },
        {
            role = 20006,
            say = "story_800514_149"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40236,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10021,
                    state = "HANLEIXIAO",
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800514_150"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800514_151"
        },
        {
            role = 20006,
            say = "story_800514_152"
        },
        {
            role = 20006,
            say = "story_800514_153"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10021,
                },
                {
                    scene = "",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    scene = "dr_prologue_bg06",
                    transition = "black",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 20006,
            say = "story_800514_154",
            {
                commends = {
                    {
                        fadeIn = 0.3,
                        role = 40236,
                        fadePos = "center"
                    },
                }
            },
        },
        {
            role = 20006,
            say = "story_800514_155",
            commends = {
                {
                    roleVoice = "8010",
                    role = 20006
                },
            }
        },
        {
            role = 20006,
            say = "story_800514_156"
        },
        {
            role = 20006,
            say = "story_800514_157",
            {
                commends = {
                    {
                        fadeOut = 0.3,
                        role = 40236,
                    },
                    {
                        fadeIn = 0.3,
                        role = 20006,
                    },
                }
            },
        },
        {
            role = 40399,
            say = "story_800514_158"
        },
        {
            role = 40399,
            say = "story_800514_159"
        },
        {
            role = 40399,
            say = "story_800514_160"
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
    },

}
