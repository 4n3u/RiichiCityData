return {
    title = "role_story_title_1",
    desc = "story_102101_desc",
    chapter_id = "102101",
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
        -- '小仓奏'
        [10021] = {
            role_id = 10021,
            name = "role_name_10021",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -100, y = -55}
        },
        -- '旁白'
        [0] = {
            role_id = 0,
            sex = 2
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
                    scene = "bg_cafe",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
                {
                    bgm = "bgm_daily",
                    time = 2.0,
                    gradully = true,
                    autoPlay = true
                },
                {
                    delay = 2
                }
            }
        },
        -- 一小时后，按照与小仓奏的约定，来到了商店街街角的咖啡厅。
        {
            role = 0,
            say = "story_102101_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        -- 好厉害……
        -- 人还真是多啊
        {
            menu = {
                {
                    jump = "Story_003",
                    text = "story_102101_002_A"
                },
                {
                    jump = "Story_003",
                    text = "story_102101_002_B"
                },
            }
        },
    },
    Story_003 = {
        -- 喂……喂……
        {
            role = 10021,
            say = "story_102101_003",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    roleVoce = "storyVoice_10021_46",
                    role = 10021
                }
            }
        },
        -- ？
        {
            menu = {
                {
                    jump = "Story_005",
                    text = "story_102101_004"
                },
            }
        },
    },
    Story_005 = {
        -- 你在看哪里啊，这边这边。
        {
            role = 10021,
            say = "story_102101_005",
            commends = {
                {
                    roleVoice = "storyVoice_10021_79",
                    role = 10021
                }
            }
        },
        {
            commends = {
                {
                    role = 10021,
                    fadeIn = 1,
                    fadePos = "center"

                },
                {
                    role = 10021,
                    state = "KAIXIN"
                },
                {
                    delay = 1.5
                },
            }
        },
        -- 既然那么怕引起骚动……
        -- 为什么不戴墨镜和口罩呢？
        {
            menu = {
                {
                    jump = "Story_007",
                    text = "story_102101_006_A"
                },
                {
                    jump = "Story_007",
                    text = "story_102101_006_B"
                },
            }
        },
    },
    Story_007 = {
        -- 那种鬼鬼祟祟的装扮太不时尚啦，一点都不适合我。
        {
            role = 10021,
            say = "story_102101_007",
            sayRoleName = "role_name_10021",
            state = "SHENGQI"
        },
        -- 放心吧队长，人家会小心不被发现的。
        {
            role = 10021,
            say = "story_102101_008",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10021_11",
                    role = 10021
                }
            }
        },
        -- 比起那个，快看，我刚才在等你的时候，已经点好蛋糕啦~
        {
            role = 10021,
            say = "story_102101_009",
            state = "KAIXIN",
            commends = {
                {
                    roleVoice = "storyVoice_10021_35",
                    role = 10021
                }
            }
        },
        -- 这份是队长的发字牌，点评上说是加了开心果糖浆的口味，希望队长会喜欢。
        {
            role = 10021,
            say = "story_102101_010",
            state = "normal"
        },
        -- 然后，这份是我的……
        {
            role = 10021,
            say = "story_102101_011",
            commends = {
                {
                    roleVoice = "storyVoice_10021_66",
                    role = 10021
                }
            }
        },
        -- 一索？
        -- 因为颜色最多吗……
        {
            menu = {
                {
                    jump = "Story_013",
                    text = "story_102101_012_A"
                },
                {
                    jump = "Story_013",
                    text = "story_102101_012_B"
                },
            }
        },
    },
    Story_013 = {
        -- 答对啦！队长很懂我嘛！
        {
            role = 10021,
            say = "story_102101_013",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10021_5",
                    role = 10021
                }
            }
        },
        -- 要说单个麻将牌里最色彩缤纷的，果然是一索的小鸟啦~
        {
            role = 10021,
            say = "story_102101_014"
        },
        -- 不过，话是这么说，其实人家最开始是想点豪华主题系列的“大三元”的……
        {
            role = 10021,
            say = "story_102101_015",
            state = "normal",
            commends = {
                {
                    roleVoice = "storyVoice_10021_72",
                    role = 10021
                }
            }
        },
        -- 但是果然，一口气摄入那么多的糖分还是不行吧。
        {
            role = 10021,
            say = "story_102101_016",
            state = "WUNAI",
            commends = {
                {
                    roleVoice = "storyVoice_10021_45",
                    role = 10021
                }
            }
        },
        -- 之后有机会再尝试吧
        -- 身体健康要紧
        {
            menu = {
                {
                    jump = "Story_018",
                    text = "story_102101_017_A"
                },
                {
                    jump = "Story_018",
                    text = "story_102101_017_B"
                },
            }
        },
    },
    Story_018 = {
        -- 你说得对。
        {
            role = 10021,
            say = "story_102101_018",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10021_69",
                    role = 10021
                }
            }
        },
        -- 而且一索也很美味呢，貌似是混合了树莓酱和巧克力酱的味道。
        {
            role = 10021,
            say = "story_102101_019",
            state = "KAIXIN"
        },
        -- 啊，对了对了，队长来帮我和蛋糕拍张合照啦~
        {
            role = 10021,
            say = "story_102101_020",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10021_46",
                    role = 10021
                }
            }
        },
        -- 之后上传SNS，标题我都想好啦，“尝试了新款麻雀小蛋糕~希望麻雀技术和小蛋糕一样甜~”
        {
            role = 10021,
            say = "story_102101_021",
            state = "normal"
        },
        -- 不愧是你
        -- 应该会收获不少点击量吧
        {
            menu = {
                {
                    jump = "Story_023",
                    text = "story_102101_022_A"
                },
                {
                    jump = "Story_023",
                    text = "story_102101_022_B"
                },
            }
        },
    },
    Story_023 = {
        -- 那当然~
        {
            role = 10021,
            say = "story_102101_023",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10021_48",
                    role = 10021
                }
            }
        },
        -- 待会上传后，队长也帮我点个赞吧~
        {
            role = 10021,
            say = "story_102101_024",
            state = "KAIXIN"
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
