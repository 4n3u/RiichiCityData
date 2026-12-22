return {
    title = "story_801301_title",
    desc = "story_801301_desc",
    chapter_id = "801301",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    -- 旁白 = 0
    -- 我 = 1
    -- 银 = 10042
    -- 阳菜 = 10023
    -- V = 10048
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
        [10042] = {
            role_id = 10042,
            name = "role_name_10042",
            sex = 1,
            scale = {x = 0.9, y = 0.9},
            offset = {x = -120, y = -40},
            skin_id = 1004203
        },
        -- 犬饲阳菜
        [100230] = {
            role_id = 10023,
            name = "role_name_10023",
            sex = 1,
            scale = {x = 0.88,y = 0.88},
            offset = {x = -80, y = 10}
        },
        -- 犬饲阳菜
        [10023] = {
            role_id = 10023,
            name = "role_name_10023",
            sex = 1,
            scale = { x = 0.85, y = 0.85 },
            offset = { x = -80, y = 10 },
            skin_id = 1002304
        },
        [1002301] = {
            role_id = 10023,
            name = "role_name_10023",
            sex = 1,
            scale = {x = 1.5,y = 1.5},
            offset = {x = -20, y = -120},
            skin_id = 1002304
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
                -- mark = 海上游艇边
                {
                    scene = "bg_8013_1",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_summer_wave",
                    time = 2
                },
                {
                    delay = 2.5
                },
            }
        },
        {
            role = 0,
            say = "story_801301_001",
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
            say = "story_801301_002"
        },
        {
            role = 0,
            say = "story_801301_003"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10042,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10042,
            say = "story_801301_004",
            commends = {
                {
                    roleVoice = "6009",
                    role = 10042
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801301_005",
                    jump = "Story_006"
                }
            }
        }
    },
    Story_006 = {
        {
            role = 10042,
            say = "story_801301_006"
        },
        {
            role = 10042,
            say = "story_801301_007A"
        },
        {
            role = 10042,
            say = "story_801301_007B"
        },
        {
            menu = {
                {
                    text = "story_801301_008",
                    jump = "Story_009"
                }
            }
        }
    },
    Story_009 = {
        {
            role = 1,
            say = "story_801301_009",
        },
        {
            role = 10042,
            say = "story_801301_010",
        },
        {
            role = 10042,
            say = "story_801301_011",
        },
        {
            commends = {
                {
                    move = "right_4",
                    effect = "jump",
                    role = 10042,
                    time = 0.5
                },
                {
                    fadeOut = 0.5,
                    role = 10042,
                },
                {
                    delay = 0.5
                },
                {
                    soundEffect = "se_story_fall_water"
                },
                {
                    delay = 0.3
                },
            }
        },
        {
            role = 0,
            say = "story_801301_012",
        },
        {
            role = 1,
            say = "story_801301_013",
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 100230,
                    fadePos = "left_4"
                },
                {
                    move = "left_2",
                    role = 100230,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 100230,
            say = "story_801301_014",
            commends = {
                {
                    roleVoice = "storyVoice_10023_1",
                    role = 10023
                }
            }
        },
        {
            role = 1,
            say = "story_801301_015",
        },
        {
            role = 100230,
            say = "story_801301_016",
        },
        {
            commends = {
                {
                    move = "center",
                    role = 100230,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 100230,
            say = "story_801301_017",
        },
        {
            role = 100230,
            say = "story_801301_018",
            commends = {
                {
                    action = "squat",
                    role = 100230,
                    time = 0.7,
                    count = 1
                },
            }
        },
        {
            role = 0,
            say = "story_801301_019",
        },
        {
            menu = {
                {
                    text = "story_801301_020",
                    jump = "Story_021"
                }
            }
        }
    },
    Story_021 = {
        {
            role = 1,
            say = "story_801301_021"
        },
        {
            role = 1,
            say = "story_801301_022"
        },
        {
            role = 100230,
            say = "story_801301_023"
        },
        {
            role = 1,
            say = "story_801301_024"
        },
        {
            role = 100230,
            say = "story_801301_025",
            commends = {
                {
                    roleVoice = "storyVoice_10023_2",
                    role = 10023
                }
            }
        },
        -- 放大版的阳菜
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 1.5,
                    layer = "forward"
                },
                {
                    delay = 2
                },
                {
                    soundEffect = "se_swish"
                },
                {
                    delay = 1
                },
                {
                    fadeOut = 0,
                    role = 100230
                },
                {
                    fadeIn = 0,
                    role = 1002301,
                    fadePos = "center"
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 1002301,
            say = "story_801301_026"
        },
        {
            role = 1002301,
            say = "story_801301_027",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801301_028",
                    jump = "Story_029"
                }
            }
        }
    },
    Story_029 = {
        {
            role = 1,
            say = "story_801301_029"
        },
        {
            role = 1002301,
            say = "story_801301_030",
            commends = {
                {
                    roleVoice = "storyVoice_10023_2",
                    role = 10023
                }
            }
        },
        {
            jump = "Story_031"
        }
    },
    -- tips
    Story_031 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1002301,
                },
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
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_801301_031",
            commends = {
                {
                    setSayDialog = "NarrationSayDialog"
                },
                {
                    sayDisplay = true
                }
            }
        },
        {
            commends = {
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
                    scene = "bg_8013_1",
                    transition = "blur",
                    time = 2
                },
                {
                    resumeBgm = true,
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            role = 1,
            say = "story_801301_032"
        },
        {
            role = 1,
            say = "story_801301_033"
        },
        {
            menu = {
                {
                    text = "story_801301_034",
                    jump = "Story_035"
                }
            }
        }
    },
    Story_035 = {
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10023,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10023,
            say = "story_801301_035",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10023,
            say = "story_801301_036"
        },
        {
            role = 1,
            say = "story_801301_037"
        },
        {
            role = 10023,
            say = "story_801301_038"
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 10023,
                    time = 0.5,
                },
                {
                    delay = 0.5,
                },
                {
                    fadeOut = 0,
                    role = 10023
                },
                {
                    delay = 0.2
                }
            }
        },
        {
            role = 1,
            say = "story_801301_039"
        },
        {
            role = 0,
            say = "story_801301_040"
        },
        -- todo:吟唱
        {
            role = 10048,
            say = "story_801301_041",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    pauseBgm = true
                }
            }
        },
        {
            role = 1,
            say = "story_801301_042"
        },
        {
            commends = {
                {
                    shot = {
                        {
                            path = {50},
                            type = "curve",
                            time = 1.5,
                            focal = 1.3
                        }
                    }
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801301_043"
        },
        {
            role = 0,
            say = "story_801301_044"
        },
        {
            role = 0,
            say = "story_801301_045"
        },
        {
            menu = {
                {
                    text = "story_801301_046",
                    jump = "Story_047"
                }
            }
        }
    },
    Story_047 = {
        {
            role = 0,
            say = "story_801301_047"
        },
        {
            menu = {
                {
                    text = "story_801301_048",
                    jump = "Story_049"
                }
            }
        }
    },
    Story_049 = {
        {
            commends = {
                {
                    scene = "",
                    transition = "black",
                    time = 0.5
                },
                {
                    delay = 0.7
                },
                {
                    soundEffect = "se_story_fall_water"
                },
                {
                    delay = 0.3
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            time = 0,
                            focal = 1
                        }
                    }
                },
                {
                    delay = 0.5
                },
                {
                    scene = "bg_8013_3",
                    transition = "blur",
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_801301_049",
            commends = {
                {
                    bgm = "amb_wave",
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_801301_050"
        },
        {
            role = 0,
            say = "story_801301_051",
            commends = {
                {
                    filter = "bg_black",
                    color = {255,255,255,0.5},
                    time = 0.5,
                    layer = "forward"
                }
            }
        },
        {
            role = 0,
            say = "story_801301_052"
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
                    transition = "blur",
                    time = 1.5
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        }
    }
}
