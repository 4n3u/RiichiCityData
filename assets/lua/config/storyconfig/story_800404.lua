-- 角色已标识
-- 萤 - 第三章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化

return {
    title = "story_800404_title",
    desc = "story_800404_desc",
    chapter_id = "800404",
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
            say = "story_800404_001",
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
                    scene = "bg_mo_char1_ep3_1",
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
            say = "story_800404_002",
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
            say = "story_800404_003"
        },
        {
            role = 10025,
            say = "story_800404_004",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep3_001",
                    role = 10025
                }
            }
        },
        {
            role = 0,
            say = "story_800404_005"
        },
        {
            role = 0,
            say = "story_800404_006"
        },
        {
            role = 0,
            say = "story_800404_007"
        },
        {
            role = 0,
            say = "story_800404_008"
        },
        {
            role = 0,
            say = "story_800404_009"
        },
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 10025
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10025,
            say = "story_800404_010",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep3_002",
                    role = 10025
                }
            }
        },
        {
            role = 0,
            say = "story_800404_011"
        },
        {
            role = 0,
            say = "story_800404_012"
        },
        {
            role = 0,
            say = "story_800404_013"
        },
        {
            role = 0,
            say = "story_800404_014"
        },
        {
            role = 0,
            say = "story_800404_015"
        },
        {
            role = 0,
            say = "story_800404_016"
        },
        {
            role = 0,
            say = "story_800404_017"
        },
        {
            role = 0,
            say = "story_800404_018"
        },
        {
            role = 0,
            say = "story_800404_019"
        },
        {
            role = 10025,
            say = "story_800404_020",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep3_003",
                    role = 10025
                }
            }
        },
        {
            role = 10025,
            say = "story_800404_021",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep3_004",
                    role = 10025
                }
            }
        },
        {
            role = 0,
            say = "story_800404_022"
        },
        {
            role = 0,
            say = "story_800404_023"
        },
        {
            role = 0,
            say = "story_800404_024"
        },
        {
            role = 0,
            say = "story_800404_025"
        },
        {
            role = 10025,
            say = "story_800404_026",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep3_005",
                    role = 10025
                }
            }
        },
        {
            role = 0,
            say = "story_800404_027"
        },
        {
            role = 10025,
            say = "story_800404_028",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep3_006",
                    role = 10025
                }
            }
        },
        {
            role = 10025,
            say = "story_800404_029",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep3_007",
                    role = 10025
                }
            }
        },
        {
            role = 10025,
            say = "story_800404_030",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep3_008",
                    role = 10025
                }
            }
        },
        -- 做一个黑屏的退场
        {
            commends = {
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