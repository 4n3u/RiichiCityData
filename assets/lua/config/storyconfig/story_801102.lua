return {
    title = "story_801102_title",
    desc = "story_801102_desc",
    chapter_id = "801102",
    Controller = "AKCtrl",
    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    lan_set = {
        ["en"] = true,
        ["ko"] = true,
    },
    Actors = {
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- 赤木
        [30001] = {
            role_id = 20008,
            name = "story_role_name_801101",
            sex = 2,
            scale = {x = 0.93, y = 0.93},
            offset = {x = -180, y = 0}
        },
        -- 鹫巢
        [30002] = {
            role_id = 20009,
            name = "story_role_name_801102",
            sex = 2,
            scale = {x = 0.88, y = 0.88},
            offset = {x = -180, y = 0}
        },
        -- 天
        [30003] = {
            role_id = 20010,
            name = "story_role_name_801103",
            sex = 2,
            scale = {x = 0.9, y = 0.9},
            offset = {x = -60, y = 0}
        },
        -- 原田
        [30004] = {
            role_id = 20011,
            name = "story_role_name_801104",
            sex = 2,
            scale = {x = 0.9, y = 0.9},
            offset = {x = -100, y = 0}
        },
        [30019] = {
            role_id = 30019,
            model = 0,
            name = "story_role_name_801119",
            sex = 2
        },
        [40008] = {
            role_id = 40008,
            custom = "AK_match_08",
            sex = 2,
            scale = {x = 1,y = 1},
        },
        [40009] = {
            role_id = 40009,
            custom = "AK_match_09",
            sex = 2,
            scale = {x = 1,y = 1},
        },
        [40010] = {
            role_id = 40010,
            custom = "AK_match_10",
            sex = 2,
            scale = {x = 1,y = 1},
        },
        [40011] = {
            role_id = 40011,
            custom = "AK_match_11",
            sex = 2,
            scale = {x = 1,y = 1},
        },
        [40012] = {
            role_id = 40012,
            custom = "AK_match_12",
            sex = 2,
            scale = {x = 1,y = 1},
        },
        [40013] = {
            role_id = 40013,
            custom = "AK_match_13",
            sex = 2,
            scale = {x = 1,y = 1},
        },
    },

    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    scene = "bg_ak_3_1",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_think",
                    time = 2
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "AKSayDialog"
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 0,
            say = "story_801102_001",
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
            say = "story_801102_002"
        },
        {
            role = 0,
            say = "story_801102_003"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30003,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801102_004",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30003,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 30002,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801102_005",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30002,
                },
                {
                    delay = 0.5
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
            role = 0,
            say = "story_801102_006",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 30004,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801102_007",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_008",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_009",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_010",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_011",
            gray = "none",
            commends = {
                {
                    role = 30004,
                    state = "happy"
                }
            }
        },
        {
            role = 0,
            say = "story_801102_012",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_013",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_014",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_015",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_016",
            gray = "none"
        },
        -- 过渡
        {
            commends = {
                {
                    filter = "bg_black",
                    color = {0,0,0,1},
                    time = 2,
                    layer = "forward"
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2
                },
                {
                    fadeOut = 0,
                    role = 30004,
                },
                {
                    delay = 1
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            role = 0,
            say = "story_801102_017",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 0,
            say = "story_801102_018"
        },
        {
            role = 0,
            say = "story_801102_019"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30002,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801102_020",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30002,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 30004,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801102_021",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30004,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801102_022",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 30003,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801102_023",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_024",
            gray = "none"
        },
        
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30003,
                },
                {
                    delay = 0.5
                },
            }
        },
        {
            role = 0,
            say = "story_801102_025"
        },
        {
            role = 0,
            say = "story_801102_026"
        },
        -- 过渡
        {
            commends = {
                {
                    filter = "bg_black",
                    color = {0,0,0,1},
                    time = 2,
                    layer = "forward"
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 3
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            role = 0,
            say = "story_801102_027"
        },
        {
            role = 0,
            say = "story_801102_028"
        },
        {
            role = 0,
            say = "story_801102_029"
        },
        -- 牌局
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 40008,
                    fadePos = "center",
                    state = "jp"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801102_030",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_031",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_032",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_033",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_034",
            gray = "none"
        },
        {
            role = 30004,
            say = "story_801102_035",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_036",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_037",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_038",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_039",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_040",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_041",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_042",
            gray = "none"
        },
        -- 黑屏
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 30001,
            say = "story_801102_043",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    roleVoice = "d01_young",
                    role = 20008
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30004,
                    state = "however",
                    fadePos = "center"
                },
                {
                    action = "shake",
                    role = 30004,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30004,
            say = "story_801102_044"
        },
        {
            role = 0,
            say = "story_801102_045"
        },
        {
            role = 0,
            say = "story_801102_046"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30004
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    state = "normal",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30001,
            say = "story_801102_047",
            sayRoleName = "story_role_name_801101",
            commends = {
                {
                    roleVoice = "d02_young",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801102_048",
            commends = {
                {
                    roleVoice = "d03_young",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801102_049",
            commends = {
                {
                    roleVoice = "d04_young",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801102_050",
            commends = {
                {
                    roleVoice = "d05_young",
                    role = 20008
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
                    fadeIn = 0.3,
                    role = 30004,
                    state = "however",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30004,
            say = "story_801102_051",
            commends = {
                {
                    silentRole = true
                }
            }
        },
        {
            role = 0,
            say = "story_801102_052"
        },
        {
            role = 0,
            say = "story_801102_053"
        },
        {
            role = 0,
            say = "story_801102_054"
        },
        {
            role = 0,
            say = "story_801102_055"
        },
        {
            role = 0,
            say = "story_801102_056"
        },
        {
            role = 0,
            say = "story_801102_057"
        },
        {
            role = 0,
            say = "story_801102_058"
        },
        {
            role = 0,
            say = "story_801102_059"
        },
        {
            role = 0,
            say = "story_801102_060"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30004
                },
                {
                    scene = "bg_ak_3_1",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.3,
                    role = 40009,
                    state = "jp",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801102_061",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801102_062",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40009
                },
                {
                    fadeIn = 0,
                    role = 40010,
                    state = "jp",
                    fadePos = "center"
                }
            }
        },
        {
            role = 30004,
            say = "story_801102_063",
            gray = "none",
            commends = {
                {
                    roleVoice = "2001_1",
                    role = 20011
                },
                {
                    fadeOut = 0,
                    role = 40010
                },
                {
                    fadeIn = 0,
                    role = 40011,
                    state = "jp",
                    fadePos = "center"
                }
            }
        },
        {
            role = 0,
            say = "story_801102_064",
            gray = "none",
            commends = {
                {
                    silentRole = true
                }
            }
        },
        {
            role = 0,
            say = "story_801102_065",
            gray = "none",
            commends = {
                {
                    roleVoice = "2001_1",
                    role = 20011
                },
                {
                    fadeOut = 0,
                    role = 40011
                },
                {
                    fadeIn = 0,
                    role = 40012,
                    state = "jp",
                    fadePos = "center"
                }
            }
        },
        {
            role = 0,
            say = "story_801102_066",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801102_067",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801102_068",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801102_069",
            gray = "none",
        },
        {
            role = 30004,
            say = "story_801102_070",
            gray = "none",
            commends = {
                {
                    roleVoice = "2009_1",
                    role = 20011
                },
            }
        },
        {
            role = 0,
            say = "story_801102_071",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40012
                },
                {
                    fadeIn = 0,
                    role = 40013,
                    state = "jp",
                    fadePos = "center"
                }
            }
        },
        {
            role = 30004,
            say = "story_801102_072",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40013
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 30002,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30002,
            say = "story_801102_073"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30002
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30001,
            say = "story_801102_074"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 30003,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30003,
            say = "story_801102_075"
        },
        {
            role = 30003,
            say = "story_801102_076"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30003
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 30004,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30004,
            say = "story_801102_077"
        },
        {
            role = 0,
            say = "story_801102_078"
        },
        {
            role = 0,
            say = "story_801102_079"
        },
        {
            role = 0,
            say = "story_801102_080"
        },
        {
            role = 0,
            say = "story_801102_081"
        },
        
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
                    role = 30004
                },
                {
                    scene = "",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        }
    },
}