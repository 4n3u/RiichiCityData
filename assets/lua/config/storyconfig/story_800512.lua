-- CH1上

return {
    title = "story_800512_title",
    desc = "story_800512_desc",
    chapter_id = "800512",
    lan_set = {
        ["en"] = true,
        ["ko"] = true,
    },
    Controller = "DRCtrl",
    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        [10031] = {
            role_id = 10031,
            model = 0,
            name = "story_role_name_800502",
            sex = 1
        },
        [10032] = {
            role_id = 10032,
            model = 0,
            name = "story_role_name_800504",
            sex = 1
        },
        [10033] = {
            role_id = 10033,
            model = 0,
            name = "story_role_name_800503",
            sex = 1
        },
        [20006] = {
            role_id = 20006,
            model = 0,
            name = "story_role_name_800501",
            sex = 2
        },
        [10021] = {
            role_id = 10021,
            model = 0,
            name = "story_role_name_800506",
            sex = 1
        },
        [40104] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            custom = "npc_40104",
            sex = 1
        },
    },
    -- 角色ID暂用：
    -- 10031：雾切
    -- 10032：瑟蕾丝
    -- 10033：江之岛
    -- 20006：苗木
    -- 10021：小仓奏
    -- 40100：黑白熊
    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    scene = "dr_prologue_bg06",
                    transition = "blur",
                    time = 1.5
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "DRSayDialog"
                },
                {
                    delay = 0.8
                },
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_question",
                    time = 3,
                    auto = true
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 进场结束,对话开始展开
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 20006,
                    fadePos = "left_1",
                },
                {
                    fadeIn = 0.5,
                    role = 10021,
                    state = "angry",
                    fadePos = "right_1",
                },
                {
                    delay = 0.7
                }
            },
        },
        {
            role = 20006,
            say = "story_800512_001",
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
            role = 20006,
            say = "story_800512_002"
        },
        {
            role = 20006,
            say = "story_800512_003"
        },
        {
            role = 20006,
            say = "story_800512_004"
        },
        {
            role = 20006,
            say = "story_800512_005"
        },
        {
            role = 40104,
            say = "story_800512_006"
        },
        {
            role = 40104,
            say = "story_800512_007"
        },
        {
            role = 10021,
            state = "HANLEIXIAO",
            say = "story_800512_008"
        },
        {
            role = 20006,
            say = "story_800512_009"
        },
        {
            role = 20006,
            say = "story_800512_010"
        },
        {
            role = 10021,
            say = "story_800512_011"
        },
        {
            role = 10021,
            say = "story_800512_012"
        },
        {
            role = 10021,
            say = "story_800512_013"
        },
        {
            role = 10021,
            say = "story_800512_014"
        },
        {
            role = 10021,
            say = "story_800512_015"
        },
        {
            role = 20006,
            say = "story_800512_016",
            commends = {
                {
                    roleVoice = "8002",
                    role = 20006
                },
            }
        },
        {
            role = 20006,
            say = "story_800512_017"
        },
        {
            role = 20006,
            say = "story_800512_018"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    fadeOut = 0.3,
                    role = 10024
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
