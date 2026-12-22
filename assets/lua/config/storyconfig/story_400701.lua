return {
    title = "role_story_title_1",
    desc = "story_400701_desc",
    chapter_id = "400701",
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
        -- '一色清美'
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = { x = 0.85, y = 0.85 },
            offset = { x = -110, y = -50 }
        },
        -- '三宅环奈'
        [10002] = {
            role_id = 10002,
            name = "role_name_10002",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -140, y = -100 }
        },
        -- 音无郁子
        [10015] = {
            role_id = 10015,
            name = "role_name_10015",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -60, y = -85 }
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
                    scene = "bg_raman_out",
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
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10015,
                    fadePos = "left_4",
                },
                {
                    move = "left_2",
                    time = 0.7,
                    role = 10015
                },
                {
                    delay = 1
                }
            }
        },
        -- 这里也没有，那里也没有……
        {
            role = 10015,
            say = "story_400701_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        -- 逛遍了整个一番街都找不到，下周就要直播FCC游戏了，没有手柄的话……
        {
            role = 10015,
            say = "story_400701_002"
        },
        -- 音速奈奈子的经典游戏玩家人设就要崩塌了！！！
        {
            role = 10015,
            say = "story_400701_003"
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 10015,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 究竟该怎么办才好，网上发布的收购委托也没有动静，要发通告更改直播内容吗？
        {
            role = 10015,
            say = "story_400701_004"
        },
        -- 说不定那些老粉会因此失望离去，可是——
        {
            role = 10015,
            say = "story_400701_005"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 10002,
                    state = "WEIXIAO",
                    fadePos = "right_down_1",
                },
                {
                    move = "right_1",
                    time = 0.3,
                    role = 10002
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 一番拉面店与《拉面里的一番街》联动活动——
        -- 正式开始啦！！！
        {
            role = 10002,
            say = "story_400701_006"
        },
        -- 诶？？吓，吓我一跳！
        {
            role = 10015,
            say = "story_400701_007",
        },
        -- 从现在起，在一番拉面店购买拉面——
        {
            role = 10002,
            say = "story_400701_008"
        },
        -- 即有可能获得三宅小兔的亲笔签名、随身物品、寄语祝福等惊喜奖品！
        {
            role = 10002,
            say = "story_400701_009"
        },
        -- 其中，更有千分之一的机会获得由三宅小兔亲手颁发的、独一无二的超级神秘大奖！
        {
            role = 10002,
            say = "story_400701_010"
        },
        -- 三宅小兔的粉丝们，快来一起品尝美味的拉面吧！
        {
            role = 10002,
            say = "story_400701_011"
        },
        -- 啊……三宅小兔，之前有读过她的作品来着。这个女孩和她是什么关系呢……
        {
            role = 10015,
            say = "story_400701_012",
        },
        -- ……咦？
        {
            role = 10015,
            say = "story_400701_013"
        },
        -- FCC手柄！
        {
            role = 10015,
            say = "story_400701_014",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        -- 三等奖的奖品列表里竟然会有FCC手柄！
        {
            role = 10015,
            say = "story_400701_015"
        },
        -- 这位小姐姐看起来对奖品很感兴趣呢！
        {
            role = 10002,
            say = "story_400701_016"
        },
        -- 哎？啊……我……我只是看到了那个……手柄……
        {
            role = 10015,
            say = "story_400701_017"
        },
        -- 哦哦哦！小姐姐你非常识货呢！
        {
            role = 10002,
            say = "story_400701_018",
            state = "KAIXIN"
        },
        -- 哎哎？
        {
            role = 10015,
            say = "story_400701_019"
        },
        -- 这副FCC手柄可是三宅小兔老师童年时代的珍贵回忆，承载了那些在8-bit的音乐里静静流淌的快乐与纯真。
        {
            role = 10002,
            say = "story_400701_020",
            state = "WEIXIAO"
        },
        -- 三宅小兔老师后来曾在书中回忆道：那时和小伙伴一起通关魔王城的喜悦，在如今看来简直如同奇迹。
        {
            role = 10002,
            say = "story_400701_021"
        },
        -- 所以啊！小姐姐！珍惜眼前的机会！去品尝拉面，参加活动抽奖吧！
        {
            role = 10002,
            say = "story_400701_022"
        },
        -- 咿……啊……好，好的！！！
        {
            role = 10015,
            say = "story_400701_023",
            commends = {
                {
                    action = "shake",
                    role = 10015,
                    count = 10,
                    time = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10002,
                },
                {
                    fadeOut = 0.3,
                    role = 10015
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "KAIXIN"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 呜哇！人山人海！奈酱真是了不起呢！拉面的味道好香！
        {
            role = 10001,
            say = "story_400701_024"
        },
        -- 队长，我们也去吃碗拉面吧！
        {
            role = 10001,
            say = "story_400701_025"
        },
        -- 我们是不是忘记了什么事？
        -- 这是在做什么？
        {
            menu = {
                {
                    jump = "Story_026_A",
                    text = "story_400701_026_A"
                },
                {
                    jump = "Story_026_B",
                    text = "story_400701_026_B"
                },
            }
        },
    },
    Story_026_A = {
        -- 忘记了什么事是指——
        {
            role = 10001,
            say = "story_400701_026_A_1"
        },
        {
            jump = "Story_027"
        },
    },
    Story_026_B = {
        -- 当然是——
        {
            role = 10001,
            say = "story_400701_026_B_1"
        },
        {
            jump = "Story_027"
        },
    },
    Story_027 = {
        -- 咦？我们不是来招募新雀士的吗？！
        {
            role = 10001,
            say = "story_400701_027"
        },
        -- 原来是这样
        -- 新雀士在哪呢？
        {
            menu = {
                {
                    jump = "Story_029",
                    text = "story_400701_028_A"
                },
                {
                    jump = "Story_029",
                    text = "story_400701_028_B"
                },
            }
        },
    },
    Story_029 = {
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
                    time = 0.7
                },
                {
                    move = "left_1",
                    role = 10001,
                    time = 0.7,
                    state = "normal"
                },
                {
                    delay = 1
                }
            }
        },
        -- 哼哼~
        {
            role = 10002,
            say = "story_400701_029"
        },
        -- 新雀士就藏在这些鲜香美味的拉面中啊！
        {
            role = 10002,
            say = "story_400701_030"
        },
        -- 什么意思，拉面里难道会突然蹦出来一个人吗？
        {
            role = 10001,
            say = "story_400701_031"
        },
        -- 拉面里当然不会蹦出来一个人，可我们的新队友却会被拉面选中！
        {
            role = 10002,
            say = "story_400701_032"
        },
        -- 奈酱把“入队许可”做成了神秘大奖，而抽中大奖的人必须在中奖名单里签上自己的姓名。
        {
            role = 10002,
            say = "story_400701_033"
        },
        -- 这样一来，那个人就会在不知不觉中加入雀丘战队，幸运地成为我们的队友了！
        {
            role = 10002,
            say = "story_400701_034"
        },
        -- 可喜可贺，可喜可贺(。-ω-)
        {
            role = 10002,
            say = "story_400701_035",
            state = "WEIXIAO"
        },
        -- 这，这听起来怎么像是诈——
        {
            role = 10001,
            say = "story_400701_036",
            state = "YANSU"
        },
        -- 瞬间，环奈闪现到清美面前，伸手捂嘴，速度快得几乎令人无法看清。
        {
            role = 0,
            say = "story_400701_037",
            commends = {
                {
                    move = "center",
                    role = 10002,
                    time = 0.3
                }
            }
        },
        -- 呜呜呜！
        {
            role = 10001,
            say = "story_400701_038",
            commends = {
                {
                    action = "shake",
                    time = 0.3,
                    count = 10
                },
            }
        },
        -- 所谓意外和惊喜，就是平凡生活里闪闪发光的宝物啊！
        {
            role = 10002,
            say = "story_400701_039",
            state = "WEIXIAO"
        },
        -- 队长酱也一定有过这样的想象吧，某天被一个从天而降的神秘少女找到，拉住你的手……
        {
            role = 10002,
            say = "story_400701_040",
            state = "normal"
        },
        -- 将你忽然拽进一个精彩纷呈的世界里，从平庸无聊的日常中逃离，展开一场从未有人经历过的大冒险！
        {
            role = 10002,
            say = "story_400701_041"
        },
        -- 奈酱此刻所做的，正是这样的事啊~
        {
            role = 10002,
            say = "story_400701_042"
        },
        -- 听起来不错呢
        -- 我更喜欢平凡的日常
        {
            menu = {
                {
                    jump = "Story_043_A",
                    text = "story_400701_043_A"
                },
                {
                    jump = "Story_043_B",
                    text = "story_400701_043_B"
                },
            }
        },
    },
    Story_043_A = {
        -- 不对！
        {
            role = 10001,
            say = "story_400701_043_A_1",
            state = "YANSU",
            commends = {
                {
                    move = "left_2",
                    role = 10001,
                    time = 0.3
                }
            }
        },
        -- 哇！被挣脱了！
        {
            role = 10002,
            say = "story_400701_043_A_2",
            state = "SHENGQI"
        },
        -- 这种事相当可疑啊！第一反应难道不该怀疑是诈骗或者拐卖吗？
        {
            role = 10001,
            say = "story_400701_043_A_3"
        },
        -- 所以奈酱才不喜欢和现实主义者聊天呀~
        {
            role = 10002,
            say = "story_400701_043_A_4",
            state = "WUNAI"
        },
        {
            jump = "Story_044"
        },
    },
    Story_043_B = {
        -- 唉，队长酱已经过了那种年纪了吗？
        {
            role = 10002,
            say = "story_400701_043_B_1"
        },
        -- 可是队长酱，男人至死都是少年，女人也是，所以啊——
        {
            role = 10002,
            say = "story_400701_043_B_2"
        },
        -- 哇！被挣脱了！
        {
            role = 10002,
            say = "story_400701_043_B_3",
            commends = {
                {
                    move = "left_2",
                    role = 10001,
                    time = 0.3
                }
            }
        },
        -- 现在不是说这个的时候吧？要是真被客人抽中神秘大奖，我们要怎么解释才行？
        {
            role = 10001,
            say = "story_400701_043_B_4",
            state = "YANSU"
        },
        {
            jump = "Story_044"
        },
    },
    Story_044 = {
        -- 总之先冷静下来
        -- 吃碗拉面先
        {
            menu = {
                {
                    jump = "Story_045",
                    text = "story_400701_044_A"
                },
                {
                    jump = "Story_045",
                    text = "story_400701_044_B"
                },
            }
        },
    },
    Story_045 = {
        {
            commends = {
                {
                    move = "left_1",
                    role = 10001,
                    time = 0.3
                },
                {
                    move = "right_1",
                    role = 10002,
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 嘛，经过刚才的动员，奈酱也饿了(。-ω-)
        {
            role = 10002,
            say = "story_400701_045",
            state = "normal"
        },
        -- 这家的海鲜豚骨拉面非常美味哦，此事在《拉面里的一番街》中亦有记载！
        {
            role = 10002,
            say = "story_400701_046"
        },
        -- 就决定是它了
        -- 我比较喜欢担担面
        {
            menu = {
                {
                    jump = "Story_047_A",
                    text = "story_400701_047_A"
                },
                {
                    jump = "Story_047_B",
                    text = "story_400701_047_B"
                },
            }
        },
    },
    Story_047_A = {
        -- 队长酱nice！
        {
            role = 10002,
            say = "story_400701_047_A_1"
        },
        {
            jump = "Story_048"
        },
    },
    Story_047_B = {
        -- 竟然是麻辣爱好者！
        {
            role = 10002,
            say = "story_400701_047_B_1"
        },
        {
            jump = "Story_048"
        },
    },
    Story_048 = {
        -- 诶？竟然开始讨论起拉面口味了？
        {
            role = 10001,
            say = "story_400701_048",
            state = "SHENGQI"
        },
        -- 清美酱呢，上次你吃的那个是——
        {
            role = 10002,
            say = "story_400701_049"
        },
        -- 黑松露酱油拉面！使用三种酱油混合，并加入松露油，以极强的汤底层次感而负有盛名！
        {
            role = 10001,
            say = "story_400701_050",
            state = "KAIXIN"
        },
        -- 是拉面从“平民快餐”向“西式料理化”转变的代表。
        {
            role = 10001,
            say = "story_400701_051"
        },
        -- 第一次吃到的时候，让我想起了过去在西大陆旅行的时光呢！
        {
            role = 10001,
            say = "story_400701_052"
        },
        -- 没想到清美酱对拉面如此有研究——啊！那边有张桌子空出来了，快！
        {
            role = 10002,
            say = "story_400701_053"
        },
        -- 来了来了！
        {
            role = 10001,
            say = "story_400701_054",
            state = "normal"
        },
        -- 两名少女争先恐后地向空桌子冲去，并成功将其占领，空气中，拉面的鲜香已经令人垂涎三尺。
        {
            role = 0,
            say = "story_400701_055"
        },
        -- 真是一次令人心情愉悦的拉面研讨会。
        {
            role = 0,
            say = "story_400701_056"
        },
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    scene = "bg_raman_out",
                    transition = "blur",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 0.5,
                    role = 10015,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 嗝~
        {
            role = 10015,
            say = "story_400701_057",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        -- 吃……吃不下了！
        {
            role = 10015,
            say = "story_400701_058"
        },
        -- 肚子要撑破了……
        {
            role = 10015,
            say = "story_400701_059"
        },
        -- 咦？这个是……中奖了！
        {
            role = 10015,
            say = "story_400701_060",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        -- 是三等奖吗，是FCC手柄吗？
        {
            role = 10015,
            say = "story_400701_061"
        },
        -- ………………
        {
            role = 10015,
            say = "story_400701_062"
        },
        -- “超级……幸运……惊喜……头等大奖”？
        {
            role = 10015,
            say = "story_400701_063"
        },
        -- 请找三宅小兔老师的助手……奈酱……进行兑换？
        {
            role = 10015,
            say = "story_400701_064"
        },
        -- ……那是什么？
        {
            role = 10015,
            say = "story_400701_065",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 3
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
                    time = 3
                },
                {
                    delay = 3
                },
            }
        }
    },
}
