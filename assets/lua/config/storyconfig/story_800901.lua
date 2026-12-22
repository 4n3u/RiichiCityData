return {
    title = "story_800901_title",
    desc = "story_800901_desc",
    chapter_id = "800901",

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
        -- 原道雪
        [10014] = {
            role_id = 10014,
            name = "role_name_10014",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -60, y = -35}
        },
        -- 音无郁子
        [10015] = {
            role_id = 10015,
            name = "role_name_10015",
            custom = "npc_50009_1",
            sex = 1,
            scale = {x = 0.85,y = 0.85},
            offset = {x = -80, y = -100}
        },
        -- 放大的音无郁子
        [1001501] = {
            role_id = 10015,
            name = "role_name_10015",
            custom = "npc_50009_1",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -80, y = -150}
        },
        -- 天宫健一
        [20002] = {
            role_id = 20002,
            name = "role_name_20002",
            sex = 2,
            scale = {x = 1.12,y = 1.12},
            offset = {x = 0, y = -30}
        },
        -- DORADORA
        [30000] = {
            role_id = 30000,
            name = "story_role_name_6",
            sex = 2,
            custom = "npc_30000"
        }
    },

    StoryStart = {
        {
            commends = {
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    bgm = "bgm_music_room",
                    time = 2
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_game",
                    transition = "blur",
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
                    role = 10015,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10015,
            say = "story_800901_001",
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
                    move = "left_1",
                    time = 0.5,
                    role = 10015,
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10015,
            say = "story_800901_002"
        },
        {
            commends = {
                {
                    move = "right_1",
                    time = 0.7,
                    role = 10015,
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10015,
            say = "story_800901_003"
        },
        {
            commends = {
                {
                    move = "center",
                    time = 0.5,
                    role = 10015,
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10015,
            say = "story_800901_004"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 20002,
                    fadePos = "right_4"
                },
                {
                    move = "right_1",
                    role = 20002,
                    time = 0.7
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 20002,
            say = "story_800901_005",
            commends = {
                {
                    move = "left_2",
                    role = 10015,
                    time = 0.5,
                    effect = "jump"
                }
            }
        },
        {
            role = 10015,
            say = "story_800901_006",
            fontSize = 48,
            print = "none",
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 5
                }
            }
        },
        {
            commends = {
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20002,
            say = "story_800901_007",
            bubble = "doubt",
            fontSize = 36,
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 10015,
            say = "story_800901_008",
            commends = {
                {
                    move = "left_1",
                    role = 10015,
                    time = 0.5
                }
            }
        },
        {
            role = 20002,
            say = "story_800901_009",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 20002,
            say = "story_800901_010"
        },
        {
            role = 10015,
            say = "story_800901_011",
            bubble = "however",
            fontSize = 24,
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 20002,
            say = "story_800901_012",
            fontSize = 36
        },
        {
            role = 10015,
            say = "story_800901_013",
            fontSize = 48,
            commends = {
                {
                    action = "shake",
                    role = 10015,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 20002,
            say = "story_800901_014",
            bubble = "shock",
            fontSize = 36,
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 20002,
            say = "story_800901_015"
        },
        {
            role = 10015,
            say = "story_800901_016",
            commends = {
                {
                    move = "left_2",
                    role = 10015,
                    time = 0.5
                }
            }
        },
        {
            role = 10015,
            say = "story_800901_017",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800901_018_1_001",
                    jump = "Story_018_1"
                },
                {
                    text = "story_800901_018_2_001",
                    jump = "Story_018_2"
                }
            }
        }
    },
    Story_018_1 = {
        {
            role = 10015,
            say = "story_800901_018_1_002",
            bubble = "kirakira",
            commends = {
                {
                    soundEffect = "se_bubble_kirakira"
                }
            }
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 10015,
                    time = 0.3
                },
                {
                    delay = 0.5
                },
                {
                    fadeOut = 0,
                    role = 10015,
                },
                {
                    fadeIn = 0,
                    role = 1001501,
                    fadePos = "left_4",
                },
                -- 放大的郁子
                {
                    move = "left_2",
                    role = 1001501,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_800901_018_1_003"
        },
        {
            role = 1001501,
            say = "story_800901_018_1_004"
        },
        {
            role = 1001501,
            say = "story_800901_018_1_005",
            fontSize = 24,
            print = "all"
        },
        {
            menu = {
                {
                    text = "story_800901_018_1_006",
                    jump = "Story_018_1_007"
                }
            }
        }
    },
    Story_018_1_007 = {
        {
            role = 20002,
            say = "story_800901_018_1_007",
            fontSize = 36,
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 20002,
            say = "story_800901_018_1_008"
        },
        {
            menu = {
                {
                    text = "story_800901_018_1_009",
                    jump = "Story_018_1_010"
                }
            }
        }
    },
    Story_018_1_010 = {
        {
            role = 20002,
            say = "story_800901_018_1_010"
        },
        {
            role = 20002,
            say = "story_800901_018_1_011",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        {
            commends = {
                {
                    move = "right_4",
                    time = 0.5,
                    role = 20002,
                },
                {
                    delay = 0.5
                },
                {
                    fadeOut = 0,
                    role = 20002
                },
                {
                    move = "center",
                    role = 1001501,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800901_018_1_012",
                    jump = "Story_018_1_013"
                }
            }
        }
    },
    Story_018_1_013 = {
        {
            role = 1001501,
            say = "story_800901_018_1_013"
        },
        {
            role = 1001501,
            say = "story_800901_018_1_014",
            fontSize = 24,
            bubble = "shy",
            commends = {
                {
                    soundEffect = "se_bubble_shy"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800901_018_1_015",
                    jump = "Story_018_1_016"
                }
            }
        }
    },
    Story_018_1_016 = {
        {
            role = 1001501,
            say = "story_800901_018_1_016",
            fontSize = 48,
            commends = {
                {
                    action = "shake",
                    role = 1001501,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 1001501,
            say = "story_800901_018_1_017",
            fontSize = 24,
            bubble = "shy",
            commends = {
                {
                    soundEffect = "se_bubble_shy"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800901_018_1_018",
                    jump = "Story_018_1_019"
                }
            }
        }
    },
    Story_018_1_019 = {
        {
            role = 1001501,
            say = "story_800901_018_1_019",
            fontSize = 36
        },
        {
            role = 1001501,
            say = "story_800901_018_1_020",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800901_018_1_021",
                    jump = "Story_019"
                }
            }
        }
    },
    Story_018_2 = {
        {
            role = 20002,
            say = "story_800901_018_2_002"
        },
        {
            role = 20002,
            say = "story_800901_018_2_003",
            bubble = "say",
            commends = {
                {
                    soundEffect = "se_bubble_say"
                }
            }
        },
        {
            role = 10015,
            say = "story_800901_018_2_004"
        },
        {
            role = 20002,
            say = "story_800901_018_2_005"
        },
        {
            role = 20002,
            say = "story_800901_018_2_006",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        {
            commends = {
                {
                    move = "right_4",
                    time = 0.5,
                    role = 20002,
                },
                {
                    delay = 0.5
                },
                {
                    fadeOut = 0,
                    role = 20002
                },
                {
                    move = "center",
                    role = 10015,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800901_018_2_007"
        },
        {
            menu = {
                {
                    text = "story_800901_018_2_008",
                    jump = "Story_018_2_009"
                }
            }
        }
    },
    Story_018_2_009 = {
        {
            role = 10015,
            say = "story_800901_018_2_009"
        },
        {
            role = 10015,
            say = "story_800901_018_2_010",
            bubble = "shy",
            fontSize = 24,
            commends = {
                {
                    soundEffect = "se_bubble_shy"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800901_018_2_011",
                    jump = "Story_018_2_012"
                }
            }
        }
    },
    Story_018_2_012 = {
        {
            role = 10015,
            say = "story_800901_018_2_012",
            fontSize = 48,
            commends = {
                {
                    action = "shake",
                    role = 10015,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 10015,
            say = "story_800901_018_2_013",
            fontSize = 24,
            bubble = "shy",
            commends = {
                {
                    soundEffect = "se_bubble_shy"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800901_018_2_014",
                    jump = "Story_018_2_015"
                }
            }
        }
    },
    Story_018_2_015 = {
        {
            role = 10015,
            say = "story_800901_018_2_015",
            fontSize = 36
        },
        {
            role = 10015,
            say = "story_800901_018_2_016",
            commends = {
                {
                    action = "shake",
                    role = 10015,
                    time = 0.3,
                    count = 10
                },
                {
                    fadeOut = 1,
                    role = 10015,
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800901_018_2_017",
                    jump = "Story_019"
                }
            }
        }
    },
    Story_019 = {
        {
            commends = {
                {
                    delay = 0.3
                },
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 1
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
                    scene = "bg_game",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2.5
                },
                {
                    fadeIn = 0.5,
                    role = 30000,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30000,
            say = "story_800901_019",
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
            role = 30000,
            say = "story_800901_020"
        },
        {
            role = 30000,
            say = "story_800901_021",
            fontSize = 48,
            commends = {
                {
                    action = "shake",
                    role = 30000,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30000
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10015,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10015,
            say = "story_800901_022",
            fontSize = 36
        },
        {
            role = 10015,
            say = "story_800901_023"
        },
        {
            role = 10015,
            say = "story_800901_024",
            commends = {
                {
                    action = "jump",
                    role = 10015,
                    time = 0.7,
                    count = 1
                }
            }
        },
        -- 黑屏
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10015,
                },
                {
                    scene = "black",
                    transition = "blur",
                    time = 1
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 30000,
            say = "story_800901_025",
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
            role = 30000,
            say = "story_800901_026"
        },
        -- CG插入+运镜
        {
            commends = {
                {
                    filter = "white",
                    color = {255,255,255,1},
                    layer = "forward",
                    time = 1.5
                },
                {
                    delay = 1.5
                },
                {
                    scene = "cg_800901_1",
                    time = 0
                },
                {
                    filter = "",
                    time = 0.7
                },
                {
                    bgm = "bgm_game_center",
                    time = 2
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 30000,
            say = "story_800901_027",
            fontSize = 48
        },
        {
            role = 30000,
            say = "story_800901_028",
        },
        {
            role = 30000,
            say = "story_800901_029",
            fontSize = 36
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
                    filter = "white",
                    color = {255,255,255,1},
                    layer = "forward",
                    time = 1.5
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_game",
                    time = 0
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    bgm = "bgm_music_room",
                    time = 2
                },
                {
                    delay = 1.5
                },
                {
                    fadeIn = 0.5,
                    role = 10015,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10015,
            say = "story_800901_030",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                },
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        {
            role = 10015,
            say = "story_800901_031"
        },
        {
            role = 10015,
            say = "story_800901_032"
        },
        {
            menu = {
                {
                    text = "story_800901_033",
                    jump = "Story_034"
                }
            }
        }
    },
    Story_034 = {
        {
            role = 10015,
            say = "story_800901_034",
            bubble = "say",
            commends = {
                {
                    soundEffect = "se_bubble_say"
                }
            }
        },
        {
            role = 10015,
            say = "story_800901_035"
        },
        {
            role = 10015,
            say = "story_800901_036"
        },
        -- CG
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    filter = "bg_black",
                    color = {0,0,0,1},
                    layer = "forward",
                    time = 1.5
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    delay = 2
                },
                {
                    scene = "cg_800901_2",
                    time = 0
                },
                {
                    bgm = "bgm_lizhi_enc0de",
                    time = 2
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1.5
                },
            }
        },
        {
            role = 30000,
            say = "story_800901_037",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        -- CG
        {
            commends = {
                {
                    scene = "cg_800901_3",
                    transition = "blur",
                    time = 0.5
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 30000,
            say = "story_800901_038"
        },
        {
            role = 30000,
            say = "story_800901_039",
        },
        {
            commends = {
                {
                    scene = "cg_800901_2",
                    transition = "blur",
                    time = 0.5
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 30000,
            say = "story_800901_040",
        },
        {
            commends = {
                {
                    filter = "white",
                    color = {255,255,255,1},
                    time = 1.5,
                    layer = "forward"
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
                    delay = 2
                },
                {
                    scene = "bg_game"
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    bgm = "bgm_music_room",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 10015,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10015,
            say = "story_800901_041",
            fontSize = 48,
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
            role = 10015,
            say = "story_800901_042",

        },
        {
            menu = {
                {
                    text = "story_800901_043",
                    jump = "Story_044"
                }
            }
        }
    },
    Story_044 = {
        {
            role = 10015,
            say = "story_800901_044",
            fontSize = 24,
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 30000,
            say = "story_800901_061",
            fontSize = 36
        },
        {
            role = 30000,
            say = "story_800901_062"
        },
        {
            role = 30000,
            say = "story_800901_063"
        },
        {
            role = 30000,
            say = "story_800901_064"
        },
        {
            role = 10015,
            say = "story_800901_065",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800901_066",
                    jump = "Story_067"
                }
            }
        }
    },
    Story_067 = {
        {
            role = 10015,
            say = "story_800901_067"
        },
        {
            role = 10015,
            say = "story_800901_068"
        },
        {
            role = 10015,
            say = "story_800901_069",
            fontSize = 24,
            bubble = "shy",
            commends = {
                {
                    soundEffect = "se_bubble_shy"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800901_070",
                    jump = "Story_071"
                }
            }
        }
    },
    Story_071 = {
        {
            role = 10015,
            say = "story_800901_071",
            fontSize = 48,
            commends = {
                {
                    action = "jump",
                    role = 10015,
                    time = 0.7,
                    count = 1
                }
            }
        },
        {
            role = 10015,
            say = "story_800901_072",
            fontSize = 36
        },
        {
            role = 10015,
            say = "story_800901_073",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800901_074",
                    jump = "Story_075"
                }
            }
        }
    },
    Story_075 = {
        {
            role = 10015,
            say = "story_800901_075"
        },
        {
            role = 10015,
            say = "story_800901_076"
        },
        {
            role = 10015,
            say = "story_800901_077"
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
                    fadeOut = 0.3,
                    role = 10015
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