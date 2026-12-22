return {
    title = "story_801013_title",
    desc = "story_801013_desc",
    chapter_id = "801013",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    lan_set = {
        ["en"] = true,
        ["ko"] = true,
        ["cn"] = true,
        ["chs"] = true,
    },
    Actors = {
        -- 旁白
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- 葵 - 觉醒
        [1002901] = {
            role_id = 10029,
            skin_id = 1002901,
            name = "role_name_10029",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -60, y = -80}
        },
        -- 如月
        [1003502] = {
            role_id = 10035,
            skin_id = 1003502,
            name = "role_name_10035",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -100, y = -40 }
        },
        -- 如月
        [100350201] = {
            role_id = 10035,
            skin_id = 1003502,
            name = "role_name_10035",
            sex = 1,
            scale = { x = 1.6, y = 1.6 },
            offset = { x = -100, y = -240 }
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
        -- 影之狐
        [30006] = {
            role_id = 30006,
            name = "story_role_name_801003",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -30, y = 0},
            custom = "3rd_monster_4"
        },
        -- end2
        [99999] = {
            role_id = 99999,
            custom = "3rd_end2_text",
            sex = 1,
            scale = {x = 1,y = 1},
        },
        [99998] = {
            role_id = 99998,
            custom = "3rd_end1_text2",
            sex = 1,
            scale = {x = 1,y = 1},
        },
        [99997] = {
            role_id = 99997,
            custom = "3rd_end2_item",
            sex = 1,
            scale = {x = 1,y = 1},
        },
        [99996] = {
            role_id = 99996,
            custom = "3rd_end2_item",
            sex = 1,
            scale = {x = 1,y = 1},
        },
        [30016] = {
            role_id = 30016,
            name = "story_role_name_801012",
            sex = 1,
            scale = {x = 1.2,y = 1.2},
            offset = {x = -40, y = 0},
            custom = "3rd_monster_5"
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
                    scene = "bg_8010_7",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "amb_forset_terrorSE",
                    time = 2
                },
                {
                    skipTo = "Story_SkipTo1"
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
                    role = 1003502,
                    fadePos = "left_1",
                    state = "normal"
                },
                {
                    fadeIn = 0.5,
                    role = 1002901,
                    fadePos = "right_1",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1002901,
            say = "story_801013_001",
            state = "normal",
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
            role = 1002901,
            say = "story_801013_002",
            state = "smile"
        },
        {
            role = 1003502,
            say = "story_801013_003"
        },
        {
            menu = {
                {
                    text = "story_801013_004",
                    jump = "Story_006"
                },
                {
                    text = "story_801013_005",
                    jump = "Story_006"
                },
            }
        }
    },
    Story_006 = {
        {
            role = 1003502,
            say = "story_801013_006",
            state=  "however"
        },
        {
            role = 1002901,
            say = "story_801013_007",
            state = "smile"
        },
        {
            role = 1003502,
            say = "story_801013_008",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801013_009",
            state = "angry"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0.1
                },
                {
                    delay = 0.2
                },
                {
                    bgm = "amb_heart_quite",
                    time = 1
                },
                {
                    cameraShake = true,
                    count = 30,
                    time = 0.3
                },
                {
                    scene = "bg_8010_7_black",
                    time = 0,
                    roleOut = false
                },
                {
                    role = 1002901,
                    state = "shy"
                },
                {
                    role = 1003502,
                    state = "angry"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 1003502,
            say = "story_801013_010"
        },
        {
            role = 1003502,
            say = "story_801013_011"
        },
        {
            role = 0,
            say = "story_801013_012"
        },
        {
            role = 0,
            say = "story_801013_013"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    count = 30,
                    time = 0.3
                },
                {
                    scene = "bg_8010_7",
                    time = 0,
                    roleOut = false
                },
                {
                    pauseBgm = true,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1002901,
            say = "story_801013_014",
            state = "shy",
            commends = {
                {
                    bgm = "amb_forset_terrorSE",
                    time = 2
                }
            }
        },
        {
            role = 1002901,
            say = "story_801013_015"
        },
        {
            menu = {
                {
                    text = "story_801013_016",
                    jump = "Story_017"
                }
            }
        }
    },
    Story_017 = {
        {
            role = 1003502,
            say = "story_801013_017",
            state = "angry"
        },
        {
            role = 1003502,
            say = "story_801013_018"
        },
        {
            role = 1003502,
            say = "story_801013_019"
        },
        {
            role = 1003502,
            say = "story_801013_020",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_801013_021",
                    jump = "Story_022"
                }
            }
        }
    },
    Story_022 = {
        {
            role = 1003502,
            say = "story_801013_022",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801013_023",
            state = "angry"
        },
        {
            menu = {
                {
                    text = "story_801013_024",
                    jump = "Story_026"
                },
                {
                    text = "story_801013_025",
                    jump = "Story_026"
                }
            }
        }
    },
    Story_026 = {
        {
            role = 1003502,
            say = "story_801013_026"
        },
        {
            role = 1003502,
            say = "story_801013_027"
        },
        {
            menu = {
                {
                    text = "story_801013_028",
                    jump = "Story_029"
                },
            }
        }
    },
    Story_029 = {
        {
            role = 1003502,
            say = "story_801013_029",
            state = "however",
            commends = {
                {
                    uiDisplay = false
                }
            }
        },
        {
            role = 1003502,
            say = "story_801013_030"
        },
        {
            role = 1003502,
            say = "story_801013_031"
        },
        {
            role = 1002901,
            say = "story_801013_032",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801013_033",
            state = "smile"
        },
        {
            role = 1003502,
            say = "story_801013_034"
        },
        {
            menu = {
                {
                    text = "story_801013_035_1_1",
                    jump = "Story_035_1_2",
                    lockPlotId = 33
                },
                {
                    text = "story_801013_035_2_1",
                    jump = "Story_035_2_2",
                    lockPlotId = 24
                },
            }
        }
    },
    Story_SkipTo1 = {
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
                    bgm = "amb_forset_terrorSE",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 1002901,
                    state = "normal",
                    fadePos = "right_1"
                },
                {
                    fadeIn = 0.5,
                    role = 1003502,
                    state = "however",
                    fadePos = "left_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1003502,
            say = "story_801013_029",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801013_030"
        },
        {
            role = 1003502,
            say = "story_801013_031"
        },
        {
            role = 1002901,
            say = "story_801013_032",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801013_033",
            state = "smile"
        },
        {
            role = 1003502,
            say = "story_801013_034"
        },
        {
            menu = {
                {
                    text = "story_801013_035_1_1",
                    jump = "Story_035_1_2",
                    lockPlotId = 33
                },
                {
                    text = "story_801013_035_2_1",
                    jump = "Story_035_2_2",
                    lockPlotId = 24
                },
            }
        }
    },
    -- 分支
    Story_035_1_2 = {
        {
            role = 1003502,
            say = "story_801013_035_1_2",
            state = "smile",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    skipTo = "Story_SkipTo2"
                }
            }
        },
        {
            role = 1002901,
            say = "story_801013_035_1_3",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801013_035_1_4",
            state = "smile"
        },
        {
            role = 1003502,
            say = "story_801013_035_1_5"
        },
        {
            menu = {
                {
                    text = "story_801013_035_1_6",
                    jump = "Story_035_1_7"
                },
            }
        }
    },
    Story_035_1_7 = {
        {
            commends = {
                {
                    move = "left_down_1",
                    role = 1003502,
                    time = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 1003502
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 100350201,
                    state = "shy",
                    fadePos = "left_down_1"
                },
                {
                    move = "left_1",
                    role = 100350201,
                    time = 0.3
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 100350201,
            say = "story_801013_035_1_7"
        },
        {
            role = 0,
            say = "story_801013_035_1_8"
        },
        {
            role = 0,
            say = "story_801013_035_1_9"
        },
        {
            menu = {
                {
                    text = "story_801013_035_1_10",
                    jump = "Story_035_1_11"
                },
            }
        }
    },
    Story_035_1_11 = {
        {
            role = 100350201,
            say = "story_801013_035_1_11"
        },
        {
            role = 100350201,
            say = "story_801013_035_1_12"
        },
        {
            menu = {
                {
                    text = "story_801013_035_1_13_1_1",
                    jump = "Story_035_1_13_1_2"
                },
                {
                    text = "story_801013_035_1_13_2_1",
                    jump = "Story_035_1_13_2_2"
                },
            }
        }
    },
    Story_035_1_13_1_2 = {
        {
            role = 100350201,
            say = "story_801013_035_1_13_1_2",
            state = "however"
        },
        {
            role = 100350201,
            say = "story_801013_035_1_13_1_3",
            state=  "smile"
        },
        {
            commends = {
                {
                    move = "left_down_1",
                    role = 100350201,
                    time = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 100350201
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1003502,
                    state = "shy",
                    fadePos = "left_down_1"
                },
                {
                    move = "left_1",
                    role = 1003502,
                    time = 0.3
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801013_035_1_13_1_4"
        },
        {
            role = 1003502,
            say = "story_801013_035_1_13_1_5"
        },
        {
            role = 1003502,
            say = "story_801013_035_1_13_1_6"
        },
        {
            jump = "Story_035_1_14"
        }
    },
    Story_035_1_13_2_2 = {
        {
            role = 100350201,
            say = "story_801013_035_1_13_2_2"
        },
        {
            role = 0,
            say = "story_801013_035_1_13_2_3"
        },
        {
            role = 0,
            say = "story_801013_035_1_13_2_4"
        },
        {
            commends = {
                {
                    move = "left_down_1",
                    role = 100350201,
                    time = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 100350201
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1003502,
                    state = "shy",
                    fadePos = "left_down_1"
                },
                {
                    move = "left_1",
                    role = 1003502,
                    time = 0.3
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 1003502,
            say = "story_801013_035_1_13_2_5"
        },
        {
            role = 1003502,
            say = "story_801013_035_1_13_2_6"
        },
        {
            jump = "Story_035_1_14"
        }
    },
    Story_035_1_14 = {
        {
            commends = {
                {
                    move = "right_4",
                    role = 1003502,
                    time = 0.5
                },
                {
                    delay = 0.5
                },
                {
                    fadeOut = 0,
                    role = 1003502,
                },
                {
                    move = "center",
                    role = 1002901,
                    time = 0.5
                },
                {
                    delay = 0.7
                },
            }
        },
        {
            role = 0,
            say = "story_801013_035_1_14"
        },
        {
            commends = {
                {
                    scene = "",
                    transition = "blur",
                    time = 2
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 3
                },
                {
                    scene = "bg_shrine_night",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 1002901,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1002901,
            say = "story_801013_035_1_15",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801011_052_2_5",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801011_052_2_6",
            state = "smile"
        },
        {
            commends = {
                {
                    move = "left_4",
                    role  = 1002901,
                    time = 1
                },
                {
                    delay = 0.7
                },
                {
                    fadeOut = 0.3,
                    role = 1002901,
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_801011_052_2_7"
        },
        {
            role = 0,
            say = "story_801011_052_2_8",
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801011_052_2_9"
        },
        {
            role = 0,
            say = "story_801011_052_2_10"
        },
        {
            role = 0,
            say = "story_801011_052_2_11"
        },
        {
            role = 0,
            say = "story_801011_052_2_12"
        },
        {
            menu = {
                {
                    text = "story_801011_052_2_13",
                    jump = "Story_052_2_15"
                },
                {
                    text = "story_801011_052_2_14",
                    jump = "Story_052_2_15"
                },
            }
        }
    },
    Story_052_2_15 = {
        {
            role = 0,
            say = "story_801011_052_2_15"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    scene = "bg_shrine_night_black",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 30016,
                    fadePos = "center"
                },
                {
                    bgm = "amb_heart_slow",
                    time = 2
                },
                {
                    delay = 0.5
                },
            }
        },
        {
            role = 30016,
            say = "story_801011_052_2_16",
            sayRoleName = "story_role_name_0"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    fadeOut = 0,
                    role = 30016
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801011_052_2_17",
                    jump = "Story_052_2_18"
                },
            }
        }
    },
    Story_SkipTo2 = {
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
                    scene = "bg_shrine_night",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 0,
            say = "story_801011_052_2_15",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = false
                }
            }
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    scene = "bg_shrine_night_black",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 30016,
                    fadePos = "center"
                },
                {
                    bgm = "amb_heart_slow",
                    time = 2
                },
                {
                    delay = 0.5
                },
            }
        },
        {
            role = 30016,
            say = "story_801011_052_2_16",
            sayRoleName = "story_role_name_0"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    fadeOut = 0,
                    role = 30016
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801011_052_2_17",
                    jump = "Story_052_2_18"
                },
            }
        }
    },
    Story_052_2_18 = {
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0.1
                },
                {
                    delay = 0.2
                },
                {
                    bgm = "amb_heart_quite",
                    time = 0.5
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    fadeIn = 0,
                    role = 30016,
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 30016,
            say = "story_801011_052_2_18"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    fadeOut = 0,
                    role = 30016
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801011_052_2_19",
                    jump = "Story_052_2_20"
                },
            }
        }
    },
    Story_052_2_20 = {
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0.1
                },
                {
                    delay = 0.2
                },
                {
                    bgm = "amb_heart_danger",
                    time = 0.5
                },
                {
                    cameraShake = true,
                    time = 0.2,
                    count = 30
                },
                {
                    fadeIn = 0,
                    role = 30016,
                    fadePos = "center"
                },
                {
                    setSayDialog = "CGSayDialog"
                },
                {
                    delay = 0.3
                }
            }
        },
        -- todo：以下内容快慢变化+自动播放
        {
            role = 30016,
            say = "story_801011_052_2_20",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = false
                }
            }
        },
        {
            role = 30016,
            say = "story_801011_052_2_21"
        },
        {
            role = 30016,
            say = "story_801011_052_2_22"
        },
        {
            role = 30016,
            say = "story_801011_052_2_23"
        },
        {
            role = 30016,
            say = "story_801011_052_2_24"
        },
        {
            role = 30016,
            say = "story_801011_052_2_25"
        },
        {
            role = 30016,
            say = "story_801011_052_2_26"
        },
        {
            role = 30016,
            say = "story_801011_052_2_27"
        },
        {
            role = 30016,
            say = "story_801011_052_2_28"
        },
        {
            role = 30016,
            say = "story_801011_052_2_29"
        },
        {
            role = 30016,
            say = "story_801011_052_2_30"
        },
        {
            commends = {
                {
                    setSayDialog = "NarrationSayDialog"
                },
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 1
                },
            }
        },
        {
            role = 30016,
            say = "story_801011_052_2_31",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        -- end1
        {
            commends = {
                {
                    setSayDialog = "CGSayDialog"
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    bgm = "bgm_terror",
                    time = 2
                },
                {
                    scene = "bg_8010_end_1",
                    time = 2,
                    transition = "blur"
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 2,
                    role = 99999,
                    state = "jp",
                    fadePos = "center"
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 2,
                    role = 99998,
                    fadePos = "center"
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 2,
                    role = 99997,
                    fadePos = "center",
                    state = "item1",
                },
                {
                    fadeIn = 2,
                    role = 99996,
                    state = "item2",
                    fadePos = "center"
                },
            }
        },
        {
            commends = {
                {
                    delay = 2
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 2,
                    role = 99996
                },
                {
                    fadeOut = 2,
                    role = 99997
                },
                {
                    fadeOut = 2,
                    role = 99998
                },
                {
                    fadeOut = 2,
                    role = 99999
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    scene = "",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
    },
    -- 分支
    Story_035_2_2 = {
        {
            role = 1003502,
            say = "story_801013_035_2_2",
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
            role = 1003502,
            say = "story_801013_035_2_3"
        },
        {
            role = 1003502,
            say = "story_801013_035_2_4"
        },
        {
            role = 1002901,
            say = "story_801013_035_2_5",
            state = "shy"
        },
        {
            role = 1003502,
            say = "story_801013_035_2_6"
        },
        {
            role = 1003502,
            say = "story_801013_035_2_7_1"
        },
        {
            role = 1003502,
            say = "story_801013_035_2_7_2"
        },
        {
            menu = {
                {
                    text = "story_801013_035_2_8",
                    jump = "Story_035_2_10"
                },
                {
                    text = "story_801013_035_2_9",
                    jump = "Story_035_2_10"
                },
            }
        }
    },
    Story_035_2_10 = {
        {
            role = 1003502,
            say = "story_801013_035_2_10",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801013_035_2_11",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_801013_035_2_12",
                    jump = "Story_035_2_14"
                },
                {
                    text = "story_801013_035_2_13",
                    jump = "Story_035_2_14"
                },
            }
        }
    },
    Story_035_2_14 = {
        {
            role = 1003502,
            say = "story_801013_035_2_14",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801013_035_2_15",
            state = "smile"
        },
        {
            role = 1003502,
            say = "story_801013_035_2_16"
        },
        {
            menu = {
                {
                    text = "story_801013_035_2_17",
                    jump = "Story_035_2_18"
                },
            }
        }
    },
    Story_035_2_18 = {
        {
            role = 1002901,
            say = "story_801013_035_2_18",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801013_035_2_19",
            state = "angry"
        },
        {
            role = 1002901,
            say = "story_801013_035_2_20"
        },
        {
            role = 0,
            say = "story_801013_035_2_21",
            commends = {
                {
                    move = "right_2",
                    role = 1002901,
                    time = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1002901
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801013_035_2_22",
                    jump = "Story_035_2_23"
                },
            }
        }
    },
    Story_035_2_23 = {
        {
            role = 1003502,
            say = "story_801013_035_2_23",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801013_035_2_24",
            state = "angry"
        },
        {
            role = 1003502,
            say = "story_801013_035_2_25"
        },
        {
            menu = {
                {
                    text = "story_801013_035_2_26",
                    jump = "Story_035_2_27"
                },
            }
        }
    },
    Story_035_2_27 = {
        {
            role = 1003502,
            say = "story_801013_035_2_27"
        },
        {
            role = 1003502,
            say = "story_801013_035_2_28"
        },
        -- 结束，进入对战，分支进入801014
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
    }
}