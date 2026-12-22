return {
    title = "story_800609_title",
    desc = "story_800609_desc",
    chapter_id = "800609",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    
    Controller = "WhiteLoverCtrl",
    coverRole = {50000},
    coverBg = "center_levelinformation_story_bg_05",


    Actors = {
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
                    setSayDialog = "WhiteLoverSayDialog",
                },
                {
                    setOptionsDialog = "WhiteLoverOptionsDialog",
                },
                {
                    scene = "bg_church",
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
                    fadeIn = 0.7,
                    role = 50000,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.7,
                    role = 50003,
                    fadePos = "right_1",
                    flipX = -1,
                    state = "zhoumei"
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_church",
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
            say = "story_800609_001",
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
            say = "story_800609_002"
        },
        {
            role = 50003,
            say = "story_800609_003"
        },
        {
            role = 0,
            say = "story_800609_004",
            commends = {
                {
                    fadeOut = 1.5,
                    role = 50003
                }
            }
        },
        {
            role = 50000,
            say = "story_800609_005",
        },
        {
            role = 50000,
            say = "story_800609_006",
        },
        {
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    scene = "",
                    transition = "black",
                    time = 3,
                },
                {
                    pauseBgm = true,
                    time = 3
                },
                {
                    delay = 1.5
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_mansion",
                    transition = "blur",
                    time = 1.5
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
                    role = 50001,
                    fadePos = "right_1",
                    flipX = -1
                },
                {
                    bgm = "bgm_mansion",
                    time = 2
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 50001,
            say = "story_800609_007",
            bubble = "shock",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        -- 表情切换
        -- 啊……您手中的那个，是圣者之心，也就是说……
        {
            role = 50001,
            say = "story_800609_008",
            state = "nanguo"
            
        },
        {
            role = 50001,
            say = "story_800609_009"
        },
        -- 表情切换
        -- 恭喜您，想必这样一来，您就终于能填补自己的空缺了吧！
        {
            role = 50001,
            say = "story_800609_010",
            state = "weixiao"
        },
        {
            role = 50000,
            say = "story_800609_011"
        },
        -- 表情切换
        -- 哎？
        {
            role = 50001,
            say = "story_800609_012",
            state = "yihuo"
        },
        {
            role = 50000,
            say = "story_800609_013"
        },
        {
            role = 50001,
            say = "story_800609_014"
        },
        {
            role = 50000,
            say = "story_800609_015"
        },
        -- 表情切换
        -- ——我的人偶师。
        {
            role = 50000,
            say = "story_800609_016",
            state = "WEIXIAO"
        },
        {
            role = 50000,
            say = "story_800609_017"
        },
        {
            role = 50000,
            say = "story_800609_018"
        },
        -- 表情切换
        -- 原来如此，万物对心与生命的定义，因信仰与自身所求而不尽相同。
        {
            role = 50001,
            say = "story_800609_019",
            state = "weixiao"
        },
        {
            role = 50001,
            say = "story_800609_020"
        },
        -- 表情切换
        -- 帮我一件事，好吗？
        {
            role = 50000,
            say = "story_800609_021",
            state = "normal"
        },
        {
            role = 50001,
            say = "story_800609_022"
        },
        {
            role = 0,
            say = "story_800609_023"
        },
        {
            role = 50000,
            say = "story_800609_024"
        },
        {
            role = 50000,
            say = "story_800609_025"
        },
        -- 表情切换
        -- ……我明白。
        {
            role = 50001,
            say = "story_800609_026",
            state = "normal"
        },
        {
            role = 50000,
            say = "story_800609_027",
        },
        -- 表情切换
        -- 呵呵~正巧，我也刚好打算离开这里，去世界各地旅行，行李都已收拾妥当。
        {
            role = 50001,
            say = "story_800609_028",
            state = "weixiao"
        },
        {
            role = 50001,
            say = "story_800609_029"
        },
        -- 表情切换
        -- 嗯。
        {
            role = 50000,
            say = "story_800609_030",
            state = "WEIXIAO"

        },
        -- 表情切换
        -- 那个，请容许我的好奇……
        {
            role = 50001,
            say = "story_800609_031",
            state = "yihuo"
        },
        -- 表情切换
        -- 接下来……
        {
            role = 50000,
            say = "story_800609_032",
            state = "normal"
        },
        {
            commends = {
                {
                    scene = "",
                    time = 1.5,
                    transition = "blur"
                },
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
        -- CG运镜插入
        {
            commends = {
                {
                    shot = {
                        {
                            path = {104},
                            time = 0,
                            focal = 1.1
                        }
                    }
                },
                {
                    delay = 0.3
                },
                {
                    scene = "cg_800609_1",
                    time = 4,
                    transition = "blur"
                },
                {
                    delay = 1
                },
                {
                    shot = {
                        {
                            path = {104,106},
                            time = 8,
                            focal = 1.1,
                            type = "line"
                        }
                    }
                },
                {
                    delay = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800609_033",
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
            say = "story_800609_034"
        },
        {
            role = 0,
            say = "story_800609_035"
        },
        {
            role = 0,
            say = "story_800609_036",
            commends = {
                {
                    scene = "",
                    transition = "black",
                    time = 5
                }
            }
        },
        {
            role = 50000,
            say = "story_800609_037"
        },
        {
            role = 50000,
            say = "story_800609_038"
        },
        {
            role = 50000,
            say = "story_800609_039"
        },
        {
            role = 50000,
            say = "story_800609_040"
        },
        {
            role = 50000,
            say = "story_800609_041"
        },
        {
            role = 50000,
            say = "story_800609_042"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                },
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
        }
    }
}