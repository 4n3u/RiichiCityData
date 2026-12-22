return {
    title = "story_300101_title",
    desc = "story_300101_desc",
    chapter_id = "300101",
    -- Controller = "MoStoryCtrl",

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
        -- 游客A
        [30001] = {
            role_id = 30002,
            name = "story_role_name_300101",
            sex = 1,
            custom = "npc_30002"
        },
        -- 游客B
        [30002] = {
            role_id = 30004,
            name = "story_role_name_300102",
            sex = 2,
            custom = "npc_30004"
        },
        -- 游客C
        [30003] = {
            role_id = 30007,
            name = "story_role_name_300103",
            sex = 2,
            custom = "npc_30007"
        },
        -- 广播
        [30004] = {
            role_id = 0,
            name = "story_role_name_300104"
        },
        -- DORADORA
        [30000] = {
            role_id = 30000,
            name = "story_role_name_6",
            sex = 1,
            custom = "npc_30000"
        }
    },

    StoryStart = {
        -- 入场 - 黑屏处理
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
                    setSayDialog = "GuideSayDialog",
                },
                {
                    delay = 1.3
                },
            }
        },
        {
            role = 0,
            say = "story_300101_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "amb_aircarft",
                    time = 3
                }
            }
        },
        {
            role = 0,
            say = "story_300101_002"
        },
        -- 场景切换
        {
            commends = {
                {
                    scene = "bg_cabin",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_300101_003"
        },
        {
            role = 30001,
            say = "story_300101_004",
            bubble = "say"
        },
        {
            role = 30001,
            say = "story_300101_005"
        },
        {
            role = 30002,
            say = "story_300101_006"
        },
        {
            role = 30002,
            say = "story_300101_007"
        },
        {
            role = 30003,
            say = "story_300101_008",
            bubble = "shock"
        },
        {
            role = 30003,
            say = "story_300101_009"
        },
        {
            role = 30001,
            say = "story_300101_010",
        },
        {
            role = 30002,
            say = "story_300101_011",
            bubble = "doubt"
        },
        {
            role = 30003,
            say = "story_300101_012"
        },
        -- 此处插入广播提示音
        {
            role = 30004,
            say = "story_300101_013",
            commends = {
                {
                    soundEffect = "se_aircarft_tip"
                },
                {
                    delay = 3
                }
            }
        },
        {
            role = 30004,
            say = "story_300101_014"
        },
        {
            role = 30004,
            say = "story_300101_015"
        },
        {
            role = 30004,
            say = "story_300101_016"
        },
        -- 角色退场，场景变黑
        {
            commends = {
                {
                    scene = "black",
                    transition = "blur",
                    time = 2
                }
            },
        },
        {
            role = 0,
            say = "story_300101_017"
        },
        {
            role = 0,
            say = "story_300101_018"
        },
        {
            role = 0,
            say = "story_300101_019"
        },
        {
            role = 0,
            say = "story_300101_020"
        },
        -- CG1:对局
        {
            commends = {
                {
                    scene = "cg_300101_1",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_300101_021"
        },
        {
            role = 0,
            say = "story_300101_022"
        },
        -- CG2：剪影
        {
            commends = {
                {
                    scene = "black",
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
                    scene = "cg_300101_2",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_300101_023"
        },
        {
            role = 0,
            say = "story_300101_024"
        },
        -- CG3：BOSS
        {
            commends = {
                {
                    scene = "black",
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
                    scene = "cg_300101_3",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_300101_025"
        },
        {
            role = 0,
            say = "story_300101_026"
        },
        -- 黑屏
        {
            commends = {
                {
                    scene = "black",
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
            say = "story_300101_027"
        },
        {
            role = 0,
            say = "story_300101_028"
        },
        {
            role = 0,
            say = "story_300101_029"
        },

        -- 过度
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    scene = "black",
                    transition = "blur",
                    time = 1.5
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
                    scene = "bg_entry",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 30000,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30000,
            say = "story_300101_030",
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
            role = 30000,
            say = "story_300101_031"
        },
        {
            role = 30000,
            say = "story_300101_032"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30000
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