return {
    title = "story_801502_title",
    desc = "story_801502_desc",
    chapter_id = "801502",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 2.0秒
    Actors = {
        [0] = {
            role_id = 0,
            sex = 2
        },
        [1] = {
            role_id = 0,
            sex = 2,
            name = "player_name",
        },
        -- 一色清美
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = { x = 0.85, y = 0.85 },
            offset = { x = -110, y = -50 }
        },
        -- 三宅
        [10002] = {
            role_id = 10002,
            name = "role_name_10002",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -140, y = -100 }
        },
        [10052] = {
            role_id = 10052,
            name = "role_name_10052",
            sex = 1,
            scale = { x = 0.98, y = 0.98 },
            offset = { x = -160, y = -120 }
        },
        [10053] = {
            role_id = 10053,
            name = "role_name_10053",
            sex = 1,
            scale = { x = 0.98, y = 0.98 },
            offset = { x = -160, y = -120 }
        },
        [10054] = {
            role_id = 10054,
            name = "role_name_10054",
            sex = 1,
            scale = { x = 0.98, y = 0.98 },
            offset = { x = -130, y = -120 }
        },
        [10055] = {
            role_id = 10055,
            name = "role_name_10055",
            sex = 1,
            scale = { x = 0.98, y = 0.98 },
            offset = { x = -190, y = -120 }
        },
        [10056] = {
            role_id = 10056,
            name = "role_name_10056",
            sex = 1,
            scale = { x = 0.98, y = 0.98 },
            offset = { x = -130, y = -120 }
        },
        [30001] = {
            name = "story_role_name_6",
            sex = 1,
            custom = "npc_30000"
        },
        -- 10053
        -- 10054
        -- 10055
        -- 10056
        -- 10057
        -- 'DORA'
        -- '30002'
        -- '30001'
        -- '旁白'
    },
    StoryStart = {
        {
            commends = {
                -- 场景-校门口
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
                    setSayDialog = "GuideSayDialog"
                },
                {
                    scene = "bg_churchill_school_gate",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
                {
                    role = 30001,
                    fadeIn = 0,
                    fadePos = "center_up"

                },
                {
                    role = 30001,
                    time = 1.5,
                    move = "center"
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    delay = 1.7
                },

            }
        },
        -- 麻将理论学习结束，五姐妹身体忽然泛起柔和的樱色光晕，点点星芒飘散。DoraDora拍打着翅膀优雅落下。
        {
            role = 0,
            say = "story_801502_001",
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
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10052,
                    fadePos = "left_1",
                    state = "KAIXIN",
                },
                {
                    fadeIn = 0.5,
                    role = 10053,
                    fadePos = "right_1",
                    state = "SHENGQI"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 诶？什么情况……
        {
            role = 10052,
            say = "story_801502_002"
        },
        -- 哼，终于要回去了。
        {
            role = 10053,
            say = "story_801502_003"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10052,
                },
                {
                    fadeOut = 0.3,
                    role = 10053,
                },
                {
                    delay = 0.3,
                },
                {
                    fadeIn = 0.5,
                    role = 10054,
                    fadePos = "left_2"
                },
                {
                    fadeIn = 0.5,
                    role = 10055,
                    fadePos = "center",
                    state = "KAIXIN",
                },
                {
                    fadeIn = 0.5,
                    role = 10056,
                    fadePos = "right_2"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 打麻将……很开心……
        {
            role = 10054,
            say = "story_801502_004"
        },
        -- 大家一起打麻将很开心呢！
        {
            role = 10055,
            say = "story_801502_005",
        },
        -- 嗯，学到了很多东西。
        {
            role = 10056,
            say = "story_801502_006"
        },
        {
            commends = {
                {
                    role = 10054,
                    fadeOut = 0.3
                },
                {
                    role = 10055,
                    fadeOut = 0.3
                },
                {
                    role = 10056,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 30001,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 恭喜你们完成了麻将理论的学习，这就是你们返回原本世界的信号哦！在一番街的时候，原本世界的时间不会流动，还请放心。
        {
            role = 30001,
            say = "story_801502_007",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10052,
                    fadePos = "left_1",
                    state = "KAIXIN",
                },
                {
                    fadeIn = 0.5,
                    role = 10053,
                    fadePos = "right_1",
                    state = "HAIXIU"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 虽然很短暂，但感谢你教会了我们关于这么多麻将的事情，队长。
        {
            role = 10052,
            say = "story_801502_008",
            state = "KAIXIN",
        },
        -- 能和你们一起玩，也、也不算太坏。谢谢……
        {
            role = 10053,
            say = "story_801502_009",
            state = "HAIXIU"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10052,
                },
                {
                    fadeOut = 0.3,
                    role = 10053,
                },
                {
                    delay = 0.3,
                },
                {
                    fadeIn = 0.5,
                    role = 10055,
                    fadePos = "center",
                    state = "KAIXIN",
                },
                {
                    fadeIn = 0.5,
                    role = 10056,
                    fadePos = "right_2"
                },
                {
                    fadeIn = 0.5,
                    role = 10054,
                    fadePos = "left_2"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 谢谢你队长，很开心。
        {
            role = 10054,
            say = "story_801502_010"
        },
        -- 超级开心的！谢谢大家！
        {
            role = 10055,
            say = "story_801502_011",
            state = "KAIXIN",
        },
        -- 这里的特色小吃也让人印象深刻！好想再尝尝那个……
        {
            role = 10056,
            say = "story_801502_012"
        },
        -- 光芒渐盛，五姐妹的身影在光华中变得透明。
        {
            commends = {
                {
                    filter = "white",
                    layer = "forward",
                    time = 0.5,
                    color = { 255, 255, 255, 0.3 },
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_801502_013",
        },
        {
            commends = {
                {
                    scene = "white",
                    transition = "white",
                    time = 2,
                },
                {
                    delay = 2.5
                },
            }
        },
        -- 再见了！谢谢~
        {
            role = 10052,
            say = "story_801502_014",
            gray = "none",
            sayRoleName = "story_role_name_801501"
        },
        -- 五姐妹的身影化作无数飘散的樱色光点，彻底消失。
        {
            role = 0,
            say = "story_801502_015",
        },
        -- 诶，这么快就走了吗，校园祭还没结束呢！
        {
            commends = {
                {
                    filter = "",
                    time = 0
                },
                {
                    scene = "bg_churchill_school_gate",
                    transition = "blur",
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    state = "HAIXIU",
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_801502_016",
            state = "HAIXIU",
        },
        -- 走吧，一起去玩吧。
        {
            menu = {
                {
                    jump = "Story_001",
                    text = "story_801502_017"
                },
            }
        },
    },
    Story_001 = {
        -- 嗯！
        {
            role = 10001,
            say = "story_801502_018",
            state = "KAIXIN"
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
                    transition = "blur",
                    time = 1.5
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        }
    },
}
