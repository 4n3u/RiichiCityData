return {
    title = "story_800819_title",
    desc = "story_800819_desc",
    chapter_id = "800819",
    chapter_unlock = "story_800819_unlock",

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
        -- 牧濑红莉栖
        [10037] = {
            role_id = 10037,
            sex = 1,
            scale = {x = 0.91,y = 0.91},
            offset = {x = -150, y = -60}
        },
        -- 椎名真由理
        [10038] = {
            role_id = 10038,
            sex = 1,
            scale = {x = 0.88,y = 0.88},
            offset = {x = -110, y = -90}
        },
        -- 铃羽
        [41004] = {
            role_id = 41001,
            sex = 1,
            name = "story_role_name_800809"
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
                -- mark：卧室
                {
                    scene = "bg_staircase",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0,
                    role = 20007,
                    fadePos = "left_4",
                    state = "however"
                },
                {
                    move = "left_3",
                    role = 20007,
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 20007,
            say = "story_800819_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "bgm_question",
                    time = 2
                }
            }
        },
        {
            role = 20007,
            say = "story_800819_002"
        },
        {
            commends = {
                {
                    move = "left_2",
                    role = 20007,
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 20007,
            say = "story_800819_003"
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 20007,
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 20007,
            say = "story_800819_004"
        },
        {
            role = 20007,
            say = "story_800819_005"
        },
        {
            commends = {
                {
                    move = "left_2",
                    role = 20007,
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 20007,
            say = "story_800819_006"
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 20007,
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10001,
            say = "story_800819_007"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10001,
                    fadePos = "right_4",
                    state = "YANSU"
                },
                {
                    move = "right_1",
                    role = 10001,
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 20007,
            say = "story_800819_008",
            state = "angry",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 41007,
            say = "story_800819_009"
        },
        {
            role = 41008,
            say = "story_800819_010"
        },
        {
            role = 20007,
            say = "story_800819_011"
        },
        {
            role = 10001,
            say = "story_800819_012"
        },
        {
            role = 20007,
            say = "story_800819_013"
        },
        {
            role = 10001,
            say = "story_800819_014"
        },
        {
            role = 20007,
            say = "story_800819_015"
        },
        {
            role = 10001,
            say = "story_800819_016"
        },
        {
            role = 20007,
            say = "story_800819_017",
            commends = {
                {
                    pauseBgm = true,
                    time = 0
                }
            }
        },
        -- 穿越特效
        {
            commends = {
                {
                    soundEffect = "se_trip"
                },
                {
                    bgm = "amb_tinnitus",
                    time = 1
                },
                {
                    scene = "white",
                    transition = "white",
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    scene = "bg_bedroom",
                    transition = "blur",
                    time = 0.5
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
                    state = "YANSU"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 20007,
            say = "story_800819_018"
        },
        {
            role = 20007,
            say = "story_800819_019"
        },
        {
            role = 20007,
            say = "story_800819_020"
        },
        {
            role = 10001,
            say = "story_800819_021"
        },
        {
            role = 10001,
            say = "story_800819_022"
        },
        {
            role = 10001,
            say = "story_800819_023",
            state = "angry"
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