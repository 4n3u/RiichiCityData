return {
    title = "story_800608_title",
    desc = "story_800608_desc",
    chapter_id = "800608",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },


    Controller = "WhiteLoverCtrl",
    coverBg = "center_levelinformation_story_bg_01",
    coverRole = {50003},

    Actors = {
        -- 钰烛-青年
        [10024] = {
            role_id = 10024,
            skin_id = 1002401,
            name = "role_name_10024",
            sex = 1,
            scale = {x = 1.05,y = 1.05},
            offset = {x = -60, y = -50}
        },
        [500000] = {
            role_id = 10013,
            name = "FA_ROLE_NAME_001",
            sex = 1,
            custom = "npc_50000_0"
        },
        [50000] = {
            role_id = 10013,
            name = "FA_ROLE_NAME_001",
            sex = 1,
            custom = "npc_50000",
            scale = {x = 1,y = 1},
            offset = {x = -80, y = 0}
        },
        [50003] = {
            role_id = 10006,
            name = "FA_ROLE_NAME_005",
            sex = 1,
            custom = "npc_50003"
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
                    setSayDialog = "GuideSayDialog"
                },
                {
                    scene = "bg_bedroom",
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
                    bgm = "bgm_daily",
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
            say = "story_800608_001",
            commends = {
                {
                    soundEffect = "se_alarm_clock",
                },
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true
                },
                {
                    delay = 4
                },
                
            }
        },
        {
            role = 0,
            say = "story_800608_002",
        },
        {
            menu = {
                {
                    text = "story_800608_003",
                    jump = "Story_004"
                }
            }
        }
    },
    Story_004 = {
        -- 此处插入人偶图片
        {
            commends = {
                {
                    fadeIn = 0.7,
                    role = 500000,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_800608_004",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_800608_005",
                    jump = "Story_006"
                }
            }
        }
    },
    Story_006 = {
        {
            role = 0,
            say = "story_800608_006",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_800608_007",
                    jump = "Story_008"
                }
            }
        }
    },
    Story_008 = {
        {
            role = 0,
            say = "story_800608_008",
            gray = "none"
        },
        -- 敲门声
        {
            role = 0,
            say = "story_800608_009",
            commends = {
                {
                    soundEffect = "se_door_knock",
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10024,
            say = "story_800608_010",
        },
        {
            role = 0,
            say = "story_800608_011"
        },
        {
            menu = {
                {
                    text = "story_800608_012",
                    jump = "Story_013"
                }
            }
        }
    },
    Story_013 = {
        {
            role = 0,
            say = "story_800608_013",
            commends = {
                {
                    fadeOut = 0.5,
                    role = 500000
                },
            }
        },
        {
            role = 0,
            say = "story_800608_014"
        },
        -- 场景切换
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    scene = "",
                    time = 2,
                    transition = "blur"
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
                    time = 2,
                    transition = "blur"
                },
                {
                    delay = 2
                }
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
                    role = 50003,
                    fadePos = "right_1",
                    flipX = -1
                },
                {
                    bgm = "bgm_church",
                    time = 3
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 50000,
            say = "story_800608_015",
            commends = {
                {
                    setSayDialog = "WhiteLoverSayDialog",
                },
                {
                    setOptionsDialog = "WhiteLoverOptionsDialog",
                },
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
            say = "story_800608_016"
        },
        {
            role = 0,
            say = "story_800608_017"
        },
        {
            role = 0,
            say = "story_800608_018"
        },
        {
            role = 50000,
            say = "story_800608_019"
        },
        {
            role = 50003,
            say = "story_800608_020"
        },
        {
            role = 50003,
            say = "story_800608_021"
        },
        {
            role = 50000,
            say = "story_800608_022"
        },
        -- 表情切换
        {
            role = 50003,
            say = "story_800608_023",
            state = "wuyu",
            
        },
        {
            role = 50003,
            say = "story_800608_024"
        },
        -- 表情切换
        -- 放弃那些无聊的幻想，加入我吧，小人偶，
        {
            role = 50003,
            say = "story_800608_025",
            state = "xiao"
        },
        {
            role = 50003,
            say = "story_800608_026"
        },
        {
            role = 50000,
            say = "story_800608_027"
        },
        {
            role = 50003,
            say = "story_800608_028"
        },
        {
            role = 50000,
            say = "story_800608_029"
        },
        -- 表情切换
        -- 哈？
        {
            role = 50003,
            say = "story_800608_030",
            state = "zhoumei"
        },
        {
            role = 50000,
            say = "story_800608_031"
        },
        {
            role = 50000,
            say = "story_800608_032"
        },
        -- 表情切换
        -- ……果然，无论外表再如何精致
        {
            role = 50003,
            say = "story_800608_033",
            state = "normal"
        },
        -- 表情切换
        -- 不过没关系
        {
            role = 50003,
            say = "story_800608_034",
            state = "wunai"
        },
        {
            role = 50000,
            say = "story_800608_035"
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
                    role = 50003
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