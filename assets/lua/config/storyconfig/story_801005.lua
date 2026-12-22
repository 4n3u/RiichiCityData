return {
    title = "story_801005_title",
    desc = "story_801005_desc",
    chapter_id = "801005",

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
        [30001] = {
            role_id = 30001,
            name = "role_name_10041_1",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = 0, y = 0},
            custom = "npc_10041_1",
            custom_head = true
        },
        [3000101] = {
            role_id = 30001,
            name = "role_name_10041_1",
            sex = 1,
            scale = {x = 1.8,y = 1.8},
            offset = {x = 0, y = -900},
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
            scale = {x = 1,y = 1},
            offset = {x = 30, y = -20},
            custom = "3rd_monster_1"
        },
        -- 女路人
        [30008] = {
            role_id = 30008,
            name = "story_role_name_801005",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 40, y = -100},
            custom = "3rd_npc_3"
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
                    scene = "bg_8010_4",
                    transition = "blur",
                    time = 2
                },
                {
                    fadeIn = 2,
                    role = 30007,
                    fadePos = "center"
                },
                {
                    bgm = "bgm_matsuri_sharp",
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
                    soundEffect = "se_glock_fire"
                },
                {
                    action = "shake",
                    role = 30007,
                    time = 0.5,
                    count = 20
                },
                {
                    delay = 0.7
                },
                {
                    fadeOut = 1,
                    role = 30007
                },
                {
                    delay = 1.5
                },
                {
                    fadeIn = 0.5,
                    role = 30001,
                    fadePos = "center",
                    state = "however"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30001,
            say = "story_801005_001A",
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
            role = 30001,
            say = "story_801005_001B",
            connect = true
        },
        {
            role = 30001,
            say = "story_801005_002",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801005_003",
            state = "smile"
        },
        {
            commends = {
                {
                    soundEffect = "se_drum"
                },
                {
                    role = 30001,
                    state = "however"
                },
                {
                    delay = 3.5
                }
            }
        },
        {
            role = 30001,
            say = "story_801005_004",
            state = "smile"
        },
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 30001,
                },
                {
                    scene = "",
                    time = 1.5,
                    transition = "blur"
                },
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1.5
                },
                {
                    delay = 1.5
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
                    delay = 2
                },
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
            say = "story_801005_005"
        },
        {
            menu = {
                {
                    text = "story_801005_006_1_1",
                    jump = "Story_006_1"
                },
                {
                    text = "story_801005_006_2_1",
                    jump = "Story_006_2"
                },
                {
                    text = "story_801005_006_3_1",
                    jump = "Story_006_3"
                }
            }
        }
    },
    Story_006_1 = {
        {
            role = 30001,
            say = "story_801005_006_1_2"
        },
        {
            jump = "Story_007"
        }
    },
    Story_006_2 = {
        {
            role = 30001,
            say = "story_801005_006_2_2",
            state = "however",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 30001,
            say = "story_801005_006_2_3",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801005_006_2_4"
        },
        {
            role = 30001,
            say = "story_801005_006_2_5",
            state = "happy",
            bubble = "kirakira",
            commends = {
                {
                    soundEffect = "se_bubble_kirakira"
                }
            }
        },
        {
            jump = "Story_007"
        }
    },
    Story_006_3 = {
        {
            role = 30001,
            say = "story_801005_006_3_2",
            state = "however",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 30001,
            say = "story_801005_006_3_3",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801005_006_3_4",
            state = "angry"
        },
        {
            commends = {
                {
                    move = "center_down",
                    time = 0.3,
                    role = 30001
                },
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 3000101,
                    fadePos = "center_down",
                    state = "angry"
                },
                {
                    move = "center",
                    role = 3000101,
                    time = 0.3
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801005_006_3_5"
        },
        {
            role = 3000101,
            say = "story_801005_006_3_6"
        },
        {
            commends = {
                {
                    move = "center_down",
                    time = 0.3,
                    role = 3000101
                },
                {
                    fadeOut = 0.3,
                    role = 3000101
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "center_down",
                    state = "smile"
                },
                {
                    move = "center",
                    role = 30001,
                    time = 0.3
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            jump = "Story_007"
        }
    },
    Story_007 = {
        {
            role = 30001,
            say = "story_801005_007",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801005_008"
        },
        {
            role = 30001,
            say = "story_801005_009"
        },
        {
            menu = {
                {
                    text = "story_801005_010",
                    jump = "Story_011"
                }
            }
        }
    },
    Story_011 = {
        {
            role = 30001,
            say = "story_801005_011",
            state = "angry"
        },
        {
            role = 30001,
            say = "story_801005_012"
        },
        {
            role = 30001,
            say = "story_801005_013"
        },
        {
            role = 30001,
            say = "story_801005_014"
        },
        {
            role = 30001,
            say = "story_801005_015",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801005_016",
                    jump = "Story_017"
                }
            }
        }
    },
    Story_017 = {
        {
            role = 30001,
            say = "story_801005_017"
        },
        {
            role = 30001,
            say = "story_801005_018"
        },
        {
            menu = {
                {
                    text = "story_801005_019",
                    jump = "Story_021"
                },
                {
                    text = "story_801005_020",
                    jump = "Story_021"
                },
            }
        }
    },
    Story_021 = {
        {
            role = 30001,
            say = "story_801005_021",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801005_022"
        },
        {
            role = 30001,
            say = "story_801005_023",
            state=  "angry"
        },
        {
            menu = {
                {
                    text = "story_801005_024",
                    jump = "Story_026"
                },
                {
                    text = "story_801005_025",
                    jump = "Story_026"
                },
            }
        }
    },
    Story_026 = {
        {
            role = 30001,
            say = "story_801005_026",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801005_027",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801005_028",
            state = "smile"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 30008,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30008,
            say = "story_801005_029"
        },
        {
            menu = {
                {
                    text = "story_801005_030_1_1",
                    jump = "Story_030_1"
                },
                {
                    text = "story_801005_030_2_1",
                    jump = "Story_030_2"
                },
            }
        }
    },
    Story_030_1 = {
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30001,
                    fadePos = "left_4",
                    state = "smile"
                },
                {
                    move = "left_1",
                    role = 30001,
                    time = 0.5
                },
                {
                    move = "right_1",
                    role = 30008,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30001,
            say = "story_801005_030_1_2"
        },
        {
            role = 30008,
            say = "story_801005_030_1_3"
        },
        {
            jump = "Story_031"
        }
    },
    Story_030_2 = {
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30001,
                    fadePos = "left_4",
                    state = "angry"
                },
                {
                    move = "left_1",
                    role = 30001,
                    time = 0.5
                },
                {
                    move = "right_1",
                    role = 30008,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30001,
            say = "story_801005_030_2_2"
        },
        {
            role = 30008,
            say = "story_801005_030_2_3"
        },
        {
            jump = "Story_031"
        }
    },
    Story_031 = {
        {
            role = 30008,
            say = "story_801005_031"
        },
        {
            role = 30008,
            say = "story_801005_032A"
        },
        {
            role = 30008,
            say = "story_801005_032B"
        },
        {
            role = 30001,
            say = "story_801005_033",
            state = "angry"
        },
        {
            menu = {
                {
                    text = "story_801005_034_1_1",
                    jump = "Story_035"
                },
                {
                    text = "story_801005_034_1_1",
                    jump = "Story_035"
                },
                {
                    text = "story_801005_034_3_1",
                    jump = "Story_034_3"
                },
            }
        }
    },
    Story_034_3 = {
        {
            role = 30008,
            say = "story_801005_034_3_2",
            fontSize = 24,
        },
        {
            role = 30008,
            say = "story_801005_034_3_3",
            fontSize = 36
        },
        {
            role = 30008,
            say = "story_801005_034_3_4",
            fontSize = 36
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30008,
                },
                {
                    fadeIn = 0.5,
                    role = 30007,
                    fadePos = "right_1"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30007,
            say = "story_801005_034_3_5",
            fontSize = 48,
            commends = {
                {
                    cameraShake = true,
                    count = 20,
                    time = 0.5
                }
            }
        },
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
                    role = 30001
                },
                {
                    fadeOut = 0.3,
                    role = 30007
                },
                {
                    scene = "",
                    transition = "black",
                    time = 0.5
                },
                {
                    delay = 1
                }
            }
        }
        -- 结束
    },
    Story_035 = {
        {
            role = 30008,
            say = "story_801005_035",
            fontSize = 24
        },
        {
            role = 30008,
            say = "story_801005_036"
        },
        {
            role = 30008,
            say = "story_801005_037",
            fontSize = 36
        },
        {
            role = 30001,
            say = "story_801005_038",
            state = "angry"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30008,
                },
                {
                    fadeIn = 0.5,
                    role = 30007,
                    fadePos = "right_1"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30007,
            say = "story_801005_039",
            fontSize = 48,
            commends = {
                {
                    cameraShake = true,
                    count = 20,
                    time = 0.5
                }
            }
        },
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
                    role = 30001
                },
                {
                    fadeOut = 0.3,
                    role = 30008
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
        -- 结束
    }

}