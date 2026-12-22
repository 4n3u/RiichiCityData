-- 角色已标识
-- 克罗艾 - 第五章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化

return {
    title = "story_800416_title",
    desc = "story_800416_desc",
    chapter_id = "800416",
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
        },
        [99999] = {
            role_id = 0,
            sex = 2,
            name = "story_role_name_800416"
        },
        [99998] = {
            role_id = 0,
            sex = 1,
            name = "story_role_name_800417"
        }
    },


    -- 角色ID暂用：
    -- 10001：白河萤
    -- 10002：陵祈
    -- 10027：克罗艾
    -- 10004：诺埃尔
    -- 10005：母亲
    -- 10006：女高中生
    -- 10007：小孩
    -- 20001：健
    -- 20002：教授
    -- 20003：青年
    -- 20004：前辈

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
            say = "story_800416_001",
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
                    scene = "bg_mo_char3_ep5_1",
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
            role = 99999,
            say = "story_800416_002"
        },
        {
            role = 99998,
            say = "story_800416_003",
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
            say = "story_800416_004"
        },
        {
            role = 10027,
            say = "story_800416_005",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep5_001",
                    role = 10027
                }
            }
        },
        {
            role = 99998,
            say = "story_800416_006"
        },
        {
            menu = {
                {
                    text = "story_800416_007",
                    jump = "Story_008"
                }
            }
        }
    },
    Story_008 = {
        {
            role = 0,
            say = "story_800416_008"
        },
        {
            role = 0,
            say = "story_800416_009"
        },
        {
            role = 0,
            say = "story_800416_010"
        },
        {
            role = 0,
            say = "story_800416_011"
        },
        {
            role = 0,
            say = "story_800416_012"
        },
        {
            role = 0,
            say = "story_800416_013",
            commends = {
                {
                    scene = "black",
                    transition = "blur",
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
                    scene = "bg_mo_char3_ep5_2",
                    transition = "blur",
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800416_014"
        },
        {
            role = 0,
            say = "story_800416_015"
        },
        {
            role = 10027,
            say = "story_800416_016",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep5_002",
                    role = 10027
                }
            }
        },
        {
            role = 0,
            say = "story_800416_017"
        },
        {
            role = 0,
            say = "story_800416_018"
        },
        {
            role = 0,
            say = "story_800416_019"
        },
        {
            role = 0,
            say = "story_800416_020",
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10027,
                    fadePos = "center"
                }
            }
        },
        {
            role = 10027,
            say = "story_800416_021",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep5_003",
                    role = 10027
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800416_022",
                    jump = "Story_023"
                }
            }
        }
    },
    Story_023 = {
        {
            role = 10027,
            say = "story_800416_023",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep5_004",
                    role = 10027
                }
            }
        },
        {
            role = 0,
            say = "story_800416_024"
        },
        {
            role = 0,
            say = "story_800416_025"
        },
        {
            role = 0,
            say = "story_800416_026"
        },
        {
            role = 0,
            say = "story_800416_027"
        },
        {
            role = 0,
            say = "story_800416_028"
        },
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