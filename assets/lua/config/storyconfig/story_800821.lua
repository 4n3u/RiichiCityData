return {
    title = "story_800821_title",
    desc = "story_800821_desc",
    chapter_id = "800821",
    chapter_unlock = "story_800821_unlock",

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
        -- 应援型DORADORA
        [30009] = {
            role_id = 30009,
            name = "story_role_name_6",
            sex = 1,
            custom = "npc_30009",
            scale = {x = 0.75, y = 0.75},
            offset = {x = -100, y = 40}
        },
        -- 铃羽
        [41004] = {
            role_id = 41004,
            sex = 1,
            name = "story_role_name_0",
            scale = {x = 1.00, y = 1.00},
            offset = {x = 160, y = -320},
            custom = "npc_41004"
        },
        -- 铃羽
        [99999] = {
            role_id = 99999,
            sex = 1,
            name = "story_role_name_0",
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
                    uiDisplay = true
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
                    role = 30009,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30009,
            say = "story_800821_001",
            commends = {
                {
                    action = "shake",
                    role = 30009,
                    time = 0.3,
                    count = 10
                },
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "bgm_transformer_card_battle_1",
                    time = 2
                }
            }
        },
        {
            role = 30009,
            say = "story_800821_002"
        },
        {
            role = 30009,
            say = "story_800821_003"
        },
        {
            commends = {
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
                    delay = 0.7
                }
            }
        },
        {
            role = 20007,
            say = "story_800821_004"
        },
        {
            role = 10001,
            say = "story_800821_005"
        },
        {
            role = 10001,
            say = "story_800821_006"
        },
        -- 回忆
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30009
                },
                {
                    fadeOut = 0.3,
                    role = 20007
                },
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    scene = "bg_staircase",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 0.5
                },
                {
                    filter = "white",
                    layer = "forward",
                    time = 0.5,
                    color = { 240, 135, 25, 0.2 }
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_800821_007"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 99999,
                    fadePos = "right_4"
                },
                {
                    fadeIn = 0,
                    role = 10001,
                    fadePos = "left_4"
                },
                {
                    move = "right_4",
                    role = 10001,
                    time = 2,
                    effect = "run"
                },
                {
                    delay = 2.5
                },
                {
                    fadeOut = 0,
                    role = 10001
                },
                {
                    fadeIn = 0,
                    role = 10001,
                    fadePos = "left_4"
                },
                {
                    move = "left_3",
                    role = 10001,
                    time = 0.5
                },
                {
                    delay = 2
                },
                {
                    move = "center",
                    role = 10001,
                    time = 1,
                    state = "YANSU"
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_800821_008"
        },
        {
            role = 10001,
            say = "story_800821_009"
        },
        {
            role = 10001,
            say = "story_800821_010"
        },
        {
            role = 10001,
            say = "story_800821_011",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 41004,
                    fadePos = "right_4"
                },
                {
                    move = "center",
                    role = 41004,
                    time = 0.5
                },
                {
                    delay = 0.5
                },
                {
                    soundEffect = "se_hit"
                },
                {
                    action = "shake",
                    role = 10001,
                    time = 0.3,
                    count = 10
                },
                {
                    role = 10001,
                    state = "however"
                },
                {
                    delay = 0.2
                }
            }
        },
        {
            role = 0,
            say = "story_800821_012",
        },
        {
            role = 10001,
            say = "story_800821_013"
        },
        {
            role = 10001,
            say = "story_800821_014"
        },
        {
            role = 99999,
            say = "story_800821_015"
        },
        {
            role = 10001,
            say = "story_800821_016",
            state = "YANSU"
        },
        {
            role = 99999,
            say = "story_800821_017"
        },
        {
            role = 99999,
            say = "story_800821_018"
        },
        {
            role = 10001,
            say = "story_800821_019"
        },
        {
            role = 99999,
            say = "story_800821_020"
        },
        {
            role = 99999,
            say = "story_800821_021"
        },
        {
            role = 10001,
            say = "story_800821_022",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 0,
            say = "story_800821_023"
        },
        {
            role = 99999,
            say = "story_800821_024"
        },
        {
            role = 99999,
            say = "story_800821_025"
        },
        {
            role = 99999,
            say = "story_800821_026"
        },
        {
            role = 99999,
            say = "story_800821_027"
        },
        {
            role = 10001,
            say = "story_800821_028"
        },
        {
            role = 99999,
            say = "story_800821_029"
        },
        {
            role = 0,
            say = "story_800821_030",
            commends = {
                {
                    move = "right_1",
                    role = 41004,
                    time = 0.5
                }
            }
        },
        {
            role = 99999,
            say = "story_800821_031"
        },
        {
            role = 10001,
            say = "story_800821_032"
        },
        {
            role = 10001,
            say = "story_800821_033"
        },
        {
            role = 99999,
            say = "story_800821_034"
        },
        {
            role = 99999,
            say = "story_800821_035"
        },
        {
            role = 99999,
            say = "story_800821_036"
        },
        {
            role = 99999,
            say = "story_800821_037"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 41004,
                    time = 0.5
                },
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    delay = 0.3
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "dr_prologue_bg02",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800821_038",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 10001,
            say = "story_800821_039"
        },
        {
            role = 10001,
            say = "story_800821_040"
        },
        {
            role = 10001,
            say = "story_800821_041"
        },
        {
            role = 10001,
            say = "story_800821_042"
        },
        {
            role = 10001,
            say = "story_800821_043"
        },
        {
            commends = {
                {
                    soundEffect = "se_car_drift"
                },
                {
                    delay = 1.3
                },
                {
                    soundEffect = "se_car_impact"
                },
                {
                    role = 10001,
                    state = "however",
                    bubble = "shock"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10001,
            say = "story_800821_044"
        },
        {
            role = 10001,
            say = "story_800821_045"
        },
        {
            role = 10001,
            say = "story_800821_046",
            state = "YANSU"
        },
        {
            role = 0,
            say = "story_800821_047"
        },
        {
            role = 0,
            say = "story_800821_048"
        },
        {
            role = 10001,
            say = "story_800821_049",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 10001,
            say = "story_800821_050"
        },
        {
            role = 10001,
            say = "story_800821_051"
        },
        {
            role = 10001,
            say = "story_800821_052"
        },
        {
            role = 41005,
            say = "story_800821_053"
        },
        {
            role = 10001,
            say = "story_800821_054"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 10001,
                    time = 0.5
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 0,
                    role = 41005,
                    fadePos = "left_4"
                },
                {
                    move = "right_1",
                    role = 41005,
                    time = 0.5
                },
                {
                    fadeIn = 0,
                    role = 41006,
                    fadePos = "left_4"
                },
                {
                    move = "left_1",
                    role = 41006,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 41005,
            say = "story_800821_055"
        },
        {
            role = 41006,
            say = "story_800821_056"
        },
        {
            role = 0,
            say = "story_800821_057"
        },
        -- 回忆结束
        {
            commends = {
                {
                    scene = "bg_alley",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 0.5
                },
                {
                    filter = "",
                    time = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "right_1",
                    state = "YANSU"
                },
                {
                    fadeIn = 0.3,
                    role = 20007,
                    fadePos = "left_1",
                    state = "angry"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800821_058"
        },
        {
            role = 10001,
            say = "story_800821_059"
        },
        {
            role = 10001,
            say = "story_800821_060"
        },
        {
            role = 10001,
            say = "story_800821_061"
        },
        {
            role = 10001,
            say = "story_800821_062"
        },
        {
            role = 10001,
            say = "story_800821_063"
        },
        {
            role = 20007,
            say = "story_800821_064"
        },
        {
            role = 20007,
            say = "story_800821_065"
        },
        {
            role = 30009,
            say = "story_800821_066"
        },
        {
            role = 10001,
            say = "story_800821_067"
        },
        {
            role = 10001,
            say = "story_800821_068"
        },
        {
            role = 20007,
            say = "story_800821_069"
        },
        {
            role = 20007,
            say = "story_800821_070"
        },
        {
            role = 20007,
            say = "story_800821_071",
            state = "shy"
        },
        {
            role = 20007,
            say = "story_800821_072"
        },
        {
            role = 30009,
            say = "story_800821_073"
        },
        {
            role = 30009,
            say = "story_800821_074"
        },
        {
            role = 30009,
            say = "story_800821_075"
        },
        {
            role = 10001,
            say = "story_800821_076",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 20007,
            say = "story_800821_077",
            state = "angry"
        },
        {
            role = 41005,
            say = "story_800821_078"
        },
        {
            role = 20007,
            say = "story_800821_079"
        },
        {
            role = 10001,
            say = "story_800821_080",
            state = "YANSU"
        },
        {
            role = 10001,
            say = "story_800821_081"
        },
        {
            role = 20007,
            say = "story_800821_082"
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 20007,
                    time = 0.5,
                },
                {
                    move = "left_4",
                    role = 10001,
                    time = 0.7
                },
                {
                    delay = 1
                },
                {
                    fadeOut = 0,
                    role = 20007
                },
                {
                    fadeOut = 0,
                    role = 10001
                },
                {
                    fadeIn = 0,
                    role = 41005,
                    fadePos = "right_4"
                },
                {
                    move = "center",
                    role = 41005,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 41005,
            say = "story_800821_083"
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
                    role = 41005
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