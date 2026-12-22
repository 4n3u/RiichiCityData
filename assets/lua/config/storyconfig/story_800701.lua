return {
    title = "story_800701_title",
    desc = "story_800701_desc",
    chapter_id = "800701",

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
        -- 小仓奏
        [10021] = {
            role_id = 10021,
            skin_id = 1002106,
            name = "role_name_10021",
            sex = 1,
            scale = {x = 0.9,y = 0.9},
            offset = {x = -100, y = -45}
        },
        -- 不破真昼
        [10022] = {
            role_id = 10022,
            skin_id = 1002204,
            name = "role_name_10022",
            sex = 1,
            scale = {x = 0.9,y = 0.9},
            offset = {x = -120, y = -75}
        },
        -- 艾尔茜
        [10034] = {
            role_id = 10034,
            skin_id = 1003403,
            name = "role_name_10034",
            sex = 1,
            scale = {x = 0.85,y = 0.85},
            offset = {x = -50, y = -20}
        },
        -- 如月
        [10035] = {
            role_id = 10035,
            skin_id = 1003503,
            name = "role_name_10035",
            sex = 1,
            scale = {x = 0.95,y = 0.95},
            offset = {x = -100, y = -40}
        },
        -- 如月
        [1003501] = {
            role_id = 10035,
            skin_id = 1003503,
            name = "role_name_10035",
            sex = 1,
            scale = {x = 2,y = 2},
            offset = {x = -160, y = 100}
        },
        -- 小仓奏
        [1002101] = {
            role_id = 10021,
            skin_id = 1002106,
            name = "role_name_10021",
            sex = 1,
            scale = {x = 1.2,y = 1.2},
            offset = {x = 30, y = -75}
        },
        -- 小仓奏
        [1002102] = {
            role_id = 10021,
            skin_id = 1002106,
            name = "role_name_10021",
            sex = 1,
            scale = {x = 2,y = 2},
            offset = {x = 30, y = 150}
        },
        -- 不破真昼
        [1002201] = {
            role_id = 10022,
            skin_id = 1002204,
            name = "role_name_10022",
            sex = 1,
            scale = {x = 1.2,y = 1.2},
            offset = {x = -210, y = -125}
        },
        -- 不破真昼
        [1002202] = {
            role_id = 10022,
            skin_id = 1002204,
            name = "role_name_10022",
            sex = 1,
            scale = {x = 2,y = 2},
            offset = {x = -210, y = 100}
        },
        -- 艾尔茜
        [1003401] = {
            role_id = 1003401,
            custom = "npc_50008",
            name = "role_name_10034",
            sex = 1,
            scale = {x = 0.95, y = 0.95},
            offset = {x = -50, y = -130}
        },
        -- 艾尔茜
        [1003402] = {
            role_id = 10034,
            custom = "npc_50008",
            name = "role_name_10034",
            sex = 1,
            scale = {x = 1.2, y = 1.2},
            offset = {x = -20, y = -170}
        },
        -- 艾尔茜
        [1003403] = {
            role_id = 10034,
            custom = "npc_50008",
            name = "role_name_10034",
            sex = 1,
            scale = {x = 2, y = 2},
            offset = {x = 60, y = 50}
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
                    scene = "bg_summer_beach",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    bgm = "bgm_summer_beach",
                    time = 2
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10021,
            say = "story_800701_001",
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
            role = 10021,
            say = "story_800701_002"
        },
        {
            menu = {
                {
                    text = "story_800701_003_1_001",
                    jump = "Story_003_1"
                },
                {
                    text = "story_800701_003_2_001",
                    jump = "Story_003_2"
                },
            }
        }
    },
    Story_003_1 = {
        {
            role = 10021,
            say = "story_800701_003_1_002",
            state = "smile"
        },
        {
            role = 10021,
            say = "story_800701_003_1_003",
            state = "shy",
            commends = {
                {
                    action = "jump",
                    role = 10021,
                    count = 1,
                    time = 0.5
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10021,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1002101,
                    fadePos = "center",
                    state = "shy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_800701_003_1_004",
        },
        {
            jump = "Story_004"
        }
    },
    Story_003_2 = {
        {
            role = 10021,
            say = "story_800701_003_2_002",
            state = "however"
        },
        {
            role = 10021,
            say = "story_800701_003_2_003",
            bubble = "shock",
            commends = {
                {
                    action = "jump",
                    role = 10021,
                    count = 1,
                    time = 0.5
                }
            }
        },
        {
            role = 10021,
            say = "story_800701_003_2_004",
            state = "shy",
            bubble = "shy"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10021,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1002101,
                    fadePos = "center",
                    state = "shy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_800701_003_2_005",
        },
        {
            jump = "Story_004"
        }
    },
    Story_004 = {
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10022,
                    fadePos = "right_4",
                    state = "however"
                },
                {
                    move = "left_2",
                    role = 1002101,
                    time = 1
                },
                {
                    move = "right_1",
                    role = 10022,
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 10022,
            say = "story_800701_004"
        },
        {
            menu = {
                {
                    text = "story_800701_005",
                    jump = "Story_006"
                }
            }
        }
    },
    Story_006 = {
        -- 真昼洗面奶
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10022
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1002201,
                    fadePos = "right_2",
                    state = "angry"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_800701_006",
        },
        {
            role = 1002201,
            say = "story_800701_007"
        },
        {
            menu = {
                {
                    text = "story_800701_008_1_001",
                    jump = "Story_008_1"
                },
                {
                    text = "story_800701_008_2_001",
                    jump = "Story_008_2"
                }
            }
        }
    },
    Story_008_1 = {
        {
            role = 1002101,
            say = "story_800701_008_1_002",
            state = "however"
        },
        {
            role = 1002201,
            say = "story_800701_008_1_003",
            state = "normal"
        },
        {
            role = 1002201,
            say = "story_800701_008_1_004",
            state = "smile"
        },
        {
            role = 1002101,
            say = "story_800701_008_1_005"
        },
        {
            role = 1002201,
            say = "story_800701_008_1_006",
            state = "normal",
        },
        {
            role = 1002101,
            say = "story_800701_008_1_007",
            state = "shy",
            commends = {
                {
                    action = "shake",
                    role = 1002101,
                    time = 0.3,
                    count = 5
                }
            }
        },
        {
            role = 1002201,
            say = "story_800701_008_1_008",
            state = "angry"
        },
        {
            role = 1002101,
            say = "story_800701_008_1_009",
        },
        {
            jump = "Story_009"
        }
    },
    Story_008_2 = {
        {
            role = 1002201,
            say = "story_800701_008_2_002",
            state = "angry"
        },
        {
            role = 1002101,
            say = "story_800701_008_2_003"
        },
        {
            role = 1002101,
            say = "story_800701_008_2_004",
            state = "smile"
        },
        {
            role = 1002201,
            say = "story_800701_008_2_005",
            state = "normal",
        },
        {
            role = 1002101,
            say = "story_800701_008_2_006",
            state = "smile",
            commends = {
                {
                    action = "shake",
                    role = 1002101,
                    time = 0.3,
                    count = 10
                },
                {
                    cameraShake = true,
                    time = 1,
                    count = 5
                }
            }
        },
        {
            role = 1002201,
            say = "story_800701_008_2_007",
            state = "angry",
            commends = {
                {
                    action = "shake",
                    role = 1002201,
                    time = 0.3,
                    count = 10
                },
                {
                    cameraShake = true,
                    time = 1,
                    count = 5
                }
            }
        },
        {
            role = 0,
            say = "story_800701_008_2_008"
        },
        {
            jump = "Story_009"
        }
    },
    Story_009 = {
        {
            role = 10034,
            say = "story_800701_009",
        },
        {
            role = 10034,
            say = "story_800701_010"
        },
        {
            role = 1002101,
            say = "story_800701_011"
        },
        -- 艾尔茜运镜
        {
            role = 1002101,
            say = "story_800701_012"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1002101
                },
                {
                    fadeOut = 0.3,
                    role = 1002201
                },
                {
                    scene = "white",
                    transition = "white",
                    time = 1.2
                },
                {
                    delay = 1.2
                },
                {
                    scene = "cg_800701_1",
                    transition = "white",
                    time = 2
                },
                {
                    shot = {
                        {
                            path = {63},
                            type = "curve",
                            time = 0,
                            focal = 1.7
                        },
                        {
                            path = {63,96},
                            type = "curve",
                            time = 4,
                            focal = 1.7
                        }
                    }
                },
                {
                    delay = 3.5
                },
                {
                    scene = "white",
                    transition = "white",
                    time = 1.2
                },
                {
                    delay = 1.2
                },
                {
                    scene = "cg_800701_1",
                    transition = "white",
                    time = 1.2
                },
                {
                    shot = {
                        {
                            path = {189},
                            type = "curve",
                            time = 0,
                            focal = 1.7
                        },
                        {
                            path = {189,156},
                            type = "curve",
                            time = 4,
                            focal = 1.7
                        }
                    }
                },
                {
                    delay = 3.5
                },
                {
                    scene = "white",
                    transition = "blur",
                    time = 1.2
                },
                {
                    delay = 1.2
                },
                {
                    scene = "cg_800701_1",
                    transition = "white",
                    time = 1.2
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            time = 0,
                            focal = 1.7
                        },
                        {
                            path = {0},
                            type = "curve",
                            time = 4,
                            focal = 1
                        }
                    }
                },
                {
                    delay = 4.5
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800701_013",
                    jump = "Story_014"
                }
            }
        }
    },
    Story_014 = {
        {
            role = 10034,
            say = "story_800701_014"
        },
        {
            commends = {
                {
                    scene = "bg_summer_beach",
                    transition = "white",
                    time = 1.5
                },
                {
                    delay = 1.5
                },
                {
                    fadeIn = 0.5,
                    role = 1003401,
                    fadePos = "center"
                },
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "left_2",
                    state = "shy"
                },
                {
                    fadeIn = 0.5,
                    role = 10022,
                    fadePos = "right_2",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10022,
            say = "story_800701_015"
        },
        {
            menu = {
                {
                    text = "story_800701_016_1_001",
                    jump = "Story_016_1"
                },
                {
                    text = "story_800701_016_2_001",
                    jump = "Story_016_2"
                }
            }
        }
    },
    Story_016_1 = {
        {
            role = 10022,
            say = "story_800701_016_1_002"
        },
        {
            role = 0,
            say = "story_800701_016_1_003",
            commends = {
                {
                    role = 10021,
                    state = "angry"
                },
                {
                    role = 10022,
                    state = "shy"
                }
            }
        },
        {
            jump = "Story_017"
        }
    },
    Story_016_2 = {
        {
            role = 10022,
            say = "story_800701_016_2_002",
            state = "angry"
        },
        {
            role = 0,
            say = "story_800701_016_2_003"
        },
        {
            jump = "Story_017"
        }
    },
    Story_017 = {
        {
            role = 10021,
            say = "story_800701_017",
            state = "shy"
        },
        {
            role = 1003401,
            say = "story_800701_018"
        },
        {
            role = 1003401,
            say = "story_800701_019"
        },
        {
            role = 1003401,
            say = "story_800701_020"
        },
        -- 艾尔茜突然靠近
        {
            role = 0,
            say = "story_800701_021",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1003401
                },
                {
                    delay = 0.3,
                },
                {
                    fadeIn = 0.5,
                    role = 1003402,
                    fadePos = "center"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800701_022",
                    jump = "Story_023"
                }
            }
        }
    },
    Story_023 = {
        {
            role = 1003402,
            say = "story_800701_023",
        },
        {
            role = 10021,
            say = "story_800701_024",
            state = "however"
        },
        {
            role = 1003402,
            say = "story_800701_025"
        },
        {
            role = 1003402,
            say = "story_800701_026"
        },
        {
            role = 10022,
            say = "story_800701_027",
            bubble = "say"
        },
        {
            role = 10022,
            say = "story_800701_028",
            state = "angry"
        },
        {
            role = 10021,
            say = "story_800701_029",
            state = "however",
        },
        {
            role = 10021,
            say = "story_800701_030",
            state = "shy",
            bubble = "shy"
        },
        {
            menu = {
                {
                    text = "story_800701_031",
                    jump = "Story_032"
                }
            }
        }
    },
    Story_032 = {
        {
            role = 10022,
            say = "story_800701_032",
        },
        {
            role = 10021,
            say = "story_800701_033",
            commends = {
                {
                    action = "jump",
                    role = 10021,
                    time = 0.5,
                    count = 1
                },
                {
                    role = 10022,
                    state = "angry"
                }
            }
        },
        {
            role = 10021,
            say = "story_800701_034",
            state = "happy"
        },
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 1003402
                },
                {
                    fadeOut = 0.5,
                    role = 10021
                },
                {
                    fadeOut = 0.5,
                    role = 10022
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.5,
                    role = 10035,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                },
            }
        },
        {
            role = 10035,
            say = "story_800701_035"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10035
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10022,
                    fadePos = "left_1",
                    state = "angry"
                },
                {
                    fadeIn = 0.5,
                    role = 1003401,
                    fadePos = "right_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10022,
            say = "story_800701_036",
            state = "normal"

        },
        {
            role = 1003401,
            say = "story_800701_037"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1003401
                },
                {
                    fadeOut = 0.3,
                    role = 10022
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10035,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "left_2"
                },
                {
                    fadeIn = 0.5,
                    role = 10022,
                    fadePos = "right_2"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10035,
            say = "story_800701_038"
        },
        {
            role = 10021,
            say = "story_800701_039",
            state = "smile"
        },
        {
            role = 10035,
            say = "story_800701_040"
        },
        {
            role = 10022,
            say = "story_800701_041",
            state = "however"
        },
        {
            role = 10021,
            say = "story_800701_042",
            state = "shy"
        },
        {
            role = 10035,
            say = "story_800701_043",
            bubble = "doubt",
            state = "however"
        },
        {
            role = 10022,
            say = "story_800701_044"
        },
        {
            role = 10035,
            say = "story_800701_045"
        },
        {
            role = 0,
            say = "story_800701_046",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10035
                },
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    fadeOut = 0.3,
                    role = 10022
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 1002102,
                    fadePos = "left_1",
                },
                {
                    delay = 0.3
                },
                {
                    move = "center",
                    role = 1002102,
                    time = 3
                },
                {
                    delay = 3
                },
                {
                    fadeOut = 0.3,
                    role = 1002102
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 1002202,
                    fadePos = "right_1"
                },
                {
                    delay = 0.3
                },
                {
                    move = "center",
                    role = 1002202,
                    time = 3
                },
                {
                    delay = 3
                },
                {
                    fadeOut = 0.3,
                    role = 1002202
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 1003403,
                    fadePos = "left_1"
                },
                {
                    delay = 0.3
                },
                {
                    move = "center",
                    role = 1003403,
                    time = 3
                },
                {
                    delay = 3
                },
                {
                    fadeOut = 0.3,
                    role = 1003403
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 1003501,
                    fadePos = "right_1"
                },
                {
                    delay = 0.3
                },
                {
                    move = "center",
                    role = 1003501,
                    time = 3
                },
                {
                    delay = 3
                },
                {
                    fadeOut = 0.3,
                    role = 1003501
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10035,
                    fadePos = "center",
                    state = "shy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10035,
            say = "story_800701_047"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10035
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "left_2"
                },
                {
                    fadeIn = 0.5,
                    role = 10022,
                    fadePos = "right_2"
                },
                {
                    fadeIn = 0.5,
                    role = 1003401,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10021,
            say = "story_800701_048",
            state = "smile"
        },
        {
            role = 10022,
            say = "story_800701_049",
            state = "smile"
        },
        {
            role = 1003401,
            say = "story_800701_050"
        },
        {
            menu = {
                {
                    text = "story_800701_051_1_001",
                    jump = "Story_051_1"
                },
                {
                    text = "story_800701_051_2_001",
                    jump = "Story_051_2"
                },
            }
        }
    },
    Story_051_1 = {
        {
            role = 10021,
            say = "story_800701_051_1_002"
        },
        {
            jump = "Story_052"
        }
    },
    Story_051_2 = {
        {
            role = 1003401,
            say = "story_800701_051_2_002"
        },
        {
            jump = "Story_052"
        }
    },
    Story_052 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1003401
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10035,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10035,
            say = "story_800701_052",
            state = "however"
        },
        {
            role = 10021,
            say = "story_800701_053",
            state = "however"
        },
        {
            role = 10035,
            say = "story_800701_054",
            bubble = "hubbub"
        },
        {
            role = 10034,
            say = "story_800701_055"
        },
        {
            role = 10034,
            say = "story_800701_056"
        },
        {
            menu = {
                {
                    text = "story_800701_057",
                    jump = "Story_058"
                }
            }
        }
    },
    Story_058 = {
        {
            role = 10022,
            say = "story_800701_058",
            state = "smile"
        },
        {
            role = 10021,
            say = "story_800701_059",
            state = "happy"
        },
        {
            role = 10035,
            say = "story_800701_060",
            state = "smile"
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
                    role = 10021
                },
                {
                    fadeOut = 0.3,
                    role = 10022
                },
                {
                    fadeOut = 0.3,
                    role = 10035
                },
                {
                    scene = "",
                    transition = "black",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        }
    }
}