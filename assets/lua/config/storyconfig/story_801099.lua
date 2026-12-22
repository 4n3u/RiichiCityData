return {
    title = "story_801099_title",
    desc = "story_801099_desc",
    chapter_id = "801099",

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
        -- 森流歌
        [10040] = {
            role_id = 10040,
            name = "role_name_10040",
            sex = 1,
            scale = {x = 0.95,y = 0.95},
            offset = {x = -140, y = -60}
        },
        [3001502] = {
            role_id = 1004102,
            name = "story_role_name_801011",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 0, y = 0},
            custom = "npc_10041_3",
            custom_head = true
        },
         -- 标本盒
        [40006] = {
            role_id = 40006,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 0, y = 0},
            custom = "3rd_item_6"
        },
        -- 标本盒-白子
        [40007] = {
            role_id = 40007,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 0, y = 0},
            custom = "3rd_item_7"
        },
        -- 标本盒-白子
        [40008] = {
            role_id = 40008,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 0, y = 0},
            custom = "3rd_item_8"
        },
        [99999] = {
            role_id = 99999,
            custom = "3rd_end5_text",
            sex = 1,
            scale = {x = 1,y = 1},
        },
        [99998] = {
            role_id = 99998,
            custom = "3rd_end5_text2",
            sex = 1,
            scale = {x = 1,y = 1},
        },
        [99997] = {
            role_id = 99997,
            custom = "3rd_end5_item",
            sex = 1,
            scale = {x = 1,y = 1},
        },
        [99996] = {
            role_id = 99996,
            custom = "3rd_end5_item",
            sex = 1,
            scale = {x = 1,y = 1},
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
                    scene = "bg_bedroom",
                    transition = "blur",
                    time = 2
                },
                {
                    fadeIn = 2,
                    role = 3001502,
                    fadePos = "right_3"
                },
                {
                    skipTo = "Story_end"
                },
                {
                    delay = 2
                }
            }
        },
        {
            commends = {
                {
                    soundEffect = "se_door_knock"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10040,
            say = "story_801099_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    roleVoice = "6009",
                    role = 10040
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801099_002",
                    jump = "Story_003"
                }
            }
        }
    },
    Story_003 = {
        {
            commends = {
                {
                    soundEffect = "se_door_open"
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0,
                    role = 10040,
                    fadePos = "right_4"
                },
                {
                    move = "right_2",
                    time = 0.7,
                    role = 10040
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10040,
            say = "story_801099_003"
        },
        {
            role = 10040,
            say = "story_801099_004"
        },
        {
            role = 10040,
            say = "story_801099_005",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801099_006",
                    jump = "Story_007"
                }
            }
        }
    },
    Story_007 = {
        {
            role = 10040,
            say = "story_801099_007",
            state = "however"
        },
        {
            role = 0,
            say = "story_801099_008",
            commends = {
                {
                    move = "left_1",
                    role = 10040,
                    time = 0.3
                },
                {
                    role = 10040,
                    state = "angry"
                },
                {
                    move = "right_2",
                    role = 3001502,
                    time = 0.3
                }
            }
        },
        {
            role = 3001502,
            say = "story_801099_009",
            state = "smile",
            commends = {
                {
                    bgm = "amb_forset_terrorSE",
                    time = 2
                }
            }
        },
        {
            role = 10040,
            say = "story_801099_010",
            state = "however"
        },
        {
            role = 0,
            say = "story_801099_011"
        },
        {
            role = 10040,
            say = "story_801099_012"
        },
        {
            role = 10040,
            say = "story_801099_013"
        },
        {
            menu = {
                {
                    text = "story_801099_014",
                    jump = "Story_015"
                }
            }
        }
    },
    Story_015 = {
        {
            role = 3001502,
            say = "story_801099_015",
            state = "normal"
        },
        {
            role = 10040,
            say = "story_801099_016",
            state = "normal",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10040
                },
                {
                    fadeOut = 0.3,
                    role = 3001502
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 40006,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801099_017",
                    jump = "Story_018"
                }
            }
        }
    },
    Story_018 = {
        {
            role = 10040,
            say = "story_801099_018",
            state = "normal",
            gray = "none"
        },
        {
            role = 10040,
            say = "story_801099_019",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40006
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10040,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.3,
                    role = 3001502,
                    fadePos = "right_2"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801099_020",
                    jump = "Story_021"
                }
            }
        }
    },
    Story_021 = {
        {
            role = 10040,
            say = "story_801099_021",
            state = "however"
        },
        {
            role = 10040,
            say = "story_801099_022",
            state = "normal"
        },
        {
            menu = {
                {
                    text = "story_801099_023",
                    jump = "Story_024"
                }
            }
        }
    },
    Story_024 = {
        {
            role = 10040,
            say = "story_801099_024"
        },
        {
            menu = {
                {
                    text = "story_801099_025",
                    jump = "Story_026"
                }
            }
        }
    },
    Story_026 = {
        {
            role = 10040,
            say = "story_801099_026",
            state = "angry"
        },
        {
            role = 10040,
            say = "story_801099_027",
        },
        {
            menu = {
                {
                    text = "story_801099_028",
                    jump = "Story_029"
                }
            }
        }
    },
    Story_029 = {
        {
            role = 3001502,
            say = "story_801099_029",
            state = "however"
        },
        {
            commends = {
                {
                    soundEffect = "se_finger_snap"
                },
                {
                    filter = "white",
                    color = {217,191,239,0.7},
                    layer = "forward",
                    time = 0.5
                },
                {
                    delay = 1
                },
                {
                    filter = "",
                    time = 0.5
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10040,
            say = "story_801099_030",
            state = "however",
            commends = {
                {
                    role = 3001502,
                    state = "smile"
                }
            }
        },
        {
            role = 10040,
            say = "story_801099_031",
            state = "normal"
        },
        {
            role = 10040,
            say = "story_801099_032",
            state = "however"
        },
        {
            menu = {
                {
                    text = "story_801099_033",
                    jump = "Story_034"
                }
            }
        }
    },
    Story_034 = {
        {
            role = 10040,
            say = "story_801099_034",
            state = "normal"
        },
        {
            role = 10040,
            say = "story_801099_035"
        },
        {
            role = 10040,
            say = "story_801099_036",
            state = "normal"
        },
        {
            role = 10040,
            say = "story_801099_037"
        },
        {
            menu = {
                {
                    text = "story_801099_038",
                    jump = "Story_039"
                }
            }
        }
    },
    Story_039 = {
        {
            commends = {
                {
                    move = "right_4",
                    role = 10040,
                    time = 0.7
                },
                {
                    delay = 0.5
                },
                {
                    fadeOut = 0.2,
                    role = 10040,
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801099_039"
        },
        {
            commends = {
                {
                    soundEffect = "se_door_close"
                },
                {
                    delay = 0.3
                },
                {
                    move = "center",
                    role = 3001502,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 3001502,
            say = "story_801099_040",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801099_041",
                    jump = "Story_042"
                }
            }
        }
    },
    Story_042 = {
        {
            role = 3001502,
            say = "story_801099_042",
            state = "however"
        },
        {
            role = 3001502,
            say = "story_801099_043",
            state = "happy"
        },
        {
            role = 3001502,
            say = "story_801099_044",
            state = "smile"
        },
        {
            role = 3001502,
            say = "story_801099_045",
            state = "shy"
        },
        {
            role = 3001502,
            say = "story_801099_046",
            state = "smile"
        },
        {
            role = 3001502,
            say = "story_801099_047",
            state = "angry"
        },
        {
            menu = {
                {
                    text = "story_801099_048",
                    jump = "Story_049",
                }
            }
        }
    },
    Story_049 = {
        {
            role = 3001502,
            say = "story_801099_049",
            state = "smile"
        },
        {
            menu = {
                {
                    text = "story_801099_050",
                    jump = "Story_051"
                }
            }
        }
    },
    Story_051 = {
        {
            role = 3001502,
            say = "story_801099_051",
            state = "shy"
        },
        {
            role = 0,
            say = "story_801099_052"
        },
        {
            role = 3001502,
            say = "story_801099_053",
            state = "happy",
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 1,
                    role = 3001502
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_801099_054"
        },
        {
            role = 0,
            say = "story_801099_055"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 40006,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801099_056",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_801099_057",
                    jump = "Story_058"
                }
            }
        }
    },
    Story_058 = {
        {
            commends = {
                {
                    soundEffect = "se_maintenance"
                },
                {
                    fadeOut = 0.3,
                    role = 40006
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 40008,
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_801099_058",
            gray = "none"
        },
        {
            role = 0,
            say = "story_801099_059",
            gray = "none"
        },
        {
            jump = "Story_end"
        }
        -- 触发le
        -- HAPPY END
    },
    Story_end = {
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
                    bgm = "amb_windbell",
                    time = 2
                },
                {
                    scene = "bg_8010_end_5",
                    time = 3,
                    transition = "blur"
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 2,
                    role = 99996,
                    state = "item2",
                    fadePos = "center"
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 2,
                    role = 99997,
                    state = "item1",
                    fadePos = "center"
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
                    role = 99998
                },
                {
                    fadeOut = 2,
                    role = 99999
                },
                {
                    fadeOut = 2,
                    role = 99997
                },
                {
                    fadeOut = 2,
                    role = 99996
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