return {
    title = "role_story_title_1",
    desc = "story_102201_desc",
    chapter_id = "102201",
    lock = "starlink_story_unlock_1",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.5秒
    -- 音频资源
    -- BGM资源:
    --   - bgm_daily
    Actors = {
        -- '不破真昼'
        [10022] = {
            role_id = 10022,
            name = "role_name_10022",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -50, y = -45}
        },
        -- '旁白'
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- '猫咪'
        [30001] = {
            role_id = 30001,
            name = "story_role_name_16",
            sex = 1,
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
                    scene = "bg_seaside_promenade",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        -- 五分钟后，根据不破真昼提供的地址，来到了一番街某个豪华酒店旁。
        {
            role = 0,
            say = "story_102201_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_daily",
                    time = 2.0,
                    gradully = true,
                    autoPlay = true
                },
                {
                    role = 10022,
                    fadeIn = 1,
                    fadePos = "center"

                },
                {
                    role = 10022,
                    state = "HAIXIU"
                },
                {
                    delay = 1.5
                },
            }
        },
        -- ……
        {
            role = 10022,
            say = "story_102201_002",
            commends = {
                {
                    roleVoice = "storyVoice_10022_5",
                    role = 10022
                }
            }
        },
        -- 喵~
        {
            role = 30001,
            say = "story_102201_003"
        },
        -- …………
        {
            role = 10022,
            say = "story_102201_004",
            state = "WUNAI",
            commends = {
                {
                    roleVoice = "4002",
                    role = 10022
                }
            }
        },
        -- 咪呜~~
        {
            role = 30001,
            say = "story_102201_005"
        },
        -- 这是……
        -- 在干什么？
        {
            menu = {
                {
                    jump = "Story_007",
                    text = "story_102201_006_A"
                },
                {
                    jump = "Story_007",
                    text = "story_102201_006_B"
                },
            }
        },
    },
    Story_007 = {
        -- 队长。
        {
            role = 10022,
            say = "story_102201_007",
            state = "normal",
            commends = {
                {
                    roleVoice = "storyVoice_10022_8",
                    role = 10022
                }
            }
        },
        -- 它一直纠缠我，绊住双脚。
        {
            role = 10022,
            say = "story_102201_008"
        },
        -- 麻雀研讨会就要迟到了，怎么办……
        {
            role = 10022,
            say = "story_102201_009",
            state = "WUNAI"
        },
        -- 直接离开不就好了？
        -- 为什么不离开呢？
        {
            menu = {
                {
                    jump = "Story_011",
                    text = "story_102201_010_A"
                },
                {
                    jump = "Story_011",
                    text = "story_102201_010_B"
                },
            }
        },
    },
    Story_011 = {
        -- 似乎……不该这么一走了之。
        {
            role = 10022,
            say = "story_102201_011"
        },
        -- 可是不知道……该做什么。
        {
            role = 10022,
            say = "story_102201_012",
            state = "HAIXIU",
            commends = {
                {
                    roleVoice = "5007",
                    role = 10022
                }
            }
        },
        -- 不破，你莫非……
        -- 很喜欢猫？
        {
            menu = {
                {
                    jump = "Story_014",
                    text = "story_102201_013_A"
                },
                {
                    jump = "Story_014",
                    text = "story_102201_013_B"
                },
            }
        },
    },
    Story_014 = {
        -- 喜欢……？
        {
            role = 10022,
            say = "story_102201_014",
            state = "WUNAI",
            commends = {
                {
                    roleVoice = "5004",
                    role = 10022
                }
            }
        },
        -- 是这样吗？
        {
            role = 10022,
            say = "story_102201_015"
        },
        -- 我不知道。
        {
            role = 10022,
            say = "story_102201_016",
            state = "HAIXIU",
            commends = {
                {
                    roleVoice = "7007",
                    role = 10022
                }
            }
        },
        -- 那为什么不摸一摸？
        {
            menu = {
                {
                    jump = "Story_018",
                    text = "story_102201_017_A"
                },
            }
        },
    },
    Story_018 = {
        -- ……
        {
            role = 10022,
            say = "story_102201_018",
            state = "WUNAI",
            commends = {
                {
                    roleVoice = "7006",
                    role = 10022
                }
            }
        },
        -- 但，爷爷不允许……
        {
            role = 10022,
            say = "story_102201_019"
        },
        -- 只是摸一下小猫而已
        -- 试试看吧
        {
            menu = {
                {
                    jump = "Story_021",
                    text = "story_102201_020_A"
                },
                {
                    jump = "Story_021",
                    text = "story_102201_020_B"
                },
            }
        },
    },
    Story_021 = {
        -- ……（抚摸）
        {
            role = 10022,
            say = "story_102201_021",
            state = "normal",
            commends = {
                {
                    roleVoice = "4001",
                    role = 10022
                }
            }
        },
        -- …………（抚摸，抚摸）
        {
            role = 10022,
            say = "story_102201_022",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "8001",
                    role = 10022
                }
            }
        },
        -- ……跑掉了。
        {
            role = 10022,
            say = "story_102201_023",
            state = "WUNAI",
            commends = {
                {
                    roleVoice = "5007",
                    role = 10022
                }
            }
        },
        -- 感觉如何
        {
            menu = {
                {
                    jump = "Story_025",
                    text = "story_102201_024"
                },
            }
        },
    },
    Story_025 = {
        -- 很奇妙……
        {
            role = 10022,
            say = "story_102201_025",
            state = "normal"
        },
        -- 感受到了……陌生的东西。
        {
            role = 10022,
            say = "story_102201_026"
        },
        -- ……
        {
            role = 10022,
            say = "story_102201_027",
            state = "HAIXIU",
            commends = {
                {
                    roleVoice = "7006",
                    role = 10022
                }
            }
        },
        -- 啊，时间，要到了。
        {
            role = 10022,
            say = "story_102201_028",
            state = "normal"
        },
        -- 我要走了。
        {
            role = 10022,
            say = "story_102201_029"
        },
        -- 队长，谢谢你来帮我。
        {
            role = 10022,
            say = "story_102201_030",
            state = "KAIXIN",
            commends = {
                {
                    roleVoice = "5009",
                    role = 10022
                }
            }
        },
        {
            commends = {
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
                    scene = "",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 2
                },
            }
        },
    },
}
