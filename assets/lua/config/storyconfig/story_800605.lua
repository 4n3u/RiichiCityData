return {
    title = "story_800605_title",
    desc = "story_800605_desc",
    chapter_id = "800605",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Controller = "WhiteLoverCtrl",
    coverRole = {50004},
    coverBg = "center_levelinformation_story_bg_02",



    Actors = {
        [50000] = {
            role_id = 10013,
            name = "FA_ROLE_NAME_001",
            sex = 1,
            custom = "npc_50000",
            scale = {x = 1,y = 1},
            offset = {x = -80, y = 0}
        },
        [50004] = {
            name = "FA_ROLE_NAME_004",
            sex = 1,
            custom = "npc_50004",
            offset = {x = -60, y = 0}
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
                    setSayDialog = "WhiteLoverSayDialog",
                },
                {
                    setOptionsDialog = "WhiteLoverOptionsDialog",
                },
                {
                    scene = "bg_castle",
                    transition = "blur",
                    time = 1.5
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1.5
                },
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_castle",
                    time = 3,
                    auto = true
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            role = 0,
            say = "story_800605_001",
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
            say = "story_800605_002"
        },
        {
            role = 0,
            say = "story_800605_003"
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
            say = "story_800605_004"
        },
        {
            menu = {
                {
                    text = "story_800605_005",
                    jump = "Story_006"
                }
            }
        }
    },
    Story_006 = {
        {
            commends = {
                {
                    move = "left_1",
                    role = 50000,
                    time = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 50004,
                    fadePos = "right_1",
                    flipX = -1
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 50004,
            say = "story_800605_006"
        },
        {
            role = 50004,
            say = "story_800605_007"
        },
        {
            menu = {
                {
                    text = "story_800605_008",
                    jump = "Story_009"
                }
            }
        }
    },
    Story_009 = {
        {
            role = 50000,
            say = "story_800605_009"
        },
        {
            role = 50004,
            say = "story_800605_010"
        },
        {
            menu = {
                {
                    text = "story_800605_011",
                    jump = "Story_012"
                }
            }
        }
    },
    Story_012 = {
        {
            role = 50000,
            say = "story_800605_012",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 50004,
            say = "story_800605_013"
        },
        {
            role = 50004,
            say = "story_800605_014"
        },
        {
            role = 50000,
            say = "story_800605_015"
        },
        {
            menu = {
                {
                    text = "story_800605_016",
                    jump = "Story_017"
                }
            }
        }
    },
    Story_017 = {
        -- 表情切换
        -- 看来是了。
        {
            role = 50004,
            say = "story_800605_017",
            state = "XIAO"
        },
        {
            role = 50004,
            say = "story_800605_018"
        },
        {
            role = 50004,
            say = "story_800605_019"
        },
        {
            role = 50000,
            say = "story_800605_020"
        },
        {
            role = 50000,
            say = "story_800605_021",
            state = "WEIXIAO"
        },
        {
            menu = {
                {
                    text = "story_800605_022",
                    jump = "Story_023"
                }
            }
        }
    },
    Story_023 = {
        {
            role = 50000,
            say = "story_800605_023"
        },
        {
            role = 0,
            say = "story_800605_024"
        },
        {
            role = 50000,
            say = "story_800605_025"
        },
        {
            menu = {
                {
                    text = "story_800605_026",
                    jump = "Story_027"
                }
            }
        }
    },
    Story_027 = {
        {
            role = 50004,
            say = "story_800605_027"
        },
        -- 表情切换
        -- 那么，回到刚才的话题——
        {
            role = 50004,
            say = "story_800605_028",
            state = "normal"
        },
        {
            role = 50004,
            say = "story_800605_029"
        },
        {
            role = 50000,
            say = "story_800605_030"
        },
        {
            role = 50004,
            say = "story_800605_031"
        },
        {
            role = 50004,
            say = "story_800605_032"
        },
        {
            role = 50004,
            say = "story_800605_033"
        },
        {
            menu = {
                {
                    text = "story_800605_034",
                    jump = "Story_035"
                }
            }
        }
    },
    Story_035 = {
        {
            role = 50004,
            say = "story_800605_035"
        },
        {
            role = 50004,
            say = "story_800605_036"
        },
        {
            role = 50000,
            say = "story_800605_037",
            state = "normal"
        },
        {
            role = 50004,
            say = "story_800605_038"
        },
        {
            role = 50004,
            say = "story_800605_039"
        },
        {
            role = 50000,
            say = "story_800605_040",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 50004,
            say = "story_800605_041"
        },
        {
            menu = {
                {
                    text = "story_800605_042",
                    jump = "Story_043"
                }
            }
        }
    },
    Story_043 = {
        {
            role = 50004,
            say = "story_800605_043"
        },
        {
            role = 50004,
            say = "story_800605_044"
        },
        {
            menu = {
                {
                    text = "story_800605_045",
                    jump = "Story_046"
                }
            }
        }
    },
    Story_046 = {
        -- 表情切换
        -- ……
        {
            role = 50004,
            say = "story_800605_046",
            state = "XIAO"
        },
        {
            menu = {
                {
                    text = "story_800605_047",
                    jump = "Story_048"
                }
            }
        }
    },
    Story_048 = {
        -- 表情切换
        {
            role = 50004,
            say = "story_800605_048",
            state = "Normal"
        },
        {
            role = 50000,
            say = "story_800605_049"
        },
        {
            role = 50004,
            say = "story_800605_050"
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
                    role = 50004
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
    },
}