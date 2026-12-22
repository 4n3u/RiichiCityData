return {
    title = "story_801705_title",
    desc = "story_801705_desc",
    chapter_id = "801705",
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
        -- 30003
        [30003] = {
            role_id = 30003,
            custom = "45th_role_3",
            name = "story_role_name_801703",
            sex = 1,
            scale = { x = 0.79, y = 0.79 },
            offset = { x = -180, y = -455 }
        },
        -- 洛琪娅
        [10066] = {
            role_id = 10066,
            name = "role_name_10066",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -180, y = -100 }
        },
        -- 洛琪娅
        [1006601] = {
            role_id = 10066,
            skin_id = 1006601,
            name = "role_name_10066",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -210, y = -100 }
        },
        -- 洛琪娅
        [1006602] = {
            role_id = 10066,
            skin_id = 1006602,
            name = "story_role_name_801705",
            sex = 1,
            scale = { x = 1.2, y = 1.2 },
            offset = { x = -0, y = -0 }
        },
        -- 洛琪娅贴脸
        [1006680] = {
            role_id = 10066,
            name = "role_name_10066",
            sex = 1,
            scale = { x = 1.5, y = 1.5 },
            offset = { x = -220, y = -180 }
        },
        [1006698] = {
            role_id = 1006698,
            name = "role_name_10066",
            sex = 1,
            custom = "45th_role_1006602"
        },
        -- 洛琪娅CG
        [10066999] = {
            role_id = 10066999,
            name = "role_name_10066",
            sex = 1,
            custom = "45th_cg_801704_2"
        },
        -- 洛琪娅CG
        [10066998] = {
            role_id = 10066998,
            sex = 1,
            custom = "45th_cg_801704_3"
        },
        -- 洛琪娅CG
        [1006699] = {
            role_id = 1006699,
            name = "role_name_10066",
            sex = 1,
            custom = "45th_cg_801704"
        },
        -- 列车广播
        [40005] = {
            role_id = 0,
            name = "story_role_name_801306",
            sex = 1,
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
                    scene = "bg_8017_10_2",
                    transition = "blur",
                    time = 2,
                },
                {
                    bgm = "bgm_story_sad",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn  = 0.5,
                    role    = 10066,
                    fadePos = "center",
                    state   = "WEIXIAO"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 回来了？正好，列车就要抵达终点了。
        {
            role = 10066,
            say = "story_801705_001",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        -- 我还在想要不要提前把你叫醒。
        {
            role = 10066,
            say = "story_801705_002"
        },
        -- 洛琪娅？
        -- 我刚刚看见你……
        {
            menu = {
                {
                    jump = "Story_004",
                    text = "story_801705_003_A"
                },
                {
                    jump = "Story_004",
                    text = "story_801705_003_B"
                },
            }
        },
    },
    Story_004 = {
        -- 是第七号哦。
        {
            role = 10066,
            say = "story_801705_004",
            sayRoleName = "story_role_name_801705",
            state = "KAIXIN"
        },
        -- 队长。
        {
            role = 10066,
            say = "story_801705_005",
            state = "WENROU"
        },
        -- 原来回忆已经结束，我脱离了第七号的视角，又回到了列车所处的梦境渊隙中。
        {
            role = 0,
            say = "story_801705_006"
        },
        -- 即便眼前的暗俑与回忆中的少女别无二致，无论唇角扬起的弧度，还是眼底那一丝渺茫的忧郁。
        {
            role = 0,
            say = "story_801705_007"
        },
        -- 在那之后呢
        -- 后来发生了什么
        {
            menu = {
                {
                    jump = "Story_009",
                    text = "story_801705_008_A"
                },
                {
                    jump = "Story_009",
                    text = "story_801705_008_B"
                },
            }
        },
    },
    Story_009 = {
        -- 后来的事情，队长已经知道了。
        {
            role = 10066,
            say = "story_801705_009",
            state = "PINGJING"
        },
        -- 我成为了洛琪娅，开始履行信标的使命，却在这时注意到了十三号的存在。
        {
            role = 10066,
            say = "story_801705_010"
        },
        -- 为了除掉这个背叛者，我跟踪她，发现她对自己姐姐身边的那个人抱着类似暗恋的感情。
        {
            role = 10066,
            say = "story_801705_011",
            state = "WEIXIAO"
        },
        -- 于是，在那个主题乐园中，我扮作某位人类的大明星接近了那个人，将其推入地下室。
        {
            role = 10066,
            say = "story_801705_012"
        },
        -- 她果然跟着一起进去了，和游戏里一样，只要恶龙将公主抓走，勇者就一定会前去拯救。
        {
            role = 10066,
            say = "story_801705_013",
            state = "KAIXIN"
        },
        -- 虽然计划遭遇了一些挫折，但好在最后仍旧成功了。
        {
            role = 10066,
            say = "story_801705_014",
            state = "PINGJING"
        },
        -- 那个十三号附体的女孩因被暗恋的人抛弃，自暴自弃，沉溺于名为美梦的层级。
        {
            role = 10066,
            say = "story_801705_015",
            state = "WEIXIAO"
        },
        -- 他们再也没法返回现实，无论我做什么，都不会再有人来阻止了。
        {
            role = 10066,
            say = "story_801705_016"
        },
        -- 队长，这个计划是不是很棒？
        {
            role = 10066,
            say = "story_801705_017",
            state = "KAIXIN"
        },
        -- 要不是我正在这里和你说话
        -- 我就真信了
        {
            menu = {
                {
                    jump = "Story_019",
                    text = "story_801705_018_A"
                },
                {
                    jump = "Story_019",
                    text = "story_801705_018_B"
                },
            }
        },
    },
    Story_019 = {
        -- 是啊，毕竟你就是故事的主角之一，那个被她暗恋着的人。
        {
            role = 10066,
            say = "story_801705_019",
            state = "WEIXIAO"
        },
        -- 你没有在“逆转”里迷失，也没有在“酒店”中遇到危险。
        {
            role = 10066,
            say = "story_801705_020",
            state = "WENROU"
        },
        -- 最后甚至不需要再去寻找“存在”里的那个电梯，就幸运地发现了另一条返回现实的路。
        {
            role = 10066,
            say = "story_801705_021"
        },
        -- 从太空向蔚星坠落的体验，很非同寻常吧？这可是百分之九十九点九的人类一生都无法体会的经历哦！
        {
            role = 10066,
            say = "story_801705_022",
            state = "KAIXIN"
        },
        -- 从少女的言语中，我意识到她并未说谎，但也并未说出完整的真相。
        {
            role = 0,
            say = "story_801705_023"
        },
        -- 返回现实的路并不是我发现的
        -- 是你把我推进去的
        {
            menu = {
                {
                    jump = "Story_025",
                    text = "story_801705_024_A"
                },
                {
                    jump = "Story_025",
                    text = "story_801705_024_B"
                },
            }
        },
    },
    Story_025 = {
        -- 在那个时候，潜行到我身后的第七号本可以杀掉我，或者将我推向另一个更加麻烦的层级。
        {
            role = 0,
            say = "story_801705_025"
        },
        -- 可她却把我推向了宇宙。
        {
            role = 0,
            say = "story_801705_026"
        },
        -- 从一种看似极端危险的境况中，让我和弥宵得以觅得一条新的逃生通道。
        {
            role = 0,
            say = "story_801705_027"
        },
        -- 呵呵~你是在十三号的保护下才得以存活的吧？我可没想过要抢走她的功劳。
        {
            role = 10066,
            say = "story_801705_028",
            state = "WEIXIAO"
        },
        -- 只不过是到那一刻，才终于决定放弃罢了……
        {
            role = 10066,
            say = "story_801705_029",
            state = "PINGJING"
        },
        -- 队长，这就是关于洛琪娅的所有故事了，以后，请你替我们好好保管吧。
        {
            role = 10066,
            say = "story_801705_030",
            state = "WENROU"
        },
        -- 这些故事是属于你的才对
        -- 洛琪娅应该更希望由你来记住
        {
            menu = {
                {
                    jump = "Story_032",
                    text = "story_801705_031_A"
                },
                {
                    jump = "Story_032",
                    text = "story_801705_031_B"
                },
            }
        },
    },
    Story_032 = {
        -- （叹息）队长……我以为即便我不说，你也会明白的。
        {
            role = 10066,
            say = "story_801705_032",
            state = "KUXIAO"
        },
        -- 我打不过第五号。
        {
            role = 10066,
            say = "story_801705_033",
            state = "PINGJING"
        },
        -- 和十三号一样，那是一个战斗特化型的暗俑。还记得我在十三号面前是什么样的下场吗？
        {
            role = 10066,
            say = "story_801705_034"
        },
        -- 仅仅一拳，连那样的攻击我都接不下来。你觉得面对第五号，我要怎样去为你们争取出足够离开梦境的时间？
        {
            role = 10066,
            say = "story_801705_035",
            state = "RENZHEN"
        },
        -- 不要像我一样，连这样的潜台词都听不出来啊。
        {
            role = 10066,
            say = "story_801705_036",
            state = "NANGUO"
        },
        -- 你应该比我更懂得怎样分辨谎言，更清楚怎样去察觉那些……未说出口的话才对。
        {
            role = 10066,
            say = "story_801705_037",
            state = "KUXIAO"
        },
        -- 可是为什么要做到这种地步？
        -- 为什么不丢下我们独自逃跑？
        {
            menu = {
                {
                    jump = "Story_039",
                    text = "story_801705_038_A"
                },
                {
                    jump = "Story_039",
                    text = "story_801705_038_B"
                },
            }
        },
    },
    Story_039 = {
        -- 如果我是你，就不会打破砂锅问到底。
        {
            role = 10066,
            say = "story_801705_039"
        },
        -- 维持暗俑存在的，是宿主本身的生命力，和信标内存储的能量。
        {
            role = 10066,
            say = "story_801705_040",
            state = "PINGJING"
        },
        -- 在我接收这具身体之前，宿主就已经死去。地下室计划的展开与失败，又耗去了大部分的能量。
        {
            role = 10066,
            say = "story_801705_041"
        },
        -- 剩下的能量，即使什么都不做也支撑不了多久。
        {
            role = 10066,
            say = "story_801705_042"
        },
        -- 不过多亏了洛琪娅，我学会了妥协和接受，学会了给自己留下后悔的余地。
        {
            role = 10066,
            say = "story_801705_043",
            state = "WEIXIAO"
        },
        -- 计算好制造梦境和完成道别所需的能量，剩下来的，足以支撑我以最低限度的生存方式继续存活两个月。
        {
            role = 10066,
            say = "story_801705_044"
        },
        -- 队长，我给自己留下了两个月的时间哦！一个漫长而自由的暑假，一场想去哪里就去哪里的旅行。
        {
            role = 10066,
            say = "story_801705_045",
            state = "KAIXIN"
        },
        -- 不再会有人牵挂我，不再需要履行使命，不再与任何人产生交集……
        {
            role = 10066,
            say = "story_801705_046"
        },
        -- 可是为什么偏偏到最后，会冒出来一个第五号呢？为了维持遭到动摇的梦境，最后的能量就这么轻易用掉了。
        {
            role = 10066,
            say = "story_801705_047",
            state = "BIYAN"
        },
        -- 假期什么的，还没开始就已经结束啦~
        {
            role = 10066,
            say = "story_801705_048",
            state = "KAIXIN"
        },
        -- 少女的笑容满含无奈，却没有丝毫的恼怒，宛如第五号并不是一个邪恶的搅局者，而是命运本身。
        {
            role = 0,
            say = "story_801705_049"
        },
        -- 直到此刻，我才终于明白，她所希望的“永不相见”的真正意思。
        {
            role = 0,
            say = "story_801705_050"
        },
        -- 若是命运无法反抗，那就永不相见地逃离吧，可仅仅是这一点，最后也未能如愿。
        {
            role = 0,
            say = "story_801705_051"
        },
        {
            commends = {
                {
                    soundEffect = "se_aircarft_tip"
                },
                {
                    delay = 1.5
                }
            }
        },
        -- 通知！通知！
        {
            role = 40005,
            say = "story_801705_052"
        },
        -- 列车即将抵达终点站，请所有乘客准备下车！
        {
            role = 40005,
            say = "story_801705_053"
        },
        -- 好——的！经过漫长的等待，列车终于到站了！
        {
            role = 10066,
            say = "story_801705_054",
            state = "KAIXIN"
        },
        -- 队长，收拾好心情准备下车，祝你在这趟旅途的终点，收获一道美好的晨曦。
        {
            role = 10066,
            say = "story_801705_055",
            state = "WEIXIAO"
        },
        -- 也许正是这句“旅途的终点”提醒了我，令我想起还有一件事忘了做。
        {
            role = 0,
            say = "story_801705_056"
        },
        -- 你是不是忘了
        -- 还有件事没做？
        {
            menu = {
                {
                    jump = "Story_058",
                    text = "story_801705_057_A"
                },
                {
                    jump = "Story_058",
                    text = "story_801705_057_B"
                },
            }
        },
    },
    Story_058 = {
        -- ……诶？
        {
            role = 10066,
            say = "story_801705_058",
            state = "JINGYA"
        },
        -- 我试着调整语气，让嗓音变得更轻柔，说话的时候，带上一点点亲和的笑意。
        {
            role = 0,
            say = "story_801705_059"
        },
        -- 不，其实并不需要什么演技，这种代表着某种仪式的行为，我们早已默契地进行多次。
        {
            role = 0,
            say = "story_801705_060"
        },
        -- 只需要自然地开口即可——
        {
            role = 0,
            say = "story_801705_061"
        },
        -- 你还没向我道别对吧？
        -- 小七
        {
            menu = {
                {
                    jump = "Story_063",
                    text = "story_801705_062_A"
                },
                {
                    jump = "Story_063",
                    text = "story_801705_062_B"
                },
            }
        },
    },
    Story_063 = {
        -- …………
        -- …………
        {
            role = 10066,
            say = "story_801705_063",
            roleVoice = "storyVoice_8017_8_1"
        },
        -- 哈……小七什么的，道别什么的……突然说这种话。
        {
            role = 10066,
            say = "story_801705_064",
            state = "KUXIAO",
            roleVoice = "storyVoice_8017_8_2"
        },
        -- 我连一句台词都没准备，像样的情景也没构建。
        {
            role = 10066,
            say = "story_801705_065",
            roleVoice = "storyVoice_8017_8_3"
        },
        -- 要怎么将那么多的话、那么多想说的事情……
        {
            role = 10066,
            say = "story_801705_066",
            roleVoice = "storyVoice_8017_8_4"
        },
        -- 都说给你听啊，洛琪娅？
        {
            role = 10066,
            say = "story_801705_067",
            state = "NANGUO",
            roleVoice = "storyVoice_8017_8_5"
        },
        -- 没关系
        -- 随便说些什么就好
        {
            menu = {
                {
                    jump = "Story_069",
                    text = "story_801705_068_A"
                },
                {
                    jump = "Story_069",
                    text = "story_801705_068_B"
                },
            }
        },
    },
    Story_069 = {
        -- 随便说些什么……如果是现在，我想说的是……
        {
            role = 10066,
            say = "story_801705_069",
            state = "WENROU",
            roleVoice = "storyVoice_8017_8_6"
        },
        -- 我一直都想再见你一面，洛琪娅。
        {
            role = 10066,
            say = "story_801705_070",
            roleVoice = "storyVoice_8017_8_7",
            state = "KAIXIN"
        },
        -- 我想对你说，你的家人看到你健康的样子很高兴，他们都很爱你。
        {
            role = 10066,
            say = "story_801705_071",
            roleVoice = "storyVoice_8017_8_8",
            state = "WEIXIAO"
        },
        -- 我去了那些你曾经想去的地方，渡渡和翡翠群岛比画册里的还要美丽。
        {
            role = 10066,
            say = "story_801705_072",
            roleVoice = "storyVoice_8017_8_9"
        },
        -- 游乐园的过山车，远没有哥哥的尖叫声吓人。万圣节的游行队伍，有丽兹喜欢的恶毒皇后……
        {
            role = 10066,
            say = "story_801705_073",
            roleVoice = "storyVoice_8017_8_10",
            state = "DAILEIXIAO"
        },
        -- 一家人终于可以一起出游，去世界各地旅行，去参加那些以前无法参加的活动……
        {
            role = 10066,
            say = "story_801705_074",
            roleVoice = "storyVoice_8017_8_11"
        },
        -- 可是，那些本该是属于你的。
        {
            role = 10066,
            say = "story_801705_075",
            roleVoice = "storyVoice_8017_8_12",
            state = "NANGUO",
        },
        -- 西园寺洛琪娅这个名字、陪伴在身旁的家人、在画册上一起憧憬过的景色……
        {
            role = 10066,
            say = "story_801705_076",
            roleVoice = "storyVoice_8017_8_13"
        },
        -- 为什么占据了这一切、感受着这些幸福的人，会是我呢？
        {
            role = 10066,
            say = "story_801705_077",
            roleVoice = "storyVoice_8017_8_14",
            state = "DAILEIXIAO"
        },
        -- 对不起啊，洛琪娅，小七是个偷走了你幸福的小偷。
        {
            role = 10066,
            say = "story_801705_078",
            roleVoice = "storyVoice_8017_8_15"
        },
        -- 小七真的好喜欢这一切……好喜欢……这个本该被她带来毁灭的世界。
        {
            role = 10066,
            say = "story_801705_079",
            roleVoice = "storyVoice_8017_8_16",
        },
        -- 对不起，洛琪娅……
        {
            role = 10066,
            say = "story_801705_080",
            roleVoice = "storyVoice_8017_8_17"
        },
        -- 对不起……我还想继续……活着……
        {
            role = 10066,
            say = "story_801705_081",
            roleVoice = "storyVoice_8017_8_18"
        },
        -- 再见……
        {
            role = 10066,
            say = "story_801705_082",
            roleVoice = "storyVoice_8017_8_19",
            state = "BIYAN"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 1.5
                },
                {
                    delay = 1.7
                }
            }
        },
        -- 洛琪娅。
        {
            role = 10066,
            say = "story_801705_083",
            roleVoice = "storyVoice_8017_8_20"
        },
        -- 再见
        -- 小七
        {
            menu = {
                {
                    jump = "Story_085",
                    text = "story_801705_084_A"
                },
                {
                    jump = "Story_085",
                    text = "story_801705_084_B"
                },
            }
        },
    },
    Story_085 = {
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    scene = "bg_8017_9",
                    transition = "normal",
                    time = 0
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    bgm = "bgm_village",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.7,
                    role = 10066,
                    fadePos = "center",
                    state = "PINGJING"
                },
                {
                    delay = 1
                }
            }
        },
        -- 队长……
        {
            role = 10066,
            say = "story_801705_085",
            roleVoice = "storyVoice_8017_9_1"
        },
        -- 谢谢。
        {
            role = 10066,
            say = "story_801705_086",
            roleVoice = "storyVoice_8017_9_2",
            state = "WEIXIAO"
        },
        -- 没什么
        -- 我很敬业
        {
            menu = {
                {
                    jump = "Story_087_A",
                    text = "story_801705_087_A"
                },
                {
                    jump = "Story_087_B",
                    text = "story_801705_087_B"
                },
            }
        },
    },
    Story_087_A = {
        -- 明明很了不起。
        {
            role = 10066,
            say = "story_801705_087_A_1",
            roleVoice = "storyVoice_8017_9_3_1",
            state = "KAIXIN"
        },
        {
            jump = "Story_088"
        },
    },
    Story_087_B = {
        -- 再也找不到比你更好的演员了。
        {
            role = 10066,
            say = "story_801705_087_B_1",
            roleVoice = "storyVoice_8017_9_3_2",
            state = "KAIXIN"
        },
        {
            jump = "Story_088"
        },
    },
    Story_088 = {
        -- 最后，要道别吗？
        {
            role = 10066,
            say = "story_801705_088",
            roleVoice = "storyVoice_8017_9_4",
            state = "WEIXIAO"
        },
        -- 你和我之间。
        {
            role = 10066,
            say = "story_801705_089",
            roleVoice = "storyVoice_8017_9_5",
        },
        -- （点头）
        -- 当然
        {
            menu = {
                {
                    jump = "Story_091",
                    text = "story_801705_090_A"
                },
                {
                    jump = "Story_091",
                    text = "story_801705_090_B"
                },
            }
        },
    },
    Story_091 = {
        -- 嗯……
        {
            role = 10066,
            say = "story_801705_091",
            roleVoice = "storyVoice_8017_9_6",
            state = "WEIXIAO"
        },
        -- …………
        -- …………
        {
            role = 10066,
            say = "story_801705_092",
            roleVoice = "storyVoice_8017_9_7",
            state = "WENROU"
        },
        -- 呵呵呵……
        {
            role = 10066,
            say = "story_801705_093",
            roleVoice = "storyVoice_8017_9_8",
            state = "KAIXIN"
        },
        -- 诶？
        -- 笑什么？
        {
            menu = {
                {
                    jump = "Story_095",
                    text = "story_801705_094_A"
                },
                {
                    jump = "Story_095",
                    text = "story_801705_094_B"
                },
            }
        },
    },
    Story_095 = {
        -- 只是突然想着，这次不是在和你扮演的某个角色道别了。
        {
            role = 10066,
            say = "story_801705_095",
            roleVoice = "storyVoice_8017_9_9",
        },
        -- 而是真正的，和【你】道别……
        {
            role = 10066,
            say = "story_801705_096",
            roleVoice = "storyVoice_8017_9_10",
            state = "WENROU"
        },
        -- 再见，队长。
        {
            role = 10066,
            say = "story_801705_097",
            roleVoice = "storyVoice_8017_9_11",
            state = "DAILEIXIAO"
        },
        -- 再见
        -- 第七号
        {
            menu = {
                {
                    jump = "Story_099",
                    text = "story_801705_098_A"
                },
                {
                    jump = "Story_099",
                    text = "story_801705_098_B"
                },
            }
        },
    },
    Story_099 = {
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        -- 在那以后，我们执行了在列车上商讨的计划。
        {
            role = 0,
            say = "story_801705_099"
        },
        -- 凭借着那朵花的力量，我和洛琪娅的哥哥离开了梦境深层。
        {
            role = 0,
            say = "story_801705_100"
        },
        -- 而第七号为了给我们拖延时间，诱引第五号一起，再次坠入了渊隙。而在那之后……
        {
            role = 0,
            say = "story_801705_101"
        },
        {
            commends = {
                {
                    scene = "bg_8017_10_1",
                    transition = "normal",
                    time = 0
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 1006602,
                    state = "normal",
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 存在……开始消散了。
        {
            role = 1006602,
            say = "story_801705_102"
        },
        -- 现实里，队长和哥哥应该都已经醒来了吧？
        {
            role = 1006602,
            say = "story_801705_103"
        },
        -- 记得天气预报说过，今天是个阳光明媚的日子。
        {
            role = 1006602,
            say = "story_801705_104",
            state = "WEIXIAO"
        },
        -- 正值岛上鲜花盛开的时节，景色一定非常美丽。
        {
            role = 30003,
            say = "story_801705_105",
            sayRoleName = "story_role_name_0"
        },
        -- 呵呵……岛上的花海，无论多少次你都看不腻，还总喜欢抱着我一块去欣赏。
        {
            role = 1006602,
            say = "story_801705_106"
        },
        -- 结果有一次，你把我忘在了那里，直到傍晚才急匆匆地跑来找，在漫天的火烧云里带着我回家。
        {
            role = 1006602,
            say = "story_801705_107"
        },
        -- 这一次，你也是来接我的吗，洛琪娅？
        {
            role = 1006602,
            say = "story_801705_108"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30003,
                    state = "WEIXIAO",
                    fadePos = "right_4"
                },
                {
                    move = "right_1",
                    role = 30003,
                    time = 1
                },
                {
                    move = "left_1",
                    role = 1006602,
                    time = 0.5
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 要跟我走吗？
        {
            role = 30003,
            say = "story_801705_109",
            sayRoleName = "story_role_name_801703"
        },
        -- 事到如今，还问这种理所当然的事。
        {
            role = 1006602,
            say = "story_801705_110"
        },
        -- 少女向梦中的虚影伸出手去。
        {
            role = 0,
            say = "story_801705_111"
        },
        -- 像过去那样，带我回家吧。
        {
            role = 1006602,
            say = "story_801705_112",
            state = "HAIXIU"
        },
        -- …………
        {
            role = 30003,
            say = "story_801705_113",
            state = "KAIXIN"
        },
        -- 虚影握住少女的手，下一刻，却伸手将她往上一推。
        {
            role = 0,
            say = "story_801705_114",
            commends = {
                {
                    move = "center",
                    role = 30003,
                    time = 0.7
                },
                {
                    move = "left_up_2",
                    role = 1006602,
                    time = 1
                },
                {
                    fadeOut = 1,
                    role = 1006602
                },
                {
                    pauseBgm = true,
                    time = 0.5
                }
            }
        },
        -- 宛如一根浮萍往海面飘去，第七号睁大眼睛，不可思议地望着下方越来越远的虚影。
        {
            role = 0,
            say = "story_801705_115"
        },
        -- 洛琪娅……？
        {
            role = 1006602,
            say = "story_801705_116"
        },
        -- 要来迎接你的人不是我……
        {
            role = 30003,
            say = "story_801705_117",
            state = "WENROU"
        },
        -- 已经有能够接纳你的人了啊，小七。
        {
            role = 30003,
            say = "story_801705_118",
            state = "KAIXIN",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 30003
                },
                {
                    delay = 0.7
                },
                {
                    fadeIn = 0.5,
                    role = 1006602,
                    fadePos = "center",
                    state = "JINGYA"
                },
                {
                    bgm = "bgm_tomoshibi",
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        -- 少女若有所感地抬起头，我不知道那一刻她会想些什么，只知道她脸上的表情从惊讶转为微笑……
        {
            role = 0,
            say = "story_801705_119",
            commends = {
                {
                    role = 1006602,
                    state = "KAIXIN"
                }
            }
        },
        -- 看起来非常开心。
        {
            role = 0,
            say = "story_801705_120"
        },
        -- 不是让你逃走了吗，还回来做什么？
        {
            role = 1006602,
            say = "story_801705_121",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_10_1"
                }
            }
        },
        -- 因为我还没有向你道别
        -- 洛琪娅
        {
            menu = {
                {
                    jump = "Story_123",
                    text = "story_801705_122_A"
                },
                {
                    jump = "Story_123",
                    text = "story_801705_122_B"
                },
            }
        },
    },
    Story_123 = {
        -- 洛琪娅……
        {
            role = 1006602,
            say = "story_801705_123",
            state = "JINGYA",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_10_2"
                }
            }
        },
        -- 居然叫我……洛琪娅……
        {
            role = 1006602,
            say = "story_801705_124",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_10_3"
                }
            }
        },
        -- 是你叫我记住这个名字的
        -- 洛琪娅！
        {
            menu = {
                {
                    jump = "Story_126",
                    text = "story_801705_125_A"
                },
                {
                    jump = "Story_126",
                    text = "story_801705_125_B"
                },
            }
        },
    },
    Story_126 = {
        -- 嗯……嗯！你好好地记住了呢……
        {
            role = 1006602,
            say = "story_801705_126",
            sayRoleName = "role_name_10066",
            state = "SHANGXIN",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_10_4"
                }
            },
        },
        -- 队长，洛琪娅……在这里！
        {
            role = 1006602,
            say = "story_801705_127",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_10_5"
                }
            },
        },
        -- 在冰冷的深海中，我握住了洛琪娅的手。
        {
            role = 0,
            say = "story_801705_128"
        },
        {
            commends = {
                {
                    filter = "white",
                    layer = "forward",
                    time = 1
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 白天的短信发出后，另一头的弥宵终于在夜深时找到机会溜出家门，化身刃椿，跨海赶来这座小岛。
        {
            role = 0,
            say = "story_801705_129"
        },
        -- 虽然对我的请求感到愕然，但她还是同意带着我再度返回梦境，于渊隙中找到即将消逝的洛琪娅。
        {
            role = 0,
            say = "story_801705_130"
        },
        -- 然后，我们一起带着这名重新拥有名字的少女，再度返回现实。
        {
            role = 0,
            say = "story_801705_131",
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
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
                    time = 0
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1.5
                },
            }
        }
    },
}
