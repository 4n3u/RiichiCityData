return {
    title = "story_800604_title",
    desc = "story_800604_desc",
    chapter_id = "800604",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Controller = "WhiteLoverCtrl",
    coverRole = {50003},
    coverBg = "center_levelinformation_story_bg_04",

    Actors = {
        [99997] = {
            name = "FA_ROLE_NAME_009",
            sex = 2,
            custom = "npc_50007"
        },
        [99998] = {
            name = "FA_ROLE_NAME_009",
            sex = 2,
            custom = "npc_50007"
        },
        [99999] = {
            name = "FA_ROLE_NAME_009",
            sex = 2,
            custom = "npc_50007"
        },
        [50000] = {
            role_id = 10013,
            name = "FA_ROLE_NAME_001",
            sex = 1,
            custom = "npc_50000",
            scale = {x = 1,y = 1},
            offset = {x = -80, y = 0}
        },
        [50003] = {
            role_id = 10006,
            name = "FA_ROLE_NAME_005",
            sex = 1,
            custom = "npc_50003"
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
                    setSayDialog = "WhiteLoverSayDialog",
                },
                {
                    setOptionsDialog = "WhiteLoverOptionsDialog",
                },
                {
                    scene = "bg_village",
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
                    delay = 1.5
                },
            }
        },
        {
            commends = {
                {
                    fadeIn = 1,
                    role = 50000,
                    fadePos = "center"
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_village",
                    time = 3,
                    auto = true
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            role = 50000,
            say = "story_800604_001",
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
                    text = "story_800604_002",
                    jump = "Story_003"
                }
            }
        }
    },
    Story_003 = {
        {
            role = 0,
            say = "story_800604_003"
        },
        {
            role = 0,
            say = "story_800604_004"
        },
        {
            role = 50000,
            say = "story_800604_005"
        },
        {
            menu = {
                {
                    text = "story_800604_006",
                    jump = "Story_007"
                }
            }
        }
    },
    Story_007 = {
        {
            role = 50000,
            say = "story_800604_007"
        },
        {
            role = 50000,
            say = "story_800604_008",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800604_009",
                    jump = "Story_010"
                }
            }
        }
    },
    Story_010 = {
        {
            role = 50000,
            say = "story_800604_010"
        },
        {
            role = 0,
            say = "story_800604_011"
        },
        {
            role = 0,
            say = "story_800604_012",
            commends = {
                {
                    move = "right_1",
                    role = 50000,
                    time = 0.5
                }
            }
        },
        {
            role = 50000,
            say = "story_800604_013"
        },
        {
            menu = {
                {
                    text = "story_800604_014",
                    jump = "Story_015"
                }
            }
        }
    },
    Story_015 = {
        {
            role = 50000,
            say = "story_800604_015",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 50000,
            say = "story_800604_016"
        },
        {
            menu = {
                {
                    text = "story_800604_017",
                    jump = "Story_018"
                }
            }
        }
    },
    Story_018 = {
        {
            role = 50000,
            say = "story_800604_018",
            bubble = "however",
            commends = {
                {
                    move = "center",
                    role = 50000,
                    time = 0.5
                },
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 50000,
            say = "story_800604_019"
        },
        {
            menu = {
                {
                    text = "story_800604_020",
                    jump = "Story_021"
                }
            }
        }
    },
    Story_021 = {
        {
            role = 50000,
            say = "story_800604_021"
        },
        {
            menu = {
                {
                    text = "story_800604_022",
                    jump = "Story_023"
                }
            }
        }
    },
    Story_023 = {
        {
            role = 50000,
            say = "story_800604_023"
        },
        {
            menu = {
                {
                    text = "story_800604_024",
                    jump = "Story_025"
                }
            }
        }
    },
    Story_025 = {
        {
            role = 50000,
            say = "story_800604_025"
        },
        {
            menu = {
                {
                    text = "story_800604_026",
                    jump = "Story_027"
                }
            }
        }
    },
    Story_027 = {
        {
            role = 0,
            say = "story_800604_027",
        },
        {
            role = 50000,
            say = "story_800604_028"
        },
        {
            role = 50000,
            say = "story_800604_029"
        },
        {
            role = 0,
            say = "story_800604_030",
            gray = "none",
        },
        {
            role = 0,
            say = "story_800604_031",
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    fadeOut = 0.3,
                    role = 50000
                },
                {
                    scene = "",
                    transition = "black",
                    time = 2.5
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_puppetry",
                    time = 2
                },
                {
                    shot = {
                        {
                            path = {94},
                            typer = "line",
                            time = 0,
                            focal = 1.1
                        }
                    }
                },
                {
                    scene = "cg_800604_1",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    shot = {
                        {
                            path = {94,105},
                            type = "line",
                            time = 4,
                            focal = 1.1
                        }
                    }
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800604_032",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_800604_033",
                    jump = "Story_034"
                }
            }
        }
    },
    Story_034 = {
        {
            role = 50000,
            say = "story_800604_034"
        },
        {
            role = 0,
            say = "story_800604_035",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_800604_036",
                    jump = "Story_037"
                }
            }
        }
    },
    Story_037 = {
        {
            role = 0,
            say = "story_800604_037",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_800604_038",
                    jump = "Story_039"
                }
            }
        }
    },
    Story_039 = {
        {
            role = 0,
            say = "story_800604_039",
            gray = "none"
        },
        {
            role = 0,
            say = "story_800604_040",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_800604_041",
                    jump = "Story_042"
                }
            }
        }
    },
    Story_042 = {
        {
            role = 50000,
            say = "story_800604_042"
        },
        {
            role = 0,
            say = "story_800604_043",
            commends = {
                {
                    pauseBgm = true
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
                    delay = 1
                },
                {
                    shot = {
                        {
                            path = {0},
                            time = 0,
                            focal = 1
                        }
                    }
                },
                {
                    delay = 1
                },
                {
                    scene = "bg_village",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 50000,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_800604_044"
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 50000,
                    time = 0.7
                },
                {
                    delay = 0.4
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 50003,
                    fadePos = "right_1",
                    flipX = -1
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 50003,
            say = "story_800604_045",
            sayRoleName = "story_role_name_0"
        },
        {
            role = 50000,
            say = "story_800604_046"
        },
        -- 表情切换
        -- 我还没有尽兴，再为我跳一支如何？
        {
            role = 50003,
            say = "story_800604_047",
            sayRoleName = "story_role_name_0",
            state = "xiao"
        },
        {
            menu = {
                {
                    text = "story_800604_048",
                    jump = "Story_049"
                }
            }
        }
    },
    Story_049 = {
        {
            role = 50000,
            say = "story_800604_049",
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_800604_050"
        },
        -- 表情切换
        -- 真不听话呢，看来，还是得将你变成我的藏品才行~
        {
            role = 50003,
            say = "story_800604_051",
            sayRoleName = "story_role_name_0",
            state = "wunai",
            commends = {
                {
                    bgm = "bgm_question",
                    time = 2
                },
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 50000
                },
                {
                    fadeOut = 0.3,
                    role = 50003
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 99997,
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 99998,
                    fadePos = "left_2"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 99999,
                    fadePos = "right_2"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_800604_052",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "story_800604_053",
                    jump = "Story_054"
                }
            }
        }
    },
    Story_054 = {
        {
            role = 50000,
            say = "story_800604_054"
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
                    role = 99999
                },
                {
                    fadeOut = 0.3,
                    role = 99998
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