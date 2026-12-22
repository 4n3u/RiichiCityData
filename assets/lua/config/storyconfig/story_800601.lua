return {
    title = "story_800601_title",
    desc = "story_800601_desc",
    chapter_id = "800601",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Controller = "WhiteLoverCtrl",
    coverRole = {50000,50001},
    coverBg = "center_levelinformation_story_bg_05",

    Actors = {
        [99999] = {
            role_id = 0,
            model = 0,
            name = "FA_ROLE_NAME_008",
            sex = 2,
            custom = "npc_50006"
        },
        [50000] = {
            role_id = 10013,
            name = "FA_ROLE_NAME_001",
            sex = 1,
            custom = "npc_50000",
            scale = {x = 1,y = 1},
            offset = {x = -80, y = 0}
        },
        [50001] = {
            name = "FA_ROLE_NAME_002",
            sex = 1,
            custom = "npc_50001",
            scale = {x = 1,y = 1},
            offset = {x = -40, y = 0}
        },
    },

    -- 暂用：
    -- 50000：白羽飞鸟
    -- 50001:艾尔茜/修女

    -- 99999：怪手

    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    scene = "bg_mansion",
                    transition = "blur",
                    time = 3
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "WhiteLoverSayDialog",
                },
                {
                    setOptionsDialog = "WhiteLoverOptionsDialog",
                },
                {
                    delay = 3
                },
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_mansion",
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
            say = "story_800601_001",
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
            say = "story_800601_002"
        },
        {
            commends = {
                {
                    fadeIn = 1,
                    role = 50000,
                    fadePos = "center"
                },
                {
                    delay = 1.3
                }
            }
        },
        {
            role = 0,
            say = "story_800601_003"
        },
        {
            role = 0,
            say = "story_800601_004"
        },
        {
            menu = {
                {
                    text = "story_800601_005",
                    jump = "Story_006"
                }
            }
        }
    },
    Story_006 = {
        {
            role = 50000,
            say = "story_800601_006",
        },
        {
            menu = {
                {
                    text = "story_800601_007",
                    jump = "Story_008"
                }
            }
        }
    },
    Story_008 = {
        {
            role = 50000,
            say = "story_800601_008"
        },
        {
            menu = {
                {
                    text = "story_800601_009",
                    jump = "Story_010"
                }
            }
        }
    },
    Story_010 = {
        {
            role = 50000,
            say = "story_800601_010"
        },
        {
            menu = {
                {
                    text = "story_800601_011",
                    jump = "Story_012"
                }
            }
        }
    },
    Story_012 = {
        {
            role = 50000,
            say = "story_800601_012"
        },
        {
            menu = {
                {
                    text = "story_800601_013",
                    jump = "Story_014"
                }
            }
        }
    },
    Story_014 = {
        {
            commends = {
                {
                    role = 50000,
                    bubble = "trouble"
                },
                {
                    soundEffect = "se_bubble_trouble"
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 50000,
            say = "story_800601_014"
        },
        {
            role = 50000,
            say = "story_800601_015"
        },
        {
            menu = {
                {
                    text = "story_800601_016",
                    jump = "Story_017"
                }
            }
        }
    },
    Story_017 = {
        {
            role = 50000,
            say = "story_800601_017",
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
                    text = "story_800601_018",
                    jump = "Story_019"
                }
            }
        }
    },
    Story_019 = {
        {
            role = 50000,
            say = "story_800601_019"
        },
        {
            commends = {
                {
                    move = "left_2",
                    role = 50000,
                    time = 1.4
                },
                {
                    delay = 1.4
                }
            }
        },
        {
            role = 0,
            say = "story_800601_020",
            gray = "none"
        },
        {
            commends = {
                {
                    move = "right_1",
                    role = 50000,
                    time = 1.4
                },
                {
                    delay = 1.4
                }
            }
        },
        {
            role = 0,
            say = "story_800601_021",
            gray = "none"
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 50000,
                    time = 0.7
                },
                {
                    fadeIn = 0,
                    role = 50001,
                    fadePos = "right_4",
                    flipX = -1
                },
                {
                    move = "right_1",
                    role = 50001,
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800601_022",
            gray = "none"
        },
        {
            role = 50000,
            say = "story_800601_023"
        },
        -- 表情变化
        -- ………………咦？
        {
            role = 50001,
            say = "story_800601_024",
            state = "jingya"
        },
        {
            role = 50001,
            say = "story_800601_025"
        },
        {
            role = 50000,
            say = "story_800601_026"
        },
        {
            menu = {
                {
                    text = "story_800601_027",
                    jump = "Story_028"
                }
            }
        }
    },
    Story_028 = {
        -- 表情变化
        -- 真是奇特……
        -- 我还是第一次见到这样神奇的存在。
        {
            role = 50001,
            say = "story_800601_028",
            state = "weixiao"
        },
        {
            role = 50001,
            say = "story_800601_029"
        },
        {
            role = 50000,
            say = "story_800601_030"
        },
        {
            menu = {
                {
                    text = "story_800601_031",
                    jump = "Story_032"
                }
            }
        }
    },
    Story_032 = {
        {
            role = 50000,
            say = "story_800601_032"
        },
        -- 表情变化
        -- 诶？请问是什么东西呢？
        {
            role = 50001,
            say = "story_800601_033",
            state = "yihuo"
        },
        {
            role = 50000,
            say = "story_800601_034"
        },
        {
            role = 50001,
            say = "story_800601_035"
        },
        {
            role = 50001,
            say = "story_800601_036"
        },
        {
            role = 50000,
            say = "story_800601_037"
        },
        {
            role = 50001,
            say = "story_800601_038"
        },
        {
            role = 50000,
            say = "story_800601_039"
        },
        {
            role = 0,
            say = "story_800601_040"
        },
        -- 表情变化
        -- 我明白了，
        -- 您一定是在寻找“心”！
        {
            role = 50001,
            say = "story_800601_041",
            state = "weixiao"
        },
        {
            menu = {
                {
                    text = "story_800601_042",
                    jump = "Story_043"
                }
            }
        }
    },
    Story_043 = {
        {
            role = 50000,
            say = "story_800601_043",
            commends = {
                {
                    action = "shake",
                    role = 50000,
                    count = 1,
                    time = 0.1
                }
            }
        },
        {
            role = 50001,
            say = "story_800601_044"
        },
        {
            menu = {
                {
                    text = "story_800601_045",
                    jump = "Story_046"
                }
            }
        }
    },
    Story_046 = {
        {
            role = 50001,
            say = "story_800601_046"
        },
        {
            role = 50001,
            say = "story_800601_047"
        },
        {
            menu = {
                {
                    text = "story_800601_048",
                    jump = "Story_049"
                }
            }
        }
    },
    Story_049 = {
        {
            role = 50000,
            say = "story_800601_049"
        },
        {
            role = 50001,
            say = "story_800601_050"
        },
        {
            role = 50001,
            say = "story_800601_051",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 50000
                },
                {
                    fadeOut = 0.3,
                    role = 50001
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
                    role = 99999,
                    fadePos = "center"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800601_052",
                    jump = "Story_053"
                }
            }
        }
    },
    Story_053 = {
        {
            role = 50000,
            say = "story_800601_053"
        },
        {
            role = 0,
            say = "story_800601_054"
        },
        {
            role = 0,
            say = "story_800601_055"
        },
        {
            role = 0,
            say = "story_800601_056"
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
                    role = 99999
                },
                {
                    pauseBgm = true,
                    time = 1.5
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