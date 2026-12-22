return {
    title = "story_801612_title",
    desc = "story_801612_desc",
    chapter_id = "801612",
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
    -- 总延时: 2.0秒
    -- 场景资源
    -- 场景切换资源:
    --   - cg_801612_1
    Actors = {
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
        -- '椿'
        [50002] = {
            role_id = 10057,
            name = "story_role_name_801602",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -150, y = -60 }
        },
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
                    scene = "bg_chr",
                    transition = "blur",
                    time = 2,
                },
                {
                    bgm = "bgm_activity_room",
                    time = 2
                },
                {
                    delay = 2.5
                },
            }
        },
        -- 几日后，雀丘部室。
        {
            role = 0,
            say = "story_801612_001",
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
        {
            commends = {
                {
                    role = 10001,
                    fadeIn = 0,
                    fadePos = "right_4",
                    state = "KAIXIN"
                },
                {
                    role = 10001,
                    time = 0.5,
                    move = "center"
                },
                {
                    delay = 0.8
                },
            }
        },
        -- 队长队长！快看！你上热搜了！
        {
            role = 10001,
            say = "story_801612_002",
            state = "KAIXIN",
            commends = {
                {
                    role = 10001,
                    roleVoice = "6009"
                }
            }
        },
        -- 诶？
        {
            menu = {
                {
                    jump = "Story_004",
                    text = "story_801612_003"
                },
            }
        },
    },
    Story_004 = {
        {
            commends = {
                {
                    role = 10002,
                    fadeIn = 0,
                    fadePos = "right_4",
                    state = "WEIXIAO"
                },
                {
                    role = 10002,
                    time = 0.5,
                    move = "right_1"
                },
                {
                    role = 10001,
                    time = 0.5,
                    move = "left_1"

                },
                {
                    delay = 0.7
                }
            }
        },
        -- 热门话题：信标骑士拯救知名战队队长！
        {
            role = 10002,
            say = "story_801612_004",
            roleVoice = "storyVoice_10002_3"
        },
        -- 点进去的第一条，就是队长酱从摩天轮上坠落、被信标骑士接住送回地面的视频啊！
        {
            role = 10002,
            say = "story_801612_005"
        },
        -- 然而紧接着的下一条：《这个视频究竟是真是假，一场真实的事故还是乐园的自导自演？》
        {
            role = 10001,
            say = "story_801612_006",
            state = "SHENGQI"
        },
        -- 说你和信标骑士都是乐园请来的演员，认为这是一场特技表演的人好像不少呢，哈哈哈……
        {
            role = 10001,
            say = "story_801612_007",
            state = "normal"
        },
        -- 哼哼，这就是被常识和逻辑所束缚住的可悲的社会人啊。
        {
            role = 10002,
            say = "story_801612_008",
            roleVoice = "storyVoice_10002_8"
        },
        -- 奈酱始终相信，在这个广阔而丰富的世界里，无论奇迹还是魔法都是存在的！
        {
            role = 10002,
            say = "story_801612_009"
        },
        -- 令奈酱我唯一的遗憾的——
        {
            role = 10002,
            say = "story_801612_010"
        },
        -- 就是为什么队长酱那天没邀请奈酱一起去乐园啊！奈酱我也想和信标骑士合照啊！
        {
            role = 10002,
            say = "story_801612_011",
            state = "KAIXIN",
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 队长可能不知道，奈酱是信标骑士刃椿的忠实粉丝。
        {
            role = 10001,
            say = "story_801612_012"
        },
        -- 上次拉着我一块去商店街排了一整晚的队，就为了购买信标骑士的限量手办，哈~
        {
            role = 10001,
            say = "story_801612_013"
        },
        -- 哼哼，功夫不负有心人，奈酱最终可是抢到了编号为007的超级珍稀款！
        {
            role = 10002,
            say = "story_801612_014",
            state = "WUNAI"
        },
        -- 个位数编号的信标骑士手办，在二手交易市场如今可是七位数的价格哦！
        {
            role = 10002,
            say = "story_801612_015",
            state = "WEIXIAO"
        },
        -- 哎？买的时候明明才十万猫头鹰币……
        {
            role = 10001,
            say = "story_801612_016",
            state = "SHENGQI",
            roleVoice = "storyVoice_10001_18"
        },
        -- 这就是信标骑士刃椿的人气！
        {
            role = 10002,
            say = "story_801612_017",
            state = "normal",
            roleVoice = "storyVoice_10002_10"
        },
        -- 如果她们知道我房间里放着一个编号为001号的信标骑士正版手办，会不会惊得丢掉下巴呢？
        {
            role = 0,
            say = "story_801612_018"
        },
        -- 看了眼时间，那个人也差不多该到了。
        {
            role = 0,
            say = "story_801612_019"
        },
        {
            commends = {
                {
                    soundEffect = "se_door_knock"
                },
                -- tips:只是彩蛋，命运石之门
                {
                    action = "shake",
                    role = 10001,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 咦？有人敲门——来啦！
        {
            role = 10001,
            say = "story_801612_020",
            state = "YANSU",
            roleVoice = "storyVoice_10001_13"
        },
        {
            commends = {
                {
                    role = 10001,
                    time = 1,
                    move = "right_3"

                },
                {
                    delay = 0.5
                },
                {
                    role = 10002,
                    time = 0.5,
                    move = "left_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 请问你找谁？
        {
            role = 10001,
            say = "story_801612_021"
        },
        -- 队长……我是说，%s。
        {
            role = 50002,
            say = "story_801612_022",
            nameInject = true,
            sayRoleName = "story_role_name_0",
        },
        -- 我在这
        -- 进来吧
        {
            menu = {
                {
                    jump = "Story_025",
                    text = "story_801612_023"
                },
                {
                    jump = "Story_025",
                    text = "story_801612_024"
                },
            }
        },
    },
    Story_025 = {
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 50002,
                    fadePos = "right_4",
                    state = "HAIXIU"
                },
                {
                    role = 10001,
                    time = 0.5,
                    move = "right_1"
                },
                {
                    role = 50002,
                    time = 0.5,
                    move = "right_2"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 队长，我——
        {
            role = 50002,
            say = "story_801612_025",
            roleVoice = "6009",
            sayRoleName = "story_role_name_801602"
        },
        {
            commends = {
                {
                    role = 10002,
                    state = "KAIXIN",
                    action = "shake",
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.5
                }
            }
        },
        -- ！！！
        {
            role = 10002,
            say = "story_801612_026"
        },
        {
            commends = {
                {
                    role = 10002,
                    time = 0.3,
                    move = "right_1"
                },
                {
                    role = 10001,
                    time = 0.3,
                    move = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 好漂亮的小姐姐！
        {
            role = 10002,
            say = "story_801612_027",
            roleVoice = "storyVoice_10002_3"
        },
        -- 你叫什么名字？今年多少岁？这身制服——难道是秀樱学园的大小姐？
        {
            role = 10002,
            say = "story_801612_028"
        },
        -- 有没有SNS账号？能和奈酱加个好友吗？来这里难道是想加入雀丘战队？
        {
            role = 10002,
            say = "story_801612_029"
        },
        -- 奈酱马上去给你拿入队申请书！
        {
            role = 10002,
            say = "story_801612_030"
        },
        {
            commends = {
                {
                    role = 10002,
                    time = 0.3,
                    move = "right_4"

                },
                {
                    delay = 0.5
                }
            }
        },
        -- 诶？那个……我不是……
        {
            role = 50002,
            say = "story_801612_031",
            state = "WUNAI",
            roleVoice = "event-11"
        },
        -- 哈……
        {
            role = 10001,
            say = "story_801612_032",
            state = "SHENGQI"
        },
        {
            commends = {
                {
                    role = 10001,
                    time = 0.7,
                    move = "right_4"
                },
                {
                    delay = 1.0
                },
                {
                    role = 10001,
                    time = 1,
                    move = "center"

                },
                {
                    role = 10002,
                    time = 1.2,
                    move = "left_1",
                    state = "SHENGQI"
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 呜哇！
        {
            role = 10002,
            say = "story_801612_033",
        },
        -- 我说你啊，停一停，把人给吓坏了！
        {
            role = 10001,
            say = "story_801612_034"
        },
        -- 抱歉啊，奈酱就是这样，每次一看见漂亮的小姐姐就走不动道。
        {
            role = 10001,
            say = "story_801612_035"
        },
        -- 没关系，是个很可爱的孩子呢，但……可能要让你失望了，我不是来加入战队的。
        {
            role = 50002,
            say = "story_801612_036",
            state = "WUNAI",
            roleVoice = "event-5"
        },
        -- 诶……那、那你来这里是？
        {
            role = 10002,
            say = "story_801612_037",
            state = "normal"
        },
        -- 是为了……
        {
            role = 50002,
            say = "story_801612_038",
            state = "HAIXIU"
        },
        -- 弥宵将求助的目光看向了我。
        {
            role = 0,
            say = "story_801612_039"
        },
        -- 椿是来这里学习的
        -- 为了成为一名真正的雀士
        {
            menu = {
                {
                    jump = "Story_042",
                    text = "story_801612_040_001"
                },
                {
                    jump = "Story_042",
                    text = "story_801612_040_002"
                },
            }
        },
    },
    Story_042 = {
        -- …………
        -- …………
        {
            role = 50002,
            say = "story_801612_041",
            state = "JINGYA"
        },
        -- 嗯，是的。
        {
            role = 50002,
            say = "story_801612_042",
            state = "WEIXIAO",
            roleVoice = "event-1"
        },
        -- 这么说，我们未来还是会有机会一起相处吗？太好了！
        {
            role = 10002,
            say = "story_801612_043",
            state = "KAIXIN",
            roleVoice = "storyVoice_10002_1"
        },
        -- 对了对了，你的名字叫椿？姓氏是什么呢？我叫三宅环奈！椿酱叫我奈酱就好了！
        {
            role = 10002,
            say = "story_801612_044",
            state = "WEIXIAO"
        },
        -- 哎？椿酱？那个……
        {
            role = 50002,
            say = "story_801612_045",
            state = "WUNAI",
            roleVoice = "storyVoice_10057_29"
        },
        -- 奈酱，你这样会让别人很为难的！
        {
            role = 10001,
            say = "story_801612_046",
            state = "SHENGQI"
        },
        -- 你好，小椿，我叫一色清美，你叫我清美就行。
        {
            role = 10001,
            say = "story_801612_047",
            state = "WEIXIAO",
        },
        -- 嗯，你好，清美。
        {
            role = 50002,
            say = "story_801612_048",
            state = "WEIXIAO",
            roleVoice = "7011"
        },
        -- 你和队长应该还有一些话要聊吧？我和奈酱就先去完成今日的练习了。
        {
            role = 10001,
            say = "story_801612_049",
            state = "normal"
        },
        {
            commends = {
                {
                    role = 10001,
                    time = 0.5,
                    move = "left_1"

                },
                {
                    role = 10002,
                    time = 0.5,
                    move = "left_2"

                },
                {
                    delay = 0.7
                }
            }
        },
        -- 诶等等？奈酱还想多说几句——
        {
            role = 10002,
            say = "story_801612_050",
            state = "KAIXIN",
            roleVoice = "storyVoice_10002_18"
        },
        {
            commends = {
                {
                    role = 10001,
                    time = 0.5,
                    move = "left_2"

                },
                {
                    role = 10002,
                    time = 0.5,
                    move = "left_3"

                },
                {
                    delay = 0.7
                }
            }
        },
        -- 下次再说！
        {
            role = 10001,
            say = "story_801612_051",
            state = "YANSU",
            commends = {
                {
                    role = 10002,
                    state = "SHENGQI"
                }
            }
        },
        -- 唔咿！
        {
            role = 10002,
            say = "story_801612_052",
            roleVoice = "storyVoice_10002_15"
        },
        {
            commends = {
                {
                    role = 10001,
                    time = 0.5,
                    move = "left_4"
                },
                {
                    role = 10001,
                    fadeOut = 0.5
                },
                {
                    role = 10002,
                    time = 0.5,
                    move = "left_4"
                },
                {
                    role = 10002,
                    fadeOut = 0.5
                },
                {
                    delay = 1.0
                },
            }
        },
        -- 真是充满元气……你的雀士都是这样的性格吗？
        {
            role = 50002,
            say = "story_801612_053",
            state = "WUNAI",
            roleVoice = "storyVoice_10057_801612_1"
        },
        -- 大家都很有个性
        -- 习惯就好
        {
            menu = {
                {
                    jump = "Story_055",
                    text = "story_801612_054_001"
                },
                {
                    jump = "Story_055",
                    text = "story_801612_054_002"
                },
            }
        },
    },
    Story_055 = {
        {
            commends = {
                {
                    role = 50002,
                    time = 0.5,
                    move = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 你用“椿”来称呼我呢。
        {
            role = 50002,
            say = "story_801612_055",
            roleVoice = "storyVoice_10057_801612_2"
        },
        -- 不喜欢吗？
        -- 抱歉，擅作主张了
        {
            menu = {
                {
                    jump = "Story_057",
                    text = "story_801612_056_001"
                },
                {
                    jump = "Story_057",
                    text = "story_801612_056_002"
                },
            }
        },
    },
    Story_057 = {
        -- 不，没有，我觉得这样很好。
        {
            role = 50002,
            say = "story_801612_057",
            roleVoice = "storyVoice_10057_801612_3"
        },
        -- 因为姐姐偶尔也会来这，要是让她从其他人口中听到了我的名字，我会很尴尬。
        {
            role = 50002,
            say = "story_801612_058",
            roleVoice = "storyVoice_10057_801612_4"
        },
        -- 但是私下里，我还是希望你……能叫我真正的名字。
        {
            role = 50002,
            say = "story_801612_059",
            state = "HAIXIU",
            roleVoice = "storyVoice_10057_801612_5"
        },
        -- 当然
        -- 弥宵
        {
            menu = {
                {
                    jump = "Story_061",
                    text = "story_801612_060_001"
                },
                {
                    jump = "Story_061",
                    text = "story_801612_060_002"
                },
            }
        },
    },
    Story_061 = {
        -- ……嗯。
        {
            role = 50002,
            say = "story_801612_061",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10057_801612_6",
            sayRoleName = "role_name_10057"
        },
        -- 那现在，教学……要怎样开始呢？我得和你的雀士们一起训练吗？
        {
            role = 50002,
            say = "story_801612_062",
            state = "normal",
            roleVoice = "storyVoice_10057_801612_7"
        },
        -- 现在的我要跟上她们，也许会很吃力。
        {
            role = 50002,
            say = "story_801612_063",
            state = "WUNAI",
            roleVoice = "storyVoice_10057_801612_8"
        },
        -- 不用担心
        -- 我会给你设置专门的课程
        {
            menu = {
                {
                    jump = "Story_065",
                    text = "story_801612_064_001"
                },
                {
                    jump = "Story_065",
                    text = "story_801612_064_002"
                },
            }
        },
    },
    Story_065 = {
        -- 我很期待……现在，我是不是也算半个你的雀士了呢？
        {
            role = 50002,
            say = "story_801612_065",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10057_801612_9"
        },
        -- 队长，我的……队长。
        {
            role = 50002,
            say = "story_801612_066",
            state = "HAIXIU",
            roleVoice = "storyVoice_10057_801612_10"
        },
        -- 少女的目光灼热而兴奋，仿佛获得了什么期待已久的礼物的孩子。
        {
            role = 0,
            say = "story_801612_067"
        },
        -- 不过在正式教学开始以前，我还有个问题想问——
        {
            role = 0,
            say = "story_801612_068"
        },
        -- （询问关于在地下室中相遇的事情）
        {
            menu = {
                {
                    jump = "Story_070",
                    text = "story_801612_069"
                },
            }
        },
    },
    Story_070 = {
        -- 我还是有件事很好奇，不过你要是不想说也没关系。
        {
            role = 1,
            say = "story_801612_070"
        },
        -- 诶？是……什么事？
        {
            role = 50002,
            say = "story_801612_071",
            state = "YANSU",
            roleVoice = "storyVoice_10057_801612_11"
        },
        -- 我们在地下室中的相遇，真的是一个巧合吗？
        {
            role = 1,
            say = "story_801612_072"
        },
        -- …………
        -- …………
        {
            role = 50002,
            say = "story_801612_073",
            state = "normal",
            roleVoice = "storyVoice_10057_801612_12"
        },
        -- 不是。我在看见你被暗俑推入时空裂缝后，就急忙变身跟着进去了。
        {
            role = 50002,
            say = "story_801612_074",
            state = "WUNAI",
            roleVoice = "storyVoice_10057_801612_13"
        },
        -- 在那之前，我也中保护了你一段时间。
        {
            role = 50002,
            say = "story_801612_075",
            state = "normal",
            roleVoice = "storyVoice_10057_801612_14"
        },
        -- 那么说，在乐园里我看见的那个人——
        {
            role = 1,
            say = "story_801612_076"
        },
        -- 是我。
        {
            role = 50002,
            say = "story_801612_077",
            roleVoice = "storyVoice_10057_801612_15"
        },
        -- 抱歉我隐瞒了事实，但我也很困扰。我不知道那个暗俑是怎么发现我对你的在意的……
        {
            role = 50002,
            say = "story_801612_078",
            state = "YANSU",
            roleVoice = "storyVoice_10057_801612_16"
        },
        -- 明明藏得很好，谁都不知道。
        {
            role = 50002,
            say = "story_801612_079",
            roleVoice = "storyVoice_10057_801612_17"
        },
        -- 整件事情疑点重重，第七号如今也下落不明，除她以外，整个天和市中还藏着十一个暗俑。
        {
            role = 0,
            say = "story_801612_080"
        },
        -- 这么看来
        -- 信标骑士未来可有得忙了
        {
            menu = {
                {
                    jump = "Story_082",
                    text = "story_801612_081_001"
                },
                {
                    jump = "Story_082",
                    text = "story_801612_081_002"
                },
            }
        },
    },
    Story_082 = {
        -- （叹息）
        {
            role = 50002,
            say = "story_801612_082",
            state = "NANGUO",
            roleVoice = "storyVoice_10057_801612_18"
        },
        -- 不过……我心里其实有些感谢她。
        {
            role = 50002,
            say = "story_801612_083",
            state = "WUNAI",
            roleVoice = "storyVoice_10057_801612_19"
        },
        -- 为什么？
        -- 她做了什么好事吗？
        {
            menu = {
                {
                    jump = "Story_084",
                    text = "story_801612_084_001"
                },
                {
                    jump = "Story_084",
                    text = "story_801612_084_002"
                },
            }
        },
    },
    Story_084 = {
        -- 虽然尽是坏心眼，老想着把我和你分开，但是当我发现因为有了地下室这个理由而能够和你在一起时……
        {
            role = 50002,
            say = "story_801612_085",
            state = "normal",
            roleVoice = "storyVoice_10057_801612_20",
            commends = {
                {
                    uiDisplay = false
                }
            }
        },
        -- 我很高兴，甚至觉得只要你在我身边，就算永远被困在那里好像也不是一件难以接受的事了。
        {
            role = 50002,
            say = "story_801612_086",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10057_801612_21"
        },
        -- 那你会不会后悔
        -- 和我一起回来呢
        {
            menu = {
                {
                    jump = "Story_087",
                    text = "story_801612_087_001",
                    lockPlotId4Anniv = 11
                },
                {
                    jump = "Story_087",
                    text = "story_801612_087_002",
                    lockPlotId4Anniv = 11
                },
            }
        },
    },
    Story_087 = {
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0.7
                },
                {
                    filter = "white",
                    time = 1,
                    layer = "forward"
                },
                {
                    delay = 1
                },
                {
                    scene = "cg_801612_1",
                    transition = "blur",
                    time = 0,
                    roleOut = true
                },
                {
                    delay = 0.5
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    bgm = "bgm_tomoshibi",
                    time = 2
                },
                {
                    delay = 1.5
                }
            }
        },
        -- （摇头）不后悔。
        {
            role = 50002,
            say = "story_801612_088",
            roleVoice = "storyVoice_10057_801612_22"
        },
        -- 因为现在，我已经获得了比那更好的结果。
        {
            role = 50002,
            say = "story_801612_089",
            roleVoice = "storyVoice_10057_801612_23"
        },
        -- 今后无论是不破弥宵还是信标骑士刃椿，都请你多多指教了——
        {
            role = 50002,
            say = "story_801612_090",
            roleVoice = "storyVoice_10057_801612_24"
        },
        -- 队长。
        {
            role = 50002,
            say = "story_801612_091",
            roleVoice = "storyVoice_10057_801612_25"
        },
        {
            filter = "white",
            time = 1.5,
            layer = "forward"
        },
        {
            delay = 1.5
        },
        {
            jump = "Story_end_11"
        }
    },
    Story_SkipTo = {
        {
            commends = {
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    silentAll = true,
                    time = 1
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
                    scene = "bg_chr",
                    time = 2,
                    transition = "blur"
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.3,
                    role = 50002,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                },
            }
        },
        {
            jump = "Story_084"
        }
    },
    Story_end_11 = {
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
                    delay = 2
                },
                {
                    scene = "cg_4th_end_11_jp",
                    transition = "blur",
                    time = 0
                },
                {
                    filter = "",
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
                    pauseBgm = true,
                    time = 3
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 3
                },
                {
                    delay = 3
                }
            }
        }
    },
}
