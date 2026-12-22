return {
    title = "story_801111_title",
    desc = "story_801111_desc",
    chapter_id = "801111",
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
        [30019] = {
            role_id = 30019,
            model = 0,
            name = "story_role_name_801119",
            sex = 2,
            custom = "npc_30007"
        },
        [30008] = {
            role_id = 30008,
            model = 0,
            name = "story_role_name_801108",
            sex = 2
        },
        [40001] = {
            role_id = 40001,
            custom = "AK_match_01",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40002] = {
            role_id = 40002,
            custom = "AK_match_02",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40003] = {
            role_id = 40003,
            custom = "AK_match_03",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40004] = {
            role_id = 40004,
            custom = "AK_match_04",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [60044] = {
            role_id = 60044,
            custom = "mj_icon",
            sex = 2,
            scale = { x = 2, y = 2 }
        },
    },

    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    scene = "bg_ak_2_1",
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
            say = "story_801111_001",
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
            role = 0,
            say = "story_801111_002"
        },
        {
            role = 0,
            say = "story_801111_003"
        },
        {
            role = 0,
            say = "story_801111_004"
        },
        {
            role = 0,
            say = "story_801111_005"
        },
        {
            role = 0,
            say = "story_801111_006"
        },
        {
            role = 0,
            say = "story_801111_007"
        },
        {
            role = 0,
            say = "story_801111_008"
        },
        {
            role = 0,
            say = "story_801111_009"
        },
        {
            role = 0,
            say = "story_801111_010"
        },
        {
            role = 0,
            say = "story_801111_011"
        },
        {
            role = 0,
            say = "story_801111_012"
        },
        {
            role = 0,
            say = "story_801111_013"
        },
        {
            role = 30008,
            say = "story_801111_014"
        },
        {
            role = 0,
            say = "story_801111_015"
        },
        {
            role = 0,
            say = "story_801111_016"
        },
        {
            role = 30008,
            say = "story_801111_017"
        },
        {
            role = 0,
            say = "story_801111_018"
        },
        {
            role = 0,
            say = "story_801111_019"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 40001,
                    state = "jp",
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801111_020",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801111_021",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801111_022",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801111_023",
            gray = "none"
        },
        {
            role = 30001,
            say = "story_801111_024",
            gray = "none",
            sayRoleName = "story_role_name_0"
        },
        {
            role = 0,
            say = "story_801111_025",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801111_026",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801111_027",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40001
                }
            }
        },
        {
            role = 0,
            say = "story_801111_028"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30001,
                    state = "WEIXIAO",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30001,
            say = "story_801111_029",
            sayRoleName = "story_role_name_801101"
        },
        {
            role = 0,
            say = "story_801111_030"
        },
        {
            role = 0,
            say = "story_801111_031"
        },
        {
            role = 0,
            say = "story_801111_032"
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
                    role = 60044,
                    state = "4z",
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801111_033",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801111_034",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801111_035",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 60044
                },
                {
                    delay = 0.5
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
            say = "story_801111_036"
        },
        {
            role = 0,
            say = "story_801111_037"
        },
        {
            role = 0,
            say = "story_801111_038"
        },
        {
            role = 0,
            say = "story_801111_039"
        },
        {
            role = 0,
            say = "story_801111_040"
        },
        {
            role = 0,
            say = "story_801111_041"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 40001,
                    fadePos = "center",
                    state = "jp"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801111_042",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801111_043",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801111_044",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801111_045",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801111_046",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801111_047",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801111_048",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40001,
                },
                {
                    fadeIn = 0,
                    role = 40002,
                    fadePos = "center",
                    state = "jp"
                },
            }
        },
        {
            role = 0,
            say = "story_801111_049",
            gray = "none",
        },
        {
            role = 30008,
            say = "story_801111_050",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801111_051",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801111_052",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801111_053",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801111_054",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40002,
                },
                {
                    fadeIn = 0,
                    role = 40003,
                    fadePos = "center",
                    state = "jp"
                },
            }
        },
        {
            role = 30019,
            say = "story_801111_055",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40003,
                },
                {
                    fadeIn = 0,
                    role = 40004,
                    fadePos = "center",
                    state = "jp"
                },
            }
        },
        {
            role = 0,
            say = "story_801111_056",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801111_057",
            gray = "none",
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
                    role = 40004,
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
            role = 30019,
            say = "story_801111_058"
        },
        {
            role = 0,
            say = "story_801111_059"
        },
        {
            role = 30019,
            say = "story_801111_060"
        },
        {
            role = 30001,
            say = "story_801111_061"
        },
        {
            role = 0,
            say = "story_801111_062"
        },
        {
            role = 0,
            say = "story_801111_063"
        },
        {
            role = 0,
            say = "story_801111_064"
        },
        {
            role = 0,
            say = "story_801111_065"
        },
        {
            role = 0,
            say = "story_801111_066"
        },
        {
            role = 0,
            say = "story_801111_067"
        },
        {
            role = 30019,
            say = "story_801111_068"
        },
        {
            role = 0,
            say = "story_801111_069"
        },
        {
            role = 0,
            say = "story_801111_070"
        },
        {
            role = 0,
            say = "story_801111_071"
        },
        {
            role = 0,
            say = "story_801111_072"
        },
        {
            role = 0,
            say = "story_801111_073"
        },
        {
            role = 0,
            say = "story_801111_074"
        },
        {
            role = 0,
            say = "story_801111_075"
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