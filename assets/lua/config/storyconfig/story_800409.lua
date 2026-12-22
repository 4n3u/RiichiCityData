-- 角色已标识
-- 祈 - 第三章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化

return {
    title = "story_800409_title",
    desc = "story_800409_desc",
    chapter_id = "800409",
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
        [30003] = {
            role_id = 0,
            model = 0,
            name = "story_role_name_800411",
            sex = 2,
            custom = "npc_30003"
        }
    },

    -- 角色ID暂用：
    -- 10001：白河萤
    -- 10026：陵祈
    -- 10003：克罗艾
    -- 10004：诺埃尔
    -- 10005：母亲
    -- 30003：女高中生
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
            say = "story_800409_001",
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
                    scene = "bg_mo_char2_ep3_1",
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
            say = "story_800409_002",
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
            say = "story_800409_003"
        },
        {
            role = 10026,
            say = "story_800409_004",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep3_001",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800409_005"
        },
        {
            role = 0,
            say = "story_800409_006"
        },
        {
            role = 0,
            say = "story_800409_007"
        },
        {
            role = 0,
            say = "story_800409_008"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 30003,
                    fadePos = "right_1"
                },
                {
                    move = "left_1",
                    role = 10026,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_800409_009"
        },
        {
            role = 0,
            say = "story_800409_010"
        },
        {
            role = 0,
            say = "story_800409_011"
        },
        {
            role = 10026,
            say = "story_800409_012",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep3_002",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800409_013"
        },
        {
            role = 10026,
            say = "story_800409_014",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep3_003",
                    role = 10026
                }
            }
        },
        {
            role = 30003,
            say = "story_800409_015"
        },
        {
            role = 10026,
            say = "story_800409_016",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep3_004",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800409_017"
        },
        {
            role = 30003,
            say = "story_800409_018"
        },
        {
            role = 10026,
            say = "story_800409_019",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep3_005",
                    role = 10026
                }
            }
        },
        {
            role = 30003,
            say = "story_800409_020"
        },
        {
            role = 30003,
            say = "story_800409_021"
        },
        {
            role = 10026,
            say = "story_800409_022",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep3_006",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800409_023"
        },
        {
            role = 0,
            say = "story_800409_024"
        },
        {
            role = 0,
            say = "story_800409_025"
        },
        {
            role = 0,
            say = "story_800409_026"
        },
        {
            role = 0,
            say = "story_800409_027"
        },
        {
            role = 0,
            say = "story_800409_028"
        },
        {
            role = 10026,
            say = "story_800409_029",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep3_007",
                    role = 10026
                }
            }
        },
        {
            role = 30003,
            say = "story_800409_030"
        },
        {
            role = 10026,
            say = "story_800409_031",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep3_008",
                    role = 10026
                }
            }
        },
        {
            role = 30003,
            say = "story_800409_032"
        },
        {
            role = 30003,
            say = "story_800409_033"
        },
        {
            role = 0,
            say = "story_800409_034"
        },
        {
            role = 10026,
            say = "story_800409_035",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep3_009",
                    role = 10026
                }
            }
        },
        {
            role = 30003,
            say = "story_800409_036"
        },
        {
            role = 0,
            say = "story_800409_037"
        },
        {
            role = 30003,
            say = "story_800409_038"
        },
        {
            role = 10026,
            say = "story_800409_039",
            state = "normal",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep3_010",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800409_040"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10026
                },
                {
                    fadeOut = 0.3,
                    role = 30003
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