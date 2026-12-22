-- 角色已标识
-- 萤 - 第二章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化

return {
    title = "story_800403_title",
    desc = "story_800403_desc",
    chapter_id = "800403",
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
        [30001] = {
            role_id = 0,
            model = 0,
            name = "story_role_name_800409",
            sex = 2,
            custom = "npc_30001"
        }
    },

    -- 角色ID暂用：
    -- 10025：白河萤
    -- 10002：陵祈
    -- 10003：克罗艾
    -- 10004：诺埃尔
    -- 20001：健
    -- 30001：教授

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
            say = "story_800403_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        -- 角色和场景入场
        {
            commends = {
                {
                    scene = "bg_mo_char1_ep2_1",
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
            say = "story_800403_002",
            commends = {
                {
                    bgm = "bgm_mo_With_memories_LP",
                    loopStart = 10.324,
                    loopEnd = 178.773,
                    time = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800403_003"
        },
        {
            role = 0,
            say = "story_800403_004"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 30001,
                    fadePos = "right_1"
                },
                {
                    fadeIn = 0.5,
                    role = 10025,
                    fadePos = "left_1",
                    state = "however"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30001,
            say = "story_800403_005"
        },
        {
            role = 10025,
            say = "story_800403_006",
            bubble = "trouble",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep2_001",
                    role = 10025
                }
            }
        },
        {
            role = 0,
            say = "story_800403_007"
        },
        {
            role = 0,
            say = "story_800403_008"
        },
        {
            role = 0,
            say = "story_800403_009"
        },
        {
            role = 0,
            say = "story_800403_010"
        },
        {
            role = 0,
            say = "story_800403_011"
        },
        {
            role = 30001,
            say = "story_800403_012"
        },
        {
            role = 10025,
            say = "story_800403_013",
            bubble = "shock",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep2_002",
                    role = 10025
                }
            }
        },
        {
            role = 0,
            say = "story_800403_014"
        },
        {
            role = 0,
            say = "story_800403_015",
        },
        {
            role = 10025,
            say = "story_800403_016",
            bubble = "doubt",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep2_003",
                    role = 10025
                }
            }
        },
        {
            role = 30001,
            say = "story_800403_017"
        },
        {
            role = 10025,
            say = "story_800403_018",
            state = "normal",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep2_004",
                    role = 10025
                }
            }
        },
        {
            role = 30001,
            say = "story_800403_019"
        },
        {
            role = 10025,
            say = "story_800403_020",
            state = "however",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep2_005",
                    role = 10025
                }
            }
        },
        {
            role = 30001,
            say = "story_800403_021"
        },
        {
            role = 10025,
            say = "story_800403_022",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep2_006",
                    role = 10025
                }
            }
        },
        {
            role = 30001,
            say = "story_800403_023"
        },
        {
            role = 10025,
            say = "story_800403_024",
            state = "normal",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep2_007",
                    role = 10025
                }
            }
        },
        {
            role = 30001,
            say = "story_800403_025"
        },
        {
            role = 0,
            say = "story_800403_026",
        },
        {
            role = 10025,
            say = "story_800403_027",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep2_008",
                    role = 10025
                }
            }
        },
        {
            role = 0,
            say = "story_800403_028"
        },
        {
            role = 0,
            say = "story_800403_029"
        },
        {
            role = 0,
            say = "story_800403_030"
        },
        {
            role = 0,
            say = "story_800403_031"
        },
        {
            role = 10025,
            say = "story_800403_032",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep2_009",
                    role = 10025
                }
            }
        },
        {
            commends = {
                {
                    move = "left_4",
                    time = 0.5,
                    effect = "run",
                    role = 10025
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10025
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            role = 0,
            say = "story_800403_033"
        },
        {
            role = 0,
            say = "story_800403_034"
        },
        {
            role = 0,
            say = "story_800403_035"
        },
        {
            role = 0,
            say = "story_800403_036"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10025
                },
                {
                    fadeOut = 0.3,
                    role = 30001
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