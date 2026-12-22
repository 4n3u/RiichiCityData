return {
    title = "story_800607_title",
    desc = "story_800607_desc",
    chapter_id = "800607",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Controller = "WhiteLoverCtrl",
    coverRole = {50005},
    coverBg = "center_levelinformation_story_bg_01",


    Actors = {
        [50000] = {
            role_id = 10013,
            name = "FA_ROLE_NAME_001",
            sex = 1,
            custom = "npc_50000",
            scale = {x = 1,y = 1},
            offset = {x = -80, y = 0}
        },
        [50002] = {
            role_id = 20003,
            name = "FA_ROLE_NAME_003",
            sex = 2,
            custom = "npc_50002"
        },
        [50005] = {
            role_id = 10034,
            name = "FA_ROLE_NAME_007",
            sex = 1,
            custom = "npc_50005"
        }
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
                    scene = "bg_village",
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
                    fadeIn = 1,
                    role = 50000,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 1,
                    role = 50002,
                    fadePos = "right_1",
                    flipX = -1,
                    state = "ZHOUMEI"
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_village",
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
            say = "story_800607_001",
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
            role = 50002,
            say = "story_800607_002"
        },
        {
            role = 50000,
            say = "story_800607_003"
        },
        {
            role = 50002,
            say = "story_800607_004"
        },
        -- 表情切换
        -- 就杀了我！！！
        {
            role = 50002,
            say = "story_800607_005",
            state = "FENNU"
        },
        {
            menu = {
                {
                    text = "story_800607_006",
                    jump = "Story_007"
                }
            }
        }
    },
    Story_007 = {
        {
            role = 50000,
            say = "story_800607_007"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 50000
                },
                {
                    fadeOut = 0.3,
                    role = 50002
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 1
                },
                {
                    pauseBgm = true,
                    time = 3
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 50002,
            say = "story_800607_008"
        },
        {
            role = 50002,
            say = "story_800607_009"
        },
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_church",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_church",
                    time = 3
                },
                {
                    fadeIn = 0.7,
                    role = 50000,
                    fadePos = "center"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 50000,
            say = "story_800607_010",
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
            role = 50000,
            say = "story_800607_011",
            commends = {
                {
                    fadeIn = 0.5,
                    role = 50005,
                    fadePos = "right_4",
                    flipX = -1
                }
            }
        },
        {
            role = 50005,
            say = "story_800607_012",
            sayRoleName = "story_role_name_0"
        },
        {
            role = 50005,
            say = "story_800607_013"
        },
        {
            role = 0,
            say = "story_800607_014",
            commends = {
                {
                    move = "left_1",
                    role = 50000,
                    time = 0.7
                },
                {
                    move = "right_1",
                    role = 50005,
                    time = 0.7
                },
            }
        },
        {
            menu = {
                {
                    text = "story_800607_015",
                    jump = "Story_016"
                }
            }
        }
    },
    Story_016 = {
        {
            role = 50005,
            say = "story_800607_016",
            sayRoleName = "FA_ROLE_NAME_007"
        },
        {
            role = 50000,
            say = "story_800607_017"
        },
        {
            role = 50005,
            say = "story_800607_018"
        },
        {
            role = 50005,
            say = "story_800607_019"
        },
        {
            role = 50005,
            say = "story_800607_020"
        },
        {
            menu = {
                {
                    text = "story_800607_021",
                    jump = "Story_022"
                }
            }
        }
    },
    Story_022 = {
        {
            role = 50000,
            say = "story_800607_022"
        },
        {
            role = 50005,
            say = "story_800607_023"
        },
        {
            role = 50005,
            say = "story_800607_024"
        },
        {
            role = 50005,
            say = "story_800607_025"
        },
        {
            role = 0,
            say = "story_800607_026"
        },
        {
            role = 50005,
            say = "story_800607_027"
        },
        {
            role = 50005,
            say = "story_800607_028"
        },
        {
            menu = {
                {
                    text = "story_800607_029",
                    jump = "Story_030"
                }
            }
        }
    },
    Story_030 = {
        {
            role = 50000,
            say = "story_800607_030"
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
                    role = 50000
                },
                {
                    fadeOut = 0.3,
                    role = 50005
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