-- 终章

return {
    title = "story_800515_title",
    desc = "story_800515_desc",
    chapter_id = "800515",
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
        [30000] = {
            role_id = 0,
            model = 0,
            name = "story_role_name_800508",
            custom = "npc_30000",
            sex = 2,
        },
        [30002] = {
            role_id = 10029,
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            sex = 2
        },
        [40238] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊stand_15_08
            sex = 2,
            custom = "npc_40238",
        },
    },
    -- 角色ID暂用：
    -- 10031：雾切
    -- 10032：瑟蕾丝
    -- 10033：江之岛
    -- 20006：苗木
    -- 10021：小仓奏
    -- 30001：DoraDora
    -- 10016：店员
    -- 30002：黑白熊
    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    scene = "dr_prologue_bg02",
                    transition = "blur",
                    time = 1.5
                },
                {
                    uiDisplay = true
                },
                {
                    sayDisplay = true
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
                    bgm = "bgm_doubt",
                    time = 3,
                    auto = true
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20006,
            state = "normal",
            say = "story_800515_001",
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
                    fadeIn = 0.5,
                    role = 10031,
                    fadePos = "center",
                },
                {
                    delay = 0.7,
                }
            },
        },
        {
            role = 20006,
            say = "story_800515_002"
        },
        {
            role = 10031,
            say = "story_800515_003",
            commends = {
                {
                    roleVoice = "8006",
                    role = 10031
                },
            }
        },
        {
            role = 20006,
            say = "story_800515_004"
        },
        -- 换人
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10031,
                },
                {
                    delay = 0.5,
                },
                {
                    fadeIn = 0.5,
                    role = 40238,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800515_005"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800515_006"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40238
                },
                {
                    scene = "",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 0.5
                },
                {
                    scene = "dr_prologue_bg05",
                    transition = "black",
                    time = 2,
                    roleOut = false
                },
                {
                    filter = "white",
                    layer = "forward",
                    time = 2,
                    color = { 240, 135, 25, 0.2 }
                },
                {
                    delay = 1
                },
            }
        },
        {
            role = 20006,
            say = "story_800515_007",
            commends = {
                {
                    fadeIn = 0.3,
                    role = 10033,
                    fadePos = "center",
                },
            } 
        },
        {
            role = 20006,
            say = "story_800515_008"
        },
        {
            role = 20006,
            say = "story_800515_009"
        },
        {
            role = 20006,
            say = "story_800515_010",
        },
        {
            role = 20006,
            say = "story_800515_011",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10033,
                },
            } 
        },
        {
            role = 20006,
            say = "story_800515_012"
        },
        {
            role = 20006,
            say = "story_800515_013",
            commends = {
                {
                    fadeIn = 0.3,
                    role = 10032,
                    fadePos = "center",
                },
            } 
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10032
                },
                {
                    delay = 0.5
                },
            }
        },        
        {
            role = 20006,
            say = "story_800515_014"
        },
        {
            commends = {
                {
                    scene = "",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 0.5
                },
                {
                    scene = "dr_prologue_bg02",
                    transition = "black",
                    time = 2,
                    roleOut = false
                },
                {
                    filter = "white",
                    layer = "forward",
                    time = 2,
                    color = { 240, 135, 25, 0.2 }
                },
                {
                    delay = 1
                },
            }
        },
        {
            role = 20006,
            say = "story_800515_015",
            gray = "none",
            commends = {
                {
                    fadeIn = 1,
                    role = 30000,
                    fadePos = "center",
                },
            }    
        },
        {
            role = 20006,
            say = "story_800515_016",
            gray = "none",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30000,
                },
                {
                    fadeIn = 0.3,
                    role = 40238,
                    fadePos = "center",
                },
            } 
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800515_017"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40238,
                },
                {
                    fadeIn = 0.3,
                    role = 10031,
                    fadePos = "center",
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1
                },
            }  
        },    
        {
            role = 20006,
            say = "story_800515_018",
        },
        {
            role = 20006,
            say = "story_800515_019",
        },
        {
            role = 20006,
            say = "story_800515_020"
        },
        {
            role = 20006,
            say = "story_800515_021"
        },
        {
            role = 10031,
            state = "smile",
            say = "story_800515_022"
        },
        {
            role = 20006,
            say = "story_800515_023"
        },
        {
            role = 20006,
            say = "story_800515_024"
        },
        {
            role = 20006,
            say = "story_800515_025",
            commends = {
                {
                    roleVoice = "8011",
                    role = 20006
                },
            }
        },
        {
            role = 20006,
            say = "story_800515_026"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10031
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
