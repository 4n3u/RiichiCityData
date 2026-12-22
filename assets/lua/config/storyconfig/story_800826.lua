return {
    title = "story_800826_title",
    desc = "story_800826_desc",
    chapter_id = "800826",
    chapter_unlock = "story_800826_unlock",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        -- 旁白
        [0] = {
            role_id = 0,
            sex = 2
        },
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 0.85, y = 0.85},
            offset = {x = -110, y = -50}
        },
        -- 东方
        [10003] = {
            role_id = 10003,
            name = "role_name_10003",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -20, y = -90}
        },
        -- 榎宫澪
        [10016] = {
            role_id = 10016,
            name = "role_name_10016",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -150, y = -95}
        },
        -- 阿万音铃羽
        [10039] = {
            role_id = 10039,
            name = "role_name_10039",
            sex = 1,
            scale = {x = 0.90,y = 0.90},
            offset = {x = -190, y = -45}
        },
        -- 冈部伦太郎
        [20007] = {
            role_id = 20007,
            sex = 2,
            scale = {x = 0.83,y = 0.83},
            offset = {x = -180, y = 0}
        },
        -- 冈部伦太郎
        [2000701] = {
            role_id = 20007,
            sex = 2,
            custom = "npc_2000701",
            scale = {x = 0.78,y = 0.78},
            offset = {x = -60, y = -35}
        },
        -- 密涅瓦
        [30011] = {
            role_id = 30011,
            sex = 1,
            name = "story_role_name_30011",
        },
        -- 黑衣人ABC
        [41005] = {
            role_id = 41005,
            sex = 2,
            name = "story_role_name_41005",
            scale = {x = 1.04, y = 1.05},
            offset = {x = 0, y = -300},
            custom = "npc_41005"
        },
        [41006] = {
            role_id = 41006,
            sex = 2,
            name = "story_role_name_41006",
            scale = {x = 1.04, y = 1.05},
            offset = {x = 0, y = -300},
            custom = "npc_41005"
        },
        [41007] = {
            role_id = 41007,
            sex = 2,
            name = "story_role_name_41007",
            scale = {x = 1.04, y = 1.05},
            offset = {x = 0, y = -300},
            custom = "npc_41005"
        },
        [41008] = {
            role_id = 41008,
            sex = 2,
            name = "story_role_name_41008",
            scale = {x = 1.04, y = 1.05},
            offset = {x = 0, y = -300},
            custom = "npc_41005"
        },
        -- 广播
        [99999] = {
            role_id = 0,
            sex = 2,
            name = "story_role_name_300104"
        },
    },
    StoryStart = {
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                -- mark：密涅瓦
                {
                    scene = "cg_300101_3",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "YANSU"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_800826_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "BGM_SG_GateOfSteiner",
                    time = 2
                }
            }
        },
        {
            role = 10001,
            say = "story_800826_002"
        },
        {
            role = 30011,
            say = "story_800826_003"
        },
        {
            role = 10001,
            say = "story_800826_004",
            state = "angry",
            bubble = "surprise",
        },
        {
            role = 30011,
            say = "story_800826_005"
        },
        {
            role = 10001,
            say = "story_800826_006",
        },
        {
            role = 30011,
            say = "story_800826_007"
        },
        {
            role = 10001,
            say = "story_800826_008",
            state = "YANSU"
        },
        {
            role = 30011,
            say = "story_800826_009"
        },
        {
            role = 30011,
            say = "story_800826_010"
        },
        {
            role = 30011,
            say = "story_800826_011"
        },
        {
            role = 10001,
            say = "story_800826_012"
        },
        {
            role = 10001,
            say = "story_800826_013",
            state = "angry"
        },
        {
            role = 30011,
            say = "story_800826_014"
        },
        {
            role = 10001,
            say = "story_800826_015",
            state = "YANSU"
        },
        {
            role = 30011,
            say = "story_800826_016"
        },
        {
            role = 30011,
            say = "story_800826_017"
        },
        {
            role = 10001,
            say = "story_800826_018",
            state = "normal"
        },
        {
            role = 10001,
            say = "story_800826_019"
        },
        {
            role = 30011,
            say = "story_800826_020"
        },
        {
            role = 10001,
            say = "story_800826_021",
            state = "shy"
        },
        {
            role = 10001,
            say = "story_800826_022"
        },
        {
            role = 30011,
            say = "story_800826_023"
        },
        {
            role = 30011,
            say = "story_800826_024"
        },
        {
            role = 30011,
            say = "story_800826_025"
        },
        {
            role = 30011,
            say = "story_800826_026"
        },
        {
            role = 30011,
            say = "story_800826_027"
        },
        {
            role = 10001,
            say = "story_800826_028",
            state = "YANSU",
            commends = {
                {
                    action = "shake",
                    role = 10001,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 10001,
            say = "story_800826_029"
        },
        {
            role = 10001,
            say = "story_800826_030"
        },
        {
            role = 30011,
            say = "story_800826_031"
        },
        {
            role = 30011,
            say = "story_800826_032"
        },
        {
            role = 30011,
            say = "story_800826_033"
        },
        {
            role = 30011,
            say = "story_800826_034"
        },
        {
            role = 30011,
            say = "story_800826_035"
        },
        {
            role = 10001,
            say = "story_800826_036",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800826_037"
        },
        {
            role = 30011,
            say = "story_800826_038"
        },
        {
            role = 10001,
            say = "story_800826_039",
            state = "YANSU",
            bubble = "angry",
        },
        {
            role = 10001,
            say = "story_800826_040"
        },
        {
            role = 30011,
            say = "story_800826_041"
        },
        {
            role = 30011,
            say = "story_800826_042"
        },
        {
            role = 30011,
            say = "story_800826_043"
        },
        {
            role = 10001,
            say = "story_800826_044"
        },
        {
            commends = {
                {
                    soundEffect = "se_footstep"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 41005,
            say = "story_800826_045"
        },
        {
            role = 10001,
            say = "story_800826_046",
            state = "angry"
        },
        {
            role = 30011,
            say = "story_800826_047",
        },
        {
            role = 10001,
            say = "story_800826_048",
            state = "YANSU"
        },
        {
            role = 30011,
            say = "story_800826_049"
        },
        {
            role = 30011,
            say = "story_800826_050"
        },
        {
            role = 30011,
            say = "story_800826_051"
        },
        {
            role = 41005,
            say = "story_800826_052"
        },
        {
            role = 30011,
            say = "story_800826_053"
        },
        {
            role = 10001,
            say = "story_800826_054",
        },
        {
            role = 10001,
            say = "story_800826_055",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800826_056"
        },
        {
            role = 10001,
            say = "story_800826_057",
            state = "YANSU"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 41005,
                    fadePos = "left_4"
                },
                {
                    fadeIn = 0,
                    role = 41006,
                    fadePos = "right_4"
                },
                {
                    move = "left_1",
                    role = 41005,
                    time = 0.5
                },
                {
                    move = "right_1",
                    role = 41006,
                    time = 0.5
                },
                {
                    delay = 0.7
                },
                {
                    soundEffect = "se_hit"
                },
                {
                    scene = "cg_800826_1",
                    transition = "blur",
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800826_058"
        },
        {
            role = 0,
            say = "story_800826_059"
        },
        {
            role = 10001,
            say = "story_800826_060"
        },
        {
            role = 41005,
            say = "story_800826_061"
        },
        {
            role = 10001,
            say = "story_800826_062"
        },
        {
            role = 41005,
            say = "story_800826_063"
        },
        {
            role = 41005,
            say = "story_800826_064"
        },
        {
            role = 30011,
            say = "story_800826_065"
        },
        {
            role = 10001,
            say = "story_800826_066",
        },
        {
            role = 10001,
            say = "story_800826_067"
        },
        {
            role = 41005,
            say = "story_800826_068"
        },
        {
            commends = {
                {
                    scene = "cg_800826_2",
                    transition = "blur",
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10001,
            say = "story_800826_069"
        },
        {
            role = 30011,
            say = "story_800826_070"
        },
        {
            role = 10001,
            say = "story_800826_071"
        },
        {
            role = 10001,
            say = "story_800826_072"
        },
        {
            role = 10001,
            say = "story_800826_073"
        },
        {
            role = 30011,
            say = "story_800826_074"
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