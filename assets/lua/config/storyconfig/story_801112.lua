return {
    title = "story_801112_title",
    desc = "story_801112_desc",
    chapter_id = "801112",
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
        -- 赤木
        [30031] = {
            role_id = 30031,
            name = "story_role_name_801101",
            custom = "AK_role_30031",
            sex = 2,
        },
        -- 鹫巢
        [30032] = {
            role_id = 30032,
            name = "story_role_name_801102",
            custom = "AK_role_30032",
            sex = 2,
        },
        [30019] = {
            role_id = 30019,
            model = 0,
            name = "story_role_name_801119",
            sex = 2,
            custom = "npc_30007"
        },
        [30010] = {
            role_id = 30010,
            model = 0,
            name = "story_role_name_801110",
            sex = 2
        },
        [30011] = {
            role_id = 30011,
            model = 0,
            name = "story_role_name_801111",
            sex = 2
        },
        [30012] = {
            role_id = 30012,
            model = 0,
            name = "story_role_name_801112",
            sex = 2
        }
    },

    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    scene = "bg_ak_2_2",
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
            say = "story_801112_001",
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
            say = "story_801112_002"
        },
        {
            role = 0,
            say = "story_801112_003"
        },
        {
            role = 0,
            say = "story_801112_004"
        },
        {
            role = 0,
            say = "story_801112_005"
        },
        {
            role = 0,
            say = "story_801112_006"
        },
        {
            role = 0,
            say = "story_801112_007"
        },
        {
            role = 30010,
            say = "story_801112_008"
        },
        {
            role = 30010,
            say = "story_801112_009"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30019,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30019,
            say = "story_801112_010"
        },
        {
            role = 30010,
            say = "story_801112_011"
        },
        {
            role = 30019,
            say = "story_801112_012"
        },
        {
            role = 30010,
            say = "story_801112_013"
        },
        {
            role = 30010,
            say = "story_801112_014"
        },
        {
            role = 30019,
            say = "story_801112_015"
        },
        {
            role = 30019,
            say = "story_801112_016"
        },
        {
            role = 30011,
            say = "story_801112_017"
        },
        {
            role = 30012,
            say = "story_801112_018"
        },
        {
            role = 30010,
            say = "story_801112_019"
        },
        {
            role = 30019,
            say = "story_801112_020"
        },
        {
            role = 30019,
            say = "story_801112_021"
        },
        {
            role = 30010,
            say = "story_801112_022"
        },
        {
            role = 30011,
            say = "story_801112_023"
        },
        {
            role = 30012,
            say = "story_801112_024"
        },
        {
            role = 30011,
            say = "story_801112_025"
        },
        {
            role = 30010,
            say = "story_801112_026"
        },
        {
            role = 0,
            say = "story_801112_027"
        },
        {
            role = 0,
            say = "story_801112_028"
        },
        {
            role = 0,
            say = "story_801112_029"
        },
        {
            role = 30019,
            say = "story_801112_030"
        },
        {
            role = 30019,
            say = "story_801112_031"
        },
        {
            role = 30010,
            say = "story_801112_032"
        },
        {
            role = 30011,
            say = "story_801112_033"
        },
        {
            role = 30012,
            say = "story_801112_034"
        },
        {
            role = 30010,
            say = "story_801112_035"
        },
        {
            commends = {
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
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801112_036"
        },
        {
            role = 0,
            say = "story_801112_037"
        },
        {
            role = 0,
            say = "story_801112_038"
        },
        {
            role = 30001,
            say = "story_801112_039",
            commends = {
                {
                    roleVoice = "A01",
                    role = 20008
                }
            }
        },
        {
            role = 0,
            say = "story_801112_040"
        },
        {
            role = 0,
            say = "story_801112_041"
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
                    role = 30032,
                    state = "normal",
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801112_042"
        },
        {
            role = 0,
            say = "story_801112_043"
        },
        {
            role = 0,
            say = "story_801112_044"
        },
        {
            role = 0,
            say = "story_801112_045"
        },
        {
            role = 0,
            say = "story_801112_046"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30032
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801112_047"
        },
        {
            role = 0,
            say = "story_801112_048"
        },
        {
            role = 0,
            say = "story_801112_049"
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