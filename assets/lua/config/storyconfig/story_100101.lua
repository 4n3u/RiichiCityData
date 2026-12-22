return {
    title = "role_story_title_1",
    desc = "story_100101_desc",
    chapter_id = "100101",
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
        -- '一色清美（贴脸）'
        [1000101] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 1.5, y = 1.5},
            offset = {x = -110, y = -250}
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
                    scene = "bg_ktv",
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
            say = "story_100101_001",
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
                    state = "smile"
                },
                {
                    bgm = "bgm_music_room",
                    time = 2.0,
                    gradully = true,
                    autoPlay = true
                },
                {
                    delay = 1.5
                },
            }
        },
        -- ……黎明见证这讴歌诗篇，因爱不绝♪
        -- 爱将你我相连♪
        {
            role = 10001,
            say = "story_100101_002"
        },
        -- 呼……
        {
            role = 10001,
            say = "story_100101_003",
            state = "angry"
        },
        -- 队长，唱……唱得怎样？
        {
            role = 10001,
            say = "story_100101_004",
            state = "YANSU"
        },
        -- 很棒哦
        -- 呃……
        {
            menu = {
                {
                    jump = "Story_006",
                    text = "story_100101_005_A"
                },
                {
                    jump = "Story_006",
                    text = "story_100101_005_B"
                },
            }
        },
    },
    Story_006 = {
        -- 就算说实话也没关系啦。
        {
            role = 10001,
            say = "story_100101_006",
            state = "angry"
        },
        -- 不过没关系，今天来到这里的目的，就是为了提升自己的唱功！
        {
            role = 10001,
            say = "story_100101_007",
            state = "YANSU"
        },
        -- 好，再来一遍！
        {
            role = 10001,
            say = "story_100101_008"
        },
        -- 音乐重新开始，少女面色坚定地握紧话筒，犹如一名即将走向战场的士兵。
        {
            role = 0,
            say = "story_100101_009"
        },
        -- 你可曾听见，微弱的呼喊♪
        -- 铅云后传来，未能回应便消散♪……
        {
            role = 10001,
            say = "story_100101_010"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    -- color = {0,0,0,1},
                    layer = "forward",
                    time = 1,
                },
                {
                    delay = 1.5
                }
            }
        },
        -- 几分钟过去……
        {
            role = 0,
            say = "story_100101_011"
        },
        {
            commends = {
                {
                    role = 10001,
                    state = "smile"
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        -- ……爱将你我相连♪
        {
            role = 10001,
            say = "story_100101_012",
            state = "smile"
        },
        -- 队长，这次怎样？有没有比刚才稍微好一些了？
        {
            role = 10001,
            say = "story_100101_013",
            state = "YANSU",
            commends = {
                {
                    roleVoice = "6009",
                    role = 10001
                }
            }
        },
        -- 进步超大！
        -- 比刚才好些了
        {
            menu = {
                {
                    jump = "Story_015",
                    text = "story_100101_014_A"
                },
                {
                    jump = "Story_015",
                    text = "story_100101_014_B"
                },
            }
        },
    },
    Story_015 = {
        -- 好耶！果然练习是有效果的！接下来……
        {
            role = 10001,
            say = "story_100101_015",
            state = "happy",
            commends = {
                {
                    roleVoice = "storyVoice_10001_16",
                    role = 10001
                }
            }
        },
        -- 啊！糟糕，怎么光顾着自己唱了……
        {
            role = 10001,
            say = "story_100101_016",
            state = "angry",
            commends = {
                {
                    roleVoice = "storyVoice_10001_14",
                    role = 10001
                }
            }
        },
        {
            commends = {
                {
                    role = 10001,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 1000101,
                    fadeIn = 0.3,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                },
            }
        },
        -- 喏——队长！
        {
            role = 1000101,
            say = "story_100101_017",
            state = "smile",
            commends = {
                {
                    roleVoice = "6009",
                    role = 10001
                }
            }
        },
        -- 少女将话筒递到了我手中。
        {
            role = 0,
            say = "story_100101_018"
        },
        -- 一起唱吧！
        {
            role = 1000101,
            say = "story_100101_019"
        },
        -- 终于发现我这个歌神了吗？
        -- 我不太擅长唱歌啊……
        {
            menu = {
                {
                    jump = "Story_020_A",
                    text = "story_100101_020_A"
                },
                {
                    jump = "Story_020_B",
                    text = "story_100101_020_B"
                },
            }
        },
    },
    Story_020_A = {
        -- 哎？竟然自称歌神？！既然这样……
        {
            role = 1000101,
            say = "story_100101_020_A_001",
            commends = {
                {
                    roleVoice = "storyVoice_10001_18",
                    role = 10001
                }
            }
        },
        {
            jump = "Story_021"
        },
    },
    Story_020_B = {
        -- 没关系啦，这里只有我们两个人哦！
        {
            role = 1000101,
            say = "story_100101_020_B_001",
            commends = {
                {
                    roleVoice = "storyVoice_10001_3",
                    role = 10001
                }
            }
        },
        {
            jump = "Story_021"
        },
    },
    Story_021 = {
        -- 就让我听听吧，队长的歌声！
        {
            role = 1000101,
            say = "story_100101_021",
            state = "happy"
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
