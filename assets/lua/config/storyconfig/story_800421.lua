-- 角色已标识
-- 诺艾尔 - 第五章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化

return {
    title = "story_800421_title",
    desc = "story_800421_desc",
    chapter_id = "800421",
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
        [30007] = {
            role_id = 0,
            model = 0,
            name = "story_role_name_800419",
            sex = 2,
            custom = "npc_30007"
        }
    },

    -- 角色ID暂用：
    -- 10001：白河萤
    -- 10002：陵祈
    -- 10003：克罗艾
    -- 10028：诺埃尔
    -- 10005：母亲
    -- 10006：女高中生
    -- 10007：小孩
    -- 10008：女大学生
    -- 30007：店主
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
            say = "story_800421_001",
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
                    scene = "bg_mo_char4_ep5_1",
                    transition = "blur",
                    time = 2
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
                    role = 10028,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10028,
            say = "story_800421_002",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep5_001",
                    role = 10028
                },
                {
                    bgm = "bgm_mo_Fairy",
                    time = 3,
                    loopStart = 16.32,
                    loopEnd = 97.519,
                }
            }
        },
        {
            role = 0,
            say = "story_800421_003"
        },
        {
            role = 0,
            say = "story_800421_004"
        },
        {
            role = 0,
            say = "story_800421_005"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10028
                },
                {
                    scene = "bg_mo_plot_bg_icon_gold",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_800421_006",
        },
        {
            role = 0,
            say = "story_800421_007"
        },
        {
            role = 30007,
            say = "story_800421_008"
        },
        {
            commends = {
                {
                    scene = "bg_mo_char4_ep5_1",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30007,
                    fadePos = "right_4"
                },
                {
                    fadeIn = 0,
                    role = 10028,
                    fadePos = "left_4"
                },
                {
                    move = "left_1",
                    role = 10028,
                    time = 0.7
                },
                {
                    move = "right_1",
                    role = 30007,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800421_009"
        },
        {
            role = 10028,
            say = "story_800421_010",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep5_002",
                    role = 10028
                }
            }
        },
        {
            role = 30007,
            say = "story_800421_011"
        },
        {
            role = 0,
            say = "story_800421_012"
        },
        {
            role = 10028,
            say = "story_800421_013",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep5_003",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800421_014"
        },
        {
            role = 30007,
            say = "story_800421_015"
        },
        {
            role = 0,
            say = "story_800421_016"
        },
        {
            role = 30007,
            say = "story_800421_017"
        },
        {
            role = 0,
            say = "story_800421_018"
        },
        {
            role = 10028,
            say = "story_800421_019",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep5_004",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800421_020"
        },
        {
            role = 0,
            say = "story_800421_021"
        },
        {
            role = 0,
            say = "story_800421_022"
        },
        {
            role = 0,
            say = "story_800421_023"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10028,
                },
                {
                    fadeOut = 0.3,
                    role = 30007
                },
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
                    scene = "bg_mo_char4_ep5_2",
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
            say = "story_800421_024"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10028,
                    fadePos = "center",
                    state = "smile"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10028,
            say = "story_800421_025",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep5_005",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800421_026"
        },
        {
            role = 0,
            say = "story_800421_027"
        },
        {
            role = 0,
            say = "story_800421_028"
        },
        {
            menu = {
                {
                    text = "story_800421_029",
                    jump = "Story_030"
                }
            }
        }
    },
    Story_030 = {
        {
            role = 10028,
            say = "story_800421_030",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep5_006",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800421_031"
        },
        {
            role = 10028,
            say = "story_800421_032",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep5_007",
                    role = 10028
                }
            }
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10028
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