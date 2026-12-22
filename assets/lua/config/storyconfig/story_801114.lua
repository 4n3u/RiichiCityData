return {
    title = "story_801114_title",
    desc = "story_801114_desc",
    chapter_id = "801114",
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
        [30015] = {
            role_id = 30015,
            model = 0,
            name = "story_role_name_801115",
            sex = 2
        },
        [30016] = {
            role_id = 30016,
            model = 0,
            name = "story_role_name_801116",
            sex = 2
        },
        [30020] = {
            role_id = 30020,
            model = 0,
            name = "story_role_name_801120",
            sex = 2
        },
        [40005] = {
            role_id = 40005,
            custom = "AK_match_05",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40006] = {
            role_id = 40006,
            custom = "AK_match_06",
            sex = 2,
            scale = { x = 1, y = 1 },
        },
        [40007] = {
            role_id = 40007,
            custom = "AK_match_07",
            sex = 2,
            scale = { x = 1, y = 1 },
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
                    scene = "bg_black",
                    transition = "blur",
                    time = 2
                },
                {
                    pauseBgm = true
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
                    role = 30033,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_001",
            commends = {
                {
                    roleVoice = "c01_old",
                    role = 20008
                },
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_002",
            commends = {
                {
                    roleVoice = "c02_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_003",
            commends = {
                {
                    roleVoice = "c03_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_004",
            commends = {
                {
                    roleVoice = "c04_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_005",
            commends = {
                {
                    roleVoice = "c05_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_006",
            commends = {
                {
                    roleVoice = "c06_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_007",
            commends = {
                {
                    roleVoice = "c07_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_008",
            commends = {
                {
                    roleVoice = "c08_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_009",
            commends = {
                {
                    roleVoice = "c09_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_010",
            commends = {
                {
                    roleVoice = "c10_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_011",
            commends = {
                {
                    roleVoice = "c11_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_012",
            commends = {
                {
                    roleVoice = "c12_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_013",
            commends = {
                {
                    roleVoice = "c13_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_014",
            commends = {
                {
                    roleVoice = "c14_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_015",
            commends = {
                {
                    roleVoice = "c15_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_016",
            commends = {
                {
                    roleVoice = "c16_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_017",
            commends = {
                {
                    roleVoice = "c17_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_018",
            commends = {
                {
                    roleVoice = "c18_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_019",
            commends = {
                {
                    roleVoice = "c19_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_020",
            commends = {
                {
                    roleVoice = "c20_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_021",
            commends = {
                {
                    roleVoice = "c21_old",
                    role = 20008
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_022",
            commends = {
                {
                    roleVoice = "c22_old",
                    role = 20008
                }
            }
        },
        -- 过渡
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30033,
                },
                {
                    delay = 1
                },
                {
                    scene = "bg_ak_2_3",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_think",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801114_023"
        },
        {
            role = 0,
            say = "story_801114_024"
        },
        {
            role = 0,
            say = "story_801114_025"
        },
        {
            role = 0,
            say = "story_801114_026"
        },
        {
            role = 0,
            say = "story_801114_027"
        },
        {
            role = 0,
            say = "story_801114_028"
        },
        {
            role = 0,
            say = "story_801114_029"
        },
        -- 过渡
        {
            commends = {
                {
                    filter = "bg_black",
                    color = {0,0,0,1},
                    time = 1.5,
                    layer = "forward"
                },
                {
                    delay = 2.5
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801114_030"
        },
        {
            role = 0,
            say = "story_801114_031"
        },
        {
            role = 0,
            say = "story_801114_032"
        },
        {
            role = 0,
            say = "story_801114_033"
        },
        {
            role = 0,
            say = "story_801114_034"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 40005,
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
            say = "story_801114_035",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801114_036",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801114_037",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801114_038",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801114_039",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801114_040",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801114_041",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801114_042",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40005,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30033,
                    fadePos = "center",
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 30033,
            say = "story_801114_043",
            commends = {
                {
                    roleVoice = "c23_old",
                    role = 20008
                }
            }
        },
        {
            role = 0,
            say = "story_801114_044"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30033
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 40005,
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
            say = "story_801114_045",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801114_046",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801114_047",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40005
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801114_048"
        },
        {
            role = 0,
            say = "story_801114_049"
        },
        {
            role = 0,
            say = "story_801114_050"
        },
        {
            role = 0,
            say = "story_801114_051"
        },
        {
            role = 0,
            say = "story_801114_052"
        },
        {
            role = 0,
            say = "story_801114_053"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 40005,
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
            say = "story_801114_054",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801114_055",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40005
                },
                {
                    fadeIn = 0,
                    role = 40006,
                    fadePos = "center",
                    state = "jp"
                }
            }
        },
        {
            role = 30015,
            say = "story_801114_056",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40006
                },
                {
                    fadeIn = 0,
                    role = 40007,
                    fadePos = "center",
                    state = "jp"
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40007
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801114_057"
        },
        {
            role = 0,
            say = "story_801114_058"
        },
        {
            role = 0,
            say = "story_801114_059"
        },
        -- 过渡
        {
            commends = {
                {
                    filter = "bg_black",
                    color = {0,0,0,1},
                    time = 1.5,
                    layer = "forward"
                },
                {
                    delay = 2.5
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 30016,
            say = "story_801114_060"
        },
        {
            role = 30016,
            say = "story_801114_061"
        },
        {
            role = 30020,
            say = "story_801114_062"
        },
        {
            role = 0,
            say = "story_801114_063"
        },
        {
            role = 0,
            say = "story_801114_064"
        },
        {
            role = 0,
            say = "story_801114_065",
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30033,
                    fadePos = "center"
                }
            }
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
