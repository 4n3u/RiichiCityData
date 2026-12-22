return {
    title = "story_801014_title",
    desc = "story_801014_desc",
    chapter_id = "801014",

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
            scale = {x = 1,y = 1},
            offset = {x = -30, y = 0},
            custom = "3rd_monster_4"
        },
        -- 女怨灵
        [30007] = {
            role_id = 30007,
            name = "story_role_name_801004",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 30, y = -20 },
            custom = "3rd_monster_1"
        },
        -- 女路人
        [30009] = {
            role_id = 30009,
            name = "story_role_name_801006",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 40, y = -100 },
            custom = "3rd_npc_3"
        },
        -- 男怨灵
        [30011] = {
            role_id = 30011,
            name = "story_role_name_801004",
            sex = 2,
            scale = { x = 1, y = 1 },
            offset = { x = 10, y = 0 },
            custom = "3rd_monster_2"
        },
        -- 惊恐的路人A
        [30012] = {
            role_id = 30012,
            name = "story_role_name_801008",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 40, y = -100},
            custom = "3rd_npc_3"
        },
        -- 惊恐的路人B
        [30013] = {
            role_id = 30013,
            name = "story_role_name_801009",
            sex = 2,
            scale = { x = 1.1, y = 1.1 },
            offset = { x = 0, y = -100 },
            custom = "3rd_npc_4"
        },
        [30014] = {
            role_id = 30014,
            name = "story_role_name_801010",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -50, y = 0},
            custom = "3rd_monster_3"
        },
        [3001401] = {
            role_id = 30014,
            name = "story_role_name_801010",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -50, y = 0},
            custom = "3rd_monster_3"
        },
        [3001402] = {
            role_id = 30014,
            name = "story_role_name_801010",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -50, y = 0},
            custom = "3rd_monster_3"
        },
        -- 戒指盒
        [40003] = {
            role_id = 40003,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 0, y = 0},
            custom = "3rd_item_3"
        },
        -- 戒指盒
        [40004] = {
            role_id = 40004,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 0, y = 0},
            custom = "3rd_item_4"
        },
        -- 标本盒
        [40006] = {
            role_id = 40006,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 0, y = 0},
            custom = "3rd_item_6"
        },
        -- 标本盒-白子
        [40007] = {
            role_id = 40007,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 0, y = 0},
            custom = "3rd_item_7"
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
                    bgm = "bgm_xmas_vocal",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801014_001",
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
            say = "story_801014_002"
        },
        {
            role = 0,
            say = "story_801014_003"
        },
        {
            role = 30001,
            say = "story_801014_004",
            commends = {
                {
                    role = 10041,
                    roleVoice = "6009_white"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801014_005",
                    jump = "Story_006"
                }
            }
        }
    },
    Story_006 = {
        {
            commends = {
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
            say = "story_801014_006"
        },
        {
            role = 30001,
            say = "story_801014_007"
        },
        {
            role = 30001,
            say = "story_801014_008",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801014_009",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801014_010",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801014_011",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801014_012"
        },
        {
            role = 0,
            say = "story_801014_013"
        },
        {
            role = 0,
            say = "story_801014_014"
        },
        {
            role = 30001,
            say = "story_801014_015"
        },
        {
            role = 30001,
            say = "story_801014_016"
        },
        {
            role = 30001,
            say = "story_801014_017",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801014_018_1_1",
                    jump = "Story_018_1_2"
                },
                {
                    text = "story_801014_018_2_1",
                    jump = "Story_018_2_2"
                }
            }
        }
    },
    Story_018_1_2 = {
        {
            role = 30001,
            say = "story_801014_018_1_2",
            state = "shy",
            bubble = "shy",
            commends = {
                {
                    soundEffect = "se_bubble_shy"
                }
            }
        },
        {
            role = 30001,
            say = "story_801014_018_1_3",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801014_018_1_4"
        },
        {
            jump = "Story_019"
        }
    },
    Story_018_2_2 = {
        {
            role = 30001,
            say = "story_801014_018_2_2",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801014_018_2_3",
            state = "shy",
            bubble = "shy",
            commends = {
                {
                    soundEffect = "se_bubble_shy"
                }
            }
        },
        {
            role = 30001,
            say = "story_801014_018_2_4",
            state = "smile"
        },
        {
            jump = "Story_019"
        }
    },
    Story_019 = {
        {
            role = 30001,
            say = "story_801014_019"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 40006,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_801014_020",
            gray = "none"
        },
        {
            role = 30001,
            say = "story_801014_021",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_801014_022_1_1",
                    jump = "Story_022_1_2"
                },
                {
                    text = "story_801014_022_2_1",
                    jump = "Story_022_2_2"
                }
            }
        }
    },
    Story_022_1_2 = {
        {
            role = 30001,
            say = "story_801014_022_1_2",
            state = "however",
            gray = "none"
        },
        {
            jump = "Story_023"
        }
    },
    Story_022_2_2 = {
        {
            role = 30001,
            say = "story_801014_022_2_2",
            state = "however",
            gray = "none"
        },
        {
            jump = "Story_023"
        }
    },
    Story_023 = {
        {
            role = 30001,
            say = "story_801014_023",
            state = "smile",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_801014_024",
                    jump = "Story_025"
                }
            }
        }
    },
    Story_025 = {
        {
            commends = {
                {
                    soundEffect = "se_maintenance"
                },
                {
                    fadeOut = 0.3,
                    role = 40006
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 40007,
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801014_025",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801014_026",
            gray = "none"
        },
        {
            role = 30001,
            say = "story_801014_027",
            state = "smile",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40007,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "center",
                    state = "smile"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30001,
            say = "story_801014_028"
        },
        {
            role = 30001,
            say = "story_801014_029",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801014_030",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801014_031",
                    jump = "Story_032"
                }
            }
        }
    },
    Story_032 = {
        {
            role = 30001,
            say = "story_801014_032",
            state = "happy",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 40003,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801014_033",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40003,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30001,
            say = "story_801014_034",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801014_035",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801014_036",
                    jump = "Story_037"
                }
            }
        }
    },
    Story_037 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 40004,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801014_037",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40004,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "center",
                    state = "however"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30001,
            say = "story_801014_038",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801014_039",
            state = "shy",
        },
        {
            role = 30001,
            say = "story_801014_040"
        },
        {
            role = 30001,
            say = "story_801014_041"
        },
        {
            role = 0,
            say = "story_801014_042"
        },
        {
            menu = {
                {
                    text = "story_801014_043",
                    jump = "Story_044"
                }
            }
        }
    },
    Story_044 = {
        {
            role = 0,
            say = "story_801014_044"
        },
        {
            role = 30001,
            say = "story_801014_045",
            state = "shy"
        },
        {
            role = 30001,
            say = "story_801014_046",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801014_047",
            state = "SHANGXIN"
        },
        {
            menu = {
                {
                    text = "story_801014_048",
                    jump = "Story_049"
                }
            }
        }
    },
    Story_049 = {
        {
            role = 30001,
            say = "story_801014_049",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801014_050",
            state = "shy"
        },
        {
            role = 30001,
            say = "story_801014_051"
        },
        {
            role = 30001,
            say = "story_801014_052"
        },
        {
            commends = {
                {
                    filter = "white",
                    color = {255,255,255,1},
                    time = 1.5,
                    layer = "forward"
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2
                },
                {
                    scene = "cg_8010_7",
                    time = 0
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            time = 0,
                            focal = 1.2
                        },
                    }
                },
                {
                    delay = 0.5
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            time = 5,
                            focal = 1
                        }
                    }
                },
                {
                    filter = "",
                    time = 5
                },
                {
                    delay = 6
                }
            }
        },
        {
            role = 30001,
            say = "story_801014_053",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 0,
            say = "story_801014_054"
        },
        {
            menu = {
                {
                    text = "story_801014_055",
                    jump = "Story_056"
                }
            }
        }
    },
    Story_056 = {
        {
            role = 0,
            say = "story_801014_056"
        },
        {
            role = 30001,
            say = "story_801014_057"
        },
        {
            role = 0,
            say = "story_801014_058"
        },
        {
            role = 0,
            say = "story_801014_059"
        },
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    soundEffect = "se_vocal_scream"
                },
                {
                    scene = "bg_xmas_night",
                    transition = "blur",
                    time = 1
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 4
                },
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
            role = 0,
            say = "story_801014_060"
        },
        {
            role = 0,
            say = "story_801014_061"
        },
        {
            role = 0,
            say = "story_801014_062"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 30002,
                    fadePos = "right_1",
                    state = "SHAREN"
                },
                {
                    move = "left_1",
                    role = 30001,
                    time = 0.5
                },
                {
                    delay  = 0.7
                }
            }
        },
        {
            role = 30002,
            say = "story_801014_063"
        },
        {
            menu = {
                {
                    text = "story_801014_064",
                    jump = "Story_065"
                }
            }
        }
    },
    Story_065 = {
        {
            role = 30002,
            say = "story_801014_065",
            commends = {
                {
                    roleVoice = "6009",
                    role = 10041
                }
            }
        },
        {
            role = 30001,
            say = "story_801014_066"
        },
        {
            role = 0,
            say = "story_801014_067"
        },
        {
            role = 30001,
            say = "story_801014_068",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801014_069"
        },
        {
            commends = {
                {
                    move = "center",
                    role = 30001,
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801014_070"
        },
        {
            role = 0,
            say = "story_801014_071"
        },
        {
            menu = {
                {
                    text = "story_801014_072",
                    jump = "Story_073"
                }
            }
        }
    },
    Story_073 = {
        {
            role = 30001,
            say = "story_801014_073"
        },
        {
            commends = {
                {
                    filter = "white",
                    color = {128,0,0,1},
                    layer = "forward",
                    time = 0.3
                },
                {
                    soundEffect = "se_sword_4"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    role = 30001,
                    state = "however"
                },
                {
                    action = "shake",
                    time = 0.3,
                    count = 10,
                    role = 30001
                },
                {
                    delay = 0.3
                },
            }
        },
        {
            role = 30001,
            say = "story_801014_074"
        },
        {
            role = 30001,
            say = "story_801014_075",
            state = "SHANGXIN"
        },
        {
            role = 0,
            say = "story_801014_076"
        },
        {
            role = 0,
            say = "story_801014_077"
        },
        {
            role = 30001,
            say = "story_801014_078",
            commends = {
                {
                    soundEffect = "se_hit"
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 30001,
                },
                {
                    filter = "",
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30002,
            say = "story_801014_079"
        },
        {
            menu = {
                {
                    text = "story_801014_080",
                    jump = "Story_081"
                }
            }
        }
    },
    Story_081 = {
        {
            commends = {
                {
                    move = "center",
                    role = 30002,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30002,
            say = "story_801014_081"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30012,
                    fadePos = "left_4"
                },
                {
                    fadeIn = 0,
                    role = 30013,
                    fadePos = "right_4"
                },
                {
                    move = "left_2",
                    time = 0.5,
                    role = 30012
                },
                {
                    move = "right_2",
                    time = 0.5,
                    role = 30013
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30012,
            say = "story_801014_082"
        },
        {
            role = 30013,
            say = "story_801014_083"
        },
        {
            role = 30002,
            say = "story_801014_084",
        },
        {
            commends = {
                {
                    filter = "white",
                    color = {255,255,255,1},
                    layer = "forward",
                    time = 0.3
                },
                {
                    soundEffect = "se_sword_2"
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
                    role = 30012,
                    time = 0.3,
                    count = 10
                },
                {
                    action = "shake",
                    role = 30013,
                    time = 0.3,
                    count = 10
                },
                {
                    fadeOut = 0.3,
                    role = 30012
                },
                {
                    fadeOut = 0.3,
                    role = 30013
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801014_085"
        },
        {
            role = 0,
            say = "story_801014_086"
        },
        {
            role = 0,
            say = "story_801014_087"
        },
        {
            menu = {
                {
                    text = "story_801014_088",
                    jump = "Story_089"
                }
            }
        }
    },
    Story_089 = {
        {
            role = 30002,
            say = "story_801014_089"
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
                    state = "angry"
                },
                {
                    move = "center",
                    role = 3000201,
                    time = 0.3
                },
                {
                    soundEffect = "se_sword_4"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801014_090"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 3000201
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 30012,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                },
                {
                    action = "shake",
                    role = 30012,
                    time = 0.3,
                    count = 20
                },
                {
                    fadeOut = 0.3,
                    role = 30012,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 30014,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30014,
            say = "story_801014_091"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30014,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 30002,
                    fadePos = "center"
                },
                {
                    bgm = "bgm_question",
                    time = 2
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30002,
            say = "story_801014_092"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30002,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 30014,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.5,
                    role = 30012,
                    fadePos = "left_2"
                },
                {
                    fadeIn = 0.5,
                    role = 30013,
                    fadePos = "right_2"
                },
                {
                    delay = 0.5
                },
                {
                    action = "shake",
                    role = 30012,
                    time = 0.3,
                    count = 20
                },
                {
                    action = "shake",
                    role = 30013,
                    time = 0.3,
                    count = 20
                },
                {
                    delay = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 30012
                },
                {
                    fadeOut = 0.3,
                    role = 30013
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 3001401,
                    fadePos = "left_2"
                },
                {
                    fadeIn = 0.3,
                    role = 3001402,
                    fadePos = "right_2"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 30014,
            say = "story_801014_093",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_801014_094",
                    jump = "Story_095"
                }
            }
        }
    },
    Story_095 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30014,
                },
                {
                    fadeOut = 0.3,
                    role = 3001401,
                },
                {
                    fadeOut = 0.3,
                    role = 3001402,
                },
                {
                    delay = 0.3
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
            say = "story_801014_095"
        },
        {
            role = 30002,
            say = "story_801014_096"
        },
        {
            role = 30002,
            say = "story_801014_097"
        },
        {
            role = 0,
            say = "story_801014_098"
        },
        -- 结束，进入对战，分支进入801015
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
                    role = 30002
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