return {
    title = "story_801203_title",
    desc = "story_801203_desc",
    chapter_id = "801203",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },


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
            custom = "OV_item_1",
            name = "story_role_name_11"
        },
        --雕像(膨胀1)（大小还没调整
        [4000201] = {
            role_id = 40002,
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "OV_item_2",
            name = "story_role_name_11"
        },
        --雕像(膨胀2)（大小还没调整
        [4000202] = {
            role_id = 40002,
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "OV_item_3",
            name = "story_role_name_11"
        },
        --雕像（消散）（大小需要和膨胀2相同）
        [4000203] = {
            role_id = 40002,
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "OV_item_4",
            name = "story_role_name_11"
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
                    role = 10047,
                    fadePos = "center",
                    state = "however"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10047,
            say = "story_801203_001",
            state = "however",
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
                    role = 10047,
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
                    delay = 0.6
                }
            }
        },
        {
            role = 20012,
            say = "story_801203_002",
        },
        {
            role = 20012,
            say = "story_801203_003",
        },
        {
            role = 20012,
            say = "story_801203_004",
        },
        {
            role = 20012,
            say = "story_801203_005",
            bubble = "trouble",
            commends = {
                {
                    action = "shake",
                    role = 20012,
                    time = 0.3,
                    count = 10
                },
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10045,
                    fadePos = "left_4",
                    state = "however"
                },
                {
                    move = "left_2",
                    role = 10045,
                    time = 0.5
                },
                {
                    move = "center",
                    role = 20012,
                    time = 0.5
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 10045,
            say = "story_801203_006",
        },
        {
            role = 20012,
            say = "story_801203_007",
        },
        {
            role = 20012,
            say = "story_801203_008",
        },
        {
            role = 10013,
            say = "story_801203_009",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    role = 10045,
                    state = "angry"
                }
            }
        },
        {
            role = 10013,
            say = "story_801203_010",
        },
        {
            role = 10045,
            say = "story_801203_011",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10045,
                },
                {
                    fadeOut = 0.3,
                    role = 20012
                },
                {
                    delay = 0.6
                },
                {
                    fadeIn = 0.7,
                    role = 40004,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 40004,
            say = "story_801203_012",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40004,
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
                    delay = 0.6
                }
            }
        },
        {
            role = 20012,
            say = "story_801203_013",
        },
        {
            role = 20012,
            say = "story_801203_014",
        },
        {
            role = 20012,
            say = "story_801203_015",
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
                    role = 40004,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 40004,
            say = "story_801203_016",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40004,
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
                    delay = 0.6
                }
            }
        },
        {
            role = 20012,
            say = "story_801203_017",
        },
        {
            role = 20012,
            say = "story_801203_018",
        },
        {
            role = 20012,
            say = "story_801203_019",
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
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.5,
                    role = 10046,
                    fadePos = "right_1"
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 10047,
            say = "story_801203_020",
            gray = "none"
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
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 20012,
                    fadePos = "right_1"
                },
                {
                    fadeIn = 0.5,
                    role = 40004,
                    fadePos = "left_2"
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 20012,
            say = "story_801203_021",
        },
        {
            role = 40004,
            say = "story_801203_022",
        },
        {
            role = 20012,
            say = "story_801203_023",
        },
        {
            role = 20012,
            say = "story_801203_024",
            gray = "none",
            sayRoleName = "story_role_name_10",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40004,
                },
                {
                    fadeOut = 0.3,
                    role = 20012
                },
                {
                    scene = "",
                    --要个类似厨房的场景，但是没找到（比如清美的厨娘皮肤的背景）
                    transition = "blur",
                    time = 2
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 0,
            say = "story_801203_025",
        },
        {
            commends = {
                {
                    scene = "bg_livingroom",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801203_026",
        },
        {
            role = 0,
            say = "story_801203_027",
        },
        {
            role = 0,
            say = "story_801203_028",
        },
        {
            menu = {
                {
                    text = "story_801203_029",
                    jump = "Story_1"
                }
            }
        }
    },
    Story_1 = {
        {
            menu = {
                {
                    text = "story_801203_030",
                    jump = "Story_2"
                }
            }
        }
    },
    Story_2 = {
        {
            menu = {
                {
                    text = "story_801203_031",
                    jump = "Story_3"
                }
            }
        }
    },
    Story_3 = {
        {
            commends = {
                {
                    soundEffect = "se_phone_up",
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801203_032",
        },
        {
            commends = {
                {
                    fadeIn = 1.5,
                    role = 40002,
                    fadePos = "center"
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 40002,
            say = "story_801203_033",
        },
        {
            role = 0,
            say = "story_801203_034",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40002,
                },
                {
                    fadeIn = 0.3,
                    role = 4000201,
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 4000201,
            say = "story_801203_035",
        },
        {
            menu = {
                {
                    text = "story_801203_036",
                    jump = "Story_4"
                }
            }
        }
    },
    Story_4 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 4000201,
                },
                {
                    fadeIn = 0.3,
                    role = 4000202,
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 4000202,
            say = "story_801203_037",
        },
        {
            role = 4000202,
            say = "story_801203_038",
        },
        {
            role = 4000202,
            say = "story_801203_039",
            commends = {
                {
                    action = "shake",
                    role = 4000202,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 4000202,
                },
                {
                    fadeIn = 0.3,
                    role = 4000203,
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801203_040",
            gary = "none"
        },
        {
            commends = {
                {
                    soundEffect = "se_story_ding",
                },
                {
                    fadeOut = 0.3,
                    role = 4000203
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801203_041",
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10001,
                    fadePos = "right_4",
                    state = "angry"
                },
                {
                    move = "center",
                    role = 10001,
                    time = 0.5,
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 10001,
            say = "story_801203_042",
        },
        {
            role = 10001,
            say = "story_801203_043",
        },
        {
            menu = {
                {
                    text = "story_801203_044",
                    jump = "Story_5"
                }
            }
        }
    },
    Story_5 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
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
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801203_045",
        },
        {
            commends = {
                {
                    scene = "bg_chr",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_rank_ov",
                    time = 2
                },
                {
                    delay = 2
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
            say = "story_801203_046",
            sayRoleName = "role_name_20012",
        },
        {
            role = 20012,
            say = "story_801203_047"
        },
        {
            role = 20012,
            say = "story_801203_048"
        },
        {
            role = 20012,
            say = "story_801203_049"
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
                    fadePos = "center"
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 10045,
            say = "story_801203_050"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10045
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
                    delay = 0.6
                }
            }
        },
        {
            role = 20012,
            say = "story_801203_051"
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
                    role = 10046,
                    fadePos = "center"
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 10046,
            say = "story_801203_052"
        },
        {
            role = 10046,
            say = "story_801203_053"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10046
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
                    delay = 0.6
                }
            }
        },
        {
            role = 0,
            say = "story_801203_054"
        },
        {
            role = 20012,
            say = "story_801203_055"
        },
        -- 强制冷静
        -- {
        --     role = 20012,
        --     say = "story_801203_056",
        --     state = "JINYA"
        -- },
        {
            role = 0,
            say = "story_801203_057",
            state = "JINYA",
        },
        {
            role = 20012,
            say = "story_801203_058A",
            state = "JINYA"
        },
        {
            role = 20012,
            say = "story_801203_058B",
            state = "normal",
            connect = true
        },
        {
            role = 20012,
            say = "story_801203_059",
            
        },
        {
            role = 10045,
            say = "story_801203_060",
            sayRoleName = "story_role_name_9",
        },
        {
            role = 20012,
            say = "story_801203_061",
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
                    role = 10046,
                    fadePos = "right_2"
                },
                {
                    fadeIn = 0.5,
                    role = 10045,
                    fadePos = "center"
                },
                {
                    fadeIn = 0.5,
                    role = 40004,
                    fadePos = "left_2"
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 40004,
            say = "story_801203_062",
        },
        {
            role = 10046,
            say = "story_801203_063",
        },
        {
            role = 10045,
            say = "story_801203_064",
            sayRoleName = "role_name_10045"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10046,
                },
                {
                    fadeOut = 0.3,
                    role = 10045,
                },
                {
                    fadeOut = 0.3,
                    role = 40004,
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
                    delay = 0.6
                }
            }
        },
        {
            role = 20012,
            say = "story_801203_065A",
            state = "JINYA"
        },
        {
            role = 20012,
            say = "story_801203_065B",
            state = "normal",
            connect = true
        },
        -- 强制冷静
        -- {
        --     role = 20012,
        --     say = "story_801203_066",
        --     state = "JINYA"
        -- },
        {
            role = 20012,
            say = "story_801203_067",
            state = "normal"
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
                    role = 40004,
                    fadePos = "center"
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 40004,
            say = "story_801203_068",
        },
        {
            role = 40004,
            say = "story_801203_069",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40004,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10045,
                    fadePos = "center",
                    state = "angry"
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 10045,
            say = "story_801203_070",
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
                    role = 40004,
                    fadePos = "center"
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 40004,
            say = "story_801203_071",
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    filter = "white",
                    color = { 124, 110, 170, 0.5 },
                    layer = "forward",
                    time = 2
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 40004,
            say = "story_801203_072",
        },
        {
            role = 40004,
            say = "story_801203_073",
            commends = {
                {
                    action = "jump",
                    role = 40004,
                    time = 0.3,
                    count = 1
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 40004,
                },
                {
                    fadeIn = 0.5,
                    role = 20012,
                    fadePos = "center"
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 20012,
            say = "story_801203_074",
        },
        {
            role = 20012,
            say = "story_801203_075",
        },
        {
            role = 0,
            say = "story_801203_076",
        },
        {
            commends = {
                {
                    filter = "",
                    time = 2
                },
                {
                    fadeOut = 0.3,
                    role = 20012
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 2
                },
                -- todo：漫画运镜。
                {
                    bgm = "bgm_lizhi_ov",
                    time = 2
                },
                {
                    filte = "bg_black",
                    color = {0,0,0,1},
                    layer = "forward",
                    time = 0
                },
                {
                    delay = 0.5
                },
                {
                    scene = "cg_ov_1",
                    time = 0
                },
                {
                    filter = "",
                    time = 0.5
                },
                {
                    shot = {
                        {
                            path = {160},
                            type = "curve",
                            time = 0,
                            focal = 2
                        },
                        {
                            path = {193},
                            type = "curve",
                            time = 1,
                            focal = 2
                        }
                    }
                },
                {
                    delay = 1.2
                },
                {
                    filter = "bg_black",
                    color = {0,0,0,1},
                    layer = "forward",
                    time = 1
                },
                {
                    delay = 2,
                },
                {
                    filter = "",
                    time = 0.5
                },
                {
                    shot = {
                        {
                            path = {63},
                            type = "curve",
                            time = 0,
                            focal = 1.5
                        },
                        {
                            path = {30},
                            type = "curve",
                            time = 1,
                            focal = 1.5
                        }
                    }
                },
                {
                    delay = 1.2
                },
                {
                    filter = "bg_black",
                    color = {0,0,0,1},
                    layer = "forward",
                    time = 1
                },
                {
                    delay = 2,
                },
                {
                    filter = "",
                    time = 0.5
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            time = 0,
                            focal = 2
                        },
                        {
                            path = {0},
                            type = "curve",
                            time = 2,
                            focal = 1
                        }
                    }
                },
                {
                    setSayDialog = "CGSayDialog"
                },
                {
                    delay = 3
                }
            }
        },
        {
            role = 10046,
            say = "story_801203_077",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 10045,
            say = "story_801203_078",
        },
        {
            role = 20012,
            say = "story_801203_079",
        },
        {
            role = 10046,
            say = "story_801203_080",
        },
        {
            role = 20012,
            say = "story_801203_081",
        },
        {
            role = 20012,
            say = "story_801203_082",
        },
        --todo：漫画分镜入场
        {
            role = 10013,
            say = "story_801203_083",
            sayRoleName = "role_name_10013"
        },
        {
            role = 10013,
            say = "story_801203_084",
        },
        {
            role = 10013,
            say = "story_801203_085",
        },
        {
            role = 20012,
            say = "story_801203_086",
        },
        {
            role = 20012,
            say = "story_801203_087",
        },
        {
            role = 20012,
            say = "story_801203_088",
        },
        {
            commends = {
                {
                    filter = "white",
                    color = { 255, 255, 255, 1 },
                    time = 2,
                    layer = "forward"
                },
                {
                    delay = 2
                },
                {
                    sayDisplay = false
                },
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    delay = 1
                },
                {
                    scene = "bg_livingroom",
                    time = 0
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 2
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "YANSU"
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 10001,
            say = "story_801203_089",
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
            menu = {
                {
                    text = "story_801203_090",
                    jump = "Story_6"
                }
            }
        }
    },
    Story_6 = {
        {
            role = 10001,
            say = "story_801203_091",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_801203_092",
            state = "happy"
        },
        {
            menu = {
                {
                    text = "story_801203_093",
                    jump = "Story_7"
                }
            }
        }
    },
    Story_7 = {
        {
            role = 10001,
            say = "story_801203_094",
            --表情未配置
        },
        {
            role = 10001,
            say = "story_801203_095",
            state = "smile"
        },
        -- todo：音效未配置，肚子叫音效
        {
            commends = {
                {
                    role = 10001,
                    state = "shy"
                },
                {
                    soundEffect = "se_story_gugugu"
                },
                {
                    delay = 1
                },
            }
        },
        {
            role = 10001,
            say = "story_801203_096",
            state = "shy"
        },
        {
            menu = {
                {
                    text = "story_801203_097",
                    jump = "Story_8"
                }
            }
        }
    },
    Story_8 = {
        {
            role = 10001,
            say = "story_801203_098",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_801203_099",
            state = "smile"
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
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    scene = "",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        }
    }
}
