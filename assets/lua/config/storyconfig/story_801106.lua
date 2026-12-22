return {
    title = "story_801106_title",
    desc = "story_801106_desc",
    chapter_id = "801106",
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
            name = "story_role_name_0",
            sex = 2,
            scale = { x = 0.93, y = 0.93 },
            offset = { x = -180, y = 0 }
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
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "AKSayDialog"
                },
                {
                    delay = 1
                },
            }
        },
        {
            role = 0,
            say = "story_801106_001",
        },
        {
            role = 30001,
            say = "story_801106_002",
            commends = {
                {
                    roleVoice = "g01_old",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_003",
            commends = {
                {
                    roleVoice = "g02_old",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_004",
            commends = {
                {
                    roleVoice = "g03_old",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_005",
            commends = {
                {
                    roleVoice = "g04_old",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_006",
            commends = {
                {
                    roleVoice = "g05_old",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_007",
            commends = {
                {
                    roleVoice = "g06_old",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_008",
            commends = {
                {
                    roleVoice = "g07_old",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_009",
            commends = {
                {
                    roleVoice = "g08_old",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_010",
            commends = {
                {
                    roleVoice = "g09_old",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_011",
            commends = {
                {
                    roleVoice = "g10_old",
                    role = 20008
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_ak_4_1",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "amb_wind",
                    time =2
                },
                {
                    soundEffect = "se_wind_leaf"
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_012",
            commends = {
                {
                    roleVoice = "g11_old",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_013",
            commends = {
                {
                    roleVoice = "g12_old",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_014",
            commends = {
                {
                    roleVoice = "g13_old",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_015",
            commends = {
                {
                    roleVoice = "g14_old",
                    role = 20008
                },
                {
                    scene = "bg_ak_4_2",
                    transition = "blur",
                    time = 1
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_016",
            commends = {
                {
                    roleVoice = "g15_old",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_017",
            commends = {
                {
                    roleVoice = "g16_old",
                    role = 20008
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_018",
            commends = {
                {
                    roleVoice = "g17_old",
                    role = 20008
                },
                {
                    scene = "bg_ak_4_3",
                    transition = "blur",
                    time = 1
                }
            }
        },
        {
            role = 30001,
            say = "story_801106_019",
            commends = {
                {
                    roleVoice = "g18_old",
                    role = 20008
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
                    scene = "",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        }
    }
}