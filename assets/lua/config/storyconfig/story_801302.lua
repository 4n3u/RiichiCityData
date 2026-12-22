return {
    title = "story_801302_title",
    desc = "story_801302_desc",
    chapter_id = "801302",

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
            name = "story_role_name_801315",
            sex = 1,
            scale = { x = 1.6, y = 1.6 },
            offset = { x = -760, y = -900 },
            custom = "story_role_10048_a",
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
                    delay = 1
                },
            }
        },
        {
            role = 0,
            say = "story_801302_001",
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
            say = "story_801302_002",
        },
        {
            role = 10048,
            say = "story_801302_003",
            sayRoleName = "story_role_name_0"
        },
        {
            role = 0,
            say = "story_801302_004",
        },
        {
            role = 0,
            say = "story_801302_005",
        },
        {
            role = 10048,
            say = "story_801302_006A",
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_1_1_mix",
                    role = 10048
                },
                {
                    delay = 6.57
                },
            }
        },
        {
            role = 10048,
            say = "story_801302_006B",
            connect = true,
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_1_2",
                    role = 10048
                },
                {
                    delay = 6.35
                },
            }
        },
        {
            role = 0,
            say = "story_801302_008",
        },
        {
            role = 0,
            say = "story_801302_009",
        },
        {
            role = 10048,
            say = "story_801302_007A",
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_1_3",
                    role = 10048
                },
                {
                    delay = 6.65
                },
            }
        },
        {
            role = 10048,
            say = "story_801302_007B",
            connect = true,
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_1_4",
                    role = 10048
                },
                {
                    delay = 6.5
                },
            }
        },
        {
            role = 0,
            say = "story_801302_012",
        },
        {
            role = 10048,
            say = "story_801302_013",
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 1 },
                    time = 0,
                    layer = "forward"
                },
                {
                    delay = 0.3
                },
                {
                    scene = "bg_8013_4",
                    transition = "normal",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 10048,
                    fadePos = "center",
                    state = "a/a15"
                },
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 0.8 },
                    time = 2,
                    layer = "forward"
                },
                {
                    delay = 2
                },
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 1 },
                    time = 0.5,
                    layer = "forward"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_801302_014",
        },
        {
            role = 10048,
            say = "story_801302_010A",
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_1_5",
                    role = 10048
                },
                {
                    delay = 6.685
                },
            }
        },
        {
            role = 0,
            say = "story_801302_016",
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 0.5 },
                    time = 2,
                    layer = "forward"
                },
                {
                    delay = 2
                }
            }
        },

        {
            role = 10048,
            say = "story_801302_010B",
            -- connect = true,
            commends = {
                {
                    roleVoice = "storyVoice_10048_song_1_6",
                    role = 10048
                },
                {
                    delay = 6.4
                },
            }
        },
        {
            role = 10048,
            say = "story_801302_018",
            state = "a/a2"
        },
        {
            commends = {
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801302_019",
                    jump = "Story_020"
                }
            }
        }
    },
    Story_020 = {
        {
            role = 10048,
            say = "story_801302_020",
            state = "a/a15",
            commends = {
                {
                    roleVoice = "storyVoice_10048_17",
                    role = 10048
                }
            }
        },
        {
            role = 10048,
            say = "story_801302_021",
            state = "a/a5",
            sayRoleName = "story_role_name_801315"
        },
        {
            menu = {
                {
                    text = "story_801302_022",
                    jump = "Story_023"
                }
            }
        }
    },
    Story_023 = {
        {
            role = 1,
            say = "story_801302_023",
            nameInject = true
        },
        {
            role = 0,
            say = "story_801302_024",
            commends = {
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 0.4 },
                    time = 0.3,
                    layer = "forward"
                }
            }
        },
        {
            role = 0,
            say = "story_801302_025"
        },
        {
            commends = {
                {
                    filter = "",
                    time = 0.3
                },
                {
                    bgm = "bgm_story_sad",
                    time = 2
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10048,
            say = "story_801302_026",
            state = "a/a6",
            bubble = "kirakira",
            commends = {
                {
                    soundEffect = "se_bubble_kirakira"
                }
            }
        },
        {
            role = 10048,
            say = "story_801302_027",
            state = "a/a7"
        },
        {
            menu = {
                {
                    text = "story_801302_028",
                    jump = "Story_029"
                }
            }
        }
    },
    Story_029 = {
        {
            role = 10048,
            say = "story_801302_029",
            state = "a/a8",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_15"
                }
            }
        },
        {
            role = 10048,
            say = "story_801302_030",
            state = "a/a14"
        },
        {
            menu = {
                {
                    text = "story_801302_031",
                    jump = "Story_032"
                }
            }
        }
    },
    Story_032 = {
        {
            role = 10048,
            say = "story_801302_032",
            state = "a/a7",
            bubble = "however",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_9"
                }
            }
        },
        {
            commends = {
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 10048,
            say = "story_801302_033",
            state = "a/a6",
            bubble = "kirakira",
            commends = {
                {
                    soundEffect = "se_bubble_kirakira"
                }
            }
        },
        {
            role = 0,
            say = "story_801302_034"
        },
        {
            menu = {
                {
                    text = "story_801302_035",
                    jump = "Story_036"
                }
            }
        }
    },
    Story_036 = {
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 0.3,
                    layer = "forward"
                },
                {
                    delay = 0.3
                },
                {
                    shot = {
                        {
                            path = { 161 },
                            type = "line",
                            time = 0,
                            focal = 1.7
                        }
                    }
                },
                {
                    role = 10048,
                    state = "a/a4"
                },
                {
                    delay = 0.1
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    shot = {
                        {
                            path = { 161, 51 },
                            type = "line",
                            time = 4.5,
                            focal = 1.7
                        },
                    }
                },
                {
                    delay = 4.5
                },
                {
                    filter = "bg_black",
                    time = 0.3,
                    layer = "forward"
                },
                {
                    delay = 0.3
                },
                {
                    shot = {
                        {
                            path = { 0 },
                            type = "line",
                            time = 0,
                            focal = 1
                        }
                    }
                },
                {
                    delay = 0.1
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
            role = 1,
            say = "story_801302_036",
        },
        {
            role = 1,
            say = "story_801302_037"
        },
        {
            role = 1,
            say = "story_801302_038"
        },
        {
            role = 10048,
            say = "story_801302_039",
            state = "a/a1",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_28"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801302_040",
                    jump = "Story_041"
                }
            }
        }
    },
    Story_041 = {
        {
            role = 10048,
            say = "story_801302_041",
            state = "a/a4",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_30"
                }
            }
        },
        {
            role = 1,
            say = "story_801302_042A",
        },
        {
            commends = {
                {
                    shot = {
                        {
                            path = { 70 },
                            type = "line",
                            time = 1,
                            focal = 1.5
                        }
                    }
                },
                {
                    delay = 1.3
                },
                {
                    action = "shake",
                    role = 10048,
                    time = 0.3,
                    count = 10
                },
                {
                    role = 10048,
                    state = "a/a9"
                },
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_8"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 1,
            say = "story_801302_042B",
            connect = true,
        },
        {
            role = 10048,
            say = "story_801302_043",
            state = "a/a9",
            commends = {
                {
                    shot = {
                        {
                            path = { 0 },
                            type = "line",
                            time = 0.3,
                            focal = 1
                        }
                    }
                },
                {
                    soundEffect = "se_story_slap"
                },
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_16"
                }
            }
        },
        {
            role = 0,
            say = "story_801302_044"
        },
        {
            menu = {
                {
                    text = "story_801302_045",
                    jump = "Story_046"
                }
            }
        }
    },
    Story_046 = {
        {
            role = 10048,
            say = "story_801302_046",
            state = "a/a5"
        },
        {
            role = 10048,
            say = "story_801302_047",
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
            say = "story_801302_048",
            state = "a/a11"
        },
        {
            role = 10048,
            say = "story_801302_049",
        },
        {
            menu = {
                {
                    text = "story_801302_050",
                    jump = "Story_051"
                }
            }
        }
    },
    Story_051 = {
        {
            role = 10048,
            say = "story_801302_051",
            state = "a/a15"
        },
        {
            commends = {
                {
                    soundEffect = "se_glock_fire_auto"
                },
                {
                    role = 10048,
                    state = "a/a14"
                },
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_8"
                },
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 1,
            say = "story_801302_052",
        },
        {
            role = 10048,
            say = "story_801302_053",
        },
        {
            role = 0,
            say = "story_801302_054"
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 10048,
                    time = 0.5
                },
                {
                    fadeOut = 0.5,
                    role = 10048
                },
                {
                    delay = 0.5
                },
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 0.5 },
                    time = 1,
                    layer = "forward"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 1,
            say = "story_801302_055"
        },
        {
            role = 10048,
            say = "story_801302_056"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 40001,
                    fadePos = "right_4"
                },
                {
                    move = "center",
                    role = 40001,
                    time = 0.5
                },
                {
                    fadeIn = 0,
                    role = 4000201,
                    fadePos = "right_4"
                },
                {
                    move = "left_2",
                    role = 4000201,
                    time = 0.5
                },
                {
                    fadeIn = 0,
                    role = 4000202,
                    fadePos = "right_4"
                },
                {
                    move = "right_2",
                    role = 4000202,
                    time = 0.5
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 40001,
            say = "story_801302_057"
        },
        {
            role = 40001,
            say = "story_801302_058"
        },
        {
            role = 40001,
            say = "story_801302_059"
        },
        {
            role = 4000201,
            say = "story_801302_060",
            gray = "none"
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 40001,
                    time = 0.5
                },
                {
                    move = "left_4",
                    role = 4000201,
                    time = 0.5
                },
                {
                    move = "left_4",
                    role = 4000202,
                    time = 0.5
                },
                {
                    fadeOut = 0.5,
                    role = 40001,
                },
                {
                    fadeOut = 0.5,
                    role = 4000201,
                },
                {
                    fadeOut = 0.5,
                    role = 4000202,
                },
                {
                    delay = 1
                },
                {
                    filter = "",
                    time = 0.7,
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 0,
                    role = 10048,
                    fadePos = "left_4",
                },
                {
                    move = "left_2",
                    role = 10048,
                    time = 0.5
                },
                {
                    delay = 0.7
                },
                {
                    move = "center",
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
                    text = "story_801302_061",
                    jump = "Story_062"
                }
            }
        }
    },
    Story_062 = {
        {
            role = 1,
            say = "story_801302_062"
        },
        {
            role = 10048,
            say = "story_801302_063",
            state = "a/a13"
        },
        {
            role = 1,
            say = "story_801302_064"
        },
        -- V突脸
        {
            commends = {
                {
                    move = "center_down",
                    role = 10048,
                    time = 0.5
                },
                {
                    fadeOut = 0.5,
                    role = 10048,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0,
                    role = 1004801,
                    fadePos = "center_down",
                    state = "a/a14"
                },
                {
                    move = "center",
                    role = 1004801,
                    time = 0.5
                },
                {
                    delay = 0.6
                }
            }
        },
        {
            role = 1004801,
            say = "story_801302_065"
        },
        {
            role = 1004801,
            say = "story_801302_066"
        },
        {
            role = 0,
            say = "story_801302_067"
        },
        {
            menu = {
                {
                    text = "story_801302_068",
                    jump = "Story_069"
                }
            }
        }
    },
    Story_069 = {
        {
            commends = {
                {
                    move = "center_down",
                    role = 1004801,
                    time = 0.5
                },
                {
                    fadeOut = 0.5,
                    role = 1004801,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0,
                    role = 10048,
                    fadePos = "center_down",
                    state = "a/a5"
                },
                {
                    move = "center",
                    role = 10048,
                    time = 0.5,
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1,
            say = "story_801302_069"
        },
        {
            role = 1,
            say = "story_801302_070"
        },
        {
            role = 10048,
            say = "story_801302_071",
            state = "a/a4",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_6"
                }
            }
        },
        {
            role = 10048,
            say = "story_801302_072",
            state = "a/a8",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_21"
                }
            }
        },
        {
            role = 10048,
            say = "story_801302_073",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_1"
                }
            }
        },
        {
            role = 0,
            say = "story_801302_074",
            commends = {
                {
                    role = 10048,
                    state = "a/a5"
                }
            }
        },
        {
            role = 10048,
            say = "story_801302_075",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_14"
                }
            }
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 1,
                    layer = "forward"
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_801302_076"
        },
        {
            role = 0,
            say = "story_801302_077"
        },
        {
            role = 0,
            say = "story_801302_078"
        },
        {
            role = 0,
            say = "story_801302_079"
        },
        {
            role = 0,
            say = "story_801302_080"
        },
        {
            role = 0,
            say = "story_801302_081"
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
                    role = 10048
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 1.5
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        }
    }
}
