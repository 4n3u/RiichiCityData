return {
    title = "story_801104_title",
    desc = "story_801104_desc",
    chapter_id = "801104",
    Controller = "AKCtrl",
    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    lan_set = {
        ["chs"] = true,
        ["cn"] = true,
        ["en"] = true,
        ["ko"] = true,
    },
    Actors = {
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- 赤木
        [30001] = {
            role_id = 20008,
            name = "story_role_name_801101",
            sex = 2,
            scale = { x = 0.93, y = 0.93 },
            offset = { x = -180, y = 0 }
        },
        -- 鹫巢
        [30002] = {
            role_id = 20009,
            name = "story_role_name_801102",
            sex = 2,
            scale = { x = 0.88, y = 0.88 },
            offset = { x = -180, y = 0 }
        },
        -- 天
        [30003] = {
            role_id = 20010,
            name = "story_role_name_801103",
            sex = 2,
            scale = { x = 0.9, y = 0.9 },
            offset = { x = -60, y = 0 }
        },
        -- 原田
        [30004] = {
            role_id = 20011,
            name = "story_role_name_801104",
            sex = 2,
            scale = { x = 0.9, y = 0.9 },
            offset = { x = -100, y = 0 }
        },
        [30019] = {
            role_id = 30019,
            model = 0,
            name = "story_role_name_801119",
            sex = 2,
            custom = "npc_30007"
        },
        [40018] = {
            role_id = 40018,
            custom = "AK_match_18",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40019] = {
            role_id = 40019,
            custom = "AK_match_19",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40020] = {
            role_id = 40020,
            custom = "AK_match_20",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40021] = {
            role_id = 40021,
            custom = "AK_match_21",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40022] = {
            role_id = 40022,
            custom = "AK_match_22",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40023] = {
            role_id = 40023,
            custom = "AK_match_23",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40024] = {
            role_id = 40024,
            custom = "AK_match_24",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40025] = {
            role_id = 40025,
            custom = "AK_match_25",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40026] = {
            role_id = 40026,
            custom = "AK_match_26",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40027] = {
            role_id = 40027,
            custom = "AK_match_27",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40028] = {
            role_id = 40028,
            custom = "AK_match_28",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40029] = {
            role_id = 40029,
            custom = "AK_match_29",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40030] = {
            role_id = 40030,
            custom = "AK_match_30",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40031] = {
            role_id = 40031,
            custom = "AK_match_31",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40032] = {
            role_id = 40032,
            custom = "AK_match_32",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40033] = {
            role_id = 40033,
            custom = "AK_match_33",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40034] = {
            role_id = 40034,
            custom = "AK_match_34",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40035] = {
            role_id = 40035,
            custom = "AK_match_35",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40036] = {
            role_id = 40036,
            custom = "AK_match_36",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [50001] = {
            role_id = 50001,
            custom = "AK_point",
            sex = 1,
            scale = { x = 1, y = 1 },
        },
        [6000201] = {
            role_id = 60002,
            custom = "mj_icon",
            sex = 2,
            scale = { x = 2, y = 2 }
        },
        [6000202] = {
            role_id = 60002,
            custom = "mj_icon",
            sex = 2,
            scale = { x = 2, y = 2 }
        },
        [6000203] = {
            role_id = 60002,
            custom = "mj_icon",
            sex = 2,
            scale = { x = 2, y = 2 }
        },
        -- 赤木老年
        [30033] = {
            role_id = 20008,
            name = "story_role_name_801101",
            sex = 2,
            scale = {x = 1, y = 1},
            offset = {x = 0, y = 0},
            custom = "AK_role_30033"
        },
    },

    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    scene = "bg_ak_3_2",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_think",
                    time = 2
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "AKSayDialog"
                },
                {
                    delay = 2
                },
            }
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30019,
                    fadePos = "left_4"
                },
                {
                    fadeIn = 0.3,
                    role = 30003,
                    state = "normal",
                    fadePos = "right_1"
                },
                {
                    delay = 0.5
                },
                {
                    move = "left_1",
                    role = 30019,
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_801104_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        {
            role = 30019,
            say = "story_801104_002"
        },
        {
            role = 30019,
            say = "story_801104_003"
        },
        {
            role = 30003,
            say = "story_801104_004"
        },
        {
            role = 30003,
            say = "story_801104_005",
            state = "however"
        },
        {
            role = 30019,
            say = "story_801104_006",
        },
        {
            role = 30019,
            say = "story_801104_007"
        },
        {
            role = 30003,
            say = "story_801104_008",
            state = "happy"
        },
        {
            role = 30003,
            say = "story_801104_009"
        },
        {
            role = 30019,
            say = "story_801104_010"
        },
        {
            role = 30003,
            say = "story_801104_011",
            state = "normal"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30003
                },
                {
                    fadeOut = 0.3,
                    role = 30019
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    state = "normal",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801104_012"
        },
        {
            role = 0,
            say = "story_801104_013"
        },
        {
            role = 0,
            say = "story_801104_014"
        },
        {
            role = 0,
            say = "story_801104_015"
        },
        {
            role = 0,
            say = "story_801104_016",
            commends = {
                {
                    soundEffect = "se_lighting"
                }
            }
        },
        {
            role = 0,
            say = "story_801104_017"
        },
        {
            role = 0,
            say = "story_801104_018"
        },
        -- 过渡
        {
            commends = {
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 1 },
                    time = 2,
                    layer = "forward"
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2
                },
                {
                    fadeOut = 0,
                    role = 30001,
                },
                {
                    delay = 1
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.3,
                    role = 50001,
                    fadePos = "center",
                    state = "jp"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801104_019",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_020",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_021",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_022",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_023",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_024",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_025",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_026",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_027",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 50001
                }
            }
        },
        {
            role = 0,
            say = "story_801104_028"
        },
        {
            role = 0,
            say = "story_801104_029"
        },
        -- 过渡
        {
            commends = {
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 1 },
                    time = 2,
                    layer = "forward"
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 3
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.3,
                    role = 30003,
                    fadePos = "center",
                    state = "however"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801104_030",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_031",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_032",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_033",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_034",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_035",
            gray = "none",
            commends = {
                {
                    role = 30003,
                    state = "normal"
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30003,
                },
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 0.3,
                    role = 30033,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30033,
            say = "story_801104_036"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30033,
                },
                {
                    scene = "bg_ak_3_2",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 0.3,
                    role = 30003,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801104_037",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30003,
                },
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 0.3,
                    role = 30033,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30033,
            say = "story_801104_038"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30033,
                },
                {
                    scene = "bg_ak_3_2",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 0.3,
                    role = 30003,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801104_039",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30003,
                },
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 0.3,
                    role = 30033,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30033,
            say = "story_801104_040"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30033,
                },
                {
                    scene = "bg_ak_3_2",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 0.3,
                    role = 30003,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801104_041",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_042",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_043"
        },
        {
            role = 0,
            say = "story_801104_044"
        },
        -- 过渡
        {
            commends = {
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 1 },
                    time = 2,
                    layer = "forward"
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2
                },
                {
                    fadeOut = 0,
                    role = 30003
                },
                {
                    delay = 1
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
        {
            role = 0,
            say = "story_801104_045"
        },
        {
            role = 0,
            say = "story_801104_046"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801104_047"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30002,
                    fadePos = "left_2",
                    state = "normal"
                },
                {
                    fadeIn = 0.3,
                    role = 30003,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    fadeIn = 0.3,
                    role = 30004,
                    fadePos = "right_2",
                    state = "normal"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801104_048"
        },
        {
            role = 0,
            say = "story_801104_049"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30002
                },
                {
                    fadeOut = 0.3,
                    role = 30003
                },
                {
                    fadeOut = 0.3,
                    role = 30004
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 40018,
                    fadePos = "center",
                    state = "jp"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801104_050",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_051",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_052",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_053",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_054",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_055",
            gray = "none"
        },
        {
            role = 30001,
            say = "story_801104_056",
            gray = "none",
            commends = {
                {
                    roleVoice = "2001_1",
                    role = 20008
                },
                {
                    fadeOut = 0,
                    role = 40018
                },
                {
                    fadeIn = 0,
                    role = 40019,
                    state = "jp",
                    fadePos = "center"
                }
            }
        },
        {
            role = 0,
            say = "story_801104_057",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_058",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_059",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_060",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_061",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_062",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_063",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_064",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40019
                },
                {
                    fadeIn = 0,
                    role = 40020,
                    state = "jp",
                    fadePos = "center"
                }
            }
        },
        {
            role = 0,
            say = "story_801104_065",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_066",
            gray = "none",
        },
        {
            role = 30001,
            say = "story_801104_067",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40020
                },
                {
                    fadeIn = 0,
                    role = 40021,
                    state = "jp",
                    fadePos = "center"
                },
                {
                    roleVoice = "2009_1",
                    role = 20008
                }
            }
        },
        {
            role = 0,
            say = "story_801104_068",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40021
                },
                {
                    fadeIn = 0,
                    role = 40022,
                    state = "jp",
                    fadePos = "center"
                },
            }
        },
        {
            role = 0,
            say = "story_801104_069",
            gray = "none",
        },
        {
            role = 30003,
            say = "story_801104_070",
            gray = "none",
        },
        {
            role = 30001,
            say = "story_801104_071",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_072",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_073",
            gray = "none",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40022
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 6000201,
                    fadePos = "left_1",
                    state = "2m"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801104_074",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 6000202,
                    fadePos = "center",
                    state = "2m"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801104_075",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_076",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 6000203,
                    fadePos = "right_1",
                    state = "2m"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801104_077",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 6000201
                },
                {
                    fadeOut = 0.3,
                    role = 6000202
                },
                {
                    fadeOut = 0.3,
                    role = 6000203
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30001,
            say = "story_801104_078"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 30003,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30003,
            say = "story_801104_079"
        },
        {
            role = 0,
            say = "story_801104_080"
        },
        {
            role = 30003,
            say = "story_801104_081"
        },
        {
            role = 30003,
            say = "story_801104_082"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30003
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801104_083"
        },
        {
            role = 0,
            say = "story_801104_084"
        },
        {
            role = 0,
            say = "story_801104_085"
        },
        {
            role = 0,
            say = "story_801104_086"
        },
        {
            role = 0,
            say = "story_801104_087"
        },
        {
            role = 0,
            say = "story_801104_088"
        },
        {
            role = 0,
            say = "story_801104_089"
        },
        -- 过渡
        {
            commends = {
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 1 },
                    time = 2,
                    layer = "forward"
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 3
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.3,
                    role = 50001,
                    fadePos = "center",
                    state = "jp"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801104_090",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_091",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_092",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_093",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_094",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 50001
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 30003,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801104_095"
        },
        {
            role = 0,
            say = "story_801104_096"
        },
        {
            role = 0,
            say = "story_801104_097"
        },
        {
            role = 0,
            say = "story_801104_098"
        },
        {
            role = 0,
            say = "story_801104_099"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30003,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 40023,
                    fadePos = "center",
                    state = "jp",
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30003,
            say = "story_801104_100",
            gray = "none",
            commends = {
                {
                    roleVoice = "2006_1",
                    role = 20010
                },
            }
        },
        {
            role = 0,
            say = "story_801104_101",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_102",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_103",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_104",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40023
                },
                {
                    fadeIn = 0,
                    role = 40024,
                    fadePos = "center",
                    state = "jp"
                }
            }
        },
        {
            role = 0,
            say = "story_801104_105",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_106",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_107",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_108",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40024
                },
                {
                    fadeIn = 0,
                    role = 40025,
                    fadePos = "center",
                    state = "jp"
                }
            }
        },
        {
            role = 0,
            say = "story_801104_109",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_110",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_111",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_112",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_113",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_114",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_115",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_116",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_117",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_118",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_119",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_120",
            gray = "none",
        },
        {
            role = 30019,
            say = "story_801104_121",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40025
                },
                {
                    fadeIn = 0,
                    role = 40026,
                    fadePos = "center",
                    state = "jp"
                }
            }
        },
        {
            role = 0,
            say = "story_801104_122",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_123",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_124",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_125",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_126",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_127",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_128",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_129",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_130",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40026
                },
                {
                    fadeIn = 0,
                    role = 40027,
                    fadePos = "center",
                    state = "jp"
                }
            }
        },
        {
            role = 0,
            say = "story_801104_131",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_132",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_133",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_134",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_135",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40027
                },
                {
                    fadeIn = 0,
                    role = 40028,
                    fadePos = "center",
                    state = "jp"
                }
            }
        },
        {
            role = 0,
            say = "story_801104_136",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_137",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_138",
            gray = "none",
        },
        {
            role = 30003,
            say = "story_801104_139",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40028
                },
                {
                    fadeIn = 0,
                    role = 40029,
                    fadePos = "center",
                    state = "jp"
                },
                {
                    roleVoice = "2009_1",
                    role = 20010
                }
            }
        },
        {
            role = 30003,
            say = "story_801104_140",
            gray = "none",
        },
        {
            role = 30019,
            say = "story_801104_141",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801104_142",
            gray = "none",
        },
        {
            role = 30004,
            say = "story_801104_143",
            gray = "none",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40029
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 30019,
            say = "story_801104_144"
        },
        {
            role = 0,
            say = "story_801104_145"
        },
        {
            role = 30019,
            say = "story_801104_146"
        },
        {
            role = 0,
            say = "story_801104_147"
        },
        {
            role = 0,
            say = "story_801104_148"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30004,
                    state = "happy",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30004,
            say = "story_801104_149"
        },
        {
            role = 30004,
            say = "story_801104_150"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30004
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 30003,
                    state = "normal",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30003,
            say = "story_801104_151"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30003
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 30002,
                    state = "angry",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30002,
            say = "story_801104_152"
        },
        {
            role = 30002,
            say = "story_801104_153",
            state = "happy"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30002
                },
                {
                    delay = 0.5
                },
            }
        },
        {
            role = 0,
            say = "story_801104_154"
        },
        {
            role = 0,
            say = "story_801104_155"
        },
        {
            role = 0,
            say = "story_801104_156"
        },
        {
            role = 0,
            say = "story_801104_157"
        },
        {
            role = 0,
            say = "story_801104_158"
        },
        {
            role = 0,
            say = "story_801104_159"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "center",
                    state = "WEIXIAO"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30001,
            say = "story_801104_160"
        },
        {
            role = 30001,
            say = "story_801104_161"
        },
        {
            role = 30001,
            say = "story_801104_162"
        },
        {
            role = 30001,
            say = "story_801104_163"
        },
        {
            role = 30001,
            say = "story_801104_164"
        },
        {
            role = 30001,
            say = "story_801104_165",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801104_166"
        },
        {
            role = 30001,
            say = "story_801104_167"
        },
        {
            role = 30003,
            say = "story_801104_168"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001,
                },
                {
                    scene = "bg_black",
                    time = 1.5,
                    transition = "blur"
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.3,
                    role = 30003,
                    state = "angry",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30003,
            say = "story_801104_169",
            commends = {
                {
                    roleVoice = "e01",
                    role = 20010
                }
            }
        },
        {
            role = 30003,
            say = "story_801104_170",
            state = "however",
            commends = {
                {
                    roleVoice = "e02",
                    role = 20010
                }
            }
        },
        {
            role = 30003,
            say = "story_801104_171",
            commends = {
                {
                    roleVoice = "e03",
                    role = 20010
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30003,
                },
                {
                    scene = "bg_ak_3_2",
                    time = 1.5,
                    transition = "blur"
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    state = "normal",
                    fadePos = "right_1"
                },
                {
                    fadeIn = 0.3,
                    role = 30003,
                    state = "normal",
                    fadePos = "left_1"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30003,
            say = "story_801104_172",
            commends = {
                {
                    roleVoice = "e04",
                    role = 20010
                }
            }
        },
        {
            role = 0,
            say = "story_801104_173",
            commends = {
                {
                    role = 30003,
                    state = "happy"
                }
            }
        },
        {
            role = 30003,
            say = "story_801104_174",
            commends = {
                {
                    roleVoice = "e05",
                    role = 20010
                }
            }
        },
        {
            role = 30003,
            say = "story_801104_175",
            commends = {
                {
                    roleVoice = "e06",
                    role = 20010
                }
            }
        },
        {
            role = 30003,
            say = "story_801104_176",
            commends = {
                {
                    roleVoice = "e07",
                    role = 20010
                }
            }
        },
        {
            role = 30001,
            say = "story_801104_177",
            state = "angry",
            commends = {
                {
                    roleVoice = "e08_young",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801104_178",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "e09_young",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801104_179",
            state = "happy",
            commends = {
                {
                    roleVoice = "e10_young",
                    role = 20008
                }
            }
        },
        {
            role = 30003,
            say = "story_801104_180",
            state = "normal"
        },
        {
            role = 30003,
            say = "story_801104_181"
        },
        {
            role = 30003,
            say = "story_801104_182",
            commends = {
                {
                    roleVoice = "e11",
                    role = 20010
                }
            }
        },
        {
            role = 30003,
            say = "story_801104_183",
            commends = {
                {
                    roleVoice = "e12",
                    role = 20010
                }
            }
        },
        -- 过渡
        {
            commends = {
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 1 },
                    time = 2,
                    layer = "forward"
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2
                },
                {
                    fadeOut = 0,
                    role = 30001,
                },
                {
                    fadeOut = 0,
                    role = 30003,
                },
                {
                    delay = 1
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
        {
            role = 0,
            say = "story_801104_184"
        },
        {
            role = 0,
            say = "story_801104_185"
        },
        {
            role = 0,
            say = "story_801104_186"
        },
        {
            role = 0,
            say = "story_801104_187"
        },
        {
            role = 0,
            say = "story_801104_188"
        },
        {
            role = 0,
            say = "story_801104_189"
        },
        {
            role = 0,
            say = "story_801104_190"
        },
        {
            role = 0,
            say = "story_801104_191"
        },
        {
            role = 0,
            say = "story_801104_192"
        },
        {
            role = 0,
            say = "story_801104_193"
        },
        {
            role = 0,
            say = "story_801104_194"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 40030,
                    fadePos = "center",
                    state = "jp"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801104_195",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801104_196",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40030
                },
                {
                    fadeIn = 0,
                    role = 40031,
                    fadePos = "center",
                    state = "jp"
                }
            }
        },
        {
            role = 0,
            say = "story_801104_197",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40031
                },
                {
                    fadeIn = 0,
                    role = 40032,
                    fadePos = "center",
                    state = "jp"
                }
            }
        },
        {
            role = 0,
            say = "story_801104_198",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40032
                },
                {
                    fadeIn = 0,
                    role = 40033,
                    fadePos = "center",
                    state = "jp"
                }
            }
        },
        {
            role = 0,
            say = "story_801104_199",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40033
                },
                {
                    fadeIn = 0,
                    role = 40034,
                    fadePos = "center",
                    state = "jp"
                }
            }
        },
        {
            role = 0,
            say = "story_801104_200",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40034
                },
                {
                    fadeIn = 0,
                    role = 40035,
                    fadePos = "center",
                    state = "jp"
                }
            }
        },
        {
            role = 0,
            say = "story_801104_201",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40035
                },
                {
                    fadeIn = 0,
                    role = 40036,
                    fadePos = "center",
                    state = "jp"
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40036
                },
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_ak_5_1",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801104_202"
        },
        {
            role = 0,
            say = "story_801104_203"
        },
        {
            role = 0,
            say = "story_801104_204"
        },
        {
            role = 0,
            say = "story_801104_205"
        },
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
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        }
    }
}
