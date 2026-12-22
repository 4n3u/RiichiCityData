-- 角色已标识
-- 萤 - 第五章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化

return {
    title = "story_800406_title",
    desc = "story_800406_desc",
    chapter_id = "800406",
    Controller = "MoStoryCtrl",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        [10025] = {
            role_id = 10025,
            name = "story_role_name_800401"
        },
        [10026] = {
            role_id = 10026,
            name = "story_role_name_800402"
        },
        [10027] = {
            role_id = 10027,
            name = "story_role_name_800403"
        },
        [10028] = {
            role_id = 10028,
            name = "story_role_name_800404"
        }
    },

    -- 角色ID暂用：
    -- 10025：白河萤
    -- 10002：陵祈
    -- 10003：克罗艾
    -- 10004：诺埃尔
    -- 20001：健
    -- 20002：教授

    StoryStart = {
        -- 入场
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
                    setSayDialog = "MoSayDialog"
                },
                {
                    scene = "bg_mo_char1_ep5_1",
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
            say = "story_800406_001",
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
            say = "story_800406_002",
            commends = {
                {
                    bgm = "bgm_mo_Palpitation_AfterRain",
                    loopStart = 3.306,
                    loopEnd = 146.814,
                    time = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800406_003"
        },
        {
            role = 0,
            say = "story_800406_004"
        },
        {
            role = 0,
            say = "story_800406_005"
        },
        {
            role = 0,
            say = "story_800406_006"
        },
        {
            role = 0,
            say = "story_800406_007"
        },
        {
            role = 0,
            say = "story_800406_008"
        },
        {
            role = 0,
            say = "story_800406_009"
        },
        {
            role = 0,
            say = "story_800406_010"
        },
        {
            role = 0,
            say = "story_800406_011"
        },
        {
            role = 0,
            say = "story_800406_012"
        },
        {
            role = 0,
            say = "story_800406_013"
        },
        {
            role = 0,
            say = "story_800406_014"
        },
        {
            role = 0,
            say = "story_800406_015"
        },
        {
            role = 0,
            say = "story_800406_016"
        },
        {
            role = 0,
            say = "story_800406_017"
        },
        {
            role = 0,
            say = "story_800406_018"
        },
        {
            role = 0,
            say = "story_800406_019"
        },
        {
            role = 0,
            say = "story_800406_020"
        },
        {
            role = 0,
            say = "story_800406_021"
        },
        {
            role = 0,
            say = "story_800406_022"
        },
        {
            role = 0,
            say = "story_800406_023",
            commends = {
                {
                    scene = "bg_mo_plot_bg_icon_clock",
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
            say = "story_800406_024"
        },
        -- 过度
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
                    transition = "blur",
                    time = 0.7
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_mo_char1_ep5_1",
                    time = 1.5,
                    transition = "blur"
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10025,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_800406_025",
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
            role = 10025,
            say = "story_800406_026",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep5_001",
                    role = 10025
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800406_027",
                    jump = "Story_028"
                }
            }
        }
    },
    Story_028 = {
        {
            role = 10025,
            say = "story_800406_028",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep5_002",
                    role = 10025
                }
            }
        },
        {
            role = 0,
            say = "story_800406_029"
        },
        {
            role = 0,
            say = "story_800406_030"
        },
        {
            role = 0,
            say = "story_800406_031"
        },
        {
            role = 10025,
            say = "story_800406_032",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep5_003",
                    role = 10025
                }
            }
        },
        {
            role = 0,
            say = "story_800406_033"
        },
        {
            role = 10025,
            say = "story_800406_034",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep5_004",
                    role = 10025
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800406_035",
                    jump = "Story_036"
                }
            }
        }
    },
    Story_036 = {
        {
            role = 10025,
            say = "story_800406_036",
            state = "happy",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep5_005",
                    role = 10025
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800406_037",
                    jump = "Story_038"
                }
            }
        }
        
    },
    Story_038 = {
        {
            role = 0,
            say = "story_800406_038"
        },
        {
            role = 0,
            say = "story_800406_039"
        },
        {
            role = 0,
            say = "story_800406_040"
        },
        {
            role = 0,
            say = "story_800406_041"
        },
        {
            role = 10025,
            say = "story_800406_042",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep5_006",
                    role = 10025
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800406_043",
                    jump = "Story_044"
                }
            }
        }
    },
    Story_044 = {
        {
            role = 0,
            say = "story_800406_044"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10025,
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