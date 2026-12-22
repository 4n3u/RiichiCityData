return {
    title = "story_800824_title",
    desc = "story_800824_desc",
    chapter_id = "800824",
    chapter_unlock = "story_800824_unlock",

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
        [30003] = {
            role_id = 30003,
            sex = 1,
            name = "story_role_name_300105",
        }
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
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "right_2",
                    state = "YANSU"
                },
                {
                    fadeIn = 0.5,
                    role = 10039,
                    fadePos = "left_2",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_800824_001",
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
            role = 10001,
            say = "story_800824_002",
            state = "however"
        },
        {
            role = 20007,
            say = "story_800824_003",
        },
        {
            role = 10039,
            say = "story_800824_004",
            commends = {
                {
                    role = 10001,
                    state = "YANSU"
                }
            }
        },
        {
            role = 20007,
            say = "story_800824_005",
            state = "angry"
        },
        {
            role = 10039,
            say = "story_800824_006",
            state = "smile"
        },
        {
            role = 10039,
            say = "story_800824_007",
            state = "normal"
        },
        {
            role = 10039,
            say = "story_800824_008"
        },
        {
            role = 10001,
            say = "story_800824_009",
            state = "angry"
        },
        {
            role = 10039,
            say = "story_800824_010",
            state = "angry"
        },
        {
            role = 10039,
            say = "story_800824_011"
        },
        {
            role = 10001,
            say = "story_800824_012",
            state = "YANSU"
        },
        {
            role = 20007,
            say = "story_800824_013"
        },
        {
            role = 10039,
            say = "story_800824_014",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800824_015",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 10039,
            say = "story_800824_016"
        },
        {
            role = 10039,
            say = "story_800824_017"
        },
        {
            role = 10001,
            say = "story_800824_018"
        },
        {
            role = 10003,
            say = "story_800824_019"
        },
        {
            commends = {
                {
                    move = "left_2",
                    role = 10039,
                    time = 0.5
                },
                {
                    move = "left_1",
                    role = 20007,
                    time = 0.7
                },
                {
                    move = "center",
                    role = 10001,
                    time = 0.7
                },
                {
                    fadeIn = 0,
                    role = 10003,
                    fadePos = "right_4"
                },
                {
                    move = "right_2",
                    role = 10003,
                    time = 0.7
                },
                {
                    role = 20007,
                    state = "normal"
                },
                {
                    role = 10039,
                    state = "normal"
                },
                {
                    delay = 0.7
                },
            }
        },
        {
            role = 10001,
            say = "story_800824_020",
            state = "however"
        },
        {
            role = 10001,
            say = "story_800824_021"
        },
        {
            role = 10003,
            say = "story_800824_022",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 10001,
            say = "story_800824_023",
            state = "angry"
        },
        {
            role = 10003,
            say = "story_800824_024"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30003,
                    fadePos = "right_4"
                },
                {
                    move = "right_3",
                    role = 30003,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30003,
            say = "story_800824_025"
        },
        {
            role = 10003,
            say = "story_800824_026"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 30003,
                    time = 0.5
                },
                {
                    delay = 0.4
                },
                {
                    fadeOut = 0,
                    role = 30003,
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            role = 10003,
            say = "story_800824_027"
        },
        {
            role = 10001,
            say = "story_800824_028",
            state = "shy"
        },
        {
            role = 20007,
            say = "story_800824_029",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800824_030",
            state = "YANSU"
        },
        {
            role = 10039,
            say = "story_800824_031",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800824_032"
        },
        {
            role = 10003,
            say = "story_800824_033",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 20007,
            say = "story_800824_034",
            state = "smile"
        },
        {
            role = 10039,
            say = "story_800824_035",
            state = "happy"
        },
        {
            role = 20007,
            say = "story_800824_036",
            state = "happy"
        },
        {
            role = 10001,
            say = "story_800824_037",
            state = "smile"
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 20007,
                    time = 0.5
                },
                {
                    move = "left_4",
                    role = 10039,
                    time = 0.5
                },
                {
                    delay = 0.5
                },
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
                    role = 10003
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