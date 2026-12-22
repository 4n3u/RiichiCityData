return {
    title = "story_801309_title",
    desc = "story_801309_desc",
    chapter_id = "801309",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    -- 旁白 = 0
    -- 我 = 1
    -- V = 10048
    -- 绘芽子 = 10036
    Actors = {
        -- 旁白
        [0] = {
            role_id = 0,
            sex = 2
        },
        [1] = {
            role_id = 0,
            sex = 2,
            name = "player_name",
        },
        -- 绘芽子
        [10036] = {
            role_id = 10036,
            sex = 1,
            name = "role_nmae_10036",
            scale = { x = 1, y = 1 },
            offset = { x = -50, y = -70 }
        },
        -- 子弹
        [40006] = {
            role_id = 40002,
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "35rd_item_1",
        },
        [50003] = {
            role_id = 50001,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "35rd_cg_3"
        },
    },

    StoryStart = {
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    filter = "bg_black",
                    color = { 255, 255, 255, 1 },
                    time = 0,
                    layer = "forward"
                },
                {
                    scene = "bg_8013_12",
                    transition = "blur",
                    time = 0
                },
                {
                    skipTo = "Story_040"
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 0,
            say = "story_801309_001",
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
                    filter = "",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801309_002",
            commends = {
                {
                    bgm = "bgm_summer_wave",
                    time = 2
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801309_003",
                    jump = "Story_004"
                }
            }
        }
    },
    Story_004 = {
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10036,
                    fadePos = "center_down",
                    state = "WEIXIAO",
                    subState = "KAIXIN"
                },
                {
                    move = "center",
                    role = 10036,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10036,
            say = "story_801309_004",
            commends = {
                {
                    roleVoice = "storyVoice_10036_4",
                    role = 10036
                }
            }
        },
        {
            role = 10036,
            say = "story_801309_005",
            subState = "JINGYA"
        },
        {
            menu = {
                {
                    text = "story_801309_006",
                    jump = "Story_007"
                }
            }
        }
    },
    Story_007 = {
        {
            role = 1,
            say = "story_801309_007"
        },
        {
            role = 10036,
            say = "story_801309_008",
            subState = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10036_3",
                    role = 10036
                }
            }
        },
        {
            role = 10036,
            say = "story_801309_009"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10036,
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
                    text = "story_801309_010",
                    jump = "Story_011"
                }
            }
        }
    },
    Story_011 = {
        {
            role = 10036,
            say = "story_801309_011",
            gray = "none"
        },
        {
            role = 1,
            say = "story_801309_012",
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
                    role = 10036,
                    fadePos = "center",
                    state = "WUNAI",
                    subState = "normal"
                },
                {
                    delay = 0.4
                }
            }
        },
        {
            role = 10036,
            say = "story_801309_013",
            commends = {
                {
                    roleVoice = "storyVoice_10036_2",
                    role = 10036
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801309_014",
                    jump = "Story_015"
                }
            }
        }
    },
    Story_015 = {
        {
            role = 10036,
            say = "story_801309_015",
            state = "normal",
        },
        {
            role = 10036,
            say = "story_801309_016"
        },
        {
            role = 10036,
            say = "story_801309_017"
        },
        {
            role = 10036,
            say = "story_801309_018",
            subState = "JINGYA"
        },
        {
            role = 10036,
            say = "story_801309_019",
            state = "WUNAI",
            subState = "normal",
            commends = {
                {
                    roleVoice = "7007",
                    role = 10036
                }
            }
        },
        {
            role = 10036,
            say = "story_801309_020"
        },
        {
            role = 10036,
            say = "story_801309_021",
            state = "WEIXIAO",
            subState = "KAIXIN"
        },
        {
            menu = {
                {
                    text = "story_801309_022",
                    jump = "Story_023"
                }
            }
        }
    },
    Story_023 = {
        {
            role = 10036,
            say = "story_801309_023",
            state = "HAIXIU",
            subState = "BIXIN"
        },
        {
            role = 10036,
            say = "story_801309_024",
            state = "normal",
            subState = "WEIXIAO"
        },
        {
            role = 0,
            say = "story_801309_025"
        },
        {
            role = 0,
            say = "story_801309_026"
        },
        {
            role = 0,
            say = "story_801309_027"
        },
        -- todo:人声
        {
            role = 0,
            say = "story_801309_028"
        },
        {
            role = 10048,
            say = "story_801309_029",
            sayRoleName = "story_role_name_0"
        },
        {
            role = 1,
            say = "story_801309_030"
        },
        {
            role = 10036,
            say = "story_801309_031",
            state = "WEIXIAO",
            subState = "WEIXIAO"
        },
        {
            role = 10036,
            say = "story_801309_032"
        },
        {
            role = 10036,
            say = "story_801309_033",
            subState = "KAIXIN"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 10036,
                    time = 0.7
                },
                {
                    fadeOut = 0.7,
                    role = 10036
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1,
            say = "story_801309_034"
        },
        {
            menu = {
                {
                    text = "story_801309_035",
                    jump = "Story_036"
                }
            }
        }
    },
    Story_036 = {
        {
            role = 0,
            say = "story_801309_036"
        },
        {
            role = 0,
            say = "story_801309_037"
        },
        {
            role = 0,
            say = "story_801309_038"
        },
        {
            menu = {
                {
                    text = "story_801309_039",
                    jump = "Story_040"
                }
            }
        }
    },
    Story_040 = {
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    soundEffect = "se_door_open"
                },
                {
                    filter = "white",
                    color = { 255, 255, 255, 1 },
                    time = 2,
                    layer = "forward"
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    delay = 2.5
                },
                {
                    scene = "cg_8013_4",
                    transition = "blur",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 50003,
                    fadePos = "center",
                    animation = "IDLE3",
                    state = "normal"
                },
                {
                    delay = 1.5
                },
                {
                    bgm = "bgm_event_35rd_3",
                    time = 2,
                },
                {
                    shot = {
                        {
                            path = { 13 },
                            focal = 2,
                            time = 0,
                            typer = "line"
                        }
                    }
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    shot = {
                        {
                            path = { 46 },
                            focal = 2,
                            time = 4,
                            typer = "line"
                        }
                    }
                },
                {
                    delay = 3.5
                },
                {
                    filter = "white",
                    time = 1.5,
                    layer = "forward"
                },
                {
                    delay = 1.5
                },
                {
                    shot = {
                        {
                            path = { 55 },
                            focal = 2,
                            time = 0,
                            typer = "line"
                        }
                    }
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    shot = {
                        {
                            path = { 22 },
                            focal = 2,
                            time = 4,
                            typer = "line"
                        }
                    }
                },
                {
                    delay = 3.5
                },
                {
                    filter = "white",
                    time = 1.5,
                    layer = "forward"
                },
                {
                    delay = 1.5
                },
                {
                    shot = {
                        {
                            path = { 0 },
                            focal = 1.5,
                            time = 0,
                            typer = "line"
                        }
                    }
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    shot = {
                        {
                            path = { 0 },
                            focal = 1,
                            time = 4,
                            typer = "line"
                        }
                    }
                },
                {
                    delay = 4.5
                },
                {
                    filter = "white",
                    time = 1.5,
                    layer = "forward"
                },
                {
                    delay = 1.5
                },
                {
                    role = 50003,
                    animation = "IDLE2"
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
            role = 10048,
            say = "story_801309_041",
            sayRoleName = "story_role_name_801302",
            gray = "none",
            commends = {
                {
                    setSayDialog = "CGSayDialog",
                },
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 10048,
            say = "story_801309_042",
            gray = "none",
            commends = {
                {
                    roleVoice = "storyVoice_10048_31",
                    role = 10048
                },
                {
                    delay = 7.8
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801309_043",
                    jump = "Story_044"
                }
            }
        }
    },
    Story_044 = {
        {
            role = 10048,
            say = "story_801309_044",
            gray = "none",
            commends = {
                {
                    roleVoice = "storyVoice_10048_32",
                    role = 10048
                },
                {
                    delay = 5
                }
            }
        },
        {
            role = 10048,
            say = "story_801309_045",
            gray = "none",
            commends = {
                {
                    roleVoice = "storyVoice_10048_33",
                    role = 10048
                },
                {
                    role = 50003,
                    state = "WEIXIAO"
                },
                {
                    delay = 6.2
                }
            }
        },
        {
            role = 10048,
            say = "story_801309_046",
            gray = "none",
            commends = {
                {
                    roleVoice = "storyVoice_10048_34",
                    role = 10048
                },
                {
                    delay = 7
                }
            }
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
                    filter = "white",
                    time = 4,
                    layer = "forward"
                },
                {
                    pauseBgm = true,
                    time = 4
                },
                {
                    delay = 4
                }
            }
        }
    },
}
