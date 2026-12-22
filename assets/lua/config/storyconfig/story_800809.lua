return {
    title = "story_800809_title",
    desc = "story_800809_desc",
    chapter_id = "800809",
    chapter_unlock = "story_800809_unlock",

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
        -- 冈部伦太郎&牧濑红莉栖
        [99999] = {
            role_id = 0,
            sex = 1,
            name = "story_role_name_800808"
        },
        -- 天宫健一
        [30010] = {
            role_id = 20002,
            name = "story_role_name_300109",
            sex = 2,
            scale = {x = 1.12,y = 1.12},
            offset = {x = 0, y = -30}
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
                -- mark：街机厅
                {
                    scene = "bg_game",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 10038,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10038,
            say = "story_800809_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "bgm_game_center",
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_800809_002",
            gray = "none",
        },
        {
            role = 0,
            say = "story_800809_003",
            gray = "none",
        },
        {
            role = 0,
            say = "story_800809_004",
            gray = "none",
        },
        {
            role = 0,
            say = "story_800809_005",
            gray = "none",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10038
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 30010,
                    fadePos = "center"
                }
            }
        },
        {
            role = 0,
            say = "story_800809_006",
            gray = "none",
            commends = {
                {
                    fadeIn = 0,
                    role = 20007,
                    fadePos = "left_4"
                },
                {
                    move = "left_1",
                    role = 20007,
                    time = 0.5
                },
                {
                    move = "right_1",
                    role = 30010,
                    time = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_800809_007",
            gray = "none",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30010
                },
                {
                    fadeOut = 0.3,
                    role = 20007
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10037,
            say = "story_800809_008",
        },
        {
            role = 10037,
            say = "story_800809_009",
            state = "however",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800809_010_1_1",
                    jump = "Story_010_1_2"
                },
                {
                    text = "story_800809_010_2_1",
                    jump = "Story_010_2_2"
                },
                {
                    text = "story_800809_010_3_1",
                    jump = "Story_010_3_2"
                },
            }
        },
    },
    Story_010_1_2 = {
        {
            role = 10037,
            say = "story_800809_010_1_2"
        },
        {
            menu = {
                {
                    text = "story_800809_010_1_3",
                    jump = "Story_010_1_4"
                }
            }
        }
    },
    Story_010_1_4 = {
        {
            role = 10037,
            say = "story_800809_010_1_4"
        },
        {
            menu = {
                {
                    text = "story_800809_010_1_5",
                    jump = "Story_011"
                }
            }
        }
    },
    Story_010_2_2 = {
        {
            role = 10037,
            say = "story_800809_010_2_2"
        },
        {
            menu = {
                {
                    text = "story_800809_010_2_3",
                    jump = "Story_010_2_4"
                }
            }
        }
    },
    Story_010_2_4 = {
        {
            role = 10037,
            say = "story_800809_010_2_4"
        },
        {
            menu = {
                {
                    text = "story_800809_010_2_5",
                    jump = "Story_011"
                }
            }
        }
    },
    Story_010_3_2 = {
        {
            role = 10037,
            say = "story_800809_010_3_2"
        },
        {
            role = 10037,
            say = "story_800809_010_3_3"
        },
        {
            role = 10037,
            say = "story_800809_010_3_4"
        },
        {
            menu = {
                {
                    text = "story_800809_010_3_5",
                    jump = "Story_011"
                }
            }
        }
    },
    Story_011 = {
        {
            role = 10037,
            say = "story_800809_011",
            state = "normal"
        },
        {
            role = 10037,
            say = "story_800809_012",
            state = "however"
        },
        {
            role = 10037,
            say = "story_800809_013"
        },
        {
            role = 10037,
            say = "story_800809_014"
        },
        {
            role = 10037,
            say = "story_800809_015"
        },
        {
            menu = {
                {
                    text = "story_800809_016",
                    jump = "Story_017"
                }
            }
        }
    },
    Story_017 = {
        {
            role = 10037,
            say = "story_800809_017"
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
                    role = 10037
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