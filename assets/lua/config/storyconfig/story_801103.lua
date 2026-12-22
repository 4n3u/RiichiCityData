return {
    title = "story_801103_title",
    desc = "story_801103_desc",
    chapter_id = "801103",
    Controller = "AKCtrl",
    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    lan_set = {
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
            sex = 2
        },
        [40014] = {
            role_id = 40014,
            custom = "AK_match_14",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40015] = {
            role_id = 40015,
            custom = "AK_match_15",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40016] = {
            role_id = 40016,
            custom = "AK_match_16",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40017] = {
            role_id = 40017,
            custom = "AK_match_17",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
    },

    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    scene = "bg_ak_3_1",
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
            role = 0,
            say = "story_801103_001",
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
            role = 0,
            say = "story_801103_002",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_003",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30004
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
            say = "story_801103_004",
        },
        {
            role = 30001,
            say = "story_801103_005",
            commends = {
                {
                    roleVoice = "2005_1",
                    role = 20008
                }
            }
        },
        {
            role = 0,
            say = "story_801103_006"
        },
        {
            role = 30001,
            say = "story_801103_007",
            commends = {
                {
                    roleVoice = "2009_1",
                    role = 20008
                }
            }
        },
        {
            role = 0,
            say = "story_801103_008"
        },
        {
            role = 0,
            say = "story_801103_009"
        },
        {
            role = 0,
            say = "story_801103_010"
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
                    role = 30002,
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
            say = "story_801103_011",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_012",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_013",
            gray = "none"
        },
        {
            commends = {
                {
                    scene = "bg_ak_7_1",
                    transition = "blur",
                    time = 1.5,
                    roleOut = false
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_801103_014",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_015",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_016",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_017",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_018",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_019",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_020",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_021",
            gray = "none"
        },
        {
            commends = {
                {
                    scene = "bg_ak_3_1",
                    transition = "blur",
                    time = 1.5,
                    roleOut = false
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_801103_022",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_023",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_024",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_025",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_026",
            gray = "none",
            commends = {
                {
                    role = 30002,
                    state = "happy"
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
                    role = 30002,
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
                    role = 30002,
                    fadePos = "left_1",
                    state = "normal"
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "right_1",
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30001,
            say = "story_801103_027"
        },
        {
            role = 30002,
            say = "story_801103_028",
            state = "angry"
        },
        {
            role = 30002,
            say = "story_801103_029",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801103_030"
        },
        {
            role = 30002,
            say = "story_801103_031",
            state = "angry"
        },
        {
            role = 30001,
            say = "story_801103_032",
            state = "WEIXIAO"
        },
        {
            role = 30001,
            say = "story_801103_033"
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
                    role = 30002,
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
                    delay = 2.5
                },
            }
        },
        {
            role = 0,
            say = "story_801103_034"
        },
        {
            commends = {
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
            say = "story_801103_035",
            gray = "none"
        },
        {
            role = 30003,
            say = "story_801103_036",
            commends = {
                {
                    roleVoice = "2008_1",
                    role = 20010
                }
            }
        },
        {
            role = 30003,
            say = "story_801103_037",
            commends = {
                {
                    roleVoice = "2009_1",
                    role = 20010
                }
            }
        },
        {
            role = 0,
            say = "story_801103_038",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_039"
        },
        {
            role = 0,
            say = "story_801103_040"
        },
        {
            role = 0,
            say = "story_801103_041"
        },
        {
            role = 0,
            say = "story_801103_042"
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
                {
                    fadeIn = 0.3,
                    role = 30002,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30002,
            say = "story_801103_043"
        },
        {
            role = 0,
            say = "story_801103_044",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_045",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30002,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 40014,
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
            say = "story_801103_046",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_047",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_048",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_049",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_050",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_051",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_052",
            gray = "none"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0.7
                },
                {
                    fadeOut = 0.3,
                    role = 40014,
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
            say = "story_801103_053",
            commends = {
                {
                    bgm = "amb_heart_quite",
                    time = 1
                },
            }
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 1 },
                    layer = "forward",
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_801103_054"
        },
        {
            role = 0,
            say = "story_801103_055"
        },
        {
            role = 0,
            say = "story_801103_056"
        },
        {
            role = 0,
            say = "story_801103_057",
            gray = "none"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    fadeOut = 0,
                    role = 30002,
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 0.3,
                    role = 40014,
                    state = "jp",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801103_058",
            gray = "none",
            commends = {
                {
                    bgm = "bgm_think",
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801103_059",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_060",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_061",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40014
                },
                {
                    delay = 0.3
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
            role = 0,
            say = "story_801103_062",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_063",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801103_064",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30002
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 40015,
                    state = "jp",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801103_065",
            gray = "none"
        },
        {
            role = 30002,
            say = "story_801103_066",
            gray = "none",
            commends = {
                {
                    roleVoice = "1122",
                    role = 20009
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40015
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30004,
                    state = "angry",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30004,
            say = "story_801103_067"
        },
        {
            role = 30004,
            say = "story_801103_068"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30004
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30002,
                    state = "normal",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30002,
            say = "story_801103_069"
        },
        {
            role = 30002,
            say = "story_801103_070"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30002
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 40017,
                    state = "jp",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30003,
            say = "story_801103_071",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40017
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 40016,
                    state = "jp",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30001,
            say = "story_801103_072",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40016
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    state = "WEIXIAO",
                    fadePos = "right_1"
                },
                {
                    fadeIn = 0.3,
                    role = 30002,
                    state = "normal",
                    fadePos = "left_1"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30001,
            say = "story_801103_073"
        },
        {
            role = 30002,
            say = "story_801103_074",
            state = "angry"
        },
        {
            role = 30001,
            say = "story_801103_075"
        },
        {
            role = 0,
            say = "story_801103_076"
        },
        {
            role = 0,
            say = "story_801103_077"
        },
        {
            role = 0,
            say = "story_801103_078"
        },
        {
            role = 0,
            say = "story_801103_079"
        },
        {
            role = 0,
            say = "story_801103_080"
        },
        {
            role = 0,
            say = "story_801103_081"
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
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    fadeOut = 0.3,
                    role = 30002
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
