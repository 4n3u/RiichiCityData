return {
    title = "story_801307_title",
    desc = "story_801307_desc",
    chapter_id = "801307",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 旁白 = 0
    -- 我 = 1
    -- V = 10048
    -- 持枪士兵A = 40001
    -- 持枪士兵B = 40002
    -- 科研人员 = 40003
    -- 被侵蚀的少女（米娅） = 40004
    Actors = {
        -- 旁白
        [0] = {
            role_id = 0,
            sex = 2
        },
        [1] = {
            role_id = 0,
            sex = 2,
            name = "player_name",
        },
        [10048] = {
            role_id = 10048,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -470, y = 0 },
            custom = "story_role_10048_a",
            custom_head = true
        },
        [1004801] = {
            role_id = 10048,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1.6, y = 1.6 },
            offset = { x = -760, y = -900 },
            custom = "story_role_10048_a",
            custom_head = true
        },
        [1004802] = {
            role_id = 10048,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -470, y = -160 },
            custom = "story_role_10048_a",
            custom_head = true
        },
        [100481] = {
            role_id = 10048,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -470, y = 0 },
            custom = "story_role_10048_b",
            custom_head = true
        },
        [1004811] = {
            role_id = 10048,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1.6, y = 1.6 },
            offset = { x = -760, y = -900 },
            custom = "story_role_10048_b",
            custom_head = true
        },
        -- 黑衣人ABC
        [40001] = {
            role_id = 40001,
            sex = 2,
            name = "story_role_name_801312",
            scale = { x = 1.1, y = 1.1 },
            offset = { x = 0, y = -300 },
            custom = "35rd_npc_2"
        },
        [40002] = {
            role_id = 40002,
            sex = 2,
            name = "story_role_name_801313",
            scale = { x = 1.1, y = 1.1 },
            offset = { x = 0, y = -300 },
            custom = "35rd_npc_2"
        },
        [4000201] = {
            role_id = 40002,
            sex = 2,
            name = "story_role_name_801313",
            scale = { x = 1.1, y = 1.1 },
            offset = { x = 0, y = -300 },
            custom = "35rd_npc_2"
        },
        [4000202] = {
            role_id = 40002,
            sex = 2,
            name = "story_role_name_801313",
            scale = { x = 1.1, y = 1.1 },
            offset = { x = 0, y = -300 },
            custom = "35rd_npc_2"
        },
        [40004] = {
            role_id = 40004,
            name = "story_role_name_801002",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -20, y = -50},
            custom = "35rd_npc_3"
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
                {
                    scene = "bg_8013_9",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_event_35rd_1",
                    time = 1
                },
                {
                    delay = 2.5
                },
                {
                    fadeIn = 0,
                    role = 40001,
                    fadePos = "left_4"
                },
                {
                    move = "center",
                    role = 40001,
                    time = 0.7
                },
                {
                    delay = 1
                },
                {
                    move = "right_1",
                    role = 40001,
                    time = 0.5
                },
                {
                    delay = 1
                },
                {
                    move = "left_1",
                    role = 40001,
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    move = "center",
                    role = 40001,
                    time = 0.5
                },
                {
                    delay = 1
                },
            }
        },
        {
            role = 40001,
            say = "story_801307_001",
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
            role = 40001,
            say = "story_801307_002",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 40001,
            say = "story_801307_003"
        },
        {
            menu = {
                {
                    text = "story_801307_004",
                    jump = "Story_005"
                }
            }
        }
    },
    Story_005 = {
        {
            role = 40001,
            say = "story_801307_005",
            commends = {
                {
                    shot = {
                        {
                            path = {106},
                            focal = 1.2,
                            time = 0.3,
                            type = "line"
                        }
                    }
                }
            }
        },
        {
            role = 40001,
            say = "story_801307_006"
        },
        {
            menu = {
                {
                    text = "story_801307_007",
                    jump = "Story_008"
                }
            }
        }
    },
    Story_008 = {
        {
            role = 40001,
            say = "story_801307_008",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                },
                {
                    shot = {
                        {
                            path = {107},
                            focal = 1.6,
                            type = "line",
                            time = 0.3
                        }
                    }
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801307_009",
                    jump = "Story_010"
                }
            }
        }
    },
    Story_010 = {
        {
            role = 40001,
            say = "story_801307_010",
            commends = {
                {
                    action = "shake",
                    role = 40001,
                    time = 0.3,
                    count = 10
                },
                {
                    soundEffect = "se_story_crowbar"
                }
            }
        },
        {
            commends = {
                {
                    move = "center_down",
                    role = 40001,
                    time = 0.5
                },
                {
                    fadeOut = 0.5,
                    role = 40001
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1,
            say = "story_801307_011"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 0.5,
                    layer = "forward"
                },
                {
                    delay = 0.5
                },
                {
                    shot = {
                        {
                            path = {0},
                            focal = 1,
                            time = 0,
                            type = "line"
                        }
                    }
                },
                {
                    delay = 0.2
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
            menu = {
                {
                    text = "story_801307_012",
                    jump = "Story_013"
                }
            }
        }
    },
    Story_013 = {
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10048,
                    fadePos = "left_4",
                    state = "a/a15"
                },
                {
                    move = "left_2",
                    role = 10048,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10048,
            say = "story_801307_013",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_10"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801307_014",
                    jump = "Story_015"
                }
            }
        }
    },
    Story_015 = {
        {
            role = 10048,
            say = "story_801307_015",
            state = "a/a7",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_1"
                }
            }
        },
        {
            commends = {
                {
                    move = "center",
                    role = 10048,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_801307_016"
        },
        {
            menu = {
                {
                    text = "story_801307_017",
                    jump = "Story_018"
                }
            }
        }
    },
    Story_018 = {
        {
            role = 1,
            say = "story_801307_018"
        },
        {
            role = 10048,
            say = "story_801307_019",
            state = "a/a5"
        },
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 10048
                },
                {
                    delay = 0.7
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 2
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    delay = 3
                },
                {
                    scene = "bg_8013_10",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "amb_tuins",
                    time = 2
                },
                {
                    delay = 2.5
                },
                {
                    fadeIn = 0,
                    role = 10048,
                    fadePos = "left_4",
                    state = "a/a12"
                },
                {
                    move = "left_2",
                    role = 10048,
                    time = 0.5
                },
                {
                    delay = 1
                },
                {
                    move = "center",
                    role = 10048,
                    time = 0.5
                },
                {
                    delay = 0.7
                },
                {
                    action = "jump",
                    role = 10048,
                    time = 0.3,
                    count = 1
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 10048,
            say = "story_801307_020",
            nameInject = true,
            state = "a/a11",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_13"
                }
            }
        },
        {
            role = 10048,
            say = "story_801307_021"
        },
        {
            menu = {
                {
                    text = "story_801307_022",
                    jump = "Story_023"
                }
            }
        }
    },
    Story_023 = {
        {
            role = 10048,
            say = "story_801307_023",
            state = "a/a12",
            fontSize = 24,
            commends = {
                {
                    action = "shake",
                    role = 10048,
                    time = 0.3,
                    count = 10
                },
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_9"
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10048
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 40001,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.3,
                    role = 40002,
                    fadePos = "right_1"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801307_024",
            fontSize = 36
        },
        {
            role = 0,
            say = "story_801307_025"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40001
                },
                {
                    fadeOut = 0.3,
                    role = 40002
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801307_026",
                    jump = "Story_027"
                }
            }
        }
    },
    Story_027 = {
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 10048,
                    fadePos = "center"
                },
                {
                    delay = 0.4
                }
            }
        },
        {
            role = 10048,
            say = "story_801307_027",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_14"
                }
            }
        },
        {
            role = 40004,
            say = "story_801307_028",
            sayRoleName = "story_role_name_0"
        },
        {
            role = 10048,
            say = "story_801307_029",
            state = "a/a5",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_7"
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 40004,
                    fadePos = "right_4"
                },
                {
                    move = "right_3",
                    role = 40004,
                    time = 0.5
                },
                {
                    delay = 0.7
                },
                {
                    move = "right_1",
                    role = 40004,
                    time = 0.5,
                },
                {
                    move = "left_1",
                    role = 10048,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801307_030",
                    jump = "Story_031"
                }
            }
        }
    },
    Story_031 = {
        {
            role = 10048,
            say = "story_801307_031",
            state = "a/a12"
        },
        {
            role = 40004,
            say = "story_801307_032",
            sayRoleName = "story_role_name_801305"
        },
        {
            role = 10048,
            say = "story_801307_033",
            state = "a/a15",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_29"
                }
            }
        },
        {
            role = 40004,
            say = "story_801307_034"
        },
        {
            role = 40004,
            say = "story_801307_035",
            commends = {
                {
                    action = "shake",
                    role = 40004,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 40004,
            say = "story_801307_036"
        },
        {
            role = 10048,
            say = "story_801307_037",
            state = "a/a12",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_10"
                }
            }
        },
        {
            role = 40004,
            say = "story_801307_038"
        },
        {
            role = 10048,
            say = "story_801307_039",
            state = "a/a13",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_17"
                }
            }
        },
        {
            role = 0,
            say = "story_801307_040"
        },
        {
            role = 10048,
            say = "story_801307_041",
            state = "a/a12",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_1"
                }
            }
        },
        {
            role = 40004,
            say = "story_801307_042"
        },
        {
            role = 40004,
            say = "story_801307_043"
        },
        {
            role = 10048,
            say = "story_801307_044",
            state = "a/a7",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_29"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801307_045",
                    jump = "Story_046"
                }
            }
        }
    },
    Story_046 = {
        {
            role = 1,
            say = "story_801307_046"
        },
        {
            role = 10048,
            say = "story_801307_047",
            nameInject = true,
            fontSize = 48,
            state = "a/a14",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_2"
                }
            }
        },
        {
            role = 10048,
            say = "story_801307_048",
            fontSize = 36,
            state = "a/a16"
        },
        {
            role = 10048,
            say = "story_801307_049"
        },
        {
            role = 40004,
            say = "story_801307_050",
            commends = {
                {
                    action = "shake",
                    role = 40004,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 40004,
            say = "story_801307_051"
        },
        {
            role = 10048,
            say = "story_801307_052",
            state = "a/a12"
        },
        {
            role = 40004,
            say = "story_801307_053"
        },
        {
            role = 40004,
            say = "story_801307_054"
        },
        {
            role = 40004,
            say = "story_801307_055"
        },
        {
            role = 10048,
            say = "story_801307_056",
            state = "a/a14",
            fontSize = 48,
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_5"
                }
            }
        },
        {
            role = 10048,
            say = "story_801307_057",
            nameInject = true,
            fontSize = 36,
            state = "a/a16"
        },
        {
            role = 10048,
            say = "story_801307_058"
        },
        {
            role = 40004,
            say = "story_801307_059",
            commends = {
                {
                    action = "shake",
                    role = 40004,
                    time = 0.3,
                    count = 10
                },
            }
        },
        {
            role = 0,
            say = "story_801307_060",
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    soundEffect = "se_story_heart"
                },
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    scene = "bg_8013_10_3",
                    transition = "normal",
                    time = 0,
                    roleOut = false
                }
            }
        },
        {
            role = 0,
            say = "story_801307_061",
            commends = {
                {
                    filter = "bg_black",
                    time = 0.3,
                    color = {255,0,0,0.5},
                    layer = "forward"
                },
                {
                    bgm = "amb_heart_quite",
                    time = 0.5
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801307_062",
                    jump = "Story_063"
                }
            }
        }
    },
    Story_063 = {
        {
            role = 10048,
            say = "story_801307_063",
            nameInject = true,
            state = "a/a14",
            fontSize = 48
        },
        {
            menu = {
                {
                    text = "story_801307_064",
                    jump = "Story_065"
                }
            }
        }
    },
    Story_065 = {
        {
            role = 40004,
            say = "story_801307_065",
            fontSize = 36
        },
        {
            role = 40004,
            say = "story_801307_066"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    delay = 0.1
                },
                {
                    filter = "bg_black",
                    color = { 255, 0, 0, 0.7 },
                    layer = "forward",
                    time = 0.3
                },
                {
                    bgm = "amb_heart_danger",
                    time = 0.5
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801307_067"
        },
        {
            role = 0,
            say = "story_801307_068",
            commends = {
                {
                    role = 10048,
                    sate = "a/a16"
                },
                {
                    move = "center",
                    role = 10048,
                    time = 0.3,
                    effect = "run"
                },
                {
                    delay = 0.3
                },
                {
                    action = "shake",
                    role = 40004,
                    time = 0.3,
                    count = 10
                },
                {
                    soundEffect = "se_story_crowbar"
                }
            }
        },
        {
            role = 40004,
            say = "story_801307_069",
            commends = {
                {
                    move = "right_2",
                    time = 0.3,
                    role = 40004,
                }
            }
        },
        {
            commends = {
                {
                    move = "right_down_2",
                    role = 40004,
                    time = 0.5
                },
                {
                    fadeOut = 0.5,
                    role = 40004
                },
                {
                    delay = 0.3
                },
                {
                    filter = "",
                    time = 0.7
                },
                {
                    scene = "bg_8013_10",
                    transition = "normal",
                    time = 0,
                    roleOut = false
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10048,
            say = "story_801307_070",
            state = "a/a14"
        },
        {
            role = 10048,
            say = "story_801307_071",
            state = "a/a15",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_25"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801307_072",
                    jump = "Story_073"
                }
            }
        }
    },
    Story_073 = {
        {
            role = 10048,
            say = "story_801307_073",
            nameInject = true,
            state = "a/a13"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 10048,
                    time = 0.7
                },
                {
                    fadeOut = 0.7,
                    role = 10048
                },
                {
                    delay = 1
                },
                {
                    scene = "bg_8013_10_1",
                    transition = "blur",
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801307_074"
        },
        {
            role = 0,
            say = "story_801307_075"
        },
        {
            commends = {
                {
                    soundEffect = "se_story_heart"
                },
                {
                    scene = "bg_8013_10_2",
                    transition = "normal",
                    time = 0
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
                    scene = "bg_8013_10_1",
                    transition = "normal",
                    time = 0
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 1,
            say = "story_801307_076",
        },
        {
            commends = {
                {
                    soundEffect = "se_glock_keep"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801307_077"
        },
        {
            menu = {
                {
                    text = "story_801307_078",
                    jump = "Story_079"
                }
            }
        }
    },
    Story_079 = {
        {
            menu = {
                {
                    text = "story_801307_079",
                    jump = "StoryEnd"
                }
            }
        }
    },
    StoryEnd = {
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 2
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    delay = 2.5
                }
            }
        }
    }
}
