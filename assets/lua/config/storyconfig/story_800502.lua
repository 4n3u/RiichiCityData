-- CH1上

return {
    title = "story_800502_title",
    desc = "story_800502_desc",
    chapter_id = "800502",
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
        [30002] = {
            role_id = 10029,
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            sex = 1
        },
        -- 以下NPC
        [40200] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40200", -- status_01
        },
    },

    -- 角色ID暂用：
    -- 10031：雾切
    -- 10032：瑟蕾丝
    -- 10033：江之岛
    -- 20006：苗木
    -- 10021：小仓奏
    -- 30002：黑白熊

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
                    setSayDialog = "DRSayDialog"
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 0.7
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
                    delay = 1
                }
            }
        },
        -- 角色入场：插图
        {
            role = 20006,
            say = "story_800502_001",
            gray = "none",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    fadeIn = 0.5,
                    role = 40200,
                    fadePos = "center",
                },
            }
        },
        {
            role = 10031,
            gray = "none",
            say = "story_800502_002"
        },
        {
            role = 10031,
            gray = "none",
            say = "story_800502_003"
        },
        {
            role = 10031,
            gray = "none",
            say = "story_800502_004"
        },
        -- 角色出场：插图
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 40200,
                },
                {
                    delay = 0.7
                }
            },
        },
        -- 角色入场：雾切、瑟蕾丝、小仓同屏
        {
            commends = {
                {
                    fadeIn = 0.7,
                    role = 10021,
                    state = "normal",
                    fadePos = "right_2",
                },
                {
                    fadeIn = 0.7,
                    role = 10032,
                    fadePos = "center",
                },
                {
                    fadeIn = 0.7,
                    role = 10031,
                    fadePos = "left_2",
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10021,
            say = "story_800502_005"
        },

        {
            role = 10021,
            say = "story_800502_006"
        },
        {
            role = 10032,
            say = "story_800502_007"
        },
        {
            role = 10032,
            say = "story_800502_008"
        },
        {
            role = 10021,
            say = "story_800502_009"
        },
        {
            role = 10021,
            state = "JINGHUANG",
            say = "story_800502_010",
            commends = {
                {
                    roleVoice = "ei",
                    role = 10021
                },
            }
        },
        {
            role = 10031,
            say = "story_800502_011"
        },
        -- 三人退场，苗木登场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10032
                },
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    fadeOut = 0.3,
                    role = 10031
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 20006,
                    state = "normal",
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20006,
            say = "story_800502_012"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20006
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
