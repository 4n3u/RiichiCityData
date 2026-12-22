return {
    title = "story_801701_title",
    desc = "story_801701_desc",
    chapter_id = "801701",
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
        -- '洛琪娅'
        -- '洛琪娅？'
        -- '清美'
        -- '第七号'
        [1004966] = {
            role_id = 1004966,
            sex = 1,
            name = "story_role_name_doubt_10049",
            custom = "4th_role_10049X",
            scale = { x = 1, y = 1 },
            offset = { x = -26, y = -105 }
        },
        -- '第七号_贴脸'
        [100496601] = {
            role_id = 10049,
            name = "story_role_name_0",
            custom = "4th_role_10049X",
            sex = 1,
            scale = { x = 1.5, y = 1.5 },
            offset = { x = -100, y = -220 }
        },
        -- '第五号'
        [30001] = {
            role_id = 30001,
            name = "story_role_name_801701",
            sex = 1,
            scale = { x = 0.8, y = 0.8 },
            offset = { x = 0, y = -180 },
            custom = "45th_role_1"
        },
        -- '？？？'
        -- 一色清美
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = { x = 0.85, y = 0.85 },
            offset = { x = -110, y = -50 }
        },
        -- '一色清美_泳装'
        [1000102] = {
            role_id = 10001,
            skin_id = 1000102,
            sex = 1,
            name = "role_name_10001",
            scale = { x = 1, y = 1 },
            offset = { x = -140, y = -30 }
        },
        -- '洛蕾莱'
        [10044] = {
            role_id = 10044,
            name = "role_name_10044",
            sex = 1,
            scale = { x = 0.85, y = 0.85 },
            offset = { x = -140, y = -100 }
        },
        [1004404] = {
            role_id = 10044,
            skin_id = 1004404,
            sex = 1,
            name = "role_name_10044",
            scale = { x = 1.3, y = 1.3 },
            offset = { x = 0, y = -140 }
        },
        -- '西瓦尼'
        [10063] = {
            role_id = 10063,
            name = "role_name_10063",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -170, y = -100 }
        },
        [1006303] = {
            role_id = 10063,
            skin_id = 1006303,
            sex = 1,
            name = "role_name_10063",
            scale = { x = 0.95, y = 0.95 },
            offset = { x = -180, y = 120 }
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
        -- 洛琪娅CG
        [1006699] = {
            role_id = 1006699,
            name = "role_name_10066",
            sex = 1,
            custom = "45th_cg_801701"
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
                    setSayDialog = "CGSayDialog"
                },
                {
                    filter = "bg_black",
                    time = 0,
                    layer = "forward"
                },
                {
                    delay = 0.5
                },
                {
                    scene = "cg_801701_bg",
                    transition = "blur",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 1006699,
                    fadePos = "center"
                },
                {
                    delay = 0.3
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
        -- 你终于愿意帮我了呢，队长，虽然看起来还是一副不情不愿的样子。
        {
            role = 1006699,
            say = "story_801701_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_1_1"
                }
            }
        },
        -- 好啦，以前的隔阂就暂时先放一边好吗？现在的我们可是同一条绳上的蚂蚱。
        {
            role = 1006699,
            say = "story_801701_002",
            state = "smile",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_1_2"
                }
            }
        },
        -- 我保证，合作结束以后就会让你安全地离开，我比你更希望以后能永不相见呢。
        {
            role = 1006699,
            say = "story_801701_003",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_1_3"
                }
            }
        },
        -- 以上都是真话，还记得吗，我说过"我们"不会说谎。
        {
            role = 1006699,
            say = "story_801701_004",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_1_4"
                }
            }
        },
        -- 虽然不知道十三号是怎么学会说谎的，但我并不能做到像她那样……
        {
            role = 1006699,
            say = "story_801701_005",
            state = "doubt",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_1_5"
                }
            }
        },
        -- 唔！梦魇的数量又增加了。因为第五号，原本还能勉力维持的梦境正变得越来越不稳定，偏偏这个时候……
        {
            role = 1006699,
            say = "story_801701_006",
            state = "angry",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_1_6"
                }
            }
        },
        -- 我们最好快点，队长，现在就开始吧——
        {
            role = 1006699,
            say = "story_801701_007",
            state = "pingjing",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_1_7"
                }
            }
        },
        -- 为我举办这场葬礼。
        {
            role = 1006699,
            say = "story_801701_008",
            state = "smile",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_1_8"
                }
            }
        },
        -- 眼前的少女名为西园寺洛琪娅，月季庭园的主人，但她还有另一个身份，那就是——
        {
            role = 0,
            say = "story_801701_009",
            gray = "none"
        },
        {
            jump = "Story_010"
        }
    },
    Story_010 = {
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    filter = "white",
                    time = 2,
                    layer = "forward"
                },
                {
                    delay = 2
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_summer_beach_2",
                    transition = "blur",
                    time = 0.3,
                },
                {
                    delay = 0.5
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    bgm = "bgm_summer_wave",
                    time = 2
                },
                {
                    delay = 1.5
                }
            }
        },
        -- 八小时前，在一座距离天和市约十海里的私人小岛上，沙滩个人赛正在进行中。
        {
            role = 0,
            say = "story_801701_010",
            commends = {
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        -- 唔……我想想，切这张好了。
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 1000102,
                    fadePos = "center",
                    state = "WUNAI"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1000102,
            say = "story_801701_011"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1000102,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 1004404,
                    fadePos = "center",
                    state = "WEIXIAO"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 碰！感谢你为我提供的这一抹颜料，使这幅美丽的画作又添一笔。
        {
            role = 1004404,
            say = "story_801701_012"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1004404,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 1006303,
                    fadePos = "center",
                    state = "JINGYA"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 画？哪里有画，奇怪，我怎么没看见。
        {
            role = 1006303,
            say = "story_801701_013"
        },
        -- 是说牌型役种吧
        {
            menu = {
                {
                    text = "story_801701_014_A",
                    jump = "Story_015"
                }
            }
        }
    },
    Story_015 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1006303,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 1004404,
                    fadePos = "center",
                    state = "WINK"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 不止如此哦，队长。这里的雀士、麻将、景物还有你，都是画的一部分呢。
        {
            role = 1004404,
            say = "story_801701_015"
        },
        -- 哎……和了吗？
        {
            role = 1004404,
            say = "story_801701_016",
            state = "normal"
        },
        -- 谢谢提醒，Zucker~
        {
            role = 1004404,
            say = "story_801701_017",
            state = "KAIXIN"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1004404,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 1006303,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 诶诶诶？等等，你……你耍赖！刚才有什么东西提醒你了！我知道的！
        {
            role = 1006303,
            say = "story_801701_018"
        },
        -- 可是西瓦尼，你不也一直在和什么东西说话？
        {
            role = 1000102,
            say = "story_801701_019"
        },
        -- 诶？呃……普拉娜是……是……
        {
            role = 1006303,
            say = "story_801701_020",
            state = "JINGYA"
        },
        -- 是伙伴，也是自己灵魂的一部分，对吧？
        {
            role = 1004404,
            say = "story_801701_021"
        },
        -- 对！没错！就是这样！
        {
            role = 1006303,
            say = "story_801701_022",
            state = "KAIXING"
        },
        -- 普拉娜可是我的大副呢，在通向星辰大海的航线上，我们可是一心同体的好搭档！
        {
            role = 1006303,
            say = "story_801701_023",
            state = "WEIXIAO"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1006303,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 1004404,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 就像我的 Zucker 和 Keks 一样。
        {
            role = 1004404,
            say = "story_801701_024"
        },
        -- 若是哪天没有了它们在身边，我或许连调制颜料这种简单的事也没法完成。
        {
            role = 1004404,
            say = "story_801701_025"
        },
        -- 这到底算不算作弊呢……
        {
            menu = {
                {
                    text = "story_801701_026_A",
                    jump = "Story_027"
                }
            }
        }
    },
    Story_027 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1004404,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 1000102,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- …………
        {
            role = 1000102,
            say = "story_801701_027"
        },
        -- 橘发少女一反常态地沉默着，并未参与众人的对话，只是默默将牌推进了自动牌桌。
        {
            role = 0,
            say = "story_801701_028"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 1,
                },
                {
                    delay = 1
                }
            }
        },
        -- 对局结束以后……
        {
            role = 0,
            say = "story_801701_029"
        },
        {
            commends = {
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        -- …………
        {
            role = 1000102,
            say = "story_801701_030"
        },
        -- 清美
        -- 还好吗？
        {
            menu = {
                {
                    text = "story_801701_031_A",
                    jump = "Story_032"
                },
                {
                    text = "story_801701_031_B",
                    jump = "Story_032"
                },
            }
        }
    },
    Story_032 = {
        -- 什么，队长？
        {
            role = 1000102,
            say = "story_801701_032"
        },
        -- 你看起来在发呆
        -- 你好像有心事
        {
            menu = {
                {
                    jump = "Story_034",
                    text = "story_801701_033_A"
                },
                {
                    jump = "Story_034",
                    text = "story_801701_033_B"
                },
            }
        },
    },
    Story_034 = {
        -- 诶？有这么明显吗……
        {
            role = 1000102,
            say = "story_801701_034",
            state = "HAIXIU"
        },
        -- 也不是什么重要的事啦，就是听见大家的谈话，忽然觉得，自己是不是——
        {
            role = 1000102,
            say = "story_801701_035"
        },
        -- 是不是在这些奇特的人们面前，显得太过普通了呢？
        {
            role = 10066,
            say = "story_801701_036",
            sayRoleName = "story_role_name_0"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10066,
                    fadePos = "right_4"
                },
                {
                    move = "right_1",
                    role = 10066,
                    time = 1
                },
                {
                    move = "left_1",
                    role = 1000102,
                    time = 0.5
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 那个，你是……
        {
            role = 1000102,
            say = "story_801701_037",
            state = "WUNAI"
        },
        -- 你好，一色清美，我是西园寺洛琪娅，这座小岛的主人。叫我洛琪娅就好。
        {
            role = 10066,
            say = "story_801701_038",
            sayRoleName = "role_name_10066",
            state = "WEIXIAO"
        },
        -- 非常抱歉，虽然是我邀请你们来这里游玩，但因为身体原因，直到现在才来向各位问好。
        {
            role = 10066,
            say = "story_801701_039",
            STATE = "NANGUO"
        },
        -- 希望不要因此而怪罪我待客不周。
        {
            role = 10066,
            say = "story_801701_040",
            state = "WEIXIAO"
        },
        -- 呃……
        -- “洛琪娅”？
        {
            menu = {
                {
                    jump = "Story_042",
                    text = "story_801701_041_A"
                },
                {
                    jump = "Story_042",
                    text = "story_801701_041_B"
                },
            }
        },
    },
    Story_042 = {
        -- 还请记住我的名字，队长。
        {
            role = 10066,
            say = "story_801701_042",
            state = "WEIXIAO"
        },
        -- 你们认识吗？
        {
            role = 1000102,
            say = "story_801701_043"
        },
        -- ……让我来向两位介绍这里的沙滩吧，我想你们一定还有许多未曾看见的景色。
        {
            role = 10066,
            say = "story_801701_044",
            state = "PINGJING"
        },
        -- 请随我来。
        {
            role = 10066,
            say = "story_801701_045",
            state = "WEIXIAO"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 10066,
                    time = 0.7
                },
                {
                    fadeOut = 0.7,
                    role = 10066
                },
                {
                    delay = 1
                },
                {
                    move = "center",
                    role = 1000102,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 啊哈哈……好像没听见呢。
        {
            role = 1000102,
            say = "story_801701_046",
            state = "HAIXIU"
        },
        -- 走吧，队长，我也想多拍些好看的照片回去呢！
        {
            role = 1000102,
            say = "story_801701_047",
            state = "KAIXIN"
        },
        -- 稍等一下
        -- 我发条短信
        {
            menu = {
                {
                    jump = "Story_049",
                    text = "story_801701_048_A"
                },
                {
                    jump = "Story_049",
                    text = "story_801701_048_B"
                },
            }
        },
    },
    Story_049 = {
        -- 是给谁呢？
        {
            role = 1000102,
            say = "story_801701_049",
            state = "normal"
        },
        -- 椿。
        {
            role = 1,
            say = "story_801701_050"
        },
        {
            jump = "Story_051"
        },
    },
    Story_051 = {
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 1.5
                },
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_8017_1",
                    time = 0,
                    transition = "normal"
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    bgm = "bgm_puppetry",
                    time = 1.5
                },
                {
                    delay = 1.5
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
        -- 希望今天的游玩让大家感到愉快，房间已经为各位安排好了，若有什么需要，请随时呼唤走廊上的佣人。
        {
            role = 10066,
            say = "story_801701_051"
        },
        -- 那么，愿各位晚安好梦。
        {
            role = 10066,
            say = "story_801701_052"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10066
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10063,
                    fadePos = "center",
                    state = "KAIXIN"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 队长，记得明天一起去冲浪哦！晚安！
        {
            role = 10063,
            say = "story_801701_053"
        },
        -- 嗯，晚安
        {
            menu = {
                {
                    jump = "Story_055",
                    text = "story_801701_054_A"
                },
            }
        },
    },
    Story_055 = {
        {
            commends = {
                {
                    move = "right_4",
                    role = 10063,
                    time = 0.7
                },
                {
                    fadeOut = 0.7,
                    role = 10063
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 0.5,
                    role = 10044,
                    fadePos = "center",
                    state = "WEIXIAO"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 我明天想找一处安静的角落绘画，你若对此感兴趣，可以来看。
        {
            role = 10044,
            say = "story_801701_055"
        },
        -- 希望我不会错过
        {
            menu = {
                {
                    jump = "Story_057",
                    text = "story_801701_056_A"
                },
            }
        },
    },
    Story_057 = {
        {
            commends = {
                {
                    move = "left_4",
                    role = 10044,
                    time = 0.7
                },
                {
                    fadeOut = 0.7,
                    role = 10044
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "YANSU"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 啊哈……
        {
            role = 10001,
            say = "story_801701_063"
        },
        -- 怎么了？
        -- 干嘛这种表情？
        {
            menu = {
                {
                    jump = "Story_065",
                    text = "story_801701_064_A"
                },
                {
                    jump = "Story_065",
                    text = "story_801701_064_B"
                },
            }
        },
    },
    Story_065 = {
        -- 队长，可真受欢迎啊。
        {
            role = 10001,
            say = "story_801701_065",
            state = "WEIXIAO"
        },
        -- 我也回房间啦，晚安~
        {
            role = 10001,
            say = "story_801701_066",
            state = "normal"
        },
        -- 晚安
        {
            menu = {
                {
                    jump = "Story_068",
                    text = "story_801701_067_A"
                },
            }
        },
    },
    Story_068 = {
        {
            commends = {
                {
                    move = "right_4",
                    role = 10001,
                    time = 0.7
                },
                {
                    fadeOut = 0.7,
                    role = 10001
                },
                {
                    delay = 1.3
                },
                {
                    fadeIn = 0.7,
                    role = 10066,
                    fadePos = "center",
                    state = "WEIXIAO"
                },
                {
                    delay = 1
                }
            }
        },
        -- …………
        -- …………
        {
            role = 10066,
            say = "story_801701_068"
        },
        -- 队长留在这里，是有什么话想对我说吗？
        {
            role = 10066,
            say = "story_801701_069",
            state = "KAIXIN"
        },
        -- 从听到这名少女的名字开始，我就在意起了一件事。
        {
            role = 0,
            say = "story_801701_070"
        },
        -- 她说自己叫“洛琪娅”，而在过去的某个时刻，有另一个“少女”曾这样对我说过——
        {
            role = 0,
            say = "story_801701_071"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "",
                    time = 1,
                    transition = "blur"
                },
                {
                    delay = 1.5
                },
                {
                    scene = "bg_japanese_room",
                    transition = "normal",
                    time = 1,
                    roleOut = true
                },
                -- 回忆滤镜
                {
                    filter = "filter_memories",
                    layer = "forward",
                    time = 1
                },
                {
                    delay = 1.3
                },
                {
                    role = 1004966,
                    fadeIn = 0.3,
                    fadePos = "center",
                },
                {
                    delay = 0.5
                },

            }
        },
        -- 也请你记住我的名字吧，它叫作——
        {
            role = 1004966,
            say = "story_801701_072",
            sayRoleName = "story_role_name_801615"
        },
        {
            commends = {
                {
                    role = 1004966,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 100496601,
                    fadeIn = 0.3,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                },
            }
        },
        -- 洛琪娅。
        {
            role = 100496601,
            say = "story_801701_073",
            sayRoleName = "story_role_name_801615"
        },
        {
            commends = {
                {
                    scene = "",
                    time = 1,
                    transition = "blur"
                },
                {
                    fadeOut = 1,
                    role = 100496601
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_8017_1",
                    transition = "blur",
                    time = 1
                },
                {
                    resumeBgm = true,
                    time = 1
                },
                {
                    delay = 1.5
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
        -- 会是巧合吗？
        {
            role = 0,
            say = "story_801701_074"
        },
        -- （开口询问）
        -- 没事，晚安
        {
            menu = {
                {
                    jump = "Story_075_A",
                    text = "story_801701_075_A"
                },
                {
                    jump = "Story_075_B",
                    text = "story_801701_075_B"
                },
            }
        },
    },
    Story_075_A = {
        -- 你是第七号吗？
        {
            role = 1,
            say = "story_801701_075_A_1",
            state = "KAIXIN"
        },
        -- 抱歉，队长，虽然很想和你继续聊下去，但已经到该休息的时间了。
        {
            role = 10066,
            say = "story_801701_075_A_2",
            state = "WEIXIAO"
        },
        -- 保证良好的睡眠，明天才能有充沛的精力在岛上游玩哦。
        {
            role = 10066,
            say = "story_801701_075_A_3"
        },
        {
            jump = "Story_076"
        },
    },
    Story_075_B = {
        -- 哎……不会真忘了？
        {
            role = 10066,
            say = "story_801701_075_B_1",
            state = "JINGYA"
        },
        -- 呵……
        {
            role = 10066,
            say = "story_801701_075_B_2",
            state = "WEIXIAO"
        },
        {
            jump = "Story_076"
        },
    },
    Story_076 = {
        {
            commends = {
                {
                    move = "center_down",
                    role = 10066,
                    time = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 10066
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0,
                    role = 1006680,
                    fadePos = "center_down",
                    state = "WEIXIAO"
                },
                {
                    move = "center",
                    role = 1006680,
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 少女忽然靠近，将我的双手牵起，微凉的手指穿过指缝，然后仰起脸，凝视我的眼睛。
        {
            role = 0,
            say = "story_801701_076"
        },
        -- 晚安。
        {
            role = 1006680,
            say = "story_801701_077"
        },
        -- 灯光下，那双松绿色的眼瞳宛如两颗奇异的宝石，深邃而美丽。
        {
            role = 0,
            say = "story_801701_078"
        },
        -- 直到坠入睡梦的前一刻，它们依然烙印在我的眼底。
        {
            role = 0,
            say = "story_801701_079"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    filter = "white",
                    layer = "forward",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_8017_2",
                    transition = "blur",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 10066,
                    fadePos = "center",
                    state = "WEIXIAO"
                },
                {
                    delay = 1
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    bgm = "bgm_hall_salon",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        -- ——然后于梦中，再度出现。
        {
            role = 0,
            say = "story_801701_080"
        },
        -- 晚上好，队长，希望我没有打搅你的好梦。
        {
            role = 10066,
            say = "story_801701_081",
            sayRoleName = "story_role_name_801702"
        },
        -- 第七号
        -- 暗俑
        {
            menu = {
                {
                    jump = "Story_083",
                    text = "story_801701_082_A"
                },
                {
                    jump = "Story_083",
                    text = "story_801701_082_B"
                },
            }
        },
    },
    Story_083 = {
        -- 是哟！
        {
            role = 10066,
            say = "story_801701_083",
            sayRoleNmae = "role_name_10066",
            state = "KAIXIN"
        },
        -- 时隔半年再度相见，你好像变瘦一些了？平时工作学习是不是太累了，要好好休息，多吃肉和蔬菜才行呀。
        {
            role = 10066,
            say = "story_801701_084",
            state = "WENROU"
        },
        -- ……

        -- 这次是妈妈型角色？
        {
            menu = {
                {
                    jump = "Story_085_A",
                    text = "story_801701_085_A"
                },
                {
                    jump = "Story_085_B",
                    text = "story_801701_085_B"
                },
            }
        },
    },
    Story_085_A = {
        -- 怎么了，至少也一起坐过摩天轮、逛过游戏厅不是吗，都已经是情侣意义上的约会了吧？
        {
            role = 10066,
            say = "story_801701_085_A_1",
            state = "WEIXIAO"
        },
        -- 还是说，半年时光，就足以让一段感情变得生分了？
        {
            role = 10066,
            say = "story_801701_085_A_2",
            state = "NANGUO"
        },
        {
            jump = "Story_086"
        },
    },
    Story_085_B = {
        -- 妈妈型……人家明明还是个未婚未育的少女，队长是对我有什么误会吗？
        {
            role = 10066,
            say = "story_801701_085_B_1",
            state = "JINGYA"
        },
        -- 硬要说的话，也是个知书达理的优雅大小姐型角色吧。
        {
            role = 10066,
            say = "story_801701_085_B_2",
            state = "WEIXIAO"
        },
        {
            jump = "Story_086"
        },
    },
    Story_086 = {
        -- 真正的西园寺洛琪娅呢？
        -- 这次又在打什么主意？
        {
            menu = {
                {
                    jump = "Story_087",
                    text = "story_801701_086_A"
                },
                {
                    jump = "Story_087",
                    text = "story_801701_086_B"
                },
            }
        },
    },
    Story_087 = {
        -- 一副戒备的模样呢，事先声明，这次我没有在扮演什么，也没有想欺骗你什么。
        {
            role = 10066,
            say = "story_801701_087",
            state = "WEIXIAO"
        },
        -- 队长，让我重新介绍一下自己吧。我是来自暗域的第七号信标，于十年前降临在这颗星球上。
        {
            role = 10066,
            say = "story_801701_088"
        },
        -- 在这里，我与那个名为西园寺洛琪娅的女孩相遇，以一盆植物的身份待在她的身边。
        {
            role = 10066,
            say = "story_801701_089"
        },
        -- 在她因病去世以后，我继承了她的身体、记忆与姓名，从那时起，我才真正拥有了“性格”这样的东西。
        {
            role = 10066,
            say = "story_801701_090"
        },
        -- 所以，此刻的我并不是在做着角色扮演这样的事。应该说，我就是西园寺洛琪娅。队长，能明白吗？
        {
            role = 10066,
            say = "story_801701_092"
        },
        -- 你不是洛琪娅
        -- 似懂非懂
        {
            menu = {
                {
                    jump = "Story_092_A",
                    text = "story_801701_092_A"
                },
                {
                    jump = "Story_092_B",
                    text = "story_801701_092_B"
                },
            }
        },
    },
    Story_092_A = {
        -- 你认为不是那就不是好了，只要你愿意，不管叫我第七号、暗俑还是小猫小狗都没问题。
        {
            role = 10066,
            say = "story_801701_092_A_1",
            state = "XIXUE"
        },
        -- 小猫
        -- 小狗
        -- （沉默）
        {
            menu = {
                {
                    jump = "Story_092_A_2_A",
                    text = "story_801701_092_A_2_A"
                },

                {
                    jump = "Story_092_A_2_B",
                    text = "story_801701_092_A_2_B"
                },
                {
                    jump = "Story_092_A_2_C",
                    text = "story_801701_092_A_2_C"
                },
            }
        },
    },
    Story_092_A_2_A = {
        -- 喵~
        {
            role = 10066,
            say = "story_801701_092_A_2_A_1",
            state = "KAIXIN"
        },
        {
            jump = "Story_093"
        },
    },
    Story_092_A_2_B = {
        -- 汪汪~
        {
            role = 10066,
            say = "story_801701_092_A_2_B_1",
            state = "KAIXIN"
        },
        {
            jump = "Story_093"
        },
    },
    Story_092_A_2_C = {
        -- 你的沉默简直比别人的怒吼还要吓人呢。
        {
            role = 10066,
            say = "story_801701_092_A_2_C_1",
            state = "PINGJING"
        },
        {
            jump = "Story_093"
        },
    },
    Story_092_B = {
        -- 大致理解我的意思就好。
        {
            role = 10066,
            say = "story_801701_092_B_1",
            state = "WEIXIAO"
        },
        {
            jump = "Story_093"
        },
    },
    Story_093 = {
        -- 还是来说说你最关心的事吧，我这次将你引诱过来，使你坠入梦境的目的。
        {
            role = 10066,
            say = "story_801701_093",
            state = "WEIXIAO"
        },
        -- 并不是为了十三号，也不是为了你，而是为了我。
        {
            role = 10066,
            say = "story_801701_094",
            state = "PINGJING"
        },
        -- 队长，除了我的同类，只有你能理解我的存在，你是我唯一能寻求帮助的人，请你——
        {
            role = 10066,
            say = "story_801701_095"
        },
        -- 为我举行一场葬礼吧。
        {
            role = 10066,
            say = "story_801701_096",
            state = "RENZHEN"
        },
        -- 什么意思
        -- ……？
        {
            menu = {
                {
                    jump = "Story_098",
                    text = "story_801701_097_A"
                },
                {
                    jump = "Story_098",
                    text = "story_801701_097_B"
                },
            }
        },
    },
    Story_098 = {
        -- 刚刚说过，现在的我就是西园寺洛琪娅。洛琪娅的父亲、母亲、哥哥和妹妹，都是如此认为。
        {
            role = 10066,
            say = "story_801701_098",
            state = "PINGJING"
        },
        -- 但由于这具身体本身的孱弱，以及上次与十三号战斗所造成的损伤，我能维持这个形象的时间已经不多了。
        {
            role = 10066,
            say = "story_801701_099"
        },
        -- 在那之前，我想正式结束这个女孩的一生，通过梦境，将洛琪娅早已离世的事实植入她的亲人的认知。
        {
            role = 10066,
            say = "story_801701_100",
            state = "NANGUO"
        },
        -- 连坟墓和遗照我都准备好了，只要你愿意帮忙，等明早他们醒来的时候，洛琪娅就会从这个世界上消失。
        {
            role = 10066,
            say = "story_801701_101",
            state = "WENROU"
        },
        -- 迎来真正的、应有的死亡。
        {
            role = 10066,
            say = "story_801701_102",
            state = "KUXIAO"
        },
        -- 我不是很懂
        -- 具体要怎么做？
        {
            menu = {
                {
                    jump = "Story_104",
                    text = "story_801701_103_A"
                },
                {
                    jump = "Story_104",
                    text = "story_801701_103_B"
                },
            }
        },
    },
    Story_104 = {
        -- 很简单，甚至不用你做什么。这里是梦境，我们所做的事、说出的话，会在潜意识中改变梦主的认知。
        {
            role = 10066,
            say = "story_801701_104",
            state = "PINGJING"
        },
        -- 你仅仅把自己当作我的某位亲人，听我说完洛琪娅的临终道别就好。
        {
            role = 10066,
            say = "story_801701_105"
        },
        -- 最终，这段梦会成为那位亲人自己的记忆，从而形成洛琪娅已经离世的印象。
        {
            role = 10066,
            say = "story_801701_106"
        },
        -- 需要道别的亲人有父亲、母亲、哥哥和妹妹，全部完成以后，我就会让你离开。
        {
            role = 10066,
            say = "story_801701_107",
            state = "WEIXIAO"
        },
        -- 那你呢？
        -- 目的是什么？
        {
            menu = {
                {
                    jump = "Story_109",
                    text = "story_801701_108_A"
                },
                {
                    jump = "Story_109",
                    text = "story_801701_108_B"
                },
            }
        },
    },
    Story_109 = {
        -- 还没想好。
        {
            role = 10066,
            say = "story_801701_109",
            state = "PINGJING"
        },
        -- 哎？
        {
            menu = {
                {
                    jump = "Story_111",
                    text = "story_801701_110_A"
                },
            }
        },
    },
    Story_111 = {
        -- 就现在而言，我只是想为洛琪娅完成这场道别罢了。
        {
            role = 10066,
            say = "story_801701_111",
            state = "WEIXIAO"
        },
        -- 也许在这之后，我会有想去做的事情也说不定。
        {
            role = 10066,
            say = "story_801701_112"
        },
        -- 队长，肯愿意帮我这个忙吗？
        {
            role = 10066,
            say = "story_801701_113"
        },
        -- 无法分辨对方是否在说谎，也无法预想这种行为将会导致何种后果。
        {
            role = 0,
            say = "story_801701_114"
        },
        -- 好在此前已向弥宵发送过信息，告知了可能与第七号遭遇的情况。
        {
            role = 0,
            say = "story_801701_115"
        },
        -- 现在最好尽量拖延时间，直到弥宵赶来。
        {
            role = 0,
            say = "story_801701_116"
        },
        -- 我还是有些疑问……
        -- 我要怎么相信你？
        {
            menu = {
                {
                    jump = "Story_118",
                    text = "story_801701_117_A"
                },
                {
                    jump = "Story_118",
                    text = "story_801701_117_B"
                },
            }
        },
    },
    Story_118 = {
        -- （叹息）
        {
            role = 10066,
            say = "story_801701_118",
            state = "BIYAN",
            roleVoice = "7007"
        },
        -- 队长，明明你知道，我是不会——
        {
            role = 10066,
            say = "story_801701_119",
            state = "PINGJING"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    fadeIn = 0,
                    role = 30001,
                    fadePos = "right_4"
                },
                {
                    move = "right_1",
                    role = 30001,
                    time = 0.7
                },
                {
                    role = 10066,
                    state = "JINGYA"
                },
                {
                    move = "left_1",
                    role = 10066,
                    time = 0.5
                },
                {
                    delay = 1
                }
            }
        },
        -- 诶？
        {
            role = 10066,
            say = "story_801701_120"
        },
        -- 第七号，终于，找到你了。
        {
            role = 30001,
            say = "story_801701_121",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    bgm = "bgm_rimei",
                    time = 2
                }
            }
        },
        -- 不好意思，请问尊姓大名？
        {
            role = 10066,
            say = "story_801701_122",
            state = "WEIXIAO"
        },
        -- 暗域，第五号，信标。
        {
            role = 30001,
            say = "story_801701_123",
            sayRoleName = "story_role_name_801701"
        },
        -- 咦？奇怪……第五号，你是怎么找到我的？我应该没有和你们联络过才对。
        {
            role = 10066,
            say = "story_801701_124",
            state = "JINGYA"
        },
        -- 洛琪娅一边故作从容地说着，一边不动声色地向我靠近。
        {
            role = 0,
            say = "story_801701_125"
        },
        -- 为什么，不和我们，联络？
        {
            role = 30001,
            say = "story_801701_126"
        },
        -- 嗯……为什么呢？让我想想，这究竟是为什么……
        {
            role = 10066,
            say = "story_801701_127",
            state = "WEIXIAO"
        },
        -- 第七号，你想叛逃。
        {
            role = 30001,
            say = "story_801701_128"
        },
        -- ……这可真是戏剧性的一幕呢，明明不久前我才这么指控过十三号。
        {
            role = 10066,
            say = "story_801701_129"
        },
        -- 若不回答，就是承认。
        {
            role = 30001,
            say = "story_801701_130"
        },
        -- …………
        -- …………
        {
            role = 10066,
            say = "story_801701_131",
            state = "JINZHANG"
        },
        -- 哎？那是什么！
        {
            role = 10066,
            say = "story_801701_132",
            state = "JINGYA",
            roleVoice = "storyVoice_8017_2_1"
        },
        -- 我和第五号同时回头，望向洛琪娅所指的方向——
        {
            role = 0,
            say = "story_801701_133"
        },
        -- 什么，咦？
        {
            role = 30001,
            say = "story_801701_134"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10066
                },
                {
                    fadeIn = 0.3,
                    role = 1006680,
                    fadePos = "left_2"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 别看了，快跑！！！
        {
            role = 1006680,
            say = "story_801701_135",
            state = "YANLI",
            commends = {
                {
                    role = 1006680,
                    roleVoice = "storyVoice_8017_2_2"
                }
            }
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 0.3
                },
                {
                    delay = 0.5
                },
            }
        },
        -- 似曾相识的情景，只是这一次，她逃跑时顺带捎上了我。
        {
            role = 0,
            say = "story_801701_136",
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
                    delay = 1
                },
            }
        }
    },
}
