-- 角色已标识
-- 克罗艾 - 第三章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化
return {
    title = "story_800414_title",
    desc = "story_800414_desc",
    chapter_id = "800414",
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
        [30005] = {
            role_id = 0,
            model = 0,
            name = "story_role_name_800415",
            sex = 1,
            custom = "npc_30005"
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
    -- 20003：青年
    -- 30005：前辈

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
            say = "story_800414_001",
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
                    scene = "bg_mo_char3_ep3_1",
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
            say = "story_800414_002",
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
            say = "story_800414_003"
        },
        {
            role = 0,
            say = "story_800414_004"
        },
        {
            menu = {
                {
                    text = "story_800414_005",
                    jump = "Story_006"
                }
            }
        }
    },
    Story_006 = {
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 30005,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_800414_006"
        },
        {
            role = 0,
            say = "story_800414_007"
        },
        {
            role = 30005,
            say = "story_800414_008"
        },
        {
            menu = {
                {
                    text = "story_800414_009",
                    jump = "Story_010"
                }
            }
        }
    },
    Story_010 = {
        {
            role = 30005,
            say = "story_800414_010"
        },
        {
            role = 0,
            say = "story_800414_011"
        },
        {
            role = 0,
            say = "story_800414_012"
        },
        {
            role = 30005,
            say = "story_800414_013"
        },
        {
            role = 0,
            say = "story_800414_014"
        },
        {
            role = 30005,
            say = "story_800414_015"
        },
        {
            role = 0,
            say = "story_800414_016"
        },
        {
            role = 0,
            say = "story_800414_017"
        },
        {
            role = 30005,
            say = "story_800414_018"
        },
        {
            role = 0,
            say = "story_800414_019"
        },
        {
            role = 30005,
            say = "story_800414_020"
        },
        {
            role = 0,
            say = "story_800414_021"
        },
        {
            role = 0,
            say = "story_800414_022"
        },
        {
            role = 30005,
            say = "story_800414_023"
        },
        {
            role = 0,
            say = "story_800414_024"
        },
        {
            role = 30005,
            say = "story_800414_025"
        },
        {
            role = 0,
            say = "story_800414_026"
        },
        {
            role = 30005,
            say = "story_800414_027"
        },
        {
            role = 0,
            say = "story_800414_028"
        },
        {
            role = 0,
            say = "story_800414_029"
        },
        {
            role = 0,
            say = "story_800414_030"
        },
        {
            role = 30005,
            say = "story_800414_031"
        },
        {
            role = 0,
            say = "story_800414_032"
        },
        {
            role = 30005,
            say = "story_800414_033"
        },
        {
            role = 30005,
            say = "story_800414_034"
        },
        {
            role = 0,
            say = "story_800414_035"
        },
        {
            role = 0,
            say = "story_800414_036"
        },
        {
            role = 0,
            say = "story_800414_037"
        },
        {
            role = 0,
            say = "story_800414_038"
        },
        {
            role = 0,
            say = "story_800414_039"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20003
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