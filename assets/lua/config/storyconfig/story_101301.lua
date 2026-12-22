return {
    title = "role_story_title_1",
    desc = "story_101301_desc",
    chapter_id = "101301",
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
        -- '白羽飞鸟'
        [10013] = {
            role_id = 10013,
            name = "role_name_10013",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -125, y = -90}
        },
        -- '白羽飞鸟'
        [1001301] = {
            role_id = 10013,
            name = "role_name_10013",
            sex = 1,
            scale = {x = 1.8,y = 1.8},
            offset = {x = -125, y = -150}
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
                    scene = "bg_park",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        -- 清晨的公园，只有零星的人在散步，四周除了鸟鸣声一片寂静。
        {
            role = 0,
            say = "story_101301_001",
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
                    delay = 1.5
                },
            }
        },
        -- 呼……呼……
        {
            role = 10013,
            say = "story_101301_002"
        },
        -- 呼姆……唔唔……
        {
            role = 10013,
            say = "story_101301_003"
        },
        -- ……小飞鸟？
        -- 魔女大人！恶龙攻破境界的防线啦！
        {
            menu = {
                {
                    jump = "Story_004_A",
                    text = "story_101301_004_A"
                },
                {
                    jump = "Story_004_B",
                    text = "story_101301_004_B"
                },
            }
        },
    },
    Story_004_A = {
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10013,
                    fadePos = "center_down"
                },
                {
                    move = "center",
                    role = 10013,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 唔……？
        {
            role = 10013,
            say = "story_101301_004_A_001",
            commends = {
                {
                    action = "shake",
                    role = 10013,
                    time = 0.3,
                    count = 10
                },
                {
                    roleVoice = "7006",
                    role = 10013
                }
            }
        },
        {
            jump = "Story_005"
        },
    },
    Story_004_B = {
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10013,
                    fadePos = "center_down"
                },
                {
                    move = "center",
                    role = 10013,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 恶龙！吾不准许——
        {
            role = 10013,
            say = "story_101301_004_B_001",
            commends = {
                {
                    action = "shake",
                    role = 10013,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            jump = "Story_005"
        },
    },
    Story_005 = {
        -- 哈啊~是队长呀……
        {
            role = 10013,
            say = "story_101301_005",
            commends = {
                {
                    roleVoice = "storyVoice_10013_1",
                    role = 10013
                }
            }
        },
        -- 灵魂深处的渴求在召唤，等待队长的时候不知不觉就睡着了……
        {
            role = 10013,
            say = "story_101301_006"
        },
        -- 眠梦之兽，真是魔女的大敌呢。
        {
            role = 10013,
            say = "story_101301_007"
        },
        -- 所以到底是……
        -- 出了什么问题？
        {
            menu = {
                {
                    jump = "Story_009",
                    text = "story_101301_008_A"
                },
                {
                    jump = "Story_009",
                    text = "story_101301_008_B"
                },
            }
        },
    },
    Story_009 = {
        -- 队长，命运的齿轮已经刻不容缓了。
        {
            role = 10013,
            say = "story_101301_009",
            commends = {
                {
                    roleVoice = "6009",
                    role = 10013
                }
            }
        },
        -- 前些日子，我与史诗中的其他人一起演练。
        {
            role = 10013,
            say = "story_101301_010"
        },
        -- 魔女永恒的记忆令我清晰记得每一处细节，我确信自己没有遗漏任何设定。
        {
            role = 10013,
            say = "story_101301_011"
        },
        -- 但表现出来后，却总是冗余又拖沓……卡丝缇娜可并非是这样的人设呀。
        {
            role = 10013,
            say = "story_101301_012"
        },
        -- 虽然就这样演下去也没有关系，但我是完美的魔女，我的书写不允许出现如此重大的错误。
        {
            role = 10013,
            say = "story_101301_013"
        },
        -- 所以，我想在排演之余，请队长助我一臂之力，抓住那命定的旋律！
        {
            role = 10013,
            say = "story_101301_014",
            commends = {
                {
                    roleVoice = "storyVoice_10013_14",
                    role = 10013
                }
            }
        },
        -- 没问题哦
        -- 那现在就开始？
        {
            menu = {
                {
                    jump = "Story_016",
                    text = "story_101301_015_A"
                },
                {
                    jump = "Story_016",
                    text = "story_101301_015_B"
                },
            }
        },
    },
    Story_016 = {
        -- 嗯，开始吧。我会为队长演出其中的一段。
        {
            role = 10013,
            say = "story_101301_016",
            commends = {
                {
                    roleVoice = "storyVoice_10013_10",
                    role = 10013
                }
            }
        },
        -- ……
        {
            role = 10013,
            say = "story_101301_017"
        },
        {
            commends = {
                {
                    move = "center_down",
                    role = 10013,
                    time = 0.5
                },
                {
                    fadeOut = 0.5,
                    role = 10013
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 1001301,
                    fadePos = "center_down"
                },
                {
                    move = "center",
                    role = 1001301,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        -- “你的魔力……很特别呢。”
        {
            role = 1001301,
            say = "story_101301_018"
        },
        -- “千年间，我见过太多所谓的勇者，还是第一次见你这样庞大的无属性魔力。”
        {
            role = 1001301,
            say = "story_101301_019"
        },
        -- “世界正在迈向寂灭，预言中的黑狼救主……会是你吗？”
        {
            role = 1001301,
            say = "story_101301_020"
        },
        -- “嗯，先不管这个，事已至此，要来点曲奇吗？”
        {
            role = 1001301,
            say = "story_101301_021"
        },
        -- 等会？
        -- ……这会不会太突兀了
        {
            menu = {
                {
                    jump = "Story_023",
                    text = "story_101301_022_A"
                },
                {
                    jump = "Story_023",
                    text = "story_101301_022_B"
                },
            }
        },
    },
    Story_023 = {
        {
            commends = {
                {
                    move = "center_down",
                    role = 1001301,
                    time = 0.5
                },
                {
                    fadeOut = 0.5,
                    role = 1001301
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10013,
                    fadePos = "center_down"
                },
                {
                    move = "center",
                    role = 10013,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 队长也这么觉得吗？
        {
            role = 10013,
            say = "story_101301_023",
            commends = {
                {
                    roleVoice = "7007",
                    role = 10013
                }
            }
        },
        -- 可原著中的魔女的确真爱曲奇，我记得她每次招待宾客，或者下午茶时，都会摆上曲奇茶点。
        {
            role = 10013,
            say = "story_101301_024",
            commends = {
                {
                    roleVoice = "storyVoice_10013_11",
                    role = 10013
                }
            }
        },
        -- 形象的绘卷应由细节书写，我一直这么觉得，所以变幻形象也会尽量还原场景。
        {
            role = 10013,
            say = "story_101301_025"
        },
        -- ……难道不是吗？
        {
            role = 10013,
            say = "story_101301_026"
        },
        -- cos和舞台剧的演绎还是不太一样的
        -- 试着减少详细的记忆印象吧
        {
            menu = {
                {
                    jump = "Story_028",
                    text = "story_101301_027_A"
                },
                {
                    jump = "Story_028",
                    text = "story_101301_027_B"
                },
            }
        },
    },
    Story_028 = {
        -- 原来如此……永恒的记忆并非总是甘美，亦是永眠魔女原罪的象征……
        {
            role = 10013,
            say = "story_101301_028"
        },
        -- 我明白了，队长。谢谢你的指点！
        {
            role = 10013,
            say = "story_101301_029",
            commends = {
                {
                    roleVoice = "storyVoice_10013_2",
                    role = 10013
                }
            }
        },
        -- 吾之前路迷雾已散，光辉之道正在脚下！
        {
            role = 10013,
            say = "story_101301_030"
        },
        -- 我会用队长的方法再去演绎试试的！
        {
            role = 10013,
            say = "story_101301_031"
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
