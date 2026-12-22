return {
    title = "story_300113_title",
    desc = "story_300113_desc",
    chapter_id = "300113",
    -- Controller = "MoStoryCtrl",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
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
                    fadeIn = 0.0,
                    role = 10006,
                    fadePos = "left_4",
                    state = "normal"
                },
                {
                    move = "left_2",
                    role = 10006,
                    time = 0.5
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 10006,
            say = "story_300113_001",
            sayRoleName = "story_role_name_8",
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
            role = 0,
            say = "story_300113_002"
        },
        {
            role = 0,
            say = "story_300113_003"
        },
        {
            role = 10006,
            say = "story_300113_004"
        },
        {
            role = 0,
            say = "story_300113_005"
        },
        {
            role = 0,
            say = "story_300113_006"
        },
        {
            role = 0,
            say = "story_300113_007",
            gray = "none",
            commends  = {
                {
                    move = "left_1",
                    role = 10006,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    move = "center",
                    role = 10006,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    action = "squat",
                    role = 10006,
                    time = 0.7,
                    count = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10006,
            say = "story_300113_008",
            sayRoleName = "role_name_10006",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_300113_009_1_0",
                    jump = "Story_009_1"
                },
                {
                    text = "story_300113_009_2_0",
                    jump = "Story_009_2"
                },
                {
                    text = "story_300113_009_3_0",
                    jump = "Story_009_3"
                },
            }
        }
    },
    Story_009_1 = {
        {
            role = 10006,
            say = "story_300113_009_1_1"
        },
        {
            jump = "Story_010"
        }
    },
    Story_009_2 = {
        {
            role = 10006,
            say = "story_300113_009_2_1"
        },
        {
            role = 0,
            say = "story_300113_009_2_2"
        },
        {
            jump = "Story_010"
        }
    },
    Story_009_3 = {
        {
            role = 10006,
            say = "story_300113_009_3_1"
        },
        {
            role = 0,
            say = "story_300113_009_3_2"
        },
        {
            jump = "Story_010"
        }
    },
    Story_010 = {
        {
            role = 10006,
            say = "story_300113_010",
            state = "angry"
        },
        {
            role = 10006,
            say = "story_300113_011"
        },
        {
            role = 10006,
            say = "story_300113_012"
        },
        {
            role = 10006,
            say = "story_300113_013"
        },
        {
            role = 10006,
            say = "story_300113_014"
        },
        -- 一色清美和天海轮流出现
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10006
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    fadePos = "center",
                    role = 10001
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 10001,
            say = "story_300113_015"
        },
        {
            commends = {
                {
                    delay = 0.6
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    fadePos = "center",
                    role = 10006
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 10006,
            say = "story_300113_016"
        },
        {
            menu = {
                {
                    text = "story_300113_017_1_0",
                    jump = "Story_017_1"
                },
                {
                    text = "story_300113_017_2_0",
                    jump = "Story_017_2"
                }
            }
        }
    },
    Story_017_1 = {
        {
            role = 10006,
            say = "story_300113_017_1_1"
        },
        {
            jump = "Story_018"
        }
    },
    Story_017_2 = {
        {
            role = 10006,
            say = "story_300113_017_2_1"
        },

        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10006
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    fadePos = "center",
                    role = 10001
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 10001,
            say = "story_300113_017_2_2"
        },
        {
            role = 10001,
            say = "story_300113_017_2_3",
        },
        -- 一色清美和天海轮流出现
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    fadePos = "center",
                    role = 10006
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            jump = "Story_018"
        }
    },
    Story_018 = {
        {
            role = 10006,
            say = "story_300113_018",
            bubble = "hubbub"
        },
        {
            role = 10006,
            say = "story_300113_019"
        },
        {
            role = 10006,
            say = "story_300113_020"
        },
        {
            role = 10006,
            say = "story_300113_021"
        },
        {
            role = 10006,
            say = "story_300113_022"
        },
        {
            menu = {
                {
                    text = "story_300113_023_1_0",
                    jump = "Story_023_1"
                },
                {
                    text = "story_300113_023_2_0",
                    jump = "Story_023_2"
                }
            }
        },
    },
    Story_023_1 = {
        {
            role = 10006,
            say = "story_300113_023_1_1"
        },
        {
            jump = "Story_024"
        }
    },
    Story_023_2 = {
        {
            role = 10006,
            say = "story_300113_023_2_1"
        },
        {
            jump = "Story_024"
        }
    },
    Story_024 = {
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10002,
                    fadePos = "left_4",
                },
                {
                    move = "left_1",
                    time = 0.7,
                    role = 10002
                },
                {
                    move = "right_1",
                    time = 0.7,
                    role = 10006
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10002,
            say = "story_300113_024"
        },
        {
            role = 10002,
            say = "story_300113_025",
            state = "happy",
            commends = {
                {
                    cameraShake = true,
                    time = 0.5,
                    count = 10
                }
            }
        },
        {
            role = 0,
            say = "story_300113_026"
        },
        {
            role = 10002,
            say = "story_300113_027"
        },
        {
            role = 10006,
            say = "story_300113_028",
            state = "smile"
        },
        {
            role = 10006,
            say = "story_300113_029",
            state = "however"
        },
        {
            role = 10002,
            say = "story_300113_030",
            bubble = "shock",
            commends = {
                {
                    action = "shake",
                    role = 10002,
                    count = 10,
                    time = 0.3
                }
            }
        },
        {
            role = 10002,
            say = "story_300113_031"
        },
        {
            role = 10002,
            say = "story_300113_032"
        },
        {
            role = 0,
            say = "story_300113_033"
        },
        {
            role = 10002,
            say = "story_300113_034",
            state = "normal",
            commends = {
                {
                    fadeIn = 0,
                    fadePos = "right_4",
                    role = 10001,
                    state = "normal"
                },
                {
                    move = "right_2",
                    role = 10001,
                    time = 0.7
                },
                {
                    move = "left_2",
                    role = 10002,
                    time = 0.7
                },
                {
                    move = "center",
                    role = 10006,
                    time = 0.7
                },
            }
        },
        {
            role = 10001,
            say = "story_300113_035",
            state = "however",
        },
        {
            role = 10002,
            say = "story_300113_036"
        },
        {
            role = 10001,
            say = "story_300113_037",
            state = "smile"
        },
        {
            role = 10006,
            say = "story_300113_038",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_300113_039_1_0",
                    jump = "Story_039_1"
                },
                {
                    text = "story_300113_039_2_0",
                    jump = "Story_039_2"
                },
            }
        },
    },
    Story_039_1 = {
        {
            role = 10001,
            say = "story_300113_039_1_1"
        },
        {
            jump = "Story_040"
        }
    },
    Story_039_2 = {
        {
            role = 10006,
            say = "story_300113_039_2_1"
        },
        {
            jump = "Story_040"
        }
    },
    Story_040 = {
        {
            role = 10006,
            say = "story_300113_040",
            state = "smile"
        },
        {
            role = 10006,
            say = "story_300113_041",
            state = "normal"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    fadeOut = 0.3,
                    role = 10002
                },
                {
                    fadeOut = 0.3,
                    role = 10006
                },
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
                    delay = 2
                }
            }
        }
    }
}