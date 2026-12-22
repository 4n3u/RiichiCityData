return {
    title = "story_801605_title",
    desc = "story_801605_desc",
    chapter_id = "801605",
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
    -- 场景资源
    -- 场景切换资源:

    --   - CG_801605_005
    --   - CG_801605_006
    --   - bg_churchill_school_corridor
    Actors = {
        -- '一色清美'
        -- '三宅环奈'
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
        -- '窗'
        [30006] = {
            role_id = 0,
            name = "story_role_name_0",
            sex = 1,
        },
        -- '椿'
        [50002] = {
            role_id = 10057,
            name = "story_role_name_801602",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -150, y = -60 }
        },
        -- '椿_贴脸'
        [5000299] = {
            role_id = 10057,
            name = "story_role_name_801602",
            sex = 1,
            scale = { x = 1.5, y = 1.5 },
            offset = { x = -150, y = -150 }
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
                    scene = "bg_churchill_school_corridor",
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
        -- 苍白寂静的走廊，难以辨识的课本，整齐排列的书桌，空无一人的教室。
        {
            role = 0,
            say = "story_801605_001",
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
        -- 一切都好像井然有序地发生着，但一切又都好像突然消失，将来不及清醒的人独自遗弃在时间之外的迷宫。
        {
            role = 0,
            say = "story_801605_002"
        },
        -- 切出到此处时，我并没有看见椿的身影，似乎我们被放置到了不同的坐标。
        {
            role = 0,
            say = "story_801605_003"
        },
        -- （尝试呼喊）
        -- （尝试手机联络）
        {
            menu = {
                {
                    jump = "Story_004_A",
                    text = "story_801605_004_A_001"
                },
                {
                    jump = "Story_004_B",
                    text = "story_801605_004_B_001"
                },
            }
        },
    },
    Story_004_A = {
        -- 椿！你在吗？附近有人吗？椿！
        {
            role = 1,
            say = "story_801605_004_A_002"
        },
        -- 我不敢过于大声地喊叫，以免引来某些危险实体。尽管如此，声音依旧在死寂的走廊里回荡，令人心惊。
        {
            role = 0,
            say = "story_801605_004_A_003"
        },
        -- 过了一会儿，依旧没有任何回应。但也许在地下室里，没有回应就是最好的回应。
        {
            role = 0,
            say = "story_801605_004_A_004"
        },
        {
            jump = "Story_005"
        },
    },
    Story_004_B = {
        -- 附近没有Wi-Fi，虽然可以查看已经下载到手机上的资料库，但无法进行通讯。
        {
            role = 0,
            say = "story_801605_004_B_002"
        },
        {
            jump = "Story_005"
        },
    },
    Story_005 = {
        -- 只能在附近找找看有没有Wi-Fi了，希望我和椿的位置没有相距太过遥远。
        {
            role = 0,
            say = "story_801605_005"
        },
        -- 就在我这么想着的时候——
        {
            role = 0,
            say = "story_801605_006"
        },
        -- 清美和环奈出现在了我的眼前。
        {
            role = 0,
            say = "story_801605_007"
        },
        {
            commends = {
                {
                    scene = "cg_300105_1",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 1.8
                }
            }
        },
        -- 咦……不对吧？为什么奈酱会切这张牌啊！从场上的状况来看，这张牌无论如何也不会丢掉啊！
        {
            role = 10001,
            say = "story_801605_008",
            roleVoice = "storyVoice_10001_18"
        },
        -- 清美酱哟，你被眼前的牌河欺骗了吗？面对这种超出常识的状况，陷入逻辑思维的陷阱可是会一败涂地的呀！
        {
            role = 10002,
            say = "story_801605_009",
            roleVoice = "storyVoice_10002_21"
        },
        {
            commends = {
                {
                    scene = "cg_300105_1",
                    transition = "normal",
                    time = 0,
                    roleOut = true
                },
                {
                    delay = 0.1
                }
            }
        },
        -- 啊啊，现在的局势完全看不懂了，奈酱手里的牌型究竟是什么……如果队长在的话一定能看出来。
        {
            role = 10001,
            say = "story_801605_010",
            roleVoice = "storyVoice_10001_5"
        },
        {
            commends = {
                {
                    scene = "cg_300105_3",
                    transition = "normal",
                    time = 0,
                    roleOut = true
                },
                {
                    delay = 0.1
                }
            }
        },
        -- 队长酱不就在那里吗，清美酱可以寻求一次场外帮助哦，因为奈酱也想看看队长酱能不能猜出来呢！
        {
            role = 10002,
            say = "story_801605_011",
            roleVoice = "storyVoice_10002_3"
        },
        {
            commends = {
                {
                    scene = "cg_300105_4",
                    transition = "normal",
                    time = 0,
                    roleOut = true
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            jump = "Story_012"
        }
    },
    Story_012 = {
        -- 队长，快来帮帮我啦！这里我该怎么办才好？
        {
            role = 10001,
            say = "story_801605_012",
            roleVoice = "6009",
            commends = {
                {
                    uiDisplay = false
                }
            }
        },
        -- 过去，在雀丘中学的麻雀部只有两名部员时，常常能见到清美和环奈像这样进行激烈的麻雀对局和讨论。
        {
            role = 0,
            say = "story_801605_013"
        },
        -- 环奈能够一心三用，清美虽然是一名初学者，偶尔也能凭借惊人的强运在一对三的劣势中赢下对局。
        {
            role = 0,
            say = "story_801605_014"
        },
        -- 后来，随着雀丘战队的成立以及越来越多的雀士加入，人数不足的问题被解决，这样的情形便不再出现。
        {
            role = 0,
            say = "story_801605_015"
        },
        -- 如今看见两人又开始了这样的对局，倒令我不禁有些怀念。
        {
            role = 0,
            say = "story_801605_016"
        },
        -- （向窗户走去）
        -- （谨慎观察）
        {
            menu = {
                {
                    jump = "Story_017_A",
                    text = "story_801605_017_A_001",
                    lockPlotId4Anniv = 3
                },
                {
                    jump = "Story_018",
                    text = "story_801605_017_B_001"
                },
            }
        },
    },
    Story_017_A = {
        -- 我来看看……话说，我该从哪里进来？
        {
            role = 1,
            say = "story_801605_017_A_002",
            commends = {
                {
                    skipTo = "Story_end_3"
                },
                {
                    uiDisplay = true
                }
            }
        },
        -- 奇怪，没有找到部室的门在哪里。
        {
            role = 0,
            say = "story_801605_017_A_003"
        },
        -- 从窗户进来就可以哦，队长酱~
        {
            role = 10002,
            say = "story_801605_017_A_004",
            roleVoice = "storyVoice_10002_13"
        },
        {
            commends = {
                {
                    scene = "cg_801605_005",
                    transition = "blur",
                    time = 0.5,
                    roleOut = true
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 队长快来，我帮你开窗！可别让理事长瞧见啦！
        {
            role = 10001,
            say = "story_801605_017_A_005",
            roleVoice = "storyVoice_10001_20"
        },
        -- 如果被阳菜看见，肯定会被教训吧？所以得加快动作才行。
        {
            role = 0,
            say = "story_801605_017_A_006"
        },
        -- 于是我迈开双腿，走向了窗户。
        {
            role = 0,
            say = "story_801605_017_A_007"
        },
        -- 身后似乎有谁在叫我，真是糟糕，要被抓现行了，得再快点，再快点……到了！
        {
            role = 0,
            say = "story_801605_017_A_008"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    scene = "cg_801605_006",
                    transition = "blur",
                    time = 0.5,
                    roleOut = true
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 咦？
        {
            role = 1,
            say = "story_801605_017_A_009"
        },
        {
            commends = {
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
                    scene = "",
                    transition = "blur",
                    time = 1
                },
                {
                    delay = 1.5
                },
            }
        },
        -- 嘿嘿~抓住你了，“队长”。
        {
            role = 30006,
            say = "story_801605_017_A_010"
        },
        -- …………
        -- …………
        {
            role = 1,
            say = "story_801605_017_A_011"
        },
        -- ……清美？清美！你还在吗？……环奈！椿！
        {
            role = 1,
            say = "story_801605_017_A_012"
        },
        -- 无人应答。眼前是一片密不透风的黑暗，周遭死寂无声，伸出手去触碰到的只有一片空洞的虚无。
        {
            role = 0,
            say = "story_801605_017_A_013"
        },
        -- 无论我如何呼喊，如何奔跑，情形始终没有变化。逐渐地，我开始怀疑自己究竟在这里待了多久。
        {
            role = 0,
            say = "story_801605_017_A_014"
        },
        -- 时间和空间都在这里失去了意义。没有过去和未来，没有前后和上下，没有生命与死亡。
        {
            role = 0,
            say = "story_801605_017_A_015"
        },
        -- 一切的一切，最终只剩下虚无。
        {
            role = 0,
            say = "story_801605_017_A_016"
        },
        -- todo：END
        {
            jump = "Story_end_3"
        }
    },
    Story_end_3 = {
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
                    scene = "cg_4th_end_3_jp",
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
    Story_018 = {
        -- 我看着那幅景象，两种矛盾的想法在我脑海中交融，理智的部分告诉我那是幻象，直觉却在驱使我靠近。
        {
            role = 0,
            say = "story_801605_018",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    skipTo = ""
                }
            }
        },
        -- 我想再看得仔细一点，于是不自觉迈出脚步靠近，清美就站在窗边，微笑着注视我。
        {
            role = 0,
            say = "story_801605_019"
        },
        -- 队长快来，我帮你开窗！
        {
            role = 10001,
            say = "story_801605_020",
            roleVoice = "6009"
        },
        -- 我停下了脚步。开窗？为什么我要从窗户进入？这间部室没有门吗……对了，好像确实如此。
        {
            role = 0,
            say = "story_801605_021"
        },
        -- 这是一间没有门的部室，进出自然是要走窗户。这么想着，我向窗户伸出了手——
        {
            role = 0,
            say = "story_801605_022"
        },
        -- %s担心！！！
        {
            role = 50002,
            say = "story_801605_023",
            nameInject = true,
        },
        {
            commends = {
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
                    scene = "bg_churchill_school_corridor",
                    transition = "blur",
                    time = 0.0,
                    roleOut = true
                },
                {
                    role = 50002,
                    fadeIn = 0,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 一股力量骤然将我拽离了窗户，如磁石般被吸附在幻象上的视线得以脱离，椿焦急的脸庞出现在我面前。
        {
            role = 0,
            say = "story_801605_024"
        },
        -- 椿？
        -- 我刚刚……
        {
            menu = {
                {
                    jump = "Story_026",
                    text = "story_801605_025_001"
                },
                {
                    jump = "Story_026",
                    text = "story_801605_025_002"
                },
            }
        },
    },
    Story_026 = {
        -- 幻影之窗，一种危险实体，你刚刚受到了它的蛊惑。
        {
            role = 50002,
            say = "story_801605_026",
            state = "YANSU",
            commends = {
                {
                    bgm = "amb_school_sad",
                    time = 2
                }
            }
        },
        -- 我喊了很多声你都没听见，要是我稍慢一步，你就……再也回不来了。
        {
            role = 50002,
            say = "story_801605_027"
        },
        -- 我下意识想转头再看一眼，
        {
            role = 0,
            say = "story_801605_028"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    role = 50002,
                    fadeOut = 0.1
                },
                {
                    delay = 0.1
                },
                {
                    role = 5000299,
                    fadeIn = 0.1,
                    fadePos = "center"
                },
                {
                    delay = 0.1
                },
            }
        },
        -- 但椿闪电般伸手固定住了我的脸。
        {
            role = 0,
            say = "story_801605_029"
        },
        -- 别再看了！很危险你知不知道！
        {
            role = 5000299,
            say = "story_801605_030"
        },
        -- 呃……
        -- 抱歉……
        {
            menu = {
                {
                    jump = "Story_032",
                    text = "story_801605_031_001"
                },
                {
                    jump = "Story_032",
                    text = "story_801605_031_002"
                },
            }
        },
    },
    Story_032 = {
        -- （叹息）
        {
            role = 5000299,
            say = "story_801605_032",
            state = "WUNAI",
            roleVoice = "7007"
        },
        {
            commends = {
                {
                    role = 5000299,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 50002,
                    fadeIn = 0.3,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                },
            }
        },
        -- 在这里一定要小心，我们绕开它吧。
        {
            role = 50002,
            say = "story_801605_033"
        },
        -- 嗯
        -- 谢谢
        {
            menu = {
                {
                    jump = "Story_035",
                    text = "story_801605_034_001"
                },
                {
                    jump = "Story_035",
                    text = "story_801605_034_002"
                },
            }
        },
    },
    Story_035 = {
        -- 没事。
        {
            role = 50002,
            say = "story_801605_035",
            state = "HAIXIU",
            roleVoice = "event-6"
        },
        -- 背对幻影之窗，我们沿着走廊漫步，开始探索这个层级。
        {
            role = 0,
            say = "story_801605_036"
        },
        -- 下一个要前往的层级是Lv霓虹商厦，切出的方式是……违反校纪。
        {
            role = 50002,
            say = "story_801605_037",
            state = "normal",
            commends = {
                {
                    phoneBtnDisplay = true
                }
            }
        },
        {
            commends = {
                {
                    shot = {
                        {
                            path = {69},
                            focal = 2,
                            time = 1.5,
                            curve = "line"
                        }
                    }
                },
                {
                    delay = 2
                }
            }
        },
        -- …………
        -- …………
        {
            role = 50002,
            say = "story_801605_038",
            state = "WUNAI"
        },
        -- 所以……
        -- “装饰”？
        {
            menu = {
                {
                    jump = "Story_040",
                    text = "story_801605_039_001"
                },
                {
                    jump = "Story_040",
                    text = "story_801605_039_002"
                },
            }
        },
    },
    Story_040 = {
        -- 我是秀樱学园风纪委员会的一员，这样说行了吧？
        {
            role = 50002,
            say = "story_801605_040",
            state = "NANGUO"
        },
        {
            commends = {
                {
                    shot = {
                        {
                            path = {0},
                            focal = 1,
                            time = 2,
                            curve = "line"
                        }
                    }
                },
                {
                    delay = 2
                }
            }
        },
        -- 你……不许来学校调查我。
        {
            role = 50002,
            say = "story_801605_041",
            state = "HAIXIU"
        },
        -- 没兴趣
        -- 看见就当不认识好了
        {
            menu = {
                {
                    jump = "Story_042_A",
                    text = "story_801605_042_A_001"
                },
                {
                    jump = "Story_042_B",
                    text = "story_801605_042_B_001"
                },
            }
        },
    },
    Story_042_A = {
        -- …………
        {
            role = 50002,
            say = "story_801605_042_A_002",
            state = "JINGYA"
        },
        -- …………
        {
            role = 50002,
            say = "story_801605_042_A_003",
            state = "NANGUO",
            roleVoice = "event-8"
        },
        -- 少女脸上一瞬间露出错愕的表情，看起来有些难过。
        {
            role = 0,
            say = "story_801605_042_A_004"
        },
        -- 我指的是
        -- 调查别人隐私这件事
        {
            menu = {
                {
                    jump = "Story_042_A_006",
                    text = "story_801605_042_A_005_001"
                },
                {
                    jump = "Story_042_A_006",
                    text = "story_801605_042_A_005_002"
                },
            }
        },
    },
    Story_042_A_006 = {
        -- 诶？啊……我还以为是说……
        {
            role = 50002,
            say = "story_801605_042_A_006",
            state = "JINGYA",
            roleVoice = "event-11"
        },
        -- 说什么
        -- ？
        {
            menu = {
                {
                    jump = "Story_042_A_007",
                    text = "story_801605_042_A_007_001"
                },
                {
                    jump = "Story_042_A_007",
                    text = "story_801605_042_A_007_002"
                },
            }
        },
    },
    Story_042_A_007 = {
        -- 呃……对不起，没什么。
        {
            role = 50002,
            say = "story_801605_042_A_007",
            state = "HAIXIU",
            roleVoice = "storyVoice_10057_27"
        },
        {
            jump = "Story_043"
        },
    },
    Story_042_B = {
        -- ……好过分。
        {
            role = 50002,
            say = "story_801605_042_B_002",
            state = "NANGUO",
            roleVoice = "event-8"
        },
        -- 哎？
        -- 哪里过分了？
        {
            menu = {
                {
                    jump = "Story_042_B_004",
                    text = "story_801605_042_B_003_001"
                },
                {
                    jump = "Story_042_B_004",
                    text = "story_801605_042_B_003_002"
                },
            }
        },
    },
    Story_042_B_004 = {
        -- 你想当这里的一切都没发生过吗？
        {
            role = 50002,
            say = "story_801605_042_B_004"
        },
        -- 发生过什么？
        -- 话题是不是有点跑偏……
        {
            menu = {
                {
                    jump = "Story_042_B_006",
                    text = "story_801605_042_B_005_001"
                },
                {
                    jump = "Story_042_B_006",
                    text = "story_801605_042_B_005_002"
                },
            }
        },
    },
    Story_042_B_006 = {
        -- …………
        {
            role = 50002,
            say = "story_801605_042_B_006",
            roleVoice = "event-6"
        },
        -- 我什么都没说。
        {
            role = 50002,
            say = "story_801605_042_B_007",
            state = "normal",
            rooleVoice = "event-9"
        },
        {
            jump = "Story_043"
        },
    },
    Story_043 = {
        -- 椿突然加快脚步，走到了我前面，就在我想要跟上时，她又突然停了下来。
        {
            role = 0,
            say = "story_801605_043"
        },
        -- 要制造违反校纪的事件……就秀樱学园而言，校纪指的是天海会长主编的《个人行为道德标准范式》。
        {
            role = 50002,
            say = "story_801605_044",
            state = "YANSU",
            roleVoice = "event-2"
        },
        -- 不过这种情况比较特殊，我认为应该按照一般理解来考虑，比如染发、打耳钉、改造校服、旷课逃课之类。
        {
            role = 50002,
            say = "story_801605_045",
            roleVoice = "storyVoice_10057_12"
        },
        -- 改造校服听起来比较容易
        -- 刚好你穿着校服
        {
            menu = {
                {
                    jump = "Story_047",
                    text = "story_801605_046_001"
                },
                {
                    jump = "Story_047",
                    text = "story_801605_046_002"
                },
            }
        },
    },
    Story_047 = {
        -- 没错，也许只要把裙子裁短就能达成条件，但问题在于……
        {
            role = 50002,
            say = "story_801605_047",
            state = "normal",
            roleVoice = "event-1"
        },
        -- 你该怎么办？
        {
            role = 50002,
            say = "story_801605_048"
        },
        -- 我没穿校服
        -- 好想回到学生时代
        {
            menu = {
                {
                    jump = "Story_049_A",
                    text = "story_801605_049_A_001"
                },
                {
                    jump = "Story_049_B",
                    text = "story_801605_049_B_001"
                },
            }
        },
    },
    Story_049_A = {
        -- 我觉得不是这个问题。
        {
            role = 50002,
            say = "story_801605_049_A_002",
            state = "WUNAI",
            roleVoice = "7007"
        },
        {
            jump = "Story_050"
        },
    },
    Story_049_B = {
        -- 现在发出这种感叹也没用。
        {
            role = 50002,
            say = "story_801605_049_B_002",
            state = "WUNAI",
            roleVoice = "7007"
        },
        {
            jump = "Story_050"
        },
    },
    Story_050 = {
        -- 不是学生的人，要怎样才能违反针对学生设立的校纪呢？
        {
            role = 50002,
            say = "story_801605_050",
            state = "YANSU"
        },
        -- 即便把校纪的范围扩大到老师和学校工作人员……
        {
            role = 50002,
            say = "story_801605_051"
        },
        -- 我当过老师哦
        -- 在中央雀院的时候
        {
            menu = {
                {
                    jump = "Story_053",
                    text = "story_801605_052_001"
                },
                {
                    jump = "Story_053",
                    text = "story_801605_052_002"
                },
            }
        },
    },
    Story_053 = {
        -- ……诶？
        {
            role = 50002,
            say = "story_801605_053",
            state = "normal",
            roleVoice = "event-11"
        },
        -- 诶诶诶？！
        {
            role = 50002,
            say = "story_801605_054",
            state = "JINGYA",
            roleVoice = "storyVoice_10057_32"
        },
        {
            commends = {
                {
                    role = 50002,
                    fadeOut = 0.3
                },
                {
                    role = 5000299,
                    fadeIn = 0.3,
                    state = "JINGYA",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                },
            }
        },
        -- 你是说真的吗？你在中央雀院当过老师？！
        {
            role = 5000299,
            say = "story_801605_055",
            state = "JINGYA",
            roleVoice = "storyVoice_10057_19"
        },
        -- 按照雀院的说法应该是“执教”
        -- 不过都是很久以前的事了
        {
            menu = {
                {
                    jump = "Story_056",
                    text = "story_801605_056_001"
                },
                {
                    jump = "Story_056",
                    text = "story_801605_056_002"
                },
            }
        },
    },
    Story_056 = {
        -- …………
        -- …………
        {
            role = 5000299,
            say = "story_801605_057"
        },
        -- 少女像看一个怪物那般盯着我，眼底却逐渐浮现出一丝了然。
        {
            role = 0,
            say = "story_801605_058"
        },
        {
            commends = {
                {
                    role = 5000299,
                    fadeOut = 0.3
                },
                {
                    role = 50002,
                    fadeIn = 0.3,
                    state = "JINGYA",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                },
            }
        },
        -- 难怪……如果是这样，很多事就说得通了。
        {
            role = 50002,
            say = "story_801605_059",
            state = "JINGYA",
            roleVoice = "event-4"
        },
        -- 为什么雀丘战队的几名新人雀士能成长得这么迅速，难怪那个高岭之花般的姐姐会对你情有独钟……
        {
            role = 50002,
            say = "story_801605_060"
        },
        -- 虽然不知道你理解成了什么
        -- 但这件事知道的人并不多哦
        {
            menu = {
                {
                    jump = "Story_062",
                    text = "story_801605_061_001"
                },
                {
                    jump = "Story_062",
                    text = "story_801605_061_002"
                },
            }
        },
    },
    Story_062 = {
        -- 但你刚刚说那是很久以前的事了？
        {
            role = 50002,
            say = "story_801605_062",
            state = "normal"
        },
        -- 我不理解……在麻雀至上的天和市，中央雀院执教的身份受到无比尊崇。
        {
            role = 50002,
            say = "story_801605_063",
            roleVoice = "event-2"
        },
        -- 是发生了什么事，让你不再担任那个职位？
        {
            role = 50002,
            say = "story_801605_064"
        },
        -- 说来话长
        -- 以后有机会再说吧
        {
            menu = {
                {
                    jump = "Story_066",
                    text = "story_801605_065_001"
                },
                {
                    jump = "Story_066",
                    text = "story_801605_065_002"
                },
            }
        },
    },
    Story_066 = {
        -- 以后……我们可能都不会再有交集了。
        {
            role = 50002,
            say = "story_801605_066",
            state = "WUNAI",
            roleVoice = "event-6"
        },
        -- 其实……
        -- 我们可以……
        {
            menu = {
                {
                    jump = "Story_068",
                    text = "story_801605_067_001"
                },
                {
                    jump = "Story_068",
                    text = "story_801605_067_002"
                },
            }
        },
    },
    Story_068 = {
        -- 不可以。
        {
            role = 50002,
            say = "story_801605_068",
            state = "WUNAI"
        },
        -- ……不可以的。
        {
            role = 50002,
            say = "story_801605_069",
            state = "WUNAI"
        },
        -- 椿眼底的神情复杂而忧伤，某种隐约的憧憬被桎梏于沉重的枷锁下，让此刻的表情与言语形成矛盾的互文。
        {
            role = 0,
            say = "story_801605_070"
        },
        -- 呼……
        {
            role = 50002,
            say = "story_801605_071",
            state = "NANGUO",
            roleVoice = "7007"
        },
        -- 好了，回到正题。我们必须要制造一个违反校纪的事件，难点在如何让不是学生的你也能达成这个条件。
        {
            role = 50002,
            say = "story_801605_072",
            state = "normal",
            roleVoice = "event-1"
        },
        -- 以我作为风纪委员的经验而言，大部分情况下，社会人员无法进入校园，自然也无法造成违纪行为。
        {
            role = 50002,
            say = "story_801605_073"
        },
        -- 而特殊情况有：校园祭、运动会、三方面谈……这里面什么行为会违反校纪的同时，又不上升至法律问题呢？
        {
            role = 50002,
            say = "story_801605_074",
            roleVoice = "7008"
        },
        {
            jump = "Story_075_menu"
        }
    },
    Story_075_menu = {
        -- 在校园里涂鸦？
        -- 脱衣服裸奔？
        -- 随地大小便？
        {
            menu = {
                {
                    jump = "Story_075_menu_A",
                    text = "story_801605_075_A_001"
                },
                {
                    jump = "Story_075_menu_B",
                    text = "story_801605_075_B_001"
                },
                {
                    jump = "Story_075_menu_C",
                    text = "story_801605_075_C_001"
                },
            }
        },
    },
    Story_075_menu_A = {
        -- 破坏校园基础设施如果是学生所为，当然可以凭校纪来裁决。但如果是社会人员，还是会协商或报警处理吧？
        {
            role = 50002,
            say = "story_801605_075_A_002",
            state = "YANSU",
            roleVoice = "event-2"
        },
        -- 在校园里涂鸦？
        -- 脱衣服裸奔？
        -- 随地大小便？
        {
            menu = {
                {
                    jump = "Story_075_A_B",
                    text = "story_801605_075_B_001"
                },
                {
                    jump = "Story_075_A_C",
                    text = "story_801605_075_C_001"
                },
            }
        },
    },
    Story_075_menu_B = {
        -- 即便是风纪委员，也都是学生们在担任，什么情况下会让学生去阻止一个在校园里裸奔的恐怖社会人呢？
        {
            role = 50002,
            say = "story_801605_075_B_002",
            state = "WUNAI",
            roleVoice = "event-5"
        },
        -- 在校园里涂鸦？
        -- 脱衣服裸奔？
        -- 随地大小便？
        {
            menu = {
                {
                    jump = "Story_075_B_A",
                    text = "story_801605_075_A_001"
                },
                {
                    jump = "Story_075_B_C",
                    text = "story_801605_075_C_001"
                },
            }
        },
    },
    Story_075_menu_C = {
        -- 请不要那么做。会在你留给我的印象里沾上恶心的东西。
        {
            role = 50002,
            say = "story_801605_075_C_002",
            state = "YANSU",
            roleVoice = "event-10"
        },
        -- 在校园里涂鸦？
        -- 脱衣服裸奔？
        -- 随地大小便？
        {
            menu = {
                {
                    jump = "Story_075_C_A",
                    text = "story_801605_075_A_001"
                },
                {
                    jump = "Story_075_C_B",
                    text = "story_801605_075_B_001"
                },
            }
        },
    },
    Story_075_A_B = {
        -- 即便是风纪委员，也都是学生们在担任，什么情况下会让学生去阻止一个在校园里裸奔的恐怖社会人呢？
        {
            role = 50002,
            say = "story_801605_075_B_002",
            state = "WUNAI",
            roleVoice = "event-5"
        },
        -- 在校园里涂鸦？
        -- 脱衣服裸奔？
        -- 随地大小便？
        {
            menu = {
                {
                    jump = "Story_075_end_C",
                    text = "story_801605_075_C_001"
                },
            }
        },
    },
    Story_075_A_C = {
        -- 请不要那么做。会在你留给我的印象里沾上恶心的东西。
        {
            role = 50002,
            say = "story_801605_075_C_002",
            state = "YANSU",
            roleVoice = "event-10"
        },
        -- 在校园里涂鸦？
        -- 脱衣服裸奔？
        -- 随地大小便？
        {
            menu = {
                {
                    jump = "Story_075_end_B",
                    text = "story_801605_075_B_001"
                },
            }
        },
    },
    Story_075_B_A = {
        -- 破坏校园基础设施如果是学生所为，当然可以凭校纪来裁决。但如果是社会人员，还是会协商或报警处理吧？
        {
            role = 50002,
            say = "story_801605_075_A_002",
            state = "YANSU",
            roleVoice = "event-2"
        },
        -- 在校园里涂鸦？
        -- 脱衣服裸奔？
        -- 随地大小便？
        {
            menu = {
                {
                    jump = "Story_075_end_C",
                    text = "story_801605_075_C_001"
                },
            }
        },
    },
    Story_075_B_C = {
        -- 请不要那么做。会在你留给我的印象里沾上恶心的东西。
        {
            role = 50002,
            say = "story_801605_075_C_002",
            state = "YANSU",
            roleVoice = "event-10"
        },
        -- 在校园里涂鸦？
        -- 脱衣服裸奔？
        -- 随地大小便？
        {
            menu = {
                {
                    jump = "Story_075_end_A",
                    text = "story_801605_075_A_001"
                },
            }
        },
    },
    Story_075_C_A = {
        -- 破坏校园基础设施如果是学生所为，当然可以凭校纪来裁决。但如果是社会人员，还是会协商或报警处理吧？
        {
            role = 50002,
            say = "story_801605_075_A_002",
            state = "YANSU",
            roleVoice = "event-2"
        },
        -- 在校园里涂鸦？
        -- 脱衣服裸奔？
        -- 随地大小便？
        {
            menu = {
                {
                    jump = "Story_075_end_B",
                    text = "story_801605_075_B_001"
                },
            }
        },
    },
    Story_075_C_B = {
        -- 即便是风纪委员，也都是学生们在担任，什么情况下会让学生去阻止一个在校园里裸奔的恐怖社会人呢？
        {
            role = 50002,
            say = "story_801605_075_B_002",
            state = "WUNAI",
            roleVoice = "event-5"
        },
        -- 在校园里涂鸦？
        -- 脱衣服裸奔？
        -- 随地大小便？
        {
            menu = {
                {
                    jump = "Story_075_end_A",
                    text = "story_801605_075_A_001"
                },
            }
        },
    },
    Story_075_end_A = {
        -- 破坏校园基础设施如果是学生所为，当然可以凭校纪来裁决。但如果是社会人员，还是会协商或报警处理吧？
        {
            role = 50002,
            say = "story_801605_075_A_002",
            state = "YANSU",
            roleVoice = "event-2"
        },
        {
            jump = "Story_076"
        },
    },
    Story_075_end_B = {
        -- 即便是风纪委员，也都是学生们在担任，什么情况下会让学生去阻止一个在校园里裸奔的恐怖社会人呢？
        {
            role = 50002,
            say = "story_801605_075_B_002",
            state = "WUNAI",
            roleVoice = "event-5"
        },
        {
            jump = "Story_076"
        },
    },
    Story_075_end_C = {
        -- 请不要那么做。会在你留给我的印象里沾上恶心的东西。
        {
            role = 50002,
            say = "story_801605_075_C_002",
            state = "YANSU",
            roleVoice = "event-10"
        },
        {
            jump = "Story_076"
        },
    },
    Story_076 = {
        -- 我和椿同时陷入了沉默，本以为是一件简单的事情，没想到意外地棘手。
        {
            role = 0,
            say = "story_801605_076"
        },
        -- ……也许可行。
        {
            role = 50002,
            say = "story_801605_077",
            state = "YANSU",
            roleVoice = "storyVoice_10057_801605_1"
        },
        -- 什么？
        {
            menu = {
                {
                    jump = "Story_079",
                    text = "story_801605_078",
                },
            }
        },
    },
    Story_079 = {
        -- 在秀樱学园发生过，虽然其中一方是社会人员，但也被责令一同写了保证书。
        {
            role = 50002,
            say = "story_801605_079",
            state = "WUNAI",
            roleVoice = "storyVoice_10057_801605_2"
        },
        -- 因为性质比较特殊，既没有严重到触及法律底线，也没有轻到可以让校方和家长坐视不管。
        {
            role = 50002,
            say = "story_801605_080",
            roleVoice = "storyVoice_10057_801605_3"
        },
        -- 最后便按照校纪，对两人一同执行了处罚，那两个人也都接受了……
        {
            role = 50002,
            say = "story_801605_081",
            roleVoice = "storyVoice_10057_801605_4"
        },
        -- 这让我很好奇
        -- 他们做了什么？
        {
            menu = {
                {
                    jump = "Story_083",
                    text = "story_801605_082_001"
                },
                {
                    jump = "Story_083",
                    text = "story_801605_082_002"
                },
            }
        },
    },
    Story_083 = {
        -- 你想知道？
        {
            role = 50002,
            say = "story_801605_083",
            state = "normal",
            roleVoice = "storyVoice_10057_801605_5"
        },
        -- 他们当时做的事，现在的我们也能做。
        {
            role = 50002,
            say = "story_801605_084",
            roleVoice = "storyVoice_10057_801605_6"
        },
        -- 不会破坏学校的财产或设施，也没有触及法律底线或损害别人的利益，甚至不需要过多的解释或道具……
        {
            role = 50002,
            say = "story_801605_085",
            roleVoice = "storyVoice_10057_801605_7"
        },
        -- 仅仅是因渴望那愉悦的火花，憧憬着不切实际的幸福幻想，由在一起这件事所萌发的青春冲动所主导……
        {
            role = 50002,
            say = "story_801605_086",
            roleVoice = "storyVoice_10057_801605_8"
        },
        -- 在不合适的场景下对不合适的人，做出了一件不慎被他人所目睹的不合适的行为。
        {
            role = 50002,
            say = "story_801605_087",
            roleVoice = "storyVoice_10057_801605_9"
        },
        -- 就像——
        {
            role = 50002,
            say = "story_801605_088",
            roleVoice = "storyVoice_10057_801605_10"
        },
        {
            commends = {
                {
                    roleOut = 0.3,
                    role = 50002
                },
                {
                    uiDisplay = false
                },
                {
                    phoneBtnDisplay = false
                },
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    scene = "cg_801605_007",
                    transition = "white",
                    time = 2.5,
                    roleOut = true
                },
                {
                    delay = 3
                }
            }
        },
        -- ……这样。
        {
            role = 50002,
            say = "story_801605_089",
            roleVoice = "storyVoice_10057_801605_11"
        },
        -- 唇上传来清凉的触感，宛如薄荷在微风中化开，椿的脸近在咫尺，剔透无瑕，蝶翼般的睫毛轻轻颤动。
        {
            role = 0,
            say = "story_801605_090"
        },
        -- 我不禁想象这样的场景：在某个校园开放日里，身着制服的少女在自己的教室前见到了她所期待的那个人。
        {
            role = 0,
            say = "story_801605_091"
        },
        -- 避开同学与老师的目光，远离人群聚集的集市，在安静的角落里漫步，交谈着彼此的生活近况，然后……
        {
            role = 0,
            say = "story_801605_092"
        },
        -- 在火花闪烁的一瞬间，为人所见。
        {
            role = 0,
            say = "story_801605_093"
        },
        -- 两人共犯的违纪行为。
        {
            role = 50002,
            say = "story_801605_094",
            roleVoice = "storyVoice_10057_801605_12"
        },
        -- 我会遭到处罚，你……也会吗？
        {
            role = 50002,
            say = "story_801605_095",
            roleVoice = "storyVoice_10057_801605_13"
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
                    time = 2
                },
                {
                    delay = 2.5
                },
            }
        },
    },
    Story_SkipTo = {
        {
            commends = {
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
                    scene = "cg_300105_4",
                    transition = "blur",
                    time = 0
                },
                {
                    fadeIn = 0,
                    fadePos = "center",
                    role = 30004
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
            jump = "Story_012"
        }
    }
}
