return {
    title = "story_801004_title",
    desc = "story_801004_desc",
    chapter_id = "801004",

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
                    bgm = "bgm_matsuri_sharp",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801004_001",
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
            say = "story_801004_002"
        },
        {
            role = 0,
            say = "story_801004_003"
        },
        {
            role = 0,
            say = "story_801004_004"
        },
        {
            role = 30001,
            say = "story_801004_005",
            fontSize = 48,
            sayRoleName = "story_role_name_0",
        },
        {
            menu = {
                {
                    text = "story_801004_006",
                    jump = "Story_007"
                }
            }
        }
    },
    Story_007 = {
        {
            role = 0,
            say = "story_801004_007",
            fontSize = 36
        },
        {
            menu = {
                {
                    text = "story_801004_008",
                    jump = "Story_009"
                }
            }
        }
    },
    Story_009 = {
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
            say = "story_801004_009",
            sayRoleName = "role_name_10041_1"
        },
        {
            role = 30001,
            say = "story_801004_010"
        },
        {
            role = 30001,
            say = "story_801004_011",
            state = "angry"
        },
        {
            role = 30001,
            say = "story_801004_012",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_801004_013",
                    jump = "Story_015"
                },
                {
                    text = "story_801004_014",
                    jump = "Story_015"
                },
            }
        }
    },
    Story_015 = {
        {
            role = 30001,
            say = "story_801004_015A",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801004_015B",
            state = "smile",
            connect = true
        },
        {
            menu = {
                {
                    text = "story_801004_016",
                    jump = "Story_017"
                }
            }
        }
    },
    Story_017 = {
        {
            role = 30001,
            say = "story_801004_017",
            state = "normal"
        },
        {
            role = 0,
            say = "story_801004_018"
        },
        {
            role = 0,
            say = "story_801004_019"
        },
        {
            role = 0,
            say = "story_801004_020"
        },
        {
            menu = {
                {
                    text = "story_801004_021",
                    jump = "Story_022"
                }
            }
        }
    },

    Story_022 = {
        {
            role = 30001,
            say = "story_801004_022",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801004_023",
            state = "angry"
        },
        {
            role = 30001,
            say = "story_801004_024"
        },
        {
            commends = {
                {
                    soundEffect = "se_drum"
                },
                {
                    delay = 4
                }
            }
        },
        {
            role = 30001,
            say = "story_801004_025A",
        },
        {
            role = 30001,
            say = "story_801004_025B",
            connect = true
        },
        {
            role = 30001,
            say = "story_801004_026"
        },
        {
            role = 30001,
            say = "story_801004_027"
        },
        {
            role = 30001,
            say = "story_801004_028",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801004_029_1_1",
                    jump = "Story_030"
                },
                {
                    text = "story_801004_029_2_1",
                    jump = "Story_029_2"
                }
            }
        }
    },
    Story_029_2 = {
        {
            role = 30001,
            say = "story_801004_029_2_2",
            state = "normal",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 30001,
            say = "story_801004_029_2_3",
            state = "smile"
        },
        {
            menu = {
                {
                    text=  "story_801004_029_2_4",
                    jump = "Story_029_2_5"
                }
            }
        }
    },
    Story_029_2_5 = {
        {
            role = 30001,
            say = "story_801004_029_2_5",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801004_029_2_6",
            state = "smile"
        },
        {
            jump = "Story_030"
        }
    },
    Story_030 = {
        {
            menu = {
                {
                    text = "story_801004_030",
                    jump = "Story_031"
                }
            }
        }
    },
    Story_031 = {
        {
            role = 30001,
            say = "story_801004_031",
            state = "normal",
        },
        {
            role = 30001,
            say = "story_801004_032"
        },
        {
            role = 30001,
            say = "story_801004_033",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801004_034",
            state = "angry"
        },
        {
            role = 30001,
            say = "story_801004_035"
        },
        {
            role = 30001,
            say = "story_801004_036"
        },
        {
            role = 30001,
            say = "story_801004_037",
            state = "smile"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 30007,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30007,
            say = "story_801004_038A"
        },
        {
            role = 30007,
            say = "story_801004_038B",
            connect =true
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30001,
                    fadePos = "left_4"
                },
                {
                    move = "left_1",
                    role = 30001,
                    time = 0.7
                },
                {
                    move = "right_1",
                    role = 30007,
                    time = 0.5
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 30001,
            say = "story_801004_039"
        },
        {
            menu = {
                {
                    text = "story_801004_040",
                    jump = "Story_041"
                }
            }
        }
    },
    Story_041 = {
        {
            role = 30001,
            say = "story_801004_041",
            state = "angry"
        },
        {
            role = 30007,
            say = "story_801004_042",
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
            say = "story_801004_043",
            state = "smile",
            fontSize = 36
        },
        {
            role = 30001,
            say = "story_801004_044"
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