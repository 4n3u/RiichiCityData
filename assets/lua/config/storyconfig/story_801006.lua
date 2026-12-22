return {
    title = "story_801006_title",
    desc = "story_801006_desc",
    chapter_id = "801006",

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
        [30009] = {
            role_id = 30009,
            name = "story_role_name_801006",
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
                }
            }
        },
        {
            commends = {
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
            say = "story_801006_001",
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
            say = "story_801006_002",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801006_003"
        },
        {
            role = 30001,
            say = "story_801006_004"
        },
        {
            role = 30001,
            say = "story_801006_005",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_801006_006",
                    jump = "Story_008"
                },
                {
                    text = "story_801006_007",
                    jump = "Story_008"
                }
            }
        }
    },
    Story_008 = {
        {
            role = 30001,
            say = "story_801006_008"
        },
        {
            role = 30001,
            say = "story_801006_009",
            state = "angry"
        },
        {
            role = 30001,
            say = "story_801006_010"
        },
        {
            role = 30001,
            say = "story_801006_011"
        },
        {
            menu = {
                {
                    text = "story_801006_012",
                    jump = "Story_013"
                }
            }
        }
    },
    Story_013 = {
        {
            role = 30001,
            say = "story_801006_013",
            state = "smile"
        },
        {
            jump = "Story_014"
        }
    },
    Story_014 = {
        {
            role = 30001,
            say = "story_801006_014",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_801006_015_1_1",
                    jump = "Story_015_1",
                    count = 1
                },
                {
                    text = "story_801006_015_2_1",
                    jump = "Story_015_2",
                    count = 1
                },
                {
                    text = "story_801006_015_3_1",
                    jump = "Story_015_3",
                    count = 1
                },
                {
                    text = "story_801006_015_4_1",
                    jump = "Story_015_4",
                    count = 1
                },
                {
                    text = "story_801006_015_5_1",
                    jump = "Story_016",
                    lock = 2
                },
            }
        }
    },
    Story_015_1 = {
        {
            role = 0,
            say = "story_801006_015_1_2"
        },
        {
            role = 30001,
            say = "story_801006_015_1_3",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801006_015_1_4"
        },
        {
            role = 30001,
            say = "story_801006_015_1_5"
        },
        {
            role = 30001,
            say = "story_801006_015_1_6"
        },
        {
            role = 30001,
            say = "story_801006_015_1_7",
            state = "smile"
        },
        {
            role = 0,
            say = "story_801006_015_1_8"
        },
        {
            jump = "Story_014"
        }
    },
    Story_015_2 = {
        {
            role = 0,
            say = "story_801006_015_2_2"
        },
        {
            role = 0,
            say = "story_801006_015_2_3"
        },
        {
            role = 30001,
            say = "story_801006_015_2_4",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801006_015_2_5"
        },
        {
            role = 30001,
            say = "story_801006_015_2_6"
        },
        {
            role = 30001,
            say = "story_801006_015_2_7"
        },
        {
            role = 30001,
            say = "story_801006_015_2_8"
        },
        {
            role = 30001,
            say = "story_801006_015_2_9",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801006_015_2_10",
            state = "smile"
        },
        {
            jump = "Story_014"
        }
    },
    Story_015_3 = {
        {
            role = 0,
            say = "story_801006_015_3_2"
        },
        {
            role = 0,
            say = "story_801006_015_3_3"
        },
        {
            role = 30001,
            say = "story_801006_015_3_4",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801006_015_3_5",
            state = "however"
        },
        {
            role = 0,
            say = "story_801006_015_3_6"
        },
        {
            role = 0,
            say = "story_801006_015_3_7"
        },
        {
            role = 0,
            say = "story_801006_015_3_8"
        },
        {
            role = 30001,
            say = "story_801006_015_3_9",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801006_015_3_10_1_1",
                    jump = "Story_015_3_10_1"
                },
                {
                    text = "story_801006_015_3_10_2_1",
                    jump = "Story_015_3_10_2"
                },
            }
        }
    },
    Story_015_3_10_1 = {
        {
            role = 30001,
            say = "story_801006_015_3_10_1_2"
        },
        {
            commends = {
                {
                    soundEffect = "se_glock_fire"
                },
                {
                    filter = "white",
                    color = {255,255,255,0.7},
                    time = 0.3,
                    layer = "forward"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.5
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801006_015_3_10_1_3"
        },
        {
            role = 0,
            say = "story_801006_015_3_10_1_4"
        },
        {
            role = 30001,
            say = "story_801006_015_3_10_1_5",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801006_015_3_11",
                    jump = "Story_015_3_12"
                }
            }
        }
    },
    Story_015_3_10_2 = {
        {
            commends = {
                {
                    soundEffect = "se_glock_fire"
                },
                {
                    filter = "white",
                    color = {255,255,255,0.7},
                    time = 0.3,
                    layer = "forward"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.5
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801006_015_3_10_2_2"
        },
        {
            role = 0,
            say = "story_801006_015_3_10_2_3"
        },
        {
            role = 30001,
            say = "story_801006_015_3_10_2_4",
            state = "however",
            buble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801006_015_3_11",
                    jump = "Story_015_3_12"
                }
            }
        }
    },
    Story_015_3_12 = {
        {
            role = 30001,
            say = "story_801006_015_3_12",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801006_015_3_13",
                    jump = "Story_015_3_14"
                }
            }
        }
    },
    Story_015_3_14 = {
        {
            role = 30001,
            say = "story_801006_015_3_14",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801006_015_3_15",
        },
        {
            role = 30001,
            say = "story_801006_015_3_16"
        },
        {
            menu = {
                {
                    text = "story_801006_015_3_17",
                    jump = "Story_015_3_18"
                }
            }
        }
    },
    Story_015_3_18 = {
        {
            role = 30001,
            say = "story_801006_015_3_18",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801006_015_3_19"
        },
        {
            role = 0,
            say = "story_801006_015_3_20"
        },
        {
            jump = "Story_014"
        }
    },
    Story_015_4 = {
        {
            role = 0,
            say = "story_801006_015_4_2"
        },
        {
            role = 0,
            say = "story_801006_015_4_3"
        },
        {
            role = 30001,
            say = "story_801006_015_4_4",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801006_015_4_5",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801006_015_4_6",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801006_015_4_7",
            state = "smile"
        },
        {
            jump = "Story_014"
        }
    },
    Story_016 = {
        {
            menu = {
                {
                    text = "story_801006_016",
                    jump = "Story_018"
                },
                {
                    text = "story_801006_017",
                    jump = "Story_018"
                },
            }
        }
    },
    Story_018 = {
        {
            role = 30001,
            say = "story_801006_018"
        },
        {
            role = 30001,
            say = "story_801006_019"
        },
        {
            role = 30001,
            say = "story_801006_020"
        },
        {
            role = 30001,
            say = "story_801006_021",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801006_022",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801006_023"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30009,
                    fadePos = "right_4"
                },
                {
                    move = "right_2",
                    time = 0.7,
                    role = 30009
                },
                {
                    delay = 1
                },
                {
                    move = "right_1",
                    time = 0.5,
                    role = 30009
                },
                {
                    move = "left_1",
                    time = 0.5,
                    role = 30001
                },
                {
                    role = 30001,
                    state = "angry"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30009,
            say = "story_801006_024"
        },
        {
            role = 30001,
            say = "story_801006_025",
            state = "angry"
        },
        {
            role = 30009,
            say = "story_801006_026"
        },
        {
            role = 30009,
            say = "story_801006_027"
        },
        {
            role = 30009,
            say = "story_801006_028A"
        },
        {
            role = 30009,
            say = "story_801006_028B",
            connect = true
        },
        {
            menu = {
                {
                    text = "story_801006_029",
                    jump = "Story_030"
                }
            }
        },
    },
    Story_030 = {
        {
            role = 30001,
            say = "story_801006_030",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801006_031",
            commends = {
                {
                    soundEffect = "se_glock_keep"
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30009,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 30007,
                    fadePos = "right_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30007,
            say = "story_801006_032"
        },
        {
            role = 30007,
            say = "story_801006_033"
        },
        {
            role = 30001,
            say = "story_801006_034",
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
            role = 30001,
            say = "story_801006_035"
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
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        }
    }
}