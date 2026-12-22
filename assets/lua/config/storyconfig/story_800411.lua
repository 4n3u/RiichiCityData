-- 角色已标识
-- 祈 - 第五章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化

return {
    title = "story_800411_title",
    desc = "story_800411_desc",
    chapter_id = "800411",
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
    -- 10026：陵祈
    -- 10003：克罗艾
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
            say = "story_800411_001",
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
            say = "story_800411_002",
            commends = {
                {
                    bgm = "bgm_mo_Inori_sweet_note",
                    loopStart = 13.493,
                    loopEnd = 111.953,
                    time = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800411_003"
        },
        {
            role = 0,
            say = "story_800411_004"
        },
        {
            role = 0,
            say = "story_800411_005"
        },
        {
            role = 0,
            say = "story_800411_006"
        },
        {
            role = 0,
            say = "story_800411_007"
        },
        {
            role = 0,
            say = "story_800411_008"
        },
        {
            commends = {
                {
                    scene = "bg_mo_char2_ep5_1",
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
                    role = 10026,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_800411_009"
        },
        {
            role = 0,
            say = "story_800411_010"
        },
        {
            role = 0,
            say = "story_800411_011"
        },
        {
            role = 10026,
            say = "story_800411_012",
            state = "shy",
            bubble = "shy",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep5_001",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800411_013"
        },
        {
            role = 10026,
            say = "story_800411_014",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep5_002",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800411_015"
        },
        {
            role = 0,
            say = "story_800411_016"
        },
        {
            role = 0,
            say = "story_800411_017"
        },
        {
            commends = {
                {
                    scene = "bg_mo_char2_ep5_2",
                    transition = "blur",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_800411_018"
        },
        {
            role = 0,
            say = "story_800411_019"
        },
        {
            role = 0,
            say = "story_800411_020"
        },
        {
            role = 0,
            say = "story_800411_021"
        },
        {
            role = 0,
            say = "story_800411_022"
        },
        {
            role = 0,
            say = "story_800411_023"
        },
        {
            role = 10026,
            say = "story_800411_024",
            state = "normal",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep5_003",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800411_025"
        },
        {
            role = 0,
            say = "story_800411_026"
        },
        {
            role = 10026,
            say = "story_800411_027",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep5_004",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800411_028"
        },
        {
            role = 10026,
            say = "story_800411_029",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep5_005",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800411_030"
        },
        {
            role = 0,
            say = "story_800411_031"
        },
        {
            role = 0,
            say = "story_800411_032"
        },
        {
            role = 0,
            say = "story_800411_033"
        },
        {
            role = 0,
            say = "story_800411_034"
        },
        {
            role = 0,
            say = "story_800411_035"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10026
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