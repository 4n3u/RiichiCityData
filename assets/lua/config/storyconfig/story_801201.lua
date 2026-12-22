return {
    title = "story_801201_title",
    desc = "story_801201_desc",
    chapter_id = "801201",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    --旁白0
    --一色清美10001
    --三宅环奈10002
    --白羽飞鸟10013
    --安兹20012
    --雅儿贝德10045
    --夏提雅10046
    --娜贝10047
    --雕像99998（暂时还没有）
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
        -- 一色清美放大版
        [1000101] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = { x = 1.2, y = 1.2 },
            offset = { x = -110, y = -150 }
        },
        -- 三宅环奈
        [10002] = {
            role_id = 10002,
            name = "role_name_10002",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -140, y = -100 }
        },
        -- 白羽飞鸟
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
            name = "ole_name_10045",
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
        -- 藤原彩
        [3001502] = {
            role_id = 1004102,
            name = "story_role_name_801011",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "npc_10041_3",
            custom_head = true
        },
        -- 雕像
        [40002] = {
            role_id = 40002,
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "OV_item_1"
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
        -- todo：场景里面伴随出现雕像。
        {
            role = 0,
            say = "story_801201_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        --旁白发言
        {
            role = 0,
            say = "story_801201_002",
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    fadePos = "right_4",
                    role = 10001,
                    state = "however"
                },
                {
                    move = "right_2",
                    role = 10001,
                    time = 0.5
                },
                {
                    delay = 0.7
                },
                --表情未配置
                {
                    move = "center",
                    role = 10001,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_801201_003"
        },
        --清美登场并且发言
        {
            menu = {
                {
                    text = "story_801201_004",
                    jump = "Story_001"
                }
            }
        }
    },
    Story_001 = {
        -- 大清美突脸
        {
            commends = {
                {
                    move = "center_down",
                    role = 10001,
                    time = 0.5
                },
                {
                    fadeOut = 0.5,
                    role = 10001
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0,
                    role = 1000101,
                    fadePos = "center_down",
                    state = "happy"
                },
                {
                    move = "center",
                    role = 1000101,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1000101,
            say = "story_801201_005",
            state = "happy",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        {
            role = 0,
            say = "story_801201_006"
        },
        {
            menu = {
                {
                    text = "story_801201_007",
                    jump = "Story_002"
                }
            }
        }
    },
    Story_002 = {
        {
            commends = {
                {
                    move = "center_down",
                    role = 1000101,
                    time = 0.5
                },
                {
                    fadeOut = 0.5,
                    role = 1000101,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0,
                    role = 10001,
                    fadePos = "center_down",
                    state = "normal"
                },
                {
                    move = "center",
                    role = 10001,
                    time = 0.5,
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_801201_008",
        },
        {
            role = 10001,
            say = "story_801201_009",
            state = "happy"
        },
        {
            menu = {
                {
                    text = "story_801201_010",
                    jump = "Story_003"
                }
            }
        },
    },
    Story_003 = {
        --表情未配置
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10002,
                    fadePos = "right_4",
                },
                {
                    move = "right_1",
                    role = 10002,
                    time = 0.7,
                    state = "normal"
                },
                {
                    move = "left_1",
                    role = 10001,
                    time = 0.7
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10002,
            say = "story_801201_011",
            state = "however"
        },
        --表情未配置
        {
            commends = {
                {
                    move = "left_1",
                    role = 10002,
                    time = 0.5,
                    effect = "run"
                },
                {
                    delay = 0.3
                },
                {
                    soundEffect = "se_hit"
                },
                {
                    role = 10001,
                    state = "however"
                },
                {
                    move = "left_2",
                    role = 10001,
                    time = 0.3
                },
                {
                    action = "shake",
                    role = 10001,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.3
                },
                {
                    move = "right_1",
                    role = 10002,
                    time = 0.5,
                    effect = "run",
                },
                {
                    move = "left_1",
                    role = 10001,
                    time = 0.5,
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_801201_012"
        },
        {
            role = 10001,
            say = "story_801201_013",
            state = "however"
        },
        {
            role = 0,
            say = "story_801201_014",
            commends = {
                {
                    soundEffect = "se_story_ding",
                }
            }
        },
        {
            role = 10001,
            say = "story_801201_015",
            state = "angry"
        },
        {
            menu = {
                {
                    text = "story_801201_016",
                    jump = "Story_004"
                }
            }
        }
    },
    Story_004 = {
        {
            role = 10002,
            say = "story_801201_017",
            state = "smile"
        },
        -- 转场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    roel = 10001
                },
                {
                    fadeOut = 0.3,
                    roel = 10002
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 2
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
                    delay = 3
                },
                {
                    scene = "bg_bedroom",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 3001502,
                    fadePos = "right_4",
                    state = "happy"
                },
                {
                    move = "right_2",
                    role = 3001502,
                    time = 0.5,
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 3001502,
            say = "story_801201_018",
            state = "happy",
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
                    move = "center",
                    role = 3001502,
                    time = 1,
                    state = "however"
                },
                {
                    delay = 1.3
                }
            }
        },
        {
            role = 3001502,
            say = "story_801201_019",
        },
        {
            role = 3001502,
            say = "story_801201_020",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            commends = {
                {
                    move = "left_2",
                    role = 3001502,
                    time = 0.5,
                },
                {
                    delay = 0.7
                },
                {
                    action = "shake",
                    role = 3001502,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.5
                },
                {
                    fadeOut = 0.5,
                    role = 3001502,
                },
                {
                    delay = 0.7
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
            role = 3001502,
            say = "story_801201_021",
            gray = "none"
        },
        {
            role = 3001502,
            say = "story_801201_022",
            gray = "none"
        },
        {
            commends = {
                {
                    bubble = "sweat",
                    role = 40002
                },
                {
                    soundEffect = "se_bubble_sweat",
                },
                {
                    delay = 0.5
                }
            },
        },
        {
            role = 3001502,
            say = "story_801201_023",
            gray = "none"
        },
        {
            commends = {
                {
                    bubble = "sweat",
                    role = 40002
                },
                {
                    action = "shake",
                    role = 40002,
                    time = 0.3,
                    count = 10
                },
                {
                    soundEffect = "se_bubble_sweat",
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 3001502,
            say = "story_801201_024",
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
                    delay = 0.5
                }
            },
        },
        {
            role = 0,
            say = "story_801201_025",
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
                    role = 3001502,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 3001502,
            say = "story_801201_026",
            state = "happy"
        },
        -- 转场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 3001502
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 2
                },
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 3
                },
                {
                    scene = "bg_chr",
                    time = 2,
                    transition = "blur"
                },
                {
                    delay = 2
                },
                {
                    bgm = "bgm_activity_room",
                    time = 2
                },
                {
                    delay = 1
                }
            },
        },
        {
            role = 0,
            say = "story_801201_027",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    sayDisplay = true
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_1",
                    state = "smile"
                },
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "right_1",
                    state = "smile"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_801201_028",
        },
        {
            role = 10002,
            say = "story_801201_029",
        },
        {
            role = 10001,
            say = "story_801201_030",
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    soundEffect = "se_story_boom"
                },
                {
                    pauseBgm = true
                },
                {
                    role = 10001,
                    state = "YANSU"
                },
                {
                    role = 10002,
                    state = "however"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_801201_031",
            gray = "none",
            sayRoleName = "story_role_name_801215"
        },
        {
            role = 10002,
            say = "story_801201_032",
        },
        {
            role = 10001,
            say = "story_801201_033",
            sayRoleName = "role_name_10001"
        },
        --表情未配置
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    fadeOut = 0.3,
                    role = 10002
                },
                {
                    scene = "",
                    transtion = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10045,
            say = "story_801201_034",
            sayRoleName = "story_role_name_801201",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 10046,
            say = "story_801201_035",
            sayRoleName = "story_role_name_801202"
        },
        {
            role = 10045,
            say = "story_801201_036",
            sayRoleName = "story_role_name_801203"
        },
        {
            role = 20012,
            say = "story_801201_037",
            sayRoleName = "story_role_name_801204"
        },
        {
            role = 20012,
            say = "story_801201_038"
        },
        {
            role = 20012,
            say = "story_801201_039"
        },
        {
            role = 20012,
            say = "story_801201_040"
        },
        {
            role = 20012,
            say = "story_801201_041"
        },
        {
            role = 10046,
            say = "story_801201_042"
        },
        {
            role = 10045,
            say = "story_801201_043"
        },
        {
            role = 10047,
            say = "story_801201_044",
            sayRoleName = "story_role_name_801205"
        },
        {
            role = 10047,
            say = "story_801201_045"
        },
        {
            role = 20012,
            say = "story_801201_046"
        },
        {
            role = 20012,
            say = "story_801201_047"
        },
        {
            role = 20012,
            say = "story_801201_048"
        },
        {
            commends = {
                {
                    soundEffect = "se_trip"
                },
                {
                    scene = "white",
                    transtion = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_utility_room",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10046,
                    fadePos = "right_2"
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10045,
                    fadePos = "left_2"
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
                    delay = 0.5
                },
            }
        },
        {
            role = 0,
            say = "story_801201_049"
        },
        {
            menu = {
                {
                    text = "story_801201_050",
                    jump = "Story_005"
                }
            }
        }
    },
    Story_005 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10045
                },
                {
                    fadeOut = 0.3,
                    role = 10046
                },
                {
                    fadeOut = 0.3,
                    role = 20012
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0,
                    role = 1004701,
                    fadePos = "right_down_1"
                },
                {
                    move = "center",
                    role = 1004701,
                    rime = 0.5,
                    effect = "run"
                },
                {
                    delay = 0.5
                },
            }
            --这里想要一个除了娜贝以外的都离场，娜贝从下面暗杀式的贴脸,1004701是一个大娜贝（贴脸版）
        },
        {
            role = 1004701,
            say = "story_801201_051",
            sayRoleName = "story_role_name_801214"
        },
        {
            commends = {
                {
                    filter = "white",
                    color = { 255, 255, 255, 1 },
                    layer = "forward",
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801201_052"
        },
        {
            role = 0,
            say = "story_801201_053"
        },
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
                    time = 0
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        }
    }
}
