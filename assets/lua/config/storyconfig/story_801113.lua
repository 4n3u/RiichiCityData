return {
    title = "story_801113_title",
    desc = "story_801113_desc",
    chapter_id = "801113",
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
        [30019] = {
            role_id = 30019,
            model = 0,
            name = "story_role_name_801119",
            sex = 2
        },
        [30013] = {
            role_id = 30013,
            model = 0,
            name = "story_role_name_801113",
            sex = 2
        },
        [30014] = {
            role_id = 30014,
            model = 0,
            name = "story_role_name_801114",
            sex = 2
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
    },

    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    scene = "bg_ak_6_1",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "amb_rain_1",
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
                {
                    fadeIn = 0.5,
                    role = 30031,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_801113_001",
            gray = "none",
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
            say = "story_801113_002",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801113_003",
            gray = "none"
        },
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 2
                },
                {
                    fadeOut = 0.3,
                    role = 30031
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_ak_2_2",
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
            say = "story_801113_004"
        },
        {
            role = 0,
            say = "story_801113_005"
        },
        {
            role = 0,
            say = "story_801113_006"
        },
        {
            role = 0,
            say = "story_801113_007"
        },
        {
            role = 0,
            say = "story_801113_008"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30031,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801113_009"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30031,
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801113_010"
        },
        {
            role = 0,
            say = "story_801113_011"
        },
        {
            role = 0,
            say = "story_801113_012"
        },
        {
            role = 0,
            say = "story_801113_013"
        },
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 1.5
                },
                {
                    delay = 1.5
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "center",
                    state = "angry"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30001,
            say = "story_801113_014"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801113_015"
        },
        {
            role = 30013,
            say = "story_801113_016"
        },
        {
            role = 0,
            say = "story_801113_017"
        },
        {
            role = 30014,
            say = "story_801113_018",
            commends = {
                {
                    roleVoice = "b01",
                    role = 20008
                }
            }
        },
        {
            role = 0,
            say = "story_801113_019"
        },
        {
            commends = {
                {
                    scene = "bg_ak_6_1",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_801113_020"
        },
        {
            role = 0,
            say = "story_801113_021"
        },
        {
            role = 0,
            say = "story_801113_022"
        },
        {
            role = 0,
            say = "story_801113_023"
        },
        {
            role = 0,
            say = "story_801113_024"
        },
        {
            role = 0,
            say = "story_801113_025"
        },
        {
            role = 0,
            say = "story_801113_026"
        },
        {
            role = 0,
            say = "story_801113_027"
        },
        {
            role = 0,
            say = "story_801113_028"
        },
        {
            role = 0,
            say = "story_801113_029"
        },
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_801113_030"
        },
        {
            role = 0,
            say = "story_801113_031"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30032,
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801113_032",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801113_033",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801113_034",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801113_035",
            gray = "none"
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
            say = "story_801113_036"
        },
        {
            role = 0,
            say = "story_801113_037"
        },
        {
            role = 0,
            say = "story_801113_038"
        },
        {
            commends = {
                {
                    scene = "bg_ak_8",
                    transition = "blur",
                    time = 1
                },
            }
        },
        {
            role = 0,
            say = "story_801113_039"
        },
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 3
                },
                {
                    fadeIn = 0.3,
                    role = 30031,
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801113_040"
        },
        {
            role = 0,
            say = "story_801113_041"
        },
        {
            role = 0,
            say = "story_801113_042"
        },
        {
            role = 0,
            say = "story_801113_043"
        },
        {
            role = 0,
            say = "story_801113_044"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30031
                },
                {
                    delay = 0.3
                },
                {
                    scene = "bg_ak_6_1",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_801113_045"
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
