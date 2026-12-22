-- CH1下

return {
    title = "story_800504_title",
    desc = "story_800504_desc",
    chapter_id = "800504",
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
        [40100] = {
            role_id = 10029,
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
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
                    scene = "dr_prologue_bg05",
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
                    bgm = "bgm_rimei",
                    time = 3,
                    auto = true
                },
                {
                    delay = 0.7
                }
            }
        },
        --小仓奏苗木诚进场
        -- 角色入场：苗木、小仓同屏
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "right_1",
                    state = "happy"
                },
                {
                    fadeIn = 0.5,
                    role = 20006,
                    fadePos = "left_1",
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 进场结束,对话开始展开
        {
            role = 10021,
            say = "story_800504_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    roleVoice = "heihei",
                    role = 10021
                },
            }
        },
        {
            role = 20006,
            say = "story_800504_002",
            commends = {
                {
                    roleVoice = "8003",
                    role = 20006
                },
            }
        },
        -- 角色退场：小仓、苗木;瑟蕾丝入场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20006,
                },
                {
                    fadeOut = 0.3,
                    role = 10021,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10032,
                    fadePos = "center",
                    state = "however",
                },
                {
                    delay = 0.7
                }
            },
        },
        {
            role = 10032,
            say = "story_800504_003",
            commends = {
                {
                    roleVoice = "8003",
                    role = 10032
                },
            }
        },
        {
            role = 20006,
            say = "story_800504_004",
            commends = {
                {
                    roleVoice = "8002",
                    role = 20006
                },
            }
        },
        {
            role = 10032,
            state = "smile",
            say = "story_800504_005",
            commends = {
                {
                    roleVoice = "8005",
                    role = 10032
                },
            }
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10032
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
