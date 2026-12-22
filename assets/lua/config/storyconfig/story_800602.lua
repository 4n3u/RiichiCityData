return {
    title = "story_800602_title",
    desc = "story_800602_desc",
    chapter_id = "800602",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Controller = "WhiteLoverCtrl",
    coverRole = {50002},
    coverBg = "center_levelinformation_story_bg_03",

    Actors = {
        [50000] = {
            role_id = 10013,
            name = "FA_ROLE_NAME_001",
            sex = 1,
            custom = "npc_50000",
            scale = {x = 1,y = 1},
            offset = {x = -80, y = 0}
        },
        [500020] = {
            name = "FA_ROLE_NAME_003",
            sex = 2,
            custom = "npc_50002_0"
        },
        [50002] = {
            name = "FA_ROLE_NAME_003",
            sex = 2,
            custom = "npc_50002"
        },
    },

    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    scene = "white",
                    transition = "white",
                    time = 3
                },
                {
                    setSayDialog = "WhiteLoverSayDialog",
                },
                {
                    setOptionsDialog = "WhiteLoverOptionsDialog",
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2
                },
            }
        },
        {
            commends = {
                {
                    scene = "bg_snowfield",
                    transition = "white",
                    time = 4
                },
                {
                    bgm = "bgm_snowfield",
                    time = 3,
                    auto = true
                },
                {
                    delay = 4
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 1,
                    role = 50000,
                    fadePos = "center"
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 50000,
            say = "story_800602_001",
            bubble = "surprise",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 0,
            say = "story_800602_002"
        },
        {
            role = 0,
            say = "story_800602_003"
        },
        {
            role = 0,
            say = "story_800602_004"
        },
        {
            menu = {
                {
                    text = "story_800602_005",
                    jump = "Story_006"
                }
            }
        }
    },
    Story_006 = {
        {
            role = 50000,
            say = "story_800602_006"
        },
        {
            role = 50000,
            say = "story_800602_007"
        },
        {
            menu = {
                {
                    text = "story_800602_008",
                    jump = "Story_009"
                }
            }
        }
    },
    Story_009 = {
        {
            role = 50000,
            say = "story_800602_009",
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
                    text = "story_800602_010",
                    jump = "Story_011"
                }
            }
        }
    },
    Story_011 = {
        {
            role = 50000,
            say = "story_800602_011"
        },
        {
            menu = {
                {
                    text = "story_800602_012",
                    jump = "Story_013"
                }
            }
        }
    },
    Story_013 = {
        {
            role = 50000,
            say = "story_800602_013",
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
                    text = "story_800602_014",
                    jump = "Story_015"
                }
            }
        }
    },
    Story_015 = {
        {
            role = 50000,
            say = "story_800602_015"
        },
        {
            menu = {
                {
                    text = "story_800602_016",
                    jump = "Story_017"
                }
            }
        }
    },
    Story_017 = {
        {
            role = 50000,
            say = "story_800602_017",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800602_018",
                    jump = "Story_019"
                }
            }
        }
    },
    Story_019 = {
        {
            role = 50000,
            say = "story_800602_019"
        },
        {
            role = 50000,
            say = "story_800602_020",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 0,
            say = "story_800602_021"
        },
        {
            role = 0,
            say = "story_800602_022",
            commends = {
                {
                    fadeIn = 0,
                    role = 500020,
                    fadePos = "right_4",
                },
                {
                    move = "right_1",
                    role = 500020,
                    time = 0.7,
                    effect = "run"
                },
                {
                    move = "left_1",
                    role = 50000,
                    time = 0.7,
                },
                {
                    soundEffect = "se_car_drift"
                }
            }
        },
        -- 表情切换
        -- 做一个起跳切换的效果
        {
            commends = {
                {
                    action = "jump",
                    role = 500020,
                    count = 1,
                    time = 0.5
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 500020
                },
                {
                    fadeIn = 0,
                    role = 50002,
                    fadePos = "right_1",
                    flipX = -1
                }
            }
        },
        -- ……咦？
        {
            role = 50002,
            say = "story_800602_023",
        },
        -- 表情切换
        -- 为何在这荒野中，会出现一个人偶？
        {
            role = 50002,
            say = "story_800602_024",
            state = "ZHOUMEI"
        },
        {
            role = 50000,
            say = "story_800602_025"
        },
        -- 表情切换
        -- 竟然会说话……
        {
            role = 50002,
            say = "story_800602_026",
            state = "JINGYA"
        },
        {
            menu = {
                {
                    text = "story_800602_027",
                    jump = "Story_028"
                }
            }
        }
    },
    Story_028 = {
        {
            role = 50000,
            say = "story_800602_028",
            commends = {
                {
                    pauseBgm = true,
                    time = 3
                }
            }
        },
        -- 表情切换
        -- 算了，既然遇到,
        {
            role = 50002,
            say = "story_800602_029",
            state = "Normal"
        },
        {
            role = 0,
            say = "story_800602_030"
        },
        {
            menu = {
                {
                    text = "story_800602_031",
                    jump = "Story_032"
                }
            }
        }
    },
    Story_032 = {
        {
            role = 50000,
            say = "story_800602_032",
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    fadeOut = 0.3,
                    role = 50002
                },
                {
                    fadeOut = 0.3,
                    role = 50000
                },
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