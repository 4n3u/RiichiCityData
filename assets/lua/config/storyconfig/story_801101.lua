-- 序章

return {
    title = "story_801101_title",
    desc = "story_801101_desc",
    chapter_id = "801101",
    Controller = "AKCtrl",
    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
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
            sex = 2,
            custom = "npc_30007"
        },
        [30006] = {
            role_id = 30006,
            model = 0,
            name = "story_role_name_801106",
            sex = 2,
            custom = "npc_30004"
        },
        [30023] = {
            role_id = 30023,
            model = 0,
            name = "story_role_name_800414",
            sex = 2,
        }
    },
    -- 角色ID暂用：
    -- 0：旁白
    -- 30001：赤木
    -- 30002：鹫巢
    -- 30003：天
    -- 30004：原田
    -- 30006：小混混
    -- 30019：店员（新增的NPC）
    -- 30023：路人

    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    scene = "bg_ak_6_1",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "amb_rain_1",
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
        -- 进场结束,对话开始展开
        {
            role = 0,
            say = "story_801101_001",
        },
        {
            role = 0,
            say = "story_801101_002"
        },
        {
            role = 0,
            say = "story_801101_003"
        },
        {
            role = 0,
            say = "story_801101_004"
        },
        {
            commends = {
                {
                    scene = "bg_black",
                    time = 1.5,
                    transition = "blur"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_801101_005"
        },
        {
            role = 0,
            say = "story_801101_006"
        },
        {
            role = 0,
            say = "story_801101_007"
        },
        {
            role = 0,
            say = "story_801101_008",
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30022,
                    fadePos = "center"
                },
            }
        },
        {
            role = 0,
            say = "story_801101_009",
            gray = "none",
        },
        {
            role = 0,
            say = "story_801101_010",
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    filter = "white",
                    color = { 255, 255, 255, 1 },
                    time = 3,
                    layer = "forward"
                },
                {
                    delay = 3
                },
                {
                    scene = "bg_ak_0_1",
                    time = 0
                },
                {
                    filter = "",
                    time = 3
                },
                {
                    delay = 3
                },
                {
                    fadeIn = 0.5,
                    role = 30003,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            sayRoleName = "story_role_name_0",
            role = 30003,
            say = "story_801101_011",
        },
        {
            role = 30003,
            say = "story_801101_012",
            state = "however"
        },
        {
            role = 30003,
            say = "story_801101_013",
            state = "however"
        },
        {
            role = 0,
            say = "story_801101_014"
        },
        {
            role = 0,
            say = "story_801101_015"
        },
        {
            role = 0,
            say = "story_801101_016",

        },
        {
            role = 0,
            say = "story_801101_017"
        },
        {
            role = 30003,
            say = "story_801101_018"
        },
        {
            role = 30003,
            say = "story_801101_019",
            state = "normal"
        },
        {
            role = 0,
            say = "story_801101_020"
        },
        {
            role = 0,
            say = "story_801101_021",
            commends = {
                {
                    bgm = "bgm_low_street",
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801101_022"
        },
        {
            role = 0,
            say = "story_801101_023"
        },
        {
            role = 0,
            say = "story_801101_024"
        },
        {
            jump = "Story_024_menu"
        }
    },
    Story_024_menu = {
        {
            menu = {
                {
                    text = "story_801101_024_1_1",
                    jump = "Story_024_1",
                    count = 1
                },
                {
                    text = "story_801101_024_2_1",
                    jump = "Story_024_2",
                    count = 1
                },
                {
                    text = "story_801101_024_3_1",
                    jump = "Story_024_3",
                    count = 1
                },
                {
                    text = "story_801101_025",
                    jump = "Story_026",
                    lock = 2
                }
            }
        }
    },
    Story_024_1 = {
        {
            role = 0,
            say = "story_801101_024_1_2"
        },
        {
            role = 0,
            say = "story_801101_024_1_3"
        },
        {
            jump = "Story_024_menu"
        }
    },
    Story_024_2 = {
        {
            role = 0,
            say = "story_801101_024_2_2"
        },
        {
            role = 30023,
            say = "story_801101_024_2_3"
        },
        {
            role = 30023,
            say = "story_801101_024_2_4"
        },
        {
            role = 30023,
            say = "story_801101_024_2_5"
        },
        {
            role = 30023,
            say = "story_801101_024_2_6"
        },
        {
            role = 30023,
            say = "story_801101_024_2_7"
        },
        {
            jump = "Story_024_menu"
        }
    },
    Story_024_3 = {
        {
            role = 30003,
            say = "story_801101_024_3_2",
            sayRoleName = "story_role_name_801103"
        },
        {
            role = 30003,
            say = "story_801101_024_3_3"
        },
        {
            role = 30003,
            say = "story_801101_024_3_4"
        },
        {
            role = 30003,
            say = "story_801101_024_3_5"
        },
        {
            role = 30003,
            say = "story_801101_024_3_6"
        },
        {
            role = 30003,
            say = "story_801101_024_3_7"
        },
        {
            jump = "Story_024_menu"
        }
    },
    Story_026 = {
        {
            role = 30003,
            say = "story_801101_026"
        },
        {
            role = 30003,
            say = "story_801101_027"
        },
        {
            commends = {
                {
                    move = "right_4",
                    time = 1,
                    role = 30003
                },
                {
                    delay = 0.7
                },
                {
                    fadeOut = 0.3,
                    role = 30003
                },
                {
                    delay = 0.7
                },
                {
                    filter = "bg_black",
                    color = {0,0,0,1},
                    time = 1.5,
                    layer = "forward"
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 1.5
                },
                {
                    fadeIn = 0,
                    role = 30003,
                    fadePos = "left_4"
                },
                {
                    move = "center",
                    role = 30003,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 30003,
            say = "story_801101_028",
            state = "angry",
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
                }
            }
        },
        {
            role = 30003,
            say = "story_801101_029"
        },
        {
            role = 30003,
            say = "story_801101_030"
        },
        -- 原田在这闪现一下
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30003
                },
                {
                    delay = 0.3
                },
                {
                    sayDisplay = false
                },
                {
                    fadeIn = 0.3,
                    role = 30004,
                    fadePos = "center"
                },
                {
                    delay = 1
                },
                {
                    move = "right_4",
                    role = 30004,
                    time = 0.7
                },
                {
                    delay = 0.5
                },
                {
                    fadeOut = 0.3,
                    role = 30004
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
            say = "story_801101_031"
        },
        {
            role = 30003,
            say = "story_801101_032"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 30003,
                    time = 0.5
                },
                {
                    delay = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 30003
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801101_033"
        },
        {
            role = 0,
            say = "story_801101_034"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    scene = "bg_ak_2_1",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 0,
            say = "story_801101_035",
            commends = {
                {
                    bgm = "bgm_think",
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801101_036"
        },
        {
            role = 0,
            say = "story_801101_037"
        },
        {
            role = 0,
            say = "story_801101_038",
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30004,
                    fadePos = "left_1",
                    state = "angry"
                },
                {
                    fadeIn = 0.3,
                    role = 30019,
                    fadePos = "center"
                }
            }
        },
        {
            sayRoleName = "story_role_name_801105",
            role = 30004,
            say = "story_801101_039"
        },
        {
            role = 30019,
            say = "story_801101_040",
            state = "normal"
        },
        {
            sayRoleName = "story_role_name_801105",
            role = 30004,
            say = "story_801101_041"
        },
        {
            sayRoleName = "story_role_name_801105",
            role = 30004,
            say = "story_801101_042"
        },
        {
            sayRoleName = "story_role_name_801105",
            role = 30004,
            say = "story_801101_043"
        },
        {
            role = 30019,
            say = "story_801101_044"
        },
        {
            sayRoleName = "story_role_name_801105",
            role = 30004,
            say = "story_801101_045"
        },
        {
            role = 0,
            gray = "none",
            say = "story_801101_046",
            commends = {
                {
                    move = "right_1",
                    role = 30019,
                    time = 0.3
                },
                {
                    move = "right_4",
                    role = 30004,
                    time = 1
                }
            }
        },
        {
            role = 30003,
            say = "story_801101_047"
        },
        {
            commends = {
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801101_048",
            commends = {
                {
                    soundEffect = "se_door_open_heavy"
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30006,
                    fadePos = "right_4"
                },
                {
                    move = "right_2",
                    role = 30006,
                    time = 0.5
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801101_049",
        },
        {
            role = 0,
            say = "story_801101_050"
        },
        {
            role = 30006,
            say = "story_801101_051"
        },
        {
            role = 30006,
            say = "story_801101_052"
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 30006,
                    time = 1
                },
                {
                    delay = 0.7
                },
                {
                    fadeOut = 0.3,
                    role = 30006,
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801101_053"
        },
        {
            role = 0,
            say = "story_801101_054"
        },
        {
            role = 30019,
            say = "story_801101_055"
        },
        {
            role = 30019,
            say = "story_801101_056"
        },
        {
            sayRoleName = "story_role_name_801105",
            role = 30004,
            say = "story_801101_057"
        },
        {
            role = 0,
            say = "story_801101_058"
        },
        -- 切换场景：包间
        {
            commends = {
                {
                    scene = "bg_ak_3_1",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801101_059"
        },
        {
            role = 0,
            say = "story_801101_060",
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "center",
                    state = "however"
                }
            }
        },
        {
            role = 0,
            say = "story_801101_061"
        },
        {
            sayRoleName = "story_role_name_801107",
            role = 30001,
            say = "story_801101_062"
        },
        {
            sayRoleName = "story_role_name_801107",
            role = 30001,
            say = "story_801101_063"
        },
        {
            commends = {
                {
                    move = "right_1",
                    role = 30001,
                    time = 0.5
                },
                {
                    fadeIn = 0,
                    role = 30004,
                    fadePos = "left_4"
                },
                {
                    move = "left_1",
                    role = 30004,
                    time = 0.5,
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            sayRoleName = "story_role_name_801105",
            role = 30004,
            say = "story_801101_064"
        },
        {
            role = 0,
            say = "story_801101_065",
            commends = {
                {
                    role = 30001,
                    state = "normal"
                }
            }
        },
        {
            role = 0,
            say = "story_801101_066"
        },
        {
            role = 0,
            say = "story_801101_067"
        },
        {
            role = 0,
            say = "story_801101_068"
        },
        {
            sayRoleName = "story_role_name_801105",
            role = 30004,
            say = "story_801101_069",
            state = "happy"
        },
        {
            role = 30001,
            say = "story_801101_070",
            sayRoleName = "story_role_name_801101"
        },
        {
            sayRoleName = "story_role_name_801105",
            role = 30004,
            say = "story_801101_071",
            state = "normal"
        },
        {
            role = 0,
            say = "story_801101_072"
        },
        {
            sayRoleName = "story_role_name_801105",
            role = 30004,
            say = "story_801101_073"
        },
        {
            sayRoleName = "story_role_name_801104",
            role = 30004,
            say = "story_801101_074"
        },
        {
            role = 30004,
            say = "story_801101_075",
            state=  "happy"
        },
        {
            role = 30001,
            say = "story_801101_076",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801101_077"
        },
        {
            role = 0,
            say = "story_801101_078"
        },
        {
            role = 0,
            say = "story_801101_079",
            commends = {
                {
                    role = 30004,
                    state = "angry"
                }
            }
        },
        {
            role = 30004,
            say = "story_801101_080"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 30003,
                    fadePos = "center",
                    state=  "happy"
                },
                {
                    move = "left_2",
                    time = 0.3,
                    role = 30004
                },
                {
                    move = "right_2",
                    time = 0.3,
                    role = 30001
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30003,
            say = "story_801101_081"
        },
        {
            role = 30003,
            say = "story_801101_082",
            state = "normal"
        },
        {
            role = 30004,
            say = "story_801101_083",
            state=  "happy"
        },
        {
            role = 30004,
            say = "story_801101_084"
        },
        {
            role = 30004,
            say = "story_801101_085"
        },
        {
            role = 30003,
            say = "story_801101_086",
            state = "normal"
        },
        {
            role = 30003,
            say = "story_801101_087"
        },
        {
            role = 30003,
            say = "story_801101_088"
        },
        {
            role = 30003,
            say = "story_801101_089"
        },
        {
            role = 30001,
            say = "story_801101_090",
            state = "WEIXIAO"
        },
        {
            role = 30001,
            say = "story_801101_091"
        },
        {
            role = 30001,
            say = "story_801101_092"
        },
        {
            role = 30001,
            say = "story_801101_093"
        },
        {
            role = 30003,
            say = "story_801101_094",
            state = "normal"
        },
        {
            role = 30003,
            say = "story_801101_095"
        },
        {
            commends = {
                {
                    scene = "bg_ak_3_2",
                    time = 0,
                    roleOut = false
                },
                {
                    soundEffect = "se_lighting"
                },
                {
                    pauseBgm = true
                },
                {
                    filter = "white",
                    color = {255,255,255,1},
                    time = 0.3,
                    layer = "forward"
                },
                {
                    delay = 0.3
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    fadeOut = 0.3,
                    role = 30003
                },
                {
                    fadeOut = 0.3,
                    role = 30004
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
            role = 0,
            say = "story_801101_096"
        },
        {
            role = 0,
            say = "story_801101_097"
        },
        {
            role = 0,
            say = "story_801101_098"
        },
        {
            role = 0,
            say = "story_801101_099"
        },
        {
            role = 0,
            say = "story_801101_100"
        },
        {
            role = 30002,
            say = "story_801101_101"
        },
        -- 切换场景：黑屏
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30002,
                },
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 2.5
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 3
                },
                {
                    fadeIn = 0.5,
                    role = 30003,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30003,
            say = "story_801101_102"
        },
        {
            role = 30003,
            say = "story_801101_103"
        },
        {
            role = 30003,
            say = "story_801101_104"
        },
        {
            role = 30003,
            say = "story_801101_105"
        },
        {
            role = 30003,
            say = "story_801101_106"
        },
        {
            role = 30003,
            say = "story_801101_107"
        },
        {
            role = 30003,
            say = "story_801101_108"
        },
        {
            role = 30003,
            say = "story_801101_109"
        },
        {
            role = 30003,
            say = "story_801101_110"
        },
        {
            role = 30003,
            say = "story_801101_111"
        },
        {
            role = 30003,
            say = "story_801101_112"
        },
        {
            role = 30003,
            say = "story_801101_113"
        },
        {
            role = 30003,
            say = "story_801101_114"
        },
        {
            role = 30003,
            say = "story_801101_115"
        },
        {
            role = 30003,
            say = "story_801101_116"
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
                    role = 30003
                },
                {
                    delay = 2
                }
            }
        }
    }
}
