return {
    title = "story_800308_title",
    desc = "story_800308_desc",
    chapter_id = "800308",

    GlobalPath = {
        ImgPath = "../storyImg",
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
            role_id = 10010,
            model = 0,
            skin_id = 1001004,
            name = "role_name_10010"
        },
        [99998] = {
            role_id = 10021,
            model = 0,
            skin_id = 1002104,
            name = "role_name_10021"
        },
        [99997] = {
            role_id = 10022,
            model = 0,
            skin_id = 1002203,
            name =  "role_name_10022"
        },
        [99996] = {
            role_id = 10024,
            model = 0,
            skin_id = 1002402,
            name = "role_name_10024"
        }
    },


    StoryStart = {
        -- 入场
        {
            commends = {
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    scene = "bg_music_room",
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
                    bgm = "bgm_music_room",
                    time = 3,
                    auto = true
                },
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "right_1",
                    state = "however"
                },
                {
                    fadeIn = 0.5,
                    role = 10010,
                    fadePos = "right_2"
                },
                {
                    fadeIn = 0.5,
                    role = 10022,
                    fadePos = "left_2",
                    state = "however"
                },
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
            role = 10021,
            say = "story_800308_001",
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
            say = "story_800308_002"
        },
        {
            role = 10022,
            say = "story_800308_003"
        },
        {
            role = 10010,
            say = "story_800308_004"
        },
        {
            role = 10024,
            say = "story_800308_005"
        },
        {
            role = 10024,
            say = "story_800308_006"
        },
        {
            role = 0,
            say = "story_800308_007"
        },
        {
            role = 10024,
            say = "story_800308_008"
        },
        {
            role = 10024,
            say = "story_800308_009"
        },
        {
            role = 10024,
            say = "story_800308_010"
        },
        {
            role = 10024,
            say = "story_800308_011"
        },
        {
            role = 10024,
            say = "story_800308_012"
        },
        {
            role = 10024,
            say = "story_800308_013"
        },
        {
            role = 10024,
            say = "story_800308_014"
        },
        {
            role = 10024,
            say = "story_800308_015"
        },
        {
            role = 10021,
            say = "story_800308_016",
            state = "smile"
        },
        {
            role = 10024,
            state = "however",
            say = "story_800308_017"
        },
        {
            role = 10022,
            say = "story_800308_018",
            state = "angry"
        },
        {
            role = 10021,
            say = "story_800308_019"
        },
        {
            role = 10021,
            say = "story_800308_020"
        },
        {
            role = 10022,
            say = "story_800308_021",
            state = "smile"
        },
        {
            role = 10024,
            say = "story_800308_022",
            state = "however"
        },
        {
            role = 10024,
            say = "story_800308_023"
        },
        {
            role = 10010,
            say = "story_800308_024",
            bubble = "happy"
        },
        {
            role = 10024,
            say = "story_800308_025"
        },
        {
            role = 10010,
            say = "story_800308_026"
        },
        {
            role = 10010,
            say = "story_800308_027"
        },
        {
            role = 10010,
            say = "story_800308_028"
        },
        {
            role = 10024,
            say = "story_800308_029",
            bubble = "shock"
        },
        {
            role = 10022,
            say = "story_800308_030"
        },
        {
            role = 10021,
            say = "story_800308_031"
        },
        {
            role = 10024,
            say = "story_800308_032",
            state = "shy",
            bubble = "shy"
        },
        {
            role = 10010,
            say = "story_800308_033"
        },
        {
            role = 10010,
            say = "story_800308_034"
        },
        {
            role = 10021,
            say = "story_800308_035"
        },
        {
            role = 10022,
            say = "story_800308_036"
        },
        {
            role = 10024,
            say = "story_800308_037",
            state = "normal"
        },
        {
            role = 10010,
            say = "story_800308_038"
        },
        {
            role = 10024,
            say = "story_800308_039"
        },
        {
            role = 10010,
            say = "story_800308_040"
        },
        {
            role = 10024,
            say = "story_800308_041"
        },
        {
            role = 10010,
            say = "story_800308_042"
        },
        -- 场景切换
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10024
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
                    role = 10010
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 场景切换至准备室
        {
            commends = {
                {
                    scene = "bg_readyroom",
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
            say = "story_800308_043",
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
            menu = {
                {
                    text = "story_800308_044",
                    jump = "Story_045"
                }
            }
        }
    },
    Story_045 = {
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 99999,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.5,
                    role = 99998,
                    fadePos = "right_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 99999,
            say = "story_800308_045"
        },
        {
            role = 99999,
            say = "story_800308_046"
        },
        {
            role = 99998,
            say = "story_800308_047",
            state = "smile"
        },
        {
            role = 99998,
            say = "story_800308_048"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 99999
                },
                {
                    fadeOut = 0.3,
                    role = 99998
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 99996,
                    fadePos = "right_1"
                },
                {
                    fadeIn = 0.5,
                    role = 99997,
                    fadePos = "left_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 99997,
            say = "story_800308_049"
        },
        {
            role = 99997,
            say = "story_800308_050",
            state = "smile"
        },
        {
            role = 99996,
            say = "story_800308_051",
            state = "normal"
        },
        {
            role = 99996,
            say = "story_800308_052",
            state = "however"
        },
        {
            role = 99996,
            say = "story_800308_053"
        },
        {
            role = 99996,
            say = "story_800308_054",
            state = "smile"
        },
        -- #### CG 插入 ####
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 99996
                },
                {
                    fadeOut = 0.3,
                    role = 99997
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    pauseBgm = true,
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        -- CG+运镜
        {
            commends = {
                {
                    bgm = "bgm_bang",
                    time = 3,
                    auto = true
                },
                {
                    scene = "bg_bang",
                    transition = "black",
                    time = 0.5
                },
                {
                    shot = {
                        {
                            path = {81},
                            type = "curve",
                            time = 0,
                            focal = 2
                        },
                        {
                            path = {81,70},
                            type = "curve",
                            time = 3,
                            focal = 2
                        }
                    }
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            commends = {
                {
                    scene = "black",
                    time = 0.7,
                    transition = "black"
                },
                {
                    delay = 0.7
                }
            },
        },
        {
            commends = {
                {
                    scene = "bg_bang",
                    time = 0.5,
                    transition = "blur"
                },
                {
                    shot = {
                        {
                            path = {11},
                            focal = 1.5,
                            time = 0
                        },
                        {
                            path = {11,19},
                            focal = 1.5,
                            time = 3
                        }
                    }
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            commends = {
                {
                    scene = "black",
                    time = 0.7,
                    transition = "black"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_bang",
                    time = 0.5,
                    transition = "blur"
                },
                {
                    shot = {
                        {
                            path = {203},
                            focal = 2,
                            time = 0
                        },
                        {
                            path = {203,208},
                            focal = 1.9,
                            time = 4
                        }
                    }
                },
                {
                    delay = 3.5
                }
            }
        },
        {
            commends = {
                {
                    scene = "black",
                    time = 0.7,
                    transition = "black"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_bang",
                    time = 0.5,
                    transition = "blur"
                },
                {
                    shot = {
                        {
                            path = {0},
                            focal = 1.5,
                            time = 0
                        },
                        {
                            path = {0},
                            focal = 1,
                            time = 2
                        }
                    }
                },
                {
                    delay = 1.5
                }
            },
        },
        -- 运镜结束
        {
            role = 99996,
            say = "story_800308_055",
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
            role = 99996,
            say = "story_800308_056"
        },
        {
            role = 99996,
            say = "story_800308_057"
        },
        {
            role = 99996,
            say = "story_800308_058"
        },
        {
            role = 99996,
            say = "story_800308_059"
        },
        {
            role = 99996,
            say = "story_800308_060"
        },
        {
            role = 99996,
            say = "story_800308_061"
        },
        {
            role = 99996,
            say = "story_800308_062"
        },
        -- 淡出
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 0.3
                }
            },
        },
        {
            commends = {
                {
                    scene = "",
                    transition = "blur",
                    time = 2
                },
                {
                    setSayDialog = "NarrationSayDialog"
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            role = 99996,
            say = "story_800308_063"
        },
        {
            role = 99996,
            say = "story_800308_064"
        },
        {
            role = 99996,
            say = "story_800308_065"
        },
        {
            role = 99996,
            say = "story_800308_066"
        },
        {
            role = 99996,
            say = "story_800308_067"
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
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        }
    },
}