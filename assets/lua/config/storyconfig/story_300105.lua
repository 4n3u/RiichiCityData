return {
    title = "story_300105_title",
    desc = "story_300105_desc",
    chapter_id = "300105",
    -- Controller = "MoStoryCtrl",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        -- 手机
        [0] = {
            role_id = 0,
            sex = 2
        },
        [40000] = {
            role_id = 40000,
            name = "story_role_name_7"
        },
        -- 少女A
        [50003] = {
            role_id = 50003,
            name = "story_role_name_300105",
            sex = 1
        },
        -- 少女B
        [50002]  = {
            role_id = 50002,
            name = "story_role_name_300106",
            sex = 1
        },
        -- 少女C
        [50001] = {
            role_id = 50001,
            name = "story_role_name_300107",
            sex = 1
        },
        [10023] = {
            role_id = 10023,
            name = "role_name_10023",
            sex = 1,
            scale = {x = 0.88,y = 0.88},
            offset = {x = -80, y = 10}
        },
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 0.85, y = 0.85},
            offset = {x = -110, y = -50}
        },
        [10002] = {
            role_id = 10002,
            name = "role_name_10002",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -140, y = -70}
        },
        [10003] = {
            role_id = 10003,
            name = "role_name_10003",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -20, y = -90}
        },
    },

    StoryStart = {
        -- 入场
        {
            commends = {
                {
                    setSayDialog = "GuideSayDialog",
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_riichicity_sunny",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 40000,
            say = "story_300105_001",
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
            role = 0,
            say = "story_300105_002"
        },
        {
            role = 0,
            say = "story_300105_003"
        },
        {
            menu = {
                {
                    text = "story_300105_004_1_0",
                    jump = "Story_004_1"
                },
                {
                    text = "story_300105_004_2_0",
                    jump = "Story_005"
                }
            }
        }
    },
    Story_004_1 = {
        {
            role = 10023,
            say = "story_300105_004_1_1",
            state = "smile"
        },
        {
            role = 10023,
            say = "story_300105_004_1_2"
        },
        {
            role = 10023,
            say = "story_300105_004_1_3"
        },
        {
            menu = {
                {
                    text = "story_300105_004_1_4_1_0",
                    jump = "Story_004_1_4_1"
                },
                {
                    text = "story_300105_004_1_4_2_0",
                    jump = "Story_004_1_4_2"
                }
            }
        }
    },
    Story_004_1_4_1 = {
        {
            role = 10023,
            say = "story_300105_004_1_4_1_1"
        },
        {
            jump = "Story_005"
        }
    },
    Story_004_1_4_2 = {
        {
            role = 10023,
            say = "story_300105_004_1_4_2_1"
        },
        {
            jump = "Story_005"
        }
    },
    Story_005 = {
        {
            role = 0,
            say = "story_300105_005",
            commends = {
                {
                    cameraShake = true,
                    time = 0.5,
                    count = 10
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10023,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10023,
            say = "story_300105_006"
        },
        {
            role = 10023,
            say = "story_300105_007",
            state = "angry"
        },
        {
            menu = {
                {
                    text = "story_300105_008_1_0",
                    jump = "Story_008_1"
                },
                {
                    text = "story_300105_008_2_0",
                    jump = "Story_008_2"
                }
            }
        }
    },
    Story_008_1 = {
        {
            role = 10023,
            say = "story_300105_008_1_1",
            state = "smile"
        },
        {
            jump = "Story_009"
        }
    },
    Story_008_2 = {
        {
            role = 10023,
            say = "story_300105_008_2_1",
            state = "smile"
        },
        {
            jump = "Story_009"
        }
    },
    Story_009 = {
        {
            role = 10023,
            say = "story_300105_009"
        },
        {
            role = 10023,
            say = "story_300105_010",
            state = "angry"
        },
        {
            role = 10023,
            say = "story_300105_011"
        },
        {
            role = 10023,
            say = "story_300105_012"
        },
        {
            role = 10023,
            say = "story_300105_013"
        },
        {
            role = 10023,
            say = "story_300105_014"
        },
        {
            role = 10023,
            say = "story_300105_015"
        },
        {
            role = 10023,
            say = "story_300105_016",
            bubble = "angry"
        },
        {
            role = 10023,
            say = "story_300105_017"
        },
        {
            role = 10023,
            say = "story_300105_018",
            commends = {
                {
                    action = "jump",
                    time = 0.4,
                    count = 1,
                    role = 10023
                }
            }
        },
        {
            menu = {
                {
                    text = "story_300105_019_1_0",
                    jump = "Story_019_1"
                },
                {
                    text = "story_300105_019_2_0",
                    jump = "Story_019_2"
                }
            }
        }
    },
    Story_019_1 = {
        {
            role = 10023,
            say = "story_300105_019_1_1"
        },
        {
            menu = {
                {
                    text = "story_300105_020_1_0",
                    jump = "Story_021"
                },
                {
                    text = "story_300105_020_2_0",
                    jump = "Story_021"
                }
            }
        }
    },
    Story_019_2 = {
        {
            role = 10023,
            say = "story_300105_019_2_1"
        },
        {
            menu = {
                {
                    text = "story_300105_020_1_0",
                    jump = "Story_021"
                },
                {
                    text = "story_300105_020_2_0",
                    jump = "Story_021"
                }
            }
        }
    },
    Story_021 = {
        {
            role = 10023,
            say = "story_300105_021",
            state = "however"
        },
        {
            role = 10023,
            say = "story_300105_022"
        },
        {
            role = 10023,
            say = "story_300105_023"
        },
        {
            role = 10023,
            say = "story_300105_024"
        },
        {
            role = 10023,
            say = "story_300105_025",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_300105_026_1_0",
                    jump = "Story_026_1"
                },
                {
                    text = "story_300105_026_2_0",
                    jump = "Story_026_2"
                }
            }
        }
    },
    Story_026_1 = {
        {
            role = 10023,
            say = "story_300105_026_1_1"
        },
        {
            jump = "Story_027"
        }
    },
    Story_026_2 = {
        {
            role = 10023,
            say = "story_300105_026_2_1"
        },
        {
            jump = "Story_027"
        }
    },
    Story_027 = {
        {
            role = 10023,
            say = "story_300105_027",
            state = "however"
        },
        {
            role = 10023,
            say = "story_300105_028",
            state = "normal"
        },
        -- 转场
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
                    role = 10023
                },
                {
                    scene = "bg_churchill_school_gate",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_300105_029",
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
            role = 0,
            say = "story_300105_030",
        },
        {
            role = 0,
            say = "story_300105_031"
        },
        {
            role = 0,
            say = "story_300105_032"
        },
        {
            role = 0,
            say = "story_300105_033"
        },
        {
            role = 0,
            say = "story_300105_034"
        },
        {
            role = 0,
            say = "story_300105_035"
        },
        {
            role = 0,
            say = "story_300105_036"
        },
        -- 场景切换
        {
            commends = {
                {
                    scene = "bg_churchill_school_corridor",
                    transition = "black",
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
                    fadeIn = 0,
                    role = 10023,
                    fadePos = "left_4",
                    state = "smile"
                },
                {
                    move = "left_2",
                    role = 10023,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    move = "center",
                    role = 10023,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10023,
            say = "story_300105_037"
        },
        {
            role = 10023,
            say = "story_300105_038"
        },
        {
            role = 50003,
            say = "story_300105_039"
        },
        {
            role = 0,
            say = "story_300105_040"
        },
        {
            role = 10023,
            say = "story_300105_041",
            state = "happy"
        },
        {
            role = 50003,
            say = "story_300105_042"
        },
        {
            role = 50002,
            say = "story_300105_043"
        },
        {
            role = 50001,
            say = "story_300105_044"
        },
        {
            role = 0,
            say = "story_300105_045"
        },
        {
            role = 10023,
            say = "story_300105_046",
            state = "smile"
        },
        {
            role = 0,
            say = "story_300105_047"
        },
        {
            role = 0,
            say = "story_300105_048"
        },
        {
            role = 0,
            say = "story_300105_049"
        },
        {
            role = 0,
            say = "story_300105_050"
        },
        {
            role = 10023,
            say = "story_300105_051"
        },
        {
            role = 10023,
            say = "story_300105_052",
            state = "normal",
            bubble = "amazed"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10003,
                    fadePos = "right_4"
                },
                {
                    move = "right_2",
                    role = 10003,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10003,
            say = "story_300105_053",
            sayRoleName = "story_role_name_300105"
        },
        {
            role = 10003,
            say = "story_300105_054",
            sayRoleName = "story_role_name_300105"
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 10023,
                    time = 0.7
                },
                {
                    move = "right_1",
                    role = 10003,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10003,
            say = "story_300105_055",
            bubble = "hubbub",
            sayRoleName = "story_role_name_300105"
        },
        {
            role = 0,
            say = "story_300105_056"
        },
        {
            role = 10003,
            say = "story_300105_057",
            sayRoleName = "story_role_name_300105",
            commends = {
                {
                    action = "squat",
                    role = 10003,
                    time = 0.7,
                    count = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 10003,
            say = "story_300105_058",
            sayRoleName = "story_role_name_300105"
        },
        {
            role = 10023,
            say = "story_300105_059",
            state = "smile",
        },
        {
            role = 10003,
            say = "story_300105_060",
            sayRoleName = "story_role_name_300105"
        },
        {
            role = 10003,
            say = "story_300105_061",
            sayRoleName = "story_role_name_300105"
        },
        {
            role = 0,
            say = "story_300105_062"
        },
        {
            menu = {
                {
                    text = "story_300105_063_1_0",
                    jump = "Story_063_1"
                },
                {
                    text = "story_300105_063_2_0",
                    jump = "Story_063_2"
                }
            }
        }
    },
    Story_063_1 = {
        {
            role = 10003,
            say = "story_300105_063_1_1",
            sayRoleName = "story_role_name_300105"
        },
        {
            jump = "Story_064"
        }
    },
    Story_063_2 = {
        {
            role = 10003,
            say = "story_300105_063_2_1",
            sayRoleName = "story_role_name_300105"
        },
        {
            jump = "Story_064"
        }
    },
    Story_064 = {
        {
            role = 10023,
            say = "story_300105_064"
        },
        {
            role = 10003,
            say = "story_300105_065",
            sayRoleName = "story_role_name_300105"
        },
        {
            role = 0,
            say = "story_300105_066"
        },
        {
            role = 10003,
            say = "story_300105_067",
            sayRoleName = "role_name_10003"
        },
        {
            role = 10003,
            say = "story_300105_068",
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 10003,
                    time = 0.7
                },
                {
                    move = "center",
                    role = 10023,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 10003,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10003,
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 10023,
            say = "story_300105_069",
            state = "smile"
        },
        {
            role = 10023,
            say = "story_300105_070"
        },
        -- CG切入
        {
            commends = {
                {
                    soundEffect = "se_door_open"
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
                    scene = "white",
                    time = 2,
                    transition = "blur"
                },
                {
                    delay = 2
                }
            }
        },
        {
            commends = {
                {
                    scene = "cg_300105_1",
                    transition = "blur",
                    time = 2.5
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            role = 0,
            say = "story_300105_071",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "bgm_activity_room",
                    time = 2
                },
            }
        },
        {
            role = 0,
            say = "story_300105_072"
        },
        {
            role = 10002,
            say = "story_300105_073"
        },
        {
            role = 10002,
            say = "story_300105_074"
        },
        {
            role = 10023,
            say = "story_300105_075"
        },
        {
            role = 10023,
            say = "story_300105_076"
        },
        -- CG变化
        {
            commends = {
                {
                    scene = "cg_300105_2",
                },
                {
                    cameraShake = true,
                    time = 0.5,
                    count = 10
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 10001,
            say = "story_300105_077"
        },
        {
            role = 10002,
            say = "story_300105_078"
        },
        {
            role = 10023,
            say = "story_300105_079"
        },
        -- CG变化
        {
            commends = {
                {
                    scene = "cg_300105_3",
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 10001,
            say = "story_300105_080"
        },
        {
            role = 10001,
            say = "story_300105_081"
        },
        {
            role = 10001,
            say = "story_300105_082"
        },
        -- CG变化
        {
            commends = {
                {
                    scene = "cg_300105_4",
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 10002,
            say = "story_300105_083"
        },
        {
            role = 0,
            say = "story_300105_084"
        },
        {
            role = 0,
            say = "story_300105_085"
        },
        -- 场景切换
        {
            commends = {
                {
                    scene = "black",
                    time = 0.7,
                    transition = "blur"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            commends = {
                {
                    scene = "activity_room",
                    resPath = "ComeBackMain",
                    time = 1,
                    transition = "blur"
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_1",
                    state = "angry"
                },
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "right_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_300105_086"
        },
        {
            role = 10001,
            say = "story_300105_087",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_300105_088"
        },
        {
            role = 10001,
            say = "story_300105_089"
        },
        {
            role = 10002,
            say = "story_300105_090"
        },
        {
            role = 10002,
            say = "story_300105_091",
            state = "smile"
        },
        {
            role = 10002,
            say = "story_300105_092"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10023,
                    fadePos = "left_4",
                    state = "angry"
                },
                {
                    move = "left_2",
                    role = 10023,
                    time = 0.5
                },
                {
                    move = "center",
                    role = 10001,
                    time = 0.5
                },
                {
                    move = "right_2",
                    role = 10002,
                    time = 0.5
                },
                {
                    role = 10002,
                    state = "angry"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10023,
            say = "story_300105_093",
        },
        {
            role = 10023,
            say = "story_300105_094",
            nameInject = true,
            state = "smile",
            commends = {
                {
                    role = 10002,
                    state = "however"
                }
            }
        },
        {
            role = 10001,
            say = "story_300105_095",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_300105_096",
            state = "happy"
        },
        {
            role = 0,
            say = "story_300105_097"
        },
        {
            menu = {
                {
                    text = "story_300105_098_1_0",
                    jump = "Story_098_1"
                },
                {
                    text = "story_300105_098_2_0",
                    jump = "Story_098_2"
                },
                {
                    text = "story_300105_098_3_0",
                    jump = "Story_098_3"
                },
            }
        }
    },
    Story_098_1 = {
        {
            role = 10001,
            say = "story_300105_098_1_1",
        },
        {
            role = 10001,
            say = "story_300105_098_1_2"
        },
        {
            jump = "Story_099"
        }
    },
    Story_098_2 = {
        {
            role = 10001,
            say = "story_300105_098_2_1",
            state = "angry"
        },
        {
            jump = "Story_099"
        }
    },
    Story_098_3 = {
        {
            role = 10023,
            say = "story_300105_098_3_1",
            state = "angry"
        },

        {
            jump = "Story_099"
        }
    },
    Story_099 = {
        {
            role = 0,
            say = "story_300105_099"
        },
        {
            role = 0,
            say = "story_300105_100"
        },
        {
            role = 0,
            say = "story_300105_101"
        },
        {
            role = 10023,
            say = "story_300105_102",
            state = "smile"
        },
        {
            role = 10023,
            say = "story_300105_103"
        },
        {
            role = 10001,
            say = "story_300105_104",
            state = "happy"
        },
        {
            role = 10002,
            say = "story_300105_105",
            state = "smile"
        },
        {
            role = 10002,
            say = "story_300105_106"
        },
        {
            role = 10023,
            say = "story_300105_107",
            state = "normal"
        },
        {
            role = 10023,
            say = "story_300105_108",
            state = "angry"
        },
        {
            role = 0,
            say = "story_300105_109"
        },
        {
            role = 10023,
            say = "story_300105_110",
            state = "however"
        },
        {
            role = 10023,
            say = "story_300105_111",
            state = "smile"
        },
        {
            role = 0,
            say = "story_300105_112"
        },
        {
            role = 0,
            say = "story_300105_113"
        },
        {
            menu = {
                {
                    text = "story_300105_114_1_0",
                    jump = "Story_114_1"
                },
                {
                    text = "story_300105_114_2_0",
                    jump = "Story_114_2"
                }
            }
        }
    },
    Story_114_1 = {
        {
            role = 10023,
            say = "story_300105_114_1_1"
        },
        {
            jump = "Story_115"
        }
    },
    Story_114_2 = {
        {
            role = 10023,
            say = "story_300105_114_2_1"
        },
        {
            jump = "Story_115"
        }
    },
    Story_115 = {
        {
            role = 10001,
            say = "story_300105_115",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_300105_116"
        },
        {
            role = 0,
            say = "story_300105_117"
        },
        {
            role = 10023,
            say = "story_300105_118",
            state = "however"
        },
        {
            role = 10002,
            say = "story_300105_119"
        },
        {
            role = 10002,
            say = "story_300105_120"
        },
        {
            role = 10023,
            say = "story_300105_121"
        },
        {
            role = 10023,
            say = "story_300105_122",
            state = "smile"
        },
        {
            role = 0,
            say = "story_300105_123"
        },
        {
            role = 0,
            say = "story_300105_124"
        },
        {
            role = 10002,
            say = "story_300105_125",
            state = "smile"
        },
        {
            role = 10002,
            say = "story_300105_126",
            state = "normal"
        },
        {
            role = 10001,
            say = "story_300105_127",
            state = "smile"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                },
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
                    role = 10023
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    scene = "black",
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