return {
    title = "story_801012_title",
    desc = "story_801012_desc",
    chapter_id = "801012",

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
            say = "story_801012_001",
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
            say = "story_801012_002",
            state = "smile"
        },
        {
            role = 1002901,
            say = "story_801012_003"
        },
        {
            role = 1002901,
            say = "story_801012_004"
        },
        {
            menu = {
                {
                    text = "story_801012_005",
                    jump = "Story_006"
                }
            }
        }
    },
    Story_006 = {
        {
            role = 1002901,
            say = "story_801012_006"
        },
        {
            menu = {
                {
                    text = "story_801012_007",
                    jump = "Story_009"
                },
                {
                    text = "story_801012_008",
                    jump = "Story_009"
                }
            }
        }
    },
    Story_009 = {
        {
            role = 1002901,
            say = "story_801012_009"
        },
        {
            menu = {
                {
                    text = "story_801012_010",
                    jump = "Story_012"
                },
                {
                    text = "story_801012_011",
                    jump = "Story_012"
                }
            }
        }
    },
    Story_012 = {
        {
            role = 1002901,
            say = "story_801012_012",
            state = "normal",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 1002901,
            say = "story_801012_013"
        },
        {
            role = 1002901,
            say = "story_801012_014"
        },
        {
            role = 1002901,
            say = "story_801012_015",
            state = "shy"
        },
        {
            menu = {
                {
                    text = "story_801012_016_1_1",
                    jump = "Story_016_1"
                },
                {
                    text = "story_801012_016_2_1",
                    jump = "Story_016_2"
                }
            }
        }
    },
    Story_016_1 = {
        {
            role = 1002901,
            say = "story_801012_016_1_2",
            state = "normal"
        },
        {
            jump = "Story_017"
        }
    },
    Story_016_2 = {
        {
            role = 1002901,
            say = "story_801012_016_2_2",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801012_016_2_3",
            state = "smile"
        },
        {
            jump = "Story_017"
        }
    },
    Story_017 = {
        {
            commends = {
                {
                    soundEffect = "se_glock_fire"
                },
                {
                    delay = 0.3
                },
                {
                    role = 1002901,
                    bubble = "shock",
                    state = "normal"
                },
                {
                    soundEffect = "se_bubble_shock"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 1002901,
            say = "story_801012_017",
            state = "normal",
        },
        {
            menu = {
                {
                    text = "story_801012_018",
                    jump = "Story_019"
                }
            }
        }
    },
    Story_019 = {
        {
            role = 0,
            say = "story_801012_019"
        },
        {
            role = 0,
            say = "story_801012_020"
        },
        {
            role = 1002901,
            say = "story_801012_021",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801012_022",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801012_023",
                    jump = "Story_025"
                },
                {
                    text = "story_801012_024",
                    jump = "Story_025"
                },
            }
        }
    },
    Story_025 = {
        {
            role = 1002901,
            say = "story_801012_025"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 1002901,
                    time = 0.7
                },
                {
                    delay = 0.4
                },
                {
                    fadeOut = 0.3,
                    role = 1002901
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1
                },
                {
                    scene = "",
                    time = 1.5,
                    transition = "blur"
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_8010_7",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 1003502,
                    fadePos = "left_2",
                    state = "however"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1003502,
            say = "story_801012_026"
        },
        {
            role = 1003502,
            say = "story_801012_027"
        },
        {
            role = 1003502,
            say = "story_801012_028",
            state = "angry",
            commends = {
                {
                    move = "left_1",
                    role = 1003502,
                    time = 0.3
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801012_029",
                    jump = "Story_030"
                }
            }
        }
    },
    Story_030 = {
        {
            role = 1003502,
            say = "story_801012_030",
            state = "however"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 1002901,
                    fadePos = "right_4",
                    state = "smile"
                },
                {
                    move = "right_1",
                    role = 1002901,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1002901,
            say = "story_801012_031",
        },
        {
            role = 1003502,
            say = "story_801012_032",
            state = "angry"
        },
        {
            role = 1002901,
            say = "story_801012_033"
        },
        {
            role = 1003502,
            say = "story_801012_034",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801012_035"
        },
        {
            role = 1002901,
            say = "story_801012_036",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801012_037",
            state = "smile"
        },
        {
            role = 0,
            say = "story_801012_038"
        },
        {
            role = 0,
            say = "story_801012_039"
        },
        {
            role = 1003502,
            say = "story_801012_040",
            state = "normal"
        },
        {
            menu = {
                {
                    text = "story_801012_041",
                    jump = "Story_042"
                }
            }
        }
    },
    Story_042 = {
        {
            role = 1003502,
            say = "story_801012_042",
            state = "shy"
        },
        {
            role = 1003502,
            say = "story_801012_043",
            state = "smile"
        },
        {
            role = 1003502,
            say = "story_801012_044",
            state = "angry"
        },
        {
            role = 1003502,
            say = "story_801012_045"
        },
        {
            menu = {
                {
                    text = "story_801012_046",
                    jump = "Story_048"
                },
                {
                    text = "story_801012_047",
                    jump = "Story_048"
                },
            }
        }
    },
    Story_048 = {
        {
            role = 1003502,
            say = "story_801012_048",
        },
        {
            menu = {
                {
                    text = "story_801012_049_1_1",
                    jump = "Story_049_1_2"
                },
                {
                    text = "story_801012_049_2_1",
                    jump = "Story_049_2_2"
                },
            }
        }
    },
    Story_049_1_2 = {
        {
            role = 1003502,
            say = "story_801012_049_1_2",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801012_049_1_3",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801012_049_1_4"
        },
        {
            role = 0,
            say = "story_801012_049_1_5"
        },
        {
            role = 0,
            say = "story_801012_049_1_6"
        },
        {
            role = 0,
            say = "story_801012_049_1_7"
        },
        {
            role = 0,
            say = "story_801012_049_1_8"
        },
        {
            role = 1002901,
            say = "story_801012_049_1_9",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801012_049_1_10",
            state = "normal"
        },
        {
            role = 0,
            say = "story_801012_049_1_11"
        },
        {
            role = 0,
            say = "story_801012_049_1_12"
        },
        {
            jump = "Story_050"
        }
    },
    Story_049_2_2 = {
        {
            role = 1003502,
            say = "story_801012_049_2_2"
        },
        {
            role = 1003502,
            say = "story_801012_049_2_3",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801012_049_2_4",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801012_049_2_5",
            state = "however"
        },
        {
            role = 1002901,
            say = "story_801012_049_2_6",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801012_049_2_7",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801012_049_2_8",
            state = "normal"
        },
        {
            jump = "Story_050"
        }
    },
    Story_050 = {
        {
            role = 1003502,
            say = "story_801012_050",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801012_051",
            state = "angry"
        },
        {
            role = 1003502,
            say = "story_801012_052"
        },
        {
            role = 1003502,
            say = "story_801012_053"
        },
        {
            menu = {
                {
                    text = "story_801012_054",
                    jump = "Story_055"
                }
            }
        }
    },
    Story_055 = {
        {
            role = 1003502,
            say = "story_801012_055"
        },
        {
            role = 1003502,
            say = "story_801012_056"
        },
        {
            role = 1003502,
            say = "story_801012_057"
        },
        {
            role = 1003502,
            say = "story_801012_058"
        },
        {
            menu = {
                {
                    text = "story_801012_059",
                    jump = "Story_060"
                }
            }
        }
    },
    Story_060 = {
        {
            role = 1003502,
            say = "story_801012_060",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801012_061"
        },
        {
            role = 1003502,
            say = "story_801012_062",
            state = "angry"
        },
        {
            menu = {
                {
                    text = "story_801012_063",
                    jump = "Story_065"
                },
                {
                    text = "story_801012_064",
                    jump = "Story_065"
                },
            }
        }
    },
    Story_065 = {
        {
            role = 1002901,
            say = "story_801012_065",
            state = "normal"
        },
        {
            menu = {
                {
                    text = "story_801012_066",
                    jump = "Story_067"
                }
            }
        }
    },
    Story_067 = {
        {
            role = 1003502,
            say = "story_801012_067",
            state=  "however"
        },
        {
            role = 1002901,
            say = "story_801012_068",
            state=  "normal"
        },
        {
            role = 1002901,
            say = "story_801012_069"
        },
        {
            role = 1002901,
            say = "story_801012_070"
        },
        {
            role = 1002901,
            say = "story_801012_071"
        },
        {
            role = 1002901,
            say = "story_801012_072"
        },
        {
            role = 1002901,
            say = "story_801012_073"
        },
        {
            role = 1003502,
            say = "story_801012_074",
            state=  "angry"
        },
        {
            role = 1003502,
            say = "story_801012_075",
            state=  "however"
        },
        {
            role = 1002901,
            say = "story_801012_076",
            state = "smile"
        },
        {
            role = 1003502,
            say = "story_801012_077",
            state = "angry"
        },
        {
            role = 1003502,
            say = "story_801012_078"
        },
        {
            role = 1002901,
            say = "story_801012_079",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801012_080",
                    jump = "Story_082"
                },
                {
                    text = "story_801012_081",
                    jump = "Story_082"
                },
            }
        }
    },
    Story_082 = {
        {
            role = 1003502,
            say = "story_801012_082",
            state=  "smile"
        },
        {
            role = 1003502,
            say = "story_801012_083",
            state = "angry"
        },
        {
            role = 1003502,
            say = "story_801012_084"
        },
        {
            role = 1003502,
            say = "story_801012_085"
        },
        {
            role = 1003502,
            say = "story_801012_086"
        },
        {
            menu = {
                {
                    text = "story_801012_087",
                    jump = "Story_088"
                },
            }
        }
    },
    Story_088 = {
        {
            role = 1003502,
            say = "story_801012_088",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801012_089"
        },
        {
            menu = {
                {
                    text = "story_801012_090",
                    jump = "Story_091"
                },
            }
        }
    },
    Story_091 = {
        {
            role = 0,
            say = "story_801012_091"
        },
        {
            role = 0,
            say = "story_801012_092"
        },
        {
            role = 1002901,
            say = "story_801012_093",
            state = "smile"
        },
        {
            role = 1003502,
            say = "story_801012_094",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801012_095"
        },
        {
            role = 1003502,
            say = "story_801012_096",
            staate = "shy"
        },
        {
            menu = {
                {
                    text = "story_801012_097",
                    jump = "Story_098"
                },
            }
        }
    },
    Story_098 = {
        {
            role = 1002901,
            say = "story_801012_098",
            state=  "smile"
        },
        {
            role = 1002901,
            say = "story_801012_099"
        },
        {
            menu = {
                {
                    text = "story_801012_100",
                    jump = "Story_102"
                },
                {
                    text = "story_801012_101",
                    jump = "Story_102"
                },
            }
        }
    },
    Story_102 = {
        {
            role = 1002901,
            say = "story_801012_102",
            commends = {
                {
                    uiDisplay = false
                }
            }
        },
        {
            role = 1003502,
            say = "story_801012_103",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801012_104",
            state = "angry"
        },
        {
            menu = {
                {
                    text = "story_801012_105_1_1",
                    jump = "Story_105_1_2",
                    lockPlotId = 19
                },
                {
                    text = "story_801012_105_2_1",
                    jump = "Story_105_2_2",
                    lockPlotId = 32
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
                    bgm = "amb_forset_terrorSE",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 1002901,
                    state = "shy",
                    fadePos = "right_1"
                },
                {
                    fadeIn = 0.5,
                    role = 1003502,
                    state = "normal",
                    fadePos = "left_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1002901,
            say = "story_801012_102",
            commends = {
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 1003502,
            say = "story_801012_103",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801012_104",
            state = "angry"
        },
        {
            menu = {
                {
                    text = "story_801012_105_1_1",
                    jump = "Story_105_1_2",
                    lockPlotId = 19
                },
                {
                    text = "story_801012_105_2_1",
                    jump = "Story_105_2_2",
                    lockPlotId = 32
                },
            }
        }
    },
    -- 分支
    Story_105_1_2 = {
        {
            role = 1003502,
            say = "story_801012_105_1_2",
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
            say = "story_801012_105_1_3",
            state = "smile"
        },
        {
            role = 1002901,
            say = "story_801012_105_1_4",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801012_105_1_5",
            state=  "smile"
        },
        -- 结束，进入对战，分支进入801013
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
                    role = 1003502
                },
                {
                    fadeOut = 0.3,
                    role = 1002901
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
    Story_105_2_2 = {
        {
            role = 1002901,
            say = "story_801012_105_2_2",
            state = "angry",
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
            say = "story_801012_105_2_3",
            state=  "angry"
        },
        {
            role = 1003502,
            say = "story_801012_105_2_4"
        },
        -- 结束，进入对战，分支进入801022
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
                    role = 1003502
                },
                {
                    fadeOut = 0.3,
                    role = 1002901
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