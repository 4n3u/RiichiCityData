return {
    title = "story_800825_title",
    desc = "story_800825_desc",
    chapter_id = "800825",
    chapter_unlock = "story_800825_unlock",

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
                -- mark：密涅瓦中心外围
                {
                    scene = "bg_minerva_around",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 30011,
            say = "story_800825_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "BGM_SG_HumamCommunity",
                    time = 2
                }
            }
        },
        {
            role = 30011,
            say = "story_800825_002"
        },
        {
            role = 30011,
            say = "story_800825_003"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_1",
                    state = "YANSU"
                },
                {
                    fadeIn = 0.5,
                    role = 10003,
                    fadePos = "right_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_800825_004"
        },
        {
            role = 10001,
            say = "story_800825_005"
        },
        {
            role = 10003,
            say = "story_800825_006"
        },
        {
            role = 10003,
            say = "story_800825_007"
        },
        {
            role = 10003,
            say = "story_800825_008"
        },
        {
            role = 10003,
            say = "story_800825_009"
        },
        {
            role = 10001,
            say = "story_800825_010",
            state = "angry"
        },
        {
            role = 10003,
            say = "story_800825_011"
        },
        {
            role = 10003,
            say = "story_800825_012",
            commends = {
                {
                    pauseBgm = true,
                    time = 0.3
                }
            }
        },
        {
            role = 10003,
            say = "story_800825_013"
        },
        -- 警报声
        {
            commends = {
                {
                    filter = "white",
                    color = {255,0,0,0.4},
                    layer = "back",
                    time = 1
                },
                {
                    bgm = "amb_alarm",
                    time = 1
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 10003,
            say = "story_800825_014",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                },
                {
                    role = 10001,
                    state = "YANSU"
                }
            }
        },
        {
            role = 30011,
            say = "story_800825_015"
        },
        -- 广播
        {
            role = 99999,
            say = "story_800825_016"
        },
        {
            role = 10001,
            say = "story_800825_017"
        },
        -- 对讲机
        {
            commends = {
                {
                    soundEffect = "se_intercom_put_through"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10039,
            say = "story_800825_018"
        },
        {
            role = 10001,
            say = "story_800825_019",
            state = "angry"
        },
        -- 对讲机
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    soundEffect = "se_intercom_put_through"
                },
                {
                    delay = 1
                },
                {
                    move = "center",
                    role = 10003,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10003,
            say = "story_800825_020"
        },
        {
            role = 10001,
            say = "story_800825_021",
            state = "angry"
        },
        {
            commends = {
                {
                    move = "left_2",
                    role = 10001,
                    time = 0.5
                },
                {
                    move = "left_1",
                    role = 10003,
                    time = 0.5
                },
                {
                    delay = 1
                },
                {
                    move = "left_1",
                    role = 10001,
                    time = 0.5
                },
                {
                    move = "left_2",
                    role = 10003,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_800825_022",
            commends = {
                {
                    soundEffect = "se_hit"
                },
                {
                    role = 10001,
                    state = "YANSU"
                },
                {
                    move = "left_3",
                    role = 10003,
                    time = 0.3,
                    effect = "run"
                },
                {
                    delay = 0.3
                },
                {
                    move = "center",
                    role = 10001,
                    time = 0.5
                },
                {
                    move = "left_2",
                    role = 10003,
                    time = 0.5
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10003,
            say = "story_800825_023",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 10001,
            say = "story_800825_024",
        },
        {
            role = 10003,
            say = "story_800825_025"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 20007,
                    fadePos = "right_4",
                    state = "angry"
                },
                {
                    move = "right_2",
                    role = 20007,
                    time = 0.5
                },
                {
                    bgm = "BGM_SG_NetworkBattle",
                    time = 2
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800825_026"
        },
        {
            role = 0,
            say = "story_800825_027",
            commends = {
                {
                    move = "left_4",
                    role = 10003,
                    time = 0.7
                },
                {
                    delay = 0.7
                },
                {
                    fadeOut = 0,
                    role = 10003
                },
            }
        },
        {
            role = 41005,
            say = "story_800825_028",
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    filter = "",
                    time = 0.5
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    fadeOut = 0.3,
                    role = 10003
                },
                {
                    fadeOut = 0.3,
                    role = 20007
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