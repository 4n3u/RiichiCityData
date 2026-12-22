return {
    title = "story_105800_title",
    desc = "story_105800_desc",
    chapter_id = "105800",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        -- 10058
        -- '旁白'
        -- '空海'
        [10058] = {
            role_id = 10058,
            -- name = "story_role_name_801602",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -100, y = -60 }
        },
        [0] = {
            role_id = 0,
            sex = 2
        },
    },
    StoryStart = {
        {
            commends = {
                -- 此场景需要模糊一下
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
                    scene = "bg_riichicity_sunny",
                    transition = "blur",
                    time = 2,
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        -- 作为世界麻雀中心，天和市从来不缺怀揣着梦想的雀士，或是对麻雀感兴趣的人。
        {
            role = 0,
            say = "story_105800_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        -- 当然，作为多元化都市，并非所有人来到天和市的目的都是如此。
        {
            role = 0,
            say = "story_105800_001_b",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        -- 偶尔……也有例外。
        {
            role = 0,
            say = "story_105800_002"
        },
        {
            commends = {
                {
                    role = 10058,
                    fadeIn = 0.5,
                    fadePos = "center",
                    state = "WEIXIAO"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 你好。
        {
            role = 10058,
            say = "story_105800_003",
            sayRoleName = "story_role_name_0",
            bubble = "say",
            commends = {
                {
                    soundEffect = "se_bubble_say"
                }
            }
        },
        -- 呃……你好？
        -- 需要什么帮助吗？
        {
            menu = {
                {
                    jump = "story_001",
                    text = "story_105800_004"
                },
                {
                    jump = "story_001",
                    text = "story_105800_005"
                },
            }
        },
    },
    story_001 = {
        -- 请问能否占用你一些时间？我想为你讲解宇宙能量与自身的关系。
        {
            role = 10058,
            say = "story_105800_006",
            state = "KAIXIN"
        },
        -- 什么……和什么？
        {
            menu = {
                {
                    jump = "story_002",
                    text = "story_105800_007"
                },
            }
        },
    },
    story_002 = {
        -- 宇宙能量，或者说能量场域。
        {
            role = 10058,
            say = "story_105800_008",
        },
        -- 或许你不知道，就在此时时刻，我们的身边就有无处不在的能量包围着我们。
        {
            role = 10058,
            say = "story_105800_009"
        },
        -- 它们来自宇宙，也来自我们自身。它们不可见、不可知，却又维持着宇宙的平衡……
        {
            role = 10058,
            say = "story_105800_010"
        },
        -- 能量场域与我们每个人息息相关，健康，心情，运势，因此，我们需要学会如何与场域沟通……
        {
            role = 10058,
            say = "story_105800_011"
        },
        -- 听不懂……
        -- 听上去有些可疑……
        {
            menu = {
                {
                    jump = "story_003",
                    text = "story_105800_012_001"
                },
                {
                    jump = "story_004",
                    text = "story_105800_013_001"
                },
            }
        },
    },
    story_003 = {
        -- 理、理解不能吗？
        {
            role = 10058,
            say = "story_105800_012_002",
            state = "JINGYA",
            roleVoice = "7008"
        },
        {
            jump = "story_005"
        },
    },
    story_004 = {
        -- 可、可疑……
        {
            role = 10058,
            say = "story_105800_013_002",
            state = "WUNAI",
            roleVoice = "7007",
        },
        {
            jump = "story_005"
        },
    },
    story_005 = {
        -- 况且说到底……
        -- 你是哪位？
        {
            menu = {
                {
                    jump = "story_006",
                    text = "story_105800_014"
                },
                {
                    jump = "story_006",
                    text = "story_105800_015"
                },
            }
        },
    },
    story_006 = {
        {
            commends = {
                {
                    role = 10058,
                    action = "shake",
                    time = 0.3,
                    count = 1
                },
                {
                    role = 10058,
                    bubble = "however"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 咦？我没有自我介绍吗……？
        {
            role = 10058,
            say = "story_105800_016",
            state = "HAIXIU"
        },
        -- 那个，我是空蝉……空蝉月海。是“能量场域”理论的信奉者……
        {
            role = 10058,
            say = "story_105800_017",
            sayRoleName = "role_name_10058",
            state = "normal"
        },
        {
            commends = {
                {
                    role = 10058,
                    action = "shake",
                    time = 0.3,
                    count = 1
                },
                {
                    role = 10058,
                    bubble = "say"
                },
            }
        },
        -- 咕噜噜——
        {
            role = 0,
            say = "story_105800_018"
        },
        -- 到天和市来，是为了传播理论，寻找同行者……
        {
            role = 10058,
            say = "story_105800_019",
            state = "QIDAI"
        },
        -- 咕噜噜噜——
        {
            role = 0,
            say = "story_105800_020",
        },
        -- 所以，如果你能抽出几分钟来听我讲述，或者进行能量的共鸣，我将……
        {
            role = 10058,
            say = "story_105800_021",
            state = "WEIXIAO"
        },
        -- 咕噜噜噜噜噜——
        {
            role = 0,
            say = "story_105800_022"
        },
        -- 比起哪个……
        -- 先吃饭是不是比较好？
        {
            menu = {
                {
                    jump = "story_007",
                    text = "story_105800_023"
                },
                {
                    jump = "story_007",
                    text = "story_105800_024"
                },
            }
        },
    },
    story_007 = {
        -- 咦……欸？吃饭？
        {
            role = 10058,
            say = "story_105800_025",
            state = "JINGYA",
            roleVoice = "7006"
        },
        -- 可、可是，我还要进行能量场域的传播……好不容易拉到一个愿意听我讲话的人……
        {
            role = 10058,
            say = "story_105800_026",
            state = "HAIXIU"
        },
        -- 不吃饭的话
        -- 能量会枯竭的
        {
            menu = {
                {
                    jump = "story_008",
                    text = "story_105800_027"
                },
                {
                    jump = "story_008",
                    text = "story_105800_028"
                },
            }
        },
    },
    story_008 = {
        -- 唔！
        -- 没、没法反驳……
        {
            role = 10058,
            say = "story_105800_029",
            state = "WUNAI"
        },
        -- 能量什么的暂且放一边
        -- 先在天和市生存下去吧
        {
            menu = {
                {
                    jump = "story_009",
                    text = "story_105800_030"
                },
                {
                    jump = "story_009",
                    text = "story_105800_031"
                },
            }
        },
    },
    story_009 = {
        -- 可……可是该怎么做呢？这里的人们似乎都重视一种叫麻雀的东西，我完全不懂……
        {
            role = 10058,
            say = "story_105800_032",
            state = "WUNAI",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        -- 麻雀的话
        -- 我倒是可以教你
        {
            menu = {
                {
                    jump = "story_010",
                    text = "story_105800_033"
                },
                {
                    jump = "story_010",
                    text = "story_105800_034"
                },
            }
        },
    },
    story_010 = {
        -- 哎？真……真的可以吗？
        {
            role = 10058,
            say = "story_105800_035",
            state = "JINGYA"
        },
        -- 但是，我没钱交学费……
        {
            role = 10058,
            say = "story_105800_036",
            state = "WUNAI"
        },
        -- 就用那个什么
        -- 能量共鸣来抵好了
        {
            menu = {
                {
                    jump = "story_011",
                    text = "story_105800_037"
                },
                {
                    jump = "story_011",
                    text = "story_105800_038"
                },
            }
        },
    },
    story_011 = {
        -- ！！！
        {
            role = 10058,
            say = "story_105800_039",
            state = "KAIXIN"
        },
        -- 太好了！我们这就开始吧！
        {
            role = 10058,
            say = "story_105800_040",
            roleVoice = "7002"
        },
        -- 我是说：吃饭，麻将教学，还有——
        {
            role = 10058,
            say = "story_105800_041",
            state = "Normal"
        },
        -- 能量共鸣！
        {
            role = 10058,
            say = "story_105800_042"
        },
        {
            commends = {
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
