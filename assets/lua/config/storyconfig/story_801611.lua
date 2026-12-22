return {
    title = "story_801611_title",
    desc = "story_801611_desc",
    chapter_id = "801611",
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
    -- 总延时: 5.5秒
    -- 场景资源
    -- 场景切换资源:
    --   - bg_black
    --   - bg_japanese_room
    --   - cg_801601_001
    --   - cg_801601_002
    --   - cg_801611_1
    -- 滤镜资源:
    --   - bg_black
    Actors = {
        -- 不破真昼？
        [60004] = {
            role_id = 10022,
            name = "story_role_name_doubt_10022",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -50, y = -45}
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
        -- 变身器
        [49999] = {
            role_id = 49999,
            name = "story_role_name_50010",
            custom = "4th_item",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -0, y = -0 }
        },
        -- '变形者'
        -- '四叶草？'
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
        -- '队长立绘'
        [2] = {
            role_id = 2,
            name = "story_role_name_doubt_0",
            sex = 2,
            scale = { x = 0.9, y = 0.9 },
            offset = { x = 0, y = 0 },
            custom = "4th_role_0"
        },
        -- '椿'
        [50002] = {
            role_id = 10057,
            name = "story_role_name_801602",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -150, y = -60 }
        },
        -- '椿_和服'
        [5000201] = {
            role_id = 10057,
            skin_id = 1005701,
            name = "story_role_name_801602",
            sex = 1,
            scale = { x = 0.95, y = 0.95 },
            offset = { x = 20, y = -20 },
            custom = "story_role_1005701",
            custom_head = true
        },
        -- '艾拉'
        [10049] = {
            role_id = 10049,
            sex = 1,
            name = "role_name_10049",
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
            name = "story_role_name_0",
            custom = "4th_role_10049X",
            sex = 1,
            scale = { x = 1.5, y = 1.5 },
            offset = { x = -100, y = -220 }
        },
        -- 银
        [60010] = {
            role_id = 10042,
            name = "story_role_name_doubt_10042",
            sex = 1,
            scale = { x = 0.85, y = 0.85 },
            offset = { x = -90, y = -40 }
        },
        -- 四叶草？
        [60011] = {
            role_id = 60011,
            name = "story_role_name_801614",
            sex = 1,
            scale = {x = 1.2, y = 1.2},
            offset = {x = 0, y = 0},
            custom = "4th_role_6"
        },
        -- '变形者'
        [30004] = {
            role_id = 30004,
            name = "story_role_name_801609",
            sex = 1,
            scale = { x = 0.9, y = 0.9 },
            offset = { x = 0, y = -0 },
            custom = "4th_monster_3"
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
                    scene = "bg_japanese_room",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
                {
                    bgm = "bgm_story_sad",
                    time = 2
                },
                {
                    role = 5000201,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 自摸。双立直，海底捞月，清一色——倍满。
        {
            role = 5000201,
            say = "story_801611_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_1"
                },
                {
                    skipTo = "Story_SkipTo"
                }
            }
        },
        {
            commends = {
                {
                    role = 2,
                    fadeIn = 0,
                    fadePos = "right_4"

                },
                {
                    role = 2,
                    time = 0.5,
                    move = "right_1"
                },
                {
                    role = 5000201,
                    time = 0.5,
                    move = "left_1"
                },
                {
                    delay = 0.7
                },
            }
        },
        -- 还少了一杯口，是三倍满，24000点。
        {
            role = 2,
            say = "story_801611_002"
        },
        -- 一杯口吗？原来如此……
        {
            role = 5000201,
            say = "story_801611_003",
            state = "HAIXIU",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_2"
                }
            }
        },
        -- 谢谢，队长。
        {
            role = 5000201,
            say = "story_801611_004",
            state = "WEIXIAO",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_3"
                }
            }
        },
        -- 弥宵现在已经很厉害了，不仅被麻雀之神眷顾，自身的雀力也已经出类拔萃。
        {
            role = 2,
            say = "story_801611_005"
        },
        -- 想必很快就能成为天下一番，让不破泰治大人刮目相看了吧！
        {
            role = 2,
            say = "story_801611_006"
        },
        -- 爷爷他……会改变对我的看法吗？
        {
            role = 5000201,
            say = "story_801611_007",
            state = "NANGUO",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_4"
                }
            }
        },
        -- 那个时候，明明当着宗家和分家所有人的面，宣称我没有麻雀才能，无法继承家族的荣光和使命。
        {
            role = 5000201,
            say = "story_801611_008",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_5"
                }
            }
        },
        -- 如果我变得比姐姐还厉害、还耀眼……姐姐又该怎么办呢？
        {
            role = 5000201,
            say = "story_801611_009",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_6"
                }
            }
        },
        -- 想必她也会为你感到高兴，十分愿意将家主继承人的身份让你吧！
        {
            role = 2,
            say = "story_801611_010"
        },
        {
            commends = {
                {
                    role = 5000201,
                    time = 0.5,
                    move = "right_1"
                },
                {
                    role = 2,
                    time = 0.5,
                    move = "right_4"
                },
                {
                    role = 2,
                    fadeOut = 0.5
                },
                {
                    role = 60004,
                    fadeIn = 0,
                    fadePos = "left_4"

                },
                {
                    role = 60004,
                    time = 0.5,
                    move = "left_1"
                },
                {
                    delay = 0.7
                },
            }
        },
        -- 是的，妹妹大人。
        {
            role = 60004,
            say = "story_801611_011"
        },
        -- 以前我竟未曾注意，在分家竟然有具备如此天赋的人存在，忽视了你的光芒和价值。
        {
            role = 60004,
            say = "story_801611_012"
        },
        -- 为此，我感到万分抱歉和难过，日后若是选拔家主，我一定会为你发言！
        {
            role = 60004,
            say = "story_801611_013"
        },
        -- 是吗……对姐姐而言，周围人的关注、头顶的冠冕、加身的华袍，原来都是可以随手让出的廉价商品。
        {
            role = 5000201,
            say = "story_801611_014",
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_7"
                }
            }
        },
        -- 我好羡慕，如果这些东西我也能唾手可得，也就能像你一样毫不在乎地施舍给弱者了吧。
        {
            role = 5000201,
            say = "story_801611_015",
            state = "WEIXIAO",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_8"
                }
            }
        },
        {
            commends = {
                {
                    role = 60004,
                    time = 0.5,
                    move = "left_4"
                },
                {
                    role = 60004,
                    fadeOut = 0.5
                },
                {
                    role = 5000201,
                    time = 0.5,
                    move = "left_1"

                },
                {
                    role = 60011,
                    fadeIn = 0,
                    fadePos = "right_4"

                },
                {
                    role = 60011,
                    time = 0.5,
                    move = "right_1"
                },
                {
                    delay = 0.7
                },
            }
        },
        -- 喵呜~王女大人！猫为你准备了可口的下午茶和点心喵！希望你能喜欢喵！
        {
            role = 60011,
            say = "story_801611_016"
        },
        -- 你的“王女大人”不是姐姐吗？她在那呢。
        {
            role = 5000201,
            say = "story_801611_017",
            state = "normal",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_9"
                }
            }
        },
        -- 从现在起猫就是你的专属女仆了喵！你就是猫的王女大人喵！
        {
            role = 60011,
            say = "story_801611_018"
        },
        {
            commends = {
                {
                    role = 60011,
                    action = "jump",
                    time = 0.3,
                    count = 1
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 诶？那是什么——喵呜啊！
        {
            role = 60011,
            say = "story_801611_019"
        },
        {
            commends = {
                {
                    role = 60011,
                    time = 0.5,
                    move = "right_4"
                },
                {
                    role = 60011,
                    fadeOut = 0.5
                },
                {
                    role = 5000201,
                    time = 0.5,
                    move = "right_1"

                },
                {
                    role = 30004,
                    fadeIn = 0,
                    fadePos = "left_4"

                },
                {
                    role = 30004,
                    time = 0.5,
                    move = "left_1"
                },
                {
                    delay = 0.8
                },
            }
        },
        -- 呜嗷嗷嗷嗷嗷嗷！！！
        {
            role = 30004,
            say = "story_801611_020",
            commends = {
                {
                    role = 5000201,
                    state = "YANSU"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- ——！！！
        {
            role = 5000201,
            say = "story_801611_021",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_10"
                }
            }
        },
        {
            commends = {
                {
                    role = 60010,
                    time = 0.5,
                    move = "left_1"

                },
                {
                    filter = "white",
                    layer = "forward",
                    time = 0.3,
                },
                {
                    soundEffect = "se_sword_4",
                },
                {
                    delay = 0.5
                },
                {
                    role = 30004,
                    fadeOut = 0
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 主公勿惊，愚下在此，当保主公安全无虞！
        {
            role = 60010,
            say = "story_801611_022"
        },
        -- 姐姐的“影子”，那个忍者，不过……
        {
            role = 5000201,
            say = "story_801611_023",
            state = "normal",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_11"
                }
            }
        },
        -- 队长，她的主公是你才对吧，就这么背叛了没关系吗？
        {
            role = 5000201,
            say = "story_801611_024",
            state = "WEIXIAO",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_12"
                }
            }
        },
        {
            commends = {
                {
                    role = 60010,
                    time = 0.5,
                    move = "left_4"
                },
                {
                    role = 60010,
                    fadeOut = 0.5
                },
                {
                    role = 5000201,
                    time = 0.5,
                    move = "left_1"

                },
                {
                    role = 2,
                    fadeIn = 0,
                    fadePos = "right_4"

                },
                {
                    role = 2,
                    time = 0.5,
                    move = "right_1"
                },
                {
                    delay = 0.7
                },
            }
        },
        -- 你是我最疼爱的雀士，只要是你喜欢的，不用说忍者，就算是我的心也给你。
        {
            role = 2,
            say = "story_801611_025"
        },
        -- 油嘴滑舌……%s可不会说出这种恶心的话来。
        {
            role = 5000201,
            say = "story_801611_026",
            nameInject = true,
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_13"
                }
            }
        },
        {
            commends = {
                {
                    role = 2,
                    time = 0.5,
                    move = "right_4"
                },
                {
                    role = 2,
                    fadeOut = 0.5
                },
                {
                    role = 5000201,
                    time = 0.5,
                    move = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 不、不会吗……？
        -- 确实不会
        {
            menu = {
                {
                    jump = "Story_027_A",
                    text = "story_801611_027_A_001"
                },
                {
                    jump = "Story_027_B",
                    text = "story_801611_027_B_001"
                },
            }
        },
    },
    Story_027_A = {
        -- 那个人理性睿智、成熟稳重，怎么会像个自以为是的高中生一样，轻浮地讲着晨间档恋爱节目里的腻歪台词。
        {
            role = 5000201,
            say = "story_801611_027_A_002",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_14"
                }
            }
        },
        -- 虽然偶尔也会露出笨笨的、单纯的一面，说出一些惊人的奇怪话语，但是……就是很可爱很真诚。
        {
            role = 5000201,
            say = "story_801611_027_A_003",
            state = "HAIXIU",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_15"
                }
            }
        },
        -- 一点也不像这个假货，满嘴甜言蜜语，实则空虚做作。
        {
            role = 5000201,
            say = "story_801611_027_A_004",
            state = "HAIXIU",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_16"
                }
            }
        },
        {
            jump = "Story_028"
        },
    },
    Story_027_B = {
        -- 这句话倒是有几分像了，那个人总是这样，惜字如金，喜欢用简短的语句表达出精确的意思。
        {
            role = 5000201,
            say = "story_801611_027_B_002",
            state = "JINGYA",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_17"
                }
            }
        },
        -- 让人感觉又理性又稳重，忍不住想要去依赖。虽然偶尔也会说些奇怪的话，但反而显得风趣幽默。
        {
            role = 5000201,
            say = "story_801611_027_B_003",
            state = "HAIXIU",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_18"
                }
            }
        },
        -- 一点也不像这个假货，满嘴阿谀奉承，实则空洞虚无。
        {
            role = 5000201,
            say = "story_801611_027_B_004",
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_19"
                }
            }
        },
        {
            jump = "Story_028"
        },
    },
    Story_028 = {
        -- 你口中的那个人
        -- 该不会是我吧……？
        {
            menu = {
                {
                    jump = "Story_029",
                    text = "story_801611_028_001"
                },
                {
                    jump = "Story_029",
                    text = "story_801611_028_002"
                },
            }
        },
    },
    Story_029 = {
        -- 自作多情，怎么可能——
        {
            role = 5000201,
            say = "story_801611_029",
            state = "YANSU",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_20"
                }
            }
        },
        -- …………
        -- …………
        {
            role = 5000201,
            say = "story_801611_030",
            state = "JINGYA",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_21"
                }
            }
        },
        -- 诶？%s？诶诶诶？！？！
        {
            role = 5000201,
            say = "story_801611_031",
            nameInject = true,
            state = "HAIXIU",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_801611_22"
                }
            }
        },
        {
            commends = {
                {
                    role = 5000201,
                    time = 0.3,
                    move = "right_4"
                },
                {
                    role = 5000201,
                    fadeOut = 0.3
                },
                {
                    delay = 0.5
                },
            }
        },
        -- 少女提起和服裙摆——逃跑了！
        {
            role = 0,
            say = "story_801611_032"
        },
        -- 等等！
        -- （追上去）
        {
            menu = {
                {
                    jump = "Story_033",
                    text = "story_801611_033_001"
                },
                {
                    jump = "Story_033",
                    text = "story_801611_033_002"
                },
            }
        },
    },
    Story_033 = {
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_japanese_room",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 2
                },
                {
                    role = 5000201,
                    fadeIn = 0,
                    fadePos = "left_4",
                    state = "NANGUO"
                },
                {
                    role = 5000201,
                    time = 0.7,
                    move = "left_2"
                },
                {
                    delay = 1.0
                },
                {
                    delay = 1.0
                },
            }
        },
        -- （喘息）哈……哈……
        {
            role = 5000201,
            say = "story_801611_034",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_23"
                }
            }
        },
        {
            commends = {
                {
                    role = 5000201,
                    time = 0.7,
                    move = "center"
                },
                {
                    delay = 1
                }
            }
        },
        -- 别……别追了……我穿着和服……跑不快……
        {
            role = 5000201,
            say = "story_801611_035",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_24"
                }
            }
        },
        -- 那你倒是别跑啊
        -- 你的变身器还在我这呢
        {
            menu = {
                {
                    jump = "Story_037",
                    text = "story_801611_036_001"
                },
                {
                    jump = "Story_037",
                    text = "story_801611_036_002"
                },
            }
        },
    },
    Story_037 = {
        -- （深呼吸）呼……
        {
            role = 5000201,
            say = "story_801611_037",
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_25"
                }
            }
        },
        -- 你……你怎么找到我的？
        {
            role = 5000201,
            say = "story_801611_038",
            state = "HAIXIU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_26"
                }
            }
        },
        -- 答案不是显而易见吗
        -- 是你让我找到你的
        {
            menu = {
                {
                    jump = "Story_040",
                    text = "story_801611_039_001"
                },
                {
                    jump = "Story_040",
                    text = "story_801611_039_002"
                },
            }
        },
    },
    Story_040 = {
        -- 在Lv逆转，我遇到危险的时候扔给我的信标变身器也好。
        {
            role = 1,
            say = "story_801611_040"
        },
        -- 在Lv酒店，我们失散的时候放在走廊上留给我的线索也好。
        {
            role = 1,
            say = "story_801611_041"
        },
        -- 我想，你一定是真心喜欢它吧，而它，就是你给我的“暗号”。
        {
            role = 1,
            say = "story_801611_042"
        },
        {
            commends = {
                {
                    role = 49999,
                    fadeIn = 0.5,
                    fadePos = "center",
                    state = "duck"
                },
                {
                    delay = 1.5
                },
                {
                    role = 49999,
                    fadeOut = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 你是在嘲笑我吗？明明装作没看懂，自己一个人逃走就可以了。
        {
            role = 5000201,
            say = "story_801611_043",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_27"
                }
            }
        },
        -- 回来做什么，嘲笑我的幼稚趣味，看我出糗？
        {
            role = 5000201,
            say = "story_801611_044",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_28"
                }
            }
        },
        -- %s，你……从什么时候开始看的？
        {
            role = 5000201,
            say = "story_801611_045",
            nameInject = true,
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_29"
                }
            }
        },
        -- 从你算番错误开始
        -- 从你没看到一杯口开始
        {
            menu = {
                {
                    jump = "Story_046_A",
                    text = "story_801611_046_A_001"
                },
                {
                    jump = "Story_046_B",
                    text = "story_801611_046_B_001"
                },
            }
        },
    },
    Story_046_A = {
        -- （低声）竟然就那么看着，也不出声……
        {
            role = 5000201,
            say = "story_801611_046_A_002",
            state = "HAIXIU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_30"
                }
            }
        },
        {
            jump = "Story_047"
        },
    },
    Story_046_B = {
        -- 请忘了那件事！
        {
            role = 5000201,
            say = "story_801611_046_B_002",
            state = "HAIXIU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_31"
                }
            }
        },
        {
            jump = "Story_047"
        },
    },
    Story_047 = {
        -- …………
        -- …………
        {
            role = 5000201,
            say = "story_801611_047",
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_32"
                }
            }
        },
        -- 所以，你全部都看见了。
        {
            role = 5000201,
            say = "story_801611_048",
            state = "normal",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_33"
                }
            }
        },
        -- 明明是高中生却喜欢幼稚的小玩具，身为风纪委员却找借口故意违规，穿着覆面铠甲说着尴尬的台词。
        {
            role = 5000201,
            say = "story_801611_049",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_34"
                }
            }
        },
        -- 连简单的牌型都能算错，毫无麻雀才能，却还妄想着那些根本不属于自己的东西，对姐姐怀着丑陋的嫉妒。
        {
            role = 5000201,
            say = "story_801611_050",
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_35"
                }
            }
        },
        -- 姐姐拥有的那些东西我也想拥有，给姐姐的爱我也想得到，这样无耻的我……这样难堪的我……
        {
            role = 5000201,
            say = "story_801611_051",
            state = "NANGUO",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_36"
                }
            }
        },
        -- 全都被你……看见了……
        {
            role = 5000201,
            say = "story_801611_052",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_37"
                }
            }
        },
        -- 泪水从少女的眼角滑过脸庞，尴尬、自卑、羞耻、痛苦……数之不尽的情绪在此刻奔涌而出。
        {
            role = 0,
            say = "story_801611_053"
        },
        -- 我明白你的感受
        -- 因为我也和你一样
        {
            menu = {
                {
                    jump = "Story_055",
                    text = "story_801611_054_001"
                },
                {
                    jump = "Story_055",
                    text = "story_801611_054_002"
                },
            }
        },
    },
    Story_055 = {
        -- 诶？你和我……一样？
        {
            role = 5000201,
            say = "story_801611_055",
            state = "JINGYA",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_38"
                }
            }
        },
        -- 这种事情……怎么可能。
        {
            role = 5000201,
            say = "story_801611_056",
            state = "NANGUO",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_39"
                }
            }
        },
        -- 我说过吧，过去我也是雀院的执教之一，但我如今已经不是了。
        {
            role = 1,
            say = "story_801611_057"
        },
        -- 我输给了式部神人，不仅是一场对局，更是输给了自己。
        {
            role = 1,
            say = "story_801611_058"
        },
        -- 我遵守承诺，从那以后远离雀坛，再不参加任何比赛。
        {
            role = 1,
            say = "story_801611_059"
        },
        -- 式部神人……姐姐的老师？你和他竟然有过这样的约定？
        {
            role = 5000201,
            say = "story_801611_060",
            state = "JINGYA",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_40"
                }
            }
        },
        -- 难道说……这就是你身为“队长”，却从来不亲自上场比赛的原因？
        {
            role = 5000201,
            say = "story_801611_061",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_41"
                }
            }
        },
        -- 没错，我至今仍恪守着这个约定，不过式部也在不久后宣布退役就是了。
        {
            role = 1,
            say = "story_801611_062"
        },
        -- 但我不甘心，因为输给他，我失去了一切，在看到他的学生，也就是真昼夺冠的表现后……
        {
            role = 1,
            say = "story_801611_063",
            commends = {
                {
                    role = 5000201,
                    state = "normal"
                }
            }
        },
        -- 我忍不住想，要是自己也能培养出这样的弟子就好了啊。
        {
            role = 1,
            say = "story_801611_064"
        },
        -- 所以你创立了雀丘战队，招募那些有天赋但却并未成名的人成为自己的雀士……
        {
            role = 5000201,
            say = "story_801611_065",
            state = "normal",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_42"
                }
            }
        },
        -- 但不完全是因为这个理由
        -- 听起来也许像狡辩
        {
            menu = {
                {
                    jump = "Story_067",
                    text = "story_801611_066_002"
                },
                {
                    jump = "Story_067",
                    text = "story_801611_066_001"
                },
            }
        },
    },
    Story_067 = {
        -- 最初是清美和环奈主动请求我来指导她们，我“顺势而为”地组建了这支战队。
        {
            role = 1,
            say = "story_801611_067"
        },
        -- 很狡猾不是吗？虽然我确实是被她们的才能和热情所打动，但不可否认，我心底仍旧藏着那些自私的想法。
        {
            role = 1,
            say = "story_801611_068"
        },
        -- 说出来甚至会让人觉得可笑，一个没有明星雀士的野流战队，一个没有头衔和荣誉的队长……
        {
            role = 1,
            say = "story_801611_069"
        },
        -- 却妄图挑战由传奇雀士式部神人执教的顶级战队帝皇，和现役最强的雀士不破真昼。
        {
            role = 1,
            say = "story_801611_070"
        },
        -- 说到底——
        {
            role = 1,
            say = "story_801611_071"
        },
        -- 椿
        -- 我们一样啊
        {
            menu = {
                {
                    jump = "Story_073",
                    text = "story_801611_072_002"
                },
                {
                    jump = "Story_073",
                    text = "story_801611_072_001"
                },
            }
        },
    },
    Story_073 = {
        -- …………
        {
            role = 5000201,
            say = "story_801611_073",
            state = "JINGYA",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_43"
                }
            }
        },
        -- 我不叫椿……
        {
            role = 5000201,
            say = "story_801611_074",
            state = "NANGUO",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_44"
                }
            }
        },
        -- 我叫弥宵——不破弥宵！
        {
            role = 5000201,
            say = "story_801611_075",
            sayRoleName = "ROLE_YAYOI_NAME_1",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_45"
                }
            }
        },
        -- 和我一起逃离这里吧
        -- ——弥宵！
        {
            menu = {
                {
                    jump = "Story_077",
                    text = "story_801611_076_001"
                },
                {
                    jump = "Story_077",
                    text = "story_801611_076_002"
                },
            }
        },
    },
    Story_077 = {
        -- 嗯！嗯！%s，我和你一起——
        {
            role = 5000201,
            say = "story_801611_077",
            nameInject = true,
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_46"
                }
            }
        },
        -- 确定要这么做吗，十三号？
        {
            role = 30007,
            say = "story_801611_078",
            sayRoleName = "story_role_name_0"
        },
        -- 诶？
        {
            role = 5000201,
            say = "story_801611_079",
            state = "JINGYA",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_47"
                }
            }
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    role = 10049,
                    fadeIn = 0,
                    fadePos = "right_4"
                },
                {
                    role = 10049,
                    time = 0.5,
                    move = "right_1"
                },
                {
                    role = 5000201,
                    time = 0.5,
                    move = "left_1"
                },
                {
                    delay = 0.8
                }
            }
        },
        -- 一只胳膊轻巧地环住了我的脖子，耳边拂过温热的鼻息。
        {
            role = 0,
            say = "story_801611_080"
        },
        -- 你不是已经在这里得到自己想要的一切了？
        {
            role = 10049,
            say = "story_801611_081",
            state = "WEIXIAO"
        },
        -- 回去之后，无论是姐姐的尊敬啦、众人的关注啦还是队长的宠爱啦，这些可就通——通——消失不见啦！
        {
            role = 10049,
            say = "story_801611_082",
            state = "KAIXIN"
        },
        -- 你要知道，你喜欢的这个人啊，在现实里可是超级万人迷呢！
        {
            role = 10049,
            say = "story_801611_083"
        },
        -- 无论是在这里独处的时候，还是在地下室制造的梦境里，队长都会只看着你、宠着你一个人。
        {
            role = 10049,
            say = "story_801611_084",
            state=  "WEIXIAO"
        },
        -- 可在现实中，你还能争得过别人吗？十三号，独属于你的%s，可是会轻而易举地被别人夺走哦？
        {
            role = 10049,
            say = "story_801611_085",
            nameInject = true
        },
        {
            commends = {
                {
                    role = 10049,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 5000201,
                    fadeOut = 0.3
                },
                {
                    role = 2,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 弥宵！我绝不会将目光放在别人身上！你永远是我最珍爱的雀士！
        {
            role = 2,
            say = "story_801611_086"
        },
        {
            commends = {
                {
                    role = 2,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 10049,
                    fadeIn = 0.5,
                    fadePos = "right_1"

                },
                {
                    role = 5000201,
                    fadeIn = 0.5,
                    fadePos = "left_1",
                    state = "WUNAI"
                },
                {
                    delay = 0.7
                },
            }
        },
        -- …………
        {
            role = 5000201,
            say = "story_801611_087",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_48"
                }
            }
        },
        -- 我可以说两句话吗？
        -- 这个事情实际上——
        {
            menu = {
                {
                    jump = "Story_088",
                    text = "story_801611_088_001"
                },
                {
                    jump = "Story_088",
                    text = "story_801611_088_002"
                },
            }
        },
    },
    Story_088 = {
        {
            commends = {
                {
                    role = 10049,
                    time = 0.3,
                    move = "center",
                    state=  "KAIXIN"
                },
                {
                    delay = 0.2
                },
                {
                    role = 5000201,
                    time = 0.3,
                    move = "left_4"
                },
                {
                    role = 5000201,
                    fadeOut = 0.3
                },
                {
                    delay = 0.6
                },
            }
        },
        -- 抱歉，不可以！你说话比精神控制还好使，说什么别人就信什么……
        {
            role = 10049,
            say = "story_801611_089"
        },
        -- 果然，还是不能让你活下去。
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 10049
                },
                {
                    fadeIn = 0,
                    role = 1004966,
                    fadePos = "center"
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            role = 1004966,
            say = "story_801611_090"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    bgm = "amb_heart_quite",
                    time = 1
                },
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 0.5,
                    color = { 0, 0, 0, 0.5 }
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 刺骨的寒冷沿着我的脊背升起，在假艾拉的手触碰到我的脖子时抵达了极限——那是再清晰不过的杀意。
        {
            role = 0,
            say = "story_801611_091"
        },
        -- 刹那间，我手中的信标变身器生出一股灼热的温度，假艾拉表情骤然变化。
        {
            role = 0,
            say = "story_801611_092",
            gray = "none"
        },
        -- 好痛……十三号的能量？！
        {
            role = 1004966,
            say = "story_801611_093"
        },
        {
            commends = {
                {
                    filter = "",
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 她松开了我，向一旁退去，我必须抓住这个机会——
        {
            role = 0,
            say = "story_801611_094"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    role = 1004966,
                    fadeOut = 0.3
                },
                {
                    role = 5000201,
                    fadeIn = 0.3,
                    fadePos = "center",
                    state = "YANSU"
                },
                {
                    delay = 0.3
                }
            }
        },
        -- （向着弥宵的方向——）
        -- （扔出信标变身器！）
        {
            menu = {
                {
                    jump = "Story_095",
                    text = "story_801611_095_001"
                },
                {
                    jump = "Story_095",
                    text = "story_801611_095_002"
                },
            }
        },
    },
    Story_095 = {
        -- 弥宵，接住！
        {
            role = 1,
            say = "story_801611_096"
        },
        -- 变身器……
        {
            role = 5000201,
            say = "story_801611_097",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_49"
                }
            }
        },
        {
            commends = {
                {
                    role = 1004966,
                    fadeIn = 0,
                    fadePos = "right_4",
                },
                {
                    role = 1004966,
                    time = 0.3,
                    move = "right_1"
                },
                {
                    action = "shake",
                    role = 5000201,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.3
                },
            }
        },
        -- 截胡！
        {
            role = 1004966,
            say = "story_801611_098",
        },
        -- 假艾拉的身形如箭矢般射出，伸长手臂，眨眼便要将信标变身器握入手中。
        {
            role = 0,
            say = "story_801611_099"
        },
        -- ……来。
        {
            role = 5000201,
            say = "story_801611_100",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_50"
                }
            }
        },
        -- 哎？
        {
            role = 1004966,
            say = "story_801611_101",
        },
        {
            commends = {
                {
                    role = 5000201,
                    action = "shake",
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 随着弥宵的一声轻语，信标变身器从假艾拉即将合拢的手心飞出，被弥宵稳稳接住。
        {
            role = 0,
            say = "story_801611_102"
        },
        -- 信标骑士——变身！！！
        {
            role = 5000201,
            say = "story_801611_103",
            state = "YANSU",
            commends = {
                {
                    bgm = "bgm_heroRider",
                    time = 2
                },
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_52"
                },
                {
                    delay = 2.6
                }
            }
        },
        {
            commends = {
                {
                    scene = "white",
                    time = 0.5,
                    transition = "blur"
                },
                {
                    delay = 0.5
                },
                {
                    filter = "white",
                    layer = "forward",
                    time = 0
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
                }
            }
        },
        -- 打击犯罪、对抗邪恶！驰骋于天和市的银色魅影！
        {
            role = 50004,
            say = "story_801611_104",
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
                            time = 5.5,
                            focal = 1.8
                        }
                    }
                },
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_53"
                },
                {
                    delay = 6.8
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
                    delay = 1.3
                },
                {
                    shot = {
                        {
                            path = {86},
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
        -- 我，正义的英雄，信标骑士刃椿！让所有的黑暗，都消失在黎明之前！
        {
            role = 50004,
            say = "story_801611_105",
            commends = {
                {
                    filter = "",
                    time = 0.5
                },
                {
                    shot = {
                        {
                            path = {130},
                            type = "curve",
                            time = 10,
                            focal = 1.8
                        }
                    }
                },
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_54"
                },
                {
                    delay = 11.5
                }
            }
        },
        -- ——接受制裁吧，暗俑！
        {
            role = 50004,
            say = "story_801611_109",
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
                    scene = "bg_japanese_room",
                    time = 0.5,
                    transition = "blur",
                    roleOut = false
                },
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_55"
                },
                {
                    delay = 3.3
                }
            }
        },
        -- 登场台词居然不止一种
        -- 但是好帅！
        {
            menu = {
                {
                    jump = "Story_111",
                    text = "story_801611_110_001"
                },
                {
                    jump = "Story_111",
                    text = "story_801611_110_002"
                },
            }
        },
    },
    Story_111 = {
        {
            commends = {
                {
                    role = 1004966,
                    fadeIn = 0,
                    fadePos = "right_4"

                },
                {
                    role = 1004966,
                    time = 0.3,
                    move = "right_1"
                },
                {
                    role = 50004,
                    time = 0.3,
                    move = "left_1"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 啧！我才不叫“暗俑”！
        {
            role = 1004966,
            say = "story_801611_111",
            state = "WUNAI"
        },
        -- 我是第七号信标，我的名字叫——
        {
            role = 1004966,
            say = "story_801611_112"
        },
        {
            commends = {
                {
                    filter = "white",
                    layer = "forward",
                    time = 0.2,
                },
                {
                    delay = 0.2
                },
                {
                    scene = "cg_801606_001",
                    transition = "normal",
                    time = 0.0,
                    roleOut = true
                },
                {
                    delay = 0.1
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 谁管你叫什么！
        {
            role = 50004,
            say = "story_801611_113",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_56"
                }
            }
        },
        -- 唔额！
        {
            role = 1004966,
            say = "story_801611_114"
        },
        {
            commends = {
                
                {
                    filter = "white",
                    layer = "forward",
                    time = 0.3,
                },
                {
                    delay = 0.5
                },
                {
                    scene = "bg_japanese_room",
                    transition = "normal",
                    time = 0.0,
                    roleOut = true
                },
                {
                    role = 50004,
                    fadeIn = 0,
                    fadePos = "center"
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 假艾拉……或者该称她为第七号，话没说完便被信标骑士飞驰而来一拳击飞。
        {
            role = 0,
            say = "story_801611_115"
        },
        -- 在砸碎几堵和室的墙壁后，她的身影消失在了坍塌的废墟中。
        {
            role = 0,
            say = "story_801611_116"
        },
        -- 她还好吗？
        -- 没……没了？
        {
            menu = {
                {
                    jump = "Story_118",
                    text = "story_801611_117_002"
                },
                {
                    jump = "Story_118",
                    text = "story_801611_117_001"
                },
            }
        },
    },
    Story_118 = {
        -- 气息消失，看来已被消灭了。
        {
            role = 50004,
            say = "story_801611_118",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_57"
                }
            }
        },
        -- 变身解除。
        {
            role = 50004,
            say = "story_801611_119",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_58"
                },
                {
                    pauseBgm = true,
                    time = 1
                }
            }
        },
        {
            commends = {
                {
                    filter = "white",
                    layer = "forward",
                    time = 0.5,
                },
                {
                    delay = 1
                },
                {
                    fadeOut = 0,
                    role = 50004
                },
                {
                    role = 5000201,
                    fadeIn = 0,
                    fadePos = "center",
                    state = "WUNAI"
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 那个，%s……
        {
            role = 5000201,
            say = "story_801611_120",
            nameInject = true,
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_59"
                }
            }
        },
        -- 可以叫我“队长”
        -- 如果你想的话
        {
            menu = {
                {
                    jump = "Story_122",
                    text = "story_801611_121_002"
                },
                {
                    jump = "Story_122",
                    text = "story_801611_121_001"
                },
            }
        },
    },
    Story_122 = {
        -- ……诶？
        {
            role = 5000201,
            say = "story_801611_122",
            state = "JINGYA",
            commends = {
                {
                    bgm = "bgm_tomoshibi",
                    time = 2
                },
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_60"
                }
            }
        },
        -- 这……这句话的意思，是要我加入你的队伍吗？
        {
            role = 5000201,
            say = "story_801611_123",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_61"
                }
            }
        },
        -- 可我并不是雀士呀，都没有在联盟注册，即便是“刃椿”的雀士ID，也是在三途的帮忙下才注册成功。
        {
            role = 5000201,
            say = "story_801611_124",
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_62"
                }
            }
        },
        -- 如果不是作为你的雀士叫你那个称呼，又有什么意义？
        {
            role = 5000201,
            say = "story_801611_125",
            state = "NANGUO",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_63"
                }
            }
        },
        -- 那就从零开始好了
        -- 那就去注册好了
        {
            menu = {
                {
                    jump = "Story_127",
                    text = "story_801611_126_002"
                },
                {
                    jump = "Story_127",
                    text = "story_801611_126_001"
                },
            }
        },
    },
    Story_127 = {
        -- 我有信心教会你麻雀的所有技巧，有信心将你培养成一名真正的雀士。
        {
            role = 1,
            say = "story_801611_127"
        },
        -- 作为你的队长、你的执教、你的朋友或者任何你所希望的人。
        {
            role = 1,
            say = "story_801611_128"
        },
        -- “任何”？
        {
            role = 5000201,
            say = "story_801611_129",
            state = "normal",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_64"
                }
            }
        },
        -- 任何
        -- 当然这只是个夸大的说法
        {
            menu = {
                {
                    jump = "Story_130_B",
                    text = "story_801611_130_B_001"
                },
                {
                    jump = "Story_130_A",
                    text = "story_801611_130_A_001"
                },
            }
        },
    },
    Story_130_A = {
        -- 你明明那样说了。
        {
            role = 5000201,
            say = "story_801611_130_A_002",
            state = "NANGUO",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_65"
                }
            }
        },
        -- 不过……算了。
        {
            role = 5000201,
            say = "story_801611_130_A_003",
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_66"
                }
            }
        },
        -- 谁让那个人是你呢。
        {
            role = 5000201,
            say = "story_801611_130_A_004",
            state = "HAIXIU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_67"
                }
            }
        },
        -- （深呼吸）
        {
            role = 5000201,
            say = "story_801611_130_A_005",
            state = "normal",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_68"
                }
            }
        },
        -- 队长。
        {
            role = 5000201,
            say = "story_801611_130_A_006",
            state = "HAIXIU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_69"
                }
            }
        },
        {
            jump = "Story_131"
        },
    },
    Story_130_B = {
        -- 我会当真的……
        {
            role = 5000201,
            say = "story_801611_130_B_002",
            state = "HAIXIU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_70"
                }
            }
        },
        -- 我不像你想得那么……纯良，一旦尝到了甜头，就会忍不住想要更多，说不定会让你厌恶。
        {
            role = 5000201,
            say = "story_801611_130_B_003",
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_71"
                }
            }
        },
        -- 所以……不要轻易地对我许下无限制的承诺啊。
        {
            role = 5000201,
            say = "story_801611_130_B_004",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_72"
                }
            }
        },
        -- ——队长。
        {
            role = 5000201,
            say = "story_801611_130_B_005",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_73"
                }
            }
        },
        {
            jump = "Story_131"
        },
    },
    Story_131 = {
        -- 那么现在
        -- 要跟我一起回去吗？
        {
            menu = {
                {
                    jump = "Story_132",
                    text = "story_801611_131_001"
                },
                {
                    jump = "Story_132",
                    text = "story_801611_131_002"
                },
            }
        },
    },
    Story_132 = {
        -- 当然！
        {
            role = 5000201,
            say = "story_801611_132",
            state = "KAIXIN",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_74"
                }
            }
        },
        -- 只要找到并打破梦影灯，我们就能切出到来此之前的层级，我会立刻想办法来与你会合，然后我们——
        {
            role = 5000201,
            say = "story_801611_133",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_75"
                }
            }
        },
        -- 真令人嫉妒呢。
        {
            role = 30007,
            say = "story_801611_134",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    silentAll = true
                },
                {
                    role = 5000201,
                    state = "YANSU"
                }
            }
        },
        -- 在我耳后传来幽灵般的轻语。
        {
            role = 0,
            say = "story_801611_135"
        },
        -- 暗俑——队长小心！！！
        {
            role = 5000201,
            say = "story_801611_136",
            state = "YANSU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_76"
                }
            }
        },
        -- todo:艾拉切换
        {
            commends = {
                {
                    role = 1004966,
                    fadeIn = 0.3,
                    fadePos = "center",
                },
                {
                    role = 5000201,
                    fadeOut = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 也请你记住我的名字吧，它叫作——
        {
            role = 1004966,
            say = "story_801611_137",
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
            say = "story_801611_138",
            sayRoleName = "story_role_name_801615"
        },
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 0.3,
                    roleOut = true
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
        -- 第七号伸手在我肩上轻轻一推，我失去平衡地往后退去，却骤然一脚踩空——
        {
            role = 0,
            say = "story_801611_139"
        },
        -- 开始了不受控制地急剧下坠！
        {
            role = 0,
            say = "story_801611_140"
        },
        {
            jump = "Story_141"
        }
    },
    Story_141 = {
        -- 弥宵、第七号、和室……一切景象都飞快地离我而去，我甚至无法理解自己究竟在向何处坠落。
        {
            role = 0,
            say = "story_801611_141"
        },
        -- 混乱之中，我感到无法呼吸，缺氧导致眼前愈发黑暗，意识也逐渐陷入混沌……
        {
            role = 0,
            say = "story_801611_142"
        },
        -- （开启防护服紧急供氧系统）
        {
            menu = {
                {
                    jump = "Story_144",
                    text = "story_801611_143",
                    lockPlotId4Anniv = 10
                },
            }
        },
    },
    Story_144 = {
        -- 随着某种隐约的嗡鸣声，氧气重新在密封的防护服内部出现。
        {
            role = 0,
            say = "story_801611_144",
            commends = {
                {
                    bgm = "se_indoor_breathing_heavy",
                    time = 2
                }
            }
        },
        -- 我不确定自己是否还活着。
        {
            role = 0,
            say = "story_801611_145"
        },
        -- 呼吸声摩擦着封闭的塑胶材质防护服在耳边回荡，从自己口鼻中呼出的灼热水汽不断扑面而来。
        {
            role = 0,
            say = "story_801611_146"
        },
        -- 起初，我以为自己还没睁开眼睛，抑或身处黑暗之中，直到护目镜边缘泛起朦胧的光晕。
        {
            role = 0,
            say = "story_801611_147"
        },
        -- 于是我拼命扭转身体，在无所依靠的虚空中向着光线传来的方向望去，然后，我看到了——
        {
            role = 0,
            say = "story_801611_148"
        },
        {
            commends = {
                {
                    filter = "white",
                    layer = "forward",
                    time = 1.0,
                    -- color = { 255, 255, 255, 1 },
                },
                {
                    delay = 1.5
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    scene = "cg_801601_002",
                    transition = "normal",
                    time = 0.0,
                    roleOut = true
                },
                {
                    delay = 2
                }
            }
        },
        -- 蔚星。
        {
            role = 0,
            say = "story_801611_149",
            commends = {
                {
                    bgm = "bgm_space_dread",
                    time = 2
                }
            }
        },
        -- 巨大的引力正将我拽入这颗苍蓝星球的怀抱，此刻的我如同一颗流星，然而它却令我想到一个恐怖的事实——
        {
            role = 0,
            say = "story_801611_150"
        },
        -- 我是否也会像流星一般，在即将迎来的大气层中，因摩擦产生的高温化作一团火球……燃烧殆尽？
        {
            role = 0,
            say = "story_801611_151"
        },
        -- 我说过……
        {
            role = 50004,
            say = "story_801611_152",
            sayRoleName = "ROLE_YAYOI_NAME_1",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_77"
                }
            }
        },
        {
            commends = {
                {
                    scene = "cg_801611_2",
                    transition = "blur",
                    time = 0.5,
                    roleOut = true
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 我会保护你的。
        {
            role = 50004,
            say = "story_801611_153",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801611_78"
                }
            }
        },
        -- 银色的金属铠甲反射着太阳的流光，一双有力的手臂将我箍紧，紧接着，奇异的防护屏障在周围展开。
        {
            role = 0,
            say = "story_801611_154"
        },
        -- 宇宙中一切都悄无声息，我与变身为信标骑士的弥宵隔着各自的面罩相望，她向我点了点头。
        {
            role = 0,
            say = "story_801611_155"
        },
        {
            commends = {
                {
                    filter = "white",
                    layer = "forward",
                    time = 1.0,
                },
                {
                    delay = 1.5
                }
            }
        },
        -- 随后，周围开始迅速变亮，屏障边缘闪耀出致命的等离子辉光，明亮的大气层近在眼前。
        {
            role = 0,
            say = "story_801611_156"
        },
        -- 在这笼罩一切的沉默与火焰中，我与弥宵紧紧相拥，向着蔚星——
        {
            role = 0,
            say = "story_801611_157"
        },
        -- 一同坠入。
        {
            role = 0,
            say = "story_801611_158"
        },
        {
            jump = "Story_end_10"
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
                    pauseBgm =true,
                    time = 1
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
                    delay = 2
                },
            }
        },
        {
            jump = "Story_141"
        }
    },
    Story_end_10 = {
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
                    scene = "cg_4th_end_10_jp",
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
