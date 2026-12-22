return {
    title = "story_800307_title",
    desc = "story_800307_desc",
    chapter_id = "800307",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        [99999] = {
            role_id = 0,
            name = "story_role_name_800303",
            sex = 2
        },
        [99998] = {
            role_id = 0,
            name = "story_role_name_800307",
            sex = 2
        },
        -- 钰烛-青年
        [10024] = {
            role_id = 10024,
            skin_id = 1002401,
            name = "role_name_10024",
            sex = 1,
            scale = {x = 1.05,y = 1.05},
            offset = {x = -60, y = -50}
        },
        -- 爱丽丝
        [10010] = {
            role_id = 10010,
            name = "role_name_10010",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -30, y = -60}
        },
        -- 小仓奏
        [10021] = {
            role_id = 10021,
            name = "role_name_10021",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -100, y = -55}
        },
        -- 不破真昼
        [10022] = {
            role_id = 10022,
            name = "role_name_10022",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -50, y = -45}
        },
    },

    StoryStart = {
        -- 入场
        {
            commends = {
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    scene = "bg_bedroom",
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
                    delay = 1.8
                },
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_daily",
                    time = 3
                },
                {
                    fadeIn = 0,
                    role = 10024,
                    fadePos = "left_4"
                },
                {
                    move = "center",
                    role = 10024,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10024,
            say = "story_800307_001",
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
            say = "story_800307_002",
        },
        {
            menu = {
                {
                    text = "story_800307_003_1_1",
                    jump = "Story_003_1",
                },
                {
                    text = "story_800307_003_2_1",
                    jump = "Story_003_2"
                }
            }
        }
    },
    Story_003_1 = {
        {
            role = 10024,
            say = "story_800307_003_1_2",
            state = "smile"
        },
        {
            role = 10024,
            say = "story_800307_003_1_3",
        },
        {
            menu = {
                {
                    text = "story_800307_003_1_4_1_1",
                    jump = "Story_003_1_4_1"
                },
                {
                    text = "story_800307_003_1_4_2_1",
                    jump = "Story_003_1_4_2"
                }
            }
        }
    },
    Story_003_1_4_1 = {
        {
            role = 10024,
            say = "story_800307_003_1_4_1_2"
        },
        {
            role = 10024,
            say = "story_800307_003_1_4_1_3"
        },
        {
            jump = "Story_003_1_5"
        }
    },
    Story_003_1_4_2 = {
        {
            role = 10024,
            say = "story_800307_003_1_4_2_2"
        },
        {
            role = 10024,
            say = "story_800307_003_1_4_2_3"
        },
        {
            jump = "Story_003_1_5"
        }
    },
    Story_003_1_5 = {
        -- #### 运镜贴脸
        -- todo
        {
            commends = {
                {
                    shot = {
                        {
                            path = {107},
                            type = "curve",
                            focal = 1.5,
                            time = 2
                        }
                    }
                },
                {
                    delay = 2.2
                }
            }
        },
        {
            role = 0,
            say = "story_800307_003_1_5",
            gray = "none"
        },
        {
            role = 10024,
            say = "story_800307_003_1_6"
        },
        {
            role = 10024,
            say = "story_800307_003_1_7"
        },
        {
            commends = {
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            focal = 1,
                            time = 2
                        }
                    }
                },
                {
                    delay = 2
                }
            }
        },
        {
            jump = "Story_004"
        }
    },
    Story_003_2 = {
        {
            role = 10024,
            say = "story_800307_003_2_2",
            state = "smile"
        },
        {
            role = 10024,
            say = "story_800307_003_2_3"
        },
        {
            jump = "Story_004"
        }
    },
    Story_004 = {
        {
            role = 10024,
            say = "story_800307_004"
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 10024,
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10024
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_800307_005"
        },
        {
            role = 0,
            say = "story_800307_006"
        },
        {
            role = 0,
            say = "story_800307_007"
        },
        {
            role = 0,
            say = "story_800307_008",
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 99999,
            say = "story_800307_009",
            commends = {
                {
                    cameraShake = true,
                    time = 1,
                    count = 10
                },
                {
                    soundEffect = "se_door_open_heavy"
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10024,
                    fadePos = "left_4",
                    state = "angry"
                },
                {
                    move = "center",
                    role = 10024,
                    time = 0.5,
                    action = "run"
                },
                {
                    bgm = "bgm_question",
                    time = 3
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10024,
            say = "story_800307_010",
        },

        -- 场景切换
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = true
                },
                {
                    fadeOut = 0.3,
                    role = 10024,
                },
                {
                    scene = "",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_music_room",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_800307_011",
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
            say = "story_800307_012"
        },
        {
            role = 0,
            say = "story_800307_013"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10010,
                    fadePos = "right_1"
                },
                {
                    fadeIn = 0.5,
                    role = 10024,
                    state = "normal",
                    fadePos = "left_1"
                }
            }
        },
        {
            role = 10010,
            say = "story_800307_014"
        },
        {
            role = 10010,
            say = "story_800307_015"
        },
        {
            role = 10024,
            say = "story_800307_016",
            state = "however"
        },
        {
            role = 10024,
            say = "story_800307_017"
        },
        {
            role = 10010,
            say = "story_800307_018"
        },
        {
            role = 10010,
            say = "story_800307_019"
        },
        {
            role = 10024,
            say = "story_800307_020"
        },
        -- 场景切换
        {
            commends = {
                {
                    move = "left_4",
                    role = 10024,
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10024
                },
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 0.3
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
                    delay = 2
                },
                {
                    scene = "bg_corridor",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            role = 0,
            say = "story_800307_021",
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
                    role = 10024,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 99998,
            say = "story_800307_022"
        },
        {
            role = 10024,
            say = "story_800307_023"
        },
        {
            role = 10024,
            say = "story_800307_024"
        },
        {
            role = 99998,
            say = "story_800307_025"
        },
        {
            role = 99998,
            say = "story_800307_026"
        },
        {
            role = 99998,
            say = "story_800307_027"
        },
        {
            role = 10024,
            say = "story_800307_028"
        },
        {
            role = 10024,
            say = "story_800307_029",
            state = "smile"
        },
        {
            role = 99998,
            say = "story_800307_030"
        },
        {
            role = 99998,
            say = "story_800307_031"
        },
        {
            role = 99998,
            say = "story_800307_032"
        },
        {
            role = 99998,
            say = "story_800307_033"
        },
        {
            role = 99998,
            say = "story_800307_034"
        },
        {
            role = 99998,
            say = "story_800307_035"
        },
        {
            role = 10024,
            say = "story_800307_036",
            state = "normal"
        },
        {
            role = 99998,
            say = "story_800307_037"
        },
        {
            role = 99998,
            say = "story_800307_038"
        },
        {
            role = 10024,
            say = "story_800307_039"
        },
        {
            role = 10024,
            say = "story_800307_040",
            state = "however"
        },
        {
            role = 99998,
            say = "story_800307_041"
        },
        {
            role = 99998,
            say = "story_800307_042"
        },
        {
            role = 99998,
            say = "story_800307_043"
        },
        {
            role = 0,
            say = "story_800307_044",
            commends = {
                {
                    pauseBgm = true,
                    time = 0.1
                }
            }
        },
        {
            role = 10024,
            say = "story_800307_045",
            commends = {
                {
                    bgm = "bgm_turning",
                    time = 1
                }
            }
        },
        {
            role = 99998,
            say = "story_800307_046"
        },
        {
            role = 99998,
            say = "story_800307_047"
        },
        {
            role = 99998,
            say = "story_800307_048"
        },
        {
            role = 10024,
            say = "story_800307_049",
            fontSize = 48
        },
        {
            role = 99998,
            say = "story_800307_050",
            fontSize = 36
        },
        {
            role = 99998,
            say = "story_800307_051"
        },
        {
            role = 10024,
            say = "story_800307_052",
            state = "smile"
        },
        {
            role = 10024,
            say = "story_800307_053",
            state = "angry"
        },
        {
            role = 99998,
            say = "story_800307_054"
        },
        {
            role = 99998,
            say = "story_800307_055"
        },
        {
            role = 99998,
            say = "story_800307_056"
        },
        {
            role = 99998,
            say = "story_800307_057"
        },
        {
            role = 99998,
            say = "story_800307_058"
        },
        -- 场景切换
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    fadeOut = 0.3,
                    role = 10024,
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    scene = "white",
                    transition = "white",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    filter = "white",
                    color = {240,135,25,0.3},
                    layer = "forward",
                    time = 2
                },
                {
                    scene = "bg_bedroom",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_daily",
                    time = 3
                },
                {
                    fadeIn = 0.5,
                    role = 10024,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10024,
            say = "story_800307_059",
            bubble = "surprise",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10024,
            say = "story_800307_060",
            state = "angry"
        },
        {
            role = 10024,
            say = "story_800307_061"
        },
        {
            role = 10024,
            say = "story_800307_062",
        },
        {
            role = 10024,
            say = "story_800307_063"
        },
        {
            menu = {
                {
                    text = "story_800307_064",
                    jump = "Story_065"
                }
            }
        }
    },
    Story_065 = {
        {
            role = 10024,
            say = "story_800307_065",
            state = "normal"
        },
        {
            role = 10024,
            say = "story_800307_066"
        },
        {
            role = 10024,
            say = "story_800307_067"
        },
        {
            role = 10024,
            say = "story_800307_068",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 10024,
            say = "story_800307_069"
        },
        {
            role = 10024,
            say = "story_800307_070",
            state = "angry"
        },
        {
            role = 10024,
            say = "story_800307_071"
        },
        {
            menu = {
                {
                    text = "story_800307_072",
                    jump = "Story_073"
                }
            }
        },
    },
    Story_073 = {
        {
            menu = {
                {
                    text = "story_800307_073",
                    jump = "Story_074"
                }
            }
        }
    },
    Story_074 = {
        {
            menu = {
                {
                    text = "story_800307_074",
                    jump = "Story_075"
                }
            }
        }
    },
    Story_075 = {
        {
            role = 10024,
            say = "story_800307_075",
            state = "angry"
        },
        {
            role = 10024,
            say = "story_800307_076"
        },
        {
            role = 10024,
            say = "story_800307_077"
        },
        {
            menu = {
                {
                    text = "story_800307_078_1_1",
                    jump = "Story_078_1"
                },
                {
                    text = "story_800307_078_2_1",
                    jump = "Story_078_2"
                }
            }
        }
    },
    Story_078_1 = {
        {
            role = 10024,
            say = "story_800307_078_1_2",
            state = "however"
        },
        {
            jump = "Story_079"
        }
    },
    Story_078_2 = {
        {
            role = 10024,
            say = "story_800307_078_2_2",
            state = "shy"
        },
        {
            jump = "Story_079"
        }
    },
    Story_079 = {
        {
            role = 0,
            say = "story_800307_079"
        },
        {
            menu = {
                {
                    text = "story_800307_080",
                    jump = "Story_081"
                }
            }
        }
    },
    Story_081 = {
        {
            menu = {
                {
                    text = "story_800307_081",
                    jump = "Story_082"
                }
            }
        }
    },
    Story_082 = {
        {
            menu = {
                {
                    text = "story_800307_082",
                    jump = "Story_083"
                }
            }
        }
    },
    Story_083 = {
        {
            role = 10024,
            say = "story_800307_083",
            state = "however"
        },
        {
            role = 10024,
            say = "story_800307_084"
        },
        {
            menu = {
                {
                    text = "story_800307_085_1_1",
                    jump = "Story_085_1"
                },
                {
                    text = "story_800307_085_2_1",
                    jump = "Story_085_2"
                }
            }
        }
    },
    Story_085_1 = {
        {
            role = 10024,
            say = "story_800307_085_1_2"
        },
        {
            menu = {
                {
                    text = "story_800307_086",
                    jump = "Story_087"
                }
            }
        }
    },
    Story_085_2 = {
        {
            role = 10024,
            say = "story_800307_085_2_2"
        },
        {
            menu = {
                {
                    text = "story_800307_086",
                    jump = "Story_087"
                }
            }
        }
    },
    Story_087 = {
        {
            menu = {
                {
                    text = "story_800307_087",
                    jump = "Story_088"
                }
            }
        }
    },
    Story_088 = {
        {
            menu = {
                {
                    text = "story_800307_088",
                    jump = "Story_089"
                }
            }
        }
    },
    Story_089 = {
        {
            menu = {
                {
                    text = "story_800307_089",
                    jump = "Story_090"
                }
            }
        }
    },
    Story_090 = {
        {
            menu = {
                {
                    text = "story_800307_090",
                    jump = "Story_091"
                }
            }
        }
    },
    Story_091 = {
        {
            role = 10024,
            say = "story_800307_091",
            state = "shy"
        },
        {
            role = 10024,
            say = "story_800307_092"
        },
        {
            role = 10024,
            say = "story_800307_093"
        },
        {
            role = 10024,
            say = "story_800307_094"
        },
        -- 场景切换
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    fadeOut = 0.3,
                    role = 10024
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    scene = "white",
                    transition = "white",
                    time = 2
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_corridor",
                    transition = "blur",
                    time = 1.5,
                },
                {
                    delay = 2
                }
                
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_turning"
                },
                {
                    fadeIn = 0.5,
                    role = 10024,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10024,
            say = "story_800307_095",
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
            role = 10024,
            say = "story_800307_096"
        },
        {
            role = 99998,
            say = "story_800307_097"
        },
        {
            role = 10024,
            say = "story_800307_098"
        },
        {
            role = 99998,
            say = "story_800307_099"
        },
        {
            role = 10024,
            say = "story_800307_100",
            state = "normal"
        },
        {
            role = 99998,
            say = "story_800307_101"
        },
        {
            role = 99998,
            say = "story_800307_102"
        },
        {
            role = 99998,
            say = "story_800307_103"
        },
        {
            role = 10024,
            say = "story_800307_104",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10024,
            say = "story_800307_105"
        },
        {
            role = 10024,
            say = "story_800307_106"
        },
        {
            role = 99998,
            say = "story_800307_107"
        },
        {
            role = 10024,
            say = "story_800307_108",
            state = "smile"
        },
        {
            role = 10024,
            say = "story_800307_109"
        },
        {
            role = 10024,
            say = "story_800307_110",
            state = "happy"
        },
        {
            role = 10024,
            say = "story_800307_111"
        },
        {
            role = 99998,
            say = "story_800307_112"
        },
        {
            role = 10024,
            say = "story_800307_113",
            state = "smile"
        },
        {
            role = 10024,
            say = "story_800307_114",
            state = "normal"
        },
        {
            role = 10024,
            say = "story_800307_115",
            state = "angry",
            fontSize = 48
        },
        {
            role = 10024,
            say = "story_800307_116",
            state = "normal",
            fontSize = 36
        },
        {
            role = 10024,
            say = "story_800307_117"
        },
        {
            role = 10024,
            say = "story_800307_118"
        },
        {
            role = 10024,
            say = "story_800307_119"
        },
        {
            role = 10024,
            say = "story_800307_120",
            state = "angry",
            fontSize = 48
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    fadeOut = 0.3,
                    role = 10024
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