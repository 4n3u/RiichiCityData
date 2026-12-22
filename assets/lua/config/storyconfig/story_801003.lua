return {
    title = "story_801003_title",
    desc = "story_801003_desc",
    chapter_id = "801003",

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
        -- 巫女1
        [30004] = {
            role_id = 30004,
            name = "story_role_name_801001",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 0, y = -100},
            custom = "3rd_npc_1"
        },
        -- 巫女2
        [30005] = {
            role_id = 30005,
            name = "story_role_name_801002",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 40, y = -80},
            custom = "3rd_npc_2"
        },
        -- 影之狐
        [30006] = {
            role_id = 30006,
            name = "story_role_name_801003",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -30, y = 0},
            custom = "3rd_monster_4"
        },
        -- 影之狐
        [3000601] = {
            role_id = 30006,
            name = "story_role_name_801003",
            sex = 1,
            scale = {x = 2,y = 2},
            offset = {x = -30, y = -350},
            custom = "3rd_monster_4"
        },
        -- 圣物
        [40002] = {
            role_id = 40002,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 0, y = 0},
            custom = "3rd_item_2"
        },
    },

    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_8010_5",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_forset_fireworksSE",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801003_001",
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
                    fadeIn = 0.5,
                    role = 30004,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.5,
                    role = 30005,
                    fadePos = "right_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_801003_002"
        },
        {
            role = 30004,
            say = "story_801003_003"
        },
        {
            role = 30004,
            say = "story_801003_004"
        },
        {
            role = 30005,
            say = "story_801003_005",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 30005,
            say = "story_801003_006"
        },
        {
            role = 30005,
            say = "story_801003_007"
        },
        {
            role = 30004,
            say = "story_801003_008"
        },
        {
            role = 30004,
            say = "story_801003_009"
        },
        {
            role = 30005,
            say = "story_801003_010",
            fontSize = 24,
        },
        {
            role = 30005,
            say = "story_801003_011",
            fontSize = 36,
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 30006,
                    fadePos = "center"
                },
                {
                    move = "left_2",
                    role = 30004,
                    time = 0.5
                },
                {
                    move = "right_2",
                    role = 30005,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30006,
            say = "story_801003_012"
        },
        {
            role = 30005,
            say = "story_801003_013"
        },
        {
            role = 30004,
            say = "story_801003_014"
        },
        {
            role = 30005,
            say = "story_801003_015"
        },
        {
            role = 30005,
            say = "story_801003_016"
        },
        {
            commends = {
                {
                    soundEffect = "se_fireworks_1",
                },
                {
                    delay = 2.2
                },
                {
                    filter = "white",
                    color = {255,255,255,0.5},
                    time = 0.3,
                    layer = "forward"
                },
                {
                    delay = 0.5
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            role = 30006,
            say = "story_801003_017"
        },
        {
            role = 30005,
            say = "story_801003_018"
        },
        {
            role = 30004,
            say = "story_801003_019"
        },
        {
            role = 30006,
            say = "story_801003_020"
        },
        {
            commends = {
                {
                    move = "center_down",
                    role = 30006,
                    time = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 30006
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 3000601,
                    fadePos = "center_down",
                },
                {
                    move = "center",
                    role = 3000601,
                    time = 0.3
                },
                {
                    delay = 0.5
                },
                {
                    scene = "",
                    time = 0.3,
                    transition = "black"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30005,
            say = "story_801003_022"
        },
        {
            role = 30004,
            say = "story_801003_023"
        },
        {
            role = 30006,
            say = "story_801003_024"
        },
        {
            role = 30006,
            say = "story_801003_025"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 40002,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                },
            }
        },
        {
            role = 30006,
            say = "story_801003_026",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40002,
                },
                {
                    delay = 0.5
                },
                {
                    scene = "bg_8010_5",
                    transition = "blur",
                    time = 1
                },
                {
                    fadeIn = 1,
                    role = 30006,
                    fadePos = "center"
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 30006,
            say = "story_801003_027"
        },
        {
            commends = {
                {
                    delay = 0.5
                },
                {
                    soundEffect = "se_sword_break"
                },
                {
                    delay = 1
                },
            }
        },
        {
            role = 30006,
            say = "story_801003_028"
        },
        {
            role = 30006,
            say = "story_801003_029"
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
    }
}