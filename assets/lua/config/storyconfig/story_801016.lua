return {
    title = "story_801016_title",
    desc = "story_801016_desc",
    chapter_id = "801016",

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
        [3000201] = {
            role_id = 30002,
            name = "role_name_10041_2",
            sex = 1,
            scale = {x = 1.8,y = 1.8},
            offset = {x = 0, y = -900},
            custom = "npc_10041_2",
            custom_head = true
        },
        -- 影之狐
        [30006] = {
            role_id = 30006,
            name = "story_role_name_801003",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -30, y = 0 },
            custom = "3rd_monster_4"
        },
        -- 怪异之影
        [30014] = {
            role_id = 30014,
            name = "story_role_name_801010",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -50, y = 0 },
            custom = "3rd_monster_3"
        },
        [3001502] = {
            role_id = 1004102,
            name = "story_role_name_801011",
            sex = 1,
            scale = {x = 1.05,y = 1.05},
            offset = {x = 0, y = 0},
            custom = "npc_10041_3",
            custom_head = true
        },
        [888888] = {
            role_id = 888888,
            custom = "3rd_item_1",
            sex = 1,
            scale = { x = 1, y = 1 },
        },
        -- 戒指盒
        [40003] = {
            role_id = 40003,
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "3rd_item_3"
        },
        -- 戒指盒
        [40004] = {
            role_id = 40004,
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "3rd_item_4"
        },
        -- 戒指盒
        [40005] = {
            role_id = 40005,
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "3rd_item_5"
        },

        -- happy end
        [99999] = {
            role_id = 99999,
            custom = "3rd_end3_text",
            sex = 1,
            scale = { x = 1, y = 1 },
        },
        [99998] = {
            role_id = 99998,
            custom = "3rd_end3_text2",
            sex = 1,
            scale = { x = 1, y = 1 },
        },
        [99997] = {
            role_id = 99997,
            custom = "3rd_end3_item",
            sex = 1,
            scale = { x = 1, y = 1 },
        },
        [99996] = {
            role_id = 99996,
            custom = "3rd_end3_item",
            sex = 1,
            scale = { x = 1, y = 1 },
        },

        -- true end
        [9999901] = {
            role_id = 9999901,
            custom = "3rd_end4_text",
            sex = 1,
            scale = {x = 1,y = 1},
        },
        [9999801] = {
            role_id = 9999801,
            custom = "3rd_end4_text2",
            sex = 1,
            scale = {x = 1,y = 1},
        },
        [9999701] = {
            role_id = 9999701,
            custom = "3rd_end4_item",
            sex = 1,
            scale = {x = 1,y = 1},
        },
        [9999601] = {
            role_id = 9999601,
            custom = "3rd_end4_item",
            sex = 1,
            scale = {x = 1,y = 1},
        },
    },

    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0
                },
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
                    scene = "bg_xmas_night",
                    transition = "blur",
                    time = 2
                },
                {
                    skipTo = "Story_SkipTo1"
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 0,
            say = "story_801016_001",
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
                    role = 30001,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_801016_002"
        },
        {
            menu = {
                {
                    text = "story_801016_003",
                    jump = "Story_004"
                }
            }
        }
    },
    Story_004 = {
        {
            role = 30001,
            say = "story_801016_004",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801016_005",
                    jump = "Story_006"
                }
            }
        }
    },
    Story_006 = {
        {
            role = 30001,
            say = "story_801016_006"
        },
        {
            role = 30001,
            say = "story_801016_007",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_801016_008",
                    jump = "Story_010"
                },
                {
                    text = "story_801016_009",
                    jump = "Story_010"
                }
            }
        }
    },
    Story_010 = {
        {
            role = 30001,
            say = "story_801016_010",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801016_011"
        },
        {
            menu = {
                {
                    text = "story_801016_012",
                    jump = "Story_013"
                },
            }
        }
    },
    Story_013 = {
        {
            role = 30001,
            say = "story_801016_013",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801016_014"
        },
        {
            menu = {
                {
                    text = "story_801016_015",
                    jump = "Story_016"
                },
            }
        }
    },
    Story_016 = {
        {
            role = 30001,
            say = "story_801016_016",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801016_017"
        },
        {
            role = 30001,
            say = "story_801016_018"
        },
        {
            role = 30001,
            say = "story_801016_019"
        },
        {
            role = 30001,
            say = "story_801016_020"
        },
        {
            role = 30001,
            say = "story_801016_021"
        },
        {
            role = 30001,
            say = "story_801016_022",
            state = "normal"
        },
        {
            menu = {
                {
                    text = "story_801016_023",
                    jump = "Story_024"
                },
            }
        }
    },
    Story_024 = {
        {
            role = 30001,
            say = "story_801016_024",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801016_025",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801016_026",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801016_027"
        },
        {
            menu = {
                {
                    text = "story_801016_028",
                    jump = "Story_029"
                },
            }
        }
    },
    Story_029 = {
        {
            role = 30001,
            say = "story_801016_029",
            state = "however",
            commends = {
                {
                    uiDisplay = false
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_030",
        },
        {
            role = 30001,
            say = "story_801016_031"
        },
        {
            role = 30001,
            say = "story_801016_032"
        },
        {
            role = 30001,
            say = "story_801016_033",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801016_034",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801016_035_1_1",
                    jump = "Story_035_1_2"
                },
                {
                    text = "story_801016_035_2_1",
                    jump = "Story_035_2_2"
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
                    scene = "bg_xmas_night",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 30001,
                    fadePos = "center",
                    state = "however"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_029",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801016_030",
        },
        {
            role = 30001,
            say = "story_801016_031"
        },
        {
            role = 30001,
            say = "story_801016_032"
        },
        {
            role = 30001,
            say = "story_801016_033",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801016_034",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801016_035_1_1",
                    jump = "Story_035_1_2"
                },
                {
                    text = "story_801016_035_2_1",
                    jump = "Story_035_2_2"
                },
            }
        }
    },
    Story_035_1_2 = {
        {
            role = 30001,
            say = "story_801016_035_1_2",
            state = "smile",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    skipTo = "Story_056"
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_035_1_3"
        },
        {
            role = 30001,
            say = "story_801016_035_1_4"
        },
        {
            role = 30001,
            say = "story_801016_035_1_5",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801016_035_1_6"
        },
        {
            role = 30001,
            say = "story_801016_035_1_7"
        },
        {
            role = 30001,
            say = "story_801016_035_1_8"
        },
        {
            role = 30001,
            say = "story_801016_035_1_9",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801016_035_1_10",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801016_035_1_11"
        },
        {
            jump = "Story_036"
        }
    },
    Story_035_2_2 = {
        {
            role = 30001,
            say = "story_801016_035_2_2",
            state = "however",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    skipTo = "Story_056B"
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_035_2_3",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801016_035_2_4",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801016_035_2_5"
        },
        {
            role = 30001,
            say = "story_801016_035_2_6",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801016_035_2_7"
        },
        {
            role = 30001,
            say = "story_801016_035_2_8",
            state = "normal"
        },
        {
            menu = {
                {
                    text = "story_801016_035_2_9",
                    jump = "Story_036_B"
                }
            }
        }
    },
    Story_036 = {
        -- 配错了，035_2_10应该是036，但是不好改动，就延续
        {
            role = 30001,
            say = "story_801016_035_2_10",
            state = "smile"
        },
        {
            commends = {
                {
                    bgm = "bgm_xmas_vocal",
                    time = 2
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_801016_036"
        },
        {
            role = 0,
            say = "story_801016_037"
        },
        {
            role = 0,
            say = "story_801016_038"
        },
        {
            role = 30001,
            say = "story_801016_039",
            state = "however"
        },
        {
            role = 0,
            say = "story_801016_040"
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
                    role = 40004,
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801016_041",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_801016_042",
                    jump = "Story_043"
                }
            }
        }
    },
    Story_043 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40004
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "center",
                    state = "smile"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_043",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801016_044"
        },
        {
            role = 30001,
            say = "story_801016_045"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "bg_riichicity_sunny",
                    transition = "blur",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_046",
            state = "smile",
            commends = {
                {
                    bgm = "bgm_hall_default_renew",
                    time = 2,
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_047"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "bg_summer_beach",
                    transition = "blur",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_048",
            state = "smile",
            commends = {
                {
                    bgm = "bgm_summer_beach",
                    time = 2,
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_049",
            state = "shy"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "bg_bedroom",
                    transition = "blur",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_050",
            state = "smile",
            commends = {
                {
                    bgm = "bgm_daily",
                    time = 2,
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_051"
        },
        {
            role = 30001,
            say = "story_801016_052"
        },
        {
            role = 30001,
            say = "story_801016_053"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "bg_xmas_night",
                    transition = "blur",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_054",
            state = "smile",
        },
        {
            role = 30001,
            say = "story_801016_055",
            state = "shy"
        },
        {
            jump = "Story_056"
        }
    },
    Story_056 = {
        {
            commends = {
                {
                    filter = "white",
                    color = { 255, 255, 255, 1 },
                    time = 2,
                    layer = "forward"
                },
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 3
                },
                {
                    bgm = "bgm_sad_winter",
                    time = 2
                },
                {
                    scene = "cg_8010_7",
                    time = 0
                },
                {
                    setSayDialog = "CGSayDialog"
                },
                {
                    shot = {
                        {
                            path = { 0 },
                            type = "curve",
                            time = 0,
                            focal = 1.2
                        },
                    }
                },
                {
                    delay = 0.5
                },
                {
                    shot = {
                        {
                            path = { 0 },
                            type = "curve",
                            time = 5,
                            focal = 1
                        }
                    }
                },
                {
                    filter = "",
                    time = 5
                },
                {
                    delay = 6
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_056",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 0,
            say = "story_801016_057"
        },
        {
            role = 0,
            say = "story_801016_058"
        },
        {
            menu = {
                {
                    text = "story_801016_059_1_1",
                    jump = "Story_059_1_2",
                    lockPlotId = 28
                },
                {
                    text = "story_801016_059_2_1",
                    jump = "Story_059_2_2",
                    lockPlotId = 29
                },
            }
        }
    },
    Story_059_1_2 = {
        {
            role = 0,
            say = "story_801016_059_1_2"
        },
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    fadeIn = 2,
                    role = 888888,
                    fadePos = "center"
                },
                {
                    delay = 3
                },
            }
        },
        {
            role = 0,
            say = "story_801016_059_1_3",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801016_059_1_4",
            gray = "none"
        },
        {
            role = 30001,
            say = "story_801016_059_1_5",
            gray = "none"
        },
        {
            role = 30001,
            say = "story_801016_059_1_6",
            gray = "none"
        },
        {
            role = 30001,
            say = "story_801016_059_1_7",
            gray = "none"
        },
        {
            role = 30001,
            say = "story_801016_059_1_8",
            gray = "none"
        },
        {
            role = 30001,
            say = "story_801016_059_1_9",
            gray = "none"
        },
        {
            role = 30001,
            say = "story_801016_059_1_10",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_801016_059_1_11",
                    jump = "Story_059_1_12"
                },
            }
        }
    },
    Story_059_1_12 = {
        {
            role = 30001,
            say = "story_801016_059_1_12",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_801016_059_1_13",
                    jump = "Story_059_1_14"
                },
            }
        }
    },
    Story_059_1_14 = {
        {
            role = 30001,
            say = "story_801016_059_1_14",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_801016_059_1_15",
                    jump = "Story_059_1_16"
                },
            }
        }
    },
    Story_059_1_16 = {
        {
            role = 30001,
            say = "story_801016_059_1_16",
            gray = "none"
        },
        {
            role = 30001,
            say = "story_801016_059_1_17",
            gray = "none"
        },
        {
            role = 30001,
            say = "story_801016_059_1_18",
            gray = "none"
        },
        {
            role = 30001,
            say = "story_801016_059_1_19",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801016_059_1_20",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801016_059_1_21",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801016_059_1_22",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801016_059_1_23",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801016_059_1_24",
            gray = "none"
        },
        {
            role = 30001,
            say = "story_801016_059_1_25",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801016_059_1_26",
            gray = "none"
        },
        -- HAPPY END
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 2
                },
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
                    delay = 2
                },
                {
                    scene = "bg_8010_end_3",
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
    },
    Story_059_2_2 = {
        {
            commends = {
                {
                    setSayDialog = "GuideSayDialog",
                },
                {
                    scene = "bg_xmas_night",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 30001,
                    fadePos = "center",
                    state = "however"
                },
                {
                    skipTo = "Story_059_2_117"
                },
                {
                    delay = 0.7
                },
            }
        },
        {
            role = 30001,
            say = "story_801016_059_2_2",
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
            role = 30001,
            say = "story_801016_059_2_3"
        },
        {
            role = 30001,
            say = "story_801016_059_2_4",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801016_059_2_5",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801016_059_2_6"
        },
        {
            role = 30001,
            say = "story_801016_059_2_7"
        },
        {
            role = 30001,
            say = "story_801016_059_2_8"
        },
        {
            role = 30001,
            say = "story_801016_059_2_9"
        },
        {
            role = 30001,
            say = "story_801016_059_2_10"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_11",
                    jump = "Story_059_2_12"
                },
            }
        }
    },
    Story_059_2_12 = {
        {
            role = 30001,
            say = "story_801016_059_2_12",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801016_059_2_13",
            state = "angry"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_14",
                    jump = "Story_059_2_15"
                },
            }
        }
    },
    Story_059_2_15 = {
        {
            role = 30001,
            say = "story_801016_059_2_15",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_16",
                    jump = "Story_059_2_17"
                },
            }
        }
    },
    Story_059_2_17 = {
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
                    fadeIn = 0.5,
                    role = 40005,
                    fadePos = "center"
                },
                {
                    delay = 1.5
                },
                {
                    fadeOut = 0.5,
                    role = 40005
                },
                {
                    delay = 0.5
                }
            },
        },
        {
            role = 0,
            say = "story_801016_059_2_17",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_18",
                    jump = "Story_059_2_19"
                },
            }
        }
    },
    Story_059_2_19 = {
        {
            menu = {
                {
                    text = "story_801016_059_2_19",
                    jump = "Story_059_2_20"
                },
            }
        }
    },
    Story_059_2_20 = {
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    scene = "bg_AbyssBarrier",
                    transition = "blur",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 0,
            say = "story_801016_059_2_20",
            commends = {
                {
                    bgm = "bgm_AbyssBarrier",
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801016_059_2_21"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 30001,
                    fadePos = "center",
                    state = "however"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_059_2_22"
        },
        {
            role = 30001,
            say = "story_801016_059_2_23",
            state = "SHANGXIN"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_24",
                    jump = "Story_059_2_25"
                },
            }
        }
    },
    Story_059_2_25 = {
        {
            role = 30001,
            say = "story_801016_059_2_25",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801016_059_2_26"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_27",
                    jump = "Story_059_2_28"
                },
            }
        }
    },
    Story_059_2_28 = {
        {
            menu = {
                {
                    text = "story_801016_059_2_28",
                    jump = "Story_059_2_29"
                },
            }
        }
    },
    Story_059_2_29 = {
        {
            role = 30001,
            say = "story_801016_059_2_29",
            commends = {
                {
                    action = "shake",
                    role = 30001,
                    count = 10,
                    time = 0.3
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_059_2_30",
            state = "shy"
        },
        {
            role = 30001,
            say = "story_801016_059_2_31"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_32",
                    jump = "Story_059_2_33"
                },
            }
        }
    },
    Story_059_2_33 = {
        {
            role = 30001,
            say = "story_801016_059_2_33",
            state = "SHANGXIN"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_34",
                    jump = "Story_059_2_35"
                },
            }
        }
    },
    Story_059_2_35 = {
        {
            role = 30001,
            say = "story_801016_059_2_35",
            state = "SHANGXIN"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_36",
                    jump = "Story_059_2_37"
                },
            }
        }
    },
    Story_059_2_37 = {
        {
            role = 30001,
            say = "story_801016_059_2_37",
            state = "SHANGXIN"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_38",
                    jump = "Story_059_2_39"
                },
            }
        }
    },
    Story_059_2_39 = {
        {
            role = 30001,
            say = "story_801016_059_2_39"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_40",
                    jump = "Story_059_2_42"
                },
                {
                    text = "story_801016_059_2_41",
                    jump = "Story_059_2_42"
                },
            }
        }
    },
    Story_059_2_42 = {
        {
            role = 30001,
            say = "story_801016_059_2_42"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_43",
                    jump = "Story_059_2_45"
                },
                {
                    text = "story_801016_059_2_44",
                    jump = "Story_059_2_45"
                },
            }
        }
    },
    Story_059_2_45 = {
        {
            role = 30001,
            say = "story_801016_059_2_45",
            state = "SHANGXIN"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_46",
                    jump = "Story_059_2_48"
                },
                {
                    text = "story_801016_059_2_47",
                    jump = "Story_059_2_48"
                },
            }
        }
    },
    Story_059_2_48 = {
        {
            role = 30001,
            say = "story_801016_059_2_48",
            state = "normal"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_49",
                    jump = "Story_059_2_51"
                },
                {
                    text = "story_801016_059_2_50",
                    jump = "Story_059_2_51"
                },
            }
        }
    },
    Story_059_2_51 = {
        {
            role = 30001,
            say = "story_801016_059_2_51",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801016_059_2_52",
            state = "LIULEI"
        },
        {
            role = 30001,
            say = "story_801016_059_2_53"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_54",
                    jump = "Story_059_2_56"
                },
                {
                    text = "story_801016_059_2_55",
                    jump = "Story_059_2_56"
                },
            }
        }
    },
    Story_059_2_56 = {
        {
            role = 30001,
            say = "story_801016_059_2_56",
            state = "shy"
        },
        {
            role = 30001,
            say = "story_801016_059_2_56",
            state = "shy"
        },
        {
            role = 30001,
            say = "story_801016_059_2_57"
        },
        {
            role = 30001,
            say = "story_801016_059_2_58",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_59",
                    jump = "Story_059_2_60"
                },
            }
        }
    },
    Story_059_2_60 = {
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30002,
                    fadePos = "right_4",
                    state = "normal"
                },
                {
                    move = "right_2",
                    role = 30002,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30002,
            say = "story_801016_059_2_60"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_61",
                    jump = "Story_059_2_62"
                },
            }
        }
    },
    Story_059_2_62 = {
        {
            commends = {
                {
                    move = "right_down_2",
                    role = 30002,
                    time = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 30002
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 3000201,
                    fadePos = "right_down_2"
                },
                {
                    move = "right_2",
                    role = 3000201,
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801016_059_2_62"
        },
        {
            role = 0,
            say = "story_801016_059_2_63"
        },
        {
            commends = {
                {
                    move = "right_down_2",
                    role = 3000201,
                    time = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 3000201
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30002,
                    fadePos = "right_down_2"
                },
                {
                    move = "right_2",
                    role = 30002,
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            commends = {
                {
                    move = "right_1",
                    role = 30002,
                    time = 0.5
                },
                {
                    move = "left_1",
                    role = 30001,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 30002,
            say = "story_801016_059_2_64",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801016_059_2_65",
            state = "however"
        },
        {
            role = 30002,
            say = "story_801016_059_2_66",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801016_059_2_67",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801016_059_2_68"
        },
        {
            role = 30002,
            say = "story_801016_059_2_69",
            state = "shy"
        },
        {
            role = 30001,
            say = "story_801016_059_2_70",
            state = "smile"
        },
        {
            role = 30002,
            say = "story_801016_059_2_71"
        },
        {
            role = 30001,
            say = "story_801016_059_2_72",
            state = "however"
        },
        {
            role = 30002,
            say = "story_801016_059_2_73",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801016_059_2_74",
            state = "however"
        },
        {
            role = 30002,
            say = "story_801016_059_2_75",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801016_059_2_76"
        },
        {
            role = 30001,
            say = "story_801016_059_2_77",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801016_059_2_78"
        },
        {
            role = 30002,
            say = "story_801016_059_2_79"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_80",
                    jump = "Story_059_2_82"
                },
                {
                    text = "story_801016_059_2_81",
                    jump = "Story_059_2_82"
                },
            }
        }
    },
    Story_059_2_82 = {
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 30001
                },
                {
                    fadeOut = 0.5,
                    role = 30002
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.7,
                    role = 30001,
                    state = "however",
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.7,
                    role = 30002,
                    state = "however",
                    fadePos = "right_1"
                },
                {
                    delay = 1
                },
                {
                    fadeOut = 0.5,
                    role = 30001
                },
                {
                    fadeOut = 0.5,
                    role = 30002
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.7,
                    role = 30001,
                    state = "smile",
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.7,
                    role = 30002,
                    state = "smile",
                    fadePos = "right_1"
                },
                {
                    delay = 1
                },
            }
        },
        {
            role = 30001,
            say = "story_801016_059_2_82",
            state = "smile"
        },
        {
            role = 30002,
            say = "story_801016_059_2_83",
            state = "smile"
        },
        {
            role = 30002,
            say = "story_801016_059_2_84"
        },
        {
            role = 30001,
            say = "story_801016_059_2_85"
        },
        {
            role = 30002,
            say = "story_801016_059_2_86"
        },
        {
            role = 30001,
            say = "story_801016_059_2_87"
        },
        {
            role = 30002,
            say = "story_801016_059_2_88"
        },
        {
            role = 30001,
            say = "story_801016_059_2_89"
        },
        {
            role = 30002,
            say = "story_801016_059_2_90"
        },
        {
            role = 30001,
            say = "story_801016_059_2_91"
        },
        {
            role = 30002,
            say = "story_801016_059_2_92",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801016_059_2_93",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801016_059_2_94",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801016_059_2_95"
        },
        {
            role = 30001,
            say = "story_801016_059_2_96"
        },
        {
            role = 30002,
            say = "story_801016_059_2_97"
        },
        {
            role = 30001,
            say = "story_801016_059_2_98"
        },
        {
            role = 30001,
            say = "story_801016_059_2_99"
        },
        {
            role = 30002,
            say = "story_801016_059_2_100",
            state = "shy"
        },
        {
            role = 30001,
            say = "story_801016_059_2_101",
            state = "smile"
        },
        {
            role = 30002,
            state = "smile",
            say = "story_801016_059_2_102"
        },
        {
            role = 30001,
            say = "story_801016_059_2_103"
        },
        {
            role = 30001,
            say = "story_801016_059_2_104"
        },
        {
            role = 30001,
            say = "story_801016_059_2_105"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_106",
                    jump = "Story_059_2_107"
                },
            }
        }
    },
    Story_059_2_107 = {
        {
            role = 30001,
            say = "story_801016_059_2_107",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801016_059_2_108"
        },
        {
            role = 30001,
            say = "story_801016_059_2_109"
        },
        {
            role = 30001,
            say = "story_801016_059_2_110"
        },
        {
            role = 30002,
            say = "story_801016_059_2_111"
        },
        {
            role = 30001,
            say = "story_801016_059_2_112"
        },
        {
            role = 30002,
            say = "story_801016_059_2_113",
            state = "normal"
        },
        {
            role = 30002,
            say = "story_801016_059_2_114",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801016_059_2_115",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801016_059_2_116",
                    jump = "Story_059_2_117"
                },
            }
        }
    },
    Story_059_2_117 = {
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    filter = "white",
                    color = {255,255,255,1},
                    time = 2,
                    layer = "forward"
                },
                {
                    delay = 3
                },
                {
                    scene = "cg_8010_11",
                    time = 0
                },
                {
                    bgm = "bgm_tomoshibi",
                    time = 3
                },
                {
                    setSayDialog = "CGSayDialog"
                },
                {
                    filter = "",
                    time = 3
                },
                {
                    delay = 3
                }
            }
        },
        {
            role = 30002,
            say = "story_801016_059_2_117",
            state = "normal",
            commends = {
                {
                    role = 10041,
                    roleVoice = "K1007"
                },
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 30002,
            say = "story_801016_059_2_118",
            staet = "smile",
            commends = {
                {
                    role = 10041,
                    roleVoice = "K1008"
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_059_2_119",
            state = "shy",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1021"
                }
            }
        },
        {
            role = 30002,
            say = "story_801016_059_2_120",
            commends = {
                {
                    role = 10041,
                    roleVoice = "K1009"
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_059_2_121",
            state = "smile",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1022"
                }
            }
        },
        {
            role = 30002,
            say = "story_801016_059_2_122",
            state = "normal",
            commends = {
                {
                    role = 10041,
                    roleVoice = "K1010"
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_059_2_123",
            state = "smile",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1023"
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_059_2_124",
            sayRoleName = "role_name_10041",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S_K_1011"
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_059_2_125",
            sayRoleName = "role_nmae_10041",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1025"
                }
            }
        },
        {
            role = 30002,
            say = "story_801016_059_2_126",
            commends = {
                {
                    role = 10041,
                    roleVoice = "K1012"
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_059_2_127",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1026"
                }
            }
        },
        -- todo:字幕舒展
        {
            role = 30001,
            say = "story_801016_059_2_128",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1027"
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_059_2_129",
            commends = {
                {
                    role = 10041,
                    roleVoice = "S1028"
                }
            }
        },
        -- todo：藤原彩
        {
            commends = {
                {
                    silentRole = true
                },
                {
                    filter = "bg_black",
                    color = {0,0,0,1},
                    time = 2,
                    layer = "forward"
                },
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    delay = 1
                },
                {
                    scene = "bg_AbyssBarrier",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 3001502,
                    fadePos = "center"
                },
                {
                    shot = {
                        {
                            path = {91},
                            type = "curve",
                            time = 0,
                            focal = 2
                        },
                        {
                            path = {91,113},
                            type = "line",
                            time = 5,
                            focal = 2
                        }
                    }
                },
                {
                    filter = "",
                    time = 3
                },
                {
                    delay = 4
                },
                {
                    filter = "bg_black",
                    color = {0,0,0,1},
                    time = 1,
                    layer = "forward"
                },
                {
                    delay = 1.5
                },
                {
                    shot = {
                        {
                            path = {119},
                            type = "line",
                            time = 0,
                            focal = 2
                        },
                        {
                            path = {119,97},
                            type = "line",
                            time = 5,
                            focal = 2
                        }
                    }
                },
                {
                    filter = "",
                    time = 3
                },
                {
                    delay = 4
                },
                {
                    filter = "bg_black",
                    color = {0,0,0,1},
                    time = 1,
                    layer = "forward"
                },
                {
                    delay = 1.5
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "line",
                            time = 0,
                            focal = 1.5
                        },
                        {
                            path = {0},
                            type = "line",
                            time = 5,
                            focal = 1
                        }
                    }
                },
                {
                    filter = "",
                    time = 3
                },
                {
                    delay = 4
                }
            }
        },
        {
            role = 3001502,
            say = "story_801016_059_2_130",
            state = "happy",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    roleVoice = "A1001",
                    role = 1004102
                }
            }
        },
        {
            role = 3001502,
            say = "story_801016_059_2_131",
            commends = {
                {
                    roleVoice = "A1002",
                    role = 1004102
                }
            }
        },
        {
            role = 3001502,
            say = "story_801016_059_2_132",
            state = "however",
            commends = {
                {
                    roleVoice = "A1003",
                    role = 1004102
                }
            }
        },
        {
            role = 3001502,
            say = "story_801016_059_2_133",
            state = "smile",
            commends = {
                {
                    roleVoice = "A1004",
                    role = 1004102
                }
            }
        },
        {
            role = 3001502,
            say = "story_801016_059_2_134",
            state = "shy",
            commends = {
                {
                    roleVoice = "A1005",
                    role = 1004102
                }
            }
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
            role = 3001502,
            say = "story_801016_059_2_135",
            commends = {
                {
                    roleVoice = "A1006",
                    role = 1004102
                },
                {
                    sayDisplay = true
                }
            }
        },
        -- 结束，分支进入到true end
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 2
                },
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
                    delay = 2
                },
                {
                    bgm = "bgm_trueEnd",
                    time = 2
                },
                {
                    scene = "bg_8010_end_4",
                    time = 2,
                    transition = "blur"
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 2,
                    role = 9999901,
                    state = "jp",
                    fadePos = "center"
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 2,
                    role = 9999801,
                    fadePos = "center"
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 2,
                    role = 9999701,
                    fadePos = "center",
                    state = "item1",
                },
                {
                    fadeIn = 2,
                    role = 9999601,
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
                    role = 9999601
                },
                {
                    fadeOut = 2,
                    role = 9999701
                },
                {
                    fadeOut = 2,
                    role = 9999801
                },
                {
                    fadeOut = 2,
                    role = 9999901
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
    },
    Story_036_B = {
        -- 配错了，035_2_10应该是036，但是不好改动，就延续
        {
            role = 30001,
            say = "story_801016_035_2_10",
            state = "smile"
        },
        {
            commends = {
                {
                    bgm = "bgm_xmas_vocal",
                    time = 2
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_801016_036"
        },
        {
            role = 0,
            say = "story_801016_037"
        },
        {
            role = 0,
            say = "story_801016_038"
        },
        {
            role = 30001,
            say = "story_801016_039",
            state = "however"
        },
        {
            role = 0,
            say = "story_801016_040"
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
                    role = 40004,
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801016_041",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_801016_042",
                    jump = "Story_043_B"
                }
            }
        }
    },
    Story_043_B = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40004
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "center",
                    state = "smile"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_043",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801016_044"
        },
        {
            role = 30001,
            say = "story_801016_045"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "bg_riichicity_sunny",
                    transition = "blur",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_046",
            state = "smile",
            commends = {
                {
                    bgm = "bgm_hall_default_renew",
                    time = 2,
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_047"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "bg_summer_beach",
                    transition = "blur",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_048",
            state = "smile",
            commends = {
                {
                    bgm = "bgm_summer_beach",
                    time = 2,
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_049",
            state = "shy"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "bg_bedroom",
                    transition = "blur",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_050",
            state = "smile",
            commends = {
                {
                    bgm = "bgm_daily",
                    time = 2,
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_051"
        },
        {
            role = 30001,
            say = "story_801016_052"
        },
        {
            role = 30001,
            say = "story_801016_053"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "bg_xmas_night",
                    transition = "blur",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_054",
            state = "smile",
        },
        {
            role = 30001,
            say = "story_801016_055",
            state = "shy"
        },
        {
            jump = "Story_056B"
        }
    },
    Story_056B = {
        {
            commends = {
                {
                    filter = "white",
                    color = { 255, 255, 255, 1 },
                    time = 2,
                    layer = "forward"
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 3
                },
                {
                    bgm = "bgm_sad_winter",
                    time = 2
                },
                {
                    scene = "cg_8010_7",
                    time = 0
                },
                {
                    setSayDialog = "CGSayDialog"
                },
                {
                    shot = {
                        {
                            path = { 0 },
                            type = "curve",
                            time = 0,
                            focal = 1.2
                        },
                    }
                },
                {
                    delay = 0.5
                },
                {
                    shot = {
                        {
                            path = { 0 },
                            type = "curve",
                            time = 5,
                            focal = 1
                        }
                    }
                },
                {
                    filter = "",
                    time = 5
                },
                {
                    delay = 6
                }
            }
        },
        {
            role = 30001,
            say = "story_801016_056",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 0,
            say = "story_801016_057"
        },
        {
            role = 0,
            say = "story_801016_058"
        },
        {
            menu = {
                {
                    text = "story_801016_059_1_1",
                    jump = "Story_059_1_2",
                    lockPlotId = 28
                },
                -- 锁住
                {
                    text = "story_801016_059_2_1",
                    jump = "Story_059_2_2",
                    lockPlotId = 29,
                    lock = 1
                },
            }
        }
    }
}
