return {
    title = "story_801606_title",
    desc = "story_801606_desc",
    chapter_id = "801606",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    lan_set = {
        ["en"] = true,
        ["ko"] = true,
        ["cn"] = true,
        ["chs"] = true,
    },
    -- 总延时: 0.6000000000000001秒
    -- 场景资源
    -- 场景切换资源:
    --   - bg_amusement_part
    --   - bg_bedroom
    --   - bg_black
    --   - bg_game
    --   - cg_801606_1
    --   - cg_801606_2
    --   - cg_801606_3
    Phone = {
        -- 3000201:翡月
        -- 3000201：椿
        [3000101] = {
            name = "story_role_name_801604",
            sign = "",
            head = "starLink_head_3000101",
            bg = "starLink_bg_3000101",
            history = {
                "storyLink_801602_1"
            }
        },
        [3000201] = {
            name = "story_role_name_801602",
            sign = "story_801602_079_001",
            head = "starLink_head_3000201",
            bg = "starLink_bg_3000201",
            history = {
                "storyLink_801602_2"
            }
        },
    },
    Actors = {
        -- 旁白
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
        -- '椿'
        [50002] = {
            role_id = 10057,
            name = "story_role_name_801602",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -150, y = -60 }
        },
        -- '信标骑士'
        [50004] = {
            role_id = 50004,
            name = "story_role_name_801603",
            custom = "story_role_10057001",
            sex = 1,
            model = 1,
            scale = { x = 0.7, y = 0.7 },
            offset = { x = 0, y = 430 },
            custom_head = true
        },
        -- '艾拉'
        [10049] = {
            role_id = 10049,
            sex = 1,
            name = "story_role_name_doubt_10049",
            scale = { x = 1, y = 1 },
            offset = { x = -100, y = -120 }
        },
        -- '艾拉？'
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
            name = "story_role_name_doubt_10049",
            custom = "4th_role_10049X",
            sex = 1,
            scale = { x = 1.5, y = 1.5 },
            offset = { x = -100, y = -220 }
        },
        -- 藤原彩
        [3001502] = {
            role_id = 1004102,
            name = "story_role_name_801011",
            sex = 1,
            scale = { x = 1.05, y = 1.05 },
            offset = { x = 0, y = 0 },
            custom = "npc_10041_3",
            custom_head = true
        },
        -- '？？？'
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
                    scene = "bg_game",
                    transition = "blur",
                    time = 2,
                },
                {
                    bgm = "bgm_neao",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        -- 霓虹灯管散发着淫靡的紫色荧光，街机台的屏幕上跳跃着像素动画，角落里的模特假人用沉寂的目光看着我。
        {
            role = 0,
            say = "story_801606_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
                {
                    skipTo = "Story_SkipTo"
                }
            }
        },
        -- 根据资料库描述，这里就是Lv霓虹商厦无疑。我的唇上还残留着那丝幻羽般的触感，然而椿却并不在眼前。
        {
            role = 0,
            say = "story_801606_002"
        },
        -- 幸运的是，附近的墙上粘贴有Wi-Fi标志，意味着此处可以进行网络通讯。
        {
            role = 0,
            say = "story_801606_003"
        },
        -- 正当我准备用手机与椿联络时，肩膀忽然被谁拍了一下，意想不到的面孔出现在我转身的刹那——
        {
            role = 0,
            say = "story_801606_004"
        },
        {
            commends = {
                {
                    role = 10049,
                    fadeIn = 0,
                    fadePos = "center_down"

                },
                {
                    role = 10049,
                    time = 0.3,
                    move = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        -- Hello 队长！又见面啦！刚刚在找谁？我猜一定不是在找我对吧？
        {
            role = 10049,
            say = "story_801606_005",
            state = "KAIXIN",
            roleVoice = "7009"
        },
        -- 怎么了，没想到会在这里遇见我？嘻嘻~这可是个好地方啊！艾拉我从小就最喜欢格斗游戏了！
        {
            role = 10049,
            say = "story_801606_006",
            state = "WEIXIAO",
        },
        -- 对我来说，这里就像天堂一样！数不尽的街机，没有大人管辖的娱乐时间，想玩多久就玩多久。
        {
            role = 10049,
            say = "story_801606_007",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10049_17"
        },
        {
            commends = {
                {
                    role = 10049,
                    action = "jump",
                    time = 0.2,
                    count = 1
                },
                {
                    delay = 0.2
                },
                {
                    role = 10049,
                    action = "jump",
                    time = 0.2,
                    count = 1,
                    state = "KAIXIN"
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 哎哎哎！这不是《三截龙》吗！它可是对我格斗幻想的启蒙啊！可惜的是我从来没有玩通关过。
        {
            role = 10049,
            say = "story_801606_008",
            roleVoice = "7006"
        },
        -- 队长，要不要趁此机会，试试和艾拉我一起在这里把它挑战通关啊？
        {
            role = 10049,
            say = "story_801606_009",
            roleVoice = "storyVoice_10049_9"
        },
        -- 你不是艾拉吧
        -- 演得不像
        {
            menu = {
                {
                    jump = "Story_011",
                    text = "story_801606_010_001"
                },
                {
                    jump = "Story_011",
                    text = "story_801606_010_002"
                },
            }
        },
    },
    Story_011 = {
        -- 哎……明明在摩天轮上的时候你都没发现。对一名演员说她演得不像可是很失礼的行为哦。
        {
            role = 10049,
            say = "story_801606_011",
            state = "normal",
            roleVoice = "storyVoice_10049_10",
            sayRoleName = "story_role_name_doubt_10049"
        },
        {
            commends = {
                {
                    role = 10049,
                    action = "jump",
                    time = 0.2,
                    count = 1
                },
                {
                    delay = 0.3
                },
            }
        },
        -- 喂，队长，告诉我是哪里做得不对吧？说不定下次就能演得更像了！
        {
            role = 10049,
            say = "story_801606_012",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10049_19"
        },
        -- 为什么要告诉你？
        -- 漏洞太多了，比如……
        {
            menu = {
                {
                    jump = "Story_013_A",
                    text = "story_801606_013_A_001"
                },
                {
                    jump = "Story_013_B",
                    text = "story_801606_013_B_001"
                },
            }
        },
    },
    Story_013_A = {
        -- 因为被我愚弄而生气了吗，还是怕我改正后，下次你就认不出来了？
        {
            role = 10049,
            say = "story_801606_013_A_002",
            roleVoice = "7005"
        },
        -- 真是小心眼呢队长~
        {
            role = 10049,
            say = "story_801606_013_A_003"
        },
        {
            jump = "Story_014"
        },
    },
    Story_013_B = {
        -- 句尾没有“~☆”
        {
            menu = {
                {
                    jump = "Story_013_B_A",
                    text = "story_801606_013_B_002_A_001"
                },
            }
        },
    },
    Story_013_B_A = {
        -- 那是什么？等等，你是说你能看到两个奇怪的符号？真令人吃惊……不，该说是莫名其妙吗？
        {
            role = 10049,
            say = "story_801606_013_B_002_A_002",
            state = "JINGYA",
            roleVoice = "7008"
        },
        -- 还有呢还有呢？
        {
            role = 10049,
            say = "story_801606_013_B_002_A_003",
            state = "SHENGQI"
        },
        -- 你好像把“功夫”和“格斗”混淆了
        {
            menu = {
                {
                    jump = "Story_013_B_B",
                    text = "story_801606_013_B_002_B_001"
                },
            }
        },
    },
    Story_013_B_B = {
        -- 哎？Kung……Fu？看起来都是拳脚搏击，原来不是一个意思吗？
        {
            role = 10049,
            say = "story_801606_013_B_002_B_002",
            state = "WUNAI",
            roleVoice = "storyVoice_10049_10"
        },
        -- 人类的文化还真是深奥！还有吗队长？
        {
            role = 10049,
            say = "story_801606_013_B_002_B_003",
            state = "WEIXIAO"
        },
        -- 艾拉最喜欢的不是格斗游戏
        {
            menu = {
                {
                    jump = "Story_013_B_C",
                    text = "story_801606_013_B_002_C_001"
                },
            }
        },
    },
    Story_013_B_C = {
        -- 啊，那个其实是我喜欢的啦，有个女孩子带我一起玩过哦，不过没能通关倒是真的。
        {
            role = 10049,
            say = "story_801606_013_B_002_C_002"
        },
        -- 还有没有其他被我弄错了的呢？
        {
            role = 10049,
            say = "story_801606_013_B_002_C_003",
            state = "KAIXIN"
        },
        {
            jump = "Story_014"
        }
    },
    Story_014 = {
        -- 你的目的是什么？为什么要做这些事？
        {
            menu = {
                {
                    jump = "Story_015",
                    text = "story_801606_014"
                },
            }
        },
    },
    Story_015 = {
        -- 是问我为什么假扮艾拉，把你从摩天轮上推下去，然后又在这里等你？
        {
            role = 10049,
            say = "story_801606_015",
            state = "WEIXIAO"
        },
        -- 是为了带你回家哦！
        {
            role = 10049,
            say = "story_801606_016",
            state = "KAIXIN"
        },
        -- 队长，这个地方，可是被称为“有来无回之处”呢。掉落到这里来的人，至今没有一个能成功回去的。
        {
            role = 10049,
            say = "story_801606_017",
            state = "WEIXIAO",
        },
        -- 反倒是有不少人在绝望中胡乱切出，一不小心就“出去”了。
        {
            role = 10049,
            say = "story_801606_018"
        },
        -- 你也想看看地下室之外究竟有什么吗？是虚无、黑暗还是某种不可名状的恐怖？
        {
            role = 10049,
            say = "story_801606_019",
            state = "KAIXIN"
        },
        -- 一旦掉入虚空，别说返回现实，就连回到这个可以肆意玩街机游戏的层级都会变成无法实现的奢望啊！
        {
            role = 10049,
            say = "story_801606_020",
            staet = "AI"
        },
        -- 为了避免那种事情发生，让队长能够离开地下室，安全地回到现实，艾拉我就来啦！
        {
            role = 10049,
            say = "story_801606_021",
            state = "HAIXIU",
            roleVoice = "storyVoice_10049_17"
        },
        -- 我不相信你
        -- 你没有回答我的问题
        {
            menu = {
                {
                    jump = "Story_023",
                    text = "story_801606_022_001"
                },
                {
                    jump = "Story_023",
                    text = "story_801606_022_002"
                },
            }
        },
    },
    Story_023 = {
        -- 还记得吗，队长，我对你说过：我说的都是真话，我们是不会说谎的。
        {
            role = 10049,
            say = "story_801606_023",
            state = "KAIXIN"
        },
        -- 我们只能选择说或者不说，而不能选择说真话还是假话。如果你的问题我没有回答，那就意味着我不想说。
        {
            role = 10049,
            say = "story_801606_024"
        },
        -- 不要得寸进尺。
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 10049
                },
                {
                    fadeIn = 0,
                    fadePos = "center",
                    role = 1004966
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            role = 1004966,
            say = "story_801606_025",
            commends = {
                {
                    bgm = "amb_heart_slow",
                    time = 1
                }
            }
        },
        -- 我听见呼吸结冰的声音，那只不过是一种错觉，但从少女眼中迸射出的寒意，却令我不由心惊。
        {
            role = 0,
            say = "story_801606_026"
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 1004966
                },
                {
                    fadeIn = 0,
                    fadePos = "center",
                    role = 10049
                },
                {
                    delay = 0.1
                }
            }
        },
        -- 嘛，总之，队长的利用价值已经没有了，继续让你待在十三号身边反而会给我的计划带来麻烦。
        {
            role = 10049,
            say = "story_801606_027",
            state = "WEIXIAO"
        },
        -- 虽然直接让你“消失”更加方便，但不知为何总觉得有些不安呢……
        {
            role = 10049,
            say = "story_801606_028",
            commends = {
                {
                    pauseBgm = true,
                    time = 0
                }
            }
        },
        -- 是因为你身上沾染了某种强大存在的气味吗？闻起来就像狐狸一样。
        {
            role = 10049,
            say = "story_801606_029",
            state = "KAIXIN"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10049
                },
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 1.0,
                    roleOut = true
                },
                {
                    delay = 1.3
                },
                {
                    scene = "bg_bedroom",
                    transition = "blur",
                    time = 1,
                    roleOut = true
                },
                {
                    role = 3001502,
                    fadeIn = 1,
                    fadePos = "center"
                },
                {
                    filter = "filter_memories",
                    layer = "forward",
                    time = 1,
                },
                {
                    delay = 1.5
                }
            }
        },
        -- 她说的是藤原彩，那只从上古时代轮回重生的九尾妖狐，因狐嫁女仪式与我结下了不可断绝的契约。
        {
            role = 0,
            say = "story_801606_030"
        },
        -- 但假艾拉想错了，藤原彩并不会因此保护我，相反，她也许巴不得我早死几次，好早早解除契约。
        {
            role = 0,
            say = "story_801606_031"
        },
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 1.0,
                    roleOut = true
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    scene = "bg_game",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 1.5
                },
                {
                    role = 10049,
                    fadeIn = 0.3,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            jump = "Story_032_menu"
        }
    },
    Story_032_menu = {
        -- 那个“强大存在”可能并不会在乎我的死活
        -- 你不会想被她惦记上的
        {
            menu = {
                {
                    jump = "Story_032_A",
                    text = "story_801606_032_A_001",
                    lockPlotId4Anniv = 4
                },
                {
                    jump = "Story_032_B",
                    text = "story_801606_032_B_001"
                },
            }
        },
    },
    Story_032_A = {
        -- 哎？真的吗？太好了！
        {
            role = 10049,
            say = "story_801606_032_A_002",
            state = "KAIXIN",
            roleVoice = "storyVoice_10049_7"
        },
        -- 那就请你去死好了~
        {
            role = 10049,
            say = "story_801606_032_A_003",
            state = "WEIXIAO"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    filter = "filter_blood",
                    layer = "forward",
                    time = 0.5
                },
                {
                    soundEffect = "se_blood"
                },
                {
                    delay = 1
                },
                {
                    fadeOut = 0.3,
                    role = 10049
                },
                {
                    scene = "bg_black",
                    time = 2,
                    transition = "blur"
                },
                {
                    delay = 2.3
                }
            }
        },
        -- 一瞬间，胸前渗入阴森的寒意，奇怪的是并没有传来什么疼痛，反而在身前晕开了一大股黏湿的暖意。
        {
            role = 0,
            say = "story_801606_032_A_004"
        },
        -- 我低下头去，胸前赫然一个大洞在往外喷涌着猩红的血泉，黑暗迅速袭来。
        {
            role = 0,
            say = "story_801606_032_A_005"
        },
        -- 最后印刻在我眼中的，是假艾拉那欣然的微笑。
        {
            role = 0,
            say = "story_801606_032_A_006"
        },
        {
            jump = "Story_end_4"
        }
        -- todo：END
        -- 死于
    },
    Story_end_4 = {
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
                    filter=  "",
                    time = 1.5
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
                },
                {
                    scene = "cg_4th_end_4_jp",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_terror",
                    time = 2
                },
            }
        },
        {
            commends = {
                {
                    delay = 3,
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 3
                },
                {
                    pauseBgm = true,
                    time = 3
                },
                {
                    delay = 3
                }
            }
        }
    },
    Story_032_B = {
        -- 虽然很好奇那个“她”究竟是什么，但我毕竟还有自己的使命要完成。
        {
            role = 10049,
            say = "story_801606_032_B_002",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10049_13",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    skipTo = "Story_SkipTo2"
                }
            }
        },
        -- 到时候就会知道了。
        {
            role = 10049,
            say = "story_801606_032_B_003"
        },
        {
            jump = "Story_033"
        },
    },
    Story_033 = {
        -- 那么就拜托队长跟我来啦，这就把你送回去！
        {
            role = 10049,
            say = "story_801606_033"
        },
        -- 等等
        -- 椿呢？
        {
            menu = {
                {
                    jump = "Story_035",
                    text = "story_801606_034_001"
                },
                {
                    jump = "Story_035",
                    text = "story_801606_034_002"
                },
            }
        },
    },
    Story_035 = {
        -- “椿”？那是什么，一个人名？
        {
            role = 10049,
            say = "story_801606_035",
            state = "JINGYA",
            roleVoice = "7008"
        },
        -- 噢！你是说十三号吧？那个和你一起的女孩！
        {
            role = 10049,
            say = "story_801606_036",
            state = "KAIXIN",
            roleVoice = "storyVoice_10049_10"
        },
        -- …………
        -- …………
        {
            role = 10049,
            say = "story_801606_037",
            state = "WEIXIAO"
        },
        -- 我们走吧！这边这边！
        {
            role = 10049,
            say = "story_801606_038",
            state = "KAIXIN",
            roleVoice = "storyVoice_10049_17"
        },
        -- 不说意味着不想说
        -- 所以你的目标其实是她？
        {
            menu = {
                {
                    jump = "Story_040",
                    text = "story_801606_039_001"
                },
                {
                    jump = "Story_040",
                    text = "story_801606_039_002"
                },
            }
        },
    },
    Story_040 = {
        -- 唉……所以呢？你不会想去找她吧，说什么“她不走我也不走”，或者“你不准伤害她”之类的？
        {
            role = 10049,
            say = "story_801606_040",
            state = "WUNAI",
            roleVoice = "7007"
        },
        -- 拜托，千万别说那些台词。很无聊的。
        {
            role = 10049,
            say = "story_801606_041",
            state = "AI"
        },
        -- 你们是什么关系
        -- 和她有仇？
        {
            menu = {
                {
                    jump = "Story_043",
                    text = "story_801606_042_001"
                },
                {
                    jump = "Story_043",
                    text = "story_801606_042_002"
                },
            }
        },
    },
    Story_043 = {
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 10049
                },
                {
                    fadeIn = 0,
                    fadePos = "center",
                    role = 1004966
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.1
                }
            }
        },
        -- ……再多说一句话，我就把你舌头拔了折断四肢扔回去。
        {
            role = 1004966,
            say = "story_801606_043",
        },
        -- 反正你只要活着就没问题吧，队长？
        {
            role = 1004966,
            say = "story_801606_044"
        },
        {
            jump = "Story_045"
        }
    },
    Story_045 = {
        -- 她没开玩笑，我能感觉到她的耐心已然耗光，现在我该怎么办？
        {
            role = 0,
            say = "story_801606_045"
        },
        -- （听从她的指示）
        -- （暗中与椿进行联络）
        {
            menu = {
                {
                    jump = "Story_046_A",
                    text = "story_801606_046_A_001",
                    lockPlotId4Anniv = 5
                },
                {
                    jump = "Story_046_B",
                    text = "story_801606_046_B_001",
                },
            }
        },
    },
    Story_046_A = {
        -- 我点点头，不再说话。
        {
            role = 0,
            say = "story_801606_046_A_002",
            commends = {
                {
                    bgm = "bgm_neao",
                    time = 2
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 1004966
                },
                {
                    fadeIn = 0,
                    fadePos = "center",
                    role = 10049
                },
                {
                    delay = 0.1
                }
            }
        },
        -- 这才对嘛，来这边。
        {
            role = 10049,
            say = "story_801606_046_A_003",
            state = "KAIXIN"
        },
        -- 走过长廊后，假艾拉将一枚游戏币投入某台街机，在噼里啪啦地输入一串作弊码后，伸手拽住了我的胳膊。
        {
            role = 0,
            say = "story_801606_046_A_004"
        },
        -- 下次再见时，我们就将在暗域中心意相通了，我会期待那一刻的到来！
        {
            role = 10049,
            say = "story_801606_046_A_005"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 0.5,
                },
            }
        },
        -- 随着她将猛地我推向街机屏幕，天旋地转的失重感将我席卷，当我再度睁开眼时……
        {
            role = 0,
            say = "story_801606_046_A_006"
        },
        {
            commends = {
                {
                    scene = "bg_amusement_part_night",
                    transition = "normal",
                    time = 0.0,
                    roleOut = true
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
        -- 我已经回到了现实中。
        {
            role = 0,
            say = "story_801606_046_A_007"
        },
        -- todo：END
        {
            jump = "Story_end_5"
        }
    },
    Story_end_5 = {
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
                },
                {
                    filter = "",
                    time = 0
                },
                {
                    scene = "cg_4th_end_5_jp",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_story_sad",
                    time = 2
                },
            }
        },
        {
            commends = {
                {
                    delay = 3,
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 3
                },
                {
                    pauseBgm = true,
                    time = 3
                },
                {
                    delay = 3
                }
            }
        }
    },
    Story_046_B = {
        -- 我点点头，不再说话。
        {
            role = 0,
            say = "story_801606_046_B_002",
            commends = {
                {
                    bgm = "bgm_neao",
                    time = 2
                },
                {
                    uiDisplay = true
                },
                {
                    skipTo = "Story_SkipTo3"
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 1004966
                },
                {
                    fadeIn = 0,
                    fadePos = "center",
                    role = 10049
                },
                {
                    delay = 0.1
                }
            }
        },
        -- 这才对嘛，来这边。
        {
            role = 10049,
            say = "story_801606_046_B_003"
        },
        -- 趁艾拉转头带路时，我取出手机开始向椿发送信息。
        {
            role = 0,
            say = "story_801606_046_B_004"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10049
                },
                {
                    delay = 0.5
                },
                {
                    phoneActive = true,
                    phoneClose = true,
                    phoneView = "ChatPage",
                    accountID = 3000201,
                    link = "storyLink_801606_1"
                },
                {
                    phoneOffset = {x = 0, y = -0}
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 18
                }
            }
        },
        {
            commends = {
                {
                    phoneActive = false
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10049,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 此刻，假艾拉正将一枚游戏币投入某台街机，在噼里啪啦地输入一串作弊码后，伸手拽住了我的胳膊。
        {
            role = 0,
            say = "story_801606_046_B_013"
        },
        {
            jump = "Story_046_B_14_menu"
        }
    },
    Story_046_B_14_menu = {
        -- 下次再见时，我们就将在暗域中心意相通了，我会期待那一刻的到来！
        {
            role = 10049,
            say = "story_801606_046_B_014",
            state = "KAIXIN"
        },
        -- （先想想怎么做）
        -- 等等！
        {
            menu = {
                {
                    jump = "Story_046_B_015_A",
                    text = "story_801606_046_B_015_A_001",
                    lockPlotId4Anniv = 5
                },
                {
                    jump = "Story_046_B_015_B",
                    text = "story_801606_046_B_015_B_001",

                },
            }
        },
    },
    Story_046_B_015_A = {
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 0.5,
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 随着她将猛地我推向街机屏幕，天旋地转的失重感将我席卷，当我再度睁开眼时……
        {
            role = 0,
            say = "story_801606_046_B_015_A_002"
        },
        {
            commends = {
                {
                    scene = "bg_amusement_part_night",
                    transition = "normal",
                    time = 0.0,
                    roleOut = true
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
        -- 我已经回到了现实中。
        {
            role = 0,
            say = "story_801606_046_B_015_A_003"
        },
        {
            jump = "Story_end_5"
        }
    },
    Story_046_B_015_B = {
        -- 诶？
        {
            role = 10049,
            say = "story_801606_046_B_015_B_002",
            state = "JINGYA",
            roleVoice = "7008",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    skipTo = ""
                }
            }
        },
        {
            jump = "Story_047"
        },
    },
    Story_047 = {
        -- 你刚才说想通关《三截龙》？
        -- （尝试攻击她）
        {
            menu = {
                {
                    jump = "Story_047_A",
                    text = "story_801606_047_A_001"
                },
                {
                    jump = "Story_047_B",
                    text = "story_801606_047_B_001"
                },
            }
        },
    },
    Story_047_A = {
        -- 怎么突然提起这个？我是很想通关这游戏，看看结局到底是什么啦。
        {
            role = 10049,
            say = "story_801606_047_A_002",
            state = "JINGYA"
        },
        -- 可是我一个人连丛林那关都打不过去，练了好久都不行，再后来连有这款游戏的街机店都找不到了。
        {
            role = 10049,
            say = "story_801606_047_A_003",
            state = "WUNAI",
            roleVoice = "7007"
        },
        -- 要不要和我一起试试？
        -- 说不定只能在这里玩到了
        {
            menu = {
                {
                    jump = "Story_047_A_005",
                    text = "story_801606_047_A_004_001"
                },
                {
                    jump = "Story_047_A_005",
                    text = "story_801606_047_A_004_002"
                },
            }
        },
    },
    Story_047_A_005 = {
        {
            commends = {
                {
                    role = 10049,
                    action = "jump",
                    time = 0.2,
                    count = 1
                },
                {
                    delay = 0.2
                },
                {
                    role = 10049,
                    action = "jump",
                    time = 0.2,
                    count = 1,
                },
                {
                    role = 10049,
                    state = "KAIXIN"
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 好呀好呀！刚好手里还剩两枚游戏币，我这就去找台街机——
        {
            role = 10049,
            say = "story_801606_047_A_005",
            roleVoice = "7004"
        },
        -- 不对劲，偏偏在这种时候说要和我一起玩游戏，队长，你该不是在拖延时间吧？
        {
            role = 10049,
            say = "story_801606_047_A_006",
            state = "SHENGQI"
        },
        -- 我也很想玩
        -- 错过的话说不定没机会了
        {
            menu = {
                {
                    jump = "Story_047_A_007",
                    text = "story_801606_047_A_007_001"
                },
                {
                    jump = "Story_047_A_007",
                    text = "story_801606_047_A_007_002"
                },
            }
        },
    },
    Story_047_A_007 = {
        -- 唔唔唔唔……
        {
            role = 10049,
            say = "story_801606_047_A_008",
        },
        -- 那就一起玩吧！
        {
            role = 10049,
            say = "story_801606_047_A_009",
            state = "KAIXIN",
            roleVoice = "storyVoice_10049_17"
        },
        -- ——你觉得我会这么说？不行哦，人类可是心口不一的生物，我是不会上当的。
        {
            role = 10049,
            say = "story_801606_047_A_010",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10049_3"
        },
        -- 别挣扎啦，蔚星上肯定还有哪里能玩到这款游戏的，等你通关后，我直接读取你的记忆就当也通关过啦。
        {
            role = 10049,
            say = "story_801606_047_A_011"
        },
        -- 那么……
        {
            role = 10049,
            say = "story_801606_047_A_012"
        },
        -- 假艾拉再一次向我伸出手来，此刻任何言语都已无济于事，剩下的选择只有——
        {
            role = 0,
            say = "story_801606_047_A_013"
        },
        -- （尝试攻击她）
        {
            menu = {
                {
                    jump = "Story_047_B",
                    text = "story_801606_047_B_001"
                },
            }
        },
    },
    Story_047_B = {
        -- 虽然真实的艾拉精通搏击技巧，但眼前的假货看起来只是个痴迷于电子游戏的宅女。
        {
            role = 0,
            say = "story_801606_048"
        },
        -- 凭借我的体格，制服她也许并不困难……至少，能够拖延一分钟。
        {
            role = 0,
            say = "story_801606_049"
        },
        -- 这么想着的我，以迅雷不及掩耳之势将拳头挥了出去——
        {
            role = 0,
            say = "story_801606_050"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    soundEffect = "se_hit"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count= 10
                },
                {
                    role = 10049,
                    state = "JINGYA"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- ……诶？
        {
            role = 10049,
            say = "story_801606_051",
            roleVoice = "7008"
        },
        -- 我的拳头停留在假艾拉的脸上，像是击中了一块坚硬的岩石。她露出惊讶的表情，随后笑了起来。
        {
            role = 0,
            say = "story_801606_052"
        },
        -- 队长是在……攻击我吗？
        {
            role = 10049,
            say = "story_801606_053"
        },
        -- 真是可爱呢！绵绵的拳头，就像小婴儿一样，是没吃饭吗？
        {
            role = 10049,
            say = "story_801606_054",
            state = "KAIXIN",
            roleVoice = "storyVoice_10049_13"
        },
        -- 要不要再试一次？带上武器也行！
        {
            role = 10049,
            say = "story_801606_055"
        },
        -- 看啊，这里有根棒球棍，拿着拿着，对着头，用力来一棍子！
        {
            role = 10049,
            say = "story_801606_056"
        },
        -- 不知道怎么挥棍吗？双手握住高高举起，准备蓄力，腰肢和身躯一定要绷直，然后就这么嘭地一下——
        {
            role = 10049,
            say = "story_801606_057"
        },
        {
            commends = {
                {
                    soundEffect = "se_sword_1"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count= 10
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 我的双手被震得发麻，光滑的金属球棍上产生了一道明显的凹陷，假艾拉的笑容停滞了一秒。
        {
            role = 0,
            say = "story_801606_058",
        },
        -- 哈哈，这就结束了？不是吧……
        {
            role = 10049,
            say = "story_801606_059",
            state = "WUNAI"
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 10049
                },
                {
                    fadeIn = 0,
                    fadePos = "center",
                    role = 1004966
                },
                {
                    delay = 0.1
                }
            }
        },
        -- 我不是让你用点力吗人类！！！
        {
            role = 1004966,
            say = "story_801606_060",
            commends = {
                {
                    cameraShake = true,
                    time  = 0.3,
                    count = 10
                }
            }
        },
        -- 如你所愿。
        {
            role = 50004,
            say = "story_801606_061",
            sayRoleName = "story_role_name_0"
        },
        -- 诶？
        {
            role = 1004966,
            say = "story_801606_062"
        },
        -- todo：打击音效
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    bgm = "bgm_heroRider",
                    time = 2
                },
                {
                    scene = "cg_801606_001",
                    transition = "blur",
                    time = 0.3,
                    roleOut = true
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 刹那之间，刮痛脸颊的狂风沿着我的发丝擦过，金属曲面在我眼前反射出锐利的冷光。
        {
            role = 0,
            say = "story_801606_063"
        },
        -- 那是一记从我身后挥出的钢甲铁拳，宛如攻城锤般命中假艾拉癫狂的笑脸，快得令人来不及反应。
        {
            role = 0,
            say = "story_801606_064"
        },
        -- 随后，巨力倾泻而出，假艾拉的身躯腾空飞起，在掠过与出膛炮弹相同的笔直轨迹后，砸入一排游戏街机中。
        {
            role = 0,
            say = "story_801606_065"
        },
        -- 这一拳够用力了吗，暗俑？
        {
            role = 50004,
            say = "story_801606_066"
        },
        -- 啊哈哈……有点……用力过头了……
        {
            role = 1004966,
            say = "story_801606_067"
        },
        -- 我好像听到了信标破裂的声响……你是想杀了我吗？
        {
            role = 1004966,
            say = "story_801606_068"
        },
        -- 十三号。
        {
            role = 1004966,
            say = "story_801606_069"
        },
        -- 我不是“十三号”，听好了——
        {
            role = 50004,
            say = "story_801606_070",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801606_1"
                }
            }
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 1,
                    layer = "forward"
                },
                {
                    delay = 1.3
                },
                {
                    saydisplay = false
                },
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 0,
                    roleOut = true
                },
                {
                    role = 50004,
                    fadeIn = 0,
                    fadePos = "center"
                },
                {
                    shot = {
                        {
                            path = {156},
                            type = "curve",
                            time = 0,
                            focal = 1.8
                        },
                    }
                },
                {
                    delay = 0.2
                },
            }
        },
        -- 守护界限、执掌平衡！
        {
            role = 50004,
            say = "story_801606_071",
            commends = {
                {
                    filter = "",
                    time = 0.5
                },
                {
                    shot = {
                        {
                            path = {57},
                            type = "curve",
                            time = 3.5,
                            focal = 1.8
                        }
                    }
                },
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801606_2"
                },
                {
                    delay = 3.5
                }
            }
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 1,
                    layer = "forward"
                },
                {
                    delay = 1.3
                },
                {
                    shot = {
                        {
                            path = {60},
                            type = "curve",
                            time = 0,
                            focal = 1.8
                        },
                    }
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 光与暗的善恶由我来裁决！
        {
            role = 50004,
            say = "story_801606_072",
            commends = {
                {
                    filter = "",
                    time = 0.5
                },
                {
                    shot = {
                        {
                            path = {159},
                            type = "curve",
                            time = 5.5,
                            focal = 1.8
                        }
                    }
                },
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801606_3"
                },
                {
                    delay = 5.5
                }
            }
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 1,
                    layer = "forward"
                },
                {
                    delay = 1.3
                },
                {
                    shot = {
                        {
                            path = {130},
                            type = "curve",
                            time = 0,
                            focal = 1.8
                        },
                    }
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 信标骑士刃椿！
        {
            role = 50004,
            say = "story_801606_073",
            sayRoleName = "story_role_name_801603",
            commends = {
                {
                    filter = "",
                    time = 0.5
                },
                {
                    shot = {
                        {
                            path = {86},
                            type = "curve",
                            time = 1.6,
                            focal = 1.8
                        }
                    }
                },
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801606_4"
                },
                {
                    delay = 1.6
                }
            }
        },
        -- 参上！
        {
            role = 50004,
            say = "story_801606_074",
            commends = {
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            time = 0.5,
                            focal = 1
                        }
                    }
                },
                {
                    scene = "bg_game",
                    time = 0.5,
                    transition = "blur",
                    roleOut = false
                },
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801606_5"
                }
            }
        },
        -- …………
        -- …………
        {
            role = 1004966,
            say = "story_801606_075"
        },
        -- ……
        -- ……………………
        {
            menu = {
                {
                    jump = "Story_075",
                    text = "story_801606_076_001"
                },
                {
                    jump = "Story_075",
                    text = "story_801606_076_002"
                },
            }
        },
    },
    Story_075 = {
        -- 哼，看来是被震慑住了呢。
        {
            role = 50004,
            say = "story_801606_075_003",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-23"
                }
            }
        },
        {
            commends = {
                {
                    role = 1004966,
                    fadeIn = 0,
                    fadePos = "right_down_1",
                    state = "KAIXIN"
                },
                {
                    role = 1004966,
                    time = 0.5,
                    move = "right_1"
                },
                {
                    role = 50004,
                    time = 0.5,
                    move = "left_1"

                },
                {
                    delay = 0.7
                }
            }
        },
        -- 哈……哈哈……哈哈哈哈！你那是哪门子清晨档节目里学来的中二台词啊？太好笑了哈哈哈哈！
        {
            role = 1004966,
            say = "story_801606_076",
            commends = {
                {
                    role = 10049,
                    roleVoice = "storyVoice_10049_14"
                }
            }
        },
        -- 什么？中……不，身为暗俑的你才是根本无法理解，这种疾驰于黑夜街道中的假面英雄的浪漫！
        {
            role = 50004,
            say = "story_801606_077",
        },
        -- 更何况，你大错特错了！这可不是什么清晨档，而是每周日晚上黄金档播放的热门节目！
        {
            role = 50004,
            say = "story_801606_078"
        },
        -- 很受欢迎的！论坛里都这么说！
        {
            role = 50004,
            say = "story_801606_079",
        },
        -- 听起来有种在为自己辩解的意味呢。
        {
            role = 0,
            say = "story_801606_080"
        },
        -- 对吧%s！
        {
            role = 50004,
            say = "story_801606_081",
            nameInject = true
        },
        -- 哎？
        -- 问我吗？
        {
            menu = {
                {
                    jump = "Story_082",
                    text = "story_801606_082_001"
                },
                {
                    jump = "Story_082",
                    text = "story_801606_082_002"
                },
            }
        },
    },
    Story_082 = {
        {
            commends = {
                {
                    role = 50004,
                    action = "shake",
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 啊……不是，喊……喊错了！
        {
            role = 50004,
            say = "story_801606_083",
            commends = {
                {
                    role = 10057,
                    roleVoice = "7006"
                }
            }
        },
        -- 你是谁来着？
        {
            role = 50004,
            say = "story_801606_084"
        },
        -- ……
        -- 呃……
        {
            menu = {
                {
                    jump = "Story_085",
                    text = "story_801606_085_001"
                },
                {
                    jump = "Story_085",
                    text = "story_801606_085_002"
                },
            }
        },
    },
    Story_085 = {
        -- 你俩别在那调情了好么？
        {
            role = 1004966,
            say = "story_801606_086",
        },
        -- 调——
        {
            role = 50004,
            say = "story_801606_087",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-21"
                }
            }
        },
        -- 而且，横刀夺爱算什么？明明队长都说要和我一块回去……喔，原来你拖延时间就是为了这个。
        {
            role = 1004966,
            say = "story_801606_088"
        },
        -- 和我在一起的时候，心里却想着别的女人？我好难过啊，队长。
        {
            role = 1004966,
            say = "story_801606_089",
        },
        -- 别说谎了，暗俑根本就没有心。你们不过是在暗域的支配下模仿着人类行为的工蚁罢了，可悲的工具。
        {
            role = 50004,
            say = "story_801606_090"
        },
        -- 你不懂，因为你没有体会过心意相通的感觉。
        {
            role = 1004966,
            say = "story_801606_091",
        },
        -- 在暗域中，个体即集合，集合即个体，我们有着一致的思想理念，高效的沟通方式，没有上下之分。
        {
            role = 1004966,
            say = "story_801606_092"
        },
        -- 而你们人类，思想隔着言语、情感被外界误导，两个人无法达成共识，三个人就能党同伐异。
        {
            role = 1004966,
            say = "story_801606_093"
        },
        -- 猜忌、嫌隙、怀疑、隔阂，就连此刻离你最近的人你都无法信任，把自己缩进铁罐头里才安心，真可怜啊。
        {
            role = 1004966,
            say = "story_801606_094",
        },
        -- 才不是那回事！我这么做是因为……因为……
        {
            role = 50004,
            say = "story_801606_095"
        },
        -- 观念不同
        -- 没必要把你们的想法强加给我们
        {
            menu = {
                {
                    jump = "Story_097",
                    text = "story_801606_096_001"
                },
                {
                    jump = "Story_097",
                    text = "story_801606_096_002"
                },
            }
        },
    },
    Story_097 = {
        -- 哎……
        {
            role = 50004,
            say = "story_801606_097",
            commends = {
                {
                    role = 10057,
                    roleVoice = "7007"
                }
            }
        },
        -- 呵……
        {
            role = 1004966,
            say = "story_801606_098",
        },
        -- 从两人的对话中，我大致理解了此刻的状况。
        {
            role = 0,
            say = "story_801606_099"
        },
        -- 假艾拉，即暗俑，正在计划着某件事，企图让人类接受一个叫作“暗域”的东西。
        {
            role = 0,
            say = "story_801606_100"
        },
        -- 信标骑士目的虽然不明，但很可能是阻碍暗俑实现计划的对象。暗俑对我所做的一切，都是为了针对她。
        {
            role = 0,
            say = "story_801606_101"
        },
        -- ……%s说得没错。
        {
            role = 50004,
            say = "story_801606_102",
            nameInject = true
        },
        -- 归根结底，我们是不同的生命形式，来自宇宙的两端。我们不需要互相理解，但我们本可以互不干涉。
        {
            role = 50004,
            say = "story_801606_103"
        },
        -- 如果你们执意入侵，我，信标骑士刃椿，将如对待白蚁一般，把你们全部驱逐！
        {
            role = 50004,
            say = "story_801606_104"
        },
        -- 看来不得不在这里打一架了，既然如此……
        {
            role = 1004966,
            say = "story_801606_105"
        },
        -- 哎？！那是什么！！！
        {
            role = 1004966,
            say = "story_801606_106",
        },
        -- 我和信标骑士同时回头，望向假艾拉所指的方向——
        {
            role = 0,
            say = "story_801606_107"
        },
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 1.0,
                    roleOut = true
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 该说是什么也没有吗？依然是旖旎的霓虹灯、死寂的走廊、整齐的街机和错乱的假人，我没看出什么异常。
        {
            role = 0,
            say = "story_801606_108"
        },
        -- 哪里有什么——
        {
            role = 50004,
            say = "story_801606_109"
        },
        -- 咦？站住！！
        {
            role = 50004,
            say = "story_801606_110",
        },
        -- 当我回过视线时，假艾拉的身影已经消失在了远处回廊的转角中。
        {
            role = 0,
            say = "story_801606_111"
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
    Story_SkipTo = {
        {
            commends = {
                {
                    phoneActive = false
                },
                {
                    uiDisplay = false
                },
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 1.5
                },
                {
                    filter = "bg_black",
                    time = 1.5,
                    layer = "forward"
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1.5
                },
                {
                    scene = "bg_game",
                    transition = "blur",
                    time = 0
                },
                {
                    fadeIn = 0,
                    fadePos = "center",
                    role = 10049
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            jump = "Story_032_menu"
        }
    },
    Story_SkipTo2 = {
        {
            commends = {
                {
                    phoneActive = false
                },
                {
                    uiDisplay = false
                },
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 1.5
                },
                {
                    filter = "bg_black",
                    time = 1.5,
                    layer = "forward"
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1.5
                },
                {
                    scene = "bg_game",
                    transition = "blur",
                    time = 0
                },
                {
                    fadeIn = 0,
                    fadePos = "center",
                    role = 10049
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            jump = "Story_045"
        }
    },
    Story_SkipTo3 = {
        {
            commends = {
                {
                    phoneActive = false
                },
                {
                    uiDisplay = false
                },
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 1.5
                },
                {
                    filter = "bg_black",
                    time = 1.5,
                    layer = "forward"
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1.5
                },
                {
                    scene = "bg_game",
                    transition = "blur",
                    time = 0
                },
                {
                    fadeIn = 0,
                    fadePos = "center",
                    role = 10049
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            jump = "Story_046_B_14_menu"
        }
    }
}
