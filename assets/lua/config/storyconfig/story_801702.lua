return {
    title = "story_801702_title",
    desc = "story_801702_desc",
    chapter_id = "801702",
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
        -- '我'
        [1] = {
            role_id = 0,
            sex = 2,
            name = "player_name",
        },
        -- '第五号'
        [30001] = {
            role_id = 30001,
            name = "story_role_name_801701",
            sex = 1,
            scale = { x = 1.2, y = 1.2 },
            offset = { x = 0, y = 0 },
            custom = "4th_role_6"
        },
        -- 洛琪娅
        [10066] = {
            role_id = 10066,
            name = "role_name_10066",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -180, y = -100 }
        },
        -- 洛琪娅贴脸
        [1006680] = {
            role_id = 10066,
            name = "role_name_10066",
            sex = 1,
            scale = { x = 1.5, y = 1.5 },
            offset = { x = -220, y = -180 }
        },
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
                    pauseBgm = true
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    scene = "bg_8017_2",
                    transition = "blur",
                    time = 2
                },
                -- 回忆滤镜
                {
                    filter = "filter_memories",
                    layer = "forward",
                    time = 2
                },
                {
                    delay = 2.3
                },
                {
                    fadeIn = 0.5,
                    role = 10066,
                    fadePos = "center",
                    state = "NANGUO"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 事情就是这样，你被我困在了这个梦境里，我在被第五号追杀。
        {
            role = 10066,
            say = "story_801702_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        -- 你如果不帮我，我就不会让你离开。我如果被第五号杀了，梦境将再也没有出口。
        {
            role = 10066,
            say = "story_801702_002"
        },
        -- 你要怎么选呢，队长？
        {
            role = 10066,
            say = "story_801702_003",
            state = "WEIXIAO"
        },
        -- 我别无选择。
        {
            role = 0,
            say = "story_801702_004"
        },
        -- 那么，就从第一个目标开始吧。
        {
            role = 10066,
            say = "story_801702_005",
            state = "PINGJING"
        },
        {
            commends = {
                {
                    filter = "",
                    time = 1.5
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 1.5
                },
                {
                    fadeOut = 0.5,
                    role = 10066
                },
                {
                    delay = 1.5
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 0.3
                },
                {
                    scene = "bg_8017_3",
                    time = 2,
                    transition = "blur"
                },
                {
                    bgm = "bgm_story_sad",
                    time = 2
                },
                {
                    delay = 2.3
                },
                {
                    fadeIn = 0.5,
                    role = 10066,
                    fadePos = "center",
                    state = "WEIXIAO"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 坐吧，队长。
        {
            role = 10066,
            say = "story_801702_006",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        -- 洛琪娅绕到一张梨木椅子后，向我投来目光。
        {
            role = 0,
            say = "story_801702_007"
        },
        -- 这情景让我想起了在地下室中，她带我走向的那台街机。
        {
            role = 0,
            say = "story_801702_008"
        },
        -- （坐下）
        -- （警惕）
        {
            menu = {
                {
                    text = "story_801702_009_A",
                    jump = "Story_010"
                },
                {
                    text = "story_801702_009_B",
                    jump = "Story_009_B"
                }
            }
        }
    },
    Story_009_B = {
        -- 这里是个好位置，清晨朦胧的阳光适合读书，午后的风铃驱赶闷热，傍晚的红霞漫天遍野。
        {
            role = 10066,
            say = "story_801702_009_B_1"
        },
        -- 这一切我都很喜欢，可是终究不能长久，若一辈子困在这里，也是会腻的……
        {
            role = 10066,
            say = "story_801702_009_B_2",
            state = "NANGUO"
        },
        -- 队长，你坐啊。
        {
            role = 10066,
            say = "story_801702_009_B_3",
            state = "PINGJING"
        },
        -- （坐下）
        {
            menu = {
                {
                    text = "story_801702_009_B_4",
                    jump = "Story_010"
                }
            }
        }
    },
    Story_010 = {
        -- 桌上的这本书，是三宅小兔的最新作，上次你在电话里对我说过后，我也买来读了读。
        {
            role = 10066,
            say = "story_801702_010",
            state = "WEIXIAO"
        },
        -- 诶？
        -- 我和你打过电话？
        {
            menu = {
                {
                    jump = "Story_012",
                    text = "story_801702_011_A"
                },
                {
                    jump = "Story_012",
                    text = "story_801702_011_B"
                },
            }
        },
    },

    Story_012 = {
        -- 忘了吗？明明才过去没多久……
        {
            role = 10066,
            say = "story_801702_012",
            state = "JINGYA"
        },
        -- 因为你说很有趣，我才去买来读的，即便我对三宅的书并不感兴趣，只是在努力寻找能和你聊的话题。
        {
            role = 10066,
            say = "story_801702_013"
        },
        -- 但你总是这样，对我说了什么转头就忘。
        {
            role = 10066,
            say = "story_801702_014",
            state = "NANGUO"
        },
        -- 读书是这样，写信的事也没有下文，就连说好要参加的成人礼，你也没来。
        {
            role = 10066,
            say = "story_801702_015"
        },
        -- 真是难以想象啊，那可是女儿一生只有一次的仪式哦，大家都在看着我呢，连老师都来安慰我了。
        {
            role = 10066,
            say = "story_801702_016",
            state = "JIAOCHEN"
        },
        -- 这些话，要我怎么对你说才好呢？
        {
            role = 10066,
            say = "story_801702_017",
            state = "KUXIAO"
        },
        -- 父亲。
        {
            role = 10066,
            say = "story_801702_018",
            state = "NANGUO"
        },
        -- 如果这是演技，未免太过逼真。如果这是真情，倾诉者和倾述对象又都不对。
        {
            role = 0,
            say = "story_801702_019"
        },
        -- 我该如何回应？
        {
            role = 0,
            say = "story_801702_020"
        },
        -- 是我不好
        -- 抱歉
        {
            menu = {
                {
                    jump = "Story_022",
                    text = "story_801702_021_A"
                },
                {
                    jump = "Story_022",
                    text = "story_801702_021_B"
                },
            }
        },
    },
    Story_022 = {
        -- 父亲才不会这么说。
        {
            role = 10066,
            say = "story_801702_022",
            state = "PINGJING"
        },
        -- 诶？
        -- ……
        {
            menu = {
                {
                    jump = "Story_023",
                    text = "story_801702_022_A"
                },
                {
                    jump = "Story_023",
                    text = "story_801702_022_B"
                },
            }
        },
    },
    Story_023 = {
        -- 你完全不了解自己是个怎样的人呢。
        {
            role = 10066,
            say = "story_801702_023",
            state = "BIYAN"
        },
        -- 以前，每次哥哥和你吵架时，你都有自己的一堆解释。
        {
            role = 10066,
            say = "story_801702_024",
        },
        -- 什么工作太忙、应酬太多、时间不够，为了回报员工的信任，为了家庭开销，为了我们三个的学习和健康……
        {
            role = 10066,
            say = "story_801702_025",
            state = "RENZHEN"
        },
        -- 简直就差说，这个世界缺了父亲你呀，就转不起来啦。
        {
            role = 10066,
            say = "story_801702_026",
            state = "KUXIAO"
        },
        -- 就因为你总是抱着这样的想法，所以你从来不会道歉。
        {
            role = 10066,
            say = "story_801702_027",
            state = "PINGJING"
        },
        -- 原来我那么差劲
        -- 这是没办法的事
        {
            menu = {
                {
                    jump = "Story_028_A",
                    text = "story_801702_028_A"
                },
                {
                    jump = "Story_028_B",
                    text = "story_801702_028_B"
                },
            }
        },
    },
    Story_028_A = {
        -- 真难得你有这样的认知。
        {
            role = 10066,
            say = "story_801702_028_A_1",
            state = "WEIXIAO"
        },
        {
            jump = "Story_029"
        },
    },
    Story_028_B = {
        -- 你看，又是这样。
        {
            role = 10066,
            say = "story_801702_028_B_1",
            state = "KUXIAO"
        },
        {
            jump = "Story_029"
        },
    },
    Story_029 = {
        -- 但是……
        {
            role = 10066,
            say = "story_801702_029",
            state = "PINGJING"
        },
        -- 谁让这些都是事实呢？
        {
            role = 10066,
            say = "story_801702_030",
            state = "KUXIAO"
        },
        -- 并不是什么推辞责任的漂亮话，如果不是哥哥那坏脾气，你可能宁愿一言不发吧？
        {
            role = 10066,
            say = "story_801702_031"
        },
        -- 我知道的，即便是在生病的时候，你也依旧拖着疲惫的身体去处理各种事务。
        {
            role = 10066,
            say = "story_801702_032",
            state = "WEIXIAO"
        },
        -- 全世界到处飞行，不仅仅是为了出差……
        {
            role = 10066,
            say = "story_801702_033"
        },
        -- 更是为了从各种医疗论坛、专家学者那里，寻找治疗我病症的方法。
        {
            role = 10066,
            say = "story_801702_034"
        },
        -- 忙到就连自己的生日也会忘记，听到“生日快乐”的时候还会大吃一惊，匆匆说一声谢谢，又继续去忙。
        {
            role = 10066,
            say = "story_801702_035"
        },
        -- 你连自己都顾不上，又怎么还能分得出精力来，满足我们这些孩子的任性和胡闹？
        {
            role = 10066,
            say = "story_801702_036",
            state = "BIYAN"
        },
        -- 就算这么说……
        -- 谢谢你的理解
        {
            menu = {
                {
                    jump = "Story_038",
                    text = "story_801702_037_A"
                },
                {
                    jump = "Story_038",
                    text = "story_801702_037_B"
                },
            }
        },
    },
    Story_038 = {
        -- 父亲，也许以后，你会责怪自己，会感到后悔和遗憾。
        {
            role = 10066,
            say = "story_801702_038",
            state = "WENROU"
        },
        -- 洛琪娅最担心的，就是当她走后，你会沉溺在没有好好陪伴过女儿的自责中。
        {
            role = 10066,
            say = "story_801702_039"
        },
        -- 而你只不过是在眼前的快乐和更长远的幸福之间，选择了去追求后者而已。
        {
            role = 10066,
            say = "story_801702_040"
        },
        -- 最后的结局，并不是你的错，只是命运……发生在我们每一个人的身上。
        {
            role = 10066,
            say = "story_801702_041",
            state = "BIYAN"
        },
        -- 父亲，以后若是闲下来了，去陪哥哥玩一玩他的电子游戏吧，他的世界很精彩，你却从没去了解过。
        {
            role = 10066,
            say = "story_801702_042",
            state = "WEIXIAO"
        },
        -- 妹妹明年开始要上中学了，她会遇到很多可爱的人和事，会看见那些我不曾看过的风景……
        {
            role = 10066,
            say = "story_801702_043"
        },
        -- 这一次，一定不要再错过女儿的成人礼了。
        {
            role = 10066,
            say = "story_801702_044",
            state = "KAIXIN"
        },
        -- 我向你保证
        -- ……
        {
            menu = {
                {
                    jump = "Story_045_A",
                    text = "story_801702_045_A"
                },
                {
                    jump = "Story_046",
                    text = "story_801702_045_B"
                },
            }
        },
    },
    Story_045_A = {
        -- ……嗯。
        {
            role = 10066,
            say = "story_801702_045_A_1",
            state = "WENROU"
        },
        {
            jump = "Story_046"
        },
    },
    Story_046 = {
        -- 那些从未对你说过的话，都已在此刻说给你听。
        -- 那个未能实现的道别，我已在此处替她传达。
        {
            role = 10066,
            say = "story_801702_046",
            state = "PINGJING",
            roleVoice = "storyVoice_8017_3_1"
        },
        -- 这就是此生我们最后的交会了。
        {
            role = 10066,
            say = "story_801702_047",
            roleVoice = "storyVoice_8017_3_2"
        },
        -- 再见，父亲。
        {
            role = 10066,
            say = "story_801702_048",
            state = "WEIXIAO",
            roleVoice = "storyVoice_8017_3_3_1"
        },
        -- 再见，洛琪娅
        -- ……
        {
            menu = {
                {
                    jump = "Story_050",
                    text = "story_801702_049_A"
                },
                {
                    jump = "Story_050",
                    text = "story_801702_049_B"
                },
            }
        },
    },
    Story_050 = {
        -- ……
        {
            role = 10066,
            say = "story_801702_050",
            state = "KUXIAO"
        },
        -- 你被感动哭了？
        {
            role = 10066,
            say = "story_801702_051",
            state = "XIXUE"
        },
        -- 哈？
        -- 没有
        {
            menu = {
                {
                    jump = "Story_052_A",
                    text = "story_801702_052_A"
                },
                {
                    jump = "Story_052_B",
                    text = "story_801702_052_B"
                },
            }
        },
    },
    Story_052_A = {
        -- 真的真的，眼眶都红了！
        {
            role = 10066,
            say = "story_801702_052_A_1",
            state = "KAIXIN"
        },
        -- 没关系啦，这又不是什么丢人的事，说明你的共情能力很强。
        {
            role = 10066,
            say = "story_801702_052_A_2",
            state = "XIXUE"
        },
        -- 要是难受的话，把脸贴在我的肚子上，让我摸摸头，会觉得好过一些哦。
        {
            role = 10066,
            say = "story_801702_052_A_3",
            state = "WENROU"
        },
        -- 我拒绝
        -- ……不要
        {
            menu = {
                {
                    jump = "Story_053",
                    text = "story_801702_052_A_4"
                },
                {
                    jump = "Story_053",
                    text = "story_801702_052_A_5"
                },
            }
        },
    },
    Story_052_B = {
        -- 突然转变得冷酷无情，刚刚真的是纯演技吗？
        {
            role = 10066,
            say = "story_801702_052_B_1",
            state = "JINGYA"
        },
        -- 真可怕，你要是认真起来的话，我一定会被你哄得团团转的……
        {
            role = 10066,
            say = "story_801702_052_B_2",
            state = "RENZHEN"
        },
        -- 没错
        -- 别以己度人啊你
        {
            menu = {
                {
                    text = "story_801702_052_B_3",
                    jump = "Story_053"
                },
                {
                    text = "story_801702_052_B_4",
                    jump = "Story_053"
                }
            }
        },
        {
            jump = "Story_053"
        },
    },
    Story_053 = {
        -- 呵呵呵~
        {
            role = 10066,
            say = "story_801702_053",
            state = "KAIXIN"
        },
        -- 那么，我们去下一个梦境吧。
        {
            role = 10066,
            say = "story_801702_054",
            state = "WEIXIAO"
        },
        -- 这样就算完成了？
        -- 你父亲他醒来的时候……
        {
            menu = {
                {
                    jump = "Story_056",
                    text = "story_801702_055_A"
                },
                {
                    jump = "Story_056",
                    text = "story_801702_055_B"
                },
            }
        },
    },
    Story_056 = {
        -- 他醒来时，也许会感到悲伤和难过吧。
        {
            role = 10066,
            say = "story_801702_056",
            state = "NANGUO"
        },
        -- 不过，在民俗文化里也常有这样的故事，死去的亲人向生者托梦什么的……会被当成是那样。
        {
            role = 10066,
            say = "story_801702_057",
            state = "WEIXIAO"
        },
        -- 然后，洛琪娅在数年前就已去世的事实，将会根植于他的脑海深处。
        {
            role = 10066,
            say = "story_801702_058"
        },
        -- 这就是我的目的。
        {
            role = 10066,
            say = "story_801702_059",
            state = "KAIXIN"
        },
        {
            commends = {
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
                    fadeOut = 0.5,
                    role = 10066
                },
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 0.7
                },
                {
                    scene = "bg_8017_4",
                    time = 2,
                    transition = "blur"
                },
                {
                    bgm = "bgm_umikaze",
                    time = 2
                },
                {
                    delay = 2.3
                },
                {
                    fadeIn = 0,
                    role = 10066,
                    fadePos = "left_4",
                    state = "RENZHEN"
                },
                {
                    move = "left_2",
                    role = 10066,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        -- 让我想想……这里土壤松软，但是上方有吊兰。
        {
            role = 10066,
            say = "story_801702_060"
        },
        {
            commends = {
                {
                    move = "right_2",
                    role = 10066,
                    time = 1.2
                },
                {
                    delay = 1.5
                }
            }
        },
        -- 这里比较开阔，但是下方好像填埋了水管。
        {
            role = 10066,
            say = "story_801702_061"
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 10066,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        -- 这里好像没什么问题，但是我不喜欢。
        {
            role = 10066,
            say = "story_801702_062"
        },
        -- 虽然不知道在考虑什么，但是理由突然变得任性起来。
        {
            role = 0,
            say = "story_801702_063"
        },
        {
            commends = {
                {
                    move = "center",
                    role = 10066,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 呀！这个位置不错！
        {
            role = 10066,
            say = "story_801702_064",
            state = "KAIXIN",
            bubble = "kirakira",
            commends = {
                {
                    soundEffect = "se_bubble_kirakira"
                }
            }
        },
        -- 头顶空间开阔，无论是正午的阳光还是夜中的月光，都将在你的发梢投下温柔的光影。
        {
            role = 10066,
            say = "story_801702_065",
            state = "WEIXIAO"
        },
        -- 周围没有别的植物，于是你能尽情舒展，以自己喜欢的方式，去感受这个世界对你的期望。
        {
            role = 10066,
            say = "story_801702_066",
            state = "WENROU"
        },
        -- 更重要的是，以后每当我踏入这片花园，第一眼看见的，都将是你鲜活而美丽的笑颜。
        {
            role = 10066,
            say = "story_801702_067",
            state = "KAIXIN"
        },
        -- 从今以后，我的生命将为你而喜悦、因你而充实。
        {
            role = 10066,
            say = "story_801702_068",
            state = "WEIXIAO"
        },
        -- 你在说什么？
        -- ……
        {
            menu = {
                {
                    jump = "Story_069_A",
                    text = "story_801702_069_A"
                },
                {
                    jump = "Story_070",
                    text = "story_801702_069_B"
                },
            }
        },
    },
    Story_069_A = {
        -- 对未来的憧憬。
        {
            role = 10066,
            say = "story_801702_069_A_1",
            state = "WEIXIAO"
        },
        {
            jump = "Story_070"
        },
    },
    Story_070 = {
        -- 好了，开始干活吧！
        {
            role = 10066,
            say = "story_801702_070",
            state = "KAIXIN"
        },
        -- 保护好双手，先把手套戴好，拿上铲子，跟我来这边，站在这个地方。
        {
            role = 10066,
            say = "story_801702_071",
            state = "WEIXIAO"
        },
        -- 在这里，挖一个大概三十厘米宽、十到十五厘米深的坑……
        {
            role = 10066,
            say = "story_801702_072",
            state = "RENZHEN"
        },
        -- 唔，大概就是我比划的这么大，明白了吗？不要一口气挖得太深，也不可以偷懒。
        {
            role = 10066,
            say = "story_801702_073"
        },
        -- 这件事我来做的话实在太过费劲，你是个健康的成年人，力气比我大，所以就拜托你啦！
        {
            role = 10066,
            say = "story_801702_074",
            state = "WEIXIAO"
        },
        -- 开始吧！
        {
            role = 10066,
            say = "story_801702_075",
            state = "KAIXIN"
        },
        -- ……
        -- ？
        {
            menu = {
                {
                    jump = "Story_078",
                    text = "story_801702_076"
                },
                {
                    jump = "Story_078",
                    text = "story_801702_077"
                },
            }
        },
    },
    Story_078 = {
        -- 为什么这样看着我？
        {
            role = 10066,
            say = "story_801702_078",
            state = "JINGYA"
        },
        -- 工钱呢？
        -- 我们不是来做这件事的吧？
        {
            menu = {
                {
                    jump = "Story_079_A",
                    text = "story_801702_079_A"
                },
                {
                    jump = "Story_080",
                    text = "story_801702_079_B"
                },
            }
        },
    },
    Story_079_A = {
        -- 工钱……原来是在意这个吗？我还有一些零花钱，虽然是考虑用来……
        {
            role = 10066,
            say = "story_801702_079_A_1"
        },
        -- 不过，毕竟拜托你做了这么多，工作结束后分你一点吧。
        {
            role = 10066,
            say = "story_801702_079_A_2",
            state = "WEIXIAO"
        },
        -- 不不不
        -- 我不是这个意思……
        {
            menu = {
                {
                    jump = "Story_079_A_4",
                    text = "story_801702_079_A_3_A"
                },
                {
                    jump = "Story_079_A_4",
                    text = "story_801702_079_A_3_B"
                },
            }
        },
    },
    Story_079_A_4 = {
        -- 我们不是来做这件事的吧？
        {
            menu = {
                {
                    jump = "Story_080",
                    text = "story_801702_079_A_4"
                },
            }
        },
    },
    Story_080 = {
        -- 还记得吗，在我六岁那年，你说要送我一件生日礼物。
        {
            role = 10066,
            say = "story_801702_080",
            state = "WEIXIAO"
        },
        -- 是一棵小樱花树，你说要把它种在这片你精心打理的植物园里，让它陪我一起长大。
        {
            role = 10066,
            say = "story_801702_081"
        },
        -- 我问为什么是樱花，要是种葡萄、苹果，到了收获的时节还能摘果子吃。
        {
            role = 10066,
            say = "story_801702_082",
            state = "WENROU"
        },
        -- 你说，樱花不像果树，而是和人生一样，开放与凋零、诞生与死亡都毫无意义。
        {
            role = 10066,
            say = "story_801702_083"
        },
        -- 所以，洛琪娅，不要去追寻结果的好坏，因为生命存在于此刻这件事本身，就是我们一生所能见到的……
        {
            role = 10066,
            say = "story_801702_084"
        },
        -- 最美的风景了。
        {
            role = 10066,
            say = "story_801702_085",
            state = "DAILEIXIAO"
        },
        -- 妈妈。
        {
            role = 10066,
            say = "story_801702_086"
        },
        -- 和先前一样，角色扮演不知不觉间就开始了。
        {
            role = 0,
            say = "story_801702_087"
        },
        -- ……
        -- 是的，洛琪娅
        {
            menu = {
                {
                    jump = "Story_088",
                    text = "story_801702_087_A"
                },
                {
                    jump = "Story_088",
                    text = "story_801702_087_B"
                },
            }
        },
    },
    Story_088 = {
        -- 要不是因为你食言，每年春天我就能在家赏樱了。这个生日礼物，我可是惦记了整整十年呢！
        {
            role = 10066,
            say = "story_801702_088",
            state = "WEIXIAO"
        },
        -- 现在，和我一起将这份遗憾弥补吧，妈妈。
        {
            role = 10066,
            say = "story_801702_089",
            state = "WENROU"
        },
        -- 嗯
        -- 不得不干活了……
        {
            menu = {
                {
                    jump = "Story_091",
                    text = "story_801702_090_A"
                },
                {
                    jump = "Story_090_B",
                    text = "story_801702_090_B"
                },
            }
        },
    },
    Story_090_B = {
        -- 呵呵~
        {
            role = 10066,
            say = "story_801702_090_B_1",
            state = "KAIXIN"
        },
        {
            jump = "Story_091"
        },
    },
    Story_091 = {
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 10066
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 2
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1
                },
                {
                    scene = "bg_8017_4",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2.3
                },
                {
                    fadeIn = 0.5,
                    role = 10066,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 我在泥土中挖出一个坑，待洛琪娅将树苗放进去后，我再将土壤回填，用花洒浇上适量的水。
        {
            role = 0,
            say = "story_801702_091",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        -- 整个过程就像在参加某种亲子活动，洛琪娅一边哼着歌，一边专注地进行着这件事。
        {
            role = 0,
            say = "story_801702_092"
        },
        -- 这样就种好了，现在……
        {
            role = 10066,
            say = "story_801702_093",
            state = "WEIXIAO"
        },
        -- 她忽然牵起我的手，拉着我后退了几步。充满期待地看了我一眼，然后望向前方。
        {
            role = 0,
            say = "story_801702_094"
        },
        -- 樱花，要盛开了！
        {
            role = 10066,
            say = "story_801702_095",
            state = "WENROU"
        },
        -- todo：CG
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    fadeOut = 0.5,
                    role = 10066
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 1.5
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1
                },
                {
                    scene = "cg_801702_1_1",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_village",
                    time = 2
                },
                {
                    bgm = "amb_wind",
                    time = 2
                },
                {
                    delay = 2.3
                },
            }
        },
        -- 在我们目光所及之处，树苗开始迅速拔高，青涩的表皮蜕变为虬结的纹路，怯生生的枝条化作柔韧的长臂。
        {
            role = 0,
            say = "story_801702_096",
            commends = {
                {
                    setSayDialog = "CGSayDialog"
                },
                {
                    sayDisplay = true
                }
            }
        },
        {
            commends = {
                {
                    filter = "white",
                    layer = "forward",
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    scene = "cg_801702_1_2",
                    transition = "blur",
                    time = 0
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        -- 眨眼之间，幼苗长成了一株参天大树，从枝丫上现出斑驳的白点，宛如云霞般的繁花尽数盛放。
        {
            role = 0,
            say = "story_801702_097"
        },
        -- 热烈磅礴，璀璨烂漫，仿佛将生命的能量燃烧到极致。
        {
            role = 0,
            say = "story_801702_098"
        },
        -- 妈妈，我好想你。
        {
            role = 10066,
            say = "story_801702_099"
        },
        -- 以后，女儿没法再像过去那样，到你的墓前跟你说很多的悄悄话了。
        {
            role = 10066,
            say = "story_801702_100"
        },
        -- 女儿很抱歉，没能像你期待的那样，度过足够精彩的一生。
        {
            role = 10066,
            say = "story_801702_101"
        },
        -- 所以就只能让这树樱花代替，向你交上这份不完满的人生答卷了。
        {
            role = 10066,
            say = "story_801702_102"
        },
        -- 很棒的答卷
        -- 你已经做得很好了
        {
            menu = {
                {
                    jump = "Story_103_A",
                    text = "story_801702_103_A"
                },
                {
                    jump = "Story_103_B",
                    text = "story_801702_103_B"
                },
            }
        },
    },
    Story_103_A = {
        -- 嗯……
        {
            role = 10066,
            say = "story_801702_103_A_1"
        },
        {
            jump = "Story_104"
        },
    },
    Story_103_B = {
        -- ……
        {
            role = 10066,
            say = "story_801702_103_B_1"
        },
        -- 才没有呢。
        {
            role = 10066,
            say = "story_801702_103_B_2"
        },
        {
            jump = "Story_104"
        },
    },
    Story_104 = {
        -- todo：CG
        {
            commends = {
                {
                    filter = "white",
                    layer = "forward",
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    scene = "cg_801702_1_1",
                    transition = "blur",
                    time = 0
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        -- 落樱如雪，转瞬凋亡。方才的景色如同一场梦，在绚丽的绽放后，如今矗立在眼前的，只剩一树枯枝。
        {
            role = 0,
            say = "story_801702_104"
        },
        -- 那些从未对你说过的话，都已在此刻说给你听。
        -- 那个未能实现的道别，我已在此处替她传达。
        {
            role = 10066,
            say = "story_801702_105",
            roleVoice = "storyVoice_8017_3_1"
        },
        -- 这就是此生我们最后的交会了。
        {
            role = 10066,
            say = "story_801702_106",
            roleVoice = "storyVoice_8017_3_2"
        },
        -- 再见，妈妈。
        {
            role = 10066,
            say = "story_801702_107",
            roleVoice = "storyVoice_8017_3_3_2"
        },
        -- ……
        -- 再见，洛琪娅
        {
            menu = {
                {
                    jump = "Story_109",
                    text = "story_801702_108_A"
                },
                {
                    jump = "Story_109",
                    text = "story_801702_108_B"
                },
            }
        },
    },
    Story_109 = {
        {
            commends = {
                {
                    scene = "",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 1.5
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 0.2
                },
                {
                    scene = "bg_8017_4",
                    time = 2,
                    transition = "blur"
                },
                {
                    delay = 2.3
                },
                {
                    fadeIn = 0.5,
                    role = 10066,
                    fadePos = "center",
                    state = "BIYAN"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- …………
        -- …………
        {
            role = 10066,
            say = "story_801702_109",
            commends = {
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    sayDisplay = true
                }
            }
        },
        -- 第二个目标完成，去下一个地方吧。
        {
            role = 10066,
            say = "story_801702_110",
            state = "WEIXIAO"
        },
        -- 你刚才……是在跟逝者告别？
        -- 洛琪娅的母亲她……
        {
            menu = {
                {
                    jump = "Story_112",
                    text = "story_801702_111_A"
                },
                {
                    jump = "Story_112",
                    text = "story_801702_111_B"
                },
            }
        },
    },
    Story_112 = {
        -- 在我六岁时车祸去世了。
        {
            role = 10066,
            say = "story_801702_112",
            state = "PINGJING"
        },
        -- 每年我都会去给她扫墓，若是突然中断，她也会担心吧，所以要好好地向她道别。
        {
            role = 10066,
            say = "story_801702_113",
            state = "WEIXIAO"
        },
        -- 在“你”六岁的时候？
        -- 给她扫墓的不是“你”吧？
        {
            menu = {
                {
                    jump = "Story_115",
                    text = "story_801702_114_A"
                },
                {
                    jump = "Story_115",
                    text = "story_801702_114_B"
                },
            }
        },
    },
    Story_115 = {
        -- …………
        -- …………
        {
            role = 10066,
            say = "story_801702_115"
        },
        -- 队长，现在还请不要——
        {
            role = 10066,
            say = "story_801702_116",
            state = "RENZHEN"
        },
        -- todo：画面闪动
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    soundEffect = "se_story_heart"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    role = 10066,
                    state = "NANSHOU"
                },
                {
                    delay = 0.3
                },
            }
        },
        -- 唔！
        {
            role = 10066,
            say = "story_801702_117"
        },
        -- 眼前的画面出现了一瞬间的失真，空间似乎发生了扭曲和撕裂。
        {
            role = 0,
            say = "story_801702_118"
        },
        -- 发生了什么？
        -- 第五号来了？
        {
            menu = {
                {
                    jump = "Story_120",
                    text = "story_801702_119_A"
                },
                {
                    jump = "Story_120",
                    text = "story_801702_119_B"
                },
            }
        },
    },
    Story_120 = {
        -- 因为第五号的破坏，梦境在变得愈发不稳定。
        {
            role = 10066,
            say = "story_801702_120",
            state = "RENZHEN"
        },
        -- 不过没关系，我的能量足够维持到结束，注意不靠近那些裂缝就好。
        {
            role = 10066,
            say = "story_801702_121",
            state = "PINGJING"
        },
        -- 掉进去会怎样？
        -- 听起来很不妙
        {
            menu = {
                {
                    jump = "Story_123",
                    text = "story_801702_122_A"
                },
                {
                    jump = "Story_123",
                    text = "story_801702_122_B"
                },
            }
        },
    },
    Story_123 = {
        -- 裂缝后是更深层次的梦境，充斥着各种光怪陆离的景象，再往下则是渊隙，不小心掉进那里的话……
        {
            role = 10066,
            say = "story_801702_123",
            state = "RENZHEN"
        },
        -- 不，不会的。我们走吧。
        {
            role = 10066,
            say = "story_801702_124",
            state = "PINGJING"
        },
        -- 还剩最后的两个道别。
        {
            role = 10066,
            say = "story_801702_125"
        },
        {
            commends = {
                {
                    scene = "",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 1.5
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 0.3
                },
                {
                    scene = "bg_8017_6",
                    time = 2,
                    transition = "blur"
                },
                {
                    bgm = "bgm_tomoshibi",
                    time = 2
                },
                {
                    delay = 2.3
                },
                {
                    fadeIn = 0.5,
                    role = 10066,
                    fadePos = "center",
                    state = "WENROU"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- ……就这样，杰克船长抱起公主，纵身跃入鲸鱼的胃中，躲过了岛上食人族的追击。
        {
            role = 10066,
            say = "story_801702_126",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        -- 但是没过多久，更加可怕的事情发生了，一艘幽灵船出现在了他们身后！
        {
            role = 10066,
            say = "story_801702_127",
            state = "JINZHANG"
        },
        -- 千钧一发之际，公主决定牺牲自己，唱起了呼唤海洋女神的歌谣……
        {
            role = 10066,
            say = "story_801702_128",
            state = "GANDONG"
        },
        -- 最后，两人终于回到了大陆，在国王的恩准下、结为夫妻，从此过上了幸福的生活。
        {
            role = 10066,
            say = "story_801702_129",
            state = "WEIXIAO"
        },
        -- ——Happy end！
        {
            role = 10066,
            say = "story_801702_130",
            state = "KAIXIN"
        },
        -- （棒读）好耶！
        -- （欢呼）噢……噢！
        {
            menu = {
                {
                    jump = "Story_132",
                    text = "story_801702_131_A"
                },
                {
                    jump = "Story_132",
                    text = "story_801702_131_B"
                },
            }
        },
    },
    Story_132 = {
        -- 故事结束，你该睡觉了，丽兹。
        {
            role = 10066,
            say = "story_801702_132",
            state = "WENROU"
        },
        -- 晚安。
        {
            role = 10066,
            say = "story_801702_133"
        },
        -- 又一个道别完成了，这一次，我扮演的是洛琪娅的妹妹。
        {
            role = 0,
            say = "story_801702_134"
        },
        -- 晚安，姐姐
        -- ……
        {
            menu = {
                {
                    jump = "Story_136",
                    text = "story_801702_135_A"
                },
                {
                    jump = "Story_136",
                    text = "story_801702_135_B"
                },
            }
        },
    },
    Story_136 = {
        {
            commends = {
                {
                    role = 10066,
                    state = "BIYAN"
                },
                {
                    delay = 1.5
                },
                {
                    role = 10066,
                    state = "PINGJING"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 那些从未对你说过的话，都已在此刻说给你听。
        -- 那个未能实现的道别，我已在此处替她传达。
        {
            role = 10066,
            say = "story_801702_136"
        },
        -- 这就是此生我们——
        {
            role = 10066,
            say = "story_801702_137"
        },
        -- todo：画面闪动
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0.3
                },
                {
                    soundEffect = "se_story_heart"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    role = 10066,
                    state = "NANSHOU"
                },
                {
                    scene = "bg_8017_6",
                    transition = "normal",
                    time = 0,
                    roleOut = false
                },
                {
                    delay = 0.2
                },
                {
                    scene = "bg_8017_7",
                    transition = "normal",
                    time = 0,
                    roleOut = false
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 唔！
        {
            role = 10066,
            say = "story_801702_138",
        },
        -- 突如其来的失真，打断了洛琪娅的念白。周围的墙壁像哈哈镜般扭曲，光影的分布不再符合物理定律。
        {
            role = 0,
            say = "story_801702_139"
        },
        -- 卡通画里的动物和小人跳出了绘本，玩具和折纸变成活物开始移动，眨眼间，整个世界变得光怪陆离。
        {
            role = 0,
            say = "story_801702_140"
        },
        -- 梦境失控了？
        -- 洛琪娅？
        {
            menu = {
                {
                    jump = "Story_142",
                    text = "story_801702_141_A"
                },
                {
                    jump = "Story_142",
                    text = "story_801702_141_B"
                },
            }
        },
    },
    Story_142 = {
        -- ……到我这边来。
        {
            role = 10066,
            say = "story_801702_142",
            state = "WENROU"
        },
        -- 要做什么？
        {
            menu = {
                {
                    jump = "Story_143_A",
                    text = "story_801702_143_A"
                },
                {
                    jump = "Story_144",
                    text = "story_801702_143_B"
                }
            }
        },
    },
    Story_143_A = {
        -- 别担心，过来。
        {
            role = 10066,
            say = "story_801702_143_A_1",
            state = "KAIXIN"
        },
        {
            jump = "Story_144"
        },
    },
    Story_144 = {
        {
            commends = {
                {
                    shot = {
                        {
                            path = { 0 },   --点到点
                            type = "curve", --曲线or直线（curve/line）
                            time = 2,       --时间
                            focal = 1.5     --焦距
                        },
                    }
                },
                {
                    delay = 2.3
                }
            }
        },
        -- 她伸出双臂，环过我的脖颈，使我埋下头，然后用手掌轻轻按着我的后脑勺，使我的脸埋到了她的肚子上。
        {
            role = 0,
            say = "story_801702_144"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 1.5
                },
                {
                    bgm = "bgm_ferrisWheel",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        -- 眼前一片漆黑，隔着衣物，少女柔软而温暖的小腹随着呼吸缓缓起伏。说话时，轻盈的震动从肋骨传来。
        {
            role = 0,
            say = "story_801702_145"
        },
        -- 别怕，姐姐在这里。
        {
            role = 10066,
            say = "story_801702_146"
        },
        -- 和过去一样，在丽兹因为噩梦、打雷和黑暗而害怕的时候，姐姐都会陪在你身边。
        {
            role = 10066,
            say = "story_801702_147"
        },
        -- 她的手轻抚着我的后脑，指尖在发丝间穿梭，轻柔舒适，发出沙沙的声响。
        {
            role = 0,
            say = "story_801702_148"
        },
        -- 可是从明年起，丽兹就要上中学了。已经成为一个大人了哦，什么事都要学着自己做了才行。
        {
            role = 10066,
            say = "story_801702_149"
        },
        -- 像是一个人度过打雷的夜晚呀、早晨起来自己给自己编头发呀、不会的作业问问老师或同学之类的……
        {
            role = 10066,
            say = "story_801702_150"
        },
        -- 丽兹那么聪明，一定都能学会，对吧？
        {
            role = 10066,
            say = "story_801702_151"
        },
        -- 嗯
        -- ……
        {
            menu = {
                {
                    jump = "Story_153",
                    text = "story_801702_152_A"
                },
                {
                    jump = "Story_153",
                    text = "story_801702_152_B"
                },
            }
        },
    },
    Story_153 = {
        -- 但是……
        {
            role = 10066,
            say = "story_801702_153"
        },
        -- 还可以最后撒一次娇。
        {
            role = 10066,
            say = "story_801702_154"
        },
        -- 少女的声线忽然夹杂了一丝颤意。
        {
            role = 0,
            say = "story_801702_155"
        },
        -- 曾经那个小小的婴儿，一眨眼就长那么大了……明明还想参加你的入学仪式，看看你穿新校服的样子……
        {
            role = 10066,
            say = "story_801702_156"
        },
        {
            commends = {
                {
                    soundEffect = "se_swish"
                },
                {
                    shot = {
                        {
                            path = { 0 },   --点到点
                            type = "curve", --曲线or直线（curve/line）
                            time = 0,       --时间
                            focal = 1       --焦距
                        },
                    }
                },
                {
                    scene = "bg_8017_6",
                    transition = "normal",
                    time = 0,
                    roleOut = false
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        },
        -- 好奇怪，怎么会比想象中……还要不舍啊。
        {
            role = 10066,
            say = "story_801702_157",
            state = "DAILEIXIAO"
        },
        -- ……
        -- （拥抱）
        {
            menu = {
                {
                    jump = "Story_158_A",
                    text = "story_801702_158_A"
                },
                {
                    jump = "Story_158_B",
                    text = "story_801702_158_B"
                },
            }
        },
    },
    Story_158_A = {
        -- 抱歉啊，丽兹，姐姐稍微有些……失态了。
        {
            role = 10066,
            say = "story_801702_158_A_1"
        },
        -- 没关系，马上就会调整好的。
        {
            role = 10066,
            say = "story_801702_158_A_2"
        },
        {
            commends = {
                {
                    role = 10066,
                    state = "BIYAN"
                },
                {
                    delay = 1.5
                },
                {
                    role = 10066,
                    state = "PINGJING"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 那些从未对你说过的话，都已在此刻说给你听。
        -- 那个未能实现的道别，我已在此处替她传达。
        {
            role = 10066,
            say = "story_801702_158_A_3",
            roleVoice = "storyVoice_8017_3_1"
        },
        -- 这就是此生我们最后的交会了。
        {
            role = 10066,
            say = "story_801702_158_A_4",
            roleVoice = "storyVoice_8017_3_2"
        },
        -- 再见，丽兹。
        {
            role = 10066,
            say = "story_801702_158_A_5",
            roleVoice = "storyVoice_8017_3_3_3",
            state = "WEIXIAO"
        },
        -- ……
        -- 再见，姐姐
        {
            menu = {
                {
                    jump = "Story_159",
                    text = "story_801702_158_A_6_A"
                },
                {
                    jump = "Story_159",
                    text = "story_801702_158_A_6_B"
                },
            }
        },
    },
    Story_158_B = {
        {
            commends = {
                {
                    shot = {
                        {
                            path = { 0 },   --点到点
                            type = "curve", --曲线or直线（curve/line）
                            time = 1.5,     --时间
                            focal = 1.5     --焦距
                        },
                    }
                },
                {
                    delay = 1.8
                }
            }
        },
        -- 诶？
        {
            role = 10066,
            say = "story_801702_158_B_1",
            state = "JINGYA"
        },
        -- 啊……是在撒娇吗？
        {
            role = 10066,
            say = "story_801702_158_B_2",
            state = "WENROU"
        },
        -- 少女抬起双臂，从我腰间环过，紧紧扣住。
        {
            role = 0,
            say = "story_801702_158_B_3"
        },
        -- 丽兹，一定要好好长大。
        {
            role = 10066,
            say = "story_801702_158_B_4",
            state = "DAILEIXIAO",
            roleVoice = "storyVoice_8017_4_1"
        },
        -- 那些从未对你说过的话，都已在此刻说给你听。
        -- 那个未能实现的道别……
        {
            role = 10066,
            say = "story_801702_158_B_5",
            state = "WENROU",
            roleVoice = "storyVoice_8017_4_2"
        },
        -- 终于能好好地说出口了。
        {
            role = 10066,
            say = "story_801702_158_B_6",
            state = "KUXIAO",
            roleVoice = "storyVoice_8017_4_3"
        },
        -- 再见，丽兹！
        {
            role = 10066,
            say = "story_801702_158_B_7",
            roleVoice = "storyVoice_8017_4_4"
        },
        {
            menu = {
                {
                    jump = "Story_158_B_9",
                    text = "story_801702_158_B_8_A"
                },
                {
                    jump = "Story_158_B_9",
                    text = "story_801702_158_B_8_B"
                },
            }
        },
    },
    Story_158_B_9 = {
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 1.5,
                    layer = "forward"
                },
                {
                    delay = 2.5
                },
                {
                    shot = {
                        {
                            path = { 0 },   --点到点
                            type = "curve", --曲线or直线（curve/line）
                            time = 0,       --时间
                            focal = 1       --焦距
                        },
                    }
                },
                {
                    role = 10066,
                    state = "WENROU"
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 过去许久，少女才缓缓松开双臂，从我怀中退开。
        {
            role = 0,
            say = "story_801702_158_B_9"
        },
        -- 谢谢。
        {
            role = 10066,
            say = "story_801702_158_B_10"
        },
        -- 没什么
        -- 我很敬业
        {
            menu = {
                {
                    jump = "Story_158_B_11_A",
                    text = "story_801702_158_B_11_A"
                },
                {
                    jump = "Story_158_B_11_B",
                    text = "story_801702_158_B_11_B"
                },
            }
        },
    },
    Story_158_B_11_A = {
        {
            commends = {
                {
                    role = 10066,
                    state = "smile"
                },
                {
                    delay = 1
                }
            }
        },
        {
            jump = "Story_159"
        },
    },
    Story_158_B_11_B = {
        -- 是个好演员~
        {
            role = 10066,
            say = "story_801702_158_B_11_B_1",
            state = "KAIXIN"
        },
        {
            jump = "Story_159"
        },
    },
    Story_159 = {
        -- …………
        -- …………
        {
            role = 10066,
            say = "story_801702_159",
            state = "normal"
        },
        -- 少女将目光投向周围，一点点环视过这个房间，像是在看着一张来自过去的老照片。
        {
            role = 0,
            say = "story_801702_160"
        },
        -- 再也不属于我了。
        {
            role = 10066,
            say = "story_801702_161",
            state = "PINGJING"
        },
        -- 走吧，队长，我们只剩最后一个目标了。
        {
            role = 10066,
            say = "story_801702_162",
            state = "WEIXIAO"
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
        }
    },

}
