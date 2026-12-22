return {
    title = "story_800823_title",
    desc = "story_800823_desc",
    chapter_id = "800823",
    chapter_unlock = "story_800823_unlock",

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
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 0.85, y = 0.85},
            offset = {x = -110, y = -50}
        },
        -- 榎宫澪
        [10016] = {
            role_id = 10016,
            name = "role_name_10016",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -150, y = -95}
        },
        -- 阿万音铃羽
        [10039] = {
            role_id = 10039,
            name = "role_name_10039",
            sex = 1,
            scale = {x = 0.90,y = 0.90},
            offset = {x = -190, y = -45}
        },
        -- 冈部伦太郎
        [20007] = {
            role_id = 20007,
            sex = 2,
            scale = {x = 0.83,y = 0.83},
            offset = {x = -180, y = 0}
        },
        -- 冈部伦太郎
        [2000701] = {
            role_id = 20007,
            sex = 2,
            custom = "npc_2000701",
            scale = {x = 0.78,y = 0.78},
            offset = {x = -60, y = -35}
        },
        -- 铃羽
        [41004] = {
            role_id = 41004,
            sex = 1,
            name = "story_role_name_0",
            scale = {x = 1.04, y = 1.05},
            offset = {x = 0, y = -300},
            custom = "npc_41004"
        },
    },
    StoryStart = {
        {
            commends = {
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
                -- mark：酒吧
                {
                    scene = "bg_bar",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "left_2",
                    state = "angry"
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "right_2",
                    state = "YANSU"
                },
                {
                    fadeIn = 0.5,
                    role = 10016,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20007,
            say = "story_800823_001",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                },
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "bgm_doubt",
                    time = 2
                }
            }
        },
        {
            role = 10016,
            say = "story_800823_002"
        },
        {
            role = 20007,
            say = "story_800823_003"
        },
        {
            role = 10001,
            say = "story_800823_004"
        },
        {
            role = 10001,
            say = "story_800823_005"
        },
        {
            role = 20007,
            say = "story_800823_006"
        },
        {
            role = 10001,
            say = "story_800823_007",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800823_008"
        },
        {
            role = 10016,
            say = "story_800823_009"
        },
        {
            role = 10016,
            say = "story_800823_010"
        },
        {
            role = 20007,
            say = "story_800823_011"
        },
        {
            role = 10016,
            say = "story_800823_012"
        },
        {
            role = 10016,
            say = "story_800823_013"
        },
        {
            role = 10001,
            say = "story_800823_014",
            state = "YANSU"
        },
        {
            role = 20007,
            say = "story_800823_015"
        },
        {
            role = 20007,
            say = "story_800823_016",
            commends = {
                {
                    action = "shake",
                    role = 20007,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 20007,
            say = "story_800823_017"
        },
        {
            role = 20007,
            say = "story_800823_018",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 20007,
            say = "story_800823_019",
            state = "however"
        },
        {
            role = 10001,
            say = "story_800823_020",
            state = "YANSU",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10016,
            say = "story_800823_021"
        },
        {
            role = 10016,
            say = "story_800823_022"
        },
        {
            role = 20007,
            say = "story_800823_023",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800823_024"
        },
        {
            role = 10001,
            say = "story_800823_025"
        },
        {
            role = 10001,
            say = "story_800823_026"
        },
        {
            role = 10001,
            say = "story_800823_027"
        },
        {
            role = 10001,
            say = "story_800823_028"
        },
        {
            role = 20007,
            say = "story_800823_029"
        },
        {
            role = 10001,
            say = "story_800823_030"
        },
        {
            role = 10001,
            say = "story_800823_031"
        },
        {
            role = 10001,
            say = "story_800823_032"
        },
        {
            role = 10001,
            say = "story_800823_033",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800823_034"
        },
        {
            role = 20007,
            say = "story_800823_035",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 20007,
            say = "story_800823_036"
        },
        {
            role = 10001,
            say = "story_800823_037",
        },
        {
            role = 10001,
            say = "story_800823_038",
        },
        {
            role = 10001,
            say = "story_800823_039",
            state = "YANSU"
        },
        {
            role = 10001,
            say = "story_800823_040",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800823_041"
        },
        {
            role = 10001,
            say = "story_800823_042"
        },
        {
            role = 10001,
            say = "story_800823_043",
            state = "YANSU"
        },
        {
            role = 10001,
            say = "story_800823_044",
        },
        {
            role = 10001,
            say = "story_800823_045"
        },
        {
            role = 10001,
            say = "story_800823_046"
        },
        {
            role = 10001,
            say = "story_800823_047",
            commends = {
                {
                    action = "shake",
                    role = 10001,
                    time = 0.3,
                    count = 10
                },
                {
                    role = 20007,
                    state = "however"
                }
            }
        },
        {
            role = 0,
            say = "story_800823_048"
        },
        {
            role = 10001,
            say = "story_800823_049"
        },
        {
            role = 10001,
            say = "story_800823_050"
        },
        {
            role = 10001,
            say = "story_800823_051"
        },
        {
            role = 10001,
            say = "story_800823_052"
        },
        {
            role = 20007,
            say = "story_800823_053",
        },
        {
            role = 20007,
            say = "story_800823_054"
        },
        {
            role = 20007,
            say = "story_800823_055"
        },
        {
            role = 0,
            say = "story_800823_056"
        },
        {
            role = 20007,
            say = "story_800823_057"
        },
        {
            role = 20007,
            say = "story_800823_058",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800823_059"
        },
        {
            role = 20007,
            say = "story_800823_060"
        },
        {
            role = 20007,
            say = "story_800823_061"
        },
        {
            role = 10001,
            say = "story_800823_062"
        },
        {
            role = 10016,
            say = "story_800823_063"
        },
        {
            role = 20007,
            say = "story_800823_064",
            commends = {
                {
                    role = 20007,
                    state = "normal",
                    bubble = "surprise"
                },
                {
                    role = 10001,
                    state = "angry",
                    bubble = "surprise"
                },
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10001,
            say = "story_800823_065"
        },
        {
            role = 10016,
            say = "story_800823_066"
        },
        {
            role = 10016,
            say = "story_800823_067"
        },
        {
            role = 20007,
            say = "story_800823_068"
        },
        {
            role = 20007,
            say = "story_800823_069"
        },
        {
            role = 20007,
            say = "story_800823_070",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800823_071",
            state = "normal",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 10016,
            say = "story_800823_072"
        },
        {
            role = 20007,
            say = "story_800823_073"
        },
        {
            role = 10001,
            say = "story_800823_074",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800823_075"
        },
        {
            role = 20007,
            say = "story_800823_076",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800823_077"
        },
        {
            role = 10016,
            say = "story_800823_078",
        },
        {
            role = 20007,
            say = "story_800823_079"
        },
        {
            role = 20007,
            say = "story_800823_080"
        },
        {
            role = 10001,
            say = "story_800823_081"
        },
        {
            role = 20007,
            say = "story_800823_082"
        },
        {
            role = 20007,
            say = "story_800823_083",
            state = "however"
        },
        {
            role = 10001,
            say = "story_800823_084",
            state = "angry",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10001,
            say = "story_800823_085",
            state = "YANSU"
        },
        {
            role = 20007,
            say = "story_800823_086",
            state = "normal"
        },
        {
            role = 10001,
            say = "story_800823_087",
            state = "angry"
        },
        {
            role = 10016,
            say = "story_800823_088"
        },
        {
            role = 10016,
            say = "story_800823_089"
        },
        {
            role = 10016,
            say = "story_800823_090"
        },
        {
            role = 10001,
            say = "story_800823_091",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 0,
            say = "story_800823_092"
        },
        {
            role = 10016,
            say = "story_800823_093"
        },
        {
            role = 10016,
            say = "story_800823_094"
        },
        {
            role = 10016,
            say = "story_800823_095"
        },
        {
            role = 10001,
            say = "story_800823_096",
            state = "YANSU"
        },
        {
            role = 10001,
            say = "story_800823_097"
        },
        {
            role = 10016,
            say = "story_800823_098"
        },
        {
            role = 20007,
            say = "story_800823_099",
            state = "angry",
            commends = {
                {
                    action = "shake",
                    role = 20007,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 20007,
            say = "story_800823_100"
        },
        {
            role = 20007,
            say = "story_800823_101"
        },
        {
            role = 20007,
            say = "story_800823_102",
            state = "smile"
        },
        {
            role = 20007,
            say = "story_800823_103",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800823_104"
        },
        {
            role = 20007,
            say = "story_800823_105"
        },
        {
            role = 20007,
            say = "story_800823_106"
        },
        {
            role = 20007,
            say = "story_800823_107"
        },
        {
            role = 20007,
            say = "story_800823_108"
        },
        {
            role = 20007,
            say = "story_800823_109"
        },
        {
            role = 20007,
            say = "story_800823_110",
            state = "smile"
        },
        {
            role = 20007,
            say = "story_800823_111",
            state = "shy"
        },
        {
            role = 20007,
            say = "story_800823_112"
        },
        {
            role = 10001,
            say = "story_800823_113",
            state = "YANSU"
        },
        {
            role = 10001,
            say = "story_800823_114"
        },
        {
            role = 10016,
            say = "story_800823_115"
        },
        {
            role = 10016,
            say = "story_800823_116"
        },
        {
            role = 10016,
            say = "story_800823_117"
        },
        {
            role = 10001,
            say = "story_800823_118",
            state = "angry",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 10016,
            say = "story_800823_119"
        },
        {
            role = 10016,
            say = "story_800823_120"
        },
        {
            role = 10016,
            say = "story_800823_121"
        },
        {
            role = 10016,
            say = "story_800823_122"
        },
        {
            role = 10016,
            say = "story_800823_123"
        },
        {
            role = 10016,
            say = "story_800823_124"
        },
        -- 回忆
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    fadeOut = 0.3,
                    role = 20007
                },
                {
                    fadeOut = 0.3,
                    role = 10016
                },
                {
                    scene = "dr_prologue_bg02",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 0.5
                },
                {
                    filter = "white",
                    layer = "forward",
                    time = 0.5,
                    color = { 240, 135, 25, 0.2 }
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 41004,
            say = "story_800823_125",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_bedroom_2",
                    transition = "black",
                    time = 1.5
                },
                {
                    delay = 1.5
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "center",
                    state = "angry"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 41004,
            say = "story_800818_107",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 20007,
            say = "story_800818_108"
        },
        {
            role = 41004,
            say = "story_800818_109"
        },
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_staircase",
                    transition = "black",
                    time = 1.5
                },
                {
                    delay = 1.5
                },
                {
                    fadeIn = 0.5,
                    role = 41004,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 41004,
            say = "story_800823_126",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 20007,
            say = "story_800823_127"
        },
        {
            role = 10016,
            say = "story_800823_128"
        },
        {
            role = 10016,
            say = "story_800823_129",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 41004,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10039,
                    fadePos = "center",
                    state = "angry"
                },
            }
        },
        {
            role = 10016,
            say = "story_800823_130"
        },
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_bar",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 0.5
                },
                {
                    filter = "",
                    time = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 10016,
                    fadePos = "center",
                },
                {
                    fadeIn = 0.3,
                    role = 20007,
                    fadePos = "left_2",
                    state = "angry"
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "right_2",
                    state = "angry"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10016,
            say = "story_800823_131",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 10016,
            say = "story_800823_132"
        },
        {
            role = 20007,
            say = "story_800823_133",
            state = "normal"
        },
        {
            role = 20007,
            say = "story_800823_134",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800823_135"
        },
        {
            role = 20007,
            say = "story_800823_136",
            state = "shy"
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
                    role = 10001
                },
                {
                    fadeOut = 0.3,
                    role = 10016
                },
                {
                    fadeOut = 0.3,
                    role = 20007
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
    },
}