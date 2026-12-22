return {
    title = "story_801305_title",
    desc = "story_801305_desc",
    chapter_id = "801305",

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
                    scene = "bg_8013_6_1",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_story_fog",
                    time = 2
                },
                {
                    delay = 2.5
                },
            }
        },
        {
            role = 0,
            say = "story_801305_001",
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
            say = "story_801305_002"
        },
        {
            role = 0,
            say = "story_801305_003"
        },
        {
            role = 0,
            say = "story_801305_004"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 100481,
                    fadePos = "center",
                    state = "b/b6"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 100481,
            say = "story_801305_005"
        },
        {
            menu = {
                {
                    text = "story_801305_006",
                    jump = "Story_007"
                }
            }
        }
    },
    Story_007 = {
        {
            role = 1,
            say = "story_801305_007"
        },
        {
            role = 100481,
            say = "story_801305_008",
            fontSize = 48,
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_8"
                }
            }
        },
        {
            role = 100481,
            say = "story_801305_009",
            fontSize = 36,
            state = "b/b4",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_9"
                }
            }
        },
        {
            role = 100481,
            say = "story_801305_010"
        },
        {
            role = 100481,
            say = "story_801305_011",
            state = "b/b5"
        },
        {
            menu = {
                {
                    text = "story_801305_012",
                    jump = "Story_013"
                }
            }
        }
    },
    Story_013 = {
        {
            commends = {
                {
                    shot = {
                        {
                            path = {107},
                            type = "curve",
                            focal = 1.7,
                            time = 0.5
                        }
                    }
                },
                {
                    delay = 0.5
                },
                {
                    action = "shake",
                    role = 100481,
                    count = 10,
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 100481,
            say = "story_801305_013",
            state = "b/b4",
            commends = {
                {
                    roleVoice = "storyVoice_10048_28",
                    role = 10048
                }
            }
        },
        {
            role = 1,
            say = "story_801305_014"
        },
        {
            role = 1,
            say = "story_801305_015"
        },
        {
            role = 1,
            say = "story_801305_016"
        },
        {
            role = 100481,
            say = "story_801305_017",
            state = "b/b5"
        },
        {
            menu = {
                {
                    text = "story_801305_018",
                    jump = "Story_019"
                }
            }
        }
    },
    Story_019 = {
        {
            role = 1,
            say = "story_801305_019"
        },
        {
            role = 100481,
            say = "story_801305_020",
            state = "b/b4",
            commends = {
                {
                    roleVoice = "storyVoice_10048_20",
                    role = 10048
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801305_021",
                    jump = "Story_022"
                }
            }
        }
    },
    Story_022 = {
        {
            role = 1,
            say = "story_801305_022"
        },
        {
            role = 1,
            say = "story_801305_023"
        },
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 100481
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_801305_024",
        },
        {
            role = 1004802,
            say = "story_801305_025",
            commends = {
                {
                    fadeIn = 0.5,
                    role = 1004802,
                    fadePos = "center",
                    state = "a/a9"
                },
            }
        },
        {
            role = 1004802,
            say = "story_801305_026",
            state = "a/a2",
            commends = {
                {
                    roleVoice = "storyVoice_10048_26",
                    role = 10048
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801305_027",
                    jump = "Story_028"
                }
            }
        }
    },
    Story_028 = {
        {
            commends = {
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            time = 0.5,
                            focal = 1
                        }
                    }
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_801305_028"
        },
        {
            role = 0,
            say = "story_801305_029"
        },
        {
            menu = {
                {
                    text = "story_801305_030",
                    jump = "Story_031"
                }
            }
        }
    },
    Story_031 = {
        {
            role = 1,
            say = "story_801305_031"
        },
        {
            role = 1004802,
            say = "story_801305_032",
            state = "a/a4",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_29"
                }
            }
        },
        {
            role = 1004802,
            say = "story_801305_033"
        },
        {
            role = 1004802,
            say = "story_801305_034",
            state = "a/a15",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_16"
                }
            }
        },
        {
            role = 1004802,
            say = "story_801305_035",
            nameInject = true
        },
        {
            menu = {
                {
                    text = "story_801305_036",
                    jump = "Story_037"
                }
            }
        }
    },
    Story_037 = {
        {
            role = 1,
            say = "story_801305_037"
        },
        {
            role = 1,
            say = "story_801305_038"
        },
        {
            role = 1004802,
            say = "story_801305_039",
            state = "a/a7",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_20"
                }
            }
        },
        {
            role = 1,
            say = "story_801305_040"
        },
        {
            role = 1004802,
            say = "story_801305_041",
            state = "a/a4",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_6"
                }
            }
        },
        {
            role = 1,
            say = "story_801305_042"
        },
        {
            role = 1,
            say = "story_801305_043"
        },
        {
            role = 1,
            say = "story_801305_044"
        },
        {
            role = 1004802,
            say = "story_801305_045",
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
                    text = "story_801305_046",
                    jump = "Story_047"
                }
            }
        }
    },
    Story_047 = {
        {
            role = 1004802,
            say = "story_801305_047",
            state = "a/a13"
        },
        {
            role = 1004802,
            say = "story_801305_048"
        },
        {
            menu = {
                {
                    text = "story_801305_049",
                    jump = "Story_050"
                }
            }
        }
    },
    Story_050 = {
        {
            role = 1004802,
            say = "story_801305_050",
            state = "a/a7",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_17"
                }
            }
        },
        {
            role = 1004802,
            say = "story_801305_051",
            state = "a/a13"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1004802,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1004801,
                    fadePos = "center",
                    state = "a/a13"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801305_052"
        },
        {
            menu = {
                {
                    text = "story_801305_053",
                    jump = "Story_054"
                }
            }
        }
    },
    Story_054 = {
        {
            role = 1,
            say = "story_801305_054"
        },
        {
            role = 1004801,
            say = "story_801305_055",
            state = "a/a2",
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
                    fadeOut = 0.5,
                    role = 1004801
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
                    delay = 2.5
                }
            }
        }
    },
}
