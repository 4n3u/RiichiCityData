return {
    title = "role_story_title_2",
    desc = "story_100102_desc",
    chapter_id = "100102",
    lock = "starlink_story_unlock_2",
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
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- '一色清美'
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 0.85, y = 0.85},
            offset = {x = -110, y = -50}
        },
        -- '旁白'
    },
    StoryStart = {
        {
            commends = {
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
                    pauseBgm = true,
                    time = 0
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
        -- 周末，按照约定，和清美来到了西风街的一家卡拉OK。
        {
            role = 0,
            say = "story_100102_001",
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
                    role = 10001,
                    fadeIn = 1,
                    fadePos = "center"

                },
                {
                    role = 10001,
                    state = "however"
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
        -- 队……队长，真……真……真的要这……这么做吗？
        {
            role = 10001,
            say = "story_100102_002"
        },
        -- 你问我
        -- 我问谁
        {
            menu = {
                {
                    jump = "Story_004",
                    text = "story_100102_003_A"
                },
                {
                    jump = "Story_004",
                    text = "story_100102_003_B"
                },
            }
        },
    },
    Story_004 = {
        -- 哎？对……对哦，是我要来的。
        {
            role = 10001,
            say = "story_100102_004",
            commends = {
                {
                    roleVoice = "storyVoice_10001_19",
                    role = 10001
                }
            }
        },
        -- （深呼吸）
        {
            role = 10001,
            say = "story_100102_005"
        },
        -- 好的，没问题，一定可以！
        {
            role = 10001,
            say = "story_100102_006",
            state = "YANSU",
            commends = {
                {
                    roleVoice = "storyVoice_10001_3",
                    role = 10001
                }
            }
        },
        -- 咳咳……
        {
            role = 10001,
            say = "story_100102_007",
            state = "angry"
        },
        -- …………
        -- …………
        {
            role = 10001,
            say = "story_100102_008",
            state = "YANSU"
        },
        -- 要不还是算了吧！
        {
            role = 10001,
            say = "story_100102_009",
            state = "however",
            commends = {
                {
                    roleVoice = "storyVoice_10001_5",
                    role = 10001
                }
            }
        },
        -- 我都不知道
        -- 你到底想做什么
        {
            menu = {
                {
                    jump = "Story_011",
                    text = "story_100102_010_A"
                },
                {
                    jump = "Story_011",
                    text = "story_100102_010_B"
                },
            }
        },
    },
    Story_011 = {
        -- 哎？
        {
            role = 10001,
            say = "story_100102_011",
            state = "angry",
            commends = {
                {
                    roleVoice = "storyVoice_10001_19",
                    role = 10001
                }
            }
        },
        -- 对哦，忘记跟队长说了！
        {
            role = 10001,
            say = "story_100102_012",
            commends = {
                {
                    roleVoice = "storyVoice_10001_14",
                    role = 10001
                }
            }
        },
        -- 我之前不是在商场里参加麻雀挑战赛，赢了一个高级麦克风吗？
        {
            role = 10001,
            say = "story_100102_013"
        },
        -- 就突然想到了一个可以提升信念感的方法，那就是——
        {
            role = 10001,
            say = "story_100102_014",
            state = "YANSU"
        },
        -- 在雀丘中学的学园祭上，报名唱歌！
        {
            role = 10001,
            say = "story_100102_015"
        },
        -- 从此成为偶像！
        -- 转行当歌手？
        {
            menu = {
                {
                    jump = "Story_017",
                    text = "story_100102_016_A"
                },
                {
                    jump = "Story_017",
                    text = "story_100102_016_B"
                },
            }
        },
    },
    Story_017 = {
        -- 不是啦……
        {
            role = 10001,
            say = "story_100102_017",
            state = "angry",
            commends = {
                {
                    roleVoice = "storyVoice_10001_1",
                    role = 10001
                }
            }
        },
        -- 我是想，如果我能克服困难，做一件以前不会做的事，哪怕是丢脸……
        {
            role = 10001,
            say = "story_100102_018"
        },
        -- 或许，我就能获得迈出一小步的勇气，学习怎样坚定自己的信念，去达到想要的目标。
        {
            role = 10001,
            say = "story_100102_019"
        },
        -- …………
        {
            role = 10001,
            say = "story_100102_020"
        },
        -- 啊，不行不行！不能就这么退缩，差一点又想放弃了！
        {
            role = 10001,
            say = "story_100102_021",
            state = "YANSU",
            commends = {
                {
                    roleVoice = "storyVoice_10001_13",
                    role = 10001
                }
            }
        },
        -- 如果连在路人面前开口唱歌都做不到，又怎么能提升自己对麻雀的信念感呢？
        {
            role = 10001,
            say = "story_100102_022"
        },
        -- 说得没错！
        -- 对……对吗？
        {
            menu = {
                {
                    jump = "Story_024",
                    text = "story_100102_023_A"
                },
                {
                    jump = "Story_024",
                    text = "story_100102_023_B"
                },
            }
        },
    },
    Story_024 = {
        -- 这次队长在我身边，所以我一定要坚持下去！
        {
            role = 10001,
            say = "story_100102_024"
        },
        -- 大家，请聆听我的歌声吧！
        {
            role = 10001,
            say = "story_100102_025",
            state = "smile",
            commends = {
                {
                    roleVoice = "storyVoice_10001_7",
                    role = 10001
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
                    time = 1
                },
                {
                    delay = 1.5
                },
            }
        },
    },
}
