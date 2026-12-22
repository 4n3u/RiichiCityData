return {
    title = "story_801501_title",
    desc = "story_801501_desc",
    chapter_id = "801501",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 3.5秒
    Actors = {
        [0] = {
            role_id = 0,
            sex = 2
        },
        [1] = {
            role_id = 0,
            sex = 2,
            name = "player_name",
        },
        -- 一色清美
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = { x = 0.85, y = 0.85 },
            offset = { x = -110, y = -50 }
        },
        -- 三宅
        [10002] = {
            role_id = 10002,
            name = "role_name_10002",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -140, y = -100 }
        },
        [10052] = {
            role_id = 10052,
            name = "role_name_10052",
            sex = 1,
            scale = { x = 0.98, y = 0.98 },
            offset = { x = -160, y = -120 }
        },
        [10053] = {
            role_id = 10053,
            name = "role_name_10053",
            sex = 1,
            scale = { x = 0.98, y = 0.98 },
            offset = { x = -160, y = -120 }
        },
        [10054] = {
            role_id = 10054,
            name = "role_name_10054",
            sex = 1,
            scale = { x = 0.98, y = 0.98 },
            offset = { x = -130, y = -120 }
        },
        [10055] = {
            role_id = 10055,
            name = "role_name_10055",
            sex = 1,
            scale = { x = 0.98, y = 0.98 },
            offset = { x = -190, y = -120 }
        },
        [10056] = {
            role_id = 10056,
            name = "role_name_10056",
            sex = 1,
            scale = { x = 0.98, y = 0.98 },
            offset = { x = -130, y = -120 }
        },
        [30001] = {
            role_id = 30001,
            name = "story_role_name_801502",
            custom = "gh_npc_dora_mask",
            sex = 1,
            scale = { x = 0.9, y = 0.9 },
            offset = { x = 0, y = -150 }
        },
        [30002] = {
            role_id = 30002,
            name = "story_role_name_801502",
            custom = "gh_npc_dora",
            sex = 1,
            scale = { x = 0.9, y = 0.9 },
            offset = { x = 0, y = -150 }
        },
        -- 10052
        -- 10053
        -- 10054
        -- 10055
        -- 10056
        -- 'DORA'
        -- '30002'
        -- '30001'
        -- '旁白'
    },
    StoryStart = {
        -- 深夜，城市某个不起眼角落的拉面摊。暖黄色的灯泡在寒夜中晕开一小片光晕，氤氲着骨汤的浓香。长条桌上少女焦躁的坐在一角。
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
                    scene = "bg_raman",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2.5
                },
                -- 一花等待
                {
                    role = 10052,
                    fadeIn = 0.7,
                    fadePos = "center",
                    state = "SHENGQI"
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    delay = 1.0
                },
            }
        },
        {
            role = 0,
            say = "story_801501_001A",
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
            role = 0,
            say = "story_801501_001B",
        },
        -- 客人，小摊差不多要打烊了……
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30001,
                    fadePos = "right_4"
                },
                {
                    move = "right_2",
                    role = 30001,
                    time = 0.7
                },
                {
                    move = "left_1",
                    role = 10052,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 30001,
            say = "story_801501_002",
            commends = {
            }
        },
        -- 她们应该马上就到了……
        {
            role = 10052,
            say = "story_801501_003",
            state = "WUNAI",
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 30001,
                    time = 0.7
                },
                {
                    fadeOut = 0.7,
                    role = 30001,
                },
                {
                    delay = 1
                },
                {
                    role = 10053,
                    fadeIn = 0,
                    fadePos = "right_4",
                    state = "SHENGQI"
                },
                {
                    role = 10053,
                    time = 0.7,
                    move = "right_1",
                },
                {
                    delay = 1
                }
            }
        },
        -- 一花！在这啊！真是的！这里也太难找了！
        {
            role = 10053,
            say = "story_801501_004",
            state = "SHENGQI",
        },
        -- 明明是突然邀请的，你们还是都来了。
        {
            role = 10052,
            say = "story_801501_005",
            state = "WUNAI"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10052
                },
                {
                    fadeOut = 0.3,
                    role = 10053
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.3,
                    role = 10054,
                    state = "normal",
                    fadePos = "left_2"
                },
                {
                    fadeIn = 0.3,
                    role = 10055,
                    state = "KAIXIN",
                    fadePos = "center"
                },
                {
                    fadeIn = 0.3,
                    role = 10056,
                    state = "WUNAI",
                    fadePos = "right_2"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 路上遇到五月了，一起过来的。
        {
            role = 10054,
            say = "story_801501_006",
            state = "normal",
        },

        -- 虽然能理解对于一花的身份来说这种偏僻的地方会比较好，但这也太……
        {
            role = 10056,
            say = "story_801501_007",
            state = "WUNAI",
        },
        -- 喔~已经闻到香味了！
        {
            role = 10055,
            say = "story_801501_008",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10054
                },
                {
                    fadeOut = 0.3,
                    role = 10055
                },
                {
                    fadeOut = 0.3,
                    role = 10056
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.3,
                    role = 10052,
                    state = "WUNAI",
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.3,
                    role = 10053,
                    state = "SHENGQI",
                    fadePos = "right_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 哈哈哈……我也只是看“M·A·Y”的推荐，一直想来试试。
        {
            role = 10052,
            say = "story_801501_009",
            state = "WUNAI",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10052
                },
                {
                    fadeOut = 0.3,
                    role = 10053
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.3,
                    role = 10054,
                    state = "normal",
                    fadePos = "left_2"
                },
                {
                    fadeIn = 0.3,
                    role = 10055,
                    state = "KAIXIN",
                    fadePos = "center"
                },
                {
                    fadeIn = 0.3,
                    role = 10056,
                    state = "WUNAI",
                    fadePos = "right_2"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 是那个“传说中的美食评论家”吧！
        {
            role = 10055,
            say = "story_801501_010",
            state = "KAIXIN",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10054
                },
                {
                    fadeOut = 0.3,
                    role = 10055
                },
                {
                    fadeOut = 0.3,
                    role = 10056
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.3,
                    role = 10052,
                    state = "WUNAI",
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.3,
                    role = 10053,
                    state = "WEIXIAO",
                    fadePos = "right_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 嘿~“传说中的美食评论家“啊……五月，你知道吗？
        {
            role = 10053,
            say = "story_801501_011",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10052
                },
                {
                    fadeOut = 0.3,
                    role = 10053
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.3,
                    role = 10054,
                    state = "normal",
                    fadePos = "left_2"
                },
                {
                    fadeIn = 0.3,
                    role = 10055,
                    state = "KAIXIN",
                    fadePos = "center"
                },
                {
                    fadeIn = 0.3,
                    role = 10056,
                    state = "HAIXIU",
                    fadePos = "right_2"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 嘘嘘——不要再说了！
        {
            role = 10056,
            say = "story_801501_012",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10054
                },
                {
                    fadeOut = 0.3,
                    role = 10055
                },
                {
                    fadeOut = 0.3,
                    role = 10056
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 客人……
        {
            role = 30001,
            say = "story_801501_013",
        },
        {
            commends = {
                {
                    move = "right_1",
                    time = 0.5,
                    role = 30001
                },
                {
                    fadeIn = 0,
                    role = 10052,
                    fadePos = "left_4",
                    state = "WUNAI"
                },
                {
                    move = "left_1",
                    role = 10052,
                    time = 0.5,
                },
                {
                    delay = 0.7
                },
            }
        },
        -- 啊，抱歉。
        {
            role = 10052,
            say = "story_801501_014_1",
            state = "WUNAI",
        },
        -- 大家都还没吃饭吧？随便点你们喜欢的！今天姐姐我请客！
        {
            role = 10052,
            say = "story_801501_014_2",
            state = "KAIXIN",
            connect = true,
        },
        -- 那个……小店快打烊了，现在只剩麻将拉面了。
        {
            role = 30001,
            say = "story_801501_015",
        },
        -- 呵呵呵，那好吧。
        {
            role = 10052,
            say = "story_801501_016",
            state = "WUNAI",
        },
        -- 好嘞，稍稍等一下，马上就好！
        {
            role = 30001,
            say = "story_801501_017",
        },
        {
            commends = {
                {
                    move = "right_4",
                    time = 0.7,
                    role = 30001
                },
                {
                    fadeOut = 0.7,
                    role = 30001
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 0,
                    role = 10053,
                    fadePos = "right_4",
                    state = "normal"
                },
                {
                    move = "right_1",
                    role = 10053,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        -- 所以……把我们叫过来有什么事吗？
        {
            role = 10053,
            say = "story_801501_018",
        },
        -- 其实，是今天在拍摄麻将电影的事情，但我对麻将不太了解，所以拍摄的过程并不顺利……我想去学习麻将，要是大家都在的话就更有底气了……
        {
            role = 10052,
            say = "story_801501_019",
            state = "HAIXIU",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10052
                },
                {
                    fadeOut = 0.3,
                    role = 10053
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.3,
                    role = 10054,
                    state = "normal",
                    fadePos = "left_2"
                },
                {
                    fadeIn = 0.3,
                    role = 10055,
                    state = "normal",
                    fadePos = "center"
                },
                {
                    fadeIn = 0.3,
                    role = 10056,
                    state = "WUNAI",
                    fadePos = "right_2"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 噗哧——确实，听说麻将有非常多的规则，作为初学者的我们来说，学习是有必要的。
        {
            role = 10056,
            say = "story_801501_020",
            state = "WUNAI",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10054
                },
                {
                    fadeOut = 0.3,
                    role = 10055
                },
                {
                    fadeOut = 0.3,
                    role = 10056
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.3,
                    role = 10052,
                    state = "HAIXIU",
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.3,
                    role = 10053,
                    state = "WEIXIAO",
                    fadePos = "right_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 虽然为了拓宽自己的演技接了这份工作，但临阵磨枪果然是不行的。
        {
            role = 10052,
            say = "story_801501_021",
            state = "HAIXIU",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10052
                },
                {
                    fadeOut = 0.3,
                    role = 10053
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.3,
                    role = 10054,
                    state = "normal",
                    fadePos = "left_2"
                },
                {
                    fadeIn = 0.3,
                    role = 10055,
                    state = "normal",
                    fadePos = "center"
                },
                {
                    fadeIn = 0.3,
                    role = 10056,
                    state = "WUNAI",
                    fadePos = "right_2"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 真不愧是一花……
        {
            role = 10054,
            say = "story_801501_022",
        },
        -- 当然我也要来陪你！现在有合适的老师了吗？
        {
            role = 10055,
            say = "story_801501_023",
        },
        -- 好吃！再来一碗！
        {
            role = 10056,
            say = "story_801501_024",
            state = "WEIXIAO",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10054
                },
                {
                    fadeOut = 0.3,
                    role = 10055
                },
                {
                    fadeOut = 0.3,
                    role = 10056
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.3,
                    role = 10052,
                    state = "WUNAI",
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.3,
                    role = 10053,
                    state = "WUNAI",
                    fadePos = "right_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 等等五月！你吃太多啦！
        {
            role = 10053,
            say = "story_801501_025_1",
            state = "WUNAI",
        },
        --  一花，现在学的话赶得上拍摄吗？
        {
            role = 10053,
            say = "story_801501_025_2",
            state = "SHENGQI",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10052
                },
                {
                    fadeOut = 0.3,
                    role = 10053
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.3,
                    role = 30002,
                    state = "normal",
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 你们看起来很为难的样子呀，我有一个办法。
        {
            role = 30002,
            say = "story_801501_026",
        },
        -- 喔！猫头鹰！店员先生变成猫头鹰了！？？
        {
            role = 10055,
            say = "story_801501_027",
        },
        -- 被选中者啊，前往一番街学习麻将的理论吧!
        {
            role = 30002,
            say = "story_801501_028",
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    soundEffect = "se_fall"  
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 1
                },
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    delay = 2
                },
                -- 不确定这个黑屏开场之后是否保持黑屏
            }
        },
        -- 这里又是哪里……？怎么感觉地板软软的？
        {
            role = 10056,
            say = "story_801501_029"
        },
        -- 五月……快下来，好重……
        {
            role = 10054,
            say = "story_801501_030"
        },
        -- 诶——！为什么我们会在这里！
        {
            role = 10055,
            say = "story_801501_031"
        },
        -- 这一定是梦吧……我再睡会……
        {
            role = 10052,
            say = "story_801501_032"
        },
        -- 等等一花！这可不是梦啊！
        {
            role = 10053,
            say = "story_801501_033"
        },
        -- 我已经帮你们找到适合的老师，想要回去的话，就要去学习麻将理论吧。
        {
            role = 30002,
            say = "story_801501_034",
            sayRoleName = "story_role_name_0"
        },
        {
            commends = {
                {
                    soundEffect = "se_door_open"
                },
                {
                    scene = "bg_utility_room",
                    transition = "blur",
                    time = 1.5,
                },
                {
                    delay = 2
                },
                {
                    bgm = "bgm_activity_room",
                    time = 2
                },
                {
                    role = 10001,
                    fadeIn = 0,
                    fadePos = "right_4",
                    state = "WEIXIAO"
                },
                {
                    role = 10001,
                    time = 1.5,
                    move = "center"
                },
                {
                    delay = 1.8
                },
            }
        },
        -- 果然又有客人来了……
        {
            role = 10001,
            say = "story_801501_035",
        },
        -- 你们好。
        {
            role = 0,
            say = "story_801501_036"
        },
        {
            menu = {
                {
                    jump = "story_001_1",
                    text = "story_801501_037"
                },
            }
        },
    },
    story_001_1 = {
        -- 这是什么？整蛊活动吗？那个猫头鹰呢？
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    delay = 0.5
                },
                {
                    role = 10052,
                    fadeIn = 0.3,
                    state = "WUNAI",
                    fadePos = "left_1"
                },
                {
                    role = 10053,
                    fadeIn = 0.3,
                    state = "WUNAI",
                    fadePos = "right_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10053,
            say = "story_801501_038",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10052,
                },
                {
                    fadeOut = 0.3,
                    role = 10053,
                },
                {
                    delay = 0.5
                },
                {
                    role = 10054,
                    fadeIn = 0.3,
                    state = "WUNAI",
                    fadePos = "left_2"
                },
                {
                    role = 10055,
                    fadeIn = 0.3,
                    state = "WUNAI",
                    fadePos = "center"
                },
                {
                    role = 10056,
                    fadeIn = 0.3,
                    state = "WUNAI",
                    fadePos = "right_2"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 二乃，好像我们是来到了另一个地方，外面的样子和刚才完全不一样。
        {
            role = 10054,
            say = "story_801501_039",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10054,
                },
                {
                    fadeOut = 0.3,
                    role = 10055,
                },
                {
                    fadeOut = 0.3,
                    role = 10056,
                },
                {
                    delay = 0.5
                },
                {
                    role = 10052,
                    fadeIn = 0.3,
                    fadePos = "left_1",
                    state = "WUNAI"
                },
                {
                    role = 10053,
                    fadeIn = 0.3,
                    fadePos = "right_1",
                    state = "WUNAI"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 嗯，看来只能按照那个猫头鹰说的“学习麻将理论”了吧。
        {
            role = 10052,
            say = "story_801501_040",
            state = "WUNAI",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10052,
                },
                {
                    fadeOut = 0.3,
                    role = 10053,
                },
                {
                    delay = 0.5
                },
                {
                    role = 10056,
                    fadeIn = 0.3,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 你能教我们麻将吗？
        {
            role = 10056,
            say = "story_801501_041",
            state = "normal",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10056,
                },
                {
                    delay = 0.5
                },
                {
                    role = 10001,
                    fadeIn = 0.3,
                    fadePos = "center",
                    state = "WEIXIAO"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_801501_042",
            state = "WEIXIAO",
        },
        -- 我的意见呢？
        {
            menu = {
                {
                    jump = "story_001_2",
                    text = "story_801501_043"
                },
            }
        },
    },
    story_001_2 = {
        -- 反正队长也不会拒绝的~
        {
            role = 10001,
            say = "story_801501_044"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10002,
                    fadePos = "right_4"
                },
                {
                    move = "right_1",
                    role = 10002,
                    time = 1
                },
                {
                    move = "left_1",
                    role = 10001,
                    time = 1
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 刚好现在在办校园祭，队长有的忙咯~
        {
            role = 10002,
            say = "story_801501_045",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    fadeOut = 0.3,
                    role = 10002,
                },
                {
                    delay = 0.5
                },
                {
                    role = 10055,
                    fadeIn = 0.3,
                    fadePos = "center",
                    state = "KAIXIN"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 太好了！校园祭！我也帮忙！
        {
            role = 10055,
            say = "story_801501_046",
            state = "KAIXIN",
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
    },
}
