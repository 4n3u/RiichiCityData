-- CH1上

return {
    title = "story_800506_title",
    desc = "story_800506_desc",
    chapter_id = "800506",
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
        -- 以下NPC
        [40202] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40202",
        },
        [40206] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40206",
        },
        [40207] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40207",
        },
        [40208] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40208",
        },
        [40209] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40209",
        },
        [40210] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40210",
        },
        [40231] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40231",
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
        -- 进场结束,对话开始展开
        {
            role = 20006,
            say = "story_800506_001",
            gray = "none",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    sayDisplay = true
                },
                {
                    fadeIn = 0.5,
                    role = 40202,
                    fadePos = "center",
                },
            }
        },
        {
            role = 20006,
            say = "story_800506_002",
            gray = "none",
        },
        -- 切换成小仓、苗木、雾切同屏
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40202,
                },
                {
                    delay = 0.3
                },
                -- 此处如果按照瑟蕾丝的视角，则小仓奏在左
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "left_2",
                },
                {
                    fadeIn = 0.5,
                    role = 20006,
                    fadePos = "center",
                },
                {
                    fadeIn = 0.5,
                    role = 10031,
                    fadePos = "right_2",
                },
                {
                    delay = 0.7
                },
            },
        },
        {
            role = 10021,
            say = "story_800506_003"
        },
        {
            role = 10021,
            state = "happy",
            say = "story_800506_004"
        },
        {
            role = 20006,
            state = "smile",
            say = "story_800506_005"
        },
        {
            role = 10031,
            state = "normal",
            say = "story_800506_006"
        },
        {
            role = 20006,
            state = "normal",
            say = "story_800506_007"
        },
        {
            role = 20006,
            state = "smile",
            say = "story_800506_008"
        },
        {
            role = 20006,
            say = "story_800506_009"
        },
        {
            role = 10021,
            state = "smile",
            say = "story_800506_010",
            commends = {
                {
                    roleVoice = "gantan",
                    role = 10021
                },
            }
        },
        {
            role = 20006,
            say = "story_800506_011",
            commends = {
                {
                    roleVoice = "8003",
                    role = 20006
                },
            }
        },
        {
            role = 20006,
            state = "normal",
            say = "story_800506_012",
        },
        -- ……表现眩晕
        -- 滤镜+抖窗
        {
            role = 20006,
            say = "story_800501_056",
            commends = {
                {
                    filter = "white",
                    layer = "forward",
                    color = {255,0,0,0.5},
                    time = 1
                },
                {
                    cameraShake = true
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    filter = "",
                    time = 1
                }
            }
        },
        {
            role = 20006,
            say = "story_800506_013"
        },
        {
            role = 10021,
            say = "story_800506_014"
        },
        {
            role = 10031,
            state = "normal",
            say = "story_800506_015"
        },
        {
            role = 20006,
            state = "normal",
            say = "story_800506_016"
        },
        {
            role = 20006,
            say = "story_800506_017"
        },
        -- 瑟蕾丝单人
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10031,
                },
                {
                    fadeOut = 0.3,
                    role = 10021,
                },
                {
                    fadeOut = 0.3,
                    role = 20006,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10032,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            },
        },
        {
            role = 10032,
            say = "story_800506_018"
        },
        {
            role = 10021,
            state = "happy",
            say = "story_800506_019",
            commends = {
                {
                    roleVoice = "heihei",
                    role = 10021
                },
            }
        },
        {
            role = 10032,
            state = "however",
            say = "story_800506_020"
        },
        {
            role = 10032,
            state = "normal",
            say = "story_800506_021",
            commends = {
                {
                    roleVoice = "8004",
                    role = 10032
                },
            }
        },
        {
            role = 20006,
            say = "story_800506_022"
        },
        {
            role = 20006,
            say = "story_800506_023"
        },
        {
            role = 10032,
            state = "smile",
            say = "story_800506_024"
        },
        {
            role = 20006,
            state = "smile",
            say = "story_800506_025"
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
