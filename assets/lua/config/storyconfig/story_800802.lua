return {
    title = "story_800802_title",
    desc = "story_800802_desc",
    chapter_id = "800802",
    chapter_unlock = "story_800802_unlock",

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
            name = "story_role_name_800804",
            sex = 2,
            scale = {x = 0.83,y = 0.83},
            offset = {x = -180, y = 0}
        },

        -- 牧濑红莉栖
        [10037] = {
            role_id = 10037,
            name = "story_role_name_800805",
            sex = 1,
            scale = {x = 0.91,y = 0.91},
            offset = {x = -150, y = -60}
        },
        -- 椎名真由理
        [10038] = {
            role_id = 10038,
            name = "story_role_name_800806",
            sex = 1,
            scale = {x = 0.88,y = 0.88},
            offset = {x = -110, y = -90}
        },
        -- 冈部伦太郎（阴影）
        [41001] = {
            role_id = 20007,
            sex = 2,
            name = "story_role_name_800801"
        },
        -- 牧濑红莉栖（阴影）
        [41002] = {
            role_id = 10037,
            sex = 1,
            name = "story_role_name_800802"
        },
        -- 椎名真有里（阴影）
        [41003] = {
            role_id = 10038,
            sex = 1,
            name = "story_role_name_800803"
        },
        -- 3人
        [40001] = {
            role_id = 0,
            sex = 1,
            name = "story_role_name_9"
        }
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
                -- mark：纯黑
                {
                    scene = "bg_black",
                    time = 0
                },
                {
                    delay = 1.5
                },
            }
        },
        {
            role = 41001,
            say = "story_800802_001",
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
            role = 41003,
            say = "story_800802_002"
        },
        {
            role = 41001,
            say = "story_800802_003"
        },
        {
            role = 41001,
            say = "story_800802_004"
        },
        {
            role = 41002,
            say = "story_800802_005"
        },
        {
            role = 41001,
            say = "story_800802_006"
        },
        {
            role = 41002,
            say = "story_800802_007"
        },
        {
            role = 41003,
            say = "story_800802_008"
        },
        {
            role = 41003,
            say = "story_800802_009"
        },
        {
            role = 41003,
            say = "story_800802_010"
        },
        {
            role = 41001,
            say = "story_800802_011"
        },
        {
            role = 41002,
            say = "story_800802_012"
        },
        {
            role = 41002,
            say = "story_800802_013"
        },
        {
            role = 41001,
            say = "story_800802_014"
        },
        {
            role = 41002,
            say = "story_800802_015"
        },
        {
            role = 41001,
            say = "story_800802_016"
        },
        {
            role = 41002,
            say = "story_800802_017"
        },
        {
            role = 41002,
            say = "story_800802_018"
        },
        {
            commends = {
                {
                    soundEffect = "se_bottles_1"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 41003,
            say = "story_800802_019"
        },
        {
            role = 41002,
            say = "story_800802_020"
        },
        {
            role = 41003,
            say = "story_800802_021"
        },
        {
            role = 41001,
            say = "story_800802_022"
        },
        {
            role = 41002,
            say = "story_800802_023"
        },
        {
            role = 41001,
            say = "story_800802_024"
        },
        {
            role = 0,
            say = "story_800802_025"
        },
        {
            menu = {
                {
                    text = "story_800802_026",
                    jump = "Story_027"
                }
            }
        }
    },
    Story_027 = {
        {
            commends = {
                {
                    soundEffect = "se_door_open_heavy"
                },
                {
                    delay = 0.5
                },
                {
                    scene = "bg_utility_room",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 10038,
                    fadePos = "left_2"
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "right_2"
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 40001,
            say = "story_800802_027",
            sayRoleName = "story_role_name_9",
            gray = "none"
        },
        {
            role = 20007,
            say = "story_800802_028",
            state = "angry",
            commends = {
                {
                    cameraShake = true,
                    time = 1,
                    count = 10
                },
                {
                    bgm = "BGM_SG_NetworkBattle",
                    time = 2
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800802_029",
                    jump = "Story_030"
                }
            }
        }
    },
    Story_030 = {
        {
            role = 0,
            say = "story_800802_030"
        },
        {
            role = 0,
            say = "story_800802_031"
        },
        {
            role = 0,
            say = "story_800802_032"
        },
        {
            role = 10038,
            say = "story_800802_033",
            state = "however"
        },
        {
            role = 10001,
            say = "story_800802_034",
            state = "shy"
        },
        {
            role = 10001,
            say = "story_800802_035"
        },
        {
            menu = {
                {
                    text = "story_800802_036",
                    jump = "Story_037"
                }
            }
        }
    },
    Story_037 = {
        {
            role = 10037,
            say = "story_800802_037"
        },
        {
            role = 20007,
            say = "story_800802_038",
            commends = {
                {
                    action = "jump",
                    role = 20007,
                    count = 1,
                    time = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_800802_039",
        },
        {
            role = 20007,
            say = "story_800802_040",
            sayRoleName = "story_role_name_800804"
        },
        {
            role = 20007,
            say = "story_800802_041"
        },
        {
            menu = {
                {
                    text = "story_800802_042",
                    jump = "Story_043"
                }
            }
        }
    },
    Story_043 = {
        {
            role = 20007,
            say = "story_800802_043"
        },
        {
            role = 20007,
            say = "story_800802_044",
            state = "angry"
        },
        {
            role = 10037,
            say = "story_800802_045",
            state = "however",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                },
                {
                    pauseBgm = true,
                    time = 2
                }
            }
        },
        {
            role = 10001,
            say = "story_800802_046"
        },
        {
            menu = {
                {
                    text = "story_800802_047",
                    jump = "Story_048"
                }
            }
        }
    },
    Story_048 = {
        {
            role = 0,
            say = "story_800802_048"
        },
        {
            role = 0,
            say = "story_800802_049"
        },
        {
            role = 10037,
            say = "story_800802_050",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                },
                {
                    bgm = "BGM_SG_HumamCommunity",
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_800802_051",
            commends = {
                {
                    role = 10037,
                    state = "normal"
                }
            }
        },
        {
            role = 10037,
            say = "story_800802_052"
        },
        {
            role = 10037,
            say = "story_800802_053",
            commends = {
                {
                    action = "squat",
                    time = 0.5,
                    count = 1
                }
            }
        },
        {
            role = 10037,
            say = "story_800802_054"
        },
        {
            role = 10037,
            say = "story_800802_055"
        },
        {
            menu = {
                {
                    text = "story_800802_056",
                    jump = "Story_058"
                },
                {
                    text = "story_800802_057",
                    jump = "Story_058"
                }
            }
        }
    },
    Story_058 = {
        {
            role = 10037,
            say = "story_800802_058",
            state = "smile"
        },
        -- mark：牧濑红莉栖移动到场景外
        {
            commends = {
                {
                    role = 10037,
                    state = "however"
                },
                {
                    move = "center",
                    role = 10037,
                    time = 0.7
                },
                {
                    move = "right_1",
                    role = 20007,
                    time = 0.7
                },
                {
                    delay = 1
                },
                {
                    move = "left_2",
                    role = 10037,
                    time = 0.7
                },
                {
                    move = "center",
                    role = 10038,
                    time = 0.7
                },
                {
                    delay = 1
                },
                {
                    move = "left_4",
                    role = 10037,
                    time = 0.7
                },
                {
                    move = "left_1",
                    role = 10038,
                    time = 0.7
                },
                {
                    delay = 0.7
                },
                {
                    fadeOut = 0.3,
                    role = 10037,
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_800802_059",
        },
        {
            role = 0,
            say = "story_800802_060",
        },
        {
            role = 0,
            say = "story_800802_061",
            -- mark:窗户打开音效
            commends = {
                {
                    soundEffect = "se_windows_open"
                }
            }
        },
        {
            role = 0,
            say = "story_800802_062",
            -- mark：女性急促脚步声
            commends = {
                {
                    fadeIn = 0,
                    role = 10037,
                    fadePos = "left_4",
                    state = "angry"
                },
                {
                    move = "center",
                    role = 10037,
                    time = 1.3,
                    effect = "run"
                },
                {
                    move = "left_2",
                    role = 10038,
                    time = 1
                },
                {
                    move = "right_2",
                    role = 20007,
                    time = 1
                },
            }
        },
        {
            role = 10037,
            say = "story_800802_063"
        },
        {
            role = 20007,
            say = "story_800802_064",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800802_065"
        },
        {
            role = 10037,
            say = "story_800802_066"
        },
        {
            role = 10037,
            say = "story_800802_067"
        },
        {
            role = 10037,
            say = "story_800802_068",
        },
        {
            role = 10037,
            say = "story_800802_069",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_800802_070",
                    jump = "Story_071"
                }
            }
        }
    },
    Story_071 = {
        {
            role = 10037,
            say = "story_800802_071"
        },
        {
            role = 20007,
            say = "story_800802_072",
            state = "happy"
        },
        {
            role = 20007,
            say = "story_800802_073",
            state = "smile"
        },
        {
            role = 10037,
            say = "story_800802_074",
            state = "angry"
        },
        {
            role = 10038,
            say = "story_800802_075",
            state = "however"
        },
        {
            role = 10037,
            say = "story_800802_076",
            state = "however",
            commends = {
                {
                    role = 10038,
                    state = "normal"
                }
            }
        },
        {
            role = 20007,
            say = "story_800802_077",
            state = "however"
        },
        {
            role = 10037,
            say = "story_800802_078",
            state = "angry"
        },
        {
            role = 0,
            say = "story_800802_079"
        },
        {
            role = 0,
            say = "story_800802_080"
        },
        {
            role = 20007,
            say = "story_800802_081",
            state = "angry"
        },
        {
            role = 10037,
            say = "story_800802_082",
            state = "normal",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 20007,
            say = "story_800802_083",
            state = "angry"
        },
        {
            role = 10037,
            say = "story_800802_084",
            state = "angry"
        },
        {
            role = 10037,
            say = "story_800802_085"
        },
        {
            role = 10038,
            say = "story_800802_086",
            state = "shy"
        },
        {
            role = 20007,
            say = "story_800802_087"
        },
        {
            role = 10037,
            say = "story_800802_088",
            state = "however",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10037,
            say = "story_800802_089",
            state = "angry"
        },
        {
            role = 0,
            say = "story_800802_090"
        },
        {
            role = 0,
            say = "story_800802_091"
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