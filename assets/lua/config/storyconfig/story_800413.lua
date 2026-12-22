-- 角色已标识
-- 克罗艾 - 第二章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化

return {
    title = "story_800413_title",
    desc = "story_800413_desc",
    chapter_id = "800413",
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
        [30004] = {
            role_id = 0,
            model = 0,
            name = "story_role_name_800414",
            sex = 2,
            custom = "npc_30004"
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
    -- 30004：青年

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
            say = "story_800413_001",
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
                    scene = "bg_mo_char3_ep2_1",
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
            say = "story_800413_002",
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
            say = "story_800413_003"
        },
        {
            role = 0,
            say = "story_800413_004"
        },
        {
            role = 0,
            say = "story_800413_005"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30004,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30004,
            say = "story_800413_006"
        },
        {
            role = 0,
            say = "story_800413_007"
        },
        {
            menu = {
                {
                    text = "story_800413_008",
                    jump = "Story_009"
                }
            }
        }
    },
    Story_009 = {
        {
            role = 30004,
            say = "story_800413_009"
        },
        {
            menu = {
                {
                    text = "story_800413_010",
                    jump = "Story_011"
                }
            }
        }
    },
    Story_011 = {
        {
            role = 0,
            say = "story_800413_011"
        },
        {
            role = 30004,
            say = "story_800413_012"
        },
        {
            role = 0,
            say = "story_800413_013"
        },
        {
            role = 10027,
            say = "story_800413_014",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep2_001",
                    role = 10027
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10027,
                    fadePos = "left_4"
                },
                {
                    move = "left_1",
                    role = 10027,
                    time = 0.5
                },
                {
                    move = "right_1",
                    role = 30004,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800413_015",
                    jump = "Story_016"
                }
            }
        }
    },
    Story_016 = {
        {
            role = 30004,
            say = "story_800413_016"
        },
        {
            role = 0,
            say = "story_800413_017"
        },
        {
            role = 10027,
            say = "story_800413_018",
            bubble = "doubt",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep2_002",
                    role = 10027
                }
            }
        },
        {
            role = 30004,
            say = "story_800413_019"
        },
        {
            role = 0,
            say = "story_800413_020"
        },
        {
            role = 10027,
            say = "story_800413_021",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep2_003",
                    role = 10027
                }
            }
        },
        {
            role = 30004,
            say = "story_800413_022",
            bubble = "angry"
        },
        {
            role = 10027,
            say = "story_800413_023",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep2_004",
                    role = 10027
                }
            }
        },
        {
            role = 0,
            say = "story_800413_024"
        },
        {
            role = 30004,
            say = "story_800413_025"
        },
        {
            role = 0,
            say = "story_800413_026"
        },
        {
            role = 0,
            say = "story_800413_027"
        },
        {
            role = 30004,
            say = "story_800413_028"
        },
        {
            role = 0,
            say = "story_800413_029"
        },
        {
            role = 0,
            say = "story_800413_030"
        },
        {
            role = 0,
            say = "story_800413_031"
        },
        {
            role = 0,
            say = "story_800413_032"
        },
        {
            role = 0,
            say = "story_800413_033"
        },
        {
            role = 0,
            say = "story_800413_034"
        },
        {
            role = 10027,
            say = "story_800413_035",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep2_005",
                    role = 10027
                }
            }
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10027
                },
                {
                    fadeOut = 0.3,
                    role = 30004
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