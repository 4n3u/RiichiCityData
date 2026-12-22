return {
    title = "story_801601_title",
    desc = "story_801601_desc",
    chapter_id = "801601",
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
        },
        [3000201] = {
            name = "story_role_name_801602",
            sign = "story_801602_079_001",
            head = "starLink_head_3000201",
            bg = "starLink_bg_3000201",
        },
        [300301] = {
            name = "role_name_10049",
            head = "starLink_head_3000301",
        }
    },
    Actors = {
        -- '工作人员'
        [30001] = {
            role_id = 30004,
            name = "story_role_name_801606",
            sex = 1,
            custom = "npc_30006"
        },
        -- '旁白'
        -- '绘芽子'
        [1003604] = {
            role_id = 10036,
            skin_id = 1003604,
            sex = 1,
            name = "role_name_10036",
            scale = { x = 1, y = 1 },
            offset = { x = -50, y = -70 }
        },

        -- 绘芽子_必杀技
        [1003699] = {
            role_id = 10036,
            skin_id = 1003604,
            sex = 1,
            name = "role_name_10036",
            scale = { x = 2, y = 2 },
            offset = { x = -50, y = -970 }
        },
        -- '艾拉'
        [10049] = {
            role_id = 10049,
            sex = 1,
            name = "role_name_10049",
            scale = { x = 1, y = 1 },
            offset = { x = -100, y = -20 }
        },
        -- '艾拉'
        [1004903] = {
            role_id = 10049,
            skin_id = 1004903,
            sex = 1,
            name = "role_name_10049",
            scale = { x = 1, y = 1 },
            offset = { x = -100, y = -120 }
        },
        -- 艾拉_贴脸
        [1004999] = {
            role_id = 10049,
            sex = 1,
            name = "role_name_10049",
            scale = { x = 1.5, y = 1.5 },
            offset = { x = -100, y = -120 }
        },
        -- '艾拉（电话）'
        -- '？？？'
        [10057] = {
            role_id = 10057,
            name = "story_role_name_0",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -150, y = -60 }
        },
        [0] = {
            role_id = 0,
            sex = 2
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
                    delay = 1.0
                },
            }
        },
        -- ……
        {
            role = 0,
            say = "story_801601_001",
            commends = {
                {
                    bgm = "se_indoor_breathing_heavy",
                    time = 2
                },
                {
                    sayDisplay = true,
                },
                {
                    uiDisplay = true
                },
                {
                    skipTo = "Story_SkipTo"
                }
            }
        },
        -- …………
        {
            role = 0,
            say = "story_801601_002"
        },
        -- 呼吸声摩擦着封闭的塑胶材质防护服在耳边回荡，从自己口鼻中呼出的灼热水汽不断扑面而来。
        {
            role = 0,
            say = "story_801601_003"
        },
        -- 起初，我以为自己还没睁开眼睛，抑或身处黑暗之中，直到护目镜边缘泛起朦胧的的光晕。
        {
            role = 0,
            say = "story_801601_004"
        },
        -- 于是我拼命扭转身体，在无所依靠的虚空中向着光线传来的方向望去，
        {
            role = 0,
            say = "story_801601_005"
        },
        -- 然后，我看到了——
        {
            role = 0,
            say = "story_801601_006"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    filter = "white",
                    -- color = {255,255,255,1},
                    time = 2.8,
                    layer = "forward"
                },
                {
                    delay = 3
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "cg_801601_001",
                    time = 0
                },
                {
                    filter = "",
                    time = 3
                },
                {
                    delay = 2
                },
                {
                    bgm = "bgm_space_dread",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        -- 蔚星。
        {
            role = 0,
            say = "story_801601_007",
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
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    filter = "white",
                    -- color = {255,255,255,1},
                    time = 2.8,
                    layer = "forward"
                },
                {
                    delay = 3
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 3
                },
                {
                    scene = "bg_amusement_part_night",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 1003699,
                    fadePos = "center"
                },
                {
                    soundEffect = "se_mech_landing_heavy_metalCrunch"
                },
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    delay = 1
                }
            }
        },
        -- ？！
        {
            role = 0,
            say = "story_801601_008",
            commends = {
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    sayDisplay = true
                }
            }
        },
        {
            commends = {
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1
                },
            }
        },
        -- 一个巨大的不明机械造物坠落在我身前，发出的轰然巨响将我从迷思中拉回现实。
        {
            role = 0,
            say = "story_801601_009",
            gray = "none",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        -- 我回想起自己此刻正在一番街主题乐园等待某人的约会，
        {
            role = 0,
            say = "story_801601_010_001",
            gray = "none",
        },
        -- 可是……这又是什么？
        {
            role = 0,
            say = "story_801601_010_002",
            gray = "none",
        },
        {
            commends = {
                {
                    soundEffect = "se_mech_landing_heavy_metalCrunch"
                },
                {
                    filter = "white",
                    color = { 255, 255, 255, 1 },
                    time = 0.7,
                    layer = "forward"
                },
                {
                    delay = 0.7
                },
                {
                    fadeOut = 0,
                    role = 1003699
                },
                {
                    fadeIn = 0,
                    role = 1003604,
                    fadePos = "center",
                    state = "WEIXIAO"
                },
                {
                    delay = 0.3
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
        -- 队长队长！果然是你！
        {
            role = 1003604,
            say = "story_801601_011",
            roleVoice = "storyVoice_10036_4"
        },
        {
            menu = {
                {
                    text = "story_801601_012_001",
                    jump = "Story_013"
                },
                {
                    text = "story_801601_012_002",
                    jump = "Story_013"
                },
            }
        },
    },
    Story_013 = {
        -- 刚才绘芽子正在表演飞行特技，机甲忽然发出生物特征识别提示，然后绘芽子就一个俯冲飞过来啦！
        {
            role = 1003604,
            say = "story_801601_013",
            commends = {
                {
                    bgm = "bgm_daily",
                    time = 2
                },
            }
        },
        -- 快看，这是绘芽子最新研发的乐园表演用特种飞行机甲试做型兔子0号！
        {
            role = 1003604,
            say = "story_801601_014",
            roleVoice = "storyVoice_10036_1"
        },
        -- 配备了超强的动力系统、灵活的四肢关节、高强度合金材料、蜂巢式导弹发射器还有符合绘芽子审美的外观！
        {
            role = 1003604,
            say = "story_801601_015"
        },
        -- 这可是绘芽子的得意之作呢！队长是不是觉得绘芽子超厉害！
        {
            role = 1003604,
            say = "story_801601_016"
        },
        -- 刚刚是不是有个危险的东西飘过去了？
        -- 确定这是乐园表演用的机甲？
        {
            menu = {
                {
                    jump = "Story_018",
                    text = "story_801601_017_001"
                },
                {
                    jump = "Story_018",
                    text = "story_801601_017_002"
                },
            }
        },
    },
    Story_018 = {
        -- 绘芽子致力于创造出伟大的科技产品，看到这么完美的平台框架，当然会忍不住往里边多塞一点东西啦！
        {
            role = 1003604,
            say = "story_801601_018"
        },
        -- ——拜托千万别告诉乐园的工作人员！
        {
            role = 1003604,
            say = "story_801601_019"
        },
        -- 真的没问题吗……
        -- 可是……
        {
            menu = {
                {
                    jump = "Story_021",
                    text = "story_801601_020_001"
                },
                {
                    jump = "Story_021",
                    text = "story_801601_020_002"
                },
            }
        },
    },
    Story_021 = {
        -- 不如这样，就让绘芽子带队长在乐园上飞一圈——不，两圈！这可是对其他游客绝对禁止的事项哦！
        {
            role = 1003604,
            say = "story_801601_021",
            roleVoice = "storyVoice_10036_3"
        },
        -- 在见识到兔子0号的魅力后，想必队长就会同意帮绘芽子保守秘密了吧！
        {
            role = 1003604,
            say = "story_801601_022"
        },
        -- 真的不是因为安全问题才绝对禁止的吗……？
        {
            role = 0,
            say = "story_801601_023"
        },
        -- 说起来，这个机甲具有飞行能力？难道说……
        {
            role = 0,
            say = "story_801601_024"
        },
        -- 你的这个机甲……
        -- 能带着我上太空吗？
        {
            menu = {
                {
                    jump = "story_004",
                    text = "story_801601_025_001"
                },
                {
                    jump = "story_004",
                    text = "story_801601_025_002"
                },
            }
        },
    },
    story_004 = {
        -- 诶？队长想去太空吗？！
        {
            role = 1003604,
            say = "story_801601_026",
            roleVoice = "storyVoice_10036_8"
        },
        -- 很遗憾，这种事情做不到！在不同高度飞行所需的设计指标完全不同，兔子0号只是一个低空飞行器而已哦！
        {
            role = 1003604,
            say = "story_801601_027"
        },
        -- 我想也是……
        {
            role = 1,
            say = "story_801601_028"
        },
        -- 冷泉小姐你原来在这！
        {
            role = 30001,
            say = "story_801601_029"
        },
        -- ？！
        {
            role = 1003604,
            say = "story_801601_030",
            commends = {
                {
                    action = "shake",
                    role = 1003604,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 拜托你赶快回到表演区域！
        {
            role = 30001,
            say = "story_801601_031"
        },
        -- 糟糕，要让工作人员生气了，
        {
            role = 1003604,
            say = "story_801601_032",
            roleVoice = "storyVoice_10036_7"
        },
        -- 绘芽子得赶快回去，只能等下次再带着队长飞跃乐园了！
        {
            role = 1003604,
            say = "story_801601_033",
        },
        -- 队长一定要等绘芽子的电话，晚些时候再来找你！
        {
            role = 1003604,
            say = "story_801601_034"
        },
        {
            commends = {
                {
                    filter = "white",
                    color = { 255, 255, 255, 1 },
                    time = 0.7,
                    layer = "forward"
                },
                {
                    delay = 0.7
                },
                {
                    role = 1003604,
                    fadeOut = 0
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
        -- 真是厉害的科技……
        {
            role = 0,
            say = "story_801601_035"
        },
        -- 咦？
        {
            role = 0,
            say = "story_801601_036"
        },
        {
            commends = {
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    fadeIn = 0.5,
                    role = 10057,
                    fadePos = "center"
                },
                {
                    delay = 1
                },
                -- 表情变更,
                -- 动作变更
                {
                    action = "shake",
                    role = 10057,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.4
                },
                {
                    move = "right_4",
                    role = 10057,
                    time = 0.5,
                },
                {
                    fadeOut = 0.5,
                    role = 10057
                },
                {
                    delay = 1
                }
            }
        },
        -- 走开了……一个不认识的女孩子。
        {
            role = 0,
            say = "story_801601_037_001",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        -- 刚才是在看我吗，还是在看绘芽子的兔子0号？
        {
            role = 0,
            say = "story_801601_037_002",
        },
        -- 看到了！
        {
            role = 10049,
            say = "story_801601_038",
            sayRoleName = "story_role_name_0"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    fadeIn = 0,
                    role = 1004999,
                    fadePos = "center_down"
                },
                {
                    move = "center",
                    role = 1004999,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 队——长！~☆
        {
            role = 1004999,
            say = "story_801601_039",
            roleVoice = "6009"
        },
        -- 艾拉
        {
            menu = {
                {
                    jump = "Story_041",
                    text = "story_801601_040"
                },
            }
        },
    },
    Story_041 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1004999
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
        -- 抱歉让你久等啦！明明是我邀请你来的，但一直被工作耽搁着脱不开身。
        {
            role = 10049,
            say = "story_801601_041",
            sayRoleName = "role_name_10049",
            state = "JINGYA",
            roleVoice = "7003"
        },
        -- 本来想说换身休闲装再和队长一起约会，但待会儿可能还有临时演出要增加，只能这样就跑过来了。
        {
            role = 10049,
            say = "story_801601_042",
            state = "HAIXIU"
        },
        -- 没关系
        -- 我也是刚到
        {
            menu = {
                {
                    jump = "Story_044",
                    text = "story_801601_043_001"
                },
                {
                    jump = "Story_044",
                    text = "story_801601_043_002"
                },
            }
        },
    },
    Story_044 = {
        -- 时间急迫，我们赶快开始吧！这个乐园非常大，今天来不及逛完了，嗯……先从最近的那个摩天轮开始怎样？
        {
            role = 10049,
            say = "story_801601_044",
            state = "KAIXIN",
        },
        -- 可以是可以
        -- 但排队的人似乎很多
        {
            menu = {
                {
                    jump = "Story_046",
                    text = "story_801601_045_001"
                },
                {
                    jump = "Story_046",
                    text = "story_801601_045_002"
                },
            }
        },
    },
    Story_046 = {
        -- 哼哼，
        {
            role = 10049,
            say = "story_801601_046",
            staet = "WEIXIAO",
            roleVoice = "storyVoice_10049_17",
            gray = "none",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10049
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1004999,
                    fadePos = "center",
                    state = "KAIXIN"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 这种事情队长就不用担心啦，跟我来！
        {
            role = 1004999,
            say = "story_801601_047",
            state = "KAIXIN"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        },
        -- 艾拉牵起我的手，向着队列的另一个方向走去，走进员工通道，畅通无阻地到达了队列的最前端。
        {
            role = 0,
            say = "story_801601_048"
        },
        {
            commends = {
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        },
        -- 看，咻地一下就到啦！很方便对吧？
        {
            role = 1004999,
            say = "story_801601_049",
            roleVoice = "7004"
        },
        -- 这就是特权吗
        -- 没想到这么快
        {
            menu = {
                {
                    jump = "Story_051",
                    text = "story_801601_050_001"
                },
                {
                    jump = "Story_051",
                    text = "story_801601_050_002"
                },
            }
        },
    },
    Story_051 = {
        -- 我还从来没有体验过慢慢排队的感觉，本来是想趁这次机会和队长一起体验下的，但是——
        {
            role = 1004999,
            say = "story_801601_051",
            state = "normal"
        },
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
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 布朗小姐！太好了，你在这！
        {
            role = 30001,
            say = "story_801601_052",
            commends = {
                {
                    role = 1004999,
                    state = "WUNAI"
                }
            }
        },
        -- ……出现了。
        {
            role = 1004999,
            say = "story_801601_053",
            roleVoice = "7007"
        },
        -- 十分抱歉打扰您休息，琼斯小姐意外受伤了，需要您去帮忙垫场！
        {
            role = 30001,
            say = "story_801601_054"
        },
        -- 哎？既然是这样那就没办法了……
        {
            role = 1004999,
            say = "story_801601_055",
            state = "JINGYA",
            roleVoice = "7006"
        },
        -- 队长，看来我们的约会计划又要推迟了。
        {
            role = 1004999,
            say = "story_801601_056",
            state = "WUNAI",
            roleVoice = "storyVoice_10049_5"
        },
        -- 工作更重要
        -- 我等你
        {
            menu = {
                {
                    jump = "Story_058",
                    text = "story_801601_057_001"
                },
                {
                    jump = "Story_058",
                    text = "story_801601_057_002"
                },
            }
        },
    },
    Story_058 = {
        -- 不过都已经到这了，队长就先上摩天轮转一圈吧！拜托工作人员照顾一下队长啦！
        {
            role = 1004999,
            say = "story_801601_058",
            state = "KAIXIN"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1004999
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10049,
                    fadePos = "center",
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 那么，待会儿见，结束后给你打电话~☆
        {
            role = 10049,
            say = "story_801601_059"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 10049,
                    time = 0.5
                },
                {
                    fadeOut = 0.5,
                    role = 10049
                },
                {
                    delay = 1
                },
                {
                    move = "center",
                    role = 30001,
                    time = 0.5
                },
                {
                    delay = 1
                }
            }
        },
        -- 这位……队长？请走这边，我带您上摩天轮。
        {
            role = 30001,
            say = "story_801601_060"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 1,
                    layer = "forward"
                },
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    fadeOut = 1,
                    role = 30001
                },
                {
                    delay = 2
                }
            }
        },
        -- 在工作人员的带领下，我一个人走进了摩天轮轿厢。
        {
            role = 0,
            say = "story_801601_061"
        },
        -- 但出乎意料的是——
        {
            role = 0,
            say = "story_801601_062"
        },
        -- 嘿咻！赶上啦！
        {
            role = 1004903,
            say = "story_801601_063",
            roleVoice = "storyVoice_10049_7"
        },
        -- 咦？
        {
            menu = {
                {
                    jump = "Story_008",
                    text = "story_801601_064"
                },
            }
        },
    },
    --跳转到这
    Story_008 = {
        {
            commends = {
                {
                    uiDisplay = false
                },
                {
                    scene = "cg_801601_003",
                    transition = "normal",
                    time = 0
                },
                {
                    bgm = "bgm_ferrisWheel",
                    time = 2
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        -- 仅仅离去两分钟后，在摩天轮轿厢即将关闭之前闯入进来的，是完全换了一副打扮的艾拉。
        {
            role = 0,
            say = "story_801601_065"
        },
        -- 一副惊讶的表情呢，没想到我会跳上来？
        {
            role = 1004903,
            say = "story_801601_066",
            roleVoice = "storyVoice_10049_17"
        },
        -- 还是说，队长更希望独自享受身处高空的宁静时光，不想被谁打搅？
        {
            role = 1004903,
            say = "story_801601_067",
            roleVoice = "7007"
        },
        -- 你不是——
        -- 刚刚——
        {
            menu = {
                {
                    jump = "Story_069",
                    text = "story_801601_068_001"
                },
                {
                    jump = "Story_069",
                    text = "story_801601_068_002"
                },
            }
        },
    },
    Story_069 = {
        -- 摩天轮开始上升啦！
        {
            role = 1004903,
            say = "story_801601_069",
            roleVoice = "7020"
        },
        -- ……？
        {
            menu = {
                {
                    jump = "Story_071",
                    text = "story_801601_070"
                },
            }
        },
    },
    Story_071 = {
        -- 快看！那边正在游行！哇，好大的玩偶！白白的，头上还长着蓝色的角！真可爱！
        {
            role = 1004903,
            say = "story_801601_071"
        },
        -- 哎，那个过山车马上要爬到最高点了——俯冲！呜呼！哈哈，他们脸上的表情好有意思！
        {
            role = 1004903,
            say = "story_801601_072",
            roleVoice = "storyVOice_10049_14"
        },
        -- 咦？那个铁罐头是怎么回事？竟然飞起来了！有个人在里面驾驶吗？真了不起！
        {
            role = 1004903,
            say = "story_801601_073"
        },
        -- 我说……
        -- 工作没关系吗？
        {
            menu = {
                {
                    jump = "Story_075",
                    text = "story_801601_074_001"
                },
                {
                    jump = "Story_075",
                    text = "story_801601_074_002"
                },
            }
        },
    },
    Story_075 = {
        -- ……队长。
        {
            role = 1004903,
            say = "story_801601_075",
            roleVoice = "storyVoice_10049_19"
        },
        -- 我就在你眼前。
        {
            role = 1004903,
            say = "story_801601_076"
        },
        -- ……
        -- ……？
        {
            menu = {
                {
                    jump = "story_078",
                    text = "story_801601_077_001"
                },
                {
                    jump = "story_078",
                    text = "story_801601_077_002"
                },
            }
        },
    },
    story_078 = {
        -- 一副弄不明白的样子呢，我其实想说的是，我很开心。
        {
            role = 1004903,
            say = "story_801601_078"
        },
        -- 抛开令人烦恼的工作，空出属于自己的时间，和心爱的人一起待在不被打扰的摩天轮里。
        {
            role = 1004903,
            say = "story_801601_079"
        },
        -- 只想沉浸在这种氛围中，不去考虑任何别的事情，明明这么显而易见……
        {
            role = 1004903,
            say = "story_801601_080"
        },
        -- 但是队长，却什么也看不出来呢。连同我的心情、想法、计划还有——
        {
            role = 1004903,
            say = "story_801601_081",
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    delay = 0.2
                },
                {
                    bgm = "se_phone_vibrate",
                    time = 0.5
                },
                {
                    delay = 2
                }
            }
        },
        -- 抱歉
        -- 我的电话
        {
            menu = {
                {
                    jump = "Story_083",
                    text = "story_801601_082_001"
                },
                {
                    jump = "Story_083",
                    text = "story_801601_082_002"
                },
            }
        },
    },
    Story_083 = {
        -- 没关系哟，我不介意有人打扰我们的约会，其实我心里想的是：快点，快点接起来呀，一定会很有趣！
        {
            role = 1004903,
            say = "story_801601_083",
            roleVoice = "7005"
        },
        -- 艾拉说的没错。我无法看透她的想法。她的言语中透着一丝微弱的异样，就像正在默听的人试图掩盖牌型。
        {
            role = 0,
            say = "story_801601_084"
        },
        -- 在等什么？对方可能要挂了哦。我说的都是真话啦，我们是不会说谎的。
        {
            role = 1004903,
            say = "story_801601_085"
        },
        -- （等待铃声结束）
        -- （查看手机）
        {
            menu = {
                {
                    jump = "Story_A",
                    text = "story_801601_A_001",
                    lockPlotId4Anniv = 1
                },
                {
                    jump = "Story_B",
                    text = "story_801601_B_001",

                },
            }
        },
    },
    Story_A = {
        -- …………
        {
            role = 1004903,
            say = "story_801601_A_002",
            commends = {
                {
                    skipTo = "Story_end_1"
                },
                {
                    uiDisplay = true
                }
            }
        },
        -- （等待铃声结束）
        {
            role = 1004903,
            say = "story_801601_A_003"
        },
        -- ……………………
        {
            role = 1004903,
            say = "story_801601_A_004"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 怎么不接呢，万一是很重要的电话该怎么办？
        {
            role = 1004903,
            say = "story_801601_A_005"
        },
        -- 在和人约会的时候
        -- 接电话不礼貌
        {
            menu = {
                {
                    jump = "Story_A_007",
                    text = "story_801601_A_006_001"
                },
                {
                    jump = "Story_A_007",
                    text = "story_801601_A_006_002"
                },
            }
        },
    },
    Story_A_007 = {
        -- 嗯，说的没错呢！
        {
            role = 1004903,
            say = "story_801601_A_007"
        },
        -- 队长，我们到最高点了哦。
        {
            role = 1004903,
            say = "story_801601_A_008",
            roleVoice = "6009"
        },
        -- 从这里能够一直望到海边的高塔，另一边能望到深山里的古建筑。
        {
            role = 1004903,
            say = "story_801601_A_009"
        },
        -- 这座城市，还有这个世界，果然非常美丽啊！
        {
            role = 1004903,
            say = "story_801601_A_010",
            roleVoice = "storyVoice_10049_13"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    -- color = { 255, 255, 255, 1 },
                    time = 1.5,
                    layer = "forward"
                },
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_amusement_part_night",
                    time = 0,
                    transition = "normal"
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        -- 一落地，艾拉就匆匆离开了，说是还有工作要继续。
        {
            role = 0,
            say = "story_801601_A_011"
        },
        -- 那么现在……
        {
            role = 0,
            say = "story_801601_A_012"
        },
        -- 队——长~☆
        {
            role = 10049,
            say = "story_801601_A_013",
            roleVoice = "storyVOice_10049_18",
            gray = "none"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    fadeIn = 0,
                    role = 1004999,
                    fadePos = "center_down"
                },
                {
                    move = "center",
                    role = 1004999,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 艾拉？
        -- 你不是刚刚才离开？
        {
            menu = {
                {
                    jump = "Story_A_015",
                    text = "story_801601_A_014_001"
                },
                {
                    jump = "Story_A_015",
                    text = "story_801601_A_014_002"
                },
            }
        },
    },
    Story_A_015 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1004999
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
        -- 那边已经不需要我帮忙了哦！琼斯小姐伤得并不严重，处理好伤口马上就重新回到场内继续表演了！
        {
            role = 10049,
            say = "story_801601_A_015"
        },
        -- 本想着赶快把这个消息告诉队长，但是打电话你没接，难道是被摩天轮上的景色给惊呆了？
        {
            role = 10049,
            say = "story_801601_A_016",
            state = "WUNAI",
            roleVoice = "7007"
        },
        -- 队长在那上面……都看见了什么呢？
        {
            role = 10049,
            say = "story_801601_A_017",
            state = "WEIXIAO"
        },
        -- ……
        -- ？
        {
            menu = {
                {
                    jump = "Story_A_019",
                    text = "story_801601_A_018_001"
                },
                {
                    jump = "Story_A_019",
                    text = "story_801601_A_018_002"
                },
            }
        },
    },
    Story_A_019 = {
        -- 我意识到了自己和艾拉言语间的细微错位。
        {
            role = 0,
            say = "story_801601_A_019"
        },
        -- （取出手机）
        -- （查看刚才的未接来电）
        {
            menu = {
                {
                    jump = "Story_A_021",
                    text = "story_801601_A_020_001"
                },
                {
                    jump = "Story_A_021",
                    text = "story_801601_A_020_002"
                },
            }
        },
    },
    Story_A_021 = {
        {
            commends = {
                {
                    filter = "bg_black",
                    color = { 0, 0, 0, 1 },
                    time = 1.5,
                    layer = "forward"
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_801601_A_021"
        },
        -- 怎么了，队长，你的脸色看起来……有些奇怪？不……该说是有些差吗？
        {
            role = 10049,
            say = "story_801601_A_022"
        },
        -- 难道是恐高？没问题吧，需不需要找个地方坐一坐？
        {
            role = 10049,
            say = "story_801601_A_023"
        },
        -- 如果刚刚在摩天轮上给我打电话的人是艾拉，那……
        {
            role = 0,
            say = "story_801601_A_024"
        },
        -- 坐在我面前的女孩又是谁？
        {
            role = 0,
            say = "story_801601_A_025"
        },
        -- 在这之后，我一直观察着艾拉的举动，但她没有再表现过任何异常。
        {
            role = 0,
            say = "story_801601_A_026"
        },
        -- 在忐忑不安地与她的约会中，这次的主题乐园之旅平淡地结束了。
        {
            role = 0,
            say = "story_801601_A_027"
        },
        {
            jump = "Story_end_1"
        }
    },
    Story_end_1 = {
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
                    scene = "cg_4th_end_1_jp",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_ferrisWheel",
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
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "cg_4th_end_1_change_jp",
                    transition = "blur",
                    time = 0.1
                },
                {
                    delay = 0.1
                },
                {
                    scene = "cg_4th_end_1_jp",
                    transition = "blur",
                    time = 0.1
                },
                {
                    delay = 0.1
                },
                {
                    scene = "cg_4th_end_1_change_jp",
                    transition = "blur",
                    time = 0.1
                },
                {
                    delay = 0.2
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 0.1
                },
                {
                    delay = 0.2
                }
            }
        }
    },
    Story_B = {
        {
            commends = {
                {
                    phoneActive = true,
                    phoneClose = true,
                    phoneView = "CallPage",
                    accountID = 300301,
                    phonePopup = false
                },
                {
                    phoneOffset = { x = -600, y = 0 }
                },
                {
                    skipTo = "",
                },
                {
                    uiDisplay = true
                }
            }
        },
        -- 在看清屏幕的第一眼，我的反应是不可能。但随即又想到，是否可能有别的人拿着艾拉的手机在打电话？
        {
            role = 0,
            say = "story_801601_B_002"
        },
        -- 怎么了，队长？再不接起来，对方说不定会挂了哦~
        {
            role = 1004903,
            say = "story_801601_B_003"
        },
        -- 你的手机还在吗？
        -- 该不会是什么恶作剧？
        {
            menu = {
                {
                    jump = "Story_B_005",
                    text = "story_801601_B_004_001"
                },
                {
                    jump = "Story_B_005",
                    text = "story_801601_B_004_002"
                },
            }
        },
    },
    Story_B_005 = {
        -- 呵呵呵呵……
        {
            role = 1004903,
            say = "story_801601_B_005",
            roleVoice = "storyVoice_10049_13"
        },
        -- 谁知道呢~
        {
            role = 1004903,
            say = "story_801601_B_006"
        },
        -- （接起电话）
        {
            menu = {
                {
                    jump = "Story_B_008",
                    text = "story_801601_B_007"
                },
            }
        },
    },
    Story_B_008 = {
        {
            commends = {
                {
                    soundEffect = "se_phone_hang_up"
                },
                {
                    pauseBgm = true,
                    time = 0
                },
                -- todo：手机切换
                {
                    phoneView = "CalllPage2",
                    accountID = 300301,
                }
            }
        },
        -- 嗨~☆队长！这么久才接电话，是不是在上面玩得很开心呀？
        {
            role = 10049,
            say = "story_801601_B_008",
            sayRoleName = "story_role_name_doubt_10049",
            roleVoice = "storyVoice_10049_18"
        },
        -- 咦？
        -- 等等，这是……
        {
            menu = {
                {
                    jump = "Story_B_010",
                    text = "story_801601_B_009_001"
                },
                {
                    jump = "Story_B_010",
                    text = "story_801601_B_009_002"
                },
            }
        },
    },
    Story_B_010 = {
        {
            commends = {
                {
                    phoneActive = false
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 我抬头看了眼对面，艾拉分明就在那里坐着，可听筒里的声音又是怎么回事？
        {
            role = 0,
            say = "story_801601_B_010"
        },
        {
            commends = {
                -- todo：手机切换
                {
                    phoneActive = true,
                    phoneView = "CalllPage2",
                    accountID = 300301,
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 那边已经不需要我帮忙了哦！琼斯小姐伤得并不严重，处理好伤口马上就重新回到场内继续表演了！
        {
            role = 10049,
            say = "story_801601_B_011"
        },
        -- 我正站在摩天轮下面的音乐喷泉这里，队长往这边瞧瞧，能看到我吗？在招手的那个就是！
        {
            role = 10049,
            say = "story_801601_B_012"
        },
        -- 音乐喷泉啊，要从门边往下才能看得清楚呢。
        {
            role = 1004903,
            say = "story_801601_B_013",
        },
        -- 队长旁边有人吗，我好像听见说话声了？该不会——呜哇哇！
        {
            role = 10049,
            say = "story_801601_B_014",
            roleVoice = "storyVoice_10049_6"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 1.5,
                    layer = "forward"
                },
                {
                    phoneActive = false
                },
                {
                    delay = 1.5
                }
            }
        },
        -- 听筒中忽然传出的尖叫声令我不安地站了起来，下意识地走到门边往下看去。
        {
            role = 0,
            say = "story_801601_B_015"
        },
        -- 怎么了？
        -- 没事吧？
        {
            menu = {
                {
                    jump = "Story_B_017",
                    text = "story_801601_B_016_001"
                },
                {
                    jump = "Story_B_017",
                    text = "story_801601_B_016_002"
                },
            }
        },
    },
    Story_B_017 = {
        -- 没事没事，喷泉突然溅了我一身，光顾着给队长招手，没注意水喷过来了哈哈哈……
        {
            role = 10049,
            say = "story_801601_B_017"
        },
        -- 呀！队长我好像看到你了！我的眼神真不错！你看到我了吗？这里这里！
        {
            role = 10049,
            say = "story_801601_B_018"
        },
        -- ……咦？你身后那个是谁啊？
        {
            role = 10049,
            say = "story_801601_B_019"
        },
        -- 在我回头的刹那，一股巨大的力量将我推了出去，本该锁紧的轿厢门豁然洞开，随后——
        {
            role = 0,
            say = "story_801601_B_020"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    scene = "cg_801601_003",
                    transition = "normal",
                    time = 0
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 0.5
                },
                {
                    filter = "bg_black",
                    time = 0.3,
                    layer = "forward"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 起飞啦！
        {
            role = 1004903,
            say = "story_801601_B_021"
        },
        -- 一定要活着回来啊，队长！否则——
        {
            role = 1004903,
            say = "story_801601_B_022"
        },
        -- 就成安全事故啦！
        {
            role = 1004903,
            say = "story_801601_B_023"
        },
        -- ……………………
        -- ……………………
        {
            role = 0,
            say = "story_801601_B_024"
        },
        -- 看起来……我似乎……
        {
            role = 0,
            say = "story_801601_B_025"
        },
        -- 又被卷入了神秘事件中。
        {
            role = 0,
            say = "story_801601_B_026"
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
                    delay = 2
                },
            }
        },

        {
            jump = "Story_008"
        }
    }
}
