return {
    title = "story_801002_title",
    desc = "story_801002_desc",
    chapter_id = "801002",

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
        -- 森流歌
        [10040] = {
            role_id = 10040,
            name = "role_name_10040",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 0, y = 0}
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
        [3000101] = {
            role_id = 30001,
            name = "role_name_10041_1",
            sex = 1,
            scale = {x = 1.8,y = 1.8},
            offset = {x = 0, y = -900},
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
        -- 广播
        [30003] = {
            role_id = 0,
            sex = 1,
            name = "story_role_name_300104"
        },
        -- 一色清美
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 0.85, y = 0.85},
            offset = {x = -110, y = -50}
        },
        -- 三宅
        [10002] = {
            role_id = 10002,
            name = "role_name_10002",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -140, y = -100}
        },
        -- 圣物
        [40002] = {
            role_id = 40002,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 0, y = 0},
            custom = "3rd_item_2"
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
                    bgm = "bgm_matsuri_vocal",
                    time = 2
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_8010_2",
                    transition = "blur",
                    time = 2
                },
                {
                    skipTo = "Story_SkipTo"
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
                    role = 10001,
                    fadePos = "left_1",
                    state = "smile"
                },
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "right_1",
                    state = "smile"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10002,
            say = "story_801002_001",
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
            role = 10002,
            say = "story_801002_002",
            state = "happy"
        },
        {
            role = 10001,
            say = "story_801002_003",
            state = "happy"
        },
        {
            role = 10002,
            say = "story_801002_004",
            state = "smile"
        },
        -- err:应该是惊讶
        {
            role = 10002,
            say = "story_801002_005",
            state = "happy",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 10001,
            say = "story_801002_006",
            state = "YANSU"
        },
        {
            role = 10001,
            say = "story_801002_007",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801002_008",
                    jump = "Story_009"
                }
            }
        }
    },
    Story_009 = {
        {
            role = 30002,
            say = "story_801002_009",
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30002,
                    fadePos = "center_down"
                },
                {
                    move = "left_2",
                    role = 10001,
                    time = 0.3
                },
                {
                    move = "right_2",
                    role = 10002,
                    time = 0.3
                },
                {
                    move = "center",
                    role = 30002,
                    time = 0.3
                },
                {
                    role = 10001,
                    state = "YANSU"
                },
                {
                    role = 10002,
                    state = "however"
                }
            }
        },
        {
            role = 10001,
            say = "story_801002_010",
            state = "YANSU",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 30002,
            say = "story_801002_011"
        },
        {
            role = 10002,
            say = "story_801002_012",
            state = "however",
            commends = {
                {
                    action = "shake",
                    role = 10002,
                    count = 10,
                    time = 0.3
                }
            }
        },
        {
            role = 30002,
            say = "story_801002_013",
            state = "however",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 10002,
            say = "story_801002_014",
            fontSize = 48,
            state = "happy"
        },
        {
            role = 10002,
            say = "story_801002_015",
            state = "happy"
        },
        {
            role = 10002,
            say = "story_801002_016",
            fontSize = 48
        },
        {
            role = 30002,
            say = "story_801002_017",
            fontSize = 36
        },
        {
            role = 10002,
            say = "story_801002_018",
            state = "happy",
            fontSize = 48,
            commends = {
                {
                    action = "jump",
                    role = 10002,
                    time = 0.3,
                    count = 1
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    fadeOut = 0.3,
                    role = 10002,
                },
                {
                    fadeOut = 0.3,
                    role = 30002,
                },
                {
                    delay = 0.3
                },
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
            say = "story_801002_019A",
            fontSize = 36,
        },
        {
            role = 30001,
            say = "story_801002_019B",
            connect = true
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001,
                },
                {
                    fadeIn = 0.5,
                    role = 30002,
                    fadePos = "center",
                    state = "however"
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_2",
                    state = "YANSU"
                },
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "right_2",
                    state = "however"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10002,
            say = "story_801002_020"
        },
        {
            role = 30002,
            say = "story_801002_021"
        },
        {
            role = 10001,
            say = "story_801002_022",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_801002_023A"
        },
        {
            role = 10001,
            say = "story_801002_023B",
            connect = true
        },
        {
            role = 10001,
            say = "story_801002_024",
            state = "YANSU",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    fadeOut = 0.3,
                    role = 10002,
                },
                {
                    fadeOut = 0.3,
                    role = 30002,
                },
                {
                    delay = 0.3
                },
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
            say = "story_801002_025"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001,
                },
                {
                    fadeIn = 0.5,
                    role = 30002,
                    fadePos = "center",
                    state = "however"
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_2",
                    state = "YANSU"
                },
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "right_2",
                    state = "however"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_801002_026"
        },
        {
            role = 10002,
            say = "story_801002_027",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_801002_028",
                    jump = "Story_030"
                },
                {
                    text = "story_801002_029",
                    jump = "Story_030"
                },
            }
        }
    },
    Story_030 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    fadeOut = 0.3,
                    role = 10002,
                },
                {
                    fadeOut = 0.3,
                    role = 30002,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 30001,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_030"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001,
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_1",
                    state = "YANSU"
                },
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "right_1",
                    state = "angry"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10002,
            say = "story_801002_031"
        },
        {
            role = 10001,
            say = "story_801002_032",
        },
        {
            role = 10002,
            say = "story_801002_033",
            state = "however"
        },
        {
            role = 10001,
            say = "story_801002_034",
            state = "smile"
        },
        {
            role = 10002,
            say = "story_801002_035",
            bubble = "sweat",
            commends  ={
                {
                    soundEffect = "se_bubble_sweat"
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    fadeOut = 0.3,
                    role = 10002,
                },
                {
                    fadeIn = 0.5,
                    role = 30001,
                    fadePos = "left_1",
                    state = "smile"
                },
                {
                    fadeIn = 0.5,
                    role = 30002,
                    fadePos = "right_1",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_036"
        },
        {
            role = 30002,
            say = "story_801002_037"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001,
                },
                {
                    fadeOut = 0.3,
                    role = 30002,
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_1",
                    state = "YANSU"
                },
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "right_1",
                    state = "happy"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10002,
            say = "story_801002_038"
        },
        {
            role = 10001,
            say = "story_801002_039",
            commends = {
                {
                    action = "shake",
                    role = 10001,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 10001,
            say = "story_801002_040A"
        },
        {
            role = 10001,
            say = "story_801002_040B",
            connect = true
        },
        {
            menu = {
                {
                    text = "story_801002_041",
                    jump = "Story_042"
                }
            }
        }
    },
    Story_042 = {
        {
            role = 10001,
            say = "story_801002_042",
            state = "smile"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 10002,
                    time = 0.3
                },
                {
                    move = "right_4",
                    role = 10001,
                    time = 0.5
                },
                {
                    delay = 0.5
                },
                {
                    fadeOut = 0,
                    role = 10001
                },
                {
                    fadeOut = 0,
                    role = 10002
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801002_043"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 30001,
                    fadePos = "left_1",
                    state = "smile"
                },
                {
                    fadeIn = 0.5,
                    role = 30002,
                    fadePos = "right_1",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_044"
        },
        {
            role = 30001,
            say = "story_801002_045"
        },
        {
            menu = {
                {
                    text = "story_801002_046",
                    jump = "Story_048"
                },
                {
                    text = "story_801002_047",
                    jump = "Story_048"
                }
            }
        }
    },
    Story_048 = {
        {
            role = 30002,
            say = "story_801002_048"
        },
        {
            role = 30001,
            say = "story_801002_049",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_801002_050",
                    jump = "Story_051"
                }
            }
        }
    },
    Story_051 = {
        {
            role = 30001,
            say = "story_801002_051A",
            state = "smile",
        },
        {
            role = 30001,
            say = "story_801002_051B",
            state = "smile",
            connect = true
        },
        {
            role = 30002,
            say = "story_801002_052",
            state = "however"
        },
        {
            role = 30002,
            say = "story_801002_053"
        },
        {
            menu = {
                {
                    text = "story_801002_054",
                    jump = "Story_055"
                }
            }
        }
    },
    Story_055 = {
        {
            role = 30001,
            say = "story_801002_055",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801002_056",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801002_057"
        },
        {
            menu = {
                {
                    text = "story_801002_058",
                    jump = "Story_059"
                }
            }
        }
    },
    Story_059 = {
        {
            role = 30002,
            say = "story_801002_059",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801002_060"
        },
        {
            menu = {
                {
                    text = "story_801002_061",
                    jump = "Story_062"
                }
            }
        }
    },
    Story_062 = {
        {
            role = 30001,
            say = "story_801002_062",
            state = "angry"
        },
        {
            role = 30002,
            say = "story_801002_063",
        },
        {
            role = 30001,
            say = "story_801002_064"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001,
                },
                {
                    fadeOut = 0.3,
                    role = 30002
                },
                {
                    delay = 0.3
                },
                -- 圣物
                {
                    fadeIn = 0.5,
                    role = 40002,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_065",
            gray = "none"
        },
        {
            role = 30001,
            say = "story_801002_066",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40002
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 30001,
                    fadePos = "left_1",
                    state = "smile"
                },
                {
                    fadeIn = 0.5,
                    role = 30002,
                    fadePos = "right_1",
                    state = "smile"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_067",
        },
        {
            role = 30002,
            say = "story_801002_068"
        },
        {
            menu = {
                {
                    text = "story_801002_069",
                    jump = "Story_070"
                }
            }
        }
    },
    Story_070 = {
        {
            role = 30001,
            say = "story_801002_070"
        },
        {
            role = 30003,
            say = "story_801002_071"
        },
        {
            role = 30003,
            say = "story_801002_072"
        },
        {
            role = 30002,
            say = "story_801002_073",
            state = "however",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                },
                {
                    action = "shake",
                    role = 30002,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_074",
            state = "smile"
        },
        {
            role = 30002,
            say = "story_801002_075",
            commends = {
                {
                    move = "right_2",
                    role = 30002,
                    time = 0.5
                },
                {
                    delay = 1
                },
                {
                    move = "left_2",
                    role = 30002,
                    time = 0.8,
                },
                {
                    delay = 1.3
                },
                {
                    move = "right_1",
                    role = 30002,
                    time = 0.5
                },
                {
                    delay = 1
                },
                {
                    action = "jump",
                    role = 30002,
                    time = 0.3,
                    count = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 30002,
            say = "story_801002_076"
        },
        {
            commends = {
                {
                    move = "center",
                    role = 30001,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_077"
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 30001,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30002,
            say = "story_801002_078",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_079"
        },
        {
            role = 30001,
            say = "story_801002_080",
            state = "happy",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        {
            role = 30002,
            say = "story_801002_081",
            state = "angry"
        },
        {
            commends = {
                {
                    move = "right_down_1",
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
                    fadePos = "right_down_1",
                    state = "angry"
                },
                {
                    move = "right_1",
                    role = 3000201,
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 3000201,
            say = "story_801002_082"
        },
        {
            role = 30001,
            say = "story_801002_083",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_801002_084",
                    jump = "Story_085"
                }
            }
        }
    },
    Story_085 = {
        {
            role = 30001,
            say = "story_801002_085"
        },
        {
            role = 3000202,
            say = "story_801002_086",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801002_087",
                    jump = "Story_088"
                }
            }
        }
    },
    Story_088 = {
        {
            commends = {
                {
                    move = "left_down_1",
                    time = 0.1,
                    role = 30001
                },
                {
                    fadeOut = 0.1,
                    role = 30001
                },
                {
                    delay = 0.2
                },
                {
                    fadeIn = 0.1,
                    role = 3000101,
                    fadePos = "left_down_1",
                    state = "angry"
                },
                {
                    move = "left_1",
                    role = 3000101,
                    time = 0.1
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 3000101,
            say = "story_801002_088",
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
            role = 3000101,
            say = "story_801002_089",
            bubble = "trouble",
            fontSize = 36,
            state = "SHANGXIN",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 3000101,
            say = "story_801002_090",
            state = "angry"
        },
        {
            role = 3000201,
            say = "story_801002_091",
            state = "however"
        },
        {
            role = 3000101,
            say = "story_801002_092"
        },
        {
            role = 3000201,
            say = "story_801002_093",
            state = "smile"
        },
        {
            role = 3000101,
            say = "story_801002_094",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 3000101,
            say = "story_801002_095",
            state = "angry",
            bubble = "angry",
            commends = {
                {
                    soundEffect = "se_bubble_angry"
                }
            }
        },
        {
            role = 3000201,
            say = "story_801002_096",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        {
            commends = {
                {
                    move = "right_down_1",
                    time = 0.3,
                    role = 3000201
                },
                {
                    fadeOut = 0.3,
                    role = 3000201
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30002,
                    fadePos = "right_down_1",
                    state = "happy"
                },
                {
                    move = "right_1",
                    role = 30002,
                    time = 0.3
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 30002,
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    move = "center",
                    role = 3000101,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_801002_097"
        },
        {
            role = 3000101,
            say = "story_801002_098"
        },
        {
            role = 3000101,
            say = "story_801002_099",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801002_100",
                    jump = "Story_101"
                }
            }
        }
    },
    Story_101 = {
        {
            role = 3000101,
            say = "story_801002_101",
            state = "normal"
        },
        {
            role = 3000101,
            say = "story_801002_102",
            state = "smile"
        },
        {
            role = 30003,
            say = "story_801002_103"
        },
        {
            role = 3000101,
            say = "story_801002_104",
            state = "angry"
        },
        {
            role = 3000101,
            say = "story_801002_105",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 3000101,
                },
                {
                    move = "center_down",
                    role = 3000101,
                    time = 0.3
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801002_106",
                    jump = "Story_107"
                }
            }
        }
    },
    Story_107 = {
        {
            role = 30001,
            say = "story_801002_107"
        },
        {
            role = 0,
            say = "story_801002_108",
        },
        {
            menu = {
                {
                    text = "story_801002_109",
                    jump = "Story_110"
                }
            }
        }
    },
    Story_110 = {
        {
            role = 30001,
            say = "story_801002_110"
        },
        {
            role = 0,
            say = "story_801002_111",
            commends = {
                {
                    scene = "",
                    time = 1,
                    transition = "blur"
                },
                {
                    pauseBgm = true,
                    time = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_801002_112"
        },
        {
            commends = {
                {
                    setSayDialog = "CGSayDialog"
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801002_113",
            commends = {
                {
                    sayDisplay = true
                },
            }
        },
        -- CG运镜
        {
            commends = {
                {
                    filter = "white",
                    color = {255,255,255,1},
                    layer = "forward",
                    time = 2
                },
                {
                    delay = 2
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
                    scene = "cg_8010_3",
                    transition = "blur",
                    time = 0
                },
                {
                    delay = 0.3
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "line",
                            time = 5,
                            focal = 1
                        }
                    }
                },
                {
                    bgm = "bgm_jpStyle_emo_fireworkSE",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801002_114"
        },
        {
            role = 0,
            say = "story_801002_115"
        },
        {
            role = 0,
            say = "story_801002_116"
        },
        {
            role = 30001,
            say = "story_801002_117",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1001"
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_118",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1002"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801002_119",
                    jump = "Story_120"
                }
            }
        }
    },
    Story_SkipTo = {
        {
            commends = {
                {
                    scene = "",
                    time = 2,
                    transition = "blur"
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    setSayDialog = "CGSayDialog"
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 3
                }
            }
        },
        {
            role = 0,
            say = "story_801002_113",
            commends = {
                {
                    sayDisplay = true
                },
            }
        },
        -- CG运镜
        {
            commends = {
                {
                    filter = "white",
                    color = {255,255,255,1},
                    layer = "forward",
                    time = 2
                },
                {
                    delay = 2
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
                    scene = "cg_8010_3",
                    transition = "blur",
                    time = 0
                },
                {
                    delay = 0.3
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "line",
                            time = 5,
                            focal = 1
                        }
                    }
                },
                {
                    bgm = "bgm_jpStyle_emo_fireworkSE",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801002_114"
        },
        {
            role = 0,
            say = "story_801002_115"
        },
        {
            role = 0,
            say = "story_801002_116"
        },
        {
            role = 30001,
            say = "story_801002_117",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1001"
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_118",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1002"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801002_119",
                    jump = "Story_120"
                }
            }
        }
    },
    Story_120 = {
        {
            role = 30001,
            say = "story_801002_120",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1003"
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_121",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1004"
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_122",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1005"
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_123",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1006"
                }
            }
        },
        {
            commends = {
                {
                    filter = "white",
                    color = {255,255,255,0.7},
                    layer = "forward",
                    time = 0.5
                },
                {
                    delay = 0.7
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
            role = 0,
            say = "story_801002_124",
            commends = {
                {
                    silentRole = true
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_125",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1007"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801002_126_1_1",
                    jump = "Story_126_1"
                },
                {
                    text = "story_801002_126_2_1",
                    jump = "Story_126_2"
                },
                {
                    text = "story_801002_126_3_1",
                    jump = "Story_126_3"
                },
            }
        }
    },
    Story_126_1 = {
        {
            role = 30001,
            say = "story_801002_126_1_2",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1008"
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_126_1_3",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1009"
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_126_1_4",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1010"
                }
            }
        },
        {
            jump = "Story_127"
        },
    },
    Story_126_2 = {
        {
            role = 30001,
            say = "story_801002_126_2_2",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1011"
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_126_2_3",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1012"
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_126_2_4",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1013"
                }
            }
        },
        {
            jump = "Story_127"
        },
    },
    Story_126_3 = {
        {
            role = 30001,
            say = "story_801002_126_3_2",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1014"
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_126_3_3",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1015"
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_126_3_4",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1016"
                }
            }
        },
        {
            jump = "Story_127"
        },
    },
    Story_127 = {
        {
            role = 0,
            say = "story_801002_127",
            commends = {
                {
                    silentRole = true
                }
            }
        },
        {
            commends = {
                {
                    scene = "cg_8010_4",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_128",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1017"
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_129",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1018"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801002_130",
                    jump = "Story_131"
                }
            }
        }
    },
    Story_131 = {
        {
            role = 30001,
            say = "story_801002_131",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1019"
                }
            }
        },
        {
            role = 30001,
            say = "story_801002_132",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1020"
                },
                {
                    delay = 3.14
                }
            }
        },
        {
            commends = {
                {
                    soundEffect = "se_fireworks_1"
                },
                {
                    delay = 2.3
                },
                {
                    sayDisplay = false
                },
                {
                    filter = "white",
                    color = {255,255,255,1},
                    layer = "forward",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    scene = "cg_8010_5",
                    time = 0
                },
                {
                    delay = 1
                },
                {
                    filter = "",
                    time = 3
                },
                {
                    delay = 3.5
                }
            }
        },
        {
            role = 0,
            say = "story_801002_133",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 0,
            say = "story_801002_134"
        },
        {
            role = 0,
            say = "story_801002_135"
        },
        {
            role = 0,
            say = "story_801002_136"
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
                    scene = "",
                    transition = "black",
                    time = 2.5
                },
                {
                    delay = 3
                }
            }
        }
    },
}