return {
    title = "story_801011_title",
    desc = "story_801011_desc",
    chapter_id = "801011",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    lan_set = {
        ["en"] = true,
        ["ko"] = true,
        ["cn"] = true,
        ["chs"] = true,
    },
    Actors = {
        -- 旁白
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- 葵 - 觉醒
        [1002901] = {
            role_id = 10029,
            skin_id = 1002901,
            name = "role_name_10029",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -60, y = -80}
        },
        -- 如月
        [1003502] = {
            role_id = 10035,
            skin_id = 1003502,
            name = "role_name_10035",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -100, y = -40 }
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
        [30002] = {
            role_id = 30002,
            name = "role_name_10041_2",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = 0, y = 0},
            custom = "npc_10041_2",
            custom_head = true
        },
        -- 影之狐
        [30006] = {
            role_id = 30006,
            name = "story_role_name_801003",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -30, y = 0},
            custom = "3rd_monster_4"
        },
        -- 女怨灵
        [30007] = {
            role_id = 30007,
            name = "story_role_name_801004",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 30, y = -20 },
            custom = "3rd_monster_1"
        },
        -- 女路人
        [30009] = {
            role_id = 30009,
            name = "story_role_name_801006",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 40, y = -100 },
            custom = "3rd_npc_3"
        },
        -- 好奇的男人
        [30010] = {
            role_id = 30010,
            name = "story_role_name_801007",
            sex = 2,
            scale = { x = 1.1, y = 1.1 },
            offset = { x = 0, y = -100 },
            custom = "3rd_npc_4"
        },
        -- 男怨灵
        [30011] = {
            role_id = 30011,
            name = "story_role_name_801004",
            sex = 2,
            scale = { x = 1, y = 1 },
            offset = { x = 10, y = 0 },
            custom = "3rd_monster_2"
        },
        -- 男怨灵
        [3001101] = {
            role_id = 30011,
            name = "story_role_name_801004",
            sex = 2,
            scale = { x = 1, y = 1 },
            offset = { x = 10, y = 0 },
            custom = "3rd_monster_2"
        },
        -- 男怨灵
        [3001102] = {
            role_id = 30011,
            name = "story_role_name_801004",
            sex = 2,
            scale = { x = 1, y = 1 },
            offset = { x = 10, y = 0 },
            custom = "3rd_monster_2"
        },
        -- 男怨灵
        [3001103] = {
            role_id = 30011,
            name = "story_role_name_801004",
            sex = 2,
            scale = { x = 1, y = 1 },
            offset = { x = 10, y = 0 },
            custom = "3rd_monster_2"
        },
        -- 男怨灵
        [3001104] = {
            role_id = 30011,
            name = "story_role_name_801004",
            sex = 2,
            scale = { x = 1, y = 1 },
            offset = { x = 10, y = 0 },
            custom = "3rd_monster_2"
        },
        -- 灵火
        [40009] = {
            role_id = 40009,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 0, y = 0},
            custom = "3rd_item_9"
        },
        [99999] = {
            role_id = 99999,
            custom = "3rd_end1_text",
            sex = 1,
            scale = {x = 1,y = 1},
        },
        [99998] = {
            role_id = 99998,
            custom = "3rd_end1_text2",
            sex = 1,
            scale = {x = 1,y = 1},
        },
        [99997] = {
            role_id = 99998,
            custom = "3rd_end1_item",
            sex = 1,
            scale = {x = 1,y = 1},
        },
        [99996] = {
            role_id = 99996,
            custom = "3rd_end1_item",
            sex = 1,
            scale = {x = 1,y = 1},
        },
        [30016] = {
            role_id = 30016,
            name = "story_role_name_801012",
            sex = 1,
            scale = {x = 1.2,y = 1.2},
            offset = {x = -40, y = 0},
            custom = "3rd_monster_5"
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
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_8010_6",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "amb_forset_terrorSE",
                    time = 2
                },
                {
                    skipTo = "Story_SkipTo1"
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
                    role = 30001,
                    fadePos = "right_1",
                    state = "however"
                },
                {
                    fadeIn = 0.5,
                    role = 1003502,
                    fadePos = "left_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1003502,
            say = "story_801011_001",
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
                    text = "story_801011_002",
                    jump = "Story_004"
                },
                {
                    text = "story_801011_003",
                    jump = "Story_004"
                }
            }
        }
    },
    Story_004 = {
        {
            role = 1003502,
            say = "story_801011_004",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801011_005",
        },
        {
            role = 1003502,
            say = "story_801011_006",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801011_007"
        },
        {
            role = 30001,
            say = "story_801011_008"
        },
        {
            role = 30001,
            say = "story_801011_009",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801011_010",
                    jump = "Story_011"
                }
            }
        }
    },
    Story_011 = {
        {
            role = 30001,
            say = "story_801011_011"
        },
        {
            role = 1003502,
            say = "story_801011_012"
        },
        {
            commends = {
                {
                    soundEffect = "se_footstep_field"
                },
                {
                    sayDisplay = false
                },
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    fadeOut = 0.3,
                    role = 1003502
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_shrine_night",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 1003502,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1003502,
            say = "story_801011_013",
            commends = {
                {
                    roleVoice = "6009",
                    role = 10035
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801011_014",
                    jump = "Story_015"
                }
            },
        }
    },
    Story_015 = {
        {
            role = 1003502,
            say = "story_801011_015"
        },
        {
            role = 1003502,
            say = "story_801011_016",
            state = "however"
        },
        {
            role = 1003502,
            say = "story_801011_017"
        },
        {
            role = 1003502,
            say = "story_801011_018",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801011_019",
            state = "angry"
        },
        {
            menu = {
                {
                    text = "story_801011_020_1_1",
                    jump = "Story_020_1"
                },
                {
                    text = "story_801011_020_2_1",
                    jump = "Story_020_2"
                },
            },
        }
    },
    Story_020_1 = {
        {
            role = 1003502,
            say = "story_801011_020_1_2",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801011_020_1_3",
            state = "smile"
        },
        {
            jump = "Story_021"
        }
    },
    Story_020_2 = {
        {
            role = 1003502,
            say = "story_801011_020_2_2",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801011_020_2_3",
            state = "angry"
        },
        {
            jump = "Story_021"
        }
    },
    Story_021 = {
        {
            role = 1003502,
            say = "story_801011_021",
            state = "angry"
        },
        {
            role = 1003502,
            say = "story_801011_022",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_801011_023",
                    jump = "Story_024"
                }
            }
        }
    },
    Story_024 = {
        {
            role = 1003502,
            say = "story_801011_024",
            state = "normal"
        },
        {
            role = 1003502,
            say = "story_801011_025"
        },
        {
            role = 1003502,
            say = "story_801011_026",
            state = "angry"
        },
        {
            role = 0,
            say = "story_801011_027",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1003502,
                }
            }
        },
        {
            role = 0,
            say = "story_801011_028"
        },
        {
            role = 0,
            say = "story_801011_029"
        },
        {
            role = 0,
            say = "story_801011_030"
        },
        {
            role = 0,
            say = "story_801011_031"
        },
        {
            role = 1002901,
            say = "story_801011_032",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    roleVoice = "6009",
                    role = 10029
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801011_033",
                    jump = "Story_034"
                }
            }
        }
    },
    Story_034 = {
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 1002901,
                    fadePos = "center",
                    state = "smile"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1002901,
            say = "story_801011_034",
            sayRoleName = "role_name_10029"
        },
        {
            role = 1002901,
            say = "story_801011_035"
        },
        {
            role = 1002901,
            say = "story_801011_036"
        },
        {
            menu = {
                {
                    text = "story_801011_037",
                    jump = "Story_039"
                },
                {
                    text = "story_801011_038",
                    jump = "Story_039"
                },
            }
        }
    },
    Story_039 = {
        {
            role = 1002901,
            say = "story_801011_039",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801011_040",
            state = "shy",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 0,
            say = "story_801011_041"
        },
        {
            role = 1002901,
            say = "story_801011_042",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801011_043",
                    jump = "Story_045"
                },
                {
                    text = "story_801011_044",
                    jump = "Story_045"
                },
            }
        }
    },
    Story_045 = {
        {
            role = 1002901,
            say = "story_801011_045"
        },
        {
            role = 1002901,
            say = "story_801011_046",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801011_047",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801011_048",
            state = "smile"
        },
        {
            role = 1002901,
            say = "story_801011_049"
        },
        {
            role = 0,
            say = "story_801011_050"
        },
        {
            role = 0,
            say = "story_801011_051"
        },
        {
            menu = {
                {
                    text = "story_801011_052_1_1",
                    jump = "Story_052_1",
                    lockPlotId = 15
                },
                {
                    text = "story_801011_052_2_1",
                    jump = "Story_052_2",
                    lockPlotId = 12
                },
            }
        }
    },
    Story_SkipTo1 = {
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
            commends = {
                {
                    scene = "bg_shrine_night",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "amb_forset_terrorSE"
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 1002901,
                    state = "shy",
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1002901,
            say = "story_801011_045"
        },
        {
            role = 1002901,
            say = "story_801011_046",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801011_047",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801011_048",
            state = "smile"
        },
        {
            role = 1002901,
            say = "story_801011_049"
        },
        {
            role = 0,
            say = "story_801011_050"
        },
        {
            role = 0,
            say = "story_801011_051"
        },
        {
            menu = {
                {
                    text = "story_801011_052_1_1",
                    jump = "Story_052_1",
                    lockPlotId = 15
                },
                {
                    text = "story_801011_052_2_1",
                    jump = "Story_052_2",
                    lockPlotId = 12
                },
            }
        }
    },
    -- 分支
    Story_052_1 = {
        {
            role = 1002901,
            say = "story_801011_052_1_2",
            state = "happy",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    skipTo = ""
                }
            }
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 1002901,
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    fadeOut = 0,
                    role = 1002901
                },
                {
                    delay = 0.5
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 2
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_8010_6",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0,
                    role = 1002901,
                    fadePos = "left_4",
                    state = "normal"
                },
                {
                    move = "center",
                    role = 1002901,
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_801011_052_1_3"
        },
        {
            role = 1002901,
            say = "story_801011_052_1_4",
            state = "smile"
        },
        {
            commends = {
                {
                    soundEffect = "se_footstep_field"
                },
                {
                    move = "right_4",
                    role = 1002901,
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    fadeOut = 0,
                    role = 1002901
                },
                {
                    delay = 0.5
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 2
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_8010_7",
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
            say = "story_801011_052_1_5"
        },
        {
            role = 0,
            say = "story_801011_052_1_6"
        },
        {
            role = 0,
            say = "story_801011_052_1_7",
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801011_052_1_8",
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    scene = "bg_8010_8",
                    transition = "blur",
                    time = 0.5
                },
            }
        },
        {
            delay = 0.5
        },
        {
            role = 0,
            say = "story_801011_052_1_9",
            commends = {
                {
                    scene = "bg_8010_7",
                    transition = "blur",
                    time = 0.5
                },
            }
        },
        {
            menu = {
                {
                    text = "story_801011_052_1_10",
                    jump = "Story_052_1_11"
                },
            }
        }
    },
    Story_052_1_11 = {
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 1002901,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1002901,
            say = "story_801011_052_1_11",
            state = "normal"
        },
        {
            menu = {
                {
                    text = "story_801011_052_1_12",
                    jump = "Story_052_1_13"
                },
            }
        }
    },
    Story_052_1_13 = {
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 30010,
                    fadePos = "right_1"
                },
                {
                    move = "left_1",
                    role = 1002901,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30010,
            say = "story_801011_052_1_13"
        },
        {
            role = 1002901,
            say = "story_801011_052_1_14",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801011_052_1_15",
            state = "smile"
        },
        {
            role = 30010,
            say = "story_801011_052_1_16"
        },
        {
            role = 30010,
            say = "story_801011_052_1_17"
        },
        {
            menu = {
                {
                    text = "story_801011_052_1_18",
                    jump = "Story_052_1_20"
                },
                {
                    text = "story_801011_052_1_19",
                    jump = "Story_052_1_20"
                },
            }
        }
    },
    Story_052_1_20 = {
        {
            role = 30010,
            say = "story_801011_052_1_20"
        },
        {
            role = 30010,
            say = "story_801011_052_1_21"
        },
        {
            role = 30010,
            say = "story_801011_052_1_22"
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 30010
                },
                {
                    fadeIn = 0,
                    role = 30011,
                    fadePos = "right_1",
                    time = 0
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 30011,
            say = "story_801011_052_1_23",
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
            role = 1002901,
            say = "story_801011_052_1_24",
            state = "normal",
            fontSize = 36
        },
        {
            role = 1002901,
            say = "story_801011_052_1_25",
            state = "smile"
        },
        {
            role = 1002901,
            say = "story_801011_052_1_26"
        },
        {
            role = 30011,
            say = "story_801011_052_1_27"
        },
        {
            commends = {
                {
                    fadeOut = 0.7,
                    role = 30011
                },
                {
                    delay = 1
                },
                {
                    move = "center",
                    role = 1002901,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1002901,
            say = "story_801011_052_1_28"
        },
        {
            role = 1002901,
            say = "story_801011_052_1_29",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801011_052_1_30",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801011_052_1_31",
                    jump = "Story_052_1_32"
                }
            }
        }
    },
    Story_052_1_32 = {
        {
            role = 1002901,
            say = "story_801011_052_1_32"
        },
        {
            role = 1002901,
            say = "story_801011_052_1_33"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1002901
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 40009,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801011_052_1_34",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801011_052_1_35",
            gray = "none"
        },
        {
            role = 1002901,
            say = "story_801011_052_1_36",
            state = "normal",
            gray = "none"
        },
        {
            role = 1002901,
            say = "story_801011_052_1_37",
            gray = "none"
        },
        {
            role = 1002901,
            say = "story_801011_052_1_38",
            state = "smile",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_801011_052_1_39",
                    jump = "Story_052_1_40"
                }
            }
        }
    },
    Story_052_1_40 = {
        {
            role = 1002901,
            say = "story_801011_052_1_40",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801011_052_1_41",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40009
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30011,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30011,
            say = "story_801011_052_1_42"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 3001101,
                    fadePos = "left_1"
                },
                {
                    delay = 0.1
                },
                {
                    fadeIn = 0.3,
                    role = 3001102,
                    fadePos = "left_2"
                },
                {
                    delay = 0.1
                },
                {
                    fadeIn = 0.3,
                    role = 3001103,
                    fadePos = "right_1"
                },
                {
                    delay = 0.1
                },
                {
                    fadeIn = 0.3,
                    role = 3001104,
                    fadePos = "right_2"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 3001104,
            gray = "none",
            say = "story_801011_052_1_43"
        },
        {
            menu = {
                {
                    text = "story_801011_052_1_44",
                    jump = "Story_052_1_45"
                }
            }
        }
    },
    Story_052_1_45 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30011
                },
                {
                    fadeOut = 0.3,
                    role = 3001101
                },
                {
                    fadeOut = 0.3,
                    role = 3001102
                },
                {
                    fadeOut = 0.3,
                    role = 3001103
                },
                {
                    fadeOut = 0.3,
                    role = 3001104
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1002901,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 1002901,
            say = "story_801011_052_1_45",
            state = "smile"
        },
        {
            role = 1002901,
            say = "story_801011_052_1_46"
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
                    role = 30011
                },
                {
                    fadeOut = 0.3,
                    role = 1002901
                },
                {
                    scene = "",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        }
    },
    Story_052_2 = {
        {
            role = 0,
            say = "story_801011_052_2_2",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    skipTo = "Story_SkipTo2"
                }
            }
        },
        {
            role = 1002901,
            say = "story_801011_052_2_3",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801011_052_2_4",
            state = "smile"
        },
        {
            role = 1002901,
            say = "story_801011_052_2_5",
            state = "normal"
        },
        {
            role = 1002901,
            say = "story_801011_052_2_6",
            state = "smile"
        },
        {
            commends = {
                {
                    move = "left_4",
                    role  = 1002901,
                    time = 1
                },
                {
                    delay = 0.7
                },
                {
                    fadeOut = 0.3,
                    role = 1002901,
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_801011_052_2_7"
        },
        {
            role = 0,
            say = "story_801011_052_2_8",
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801011_052_2_9"
        },
        {
            role = 0,
            say = "story_801011_052_2_10"
        },
        {
            role = 0,
            say = "story_801011_052_2_11"
        },
        {
            role = 0,
            say = "story_801011_052_2_12"
        },
        {
            menu = {
                {
                    text = "story_801011_052_2_13",
                    jump = "Story_052_2_15"
                },
                {
                    text = "story_801011_052_2_14",
                    jump = "Story_052_2_15"
                },
            }
        }
    },
    Story_052_2_15 = {
        {
            role = 0,
            say = "story_801011_052_2_15",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = false
                }
            }
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    scene = "bg_shrine_night_black",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 30016,
                    fadePos = "center"
                },
                {
                    bgm = "amb_heart_slow",
                    time = 2
                },
                {
                    delay = 0.5
                },
            }
        },
        {
            role = 30016,
            say = "story_801011_052_2_16",
            sayRoleName = "story_role_name_0"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    fadeOut = 0,
                    role = 30016
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801011_052_2_17",
                    jump = "Story_052_2_18"
                },
            }
        }
    },
    Story_SkipTo2 = {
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
            commends = {
                {
                    scene = "bg_shrine_night",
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
            say = "story_801011_052_2_15",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = false
                }
            }
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    scene = "bg_shrine_night_black",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 30016,
                    fadePos = "center"
                },
                {
                    bgm = "amb_heart_slow",
                    time = 2
                },
                {
                    delay = 0.5
                },
            }
        },
        {
            role = 30016,
            say = "story_801011_052_2_16",
            sayRoleName = "story_role_name_0"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    fadeOut = 0,
                    role = 30016
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801011_052_2_17",
                    jump = "Story_052_2_18"
                },
            }
        }
    },
    Story_052_2_18 = {
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0.1
                },
                {
                    delay = 0.2
                },
                {
                    bgm = "amb_heart_quite",
                    time = 0.5
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    fadeIn = 0,
                    role = 30016,
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 30016,
            say = "story_801011_052_2_18"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 30
                },
                {
                    fadeOut = 0,
                    role = 30016
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801011_052_2_19",
                    jump = "Story_052_2_20"
                },
            }
        }
    },
    Story_052_2_20 = {
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0.1
                },
                {
                    delay = 0.2
                },
                {
                    bgm = "amb_heart_danger",
                    time = 0.5
                },
                {
                    cameraShake = true,
                    time = 0.2,
                    count = 30
                },
                {
                    fadeIn = 0,
                    role = 30016,
                    fadePos = "center"
                },
                {
                    setSayDialog = "CGSayDialog"
                },
                {
                    delay = 0.3
                }
            }
        },
        -- todo：以下内容快慢变化+自动播放
        {
            role = 30016,
            say = "story_801011_052_2_20",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = false
                }
            }
        },
        {
            role = 30016,
            say = "story_801011_052_2_21"
        },
        {
            role = 30016,
            say = "story_801011_052_2_22"
        },
        {
            role = 30016,
            say = "story_801011_052_2_23"
        },
        {
            role = 30016,
            say = "story_801011_052_2_24"
        },
        {
            role = 30016,
            say = "story_801011_052_2_25"
        },
        {
            role = 30016,
            say = "story_801011_052_2_26"
        },
        {
            role = 30016,
            say = "story_801011_052_2_27"
        },
        {
            role = 30016,
            say = "story_801011_052_2_28"
        },
        {
            role = 30016,
            say = "story_801011_052_2_29"
        },
        {
            role = 30016,
            say = "story_801011_052_2_30"
        },
        {
            commends = {
                {
                    setSayDialog = "NarrationSayDialog"
                },
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 1
                },
            }
        },
        {
            role = 30016,
            say = "story_801011_052_2_31",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        -- end1
        {
            commends = {
                {
                    setSayDialog = "CGSayDialog"
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    bgm = "bgm_terror",
                    time = 2
                },
                {
                    scene = "bg_8010_end_1",
                    time = 2,
                    transition = "blur"
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 2,
                    role = 99999,
                    state = "jp",
                    fadePos = "center"
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 2,
                    role = 99998,
                    fadePos = "center"
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 2,
                    role = 99997,
                    fadePos = "center",
                    state = "item1",
                },
                {
                    fadeIn = 2,
                    role = 99996,
                    state = "item2",
                    fadePos = "center"
                },
            }
        },
        {
            commends = {
                {
                    delay = 2
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 2,
                    role = 99996
                },
                {
                    fadeOut = 2,
                    role = 99997
                },
                {
                    fadeOut = 2,
                    role = 99998
                },
                {
                    fadeOut = 2,
                    role = 99999
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    scene = "",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
    }
}