-- CH1下

return {
    title = "story_800503_title",
    desc = "story_800503_desc",
    chapter_id = "800503",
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
        [40201] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40201", -- status_02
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
            },
        },
        {
            commends = {
                {
                    bgm = "bgm_nwo",
                    time = 3,
                    auto = true
                },
                {
                    delay = 1
                }
            }
        },
        -- 进场结束,对话开始展开
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 40200,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20006,
            say = "story_800503_001",
            gray = "none",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
            }
        },
        {
            role = 10031,
            gray = "none",
            say = "story_800503_002"
        },
        {
            role = 10021,
            gray = "none",
            say = "story_800503_003"
        },
        -- 角色出场：插图
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40200,
                },
                {
                    delay = 0.5,
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.7,
                    role = 20006,
                    state = "smile",
                    fadePos = "center",
                },
                {
                    delay = 1
                }
            },
        },
        {
            role = 20006,
            say = "story_800503_004"
        },
        {
            role = 20006,
            say = "story_800503_005"
        },
        {
            role = 20006,
            say = "story_800503_006",
            commends = {
                {
                    roleVoice = "8004",
                    role = 20006
                },
            }
        },
        {
            role = 20006,
            state = "angry",
            say = "story_800503_007",
            commends = {
                {
                    roleVoice = "8009",
                    role = 20006
                },
            }
        },
        -- 角色离场、场况插入
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20006,
                },
                {
                    delay = 0.5,
                },
                {
                    fadeIn = 0.5,
                    role = 40201,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10032,
            gray = "none",
            say = "story_800503_008",
            commends = {
                {
                    roleVoice = "8001",
                    role = 10032
                },
            }
        },
        {
            role = 10031,
            gray = "none",
            say = "story_800503_009",
            commends = {
                {
                    roleVoice = "8004",
                    role = 10031
                },
            }
        },
        {
            role = 10021,
            say = "story_800503_010",
            gray = "none",
            commends = {
                {
                    roleVoice = "heihei",
                    role = 10021
                },
            }
        },
        {
            role = 10021,
            gray = "none",
            say = "story_800503_011"
        },
        {
            role = 20006,
            say = "story_800503_012",
            gray = "none",
            commends = {
                {
                    roleVoice = "8003",
                    role = 20006
                },
            }
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40201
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
