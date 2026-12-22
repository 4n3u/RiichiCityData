-- 角色已标识
-- 诺艾尔 - 第二章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化

return {
    title = "story_800418_title",
    desc = "story_800418_desc",
    chapter_id = "800418",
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
        [30006] = {
            role_id = 0,
            model = 0,
            name = "story_role_name_800418",
            sex = 1,
            custom = "npc_30006"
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
    -- 30006：女大学生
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
            say = "story_800418_001",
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
                    scene = "bg_mo_char4_ep2_1",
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
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_800418_002",
            commends = {
                {
                    bgm = "bgm_mo_Fairy",
                    loopStart = 16.32,
                    loopEnd = 97.519,
                    time = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800418_003"
        },
        {
            role = 0,
            say = "story_800418_004"
        },
        {
            role = 0,
            say = "story_800418_005"
        },
        {
            role = 0,
            say = "story_800418_006"
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 10028,
                    time = 0.5
                },
                {
                    fadeIn = 0,
                    role = 30006,
                    fadePos = "right_4"
                },
                {
                    move = "right_2",
                    role = 30006,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_800418_007"
        },
        {
            role = 0,
            say = "story_800418_008"
        },
        {
            role = 0,
            say = "story_800418_009"
        },
        {
            commends = {
                {
                    move = "center",
                    role = 10028,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10028,
            say = "story_800418_010",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep2_001",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800418_011"
        },
        {
            role = 0,
            say = "story_800418_012"
        },
        {
            role = 10028,
            say = "story_800418_013",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep2_002",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800418_014"
        },
        {
            role = 0,
            say = "story_800418_015"
        },
        {
            role = 30006,
            say = "story_800418_016"
        },
        {
            role = 0,
            say = "story_800418_017"
        },
        {
            role = 10028,
            say = "story_800418_018",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep2_003",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800418_019"
        },
        {
            role = 10028,
            say = "story_800418_020",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep2_004",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800418_021"
        },
        {
            role = 30006,
            say = "story_800418_022"
        },
        {
            role = 0,
            say = "story_800418_023"
        },
        {
            role = 0,
            say = "story_800418_024"
        },
        {
            role = 10028,
            say = "story_800418_025",
            bubble = "hubbub",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep2_005",
                    role = 10028
                }
            }
        },
        {
            role = 30006,
            say = "story_800418_026"
        },
        {
            role = 10028,
            say = "story_800418_027",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep2_006",
                    role = 10028
                }
            }
        },
        {
            role = 10028,
            say = "story_800418_028",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep2_007",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800418_029"
        },
        {
            role = 1004,
            say = "story_800418_030",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep2_008",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800418_031"
        },
        {
            role = 10028,
            say = "story_800418_032",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep2_009",
                    role = 10028
                }
            }
        },
        {
            role = 30006,
            say = "story_800418_033"
        },
        {
            role = 0,
            say = "story_800418_034"
        },
        {
            role = 10028,
            say = "story_800418_035",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep2_010",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800418_036"
        },
         -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10028
                },
                {
                    fadeOut = 0.3,
                    role = 30006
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