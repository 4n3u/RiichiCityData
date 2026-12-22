return {
    title = "story_801308_title",
    desc = "story_801308_desc",
    chapter_id = "801308",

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
    -- 列车广播 = 40005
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
        [100482] = {
            role_id = 10048,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -470, y = 0 },
            custom = "story_role_10048_c",
            custom_head = true
        },
        -- 黑衣人ABC
        [40001] = {
            role_id = 40001,
            sex = 2,
            name = "story_role_name_801311",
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
            scale = { x = 1.1, y = 1.1 },
            offset = { x = -20, y = -50 },
            custom = "35rd_npc_3"
        },
        [40005] = {
            role_id = 0,
            name = "story_role_name_801306",
            sex = 1,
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
                    skipTo = "Story_SkipTo1"
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            role = 40005,
            say = "story_801308_001",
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
                    scene = "bg_8013_11",
                    transition = "blur",
                    time = 2.5
                },
                {
                    delay = 3
                },
                {
                    fadeIn = 0.5,
                    role = 10048,
                    fadePos = "center",
                    state = "a/a11",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10048,
            say = "story_801308_002",
            state = "a/a11",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_13"
                },
                {
                    bgm = "amb_train",
                    time = 2
                }
            }
        },
        {
            role = 10048,
            say = "story_801308_003",
            nameInject = true
        },
        {
            menu = {
                {
                    text = "story_801308_004",
                    jump = "Story_005"
                }
            }
        }
    },
    Story_005 = {
        {
            role = 0,
            say = "story_801308_005"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 0.5,
                    color = { 255, 255, 255, 0.3 },
                    layer = "forward"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10048,
            say = "story_801308_006",
            nameInject = true,
            state = "a/a4",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_30"
                }
            }
        },
        {
            role = 10048,
            say = "story_801308_007",
            nameInject = true,
            state = "a/a14",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_7"
                }
            }
        },
        {
            role = 1,
            say = "story_801308_008",
            commends = {
                {
                    filter = "bg_black",
                    time = 0.5,
                    color = { 255, 255, 255, 0.5 },
                    layer = "forward"
                }
            }
        },
        {
            role = 1,
            say = "story_801308_009"
        },
        {
            role = 0,
            say = "story_801308_010",
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 0.5,
                    color = { 255, 255, 255, 0.7 },
                    layer = "forward"
                },
                {
                    delay = 1
                },
                {
                    filter = "bg_black",
                    time = 0.5,
                    color = { 255, 255, 255, 0.5 },
                    layer = "forward"
                },
                {
                    delay = 1
                },
                {
                    filter = "bg_black",
                    time = 0.5,
                    color = { 255, 255, 255, 0.7 },
                    layer = "forward"
                },
                {
                    delay = 1
                },
            }
        },
        {
            role = 0,
            say = "story_801308_011",
            commends = {
                {
                    filter = "bg_black",
                    time = 0.3,
                    color = { 255, 255, 255, 0.8 },
                    layer = "forward"
                },
                {
                    role = 10048,
                    state = "a/a13"
                }
            }
        },
        {
            role = 0,
            say = "story_801308_012",
            commends = {
                {
                    filter = "bg_black",
                    time = 0.3,
                    color = { 255, 255, 255, 1 },
                    layer = "forward"
                },
            }
        },
        {
            role = 0,
            say = "story_801308_013",
        },
        {
            jump = "Story_014"
        }
    },
    Story_014 = {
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
                    time = 1
                },
                {
                    skipTo = "Story_SkipTo2"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10048,
            say = "story_801308_014A",
            state = "a/a3",
            commends = {
                {
                    scene = "cg_8013_3",
                    transition = "blur",
                    time = 0
                },
                {
                    setSayDialog = "CGSayDialog",
                },
                {
                    sayDisplay = true
                },
                {
                    roleVoice = "storyVoice_10048_song_1_1",
                    role = 10048
                },
                {
                    delay = 6.7
                }
            }
        },
        {
            role = 10048,
            say = "story_801308_014B",
            connect = true,
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_1_2",
                    role = 10048
                },
                {
                    delay = 6.35
                }
            }
        },
        {
            role = 10048,
            say = "story_801308_014C",
            commends = {
                {
                    filter = "",
                    time = 35
                },
                {
                    roleVoice = "storyVoice_10048_song_1_3",
                    role = 10048
                },
                {
                    delay = 6.65
                }
            }
        },
        {
            role = 10048,
            say = "story_801308_014D",
            connect = true,
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_1_4",
                    role = 10048
                },
                {
                    delay = 6.5
                }
            }
        },
        {
            role = 10048,
            say = "story_801308_015A",
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_1_5",
                    role = 10048
                },
                {
                    delay = 6.685
                }
            }
        },
        {
            role = 10048,
            say = "story_801308_015B",
            connect = true,
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_1_6",
                    role = 10048
                },
                {
                    delay = 6.4
                }
            }
        },
        {
            role = 10048,
            say = "story_801308_015C",
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_1_7",
                    role = 10048
                },
                {
                    delay = 6.35
                }
            }
        },
        {
            role = 10048,
            say = "story_801308_015D",
            connect = true,
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_1_8",
                    role = 10048
                },
                {
                    delay = 6
                }
            }
        },
        {
            role = 0,
            say = "story_801308_018"
        },
        {
            role = 0,
            say = "story_801308_019"
        },
        {
            menu = {
                {
                    text = "story_801308_020",
                    jump = "Story_021"
                }
            }
        }
    },
    Story_021 = {
        {
            commends = {
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 1 },
                    time = 1.5,
                    layer = "forward"
                },
                {
                    delay = 1.5
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_8013_11",
                    transition = "normal",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 10048,
                    fadePos = "center",
                    state = "a/a4"
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 10048,
            say = "story_801308_021",
            state = "a/a4",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_23"
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    sayDisplay = true,
                },
                {
                    uiDisplay = true
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801308_022",
                    jump = "Story_023"
                }
            }
        }
    },
    Story_023 = {
        {
            role = 1,
            say = "story_801308_023"
        },
        {
            role = 10048,
            say = "story_801308_024",
            state = "a/a7",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_9"
                }
            }
        },
        {
            role = 10048,
            say = "story_801308_025"
        },
        {
            menu = {
                {
                    text = "story_801308_026",
                    jump = "Story_027"
                }
            }
        }
    },
    Story_027 = {
        {
            role = 10048,
            say = "story_801308_027",
            state = "a/a9",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_2"
                }
            }
        },
        {
            role = 1,
            say = "story_801308_028"
        },
        {
            role = 10048,
            say = "story_801308_029",
            state = "a/a13",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_15"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801308_030",
                    jump = "Story_031"
                }
            }
        }
    },
    Story_031 = {
        {
            role = 1,
            say = "story_801308_031"
        },
        {
            role = 10048,
            say = "story_801308_032",
            state = "a/a9",
        },
        {
            role = 10048,
            say = "story_801308_033",
            state = "a/a2",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_27"
                }
            }
        },
        {
            role = 0,
            say = "story_801308_034"
        },
        {
            menu = {
                {
                    text = "story_801308_035",
                    jump = "Story_036"
                }
            }
        }
    },
    Story_036 = {
        {
            role = 1,
            say = "story_801308_036"
        },
        {
            role = 10048,
            say = "story_801308_037",
            state = "a/a9",
        },
        {
            role = 10048,
            say = "story_801308_038",
            state = "a/a2",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_27"
                }
            }
        },
        {
            role = 10048,
            say = "story_801308_039"
        },
        {
            role = 10048,
            say = "story_801308_040"
        },
        {
            commends = {
                {
                    soundEffect = "se_story_train_brake"
                },
                {
                    pauseBgm = true,
                    time = 2.5
                },
                {
                    cameraShake = true,
                    time = 2,
                    count = 60
                },
                {
                    role = 10048,
                    state = "a/a15",
                },
                {
                    delay = 3
                }
            }
        },
        {
            role = 10048,
            say = "story_801308_041",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_7"
                },
                {
                    bgm = "bgm_story_fog",
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801308_042"
        },
        {
            role = 40005,
            say = "story_801308_043"
        },
        {
            role = 40005,
            say = "story_801308_044"
        },
        {
            role = 10048,
            say = "story_801308_045",
            state = "a/a14",
        },
        {
            role = 40001,
            say = "story_801308_046"
        },
        {
            role = 10048,
            say = "story_801308_047",
            state = "a/a15",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_18"
                }
            }
        },
        {
            role = 40001,
            say = "story_801308_048"
        },
        {
            role = 40001,
            say = "story_801308_049"
        },
        {
            role = 40001,
            say = "story_801308_050"
        },
        {
            role = 10048,
            say = "story_801308_051",
            nameInject = true
        },
        {
            role = 0,
            say = "story_801308_052"
        },
        {
            role = 0,
            say = "story_801308_053"
        },
        {
            role = 40001,
            say = "story_801308_054"
        },
        {
            role = 10048,
            say = "story_801308_055",
            state = "a/a16",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_9"
                }
            }
        },
        {
            role = 0,
            say = "story_801308_056"
        },
        {
            role = 0,
            say = "story_801308_057"
        },
        {
            role = 0,
            say = "story_801308_058",
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
            }
        },
        {
            role = 40001,
            say = "story_801308_059",
        },
        {
            menu = {
                {
                    text = "story_801308_060",
                    jump = "Story_061"
                }
            }
        }
    },
    Story_061 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10048,
                },
                {
                    fadeIn = 0.3,
                    role = 1004801,
                    fadePos = "center",
                    state = "a/a14"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 1004801,
            say = "story_801308_061",
            state = "a/a14",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_8"
                },
                {
                    bgm = "bgm_event_35rd_2",
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801308_062"
        },
        {
            role = 40001,
            say = "story_801308_063"
        },
        {
            role = 1004801,
            say = "story_801308_064",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_19"
                }
            }
        },
        {
            role = 1,
            say = "story_801308_065"
        },
        {
            role = 1,
            say = "story_801308_066"
        },
        {
            role = 1004801,
            say = "story_801308_067",
            state = "a/a14",
            nameInject = true
        },
        {
            role = 40001,
            say = "story_801308_068"
        },
        {
            role = 1004801,
            say = "story_801308_069",
            state = "a/a4",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_16"
                }
            }
        },
        {
            role = 0,
            say = "story_801308_070"
        },
        {
            role = 0,
            say = "story_801308_071"
        },
        {
            role = 1004801,
            say = "story_801308_072",
            nameInject = true,
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_201"
                }
            }
        },
        {
            role = 40001,
            say = "story_801308_073"
        },
        {
            role = 1004801,
            say = "story_801308_074",
            state = "a/a2",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_202"
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1004801,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10048,
                    fadePos = "center",
                    state = "a/a2"
                },
                {
                    delay = 1
                },
                {
                    soundEffect = "se_story_heart"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    scene = "bg_8013_11_1",
                    transition = "normal",
                    time = 0,
                    roleOut = false
                },
                {
                    fadeOut = 0,
                    role = 10048
                },
                {
                    fadeIn = 0,
                    role = 100481,
                    fadePos = "center",
                    state = "b/b8"
                },
            }
        },
        {
            role = 0,
            say = "story_801308_075"
        },
        {
            menu = {
                {
                    text = "story_801308_076",
                    jump = "Story_077"
                }
            }
        }
    },
    Story_077 = {
        {
            role = 1,
            say = "story_801308_077"
        },
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 10048
                },
                {
                    fadeIn = 0.5,
                    role = 100481,
                    fadePos = "center",
                    state = "b/b8"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_801308_078"
        },
        {
            role = 0,
            say = "story_801308_079"
        },
        {
            role = 100481,
            say = "story_801308_080",
            nameInject = true,
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_203"
                }
            }
        },
        {
            role = 100481,
            say = "story_801308_081",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_204"
                }
            }
        },
        {
            role = 100481,
            say = "story_801308_082",
            state = "b/b3",
            nameInject = true,
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_205"
                }
            }
        },
        {
            role = 100481,
            say = "story_801308_083",
            state = "b/b8",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_206"
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 100481
                },
                {
                    fadeIn = 0.5,
                    role = 100482,
                    fadePos = "center",
                    state = "c/c7"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 100482,
            say = "story_801308_084",
            state = "c/c5",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_207"
                }
            }
        },
        {
            role = 100482,
            say = "story_801308_085",
            state = "c/c4",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_208"
                }
            }
        },
        {
            role = 100482,
            say = "story_801308_086",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_209"
                }
            }
        },
        {
            role = 100482,
            say = "story_801308_087",
            state = "c/c7",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_210"
                },
                {
                    pauseBgm = true,
                    time = 2
                }
            }
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 100482,
                    time = 0.7
                },
                {
                    role = 100482,
                    fadeOut = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_801308_088"
        },
        {
            role = 0,
            say = "story_801308_089"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 2,
                    color = { 0, 0, 0, 1 },
                    layer = "forward"
                },
                {
                    delay = 3
                },
            }
        },
        {
            role = 0,
            say = "story_801308_090",
            commends = {
                {
                    scene = "bg_8013_11",
                    transition = "normal",
                    time = 0
                }
            }
        },
        {
            jump = "Story_092"
        }
    },
    Story_092 = {
        {
            commends = {
                {
                    filter = "",
                    time = 2
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            role = 40005,
            say = "story_801308_091"
        },
        {
            role = 40005,
            say = "story_801308_092",
            commends = {
                {
                    bgm = "amb_train",
                    time = 2
                }
            }
        },
        {
            role = 40005,
            say = "story_801308_093"
        },
        {
            role = 1,
            say = "story_801308_094"
        },
        {
            role = 40005,
            say = "story_801308_095A",
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_2_1",
                    role = 10048
                },
                {
                    filter = "white",
                    color = { 255, 255, 255, 1 },
                    time = 45,
                    layer = "forward"
                },
                {
                    pauseBgm = true,
                    time = 45
                },
                {
                    delay = 6.1
                }
            }
        },
        {
            role = 40005,
            say = "story_801308_095B",
            connect = true,
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_2_2",
                    role = 10048
                },
                {
                    delay = 6
                }
            }
        },
        {
            role = 40005,
            say = "story_801308_096A",
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_2_3",
                    role = 10048
                },
                {
                    delay = 5.9
                }
            }
        },
        {
            role = 40005,
            say = "story_801308_096B",
            connect = true,
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_2_4",
                    role = 10048
                },
                {
                    delay = 6.46
                }
            }
        },
        {
            role = 40005,
            say = "story_801308_097A",
            fontSize = 32,
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_2_5",
                    role = 10048
                },
                {
                    delay = 6
                }
            }
        },
        {
            role = 40005,
            say = "story_801308_097B",
            connect = true,
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_2_6",
                    role = 10048
                },
                {
                    delay = 5.31
                }
            }
        },
        {
            role = 40005,
            say = "story_801308_098A",
            fontSize = 28,
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_2_7",
                    role = 10048
                },
                {
                    delay = 5.72
                }
            }
        },
        {
            role = 40005,
            say = "story_801308_098B",
            connect = true,
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_2_8",
                    role = 10048
                },
                {
                    delay = 6.19
                }
            }
        },
        {
            commends = {
                {
                    scene = "",
                    transition = "blur",
                    time = 0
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
                    filter = "",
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
    },
    Story_SkipTo1 = {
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
                    time = 2,
                    color = { 255, 255, 255, 1 },
                    layer = "forward"
                },
                {
                    delay = 2
                }
            },
        },
        {
            jump = "Story_014"
        }
    },
    Story_SkipTo2 = {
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
                    time = 2
                },
                {
                    filter = "bg_black",
                    time = 2,
                    color = { 255, 255, 255, 1 },
                    layer = "forward"
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_8013_11",
                    transition = "normal",
                    time = 0
                },
                {
                    delay = 0.5
                }
            },
        },
        {
            jump = "Story_092"
        }
    },
}
