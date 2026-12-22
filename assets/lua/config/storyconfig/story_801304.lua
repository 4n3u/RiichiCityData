return {
    title = "story_801304_title",
    desc = "story_801304_desc",
    chapter_id = "801304",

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
            name = "story_role_name_801315",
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
        [100481] = {
            role_id = 10048,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -470, y = 0 },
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
        [40003] = {
            role_id = 40003,
            sex = 2,
            name = "story_role_name_801303",
            scale = { x = 1.5, y = 1.5 },
            offset = { x = -40, y = -180 },
            custom = "35rd_npc_1"
        },
        [50001] = {
            role_id = 50001,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "35rd_cg_1"
        },
        [50002] = {
            role_id = 50002,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "35rd_cg_2"
        },
        [5000202] = {
            role_id = 50002,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "35rd_cg_2"
        },
        [5000203] = {
            role_id = 50002,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "35rd_cg_2"
        },
        [5000204] = {
            role_id = 50002,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "35rd_cg_2"
        },
        [5000205] = {
            role_id = 50002,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "35rd_cg_2"
        },
        [5000206] = {
            role_id = 50002,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "35rd_cg_2"
        },
        [5000207] = {
            role_id = 50002,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "35rd_cg_2"
        },
        [5000208] = {
            role_id = 50002,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "35rd_cg_2"
        },
        [5000209] = {
            role_id = 50002,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "35rd_cg_2"
        },
        [5000210] = {
            role_id = 50002,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "35rd_cg_2"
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
                    scene = "bg_8013_6",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_event_35rd_1",
                    time = 2
                },
                {
                    delay = 2.5
                },
                {
                    fadeIn = 0.5,
                    role = 10048,
                    fadePos = "center",
                    state = "a/a4"
                },
                {
                    skipTo = "Story_SkipTo"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10048,
            say = "story_801304_001",
            nameInject = true,
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_29"
                }
            }
        },
        {
            role = 1,
            say = "story_801304_002"
        },
        {
            role = 10048,
            say = "story_801304_003",
            state = "a/a5"
        },
        {
            role = 1,
            say = "story_801304_004"
        },
        {
            role = 10048,
            say = "story_801304_005",
            state = "a/a4",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_15"
                }
            }
        },
        {
            role = 10048,
            say = "story_801304_006",
            state = "a/a1"
        },
        {
            role = 10048,
            say = "story_801304_007"
        },
        {
            role = 10048,
            say = "story_801304_008"
        },
        {
            menu = {
                {
                    text = "story_801304_009",
                    jump = "Story_010"
                }
            }
        }
    },
    Story_010 = {
        {
            role = 1,
            say = "story_801304_010"
        },
        {
            role = 10048,
            say = "story_801304_011",
            state = "a/a4",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_29"
                }
            }
        },
        {
            role = 10048,
            say = "story_801304_012"
        },
        {
            role = 10048,
            say = "story_801304_013",
            state = "a/a15",
            commends = {
                {
                    action = "shake",
                    role = 10048,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801304_014",
                    jump = "Story_015"
                }
            }
        }
    },
    Story_015 = {
        {
            role = 10048,
            say = "story_801304_015",
            state = "a/a4"
        },
        {
            menu = {
                {
                    text = "story_801304_016",
                    jump = "Story_017"
                }
            }
        }
    },
    Story_017 = {
        {
            role = 10048,
            say = "story_801304_017",
            state = "a/a5",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_6"
                }
            }
        },
        {
            role = 1,
            say = "story_801304_018"
        },
        {
            role = 1,
            say = "story_801304_019"
        },
        {
            role = 1,
            say = "story_801304_020"
        },
        {
            role = 1,
            say = "story_801304_021"
        },
        {
            role = 1,
            say = "story_801304_022"
        },
        {
            role = 10048,
            say = "story_801304_023"
        },
        {
            role = 10048,
            say = "story_801304_024",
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
            say = "story_801304_025",
            state = "a/a11"
        },
        {
            menu = {
                {
                    text = "story_801304_026",
                    jump = "Story_027"
                }
            }
        }
    },
    Story_027 = {
        {
            role = 1,
            say = "story_801304_027"
        },
        {
            role = 10048,
            say = "story_801304_028",
            state = "a/a12"
        },
        {
            role = 10048,
            say = "story_801304_029",
            state = "a/a2",
            sayRoleName = "story_role_name_801302",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_14"
                }
            }
        },
        {
            role = 10048,
            say = "story_801304_030",
            state = "a/a3"
        },
        {
            menu = {
                {
                    text = "story_801304_031",
                    jump = "Story_032"
                }
            }
        }
    },
    Story_032 = {
        {
            role = 1,
            say = "story_801304_032",
        },
        {
            role = 10048,
            say = "story_801304_033",
            state = "a/a8",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_15"
                }
            }
        },
        {
            role = 1,
            say = "story_801304_034",
            commends = {
                {
                    role = 10048,
                    state = "a/a1"
                }
            }
        },
        {
            role = 1,
            say = "story_801304_035"
        },
        {
            role = 10048,
            say = "story_801304_036",
            state = "a/a5",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_101"
                }
            }
        },
        {
            role = 1,
            say = "story_801304_037"
        },
        {
            role = 10048,
            say = "story_801304_038",
            state = "a/a12",
            gray = "none",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_102"
                }
            }
        },
        {
            commends = {
                {
                    skipTo = ""
                },
                {
                    scene = "bg_black",
                    time = 1,
                    transition = "blur",
                },
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    filter = "bg_black",
                    color = {0,0,0,1},
                    time = 0,
                    layer = "forward"
                },
                {
                    shot = {
                        {
                            path = {0},
                            time = 0,
                            focal = 1.2,
                            typer = "line"
                        }
                    }
                },
                {
                    scene = "cg_8013_1",
                    time = 0,
                    transition = "blur"
                },
                {
                    fadeIn = 0,
                    role = 50001,
                    fadePos = "center",
                    state = "normal",
                    loop = true,
                    animation = "IDLE"
                },
                {
                    shot = {
                        {
                            path = {0},
                            time = 3,
                            focal = 1,
                            typer = "line"
                        }
                    }
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 3
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801304_039",
                    jump = "Story_040"
                }
            }
        }
    },
    Story_040 = {
        {
            role = 50001,
            say = "story_801304_040",
            gray = "none",
            state = "WUNAI",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_103"
                },
                {
                    setSayDialog = "CGSayDialog"
                },
                {
                    sayDisplay = true
                }
            }
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 2,
                    color = {0,0,0,1},
                    layer = "forward"
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 0,
            say = "story_801304_041",
            gray = "none",
            commends = {
                {
                    soundEffect = "se_swish"
                }
            }
        },
        {
            commends = {
                {
                    shot = {
                        {
                            path = {0},
                            time = 0,
                            focal = 1.2,
                            typer = "line"
                        }
                    }
                },
                {
                    sayDisplay = false
                },
                {
                    role = 50001,
                    fadeOut = 0
                },
                {
                    scene = "cg_8013_2",
                    transition = "blur",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 50002,
                    fadePos = "center",
                    animation = "IDLE1"
                },
                {
                    shot = {
                        {
                            path = {0},
                            time = 3,
                            focal = 1,
                            typer = "line"
                        }
                    }
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 3
                },
                {
                    fadeOut = 0,
                    role = 50002
                },
                {
                    fadeIn = 0,
                    role = 5000202,
                    animation = "IDLE2",
                    fadePos = "center"
                },
                {
                    delay = 4.2
                }
            }
        },
        {
            role = 0,
            say = "story_801304_042",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 5000202
                },
                {
                    fadeIn = 0,
                    role = 5000203,
                    animation = "IDLE3",
                    fadePos = "center"
                },
            }
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 5000203
                },
                {
                    fadeIn = 0,
                    role = 5000204,
                    animation = "IDLE4",
                    fadePos = "center"
                },
                {
                    delay = 1.3
                },
            }
        },
        {
            role = 10048,
            say = "story_801304_043",
            gray = "none",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_104"
                },
                {
                    fadeOut = 0,
                    role = 5000204
                },
                {
                    fadeIn = 0,
                    role = 5000205,
                    animation = "IDLE5",
                    fadePos = "center"
                },
            }
        },
        {
            role = 1,
            say = "story_801304_044",
            gray = "none"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.5,
                    count = 5
                },
                {
                    fadeOut = 0,
                    role = 5000205,
                },
                {
                    fadeIn = 0,
                    role = 5000208,
                    fadePos = "center",
                    animation = "IDLE8"
                },
                {
                    delay = 0.8
                }
            }
        },
        {
            role = 10048,
            say = "story_801304_045",
            gray = "none",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_105"
                },
                {
                    fadeOut = 0,
                    role = 5000208,
                },
                {
                    fadeIn = 0,
                    role = 5000209,
                    fadePos = "center",
                    animation = "IDLE9"
                },
            }
        },
        {
            role = 0,
            say = "story_801304_046",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_801304_047",
                    jump = "Story_048"
                }
            }
        }
    },
    Story_048 = {
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 5000209,
                },
                {
                    fadeIn = 0,
                    role = 5000206,
                    fadePos = "center",
                    animation = "IDLE6"
                },
                {
                    delay = 1.6
                }
            }
        },
        {
            role = 1,
            say = "story_801304_048",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 5000206,
                },
                {
                    fadeIn = 0,
                    role = 5000207,
                    fadePos = "center",
                    animation = "IDLE7"
                },
            }
        },
        {
            role = 10048,
            say = "story_801304_049",
            gray = "none",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_106"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801304_050",
                    jump = "Story_051"
                }
            }
        }
    },
    Story_051 = {
        {
            commends = {
                {
                    shot = {
                        {
                            path = {125},
                            focal = 1.3,
                            time = 1,
                            typer = "curve"
                        }
                    }
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 1,
            say = "story_801304_051",
            gray = "none",
        },
        {
            role = 10048,
            say = "story_801304_052",
            gray = "none",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_107"
                }
            }
        },
        {
            commends = {
                {
                    role = 5000207,
                    animation = "IDLE4"
                },
                {
                    delay = 1.3
                }
            }
        },
        {
            role = 10048,
            say = "story_801304_053",
            gray = "none",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_108"
                },
                {
                    role = 5000207,
                    animation = "IDLE5"
                },
            }
        },
        {
            menu = {
                {
                    text = "story_801304_054",
                    jump = "Story_055"
                }
            }
        }
    },
    Story_055 = {
        {
            role = 10048,
            say = "story_801304_055",
            gray = "none",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_109"
                }
            }
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 1.5,
                    color = {0,0,0,1},
                    layer = "forward"
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801304_056"
        },
        {
            role = 10048,
            say = "story_801304_057",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_110"
                }
            }
        },
        {
            role = 10048,
            say = "story_801304_058",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_111"
                }
            }
        },
        {
            role = 0,
            say = "story_801304_059"
        },
        {
            role = 0,
            say = "story_801304_060"
        },
        {
            role = 10048,
            say = "story_801304_061",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_112"
                }
            }
        },
        {
            commends = {
                {
                    shot = {
                        {
                            path = {0},
                            focal = 1,
                            time = 0,
                            typer = "line"
                        }
                    }
                },
                {
                    delay = 0.3
                },
                {
                    scene = "bg_8013_6_2",
                    time = 0,
                    transition = "blur"
                },
                {
                    fadeIn = 0,
                    role = 10048,
                    fadePos = "center",
                    state = "a/a11"
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_801304_062",
            commends = {
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 10048,
            say = "story_801304_063",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_113"
                },
                
            }
        },
        {
            menu = {
                {
                    text = "story_801304_064",
                    jump = "Story_065"
                }
            }
        }
    },
    Story_065 = {
        {
            role = 10048,
            say = "story_801304_065",
            state = "a/a2",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_114"
                }
            }
        },
        {
            role = 10048,
            say = "story_801304_066",
            state = "a/a5",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_115"
                },
                {
                    pauseBgm = true,
                    time = 0
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801304_067",
                    jump = "Story_068"
                }
            }
        }
    },
    Story_068 = {
        {
            role = 10048,
            say = "story_801304_068",
            state = "a/a4",
            nameInject = true,
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_116"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801304_069",
                    jump = "Story_070"
                }
            }
        }
    },
    Story_070 = {
        {
            role = 10048,
            say = "story_801304_070",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_117"
                }
            }
        },
        {
            role = 10048,
            say = "story_801304_071",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_118"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801304_072",
                    jump = "Story_073"
                }
            }
        }
    },
    Story_073 = {
        {
            role = 1,
            say = "story_801304_073"
        },
        {
            role = 1,
            say = "story_801304_074"
        },

        {
            role = 10048,
            say = "story_801304_075",
            state = "a/a10",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_119"
                }
            }
        },
        {
            role = 10048,
            say = "story_801304_076",
            state = "a/a5",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_120"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801304_077",
                    jump = "Story_078"
                }
            }
        }
    },
    Story_078 = {
        {
            role = 10048,
            say = "story_801304_078",
            state = "a/a2",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_121"
                },
                {
                    bgm = "bgm_story_fog",
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801304_079"
        },
        {
            role = 0,
            say = "story_801304_080"
        },
        {
            menu = {
                {
                    text = "story_801304_081",
                    jump = "Story_082"
                }
            }
        }
    },
    Story_082 = {
        {
            role = 10048,
            say = "story_801304_082",
            state = "a/a1",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_122"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801304_083",
                    jump = "Story_084"
                }
            }
        }
    },
    Story_084 = {
        {
            role = 10048,
            say = "story_801304_084",
            state = "a/a9",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_123"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801304_085",
                    jump = "Story_086"
                }
            }
        }
    },
    Story_086 = {
        {
            role = 10048,
            say = "story_801304_086",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_124"
                }
            }
        },
        {
            commends = {
                {
                    role = 10048,
                    action = "squat",
                    time = 0.5,
                    count = 1
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801304_087"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 2,
                    color = {0,0,0,1},
                    layer = "forward"
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_8013_7",
                    transition = "black",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 10048,
                    fadePos = "center"
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10048,
            say = "story_801304_088",
            state = "a/a2",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_125"
                },
                {
                    uiDisplay = true
                }
            }
        },
        {
            role = 0,
            say = "story_801304_089",
            commends = {
                {
                    soundEffect = "se_swish"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801304_090",
                    jump = "Story_091"
                }
            }
        }
    },
    Story_091 = {
        {
            role = 10048,
            say = "story_801304_091",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_14"
                }
            }
        },
        {
            role = 40003,
            say = "story_801304_092",
            fontSize = 48,
            commends = {
                {
                    pauseBgm = true,
                    time = 0
                }
            }
        },
        {
            role = 10048,
            say = "story_801304_093",
            state = "a/a16",
            fontSize = 36,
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
                    role = 40003,
                    fadePos = "right_4"
                },
                {
                    move = "right_2",
                    role = 40003,
                    time = 0.5
                },
                {
                    move = "left_1",
                    role = 10048,
                    time = 0.5,
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 40003,
            say = "story_801304_094",
            commends = {
                {
                    soundEffect = "se_glock_keep"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801304_095",
                    jump = "Story_096"
                }
            }
        }
    },
    Story_096 = {
        {
            role = 1,
            say = "story_801304_096"
        },
        {
            role = 40003,
            say = "story_801304_097"
        },
        {
            role = 40003,
            say = "story_801304_098",
            commends = {
                {
                    move = "right_1",
                    role = 40003,
                    time = 0.3
                },
                {
                    move = "left_2",
                    role = 10048,
                    time = 0.3
                }
            }
        },
        {
            role = 40003,
            say = "story_801304_099"
        },
        {
            role = 40003,
            say = "story_801304_100"
        },
        {
            role = 40003,
            say = "story_801304_101",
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
            commends = {
                {
                    soundEffect = "se_glock_fire"
                },
                {
                    filter = "white",
                    color = { 255, 255, 255, 1 },
                    layer = "forward",
                    time = 0.2
                },
                {
                    delay = 0.2
                },
                {
                    filter = "",
                    time = 0.2
                },
                {
                    delay = 0.2
                }
            }
        },
        {
            role = 0,
            say = "story_801304_102",
            fontSize = 36
        },
        {
            role = 40003,
            say = "story_801304_103"
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 10048,
                    time = 0.3,
                },
                {
                    fadeOut = 0.3,
                    role = 10048
                },
                {
                    move = "center",
                    role = 40003,
                    time = 0.3
                },
                {
                    scene = "bg_8013_7_1",
                    transition = "blur",
                    time = 0.1,
                    roleOut = false
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801304_104"
        },
        {
            role = 0,
            say = "story_801304_105"
        },
        {
            role = 0,
            say = "story_801304_106",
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
                    role = 40003
                },
                {
                    delay = 0.3,
                },
                {
                    fadeIn = 0.3,
                    role = 100481,
                    fadePos = "center",
                    state = "b/b2"
                },
                {
                    delay = 0.4
                }
            }
        },
        {
            role = 100481,
            say = "story_801304_107",
            fontSize = 48,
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
                    scene = "bg_8013_7_2",
                    roleOut = false,
                    transition = "normal",
                    time = 0
                },
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 100481,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 40003,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 40003,
            say = "story_801304_108",
            fontSize = 36
        },
        {
            role = 1,
            say = "story_801304_109"
        },
        {
            commends = {
                {
                    scene = "",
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
            say = "story_801304_110"
        },
        {
            role = 40003,
            say = "story_801304_111"
        },
        {
            commends = {
                {
                    soundEffect = "se_glock_fire"
                },
                {
                    filter = "white",
                    color = { 172, 20, 20, 1 },
                    layer = "forward",
                    time = 0.2
                },
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    delay = 0.2
                },
                {
                    filter = "",
                    time = 0.5
                },
                {
                    delay = 1
                },
                {
                    scene = "bg_8013_7",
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
            say = "story_801304_112"
        },
        {
            role = 0,
            say = "story_801304_113",
            commends = {
                {
                    bgm = "se_story_c4_1",
                    time = 0.5
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801304_114",
                    jump = "Story_115"
                }
            }
        }
    },
    Story_115 = {
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    delay = 0.1
                },
            }
        },
        {
            role = 0,
            say = "story_801304_115",
            commends = {
                {
                    bgm = "se_story_c4_3",
                    time = 0.5
                }
            }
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
            }
        },
        {
            role = 0,
            say = "story_801304_116",
            commends = {
                {
                    bgm = "se_story_c4_5",
                    time = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801304_117",
            commends = {
                {
                    filter = "white",
                    color = { 255, 255, 255, 1 },
                    time = 1.5,
                    layer = "forward"
                },
                {
                    pauseBgm = true,
                    time = 0
                }
            }
        },
        {
            commends = {
                {
                    delay = 2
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
                    time = 0
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        }
    },
    Story_SkipTo = {
        {
            commends = {
                {
                    skipTo = ""
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    filter = "bg_black",
                    time = 2,
                    layer = "forward"
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_8013_6",
                    time = 0,
                    transition = "normal"
                },
                {
                    fadeIn = 0,
                    role = 10048,
                    fadePos = "center",
                    state = "a/a5"
                },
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
            role = 10048,
            say = "story_801304_036",
            state = "a/a5",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_101"
                }
            }
        },
        {
            role = 1,
            say = "story_801304_037"
        },
        {
            role = 10048,
            say = "story_801304_038",
            state = "a/a12",
            gray = "none",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_102"
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_black",
                    time = 1,
                    transition = "blur",
                },
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    filter = "bg_black",
                    color = {0,0,0,1},
                    time = 0,
                    layer = "forward"
                },
                {
                    shot = {
                        {
                            path = {0},
                            time = 0,
                            focal = 1.2,
                            typer = "line"
                        }
                    }
                },
                {
                    scene = "cg_8013_1",
                    time = 0,
                    transition = "blur"
                },
                {
                    fadeIn = 0,
                    role = 50001,
                    fadePos = "center",
                    state = "normal",
                    loop = true,
                    animation = "IDLE"
                },
                {
                    shot = {
                        {
                            path = {0},
                            time = 3,
                            focal = 1,
                            typer = "line"
                        }
                    }
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 3
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801304_039",
                    jump = "Story_040"
                }
            }
        }
    }
}
