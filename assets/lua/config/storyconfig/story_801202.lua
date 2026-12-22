return {
    title = "story_801202_title",
    desc = "story_801202_desc",
    chapter_id = "801202",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    --旁白0
    --一色清美10001
    --三宅环奈10002
    --白羽飞鸟10013
    --安兹20012
    --雅儿贝德20002
    --夏提雅20003
    --娜贝20004

    Actors = {
        -- 旁白
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- 一色清美
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = { x = 0.85, y = 0.85 },
            offset = { x = -110, y = -50 }
        },
        -- 三宅环奈
        [10002] = {
            role_id = 10002,
            name = "role_name_10002",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -140, y = -100 }
        },
        -- 白羽飞鸟（这边实际上应该是蒙版后的必杀技，但是我不会配置）
        [10013] = {
            role_id = 10013,
            name = "role_name_10013",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -125, y = -90 }
        },
        -- 安兹
        [20012] = {
            role_id = 20012,
            name = "role_name_20012",
            sex = 2,
            scale = { x = 1, y = 1 },
            offset = { x = -120, y = 0 }
        },
        -- 雅儿贝德
        [10045] = {
            role_id = 10045,
            name = "role_name_10045",
            sex = 1,
            scale = { x = 0.98, y = 0.98 },
            offset = { x = -150, y = -80 },
        },
        -- 夏提雅
        [10046] = {
            role_id = 10046,
            name = "role_name_10046",
            sex = 1,
            scale = { x = 1.05, y = 1.05 },
            offset = { x = -150, y = -170 }
        },
        -- 娜贝拉尔
        [10047] = {
            role_id = 10047,
            name = "role_name_10047",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -100, y = -50 }
        },
        -- 雕像
        [40002] = {
            role_id = 40002,
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "OV_item_1"
        },
        [40003] = {
            role_id = 40003,
            sex = 1,
            scale = { x = 0.5, y = 0.5 },
            custom = "OV_monster_1",
            offset = { x = -140, y = 0 }
        },
        -- 白羽飞鸟-必杀技
        [40004] = {
            role_id = 10013,
            name = "role_name_10013",
            sex = 1,
            scale = { x = 0.85, y = 0.85 },
            offset = { x = -80, y = -150 },
            custom = "role_10013_skill"
        },
    },
    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_chr",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_activity_room",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "smile"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_801202_001",
            state = "smile",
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
                    role = 10001,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10046,
                    fadePos = "center",
                    state = "angry"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10046,
            say = "story_801202_002",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10046,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "YANSU"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_801202_003",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 20012,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20012,
            say = "story_801202_004",
        },
        {
            role = 20012,
            say = "story_801202_005"
        },
        {
            role = 20012,
            say = "story_801202_006"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20012,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "center",
                    state = "smile"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10002,
            say = "story_801202_007"
        },
        {
            role = 10002,
            say = "story_801202_008",
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 20012,
                    fadePos = "right_1"
                },
                {
                    move = "left_2",
                    role = 10002,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20012,
            say = "story_801202_009",
        },
        {
            role = 20012,
            say = "story_801202_010",
        },
        {
            role = 10002,
            say = "story_801202_011",
            state = "angry",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                },
                {
                    action = "shake",
                    role = 10002,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 10002,
            say = "story_801202_012",
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10045,
                    fadePos = "right_4",
                    state = "happy"
                },
                {
                    move = "right_2",
                    role = 10045,
                    time = 0.5,
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10045,
            say = "story_801202_013",
        },
        {
            role = 10001,
            say = "story_801202_013B"
        },
        {
            role = 20012,
            say = "story_801202_014"
        },
        {
            role = 10002,
            say = "story_801202_015",
            state = "angry"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10002
                },
                {
                    fadeOut = 0.3,
                    role = 10045
                },
                {
                    fadeOut = 0.3,
                    role = 20012
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 40002,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10045,
            say = "story_801202_016",
            gray = "none"
        },
        {
            role = 20012,
            say = "story_801202_017",
            gray = "none"
        },
        {
            role = 10045,
            say = "story_801202_018",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40002,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "YANSU"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_801202_019",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 20012,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20012,
            say = "story_801202_020",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20012,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "right_1",
                    state = "normal"
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_1",
                    state = "YANSU"
                },
            }
        },
        {
            role = 10002,
            say = "story_801202_021",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    fadeOut = 0.3,
                    role = 10002,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 20012,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20012,
            say = "story_801202_022",
        },
        {
            role = 20012,
            say = "story_801202_023",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20012,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 40002,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801202_024",
            gray = "none"
        },
        {
            role = 20012,
            say = "story_801202_025",
            gray = "none"
        },
        {
            commends = {
                {
                    action = "shake",
                    role = 40002,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 40002
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 40003,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20012,
            say = "story_801202_026",
        },

        {
            role = 20012,
            say = "story_801202_027",
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 40003,
                    time = 0.5,
                },
                {
                    fadeOut = 0.5,
                    role = 40003,
                },
                {
                    delay = 1.5
                },
                {
                    fadeIn = 0.5,
                    role = 20012,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20012,
            say = "story_801202_028",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20012
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10045,
                    fadePos = "left_2"
                },
                {
                    fadeIn = 0.5,
                    role = 10046,
                    fadePos = "center"
                },
                {
                    fadeIn = 0.5,
                    role = 10047,
                    fadePos = "right_2"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10046,
            say = "story_801202_029",
        },
        {
            role = 10045,
            say = "story_801202_030",
        },
        {
            role = 10047,
            say = "story_801202_031",
        },
        {
            role = 10047,
            say = "story_801202_032",
        },
        {
            role = 10047,
            say = "story_801202_033",
        },
        {
            role = 10045,
            say = "story_801202_034",
        },
        {
            role = 10045,
            say = "story_801202_035",
        },
        {
            role = 10045,
            say = "story_801202_036",
        },
        {
            role = 10046,
            say = "story_801202_037",
        },
        {
            role = 10045,
            say = "story_801202_038",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10045,
                },
                {
                    fadeOut = 0.3,
                    role = 10046,
                },
                {
                    fadeOut = 0.3,
                    role = 10047,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 20012,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20012,
            say = "story_801202_039",
        },
        {
            role = 20012,
            say = "story_801202_040",
        },
        {
            role = 20012,
            say = "story_801202_041",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20012,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10045,
                    fadePos = "center",
                    state = "shy"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10045,
            say = "story_801202_042",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10045,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 20012,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20012,
            say = "story_801202_043",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20012,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10046,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.5,
                    role = 10047,
                    fadePos = "right_1"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10046,
            say = "story_801202_044",
            sayRoleName = "story_role_name_10",
            gray = "none",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10046,
                },
                {
                    fadeOut = 0.3,
                    role = 10047,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10002,
            say = "story_801202_045",
        },
        {
            menu = {
                {
                    text = "story_801202_046",
                    jump = "Story_1"
                }
            }
        },
    },
    Story_1 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10002,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 20012,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20012,
            say = "story_801202_047",
        },
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 20012,
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801202_048",
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "right_1",
                    state = "however"
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10002,
            say = "story_801202_049",
        },
        {
            role = 10002,
            say = "story_801202_050",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_801202_051",
            state = "smile"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 40004,
                    fadePos = "center"
                },
                {
                    move = "right_2",
                    role = 10001,
                    time = 0.5
                },
                {
                    move = "left_2",
                    role = 10002,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 40004,
            say = "story_801202_052",
            sayRoleName = "role_name_801216",
        },
        {
            role = 10001,
            say = "story_801202_053",
            state = "YANSU",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 40004,
            say = "story_801202_054",
            state = "normal"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    fadeOut = 0.3,
                    role = 10002
                },
                {
                    fadeOut = 0.3,
                    role = 40004
                },
                {
                    pauseBgm = true,
                    time = 1.5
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
