return {
    title = "story_801115_title",
    desc = "story_801115_desc",
    chapter_id = "801115",
    Controller = "AKCtrl",
    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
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
        [30017] = {
            role_id = 30017,
            model = 0,
            name = "story_role_name_801117",
            sex = 2,
            custom = "npc_30004"
        },
        [30018] = {
            role_id = 30018,
            model = 0,
            name = "story_role_name_801118",
            sex = 2
        },
        [30019] = {
            role_id = 30019,
            model = 0,
            name = "story_role_name_801119",
            sex = 2
        },
        [30021] = {
            role_id = 30021,
            model = 0,
            name = "story_role_name_801121",
            sex = 2
        },
    },

    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    scene = "bg_ak_1_1",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "amb_wind",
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
            say = "story_801115_001",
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
                    role = 30017,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801115_002"
        },
        {
            role = 0,
            say = "story_801115_003"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30004,
                    fadePos = "left_4",
                    state = "angry"
                },
                {
                    move = "left_1",
                    role = 30004,
                    time = 0.7
                },
                {
                    move = "right_1",
                    role = 30017,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 30004,
            say = "story_801115_004"
        },
        {
            role = 30017,
            say = "story_801115_005"
        },
        {
            role = 30004,
            say = "story_801115_006"
        },
        {
            role = 30004,
            say = "story_801115_007"
        },
        {
            role = 30017,
            say = "story_801115_008"
        },
        {
            role = 30017,
            say = "story_801115_009"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 30017,
                    time = 0.5
                },
                {
                    move = "center",
                    role = 30004,
                    time = 0.5
                },
                {
                    delay = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 30017,
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801115_010"
        },
        {
            role = 30004,
            say = "story_801115_011",
            state = "however"
        },
        {
            role = 30021,
            say = "story_801115_012"
        },
        {
            role = 30021,
            say = "story_801115_013"
        },
        {
            role = 30004,
            say = "story_801115_014",
            state = "normal"
        },
        {
            role = 30021,
            say = "story_801115_015"
        },
        {
            role = 0,
            say = "story_801115_016"
        },
        {
            role = 0,
            say = "story_801115_017"
        },
        {
            role = 0,
            say = "story_801115_018"
        },
        {
            role = 0,
            say = "story_801115_019"
        },
        {
            role = 0,
            say = "story_801115_020"
        },
        {
            role = 30021,
            say = "story_801115_021"
        },
        {
            role = 30021,
            say = "story_801115_022"
        },
        {
            role = 0,
            say = "story_801115_023"
        },
        {
            role = 30004,
            say = "story_801115_024"
        },
        {
            role = 30021,
            say = "story_801115_025"
        },
        {
            role = 0,
            say = "story_801115_026"
        },
        {
            role = 0,
            say = "story_801115_027"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30004,
                },
                {
                    delay = 0.5
                },
                {
                    scene = "bg_ak_7_2",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            role = 0,
            say = "story_801115_028"
        },
        {
            role = 0,
            say = "story_801115_029"
        },
        {
            role = 0,
            say = "story_801115_030"
        },
        {
            commends = {
                {
                    scene = "bg_ak_1_1",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.3,
                    role = 30004,
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801115_031"
        },
        {
            role = 30021,
            say = "story_801115_032"
        },
        {
            role = 0,
            say = "story_801115_033"
        },
        {
            role = 0,
            say = "story_801115_034"
        },
        {
            role = 30018,
            say = "story_801115_035"
        },
        {
            role = 30018,
            say = "story_801115_036"
        },
        {
            role = 30004,
            say = "story_801115_037",
            state = "happy"
        },
        {
            role = 0,
            say = "story_801115_038"
        },
        {
            role = 0,
            say = "story_801115_039"
        },
        {
            role = 0,
            say = "story_801115_040"
        },
        {
            role = 0,
            say = "story_801115_041"
        },
        {
            role = 30021,
            say = "story_801115_042"
        },
        {
            role = 30004,
            say = "story_801115_043",
            state = "however"
        },
        {
            role = 30021,
            say = "story_801115_044"
        },
        {
            role = 30021,
            say = "story_801115_045"
        },
        {
            role = 30004,
            say = "story_801115_046"
        },
        {
            role = 0,
            say = "story_801115_047"
        },
        {
            role = 0,
            say = "story_801115_048"
        },
        {
            role = 0,
            say = "story_801115_049"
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
                    role = 30004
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
