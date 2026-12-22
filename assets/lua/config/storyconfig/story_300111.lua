return {
    title = "story_300111_title",
    desc = "story_300111_desc",
    chapter_id = "300111",
    -- Controller = "MoStoryCtrl",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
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
                    role = 10006,
                    fadePos = "left_3",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10006,
            say = "story_300111_001",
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
            say = "story_300111_002"
        },
        {
            role = 0,
            say = "story_300111_003"
        },
        {
            role = 10006,
            say = "story_300111_004"
        },
        {
            role = 0,
            say = "story_300111_005"
        },
        {
            role = 0,
            say = "story_300111_006"
        },
        {
            role = 0,
            say = "story_300111_007",
            commends  = {
                {
                    move = "left_2",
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
            say = "story_300111_008",
            sayRoleName = "role_name_10006",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_300111_009_1_0",
                    jump = "Story_009_1"
                },
                {
                    text = "story_300111_009_2_0",
                    jump = "Story_009_2"
                },
                {
                    text = "story_300111_009_3_0",
                    jump = "Story_009_3"
                },
            }
        }
    },
    Story_009_1 = {
        {
            role = 10006,
            say = "story_300111_009_1_1"
        },
        {
            jump = "Story_010"
        }
    },
    Story_009_2 = {
        {
            role = 10006,
            say = "story_300111_009_2_1"
        },
        {
            role = 0,
            say = "story_300111_009_2_2"
        },
        {
            jump = "Story_010"
        }
    },
    Story_009_3 = {
        {
            role = 10006,
            say = "story_300111_009_3_1"
        },
        {
            role = 0,
            say = "story_300111_009_3_2"
        },
        {
            jump = "Story_010"
        }
    },
    Story_010 = {
        {
            role = 10006,
            say = "story_300111_010",
            state = "angry"
        },
        {
            role = 10006,
            say = "story_300111_011"
        },
        {
            role = 10006,
            say = "story_300111_012"
        },
        {
            role = 10006,
            say = "story_300111_013"
        },
        {
            role = 10006,
            say = "story_300111_014"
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
                    fadeIn = 0.7,
                    fadePos = "center",
                    role = 10001
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_300111_015"
        },
        {
            commends = {
                {
                    delay = 0.5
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
                    fadeIn = 0.7,
                    fadePos = "center",
                    role = 10006
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10006,
            say = "story_300111_016"
        },
        {
            menu = {
                {
                    text = "story_300111_017_1_0",
                    jump = "Story_017_1"
                },
                {
                    text = "story_300111_017_2_0",
                    jump = "Story_017_2"
                }
            }
        }
    },
    Story_017_1 = {
        {
            role = 10006,
            say = "story_300111_017_1_1"
        },
        {
            jump = "Story_018"
        }
    },
    Story_017_2 = {
        {
            role = 10006,
            say = "story_300111_017_2_1"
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
                    fadeIn = 0.7,
                    fadePos = "center",
                    role = 10001
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_300111_017_2_2"
        },
        {
            role = 10001,
            say = "story_300111_017_2_3",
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
                    fadeIn = 0.7,
                    fadePos = "center",
                    role = 10006
                },
                {
                    delay = 0.7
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
            say = "story_300111_018",
            bubble = "hubbub"
        },
        {
            role = 10006,
            say = "story_300111_019"
        },
        {
            role = 10006,
            say = "story_300111_020"
        },
        {
            role = 10006,
            say = "story_300111_021"
        },
        {
            role = 10006,
            say = "story_300111_022"
        },
        {
            menu = {
                {
                    text = "story_300111_023_1_0",
                    jump = "Story_023_1"
                },
                {
                    text = "story_300111_023_2_0",
                    jump = "Story_023_2"
                }
            }
        },
    },
    Story_023_1 = {
        {
            role = 10006,
            say = "story_300111_023_1_1"
        },
        {
            jump = "Story_024"
        }
    },
    Story_023_2 = {
        {
            role = 10006,
            say = "story_300111_023_2_1"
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
            say = "story_300111_024"
        },
        {
            role = 10002,
            say = "story_300111_025",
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
            say = "story_300111_026"
        },
        {
            role = 10002,
            say = "story_300111_027"
        },
        {
            role = 10006,
            say = "story_300111_028",
            state = "smile"
        },
        {
            role = 10006,
            say = "story_300111_029",
            state = "however"
        },
        {
            role = 10002,
            say = "story_300111_030",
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
            say = "story_300111_031"
        },
        {
            role = 10002,
            say = "story_300111_032"
        },
        {
            role = 0,
            say = "story_300111_033"
        },
        {
            role = 10002,
            say = "story_300111_034",
            state = "normal"
        },
        {
            role = 10001,
            say = "story_300111_035",
            state = "however"
        },
        {
            role = 10002,
            say = "story_300111_036"
        },
        {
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
                {
                    delay = 1
                }
            }
        },
        {
            role = 10001,
            say = "story_300111_037",
            state = "smile"
        },
        {
            role = 10006,
            say = "story_300111_038",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_300111_039_1_0",
                    jump = "Story_039_1"
                },
                {
                    text = "story_300111_039_2_0",
                    jump = "Story_039_2"
                },
            }
        },
    },
    Story_039_1 = {
        {
            role = 10001,
            say = "story_300111_039_1_1"
        },
        {
            jump = "Story_040"
        }
    },
    Story_039_2 = {
        {
            role = 10006,
            say = "story_300111_039_2_1"
        },
        {
            jump = "Story_040"
        }
    },
    Story_040 = {
        {
            role = 10006,
            say = "story_300111_040",
            state = "smile"
        },
        {
            role = 10006,
            say = "story_300111_041",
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