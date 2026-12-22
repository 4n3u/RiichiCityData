return {
    title = "story_800302_title",
    desc = "story_800302_desc",
    chapter_id = "800302",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        -- 闹铃
        [99999] = {
            role_id = 0,
            model = 0,
            name = "story_role_name_800302",
            sex = 2
        },
        -- 门
        [99998] = {
            role_id = 0,
            name = "story_role_name_800303",
            sex = 2
        },
        [99997] = {
            role_id = 0,
            name = "story_role_name_800304",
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
                    pauseBgm = true
                },
                {
                    setSayDialog = "GuideSayDialog"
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

        -- 开场结束，剧情展开
        -- ##### 闹铃音效 #####
        {
            role = 99999,
            say = "story_800302_001",
            commends = {
                {
                    soundEffect = "se_alarm_clock",
                },
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true
                },
                {
                    delay = 4
                },
                
            }
        },
        {
            role = 0,
            say = "story_800302_002"
        },
        {
            role = 99999,
            say = "story_800302_003",
            commends = {
                {
                    soundEffect = "se_alarm_clock",
                },
                {
                    delay = 4
                }
            }
        },
        -- ##### 敲门音效 #####
        {
            role = 0,
            say = "story_800302_004",
            commends = {
                {
                    soundEffect = "se_door_knock",
                },
                {
                    delay = 1
                }
            }
        },
        -- ##### 开门音效 #####
        {
            commends = {
                {
                    soundEffect = "se_door_open"
                },
                {
                    delay = 1
                }
            }
        },
        -- 钰烛出现
        {
            commends = {
                {
                    role = 10024,
                    fadeIn = 0,
                    fadePos = "left_4"
                },
                {
                    move = "center",
                    role = 10024,
                    time = 0.7
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10024,
            say = "story_800302_005"
        },
        {
            menu = {
                {
                    text = "story_800302_006_1_1",
                    jump = "Story_007"
                },
                {
                    text = "story_800302_006_2_1",
                    jump = "Story_006_2"
                }
            }
        }
    },
    Story_006_2 = {
        {
            commends = {
                {
                    bubble = "however",
                    role = 10024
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
            role = 0,
            say = "story_800302_006_2_2"
        },
        {
            role = 10024,
            say = "story_800302_006_2_3"
        },
        {
            menu = {
                {
                    text = "story_800302_006_1_1",
                    jump = "Story_007"
                },
                {
                    text = "story_800302_006_2_4_2_1",
                    jump = "Story_006_2_4_2",
                }
            }
        }
    },
    Story_006_2_4_2 = {
        {
            commends = {
                {
                    bubble = "however",
                    role = 10024,
                    state = "however"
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
            role = 10024,
            say = "story_800302_006_2_4_2_2"
        },
        {
            role = 0,
            say = "story_800302_006_2_4_2_3"
        },
        {
            role = 10024,
            say = "story_800302_006_2_4_2_4",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_800302_006_2_4_2_5_1_1",
                    jump = "Story_006_2_4_2_5_1"
                },
                {
                    text = "story_800302_006_2_4_2_5_2_1",
                    jump = "Story_006_2_4_2_5_2"
                }
            }
        }
    },
    Story_006_2_4_2_5_1 = {
        {
            role = 10024,
            say = "story_800302_006_2_4_2_5_1_2"
        },
        {
            jump = "Story_006_2_4_2_6"
        }
    },
    Story_006_2_4_2_5_2 = {
        {
            role = 10024,
            say = "story_800302_006_2_4_2_5_2_2"
        },
        {
            jump = "Story_006_2_4_2_6"
        }
    },
    Story_006_2_4_2_6 = {
        {
            role = 0,
            say = "story_800302_006_2_4_2_6"
        },
        {
            menu = {
                {
                    text = "story_800302_006_1_1",
                    jump = "Story_007"
                }
            }
        }
    },
    Story_007 = {
        -- 角色离场
        {
            commends = {
                {
                    move = "left_4",
                    role = 10024,
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    fadeOut = 0.3,
                    role = 10024
                },
                {
                    delay = 0.2
                }
            }
        },
        {
            commends = {
                {
                    soundEffect = "se_door_close",
                },
                {
                    delay = 1
                }
            }
        },
        -- UI、对话文本框退场
        {
            commends = {
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 屏幕变黑
        {
            commends = {
                {
                    scene = "black",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 1.8
                }
            }
        },
        -- ##### 衣物摩擦音效 #####
        {
            commends = {
                {
                    soundEffect = "se_swish"
                },
                {
                    delay = 1.8
                }
            }
        },
        -- 重新入场
        {
            commends = {
                {
                    scene = "bg_livingroom",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 1.8
                },
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10024,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_800302_007",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true
                },
            }
        },
        {
            role = 0,
            say = "story_800302_008"
        },
        -- 进入到并列选项，开始进行并列选项的遍历
        {
            menu = {
                {
                    text = "story_800302_009_1_1",
                    jump = "Story_009_1"
                },
                {
                    text = "story_800302_009_2_1",
                    jump = "Story_009_2"
                },
                {
                    text = "story_800302_009_3_1",
                    jump = "Story_009_3"
                },
            }
        }
    },
    -- menu = 1
    Story_009_1 = {
        {
            role = 10024,
            say = "story_800302_009_1_2",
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
                    text = "story_800302_009_2_1",
                    jump = "Story_009_1_2"
                },
                {
                    text = "story_800302_009_3_1",
                    jump = "Story_009_1_3"
                },
            }
        }
    },

    -- menu = 1/2
    Story_009_1_2 = {
        {
            role = 10024,
            say = "story_800302_009_2_2",
        },
        {
            menu = {
                {
                    text = "story_800302_009_3_1",
                    jump = "Story_009_1_2_3"
                }
            }
        }
    },
    -- menu = 1/2/3
    Story_009_1_2_3 = {
        {
            role = 10024,
            say = "story_800302_009_3_2"
        },
        {
            jump = "Story_010"
        }
    },
    -- menu = 1/3
    Story_009_1_3 = {
        {
            role = 10024,
            say = "story_800302_009_3_2",
        },
        {
            menu = {
                {
                    text = "story_800302_009_2_1",
                    jump = "Story_009_1_3_2"
                }
            }
        }
    },
    -- menu = 1/3/2
    Story_009_1_3_2 = {
        {
            role = 10024,
            say = "story_800302_009_2_2"
        },
        {
            jump = "Story_010"
        }
    },

    -- menu = 2
    Story_009_2 = {
        {
            role = 10024,
            say = "story_800302_009_2_2",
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
                    text = "story_800302_009_1_1",
                    jump = "Story_009_2_1"
                },
                {
                    text = "story_800302_009_3_1",
                    jump = "Story_009_2_3"
                },
            }
        }
    },
    -- menu = 2/1
    Story_009_2_1 = {
        {
            role = 10024,
            say = "story_800302_009_1_2",
        },
        {
            menu = {
                {
                    text = "story_800302_009_3_1",
                    jump = "Story_009_2_1_3"
                }
            }
        }
    },
    -- menu = 2/1/3
    Story_009_2_1_3 = {
        {
            role = 10024,
            say = "story_800302_009_3_2"
        },
        {
            jump = "Story_010"
        }
    },
    -- menu = 2/3
    Story_009_2_3 = {
        {
            role = 10024,
            say = "story_800302_009_3_2",
        },
        {
            menu = {
                {
                    text = "story_800302_009_1_1",
                    jump = "Story_009_2_3_1"
                }
            }
        }
    },
    -- menu = 2/3/1
    Story_009_2_3_1 = {
        {
            role = 10024,
            say = "story_800302_009_1_2"
        },
        {
            jump = "Story_010"
        }
    },

    -- menu = 3
    Story_009_3 = {
        {
            role = 10024,
            say = "story_800302_009_3_2",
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
                    text = "story_800302_009_1_1",
                    jump = "Story_009_3_1"
                },
                {
                    text = "story_800302_009_2_1",
                    jump = "Story_009_3_2"
                },
            }
        }
    },
    -- menu = 3/1
    Story_009_3_1 = {
        {
            role = 10024,
            say = "story_800302_009_1_2",
        },
        {
            menu = {
                {
                    text = "story_800302_009_2_1",
                    jump = "Story_009_3_1_2"
                }
            }
        }
    },
    -- menu = 3/1/2
    Story_009_3_1_2 = {
        {
            role = 10024,
            say = "story_800302_009_2_2"
        },
        {
            jump = "Story_010"
        }
    },
    -- menu = 3/2
    Story_009_3_2 = {
        {
            role = 10024,
            say = "story_800302_009_2_2",
        },
        {
            menu = {
                {
                    text = "story_800302_009_1_1",
                    jump = "Story_009_3_2_1"
                }
            }
        }
    },
    -- menu = 3/2/1
    Story_009_3_2_1 = {
        {
            role = 10024,
            say = "story_800302_009_1_2"
        },
        {
            jump = "Story_010"
        }
    },
    Story_010 = {
        {
            role = 10024,
            say = "story_800302_010"
        },
        {
            role = 0,
            say = "story_800302_011"
        },
        {
            menu = {
                {
                    text = "story_800302_012_1_1",
                    jump = "Story_012_1"
                },
                {
                    text = "story_800302_012_2_1",
                    jump = "Story_013"
                }
            }
        }
    },
    Story_012_1 = {
        {
            role = 10024,
            say = "story_800302_012_1_2",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10024,
            say = "story_800302_012_1_3"
        },
        {
            jump = "Story_013"
        }
    },
    Story_013 = {
        {
            role = 10024,
            say = "story_800302_013"
        },
        -- 钰烛退场
        {
            commends = {
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    move = "left_2",
                    role = 10024,
                    time = 0.7
                },
                {
                    delay = 1.2
                }
            }
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 10024,
                    time = 0.7
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10024
                },
                {
                    delay = 0.2
                }
            }
        },
        {
            role = 0,
            say = "story_800302_014",
        },
        {
            role = 0,
            say = "story_800302_015"
        },
        -- ##### 敲门声音效 ######
        {
            role = 99998,
            say = "story_800302_016",
            commends = {
                {
                    soundEffect = "se_door_knock"
                }
            }
        },
        {
            role = 10021,
            say = "story_800302_017"
        },
        {
            menu = {
                {
                    text = "story_800302_018",
                    jump = "Story_019"
                }
            }
        }
    },
    Story_019 = {
        -- #### 开门音效 ##### 
        {
            commends = {
                {
                    soundEffect = "se_door_open"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800302_019"
        },
        -- 奏出场
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10021,
            say = "story_800302_020",
            state = "happy",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        {
            role = 10021,
            say = "story_800302_021",
            state = "angry"
        },
        -- todo：奏凑近
        {
            commends = {
                {
                    shot = {
                        {
                            path = {106},
                            type = "curve",
                            time = 0.5,
                            focal = 1.3
                        },
                        {
                            path = {87},
                            type = "curve",
                            time = 1.5,
                            focal = 2
                        }
                    }
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_800302_022",
            gray = "none"
        },
        {
            role = 0,
            say = "story_800302_023",
            gray = "none"
        },
        {
            role = 0,
            say = "story_800302_024",
            gray = "none"
        },
        {
            commends = {
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            time = 1.7,
                            focal = 1
                        }
                    }
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 10021,
            say = "story_800302_025",
            hubbub = "however"
        },
        {
            role = 10021,
            say = "story_800302_026",
            state = "happy"
        },
        {
            menu = {
                {
                    text = "story_800302_027_1_1",
                    jump = "Story_027_1"
                },
                {
                    text = "story_800302_027_2_1",
                    jump = "Story_027_2"
                }
            }
        }
    },
    Story_027_1 = {
        {
            role = 10021,
            say = "story_800302_027_1_2",
            state = "shy",
            hubbub = "shy"
        },
        {
            jump = "Story_028"
        }
    },
    Story_027_2 = {
        {
            role = 10021,
            say = "story_800302_027_2_2",
            state = "shy",
            hubbub = "shy"
        },
        {
            jump = "Story_028"
        }
    },
    Story_028 = {
        {
            menu = {
                {
                    text = "story_800302_028",
                    jump = "Story_029"
                }
            }
        }
    },
    Story_029 = {
        {
            role = 10021,
            say = "story_800302_029",
            state = "smile"
        },
        -- 进行转场，前往街机厅
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    sayDisplay = false,
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_game",
                    time = 1.5,
                    transition = "blur"
                },
                {
                    delay = 1.8
                }
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_game_center",
                    time = 3
                },
                {
                    delay = 1
                }
            }
        },
        -- 转场完成
        {
            role = 99997,
            say = "story_800302_030",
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
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10021,
            say = "story_800302_031",
            state = "angry"
        },
        {
            role = 10021,
            say = "story_800302_032",
            state = "normal"
        },
        {
            role = 10021,
            say = "story_800302_033",
            state = "happy",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 10021,
            say = "story_800302_034",
            state = "smile"
        },
        {
            role = 0,
            say = "story_800302_035",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_800302_036_1_1",
                    jump = "Story_036_1"
                },
                {
                    text = "story_800302_036_2_1",
                    jump = "Story_036_2"
                },
            }
        }
    },
    Story_036_1 = {
        {
            role = 10021,
            say = "story_800302_036_1_2",
            state = "shy"
        },
        {
            jump = "Story_037"
        }
    },
    Story_036_2 = {
        {
            role = 10021,
            say = "story_800302_036_2_2",
            state = "smile"
        },
        {
            jump = "Story_037"
        }
    },
    Story_037 = {
        {
            role = 10021,
            say = "story_800302_037",
            state = "smile"
        },
        {
            role = 10021,
            say = "story_800302_038"
        },
        {
            role = 0,
            say = "story_800302_039"
        },
        {
            role = 0,
            say = "story_800302_040"
        },
        {
            menu = {
                {
                    text = "story_800302_041",
                    jump = "Story_042"
                }
            }
        }
    },
    Story_042 = {
        {
            role = 10021,
            say = "story_800302_042",
            bubble = "surprise",
            state = "normal",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10021,
            say = "story_800302_043",
            state = "smile"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    fadeOut = 0.3,
                    role = 10021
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