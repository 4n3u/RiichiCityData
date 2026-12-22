return {
    title = "story_300116_title",
    desc = "story_300116_desc",
    chapter_id = "300116",
    -- Controller = "MoStoryCtrl",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        [30001] = {
            role_id = 30001,
            name = "story_role_name_300108",
            sex = 1
        },
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 0.85, y = 0.85},
            offset = {x = -110, y = -50}
        },
        -- 三宅
        [10002] = {
            role_id = 10002,
            name = "role_name_10002",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -140, y = -100}
        },
        [10006] = {
            role_id = 10006,
            name = "role_name_10006",
            sex = 1,
            scale = {x = 1.05,y = 1.05},
            offset = {x = -130, y = -40}
        },
        [0] = {
            role_id = 0,
            sex = 2
        },
    },

    StoryStart = {
        -- 入场
        {
            commends = {
                {
                    setSayDialog = "GuideSayDialog",
                },
                {
                    bgm = "bgm_music_room",
                    time = 2
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_touhou_mahjong",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "right_1"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_300116_001",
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
            role = 10001,
            say = "story_300116_002",
            state = "however",
            bubble = "shock"
        },
        {
            role = 10002,
            say = "story_300116_003"
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 10002,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 10002
                },
                {
                    move = "left_4",
                    role = 10001,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 10001
                },
                {
                    fadeIn = 0,
                    role = 10006,
                    fadePos = "right_4",
                    state = "however"
                },
                {
                    move = "center",
                    role = 10006,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10006,
            say = "story_300116_004"
        },
        {
            role = 0,
            say = "story_300116_005",
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    fadeOut = 0.3,
                    role = 10006
                },
                {
                    scene = "black",
                    transition = "blur",
                    time = 1
                },
            }
        },
        {
            commends = {
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_riichicity_sunny",
                    transition = "blur",
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "right_1"
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_300116_006",
            bubble = "shock",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 10001,
            say = "story_300116_007",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_300116_008"
        },
        {
            role = 10002,
            say = "story_300116_009",
            state = "smile"
        },
        {
            role = 10002,
            say = "story_300116_010"
        },
        {
            role = 10002,
            say = "story_300116_011",
            state = "normal"
        },
        {
            menu = {
                {
                    text = "story_300116_012_1_0",
                    jump = "Story_012_1"
                },
                {
                    text = "story_300116_012_2_0",
                    jump = "Story_012_2"
                }
            }
        }
    },
    Story_012_1 = {
        {
            role = 10001,
            say = "story_300116_012_1_1",
            state = "normal"
        },
        {
            jump = "Story_013"
        }
    },
    Story_012_2 = {
        {
            role = 10002,
            say = "story_300116_012_2_1",
            state = "smile"
        },
        {
            jump = "Story_013"
        }
    },
    Story_013 = {
        {
            role = 10001,
            say = "story_300116_013",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_300116_014"
        },
        {
            role = 10001,
            say = "story_300116_015",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_300116_016",
            state = "happy"
        },
        {
            role = 10001,
            say = "story_300116_017",
            state = "however"
        },
        {
            role = 10001,
            say = "story_300116_018",
            state = "smile"
        },
        {
            role = 0,
            say = "story_300116_019"
        },
        {
            role = 0,
            say = "story_300116_020"
        },
        -- CG插入
        {
            commends = {
                {
                    scene = "cg_300116_1",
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
            say = "story_300116_021"
        },
        {
            role = 0,
            say = "story_300116_022"
        },
        {
            role = 30001,
            say = "story_300116_023"
        },
        {
            role = 10022,
            say = "story_300116_024",
            sayRoleName = "story_role_name_8"
        },
        {
            role = 10001,
            say = "story_300116_025"
        },
        {
            role = 10002,
            say = "story_300116_026"
        },
        {
            commends = {
                {
                    scene = "bg_riichicity_sunny",
                    transition = "blur",
                    time = 1
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "right_1"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10002,
            say = "story_300116_027"
        },
        {
            role = 10002,
            say = "story_300116_028",
            state = "normal"
        },
        {
            role = 10001,
            say = "story_300116_029",
        },
        {
            role = 0,
            say = "story_300116_030"
        },
        {
            role = 10002,
            say = "story_300116_031"
        },
        {
            role = 10001,
            say = "story_300116_032",
            state = "however"
        },
        {
            role = 10002,
            say = "story_300116_033",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_300116_034",
            bubble = "amazed"
        },
        {
            role = 10001,
            say = "story_300116_035"
        },
        {
            role = 10002,
            say = "story_300116_036",
            bubble = "shock"
        },
        {
            menu = {
                {
                    text = "story_300116_037_1_0",
                    jump = "Story_037_1"
                },
                {
                    text = "story_300116_037_2_0",
                    jump = "Story_037_2"
                },
            }
        },
    },
    Story_037_1 = {
        {
            role = 10001,
            say = "story_300116_037_1_1",
            bubble = "trouble"
        },
        {
            jump = "Story_038"
        }
    },
    Story_037_2 = {
        {
            role = 10002,
            say = "story_300116_037_2_1",
            state = "smile"
        },
        {
            jump = "Story_038"
        }
    },
    Story_038 = {
        {
            role = 0,
            say = "story_300116_038"
        },
        {
            role = 0,
            say = "story_300116_039"
        },
        {
            role = 0,
            say = "story_300116_040"
        },
        {
            role = 0,
            say = "story_300116_041"
        },
        {
            menu = {
                {
                    text = "story_300116_042_1_0",
                    jump = "Story_042_1"
                },
                {
                    text = "story_300116_042_2_0",
                    jump = "Story_042_2"
                }
            }
        }
    },
    Story_042_1 = {
        {
            role = 10001,
            say = "story_300116_042_1_1"
        },
        {
            jump = "Story_043"
        }
    },
    Story_042_2 = {
        {
            role = 10002,
            say = "story_300116_042_2_1"
        },
        {
            jump = "Story_043"
        }
    },
    Story_043 = {
        {
            role = 10001,
            say = "story_300116_043",
            state = "normal"
        },
        {
            role = 0,
            say = "story_300116_044"
        },
        {
            role = 10002,
            say = "story_300116_045",
            state = "normal"
        },
        {
            role = 10002,
            say = "story_300116_046",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_300116_047",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_300116_048",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_300116_049",
            state = "smile"
        },
        {
            role = 10002,
            say = "story_300116_050",
            state = "normal"
        },
        {
            role = 10002,
            say = "story_300116_051",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_300116_052_1_0",
                    jump = "Story_052_1"
                },
                {
                    text = "story_300116_052_2_0",
                    jump = "Story_052_2"
                }
            }
        }
    },
    Story_052_1 = {
        {
            role = 10002,
            say = "story_300116_052_1_1",
            bubble = "amazed"
        },
        {
            jump = "Story_053"
        }
    },
    Story_052_2 = {
        {
            role = 10002,
            say = "story_300116_052_2_1",
            bubble = "amazed"
        },
        {
            jump = "Story_053"
        }
    },
    Story_053 = {
        {
            role = 10001,
            say = "story_300116_053",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_300116_054"
        },
        {
            role = 10002,
            say = "story_300116_055",
            state = "smile"
        },
        {
            role = 0,
            say = "story_300116_056"
        },
        {
            menu = {
                {
                    text = "story_300116_057_1_0",
                    jump = "Story_057_1"
                },
                {
                    text = "story_300116_057_2_0",
                    jump = "Story_057_2"
                }
            }
        },
    },
    Story_057_1 = {
        {
            role = 10001,
            say = "story_300116_057_1_1"
        },
        {
            jump = "Story_058"
        }
    },
    Story_057_2 = {
        {
            role = 10002,
            say = "story_300116_057_2_1"
        },
        {
            jump = "Story_058"
        }
    },
    Story_058 = {
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    scene = "cg_300116_2",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 2.5
                },
                {
                    bgm = "bgm_activity_room",
                    time = 1.5
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            role = 10001,
            say = "story_300116_058"
        },
        {
            role = 10001,
            say = "story_300116_059"
        },
        {
            role = 10001,
            say = "story_300116_060"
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
                    scene = "black",
                    transition = "black",
                    time = 1.5
                },
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    delay = 2
                }
            }
        }
    }
}