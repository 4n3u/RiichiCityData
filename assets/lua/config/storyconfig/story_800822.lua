return {
    title = "story_800822_title",
    desc = "story_800822_desc",
    chapter_id = "800822",
    chapter_unlock = "story_800822_unlock",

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
        -- 榎宫澪
        [10016] = {
            role_id = 10016,
            name = "role_name_10016",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -150, y = -95}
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
        -- 铃羽
        [41004] = {
            role_id = 41004,
            sex = 1,
            name = "story_role_name_0",
            scale = {x = 1.04, y = 1.05},
            offset = {x = 0, y = -300},
            custom = "npc_41004"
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
                -- mark：小巷子
                {
                    scene = "bg_alley",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "left_1",
                    state = "angry"
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "right_1",
                    state = "angry"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20007,
            say = "story_800822_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "BGM_SG_NetworkBattle",
                    time = 2
                }
            }
        },
        {
            role = 10001,
            say = "story_800822_002"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20007
                },
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 41006,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 41006,
            say = "story_800822_003"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 41006
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "right_1",
                    state = "YANSU"
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "left_1"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800822_004"
        },
        {
            role = 10001,
            say = "story_800822_005"
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 10001,
                    time = 0.7
                },
                {
                    delay = 0.3
                },
                {
                    move = "left_4",
                    role = 20007,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_800822_006"
        },
        {
            commends = {
                {
                    scene = "black",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_alley",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0,
                    role = 10001,
                    fadePos = "right_4"
                },
                {
                    fadeIn = 0,
                    role = 20007,
                    fadePos = "right_4"
                },
                {
                    move = "left_1",
                    role = 20007,
                    time = 0.5
                },
                {
                    move = "right_1",
                    role = 10001,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800822_007"
        },
        {
            role = 10001,
            say = "story_800822_008"
        },
        {
            role = 10001,
            say = "story_800822_009"
        },
        {
            role = 20007,
            say = "story_800822_010"
        },
        {
            role = 10001,
            say = "story_800822_011"
        },
        {
            role = 10016,
            say = "story_800822_012",
            sayRoleName = "story_role_name_0"
        },
        {
            role = 10001,
            say = "story_800822_013"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10016,
                    fadePos = "center"
                },
                {
                    move = "left_2",
                    role = 20007,
                    time = 0.5
                },
                {
                    move = "right_2",
                    role = 10001,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10016,
            say = "story_800822_014",
            sayRoleName = "role_name_10016"
        },
        {
            role = 10001,
            say = "story_800822_015"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    fadeOut = 0.3,
                    role = 20007
                },
                {
                    fadeOut = 0.3,
                    role = 10016
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 41005,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.3,
                    role = 41006,
                    fadePos = "right_1"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 41005,
            say = "story_800822_016"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 41005
                },
                {
                    fadeOut = 0.3,
                    role = 41006
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "right_2",
                    state = "angry"
                },
                {
                    fadeIn = 0.3,
                    role = 10016,
                    fadePos = "center"
                },
                {
                    fadeIn = 0.3,
                    role = 20007,
                    fadePos = "left_2"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 10016,
            say = "story_800822_017"
        },
        {
            role = 20007,
            say = "story_800822_018"
        },
        {
            role = 10001,
            say = "story_800822_019"
        },
        {
            role = 10001,
            say = "story_800822_020"
        },
        {
            role = 10001,
            say = "story_800822_021"
        },
        {
            role = 10016,
            say = "story_800822_022"
        },
        {
            role = 0,
            say = "story_800822_023",
            commends = {
                {
                    soundEffect = "se_glock_keep"
                }
            }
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
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    fadeOut = 0.3,
                    role = 10016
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