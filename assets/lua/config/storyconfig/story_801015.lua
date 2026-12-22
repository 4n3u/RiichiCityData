return {
    title = "story_801015_title",
    desc = "story_801015_desc",
    chapter_id = "801015",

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
        [3000201] = {
            role_id = 30002,
            name = "role_name_10041_2",
            sex = 1,
            scale = {x = 1.8,y = 1.8},
            offset = {x = 0, y = -900},
            custom = "npc_10041_2",
            custom_head = true
        },
        -- 影之狐
        [30006] = {
            role_id = 30006,
            name = "story_role_name_801003",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -30, y = 0 },
            custom = "3rd_monster_4"
        },
        -- 怪异之影
        [30014] = {
            role_id = 30014,
            name = "story_role_name_801010",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -50, y = 0 },
            custom = "3rd_monster_3"
        },
        [3001401] = {
            role_id = 30014,
            name = "story_role_name_801010",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -50, y = 0 },
            custom = "3rd_monster_3"
        },
        [3001402] = {
            role_id = 30014,
            name = "story_role_name_801010",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -50, y = 0 },
            custom = "3rd_monster_3"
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
                    scene = "bg_xmas_night",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_question",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 30014,
                    fadePos = "center"
                },
                {
                    skipTo = "Story_082"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30014,
            say = "story_801015_001",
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
                    soundEffect = "se_sword_4"
                },
                {
                    filter = "white",
                    color = { 71, 24, 44, 1 },
                    layer = "forward",
                    time = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    action = "shake",
                    role = 30014,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 30014
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.5,
                    role = 30002,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30002,
            say = "story_801015_002"
        },
        {
            role = 0,
            say = "story_801015_003"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    scene = "bg_AbyssBarrier",
                    transition = "blur",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 30002,
            say = "story_801015_004",
        },
        {
            menu = {
                {
                    text = "story_801015_005",
                    jump = "Story_007"
                },
                {
                    text = "story_801015_006",
                    jump = "Story_007"
                },
            }
        }
    },
    Story_007 = {
        {
            role = 0,
            say = "story_801015_007"
        },
        {
            role = 0,
            say = "story_801015_008"
        },
        {
            role = 0,
            say = "story_801015_009"
        },
        {
            role = 0,
            say = "story_801015_010"
        },
        {
            role = 30002,
            say = "story_801015_011"
        },
        {
            menu = {
                {
                    text = "story_801015_012",
                    jump = "Story_013"
                },
            }
        }
    },
    Story_013 = {
        {
            role = 30002,
            say = "story_801015_013"
        },
        {
            menu = {
                {
                    text = "story_801015_014",
                    jump = "Story_017"
                },
                {
                    text = "story_801015_015",
                    jump = "Story_016"
                },
            }
        }
    },
    Story_016 = {
        {
            role = 30002,
            say = "story_801015_016",
            state = "however"
        },
        {
            jump = "Story_017"
        }
    },
    Story_017 = {
        
        {
            role = 30002,
            say = "story_801015_017",
            state = "normal"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30002
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30014,
                    fadePos = "center"
                },
                {
                    fadeIn = 0.3,
                    role = 3001401,
                    fadePos = "right_2"
                },
                {
                    fadeIn = 0.3,
                    role = 3001402,
                    fadePos = "left_2"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 30014,
            say = "story_801015_018"
        },
        {
            role = 30014,
            say = "story_801015_019"
        },
        {
            role = 30002,
            say = "story_801015_020"
        },
        {
            menu = {
                {
                    text = "story_801015_021",
                    jump = "Story_022"
                },
            }
        }
    },
    Story_022 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30014
                },
                {
                    fadeOut = 0.3,
                    role = 3001401
                },
                {
                    fadeOut = 0.3,
                    role = 3001402
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30002,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 30002,
            say = "story_801015_022",
            state = "normal"
        },
        {
            role = 30002,
            say = "story_801015_023",
            state = "however"
        },
        {
            role = 30002,
            say = "story_801015_024"
        },
        {
            menu = {
                {
                    text = "story_801015_025",
                    jump = "Story_026"
                },
            }
        }
    },
    Story_026 = {
        {
            role = 30002,
            say = "story_801015_026"
        },
        {
            role = 30002,
            say = "story_801015_027",
            state = "smile"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30002
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30014,
                    fadePos = "center"
                },
                {
                    fadeIn = 0.3,
                    role = 3001401,
                    fadePos = "right_2"
                },
                {
                    fadeIn = 0.3,
                    role = 3001402,
                    fadePos = "left_2"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801015_028"
        },
        {
            role = 0,
            say = "story_801015_029"
        },
        {
            role = 0,
            say = "story_801015_030"
        },
        {
            commends = {
                {
                    soundEffect = "se_sword_4"
                },
                {
                    filter = "white",
                    color = { 71, 24, 44, 1 },
                    layer = "forward",
                    time = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    action = "shake",
                    role = 30014,
                    time = 0.3,
                    count = 10
                },
                {
                    action = "shake",
                    role = 3001401,
                    time = 0.3,
                    count = 10
                },
                {
                    action = "shake",
                    role = 3001402,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 30014
                },
                {
                    fadeOut = 0.3,
                    role = 3001401
                },

                {
                    fadeOut = 0.3,
                    role = 3001402
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 30002,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30002,
            say = "story_801015_031",
            state = "normal"
        },
        {
            role = 0,
            say = "story_801015_032"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30002
                },
                {
                    delay = 0.3
                },
                {
                    scene = "cg_8010_9",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801015_033"
        },
        {
            role = 0,
            say = "story_801015_034"
        },
        {
            commends = {
                {
                    scene = "bg_AbyssBarrier",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 30002,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30002,
            say = "story_801015_035"
        },
        {
            role = 30002,
            say = "story_801015_036",
            state = "angry",
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    pauseBgm = true,
                    time = 0.5
                }
            }
        },
        {
            role = 30006,
            say = "story_801015_037",
            sayRoleName = "story_role_name_0"
        },
        {
            role = 30006,
            say = "story_801015_038"
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 30002,
                    time = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 30006,
                    fadePos = "right_1"
                },
                {
                    bgm = "amb_heart_slow",
                    time = 2
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30002,
            say = "story_801015_039"
        },
        {
            role = 30002,
            say = "story_801015_040"
        },
        {
            menu = {
                {
                    text = "story_801015_041",
                    jump = "Story_042"
                },
            }
        }
    },
    Story_042 = {
        {
            role = 30002,
            say = "story_801015_042"
        },
        {
            role = 30002,
            say = "story_801015_043"
        },
        {
            role = 30006,
            say = "story_801015_044",
            sayRoleName = "story_role_name_801003"
        },
        {
            role = 30006,
            say = "story_801015_045"
        },
        {
            role = 30006,
            say = "story_801015_046"
        },
        {
            menu = {
                {
                    text = "story_801015_047",
                    jump = "Story_049"
                },
                {
                    text = "story_801015_048",
                    jump = "Story_049"
                },
            }
        }
    },
    Story_049 = {
        {
            role = 30002,
            say = "story_801015_049"
        },
        {
            role = 30006,
            say = "story_801015_050"
        },
        {
            role = 30006,
            say = "story_801015_051"
        },
        {
            role = 30006,
            say = "story_801015_052"
        },
        {
            role = 30006,
            say = "story_801015_053"
        },
        {
            role = 30006,
            say = "story_801015_054"
        },
        {
            role = 30006,
            say = "story_801015_055"
        },
        {
            role = 30006,
            say = "story_801015_056"
        },
        {
            role = 30006,
            say = "story_801015_057"
        },
        {
            role = 30002,
            say = "story_801015_058"
        },
        {
            role = 30002,
            say = "story_801015_059"
        },
        {
            role = 30006,
            say = "story_801015_060"
        },
        {
            role = 30006,
            say = "story_801015_061"
        },
        {
            role = 30006,
            say = "story_801015_062"
        },
        {
            role = 30006,
            say = "story_801015_063"
        },
        {
            role = 30002,
            say = "story_801015_064"
        },
        -- CG：黑子VS影之狐
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0.1
                },
                {
                    soundEffect = "se_sword_2"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 50
                },
                {
                    filter = "white",
                    color = { 71, 24, 44, 1 },
                    layer = "forward",
                    time = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    scene = "cg_8010_8",
                    time = 0
                },
                {
                    bgm = "amb_heart_quite",
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_801015_065"
        },
        {
            role = 30006,
            say = "story_801015_066"
        },
        {
            role = 30006,
            say = "story_801015_067"
        },
        {
            role = 30006,
            say = "story_801015_068"
        },
        {
            role = 30002,
            say = "story_801015_069"
        },
        {
            commends = {
                {
                    soundEffect = "se_sword_4"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 50
                },
                {
                    filter = "white",
                    color = { 71, 24, 44, 1 },
                    layer = "forward",
                    time = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    scene = "cg_8010_8_2",
                    time = 0
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_801015_070"
        },
        {
            role = 0,
            say = "story_801015_071",
            commends = {
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 1 },
                    time = 0.3,
                    layer = "forward"
                },
                {
                    soundEffect = "se_hit"
                }
            }
        },
        {
            commends = {
                {
                    delay = 0.3,
                },
                {
                    scene = "bg_AbyssBarrier",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 30002,
                    fadePos = "left_1",
                    state = "SHAREN"
                },
                {
                    fadeIn = 0,
                    role = 30006,
                    fadePos = "right_1"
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
            role = 30002,
            say = "story_801015_072"
        },
        {
            role = 30006,
            say = "story_801015_073"
        },
        {
            role = 30006,
            say = "story_801015_074"
        },
        {
            role = 30006,
            say = "story_801015_075"
        },
        {
            role = 30006,
            say = "story_801015_076"
        },
        {
            role = 30002,
            say = "story_801015_077",
            commends = {
                {
                    role = 10041,
                    roleVoice = "K1001"
                }
            }
        },
        {
            role = 30002,
            say = "story_801015_078",
            commends = {
                {
                    role = 10041,
                    roleVoice = "K1002"
                }
            }
        },
        {
            role = 30002,
            say = "story_801015_079",
            commends = {
                {
                    role = 10041,
                    roleVoice = "K1003"
                }
            }
        },
        {
            commends = {
                {
                    move = "center_down",
                    time = 0.3,
                    role = 30002
                },
                {
                    fadeOut = 0.3,
                    role = 30002
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 3000201,
                    fadePos = "center_down",
                    state = "however"
                },
                {
                    move = "center",
                    role = 3000201,
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801015_080"
        },
        {
            role = 0,
            say = "story_801015_081"
        },
        {
            jump = "Story_082"
        }
    },
    Story_082 = {
        {
            commends = {
                {
                    sayDisplay =false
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
                    color = { 0, 0, 0, 1 },
                    layer = "forward",
                    time = 2
                },
                {
                    delay = 3
                },
                {
                    setSayDialog = "CGSayDialog"
                },
                {
                    scene = "cg_8010_10_2",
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
        },
        {
            role = 30002,
            say = "story_801015_082",
            commends = {
                {
                    role = 10041,
                    roleVoice = "K1004"
                },
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 30002,
            say = "story_801015_083",
            commends = {
                {
                    role = 10041,
                    roleVoice = "K1005"
                }
            }
        },
        {
            commends = {
                {
                    scene = "cg_8010_10",
                    time = 0
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            role = 30002,
            say = "story_801015_084",
            commends = {
                {
                    role = 10041,
                    roleVoice = "K1006"
                }
            }
        },
        {
            role = 0,
            say = "story_801015_085"
        },
        {
            role = 0,
            say = "story_801015_086"
        },
        {
            role = 0,
            say = "story_801015_087"
        },
        {
            role = 0,
            say = "story_801015_088"
        },
        {
            role = 0,
            say = "story_801015_089"
        },
        {
            role = 0,
            say = "story_801015_090"
        },
        -- 结束，分支进入801016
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
                    scene = "",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        }
    }
}
