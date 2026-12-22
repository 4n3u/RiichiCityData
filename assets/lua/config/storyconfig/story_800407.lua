-- 角色已标识
-- 祈 - 第一章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化

return {
    title = "story_800407_title",
    desc = "story_800407_desc",
    chapter_id = "800407",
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
        [30002] = {
            role_id = 0,
            model = 0,
            name = "story_role_name_800410",
            sex = 1,
            custom = "npc_30002"
        }
    },

    -- 角色ID暂用：
    -- 10001：白河萤
    -- 10026：陵祈
    -- 10003：克罗艾
    -- 10004：诺埃尔
    -- 30002：母亲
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
            say = "story_800407_001",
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
                    scene = "bg_mo_char2_ep1_1",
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
                    role = 30002,
                    fadePos = "right_1"
                },
                {
                    fadeIn = 0.5,
                    role = 10026,
                    fadePos = "left_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_800407_002",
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
            say = "story_800407_003"
        },
        {
            role = 30002,
            say = "story_800407_004"
        },
        {
            role = 10026,
            say = "story_800407_005",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep1_001",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800407_006"
        },
        {
            role = 0,
            say = "story_800407_007"
        },
        {
            role = 0,
            say = "story_800407_008"
        },
        {
            role = 30002,
            say = "story_800407_009"
        },
        {
            role = 10026,
            say = "story_800407_010",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep1_002",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800407_011"
        },
        {
            role = 10026,
            say = "story_800407_012",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep1_003",
                    role = 10026
                }
            }
        },
        {
            role = 30002,
            say = "story_800407_013"
        },
        {
            role = 10026,
            say = "story_800407_014",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep1_004",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800407_015"
        },
        {
            role = 30002,
            say = "story_800407_016"
        },
        {
            role = 0,
            say = "story_800407_017"
        },
        {
            role = 30002,
            say = "story_800407_018"
        },
        {
            role = 10026,
            say = "story_800407_019",
            bubble = "trouble",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep1_005",
                    role = 10026
                }
            }
        },
        {
            role = 30002,
            say = "story_800407_020"
        },
        {
            role = 10026,
            say = "story_800407_021",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep1_006",
                    role = 10026
                }
            }
        },
        {
            role = 30002,
            say = "story_800407_022"
        },
        {
            role = 10026,
            say = "story_800407_023",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep1_007",
                    role = 10026
                }
            }
        },
        {
            role = 30002,
            say = "story_800407_024"
        },
        {
            role = 30002,
            say = "story_800407_025"
        },
        {
            role = 10026,
            say = "story_800407_026",
            state = "happy",
            bubble = "kirakira",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep1_008",
                    role = 10026
                }
            }
        },
        {
            role = 30002,
            say = "story_800407_027"
        },
        {
            role = 10026,
            say = "story_800407_028",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep1_009",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800407_029"
        },
        {
            role = 10026,
            say = "story_800407_030",
            state = "normal",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep1_010",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800407_031"
        },
        {
            role = 30002,
            say = "story_800407_032"
        },
        {
            role = 0,
            say = "story_800407_033"
        },
        {
            role = 30002,
            say = "story_800407_034"
        },
        {
            role = 10026,
            say = "story_800407_035",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep1_011",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800407_036"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10026,
                },
                {
                    fadeOut = 0.3,
                    role = 30002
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