-- 角色已标识
-- 祈 - 第二章
-- 场景添加 - 
-- BGM添加
-- 角色入场与退场 - 
-- 角色入场与动作 - 
-- 场景切换优化

return {
    title = "story_800408_title",
    desc = "story_800408_desc",
    chapter_id = "800408",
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
            say = "story_800408_001",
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
                    scene = "bg_mo_char2_ep2_1",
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
            say = "story_800408_002",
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
            say = "story_800408_003"
        },
        {
            role = 0,
            say = "story_800408_004"
        },
        {
            role = 0,
            say = "story_800408_005"
        },
        {
            role = 0,
            say = "story_800408_006"
        },
        {
            role = 0,
            say = "story_800408_007",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10026
                },
                {
                    pauseBgm = true,
                    time = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800408_008"
        },
        {
            role = 0,
            say = "story_800408_009"
        },
        {
            role = 0,
            say = "story_800408_010"
        },
        {
            role = 0,
            say = "story_800408_011"
        },
        {
            role = 0,
            say = "story_800408_012"
        },
        {
            role = 10026,
            say = "story_800408_013",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep2_001",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800408_014"
        },
        {
            role = 0,
            say = "story_800408_015"
        },
        {
            role = 0,
            say = "story_800408_016",
            commends = {
                {
                    bgm = "bgm_LisztRicordanzaS139",
                    time = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800408_017"
        },
        {
            role = 0,
            say = "story_800408_018"
        },
        {
            role = 0,
            say = "story_800408_019"
        },
        {
            role = 0,
            say = "story_800408_020"
        },
        {
            role = 0,
            say = "story_800408_021"
        },
        {
            role = 0,
            say = "story_800408_022"
        },
        {
            role = 0,
            say = "story_800408_023"
        },
        {
            role = 0,
            say = "story_800408_024"
        },
        {
            role = 0,
            say = "story_800408_025"
        },
        {
            role = 0,
            say = "story_800408_026"
        },
        {
            role = 0,
            say = "story_800408_027"
        },
        {
            role = 0,
            say = "story_800408_028"
        },
        {
            role = 0,
            say = "story_800408_029"
        },
        {
            role = 0,
            say = "story_800408_030"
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