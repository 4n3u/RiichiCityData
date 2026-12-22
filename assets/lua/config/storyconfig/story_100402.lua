return {
    title = "role_story_title_2",
    desc = "story_100402_desc",
    chapter_id = "100402",
    lock = "starlink_story_unlock_2",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- '九鬼莲心'
        [10004] = {
            role_id = 10004,
            name = "role_name_10004",
            sex = 1,
            scale = {x = 1.15,y = 1.15},
            offset = {x = -110, y = -55}
        },
        [1000401] = {
            role_id = 10004,
            name = "role_name_10004",
            sex = 1,
            scale = {x = 1.5,y = 1.5},
            offset = {x = -140, y = -180}
        }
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
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        -- 多方询问后，终于在公园里找到了行迹诡异的九鬼莲心。
        {
            role = 0,
            say = "story_100402_001",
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
                    fadeIn = 0.5,
                    role = 10004,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 队长……嗝~嘿嘿，我可是研发成功了哦……
        {
            role = 10004,
            say = "story_100402_002"
        },
        -- 嗯嗯，大脑慢下来……嗝~我慢下来了！！……应该？
        {
            role = 10004,
            say = "story_100402_003"
        },
        -- 队长……你怎么不说话啊？嗝~嗯？你今天抱起来怎么这么硬？
        {
            role = 10004,
            say = "story_100402_004"
        },
        -- ……
        -- ………………
        {
            menu = {
                {
                    jump = "Story_006",
                    text = "story_100402_005_A"
                },
                {
                    jump = "Story_006",
                    text = "story_100402_005_B"
                },
            }
        },
    },
    Story_006 = {
        -- 虽然莲心一副好像在对我说话的样子……
        {
            role = 0,
            say = "story_100402_006"
        },
        -- 但毫无疑问，她怀里的那个巨大的公园装饰用DoraDora雕塑绝不可能是我……
        {
            role = 0,
            say = "story_100402_007"
        },
        -- 莲心？
        -- 你清醒一下……
        {
            menu = {
                {
                    jump = "Story_009",
                    text = "story_100402_008_A"
                },
                {
                    jump = "Story_009",
                    text = "story_100402_008_B"
                },
            }
        },
    },
    Story_009 = {
        -- 嗯嗯？啊咧？
        {
            role = 10004,
            say = "story_100402_009"
        },
        -- ……
        {
            role = 10004,
            say = "story_100402_010",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            commends = {
                {
                    move = "center_down",
                    time = 0.3,
                    role = 10004,
                },
                {
                    fadeOut = 0.3,
                    role = 10004
                },
                {
                    delay = 0.3,
                },
                {
                    fadeIn = 0.3,
                    role = 1000401,
                    fadePos = "center_down"
                },
                {
                    move = "center",
                    time = 0.3,
                    role = 1000401,
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 队长！！
        {
            role = 1000401,
            say = "story_100402_011"
        },
        -- （突然之间被扑倒了！！）
        -- （还在身上扭来扭去！！！）
        {
            menu = {
                {
                    jump = "Story_013",
                    text = "story_100402_012_A"
                },
                {
                    jump = "Story_013",
                    text = "story_100402_012_B"
                },
            }
        },
    },
    Story_013 = {
        {
            commends = {
                {
                    filter = "bg_black",
                    color = {0,0,0,1},
                    time = 1,
                    layer = "forward"
                },
                {
                    delay = 1
                },
                {
                    fadeOut = 0,
                    role = 1000401,
                },
                {
                    fadeIn = 0,
                    role=  10004,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                },
                {
                    filter = "",
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 一阵兵荒马乱后，疑似头脑不清醒的九鬼莲心终于恢复了正常。
        {
            role = 0,
            say = "story_100402_013"
        },
        -- 呀，帮大忙了队长！
        {
            role = 10004,
            say = "story_100402_014"
        },
        -- 本来还要持续很久呢，结果队长一来就清醒啦，真是不可思议！！
        {
            role = 10004,
            say = "story_100402_015"
        },
        -- 所以
        -- 到底怎么回事？
        {
            menu = {
                {
                    jump = "Story_017",
                    text = "story_100402_016_A"
                },
                {
                    jump = "Story_017",
                    text = "story_100402_016_B"
                },
            }
        },
    },
    Story_017 = {
        -- 是因为新药啦！
        {
            role = 10004,
            say = "story_100402_017"
        },
        -- 明明上次那只兔子已经被治愈了，似乎没问题了的样子。
        {
            role = 10004,
            say = "story_100402_018"
        },
        -- 但是，该说是顽疾，还是人和兔的差距呢……
        {
            role = 10004,
            say = "story_100402_019"
        },
        -- 同样的试剂给我自己注入后，居然产生了类似醉酒的成分呢！
        {
            role = 10004,
            say = "story_100402_020"
        },
        -- 好像看到了好多队长围着我转的样子！呀，还以为到了天国……
        {
            role = 10004,
            say = "story_100402_021"
        },
        -- 结果那种虚幻的次品还是比不过真正的队长啦，一看见队长就清醒过来了。
        {
            role = 10004,
            say = "story_100402_022"
        },
        -- 听上去好危险的样子……
        -- 下次还是正规核验过再试药吧
        {
            menu = {
                {
                    jump = "Story_024",
                    text = "story_100402_023_A"
                },
                {
                    jump = "Story_024",
                    text = "story_100402_023_B"
                },
            }
        },
    },
    Story_024 = {
        -- 放心啦队长！
        {
            role = 10004,
            say = "story_100402_024"
        },
        -- 经过这次的失败，我似乎更有思路了……嗯嗯，不会再让自己那么危险了。
        {
            role = 10004,
            say = "story_100402_025"
        },
        -- 下次一定会成功的！
        {
            role = 10004,
            say = "story_100402_026"
        },
        -- 但愿如此……
        {
            menu = {
                {
                    jump = "Story_028",
                    text = "story_100402_027_A"
                },
            }
        },
    },
    Story_028 = {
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
