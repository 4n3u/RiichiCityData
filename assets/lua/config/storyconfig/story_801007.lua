return {
    title = "story_801007_title",
    desc = "story_801007_desc",
    chapter_id = "801007",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        -- 如月
        [1003502] = {
            role_id = 10035,
            skin_id = 1003502,
            name = "role_name_10035",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -100, y = -40 }
        },
        -- 旁白
        [0] = {
            role_id = 0,
            sex = 2
        },
        [30001] = {
            role_id = 30001,
            name = "role_name_10041_1",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = 0, y = 0},
            custom = "npc_10041_1",
            custom_head = true
        },
        [30002] = {
            role_id = 30002,
            name = "role_name_10041_2",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = 0, y = 0},
            custom = "npc_10041_2",
            custom_head = true
        },
        -- 女怨灵
        [30007] = {
            role_id = 30007,
            name = "story_role_name_801004",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 30, y = -20 },
            custom = "3rd_monster_1"
        },
        -- 女路人
        [30009] = {
            role_id = 30009,
            name = "story_role_name_801006",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 40, y = -100 },
            custom = "3rd_npc_3"
        },
        -- 好奇的男人
        [30010] = {
            role_id = 30010,
            name = "story_role_name_801007",
            sex = 2,
            scale = { x = 1.1, y = 1.1 },
            offset = { x = 0, y = -100 },
            custom = "3rd_npc_4"
        },
        -- 男怨灵
        [30011] = {
            role_id = 30011,
            name = "story_role_name_801004",
            sex = 2,
            scale = { x = 1, y = 1 },
            offset = { x = 10, y = 0 },
            custom = "3rd_monster_2"
        },
        -- 男怨灵
        [3001101] = {
            role_id = 30011,
            name = "story_role_name_801004",
            sex = 2,
            scale = { x = 1, y = 1 },
            offset = { x = -80, y = -25 },
            custom = "3rd_monster_2"
        },
        -- 男怨灵
        [3001102] = {
            role_id = 30011,
            name = "story_role_name_801004",
            sex = 2,
            scale = { x = 1, y = 1 },
            offset = { x = 100, y = -25 },
            custom = "3rd_monster_2"
        },
        -- 男怨灵
        [3001103] = {
            role_id = 30011,
            name = "story_role_name_801004",
            sex = 2,
            scale = { x = 1, y = 1 },
            offset = { x = -170, y = -55 },
            custom = "3rd_monster_2"
        },
        -- 男怨灵
        [3001104] = {
            role_id = 30011,
            name = "story_role_name_801004",
            sex = 2,
            scale = { x = 1, y = 1 },
            offset = { x = 190, y = -55 },
            custom = "3rd_monster_2"
        },
        -- 男怨灵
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
                    scene = "bg_8010_6",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "amb_forset_terrorSE",
                    time = 2
                },
                {
                    skipTo = "Story_SkipTo"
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
                    role = 30001,
                    fadePos = "center",
                    state = "smile"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30001,
            say = "story_801007_001",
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
                    text = "story_801007_002",
                    jump = "Story_003"
                }
            }
        }
    },
    Story_003 = {
        {
            role = 30001,
            say = "story_801007_003"
        },
        {
            role = 30001,
            say = "story_801007_004",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_801007_005",
                    jump = "Story_006"
                }
            }
        }
    },
    Story_006 = {
        {
            role = 30001,
            say = "story_801007_006",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801007_007"
        },
        {
            commends = {
                {
                    soundEffect = "se_sword_1"
                },
                {
                    delay = 0.7
                },
                {
                    soundEffect = "se_sword_2"
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 30001,
            say = "story_801007_008",
            bubble = "shock",
            state = "however",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        -- CG
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001,
                },
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "",
                    time = 1,
                    transition = "blur"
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
                {
                    scene = "cg_8010_6",
                    time = 2,
                    transition = "blur"
                },
                {
                    bgm = "bgm_doubt",
                    time = 2
                },
                {
                    delay = 3
                }
            }
        },
        {
            role = 30002,
            say = "story_801007_009",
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
            role = 1003502,
            say = "story_801007_010"
        },
        {
            commends = {
                {
                    soundEffect = "se_sword_1"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    filter = "white",
                    color = { 255, 255, 255, 1 },
                    layer = "forward",
                    time = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 30002,
            say = "story_801007_011"
        },
        {
            role = 1003502,
            say = "story_801007_012"
        },
        {
            commends = {
                {
                    soundEffect = "se_sword_3"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    filter = "white",
                    color = { 255, 255, 255, 1 },
                    layer = "forward",
                    time = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 30002,
            say = "story_801007_013",
            fontSize = 48
        },
        {
            commends = {
                {
                    soundEffect = "se_sword_2"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    filter = "white",
                    color = { 71, 24, 44, 1 },
                    layer = "forward",
                    time = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 1003502,
            say = "story_801007_014",
            fontSize = 48,
        },
        {
            commends = {
                {
                    soundEffect = "se_sword_1"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    filter = "white",
                    color = { 61, 55, 161, 1 },
                    layer = "forward",
                    time = 0.3
                },
                {
                    delay = 0.5
                },
            }
        },
        {
            commends = {
                {
                    scene = "",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 0.5
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 0.5
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1
                },
                {
                    scene = "cg_8010_6",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 3
                },
            }
        },
        {
            role = 30002,
            say = "story_801007_015",
            fontSize = 36,
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 1003502,
            say = "story_801007_016"
        },
        {
            role = 1003502,
            say = "story_801007_017",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801007_018"
        },
        {
            role = 1003502,
            say = "story_801007_019",
            state = "angry"
        },
        {
            role = 30002,
            say = "story_801007_020"
        },
        {
            role = 1003502,
            say = "story_801007_021"
        },
        {
            role = 1003502,
            say = "story_801007_022"
        },
        {
            role = 30002,
            say = "story_801007_023"
        },
        {
            role = 1003502,
            say = "story_801007_024",
        },
        {
            role = 30002,
            say = "story_801007_025",
            state = "angry",
            fontSize = 48
        },
        {
            role = 1003502,
            say = "story_801007_026",
            state = "normal",
            fontSize = 36
        },
        {
            role = 1003502,
            say = "story_801007_027",
            state = "angry"
        },
        {
            role = 30002,
            say = "story_801007_028"
        },
        {
            role = 30001,
            say = "story_801007_029"
        },
        {
            role = 30002,
            say = "story_801007_030",
            state = "however"
        },
        {
            commends = {
                {
                    scene = "cg_8010_6_2",
                    time = 0,
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            role = 1003502,
            say = "story_801007_031",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801007_032",
        },
        {
            role = 1003502,
            say = "story_801007_033",
            state = "angry",
            fontSize = 48,
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 0,
            say = "story_801007_034",
            fontSize = 36
        },
        {
            role = 0,
            say = "story_801007_035"
        },
        {
            role = 1003502,
            say = "story_801007_036"
        },
        {
            role = 1003502,
            say = "story_801007_037",
        },
        {
            commends = {
                {
                    scene = "cg_8010_6",
                    time = 0,
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            role = 1003502,
            say = "story_801007_038",
            fontSize = 48
        },
        {
            role = 30002,
            say = "story_801007_039",
            fontSize = 36
        },
        {
            role = 30001,
            say = "story_801007_040",
            state = "however",
        },
        {
            menu = {
                {
                    text = "story_801007_041",
                    jump = "Story_043"
                },
                {
                    text = "story_801007_042",
                    jump = "Story_043"
                },
            }
        }
    },
    Story_043 = {
        {
            commends = {
                {
                    scene = "bg_8010_7",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 1003502,
                    fadePos = "left_2",
                    state = "angry"
                },
                {
                    fadeIn = 0.5,
                    role = 30001,
                    fadePos = "center"
                },
                {
                    fadeIn = 0.5,
                    role = 30002,
                    fadePos = "right_2",
                    state = "however"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1003502,
            say = "story_801007_043",
            state = "normal"
        },
        {
            menu = {
                {
                    text = "story_801007_044",
                    jump = "Story_045"
                },
            }
        }
    },
    Story_045 = {
        {
            role = 1003502,
            say = "story_801007_045"
        },
        {
            menu = {
                {
                    text = "story_801007_046",
                    jump = "Story_047"
                },
            }
        }
    },
    Story_047 = {
        {
            role = 1003502,
            say = "story_801007_047"
        },
        {
            role = 30002,
            say = "story_801007_048"
        },
        -- 璃纱+白子
        {
            commends = {
                {
                    move = "right_4",
                    role = 30002,
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 1003502,
            say = "story_801007_049",
            commends = {
                {
                    role = 1003502,
                    bubble = "surprise"
                },
                {
                    role = 30001,
                    bubble = "surprise"
                },
                {
                    soundEffect = "se_bubble_surprise"
                },
            }
        },
        {
            commends = {
                {
                    move = "right_1",
                    role = 30001,
                    time = 0.5
                },
                {
                    delay = 0.7
                },
                {
                    role = 30001,
                    bubble = "trouble"
                },
                {
                    soundEffect = "se_bubble_trouble"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 30001,
            say = "story_801007_050"
        },
        {
            role = 1003502,
            say = "story_801007_051"
        },
        {
            role = 30001,
            say = "story_801007_052",
            commends = {
                {
                    move = "center",
                    role = 30001,
                    time = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801007_053"
        },
        {
            role = 1003502,
            say = "story_801007_054"
        },
        {
            role = 30001,
            say = "story_801007_055"
        },
        {
            role = 1003502,
            say = "story_801007_056"
        },
        {
            menu = {
                {
                    text = "story_801007_057",
                    jump = "Story_059"
                },
                {
                    text = "story_801007_058",
                    jump = "Story_059"
                },
            }
        }
    },
    Story_059 = {
        {
            role = 1003502,
            say = "story_801007_059"
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 1003502,
                    time = 0.5
                },
                {
                    move = "right_1",
                    role = 30001,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1003502,
            say = "story_801007_060",
            state = "normal",
            commends = {
                {
                    role = 30001,
                    state = "however"
                }
            }
        },
        {
            role = 1003502,
            say = "story_801007_061",
            state = "angry"
        },
        {
            role = 1003502,
            say = "story_801007_062"
        },
        {
            role = 30001,
            say = "story_801007_063",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 1003502,
            say = "story_801007_064"
        },
        {
            role = 1003502,
            say = "story_801007_065"
        },
        {
            role = 1003502,
            say = "story_801007_066"
        },
        {
            role = 1003502,
            say = "story_801007_067"
        },
        {
            role = 1003502,
            say = "story_801007_068",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801007_069",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801007_070"
        },
        {
            role = 30001,
            say = "story_801007_071",
            state = "angry"
        },
        {
            role = 30001,
            say = "story_801007_072"
        },
        {
            role = 1003502,
            say = "story_801007_073",
            state = "angry"
        },
        {
            role = 30001,
            say = "story_801007_074"
        },
        {
            role = 1003502,
            say = "story_801007_075A"
        },
        {
            role = 1003502,
            say = "story_801007_075B",
            connect = true
        },
        {
            role = 30001,
            say = "story_801007_076",
            state = "however"
        },
        {
            role = 0,
            say = "story_801007_077"
        },
        {
            menu = {
                {
                    text = "story_801007_078",
                    jump = "Story_080"
                },
                {
                    text = "story_801007_079",
                    jump = "Story_080"
                },
            }
        }
    },
    Story_080 = {
        {
            role = 1003502,
            say = "story_801007_080",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801007_081",
            state = "shy",
            fontSize = 24
        },
        {
            role = 30001,
            say = "story_801007_082",
            fontSize = 36,
            state = "angry"
        },
        {
            role = 30001,
            say = "story_801007_083",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801007_084",
            state = "angry",
            commends = {
                {
                    uiDisplay = false
                }
            }
        },
        {
            role = 1003502,
            say = "story_801007_085"
        },
        {
            role = 30001,
            say = "story_801007_086",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801007_087",
        },
        {
            role = 0,
            say = "story_801007_088"
        },
        {
            role = 0,
            say = "story_801007_089"
        },
        {
            role = 0,
            say = "story_801007_090"
        },
        {
            menu = {
                {
                    text = "story_801007_091_1_1",
                    jump = "Story_091_1",
                    lockPlotId = 13
                },
                {
                    text = "story_801007_091_2_1",
                    jump = "Story_091_2",
                    lockPlotId = 11
                },
            }
        }
    },
    Story_SkipTo = {
        {
            commends = {
                {
                    scene = "",
                    time = 2,
                    transition = "blur"
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 3
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_8010_7",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_doubt"
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 30001,
                    state = "however",
                    fadePos = "right_1"
                },
                {
                    fadeIn = 0.5,
                    role = 1003502,
                    state = "angry",
                    fadePos = "left_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1003502,
            say = "story_801007_084",
            state = "angry",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 1003502,
            say = "story_801007_085"
        },
        {
            role = 30001,
            say = "story_801007_086",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801007_087",
        },
        {
            role = 0,
            say = "story_801007_088"
        },
        {
            role = 0,
            say = "story_801007_089"
        },
        {
            role = 0,
            say = "story_801007_090"
        },
        {
            menu = {
                {
                    text = "story_801007_091_1_1",
                    jump = "Story_091_1",
                    lockPlotId = 13
                },
                {
                    text = "story_801007_091_2_1",
                    jump = "Story_091_2",
                    lockPlotId = 11
                },
            }
        }
    },
    Story_091_1 = {
        {
            role = 30001,
            say = "story_801007_091_1_2",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    skipTo = ""
                }
            }
        },
        {
            role = 0,
            say = "story_801007_091_1_3"
        },
        {
            role = 1003502,
            say = "story_801007_091_1_4",
            state = "smile"
        },
        {
            role = 1003502,
            say = "story_801007_091_1_5",
            state = "angry"
        },
        {
            role = 30001,
            say = "story_801007_091_1_6",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 30001,
            say = "story_801007_091_1_7",
            state = "angry"
        },
        {
            role = 30001,
            say = "story_801007_091_1_8"
        },
        {
            role = 30001,
            say = "story_801007_091_1_9"
        },
        {
            role = 30001,
            say = "story_801007_091_1_10"
        },
        {
            role = 1003502,
            say = "story_801007_091_1_11",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801007_091_1_12"
        },
        {
            role = 1003502,
            say = "story_801007_091_1_13"
        },
        {
            role = 1003502,
            say = "story_801007_091_1_14",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801007_091_1_15",
            state = "angry"
        },
        {
            role = 30001,
            say = "story_801007_091_1_16"
        },
        {
            role = 30001,
            say = "story_801007_091_1_17",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801007_091_1_18",
            state = "however"
        },

        {
            menu = {
                {
                    text = "story_801007_091_1_19",
                    jump = "Story_091_1_21"
                },
                {
                    text = "story_801007_091_1_20",
                    jump = "Story_091_1_21"
                },
            }
        },
    },
    Story_091_1_21 = {
        {
            role = 30001,
            say = "story_801007_091_1_21",
            state = "smile"
        },
        {
            role = 1003502,
            say = "story_801007_091_1_22",
            state = "shy"
        },
        {
            menu = {
                {
                    text = "story_801007_091_1_23",
                    jump = "Story_091_1_24"
                }
            }
        },
    },
    Story_091_1_24 = {
        {
            role = 1003502,
            say = "story_801007_091_1_24",
            state = "smile"
        },
        {
            role = 1003502,
            say = "story_801007_091_1_25"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30010,
                    fadePos = "right_4"
                },
                {
                    move = "left_4",
                    time = 2,
                    role = 30010
                },
                {
                    role = 1003502,
                    state = "angry"
                },
                {
                    role = 30001,
                    state = "angry"
                },
                {
                    delay = 3
                },
                {
                    move = "right_4",
                    role = 30010,
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeOut = 0,
                    role = 30010
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 0.5,
                    role = 30010,
                    fadePos = "center"
                },
                {
                    move = "left_2",
                    role = 1003502,
                    time = 0.5
                },
                {
                    move = "right_2",
                    role = 30001,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30010,
            say = "story_801007_091_1_26"
        },
        {
            role = 1003502,
            say = "story_801007_091_1_27"
        },
        {
            commends = {
                {
                    soundEffect = "se_sword_2"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    filter = "white",
                    color = { 255, 255, 255, 1 },
                    layer = "forward",
                    time = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 30010,
            say = "story_801007_091_1_28",
            fontSize = 48,
            commends = {
                {
                    fadeOut = 0,
                    role = 30010
                },
                {
                    fadeIn = 0,
                    role = 30011,
                    fadePos = "center"
                },
                {
                    action = "shake",
                    role = 30011,
                    time = 0.3,
                    count = 10
                },
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30011
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 1003502,
            say = "story_801007_091_1_29",
            fontSize = 36
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 3001104,
                    fadePos = "left_1"
                },
                {
                    delay = 0.2
                },
                {
                    fadeIn = 0.3,
                    role = 3001103,
                    fadePos = "right_1"
                },
                {
                    delay = 0.2
                },
                {
                    fadeIn = 0.3,
                    role = 30011,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                },
            }
        },
        {
            role = 30011,
            say = "story_801007_091_1_30"
        },
        {
            role = 1003502,
            say = "story_801007_091_1_31",
            state = "angry"
        },
        {
            role = 30001,
            say = "story_801007_091_1_32"
        },
        {
            role = 1003502,
            say = "story_801007_091_1_33",
            state = "angry"
        },
        -- 结束，进入对战，分支进入801011
        -- 做一个黑屏的快速退场
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    fadeOut = 0.3,
                    role = 30011
                },
                {
                    fadeOut = 0.3,
                    role = 3001103
                },
                {
                    fadeOut = 0.3,
                    role = 3001104
                },
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    fadeOut = 0.3,
                    role = 1003502
                },
                {
                    scene = "",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        }
    },
    -- 分支
    Story_091_2 = {
        {
            role = 30001,
            say = "story_801007_091_2_2",
            state = "however",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    skipTo = ""
                }
            }
        },
        {
            role = 0,
            say = "story_801007_091_2_3"
        },
        {
            role = 1003502,
            say = "story_801007_091_2_4",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801007_091_2_5"
        },
        {
            role = 1003502,
            say = "story_801007_091_2_6",
            state = "angry"
        },
        {
            role = 30001,
            say = "story_801007_091_2_7",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801007_091_2_8"
        },
        {
            role = 30001,
            say = "story_801007_091_2_9"
        },
        {
            role = 0,
            say = "story_801007_091_2_10"
        },
        {
            role = 1003502,
            say = "story_801007_091_2_11",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801007_091_2_12",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801007_091_2_13",
                    jump = "Story_091_2_15"
                },
                {
                    text = "story_801007_091_2_14",
                    jump = "Story_091_2_15"
                },
            }
        }
    },
    Story_091_2_15 = {
        {
            role = 1003502,
            say = "story_801007_091_2_15",
            state = "smile"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 1003502,
                    time = 0.5
                },
                {
                    delay = 0.3
                },
                {
                    fadeOut = 0.2,
                    role = 1003502
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801007_091_2_16"
        },
        {
            commends = {
                {
                    move = "center",
                    role = 30001,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30001,
            say = "story_801007_091_2_17",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801007_091_2_18",
            state = "however"
        },
        {
            role = 30010,
            say = "story_801007_091_2_19",
            sayRoleName = "story_role_name_0"
        },
        {
            menu = {
                {
                    text = "story_801007_091_2_20",
                    jump = "Story_091_2_21"
                }
            }
        }
    },
    Story_091_2_21 = {
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30010,
                    fadePos = "left_4"
                },
                {
                    move = "left_2",
                    role = 30010,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30010,
            say = "story_801007_091_2_21",
            sayRoleName = "story_role_name_801007"
        },
        {
            role = 30001,
            say = "story_801007_091_2_22",
        },
        {
            commends = {
                {
                    soundEffect = "se_glock_fire"
                },
                {
                    filter = "white",
                    color = { 255, 255, 255, 1 },
                    layer = "forward",
                    time = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 30010,
                },
                {
                    fadeIn = 0,
                    role = 30011,
                    fadePos = "left_2"
                },
                {
                    delay = 0.2
                },
            }
        },
        {
            role = 30011,
            say = "story_801007_091_2_23",
            fontSize = 48,
            commends = {
                {
                    action = "shake",
                    role = 30011,
                    time = 0.3,
                    count = 10
                },

            }
        },
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 30011,
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30001,
            say = "story_801007_091_2_24",
            state = "angry",
            fontSize = 36
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 3001101,
                    fadePos = "right_2"
                },
                {
                    delay = 0.2
                },
                {
                    fadeIn = 0.3,
                    role = 3001102,
                    fadePos = "left_2"
                },
                {
                    delay = 0.2
                },
                {
                    fadeIn = 0.3,
                    role = 3001103,
                    fadePos = "right_3"
                },
                {
                    delay = 0.2
                },
                {
                    fadeIn = 0.3,
                    role = 3001104,
                    fadePos = "left_3"
                },
                {
                    delay = 0.5
                },
            }
        },
        {
            role = 30011,
            say = "story_801007_091_2_25"
        },
        {
            role = 30001,
            say = "story_801007_091_2_26",
            state = "angry"
        },
        {
            role = 30001,
            say = "story_801007_091_2_27"
        },
        -- 结束，进入对战，分支进入801021
        -- 做一个黑屏的快速退场
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    fadeOut = 0.3,
                    role = 3001101
                },
                {
                    fadeOut = 0.3,
                    role = 3001102
                },
                {
                    fadeOut = 0.3,
                    role = 3001103
                },
                {
                    fadeOut = 0.3,
                    role = 3001104
                },
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    scene = "",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        }
    }

}
