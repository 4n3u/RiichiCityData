return {
    title = "story_801021_title",
    desc = "story_801021_desc",
    chapter_id = "801021",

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
                    scene = "bg_shrine_night",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 30001,
                    fadePos = "center"
                },
                {
                    skipTo = "Story_SkipTo1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30001,
            say = "story_801021_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "amb_forset_terrorSE",
                    time = 2
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801021_002",
                    jump = "Story_003"
                }
            }
        }
    },
    Story_003 = {
        {
            role = 30001,
            say = "story_801021_003"
        },
        {
            role = 30001,
            say = "story_801021_004",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_801021_005_1_1",
                    jump = "Story_005_1_2"
                },
                {
                    text = "story_801021_005_2_1",
                    jump = "Story_005_2_2"
                }
            }
        }
    },
    Story_005_1_2 = {
        {
            role = 30001,
            say = "story_801021_005_1_2"
        },
        {
            jump = "Story_006"
        }
    },
    Story_005_2_2 = {
        {
            role = 30001,
            say = "story_801021_005_2_2",
            state = "smile"
        },
        {
            jump = "Story_006"
        }
    },
    Story_006 = {
        {
            role = 30001,
            say = "story_801021_006",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_801021_007",
                    jump = "Story_008"
                }
            }
        }
    },
    Story_008 = {
        {
            role = 30001,
            say = "story_801021_008",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801021_009",
                    jump = "Story_010"
                }
            }
        }
    },
    Story_010 = {
        {
            role = 30001,
            say = "story_801021_010",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801021_011",
                    jump = "Story_012"
                }
            }
        }
    },
    Story_012 = {
        {
            role = 30001,
            say = "story_801021_012",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801021_013",
            state = "smile"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801021_014"
        },
        {
            role = 0,
            say = "story_801021_015"
        },
        {
            role = 0,
            say = "story_801021_016"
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
        -- todo：重要分支选项/
        {
            menu = {
                {
                    text = "story_801011_052_1_1",
                    jump = "Story_052_1",
                    lockPlotId = 15,
                    lock = 1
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
                    lockPlotId = 15,
                    lock = 1
                },
                {
                    text = "story_801011_052_2_1",
                    jump = "Story_052_2",
                    lockPlotId = 12
                },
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