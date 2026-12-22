-- 角色已标识
-- 克罗艾 - 第一章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化

return {
    title = "story_800412_title",
    desc = "story_800412_desc",
    chapter_id = "800412",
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
    -- 10001：白河萤
    -- 10002：陵祈
    -- 10027：克罗艾
    -- 10004：诺埃尔
    -- 10005：母亲
    -- 10006：女高中生
    -- 20001：健
    -- 20002：教授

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
                    setSayDialog = "MoSayDialog"
                },
                {
                    delay = 1.3
                },
            }
        },
        {
            role = 0,
            say = "story_800412_001",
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
            commends = {
                {
                    scene = "bg_mo_char3_ep1_1",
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
            say = "story_800412_002",
            commends = {
                {
                    bgm = "bgm_mo_Chloe_I_Senior",
                    loopStart = 21.18,
                    loopEnd = 142.444,
                    time = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800412_003"
        },
        {
            role = 10027,
            say = "story_800412_004",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep1_001",
                    role = 10027
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10027,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_800412_005"
        },
        {
            role = 0,
            say = "story_800412_006"
        },
        {
            menu = {
                {
                    text = "story_800412_007",
                    jump = "Story_008"
                }
            }
        }
    },
    Story_008 = {
        {
            role = 10027,
            say = "story_800412_008",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep1_002",
                    role = 10027
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800412_009",
                    jump = "Story_010"
                }
            }
        }
    },
    Story_010 = {
        {
            role = 10027,
            say = "story_800412_010",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep1_003",
                    role = 10027
                }
            }
        },
        {
            role = 0,
            say = "story_800412_011"
        },
        {
            role = 10027,
            say = "story_800412_012",
            bubble = "amazed",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep1_004",
                    role = 10027
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800412_013",
                    jump = "Story_014"
                }
            }
        }
    },
    Story_014 = {
        {
            role = 0,
            say = "story_800412_014"
        },
        {
            role = 0,
            say = "story_800412_015"
        },
        {
            role = 0,
            say = "story_800412_016"
        },
        {
            menu = {
                {
                    text = "story_800412_017",
                    jump = "Story_018"
                }
            }
        }
    },
    Story_018 = {
        {
            role = 10027,
            say = "story_800412_018",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep1_005",
                    role = 10027
                }
            }
        },
        {
            role = 0,
            say = "story_800412_019"
        },
        {
            menu = {
                {
                    text = "story_800412_020",
                    jump = "Story_021"
                }
            }
        }
    },
    Story_021 = {
        {
            role = 0,
            say = "story_800412_021"
        },
        {
            role = 10027,
            say = "story_800412_022",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep1_006",
                    role = 10027
                }
            }
        },
        {
            role = 0,
            say = "story_800412_023"

        },
        {
            role = 0,
            say = "story_800412_024"
        },
        {
            role = 10027,
            say = "story_800412_025",
            state = "happy",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep1_007",
                    role = 10027
                }
            }
        },
        {
            role = 0,
            say = "story_800412_026"
        },
        {
            role = 10027,
            say = "story_800412_027",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep1_008",
                    role = 10027
                }
            }
        },
        {
            role = 0,
            say = "story_800412_028"
        },
        {
            role = 0,
            say = "story_800412_029"
        },
        {
            role = 0,
            say = "story_800412_030"
        },
        {
            menu = {
                {
                    text = "story_800412_031",
                    jump = "Story_032"
                }
            }
        }
    },
    Story_032 = {
        {
            role = 10027,
            say = "story_800412_032",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep1_009",
                    role = 10027
                }
            }
        },
        {
            role = 0,
            say = "story_800412_033"
        },
        {
            role = 0,
            say = "story_800412_034"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10027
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