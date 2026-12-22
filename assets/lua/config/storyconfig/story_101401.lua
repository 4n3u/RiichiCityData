return {
    title = "role_story_title_1",
    desc = "story_101401_desc",
    chapter_id = "101401",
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
        -- '旁白'
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- 原道雪
        [10014] = {
            role_id = 10014,
            name = "role_name_10014",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -60, y = -35}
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
                    scene = "bg_clothing_mall",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        {
            commends = {
                {
                    role = 10014,
                    fadeIn = 1,
                    fadePos = "center"

                },
                {
                    bgm = "bgm_daily",
                    time = 2.0,
                    gradully = true,
                    autoPlay = true
                },
                {
                    delay = 1.5
                },
            }
        },
        -- ……
        {
            role = 10014,
            say = "story_101401_001",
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
                    move = "left_2",
                    role = 10014,
                    time = 0.7,
                },
                {
                    delay = 1
                }
            }
        },
        -- ……
        {
            role = 10014,
            say = "story_101401_002"
        },
        {
            commends = {
                {
                    move = "right_2",
                    role = 10014,
                    time = 1.2,
                },
                {
                    delay = 1.5
                }
            }
        },
        -- ……
        {
            role = 10014,
            say = "story_101401_003"
        },
        -- 这是在……？
        -- 为什么走来走去的？
        {
            menu = {
                {
                    jump = "Story_005",
                    text = "story_101401_004_A"
                },
                {
                    jump = "Story_005",
                    text = "story_101401_004_B"
                },
            }
        },
    },
    Story_005 = {
        {
            commends = {
                {
                    move = "center",
                    role = 10014,
                    time = 0.7,
                },
                {
                    delay = 1
                }
            }
        },
        -- 队、队长！
        {
            role = 10014,
            say = "story_101401_005",
            commends = {
                {
                    roleVoice = "6009",
                    role = 10014
                }
            }
        },
        -- 不，这是因为……
        {
            role = 10014,
            say = "story_101401_006"
        },
        -- 此前、此前从未做过这种事……
        {
            role = 10014,
            say = "story_101401_007",
        },
        -- 只是搭配些新衣服
        -- 有那么困难吗？
        {
            menu = {
                {
                    jump = "Story_009",
                    text = "story_101401_008_A"
                },
                {
                    jump = "Story_009",
                    text = "story_101401_008_B"
                },
            }
        },
    },
    Story_009 = {
        -- 此前，我只穿过备好的成衣，衣服对我来说只是蔽体之用……
        {
            role = 10014,
            say = "story_101401_009"
        },
        -- 结实耐用，这就是我对衣物的所有要求。
        {
            role = 10014,
            say = "story_101401_010"
        },
        -- 此时要选择合适的衣服作为搭配，实在无从下手……
        {
            role = 10014,
            say = "story_101401_011",
            commends = {
                {
                    roleVoice = "storyVoice_10014_8",
                    role = 10014
                }
            }
        },
        -- 更何况，这些布料甚少的衣物，着实有些……
        {
            role = 10014,
            say = "story_101401_012"
        },
        -- 展现自身之美是很正常的事
        -- 修行就是要迎难而上啊！
        {
            menu = {
                {
                    jump = "Story_014",
                    text = "story_101401_013_A"
                },
                {
                    jump = "Story_014",
                    text = "story_101401_013_B"
                },
            }
        },
    },
    Story_014 = {
        -- ！
        {
            role = 10014,
            say = "story_101401_014",
            commends = {
                {
                    action = "shake",
                    role = 10014,
                    count = 10,
                    time = 0.3
                }
            }
        },
        -- 是的……没错……
        {
            role = 10014,
            say = "story_101401_015",
            commends = {
                {
                    roleVoice = "storyVoice_10014_13",
                    role = 10014
                }
            }
        },
        -- 这是修行，队长说得对。
        {
            role = 10014,
            say = "story_101401_016"
        },
        -- 就像修习剑术那样，愈是困难愈要迎难而上！
        {
            role = 10014,
            say = "story_101401_017"
        },
        -- 展示我为剑道而塑的身躯，此乃骄傲，不该有所犹豫！
        {
            role = 10014,
            say = "story_101401_018",
            commends = {
                {
                    roleVoice = "storyVoice_10014_14",
                    role = 10014
                }
            }
        },
        -- 你能振作
        -- 就太好了！
        {
            menu = {
                {
                    jump = "Story_020",
                    text = "story_101401_019_A"
                },
                {
                    jump = "Story_020",
                    text = "story_101401_019_B"
                },
            }
        },
    },
    Story_020 = {
        -- 谢谢你，队长！
        {
            role = 10014,
            say = "story_101401_020",
            commends = {
                {
                    roleVoice = "storyVoice_10014_12",
                    role = 10014
                }
            }
        },
        -- 虽然依旧有些羞耻，但是待会能麻烦你帮我看看衣服搭配吗？
        {
            role = 10014,
            say = "story_101401_021"
        },
        -- 还有，衣服背后的系带也拜托了！
        {
            role = 10014,
            say = "story_101401_022"
        },
        -- 没问题！
        -- 包在我身上
        {
            menu = {
                {
                    jump = "Story_024",
                    text = "story_101401_023_A"
                },
                {
                    jump = "Story_024",
                    text = "story_101401_023_B"
                },
            }
        },
    },
    Story_024 = {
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
                    time = 1
                },
                {
                    delay = 1.5
                },
            }
        },
    },
}
