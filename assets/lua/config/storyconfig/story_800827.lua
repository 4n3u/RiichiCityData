return {
    title = "story_800827_title",
    desc = "story_800827_desc",
    chapter_id = "800827",
    chapter_unlock = "story_800827_unlock",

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
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 0.85, y = 0.85},
            offset = {x = -110, y = -50}
        },
        -- 冈部伦太郎
        [20007] = {
            role_id = 20007,
            sex = 2,
            scale = {x = 0.83,y = 0.83},
            offset = {x = -180, y = 0}
        },
        -- 冈部伦太郎
        [2000701] = {
            role_id = 20007,
            sex = 2,
            custom = "npc_2000701",
            scale = {x = 0.78,y = 0.78},
            offset = {x = -60, y = -35}
        },
        -- 牧濑红莉栖
        [10037] = {
            role_id = 10037,
            sex = 1,
            scale = {x = 0.91,y = 0.91},
            offset = {x = -150, y = -60}
        },
        -- 椎名真由理
        [10038] = {
            role_id = 10038,
            sex = 1,
            scale = {x = 0.88,y = 0.88},
            offset = {x = -110, y = -90}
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
                    bgm = "amb_rain_2"
                },
                {
                    delay = 1
                },
            }
        },
        {
            role = 10038,
            say = "story_800827_001",
            sayRoleName = "story_role_name_0",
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
            role = 10001,
            say = "story_800827_002"
        },
        {
            role = 10038,
            say = "story_800827_003"
        },
        {
            role = 10001,
            say = "story_800827_004"
        },
        {
            commends = {
                {
                    scene = "bg_bedroom_2",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "left_2",
                    state = "however"
                },
                {
                    fadeIn = 0.5,
                    role = 10038,
                    fadePos = "center",
                    state = "shy"
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "right_2",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10038,
            say = "story_800827_005",
            sayRoleName = "role_name_10038",
            state = "happy"
        },
        {
            role = 10038,
            say = "story_800827_006",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800827_007",
            state = "shy"
        },
        {
            role = 0,
            say = "story_800827_008"
        },
        {
            role = 10038,
            say = "story_800827_009",
        },
        {
            role = 10037,
            say = "story_800827_010",
            state = "smile",
        },
        {
            role = 20007,
            say = "story_800827_011",
            state = "angry",
            commends = {
                {
                    move = "right_1",
                    role = 20007,
                    time = 0.3,
                    effect = "jump"
                },
                {
                    delay = 0.3
                },
                {
                    move = "center",
                    role = 20007,
                    time = 0.3,
                    effect = "jump"
                },
                {
                    delay = 0.3
                },
                {
                    move = "left_1",
                    role = 20007,
                    time = 0.3,
                    effect = "jump"
                },
                {
                    delay = 0.3
                },
                {
                    move = "left_2",
                    role = 20007,
                    time = 0.3,
                    effect = "jump"
                },
                {
                    delay = 0.3
                },
                {
                    move = "left_3",
                    role = 20007,
                    time = 0.3,
                    effect = "jump"
                },
                {
                    delay = 0.3
                },
                {
                    move = "left_2",
                    role = 20007,
                    time = 0.3,
                    effect = "jump"
                },
                {
                    delay = 0.3
                },
                {
                    move = "left_1",
                    role = 20007,
                    time = 0.3,
                    effect = "jump"
                },
                {
                    delay = 0.3
                },
                {
                    move = "center",
                    role = 20007,
                    time = 0.3,
                    effect = "jump"
                },
                {
                    delay = 0.3
                },
                {
                    move = "right_1",
                    role = 20007,
                    time = 0.3,
                    effect = "jump"
                },
                {
                    delay = 0.3
                },
                {
                    move = "right_2",
                    role = 20007,
                    time = 0.3,
                    effect = "jump"
                },
                {
                    delay = 0.3
                },
                {
                    move = "right_3",
                    role = 20007,
                    time = 0.3,
                    effect = "jump"
                },
                {
                    delay = 0.3
                },
                {
                    move = "right_2",
                    role = 20007,
                    time = 0.3,
                    effect = "jump"
                },
                {
                    delay = 0.3
                },
            }
        },
        {
            role = 10038,
            say = "story_800827_012",
            state = "happy",
        },
        {
            role = 10037,
            say = "story_800827_013",
            state = "happy",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        {
            role = 10038,
            say = "story_800827_014",
            state = "however"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10037
                },
                {
                    fadeOut = 0.3,
                    role = 10038
                },
                {
                    fadeOut = 0.3,
                    role = 20007
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "center",
                    state = "shy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800827_015",
            bubble = "hubble",
        },
        {
            role = 10001,
            say = "story_800827_016",
            state = "YANSU"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10037,
                    fadePos = "left_2",
                    state = "normal"
                },
                {
                    fadeIn = 0.3,
                    role = 10038,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    fadeIn = 0.3,
                    role = 20007,
                    fadePos = "right_2",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10038,
            say = "story_800827_017"
        },
        {
            role = 10037,
            say = "story_800827_018"
        },
        {
            role = 10037,
            say = "story_800827_019",
            state = "smile"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10037
                },
                {
                    fadeOut = 0.3,
                    role = 10038
                },
                {
                    fadeOut = 0.3,
                    role = 20007
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "center",
                    state = "however"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800827_020"
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 10001,
                    time = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10038,
                    fadePos = "right_1",
                    state = "shy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10038,
            say = "story_800827_021"
        },
        {
            role = 10001,
            say = "story_800827_022",
            state = "YANSU"
        },
        {
            role = 10038,
            say = "story_800827_023",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10001,
            say = "story_800827_024"
        },
        {
            role = 10038,
            say = "story_800827_025",
            state = "happy",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        {
            role = 10001,
            say = "story_800827_026"
        },
        {
            role = 10038,
            say = "story_800827_027",
            state = "shy"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    fadeOut = 0.3,
                    role = 10038
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10037,
                    fadePos = "left_1",
                    state = "however"
                },
                {
                    fadeIn = 0.3,
                    role = 20007,
                    fadePos = "right_1",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10037,
            say = "story_800827_028"
        },
        {
            role = 20007,
            say = "story_800827_029"
        },
        {
            role = 10001,
            say = "story_800827_030"
        },
        {
            role = 20007,
            say = "story_800827_031",
            state = "shy"
        },
        {
            role = 10001,
            say = "story_800827_032"
        },
        {
            role = 20007,
            say = "story_800827_033",
            state = "smile"
        },
        {
            role = 10037,
            say = "story_800827_034",
            state = "normal"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10037
                },
                {
                    fadeOut = 0.3,
                    role = 20007
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "center",
                    state = "YANSU"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800827_035"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10037,
                    fadePos = "left_1",
                    state = "however"
                },
                {
                    fadeIn = 0.3,
                    role = 20007,
                    fadePos = "right_1",
                    state = "angry"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800827_036"
        },
        {
            role = 20007,
            say = "story_800827_037",
            state = "smile"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20007
                },
                {
                    fadeOut = 0.3,
                    role = 10037
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "center",
                    state = "YANSU"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800827_038",
        },
        -- 敲门
        {
            commends = {
                {
                    soundEffect = "se_door_knock"
                },
                {
                    delay = 0.2
                },
                {
                    role = 10001,
                    state = "however"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800827_039"
        },
        {
            role = 10038,
            say = "story_800827_040"
        },
        {
            role = 10001,
            say = "story_800827_041"
        },
        {
            role = 20007,
            say = "story_800827_042"
        },
        {
            commends = {
                {
                    soundEffect = "se_door_knock"
                },
                {
                    delay = 0.2
                },
                {
                    role = 10001,
                    state = "angry"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800827_043"
        },
        {
            commends = {
                {
                    delay = 1
                },
                {
                    role = 0,
                    say = "story_800827_044",
                },
                {
                    move = "right_3",
                    role = 10001,
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    soundEffect = "se_door_open"
                },
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    scene = "black",
                    transition = "black",
                    time = 1.5
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 3
                },
                {
                    scene = "bg_roof_night_start",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        -- 转场
        {
            role = 0,
            say = "story_800827_045",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "BGM_SG_QuietAir",
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_800827_046"
        },
        {
            role = 0,
            say = "story_800827_047"
        },
        {
            role = 0,
            say = "story_800827_048"
        },
        {
            role = 10001,
            say = "story_800827_049"
        },
        {
            role = 0,
            say = "story_800827_050"
        },
        {
            menu = {
                {
                    text = "story_800827_051",
                    jump = "Story_052"
                }
            }
        }
    },
    Story_052 = {
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "right_2",
                    state = "shy"
                },
                {
                    fadeIn = 0.5,
                    role = 10038,
                    fadePos = "left_2",
                    state = "normal"
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "center",
                    state = "smile"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10038,
            say = "story_800827_052"
        },
        {
            role = 10037,
            say = "story_800827_053"
        },
        {
            role = 10037,
            say = "story_800827_054",
            state = "smile"
        },
        {
            role = 20007,
            say = "story_800827_055"
        },
        {
            role = 20007,
            say = "story_800827_056",
            state = "shy"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10037
                },
                {
                    fadeOut = 0.3,
                    role = 10038
                },
                {
                    fadeOut = 0.3,
                    role = 20007
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "YANSU"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800827_057"
        },
        {
            menu = {
                {
                    text = "story_800827_058",
                    jump = "Story_059"
                }
            }
        }
    },
    Story_059 = {
        {
            role = 10001,
            say = "story_800827_059"
        },
        {
            menu = {
                {
                    text = "story_800827_060",
                    jump = "Story_061"
                }
            }
        }
    },
    Story_061 = {
        {
            role = 10001,
            say = "story_800827_061"
        },
        {
            menu = {
                {
                    text = "story_800827_062",
                    jump = "Story_063"
                }
            }
        }
    },
    Story_063 = {
        {
            role = 10001,
            say = "story_800827_063",
            state = "shy",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800827_064",
                    jump = "Story_065"
                }
            }
        }
    },
    Story_065 = {
        {
            role = 10001,
            say = "story_800827_065",
            state = "shy"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10038,
                    fadePos = "left_2",
                    state = "smile"
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "center",
                    state = "shy"
                },
                {
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "right_2",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800827_066"
        },
        {
            role = 10037,
            say = "story_800827_067"
        },
        {
            role = 20007,
            say = "story_800827_068"
        },
        {
            role = 10038,
            say = "story_800827_069",
            state = "happy",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        {
            role = 20007,
            say = "story_800827_070"
        },
        {
            role = 20007,
            say = "story_800827_071"
        },
        {
            menu = {
                {
                    text = "story_800827_072",
                    jump = "Story_073"
                }
            }
        }
    },
    Story_073 = {
        {
            role = 10038,
            say = "story_800827_073",
            state = "smile"
        },
        {
            role = 10038,
            say = "story_800827_074"
        },
        {
            role = 10038,
            say = "story_800827_075"
        },
        {
            role = 10001,
            say = "story_800827_076"
        },
        {
            role = 10037,
            say = "story_800827_077",
            state = "however"
        },
        {
            role = 10037,
            say = "story_800827_078",
            state = "happy"
        },
        {
            menu = {
                {
                    text = "story_800827_079",
                    jump = "Story_080"
                }
            }
        }
    },
    Story_080 = {
        {
            role = 20007,
            say = "story_800827_080",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_800827_081",
                    jump = "Story_082"
                }
            }
        }
    },
    Story_082 = {
        {
            role = 10001,
            say = "story_800827_082"
        },
        {
            role = 10001,
            say = "story_800827_083"
        },
        -- 转场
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
                    fadeOut = 0,
                    role = 20007
                },
                {
                    fadeOut = 0,
                    role = 10037
                },
                {
                    fadeOut = 0,
                    role = 10038
                },
                {
                    filter = "",
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_800827_084"
        },
        {
            role = 0,
            say = "story_800827_085"
        },
        {
            role = 0,
            say = "story_800827_086"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "YANSU"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_800827_087",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_800827_088",
                    jump = "Story_089"
                }
            }
        }
    },
    Story_089 = {
        {
            role = 10001,
            say = "story_800827_089"
        },
        {
            role = 10001,
            say = "story_800827_090"
        },
        {
            role = 10001,
            say = "story_800827_091"
        },
        {
            menu = {
                {
                    text = "story_800827_092",
                    jump = "Story_093"
                }
            }
        }
    },
    Story_093 = {
        {
            role = 10001,
            say = "story_800827_093",
            state = "however",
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
            menu = {
                {
                    text = "story_800827_094",
                    jump = "Story_095"
                }
            }
        }
    },
    Story_095 = {
        {
            role = 10001,
            say = "story_800827_095",
            state = "YANSU"
        },
        {
            role = 10001,
            say = "story_800827_096"
        },
        {
            menu = {
                {
                    text = "story_800827_097",
                    jump = "Story_098"
                }
            }
        }
    },
    Story_098 = {
        {
            role = 0,
            say = "story_800827_098"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    scene = "",
                    transition = "black",
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            }
        }
    },
}