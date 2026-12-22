return {
    title = "story_800301_title",
    desc = "story_800301_desc",
    chapter_id = "800301",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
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
        [99999] = {
            role_id = 0,
            model = 0,
            name = "story_role_name_800301",
            sex = 1
        },
    },

    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    scene = "bg_activity_room",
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
            commends = {
                {
                    bgm = "bgm_doubt",
                    time = 3,
                    auto = true
                },
                {
                    fadeIn = 0.5,
                    fadePos = "center",
                    role = 10024
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 进场结束,对话开始展开
        {
            role = 10024,
            say = "story_800301_001",
            bubble = "surprise",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 99999,
            say = "story_800301_002"
        },
        {
            role = 99999,
            say = "story_800301_003"
        },
        {
            role = 10024,
            say = "story_800301_004"
        },
        {
            role = 99999,
            say = "story_800301_005"
        },
        {
            role = 10024,
            say = "story_800301_006"
        },
        {
            role = 99999,
            say = "story_800301_007"
        },
        {
            role = 99999,
            say = "story_800301_008"
        },
        {
            role = 10024,
            say = "story_800301_009",
            bubble = "angry",
            commends = {
                {
                    soundEffect = "se_bubble_angry"
                }
            }
        },
        {
            role = 99999,
            say = "story_800301_010"
        },
        {
            role = 10024,
            say = "story_800301_011"
        },
        {
            role = 10024,
            say = "story_800301_012",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10024,
            say = "story_800301_013",
            state = "smile"
        },
        {
            role = 10024,
            say = "story_800301_014"
        },
        {
            role = 99999,
            say = "story_800301_015"
        },
        {
            commends = {
                {
                    move = "center",
                    role = 99999,
                    effect = "run",
                    time = 0.1
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            commends = {
                {
                    state = "angry",
                    role = 10024
                },
                {
                    bubble = "shock",
                    role = 10024
                },
                {
                    action = "shake",
                    role = 10024,
                    time = 0.3,
                    count = 10
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    soundEffect = "se_hit"
                },
                {
                    delay = 0.5
                }
            },
        },
        {
            role = 0,
            say = "story_800301_016",
            
        },
        {
            role = 0,
            say = "story_800301_017"
        },
        {
            role = 0,
            say = "story_800301_018"
        },
        {
            role = 0,
            say = "story_800301_019"
        },
        {
            role = 0,
            say = "story_800301_020"
        },
        {
            role = 0,
            say = "story_800301_021"
        },
        -- 角色、UI退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10024
                },
                {
                    fadeOut = 0.3,
                    role = 99999
                },
                {
                    uiDisplay = false,
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 此处进行了场景切换
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    scene = "",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    scene = "bg_livingroom",
                    transition = "transition",
                    time = 1.5,
                    roleOut = false
                },
                {
                    delay = 2
                }
            }
        },
        -- 场景切换成功，UI和角色重新进场
        -- ##### 开门关门音效 ######
        -- 此处通过钰烛慢慢走进中心点表现钰烛从室外彷徨进入室内的效果
        {
            commends = {
                {
                    soundEffect = "se_door_open",
                },
                {
                    uiDisplay = true
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0,
                    role = 10024,
                    fadePos = "left_4",
                    state = "normal"
                },
                {
                    move = "left_3",
                    role = 10024,
                    time  = 0.5
                },
                {
                    delay = 1.2
                },
            }
        },
        {
            commends = {
                {
                    move = "left_2",
                    role = 10024,
                    time = 0.8
                },
                {
                    delay = 1.3
                }
            }
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 10024,
                    time = 0.9
                },
                {
                    delay = 1.7
                }
            }
        },
        {
            commends = {
                {
                    move = "center",
                    role = 10024,
                    time = 0.7
                },
                {
                    delay = 1.5
                }
            }
        },
        -- 做一个下蹲动作表示进入到室内的整个动作流程完成
        {
            commends = {
                {
                    action = "squat",
                    role = 10024,
                    time = 1,
                    count = 1
                },
                {
                    delay = 2
                }
            }
        },
        -- 角色已经进入视觉中心，对话框出现，对话开始展开
        {
            role = 10024,
            say = "story_800301_022",
            bubble = "however",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    soundEffect = "se_bubble_however"
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
            }
        },
        {
            menu = {
                {
                    text = "story_800301_023",
                    jump = "Story_024"
                }
            }
        }
    },
    Story_024 = {
        {
            role = 10024,
            say = "story_800301_024"
        },
        {
            role = 0,
            say = "story_800301_025"
        },
        {
            menu = {
                {
                    text = "story_800301_026_1_1",
                    jump = "Story_026_1"
                },
                {
                    text = "story_800301_026_2_1",
                    jump = "Story_026_2"
                }
            }
        }
    },
    Story_026_1 = {
        {
            role = 10024,
            say = "story_800301_026_1_2",
        },
        {
            jump = "Story_027"
        }
    },
    Story_026_2 = {
        {
            role = 10024,
            say = "story_800301_026_2_2",
        },
        {
            jump = "Story_027"
        }
    },
    Story_027 = {
        {
            menu = {
                {
                    text = "story_800301_027",
                    jump = "Story_028"
                }
            }
        }
    },
    Story_028 = {
        -- 通过bubble - however来进行节奏的暂缓，表示钰烛略微的迟疑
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
                    delay = 1.5
                }
            }
        },
        {
            role = 10024,
            say = "story_800301_028"
        },
        {
            role = 0,
            say = "story_800301_029"
        },
        {
            menu = {
                {
                    text = "story_800301_030_1_1",
                    jump = "Story_030_1"
                },
                {
                    text = "story_800301_030_2_1",
                    jump = "Story_030_2"
                }
            }
        }
    },
    Story_030_1 = {
        {
            role = 10024,
            say = "story_800301_030_1_2"
        },
        -- 爱丽丝登场
        {
            commends = {
                {
                    role = 10010,
                    fadeIn = 0,
                    fadePos = "right_4"
                },
                {
                    move = "right_1",
                    role = 10010,
                    time = 0.3
                },
                {
                    move = "left_1",
                    role = 10024,
                    time = 0.3,
                    state = "however"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10010,
            say = "story_800301_030_1_3"
        },
        {
            jump = "Story_031"
        }
    },
    Story_030_2 = {
        {
            role = 10024,
            say = "story_800301_030_2_2"
        },
        -- 爱丽丝登场
        {
            commends = {
                {
                    role = 10010,
                    fadeIn = 0,
                    fadePos = "right_4"
                },
                {
                    move = "right_1",
                    role = 10010,
                    time = 0.3
                },
                {
                    move = "left_1",
                    role = 10024,
                    time = 0.3,
                    state = "however"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10010,
            say = "story_800301_030_2_3"
        },
        {
            jump = "Story_031"
        }
    },
    Story_031 = {
        {
            role = 10024,
            say = "story_800301_031"
        },
        {
            role = 10010,
            say = "story_800301_032",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        {
            role = 10024,
            say = "story_800301_033",
            state = "shy",
        },
        {
            menu = {
                {
                    text = "story_800301_034",
                    jump = "Story_035"
                }
            }
        }
    },
    Story_035 = {
        {
            role = 10010,
            say = "story_800301_035",
            bubble = "kirakira",
            commends = {
                {
                    role = 10024,
                    state = "normal"
                },
                {
                    soundEffect = "se_bubble_kirakira"
                }
            }
        },
        {
            role = 10010,
            say = "story_800301_036"
        },
        {
            role = 10010,
            say = "story_800301_037"
        },
        {
            role = 10024,
            say = "story_800301_038"
        },
        {
            menu = {
                {
                    text = "story_800301_039_1_1",
                    jump = "Story_039_1"
                },
                {
                    text = "story_800301_039_2_1",
                    jump = "Story_039_2"
                }
            }
        }
    },
    Story_039_1 = {
        {
            role = 10024,
            say = "story_800301_039_1_2"
        },
        {
            jump = "Story_040"
        }
    },
    Story_039_2 = {
        {
            role = 10024,
            say = "story_800301_039_2_2"
        },
        {
            jump = "Story_040"
        }
    },
    Story_040 = {
        {
            role = 10010,
            say = "story_800301_040",
            bubble = "happy",
        },
        {
            role = 10024,
            say = "story_800301_041"
        },
        {
            role = 10010,
            say = "story_800301_042",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 10024,
            say = "story_800301_043",
            state = "shy"
        },
        {
            role = 0,
            say = "story_800301_044"
        },
        {
            menu = {
                {
                    text = "story_800301_045",
                    jump = "Story_046"
                }
            }
        }
    },
    Story_046 = {
        {
            role = 10024,
            say = "story_800301_046",
            state = "however"
        },
        {
            role = 10010,
            say = "story_800301_047"
        },
        {
            role = 10010,
            say = "story_800301_048"
        },
        {
            role = 10010,
            say = "story_800301_049"
        },
        {
            role = 10010,
            say = "story_800301_050"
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