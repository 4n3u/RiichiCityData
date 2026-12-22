-- 角色已标识
-- 终章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化
return {
    title = "story_800422_title",
    desc = "story_800422_desc",
    chapter_id = "800422",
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
    -- 10026：陵祈
    -- 10027：克罗艾
    -- 10028：诺埃尔
    -- 10005：母亲
    -- 10006：女高中生
    -- 10007：小孩
    -- 10008：女大学生
    -- 10009：店主
    -- 20001：健
    -- 20002：教授
    -- 20003：青年
    -- 20004：前辈

    StoryStart = {
        -- 入场
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    scene = "bg_riichicity_sunny",
                    transition = "blur",
                    time = 2
                },
                {
                    setSayDialog = "MoSayDialog"
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2
                },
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
            role = 10028,
            say = "story_800422_001",
            commends = {
                {
                    roleVoice = "vo_mo_ed_001",
                    role = 10028
                },
                {
                    bgm = "bgm_mo_With_memories_LP",
                    loopStart = 10.324,
                    loopEnd = 178.773,
                    time = 3
                },
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        {
            role = 10028,
            say = "story_800422_002",
            commends = {
                {
                    roleVoice = "vo_mo_ed_002",
                    role = 10028
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10028
                },
                {
                    delay = 0.3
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
            role = 10027,
            say = "story_800422_003",
            commends = {
                {
                    roleVoice = "vo_mo_ed_003",
                    role = 10027
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10027
                },
                {
                    delay = 0.3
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
            role = 10026,
            say = "story_800422_004",
            commends = {
                {
                    roleVoice = "vo_mo_ed_004",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800422_005",
            commends = {
                {
                    roleVoice = "vo_mo_ed_005",
                    role = 10026
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10026
                },
                {
                    delay = 0.3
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
            role = 10025,
            say = "story_800422_006",
            commends = {
                {
                    roleVoice = "vo_mo_ed_006",
                    role = 10025
                }
            }
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10025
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