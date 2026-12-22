return {
    title = "story_800806_title",
    desc = "story_800806_desc",
    chapter_id = "800806",
    chapter_unlock = "story_800806_unlock",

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
            name = "role_name_20007",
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
        -- 冈部伦太郎放大
        [2000702] = {
            role_id = 20007,
            sex = 2,
            name = "role_name_20007",
            scale = {x = 1, y = 1},
            offset = {x = -180, y = -50}
        },
        -- 冈部伦太郎&牧濑红莉栖
        [99999] = {
            role_id = 10013,
            sex = 1,
            name = "role_name_10013"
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
                -- mark：雀丘活动室-昼-阴天-开灯
                {
                    scene = "bg_chr_am_cloudy_on",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "right_1",
                    state = "angry"
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_1",
                    state = "angry"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800806_001",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                },
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "BGM_SG_HumamCommunity",
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_800806_002"
        },
        {
            role = 0,
            say = "story_800806_003"
        },
        {
            role = 0,
            say = "story_800806_004"
        },
        {
            role = 20007,
            say = "story_800806_005"
        },
        {
            role = 20007,
            say = "story_800806_006"
        },
        {
            role = 20007,
            say = "story_800806_007"
        },
        {
            role = 10001,
            say = "story_800806_008"
        },
        {
            role = 20007,
            say = "story_800806_009"
        },
        {
            role = 10001,
            say = "story_800806_010"
        },
        {
            role = 20007,
            say = "story_800806_011"
        },
        {
            role = 20007,
            say = "story_800806_012"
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
                    move = "center",
                    role = 20007,
                    time = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10037,
                    state = "smile",
                    fadePos = "right_2"
                },
                {
                    fadeIn = 0.5,
                    role = 10038,
                    state = "normal",
                    fadePos = "left_2"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10037,
            say = "story_800806_013"
        },
        {
            role = 20007,
            say = "story_800806_014"
        },
        {
            role = 10037,
            say = "story_800806_015",
            state = "normal"
        },
        {
            role = 20007,
            say = "story_800806_016"
        },
        {
            commends = {
                {
                    role = 10037,
                    bubble = "however"
                },
                {
                    soundEffect = "se_bubble_however"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10037,
            say = "story_800806_017",
            state = "however"
        },
        {
            role = 20007,
            say = "story_800806_018"
        },
        {
            role = 10037,
            say = "story_800806_019",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800806_020",
            state = "however"
        },
        {
            role = 10037,
            say = "story_800806_021",
            state = "however",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 20007,
            say = "story_800806_022",
            state = "angry"
        },
        {
            role = 10038,
            say = "story_800806_023",
            state = "shy"
        },
        {
            role = 10038,
            say = "story_800806_024"
        },
        {
            role = 10037,
            say = "story_800806_025",
        },
        {
            role = 20007,
            say = "story_800806_026"
        },
        {
            role = 0,
            say = "story_800806_027",
            gray = "none"
        },
        {
            menu = {
                {
                    text=  "story_800806_028",
                    jump = "Story_029"
                }
            }
        }
    },
    Story_029 = {
        {
            role = 20007,
            say = "story_800806_029"
        },
        {
            role = 20007,
            say = "story_800806_030"
        },
        {
            role = 20007,
            say = "story_800806_031"
        },
        {
            menu = {
                {
                    text = "story_800806_032",
                    jump = "Story_033"
                }
            }
        }
    },
    Story_033 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20007
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 2000702,
                    fadePos = "center",
                    state = "angry"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 2000702,
            say = "story_800806_033"
        },
        {
            menu = {
                {
                    text = "story_800806_034",
                    jump = "Story_035"
                }
            }
        }
    },
    Story_035 = {
        {
            role = 10037,
            say = "story_800806_035",
            state = "however"
        },
        {
            role = 10037,
            say = "story_800806_036",
            state = "angry"
        },
        {
            role = 0,
            say = "story_800806_037"
        },
        {
            role = 0,
            say = "story_800806_038"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 2000702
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
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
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
            say = "story_800806_039"
        },
        {
            menu = {
                {
                    text = "story_800806_040",
                    jump = "Story_041"
                }
            }
        }
    },
    Story_041 = {
        {
            role = 10001,
            say = "story_800806_041"
        },
        {
            menu = {
                {
                    text = "story_800806_042",
                    jump = "Story_043"
                }
            }
        }
    },
    Story_043 = {
        {
            role = 10001,
            say = "story_800806_043",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_800806_044"
        },
        {
            role = 0,
            say = "story_800806_045"
        },
        {
            role = 0,
            say = "story_800806_046"
        },
        {
            role = 0,
            say = "story_800806_047"
        },
        {
            role = 0,
            say = "story_800806_048"
        },
        {
            role = 0,
            say = "story_800806_049"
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
                    role = 10037,
                    fadePos = "right_2",
                    state = "however"
                },
                {
                    fadeIn = 0.5,
                    role = 10038,
                    fadePos = "left_2",
                    state = "shy"
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "center",
                    state = "angry"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10038,
            say = "story_800806_050",
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                }
            }
        },
        {
            role = 10038,
            say = "story_800806_051"
        },
        {
            role = 10038,
            say = "story_800806_052",
            state = "happy",
            commends = {
                {
                    bgm = "bgm_funny",
                    time = 2
                }
            }
        },
        {
            role = 10037,
            say = "story_800806_053",
            state = "angry",
            commends = {
                {
                    action = "shake",
                    role = 10037,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 10037,
            say = "story_800806_054",
            state = "shy",
            bubble = "shy",
            commends = {
                {
                    soundEffect = "se_bubble_shy"
                }
            }
        },
        {
            role = 10001,
            say = "story_800806_055"
        },
        {
            role = 10001,
            say = "story_800806_056"
        },
        {
            role = 20007,
            say = "story_800806_057",
        },
        {
            role = 20007,
            say = "story_800806_058"
        },
        {
            role = 20007,
            say = "story_800806_059"
        },
        {
            role = 20007,
            say = "story_800806_060",
            state = "shy"
        },
        {
            role = 10037,
            say = "story_800806_061"
        },
        {
            role = 20007,
            say = "story_800806_062",
            state = "smile"
        },
        {
            role = 10037,
            say = "story_800806_063",
            state = "angry"
        },
        {
            role = 10038,
            say = "story_800806_064",
            state = "smile"
        },
        {
            role = 10037,
            say = "story_800806_065",
            state = "shy"
        },
        {
            role = 20007,
            say = "story_800806_066",
            state = "happy"
        },
        {
            role = 10038,
            say = "story_800806_067",
            state = "happy"
        },
        {
            role = 10037,
            say = "story_800806_068",
            state = "angry",
            commends = {
                {
                    action = "shake",
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800806_069",
                    jump = "Story_070"
                }
            }
        }
    },
    Story_070 = {
        {
            role = 0,
            say = "story_800806_070"
        },
        {
            role = 0,
            say = "story_800806_071"
        },
        {
            menu = {
                {
                    text = "story_800806_072",
                    jump = "Story_073"
                }
            }
        }
    },
    Story_073 = {
        {
            role = 10038,
            say = "story_800806_074",
            state = "shy"
        },
        {
            role = 10001,
            say = "story_800806_075"
        },
        {
            menu = {
                {
                    text = "story_800806_076",
                    jump = "Story_077"
                }
            }
        }
    },
    Story_077 = {
        {
            role = 20007,
            say = "story_800806_077",
            state = "shy"
        },
        {
            role = 20007,
            say = "story_800806_078",
            state = "angry"
        },
        {
            role = 0,
            say = "story_800806_079"
        },
        {
            role = 0,
            say = "story_800806_080"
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