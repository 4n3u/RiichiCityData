return {
    title = "story_800304_title",
    desc = "story_800304_desc",
    chapter_id = "800304",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        -- 门
        [99999] = {
            role_id = 0,
            name = "story_role_name_800305",
            sex = 2
        },
        -- 钰烛-青年
        [10024] = {
            role_id = 10024,
            skin_id = 1002401,
            name = "role_name_10024",
            sex = 1,
            scale = {x = 1.05,y = 1.05},
            offset = {x = -60, y = -50}
        },
        -- 爱丽丝
        [10010] = {
            role_id = 10010,
            name = "role_name_10010",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -30, y = -60}
        },
        -- 小仓奏
        [10021] = {
            role_id = 10021,
            name = "role_name_10021",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -100, y = -55}
        },
        -- 不破真昼
        [10022] = {
            role_id = 10022,
            name = "role_name_10022",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -50, y = -45}
        },
    },

    StoryStart = {
        -- 入场
        {
            commends = {
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    pauseBgm = true
                },
                {
                    scene = "bg_bedroom",
                    transition = "blur",
                    time = 1.5
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1.8
                },
            }
        },
        {
            role = 0,
            say = "story_800304_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true
                },
                {
                    soundEffect = "se_water_pour"
                }
            }
        },
        {
            role = 0,
            say = "story_800304_002"
        },
        {
            role = 0,
            say = "story_800304_003"
        },
        {
            role = 0,
            say = "story_800304_004"
        },
        {
            menu = {
                {
                    text = "story_800304_005_1_1",
                    jump = "Story_005_1"
                },
                {
                    text = "story_800304_005_2_1",
                    jump = "Story_005_2"
                }
            }
        }
    },
    Story_005_1 = {
        {
            role = 10010,
            say = "story_800304_005_1_2",
            commends = {
                {
                    bgm = "bgm_daily",
                    time = 3
                }
            }
        },
        {
            jump = "Story_006"
        }
    },
    Story_005_2 = {
        {
            role = 10010,
            say = "story_800304_005_2_2",
            commends = {
                {
                    bgm = "bgm_daily",
                    time = 3
                }
            }
        },
        {
            jump = "Story_006"
        }
    },
    Story_006 = {
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10010,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10010,
            say = "story_800304_006",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800304_007_1_1",
                    jump = "Story_007_1"
                },
                {
                    text = "story_800304_007_2_1",
                    jump = "Story_007_2"
                }
            }
        }
    },
    Story_007_1 = {
        {
            role = 10010,
            say = "story_800304_007_1_2"
        },
        {
            jump = "Story_008"
        }
    },
    Story_007_2 = {
        {
            role = 10010,
            say = "story_800304_007_2_2"
        },
        {
            jump = "Story_008"
        }
    },
    Story_008 = {
        {
            role = 0,
            say = "story_800304_008"
        },
        {
            role = 10010,
            say = "story_800304_009"
        },
        {
            role = 10010,
            say = "story_800304_010"
        },
        {
            role = 10010,
            say = "story_800304_011"
        },
        {
            role = 10010,
            say = "story_800304_012"
        },
        {
            role = 10010,
            say = "story_800304_013",
        },
        {
            role = 10010,
            say = "story_800304_014"
        },
        {
            role = 0,
            say = "story_800304_015"
        },
        {
            menu = {
                {
                    text = "story_800304_016_1_1",
                    jump = "Story_016_1"
                },
                {
                    text = "story_800304_016_2_1",
                    jump = "Story_016_2"
                }
            }
        }
    },
    Story_016_1 = {
        {
            role = 10010,
            say = "story_800304_016_1_2",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            jump = "Story_017"
        }
    },
    Story_016_2 = {
        {
            role = 10010,
            say = "story_800304_016_2_2",
            bubble = "say",
            commends = {
                {
                    soundEffect = "se_bubble_say"
                }
            }
        },
        {
            jump = "Story_017"
        }
    },
    Story_017 = {
        {
            menu = {
                {
                    text = "story_800304_017",
                    jump = "Story_018"
                }
            }
        }
    },
    Story_018 = {
        {
            role = 10010,
            say = "story_800304_018"
        },
        {
            role = 10010,
            say = "story_800304_019"
        },
        {
            role = 10010,
            say = "story_800304_020"
        },
        {
            menu = {
                {
                    text = "story_800304_021",
                    jump = "Story_022"
                }
            }
        }
    },
    Story_022 = {
        {
            role = 10010,
            say = "story_800304_022"
        },
        {
            role = 10010,
            say = "story_800304_023"
        },
        {
            role = 10010,
            say = "story_800304_024"
        },
        {
            role = 10010,
            say = "story_800304_025"
        },
        -- #### 手机铃声 ####
        {
            role = 99999,
            say = "story_800304_026",
            commends = {
                {
                    soundEffect = "se_phone_vibrate"
                },
            }
        },
        {
            commends = {
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800304_027"
        },
        {
            menu = {
                {
                    text = "story_800304_028",
                    jump = "Story_029"
                }
            }
        }
    },
    Story_029 = {
        {
            role = 10010,
            say = "story_800304_029"
        },
        -- 进行移动，表示视角的转换
        {
            commends = {
                {
                    move = "right_2",
                    role = 10010,
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 10010,
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_800304_030"
        },
        {
            role = 0,
            say = "story_800304_031"
        },
        {
            role = 0,
            say = "story_800304_032"
        },
        {
            commends = {
                {
                    move = "center",
                    role = 10010,
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 10010,
            say = "story_800304_033"
        },
        {
            menu = {
                {
                    text = "story_800304_034_1_1",
                    jump = "Story_034_1"
                },
                {
                    text = "story_800304_034_2_1",
                    jump = "Story_034_2"
                }
            }
        }
    },
    Story_034_1 = {
        {
            role = 10010,
            say = "story_800304_034_1_2",
            bubble = "kirakira",
            commends = {
                {
                    soundEffect = "se_bubble_kirakira"
                }
            }
        },
        {
            jump = "Story_035"
        }
    },
    Story_034_2 = {
        {
            role = 10010,
            say = "story_800304_034_2_2",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            jump = "Story_035"
        }
    },
    Story_035 = {
        {
            role = 10010,
            say = "story_800304_035",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 10010,
            say = "story_800304_036"
        },
        {
            role = 10010,
            say = "story_800304_037"
        },
        {
            menu = {
                {
                    text = "story_800304_038",
                    jump = "Story_039"
                }
            }
        }
    },
    Story_039 = {
        {
            role = 10010,
            say = "story_800304_039",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10010,
            say = "story_800304_040"
        },
        {
            role = 10010,
            say = "story_800304_041",
        },
        {
            role = 10010,
            say = "story_800304_042",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 10010,
            say = "story_800304_043"
        },
        -- 进行场景切换
        {
            commends = {
                {
                    move = "left_4",
                    role = 10010,
                    effect = "run",
                    time = 1
                },
                {
                    delay = 1.3
                }
            }
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    sayDisplay = false,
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
                    delay = 2
                },
                {
                    scene = "bg_music_room",
                    transition = "blur",
                    time = 2
                },
                {
                    fadeIn = 2,
                    role = 10021,
                    fadePos = "right_1"
                },
                {
                    delay = 2
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10010,
                    fadePos = "left_4"
                },
                {
                    move = "left_1",
                    role = 10010,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10010,
            say = "story_800304_044",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "bgm_music_room",
                    auto = true,
                    time = 3
                },
            }
        },
        {
            role = 10021,
            say = "story_800304_045",
            state = "smile"
        },
        {
            role = 10010,
            say = "story_800304_046"
        },
        {
            role = 10022,
            say = "story_800304_047",
            commends = {
                {
                    fadeIn = 0,
                    role = 10022,
                    fadePos = "right_4"
                },
                {
                    move = "right_3",
                    role = 10022,
                    time = 0.3
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 10022,
                    time = 0.3
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10021,
            say = "story_800304_048",
            state = "angry"
        },
        {
            role = 10010,
            say = "story_800304_049"
        },
        {
            role = 10010,
            say = "story_800304_050"
        },
        {
            role = 10010,
            say = "story_800304_051"
        },
        {
            role = 0,
            say = "story_800304_052"
        },
        {
            commends = {
                {
                    fadeOut = 0.2,
                    role = 10021
                },
                {
                    fadeIn = 0.3,
                    role = 10024,
                    fadePos = "right_1"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10024,
            say = "story_800304_053"
        },
        {
            role = 10024,
            say = "story_800304_054"
        },
        {
            role = 10024,
            say = "story_800304_055",
        },
        {
            role = 10010,
            say = "story_800304_056",
            commends = {
                {
                    action = "squat",
                    time = 0.3,
                    role = 10010,
                    count = 1
                }
            }
        },
        {
            role = 10010,
            say = "story_800304_057"
        },
        {
            role = 10024,
            say = "story_800304_058"
        },
        {
            role = 10024,
            say = "story_800304_059"
        },
        {
            role = 10024,
            say = "story_800304_060"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    fadeOut = 0.3,
                    role = 10024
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
                    delay = 2
                }
            }
        }
    }
}