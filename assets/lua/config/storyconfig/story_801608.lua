return {
    title = "story_801608_title",
    desc = "story_801608_desc",
    chapter_id = "801608",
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
                "storyLink_801602_2",
                "storyLink_801606_1",
            }
        },
    },
    -- 场景资源
    -- 场景切换资源:
    --   - bg_black
    --   - bg_hotel_room_danger
    --   - bg_reverse
    --   - cg_801608_1
    --   - cg_801608_2
    --   - cg_801608_3
    -- 滤镜资源:
    --   - bg_black
    Actors = {
        -- 小黄鸭
        [49999] = {
            role_id = 49999,
            name = "story_role_name_50010",
            custom = "4th_item",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -0, y = -0 }
        },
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
        -- '暗影'
        [60001] = {
            role_id = 60001,
            name = "story_role_name_0",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "4th_monster_5"
        },
        -- '暗影集群'
        [60002] = {
            role_id = 60002,
            name = "story_role_name_0",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = 0 },
            custom = "4th_monster_5"
        },
        -- '一色清美？'
        [60003] = {
            role_id = 60003,
            name = "story_role_name_doubt_10001",
            sex = 1,
            scale = { x = 0.8, y = 0.8 },
            offset = { x = -80, y = -0 },
            custom = "4th_role_10001"
        },
        -- '不破真昼？''
        [60004] = {
            role_id = 10022,
            name = "story_role_name_doubt_10022",
            sex = 1,
            scale = { x = 1.3, y = 1.3 },
            offset = { x = -50, y = -40 },
            custom = "4th_role_10022_2"
        },
        -- '钰烛？'
        [60005] = {
            role_id = 60005,
            name = "story_role_name_doubt_10024",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 30, y = 50 },
            custom = "4th_role_10024"
        },
        -- 白子？
        [60006] = {
            role_id = 60006,
            name = "story_role_name_doubt_10041_1",
            sex = 1,
            scale = { x = 1.25, y = 1.25 },
            offset = { x = -35, y = 240 },
            custom = "4th_role_10041_1",
        },
        -- 黑子？
        [60007] = {
            role_id = 60007,
            name = "story_role_name_doubt_10041_2",
            sex = 1,
            scale = { x = 0.9, y = 0.9 },
            offset = { x = -155, y = -40 },
            custom = "4th_role_10041_2",
            custom_head = true
        },
        -- '塞拉菲娜？
        [60008] = {
            role_id = 10051,
            name = "story_role_name_doubt_10051",
            sex = 1,
            scale = { x = 0.8, y = 0.8 },
            offset = { x = -180, y = -20 },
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
                    scene = "bg_reverse",
                    transition = "blur",
                    time = 2,
                },
                {
                    bgm = "bgm_story_fog",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        -- 猝不及防间，我切出了。眼前的场景透着极度的古怪，与资料库上描述的Lv存在完全不符。
        {
            role = 0,
            say = "story_801608_001",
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
        -- 直到此刻我才回想起来，那台街机在之前被假艾拉捣鼓过一阵，像是输入了某种特殊代码。
        {
            role = 0,
            say = "story_801608_002"
        },
        -- 难道这就是导致我切出到错误层级的原因？
        {
            role = 0,
            say = "story_801608_003"
        },
        {
            commends = {
                {
                    role = 60001,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- ……
        {
            role = 60001,
            say = "story_801608_004"
        },
        -- 谁？
        {
            menu = {
                {
                    jump = "Story_006",
                    text = "story_801608_005"
                },
            }
        },
    },
    Story_006 = {
        -- 错觉？
        {
            role = 0,
            say = "story_801608_006"
        },
        {
            commends = {
                {
                    role = 60001,
                    fadeOut = 0.5
                },
                {
                    delay = 0.7
                },
                {
                    role = 60002,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- ……………………
        -- ……………………
        {
            role = 60002,
            say = "story_801608_007"
        },
        -- 在黑暗……抑或者光明中？许多影子……或者说发光身影？不断地出现……还是消失？
        {
            role = 0,
            say = "story_801608_008"
        },
        -- 寂静的窃窃私语、喧嚣的沉默寡言、孤独的人潮人海、熙攘的形影相吊……
        {
            role = 0,
            say = "story_801608_009"
        },
        -- 他她它们不断……偶尔……地出现，随即忽然……缓慢地消失……
        {
            role = 0,
            say = "story_801608_010"
        },
        -- 那些究竟是什么？
        {
            role = 0,
            say = "story_801608_011"
        },
        {
            commends = {
                {
                    role = 60002,
                    fadeOut = 0.5
                },
                {
                    delay = 0.7
                },
                {
                    role = 60003,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 队长！对局快开始了！
        {
            role = 60003,
            say = "story_801608_012",
            commends = {
                {
                    role = 10001,
                    roleVoice = "6009"
                }
            }
        },
        -- 准备好了吗？我们走吧！
        {
            role = 60003,
            say = "story_801608_013"
        },
        -- 清美？
        -- 你怎么在这里？
        {
            menu = {
                {
                    jump = "Story_015",
                    text = "story_801608_014_001"
                },
                {
                    jump = "Story_015",
                    text = "story_801608_014_002"
                },
            }
        },
    },
    Story_015 = {
        {
            commends = {
                {
                    role = 60003,
                    fadeOut = 0.5
                },
                {
                    delay = 0.7
                },
                {
                    role = 60004,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 第九十九件想做的事，完成了。
        {
            role = 60004,
            say = "story_801608_015",
            commends = {
                {
                    role = 10022,
                    roleVoice = "6009"
                }
            }
        },
        -- 第一百件想做的事，我……还没想好。
        {
            role = 60004,
            say = "story_801608_016"
        },
        -- 真昼……
        -- 一起想吧
        {
            menu = {
                {
                    jump = "Story_017",
                    text = "story_801608_017_001"
                },
                {
                    jump = "Story_017",
                    text = "story_801608_017_002"
                },
            }
        },
    },
    Story_017 = {
        {
            commends = {
                {
                    role = 60004,
                    fadeOut = 0.5
                },
                {
                    delay = 0.7
                },
                {
                    role = 60005,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 今晚忙乐队排练，不回来了。
        {
            role = 60005,
            say = "story_801608_018",
            commends = {
                {
                    role = 1002401,
                    roleVoice = "6009"
                }
            }
        },
        -- 晚饭要好好吃，睡前记得喝牛奶。
        {
            role = 60005,
            say = "story_801608_019"
        },
        -- 小钰？
        -- 记得打电话报平安
        {
            menu = {
                {
                    jump = "Story_021",
                    text = "story_801608_020_001"
                },
                {
                    jump = "Story_021",
                    text = "story_801608_020_002"
                },
            }
        },
    },
    Story_021 = {
        {
            commends = {
                {
                    role = 60005,
                    fadeOut = 0.5
                },
                {
                    delay = 0.7
                },
                {
                    role = 60006,
                    fadeIn = 0.5,
                    fadePos = "left_2"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 泳衣、防晒霜、护目镜……嗯，都准备好了！
        {
            role = 60006,
            say = "story_801608_021"
        },
        -- 达令~一起向海滩出发吧！
        {
            role = 60006,
            say = "story_801608_022",
            commends = {
                {
                    role = 10041,
                    roleVoice = "6009_white"
                }
            }
        },
        {
            commends = {
                {
                    role = 60007,
                    fadeIn = 0.5,
                    fadePos = "right_2"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 这次我会和你寸步不离。
        {
            role = 60007,
            say = "story_801608_023"
        },
        -- 休想再逃走了，犯人！
        {
            role = 60007,
            say = "story_801608_024",
            commends = {
                {
                    role = 10041,
                    roleVoice = "6009"
                }
            }
        },
        -- 小白、小黑
        -- 再见到你们真好
        {
            menu = {
                {
                    jump = "Story_026",
                    text = "story_801608_025_001"
                },
                {
                    jump = "Story_026",
                    text = "story_801608_025_002"
                },
            }
        },
    },
    Story_026 = {
        {
            commends = {
                {
                    role = 60006,
                    fadeOut = 0.5
                },
                {
                    role = 60007,
                    fadeOut = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 清美？真昼？小钰？
        -- 小白？小黑？
        {
            menu = {
                {
                    jump = "Story_027",
                    text = "story_801608_026_001"
                },
                {
                    jump = "Story_027",
                    text = "story_801608_026_002"
                },
            }
        },
    },
    Story_027 = {
        {
            commends = {
                {
                    role = 60008,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 啊~多么漫长的一天……
        {
            role = 60008,
            say = "story_801608_027",
            state = "WEIXIAO"
        },
        -- 你看起来很寂寞，我可以治愈它。
        {
            role = 60008,
            say = "story_801608_028"
        },
        -- 跟我来，乖孩子。
        {
            role = 60008,
            say = "story_801608_029",
            state = "NINGSHI"
        },
        -- 塞拉菲娜的声音温柔而亲切，我知道此刻眼前的人不是她，却毫无来由地产生了一股安心感。
        {
            role = 0,
            say = "story_801608_030"
        },
        -- 跟随她的脚步，我在漫长的黑暗回廊溯回，时光倒退着溜过我的指尖，又在触及寂静噪声的那刻破裂成完整。
        {
            role = 0,
            say = "story_801608_031"
        },
        -- 我不停地走向混沌无序的深处，我知道这一切，知道却无法回头。
        {
            role = 0,
            say = "story_801608_032"
        },
        -- 你是谁？
        {
            menu = {
                {
                    jump = "Story_034",
                    text = "story_801608_033"
                },
            }
        },
    },
    Story_034 = {
        -- 我是妈妈，所有孩子的妈妈。
        {
            role = 60008,
            say = "story_801608_034",
            sayRoleName = "story_role_name_801610",
            state = "WEIXIAO"
        },
        -- 你见过我的孩子了，对吗？你刚才听见了他们的声音。那些生长在漆黑阳光下的，都是我可爱的孩子。
        {
            role = 60008,
            say = "story_801608_035",
            state = "KAIXIN"
        },
        -- 现在，你也是了。你比他们都要听话、都要乖巧、都要聪明。你是妈妈最疼爱的小孩。
        {
            role = 60008,
            say = "story_801608_036",
            state = "NINGSHI"
        },
        -- 来，乖孩子，握住妈妈的手，让我带你回家。
        {
            role = 60008,
            say = "story_801608_037"
        },
        -- 她握住了我伸出去的手，包裹在掌心，填满每一个指缝。
        {
            role = 0,
            say = "story_801608_038"
        },
        -- 柔软、温暖、黏腻、巨大……令我从心底感到幸福。
        {
            role = 0,
            say = "story_801608_039"
        },
        -- 我们要去哪？
        {
            menu = {
                {
                    jump = "Story_040",
                    text = "story_801608_040"
                },
            }
        },
    },
    Story_040 = {
        -- 妈妈现在要带你回家，给你换上一身漂亮的衣服，将你介绍给其他的孩子。
        {
            role = 60008,
            say = "story_801608_041",
            state = "WEIXIAO"
        },
        -- 然后你就会拥有一个温暖的家，一张柔软的床，许多的兄弟姐妹和幸福快乐的生活。
        {
            role = 60008,
            say = "story_801608_042"
        },
        -- 嘘……千万不要告诉其他人：妈妈给你的将会比别人更好。因为你最乖了，是不是？
        {
            role = 60008,
            say = "story_801608_043"
        },
        -- 我点点头，这份特殊的偏爱令我感到开心和害羞。
        {
            role = 0,
            say = "story_801608_044"
        },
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
                }
            }
        },
        -- 走累了吗？这里有一张沙发，我们在这休息一会儿。
        {
            role = 60008,
            say = "story_801608_045"
        },
        -- 来，把头靠在我的腿上，在我的怀中躺下。
        {
            role = 60008,
            say = "story_801608_046"
        },
        {
            commends = {
                {
                    scene = "cg_801608_1",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 2
                }
            }
        },
        -- 没关系，不要害羞，因为你已经很辛苦了，你是妈妈最疼爱的乖孩子。
        {
            role = 60008,
            say = "story_801608_047"
        },
        -- 放松，放松……
        {
            role = 60008,
            say = "story_801608_048"
        },
        -- 我躺在妈妈的腿上，她的手指插入我的发丝，沿着头皮轻轻按压、摩挲。
        {
            role = 0,
            say = "story_801608_049"
        },
        -- 时而会抚弄和揉捏我的耳朵，从口中吐出的芬芳气息丝丝缕缕抚过脖颈，温暖舒适。
        {
            role = 0,
            say = "story_801608_050"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 1.0,
                    color = { 0, 0, 0, 0.5 }
                },
                {
                    delay = 1.5
                }
            }
        },
        -- 困了的话，就在妈妈的怀里闭上眼睛，身体放松，看，这里的肌肉还在紧张着呢。
        {
            role = 60008,
            say = "story_801608_051"
        },
        -- 终于变得柔软了，乖孩子，把心灵敞开，妈妈在这里，让妈妈来照顾你……
        {
            role = 60008,
            say = "story_801608_052"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 1.5
                },
                {
                    filter = "bg_black",
                    time = 0.5,
                    layer = "forward"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 意识越来越沉，身体却越来越轻，胸口好像被妈妈的手打开，伸了进去，心脏被温暖地触碰，往里探入……
        {
            role = 0,
            say = "story_801608_053"
        },
        {
            jump = "Story_054"
        }
    },
    Story_054 = {
        -- todo：小黄鸭音效
        -- 就在这时，一个东西砸中了我的面庞，发出一道尖细的声音——
        {
            role = 0,
            say = "story_801608_054",
            commends = {
                {
                    uiDisplay = false
                }
            }
        },
        {
            commends = {
                {
                    scene = "cg_801608_1",
                    transition = "blur",
                    time = 0,
                    roleOut = true
                },
                {
                    role = 49999,
                    fadeIn = 0,
                    fadePos = "center",
                    state = "duck"
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 2
                },
            }
        },
        -- 一只……小黄鸭？
        {
            role = 0,
            say = "story_801608_055",
            gray = "none"
        },
        -- 哎呀，有个坏东西弄疼我的孩子了，别担心，妈妈马上就把它拿走。
        {
            role = 60008,
            say = "story_801608_056",
            gray = "none"
        },
        -- （什么也不做）
        -- （伸手捡起）
        {
            menu = {
                {
                    jump = "Story_057_A",
                    text = "story_801608_057_A_001",
                    lockPlotId4Anniv = 6
                },
                {
                    jump = "Story_057_B",
                    text = "story_801608_057_B_001",
                },
            }
        },
    },
    Story_057_A = {
        {
            commends = {
                {
                    role = 49999,
                    fadeOut = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 没事了，坏东西已经被妈妈赶走了。
        {
            role = 60008,
            say = "story_801608_057_A_002",
            commends = {
                {
                    skipTo = "Story_end_6"
                },
                {
                    uiDisplay = true
                }
            }
        },
        -- 接着睡吧，再也不会有东西来打扰你了，妈妈的乖孩子……乖宝宝……
        {
            role = 60008,
            say = "story_801608_057_A_003"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 1.0,
                    color = { 0, 0, 0, 0.3 }
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 睡吧……睡吧……
        {
            role = 60008,
            say = "story_801608_057_A_004"
        },
        -- 就这么成为我的孩子……成为暗影的一员……
        {
            role = 60008,
            say = "story_801608_057_A_005"
        },
        -- 脱去这身丑陋的肉体……鲜美的内脏……
        {
            role = 60008,
            say = "story_801608_057_A_006"
        },
        -- 穿上这身新的衣服……漂漂亮亮……
        {
            role = 60008,
            say = "story_801608_057_A_007"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 1.0,
                    color = { 0, 0, 0, 0.5 }
                },
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 漆黑的灵魂……洁白的大脑……清洗干净……
        {
            role = 60008,
            say = "story_801608_057_A_008"
        },
        -- 真棒，真棒……你终于……成为了妈妈最乖的孩子……
        {
            role = 60008,
            say = "story_801608_057_A_009"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 1.0,
                    color = { 0, 0, 0, 0.7 }
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 答应妈妈……要永远待在妈妈的怀里……
        {
            role = 60008,
            say = "story_801608_057_A_010"
        },
        -- 和妈妈融为一体……和这里融为一体……
        {
            role = 60008,
            say = "story_801608_057_A_011"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 1.0,
                    color = { 0, 0, 0, 1.0 }
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 晚安，我的乖孩子。
        {
            role = 60008,
            say = "story_801608_057_A_012"
        },
        {
            jump = "Story_end_6"
        }
    },
    Story_end_6 = {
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
                    scene = "cg_4th_end_6_jp",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_sleep",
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
                    scene = "cg_4th_end_6_change_jp",
                    transition = "blur",
                    time = 0.1
                },
                {
                    delay = 0.1
                },
                {
                    scene = "cg_4th_end_6_jp",
                    transition = "blur",
                    time = 0.1
                },
                {
                    delay = 0.1
                },
                {
                    scene = "cg_4th_end_6_change_jp",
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
    Story_057_B = {
        -- 在“妈妈”将小黄鸭拿起之前，我先一步将它抓在了手中。
        {
            role = 0,
            say = "story_801608_057_B_002",
            gray = "none",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    skipTo = ""
                }
            }
        },
        -- 与想象中柔软的塑胶触感截然相反，一道生冷尖锐的闪电掠过脑海，将我惊醒——
        {
            role = 0,
            say = "story_801608_057_B_003",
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
                    role = 49999,
                    fadeIn = 0,
                    fadePos = "center",
                    state = "henshin"
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 在我手中的并非小黄鸭，而是椿的信标变身器，为什么会掉落在这里？
        {
            role = 0,
            say = "story_801608_057_B_004",
            gray = "none"
        },
        -- 正当我疑惑不解的时候，目光往上看去——
        {
            role = 0,
            say = "story_801608_057_B_005",
            gray = "none"
        },
        {
            commends = {
                {
                    role = 49999,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    scene = "cg_801608_2",
                    transition = "blur",
                    time = 0.3,
                    roleOut = true
                },
                {
                    bgm = "bgm_chase",
                    time = 2
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 怎么了，乖孩子？
        {
            role = 60008,
            say = "story_801608_057_B_006",
        },
        -- 你看见了什么，是什么把妈妈的乖孩子吓着了？
        {
            role = 60008,
            say = "story_801608_057_B_007",
        },
        -- 不要怕，妈妈在这里，不要怕，大家都在这里。
        {
            role = 60008,
            say = "story_801608_057_B_008",
        },
        -- 把你手上的坏东西给妈妈，然后继续和妈妈一起睡觉，继续成为妈妈的乖孩子……
        {
            role = 60008,
            say = "story_801608_057_B_009",
        },
        -- “妈妈”伸出的手猩红扭曲，诡异的血管在裸露的肌肉上蠕动跳跃，指尖的利爪距离信标变身器越来越近。
        {
            role = 0,
            say = "story_801608_057_B_010"
        },
        -- 所有的幻觉刹那间被驱散，我竟被一个面目可憎的怪物抱在怀中，刹那之间，我的脑中只剩下一个念头——
        {
            role = 0,
            say = "story_801608_057_B_011"
        },
        -- （逃跑！）
        -- （逃跑！！）
        -- （逃跑！！！）
        {
            menu = {
                {
                    jump = "Story_059",
                    text = "story_801608_058_001"
                },
                {
                    jump = "Story_059",
                    text = "story_801608_058_002"
                },
                {
                    jump = "Story_059",
                    text = "story_801608_058_003"
                },
            }
        },
    },
    Story_059 = {
        {
            commends = {
                {
                    scene = "bg_reverse",
                    transition = "black",
                    time = 0.3,
                    roleOut = true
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
        -- 我几乎原地弹射而起，从怪物的怀中跳出，朝着远离它的方向夺路狂奔。
        {
            role = 0,
            say = "story_801608_059"
        },
        -- 为什么要躲开？为什么要逃跑？
        {
            role = 60008,
            say = "story_801608_060"
        },
        -- 你为什么不听话？你要变成恶心丑陋的坏孩子了吗？
        {
            role = 60008,
            say = "story_801608_061"
        },
        -- 你令妈妈好失望，妈妈好难过……别再惹我生气！
        {
            role = 60008,
            say = "story_801608_062"
        },
        -- “妈妈”的声音并没有远离，反而我越是加快速度，这声音就越近、越响，直至紧贴我的耳膜——
        {
            role = 0,
            say = "story_801608_063"
        },
        -- 听话，乖孩子，妈妈爱你，快回来，回到妈妈的怀抱中来。
        {
            role = 60008,
            say = "story_801608_064"
        },
        -- 你是暗影的一员，你是这里的孩子，你是妈妈的一部分。
        {
            role = 60008,
            say = "story_801608_065"
        },
        -- 无论向哪里逃，孩子总要回归妈妈的怀抱……
        {
            role = 60008,
            say = "story_801608_066"
        },
        -- 为什么不听话？为什么要逃？你逃不掉的，逃不掉的，逃不掉的，逃不掉的逃不掉的逃不掉的逃不掉的！
        {
            role = 60008,
            say = "story_801608_067"
        },
        -- 这声音突破了耳膜的隔阂，在我的脑子里疯狂回荡，凄厉而怪诞，可怕而丑陋，温柔而亲切，美丽而可爱……
        {
            role = 0,
            say = "story_801608_068",
            gray = "none"
        },
        {
            commends = {
                {
                    role = 49999,
                    fadeIn = 0.5,
                    fadePos = "center",
                    state = "henshin"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 恍惚间，手心传来一股炽热的灼痛感，我低下头，看向始终被我下意识紧握着的信标变身器。
        {
            role = 0,
            say = "story_801608_069",
            gray = "none"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    count = 10,
                    time = 0.3
                },
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 0.3,
                    roleOut = true
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 随后，我一脚踏空，开始坠落——
        {
            role = 0,
            say = "story_801608_070"
        },
        -- 不，不是往下，而是向上！向着我的头顶上方坠落！失重感将我抬升！脑子里的声音骤然远去！接着——
        {
            role = 0,
            say = "story_801608_071"
        },
        {
            commends = {
                {
                    scene = "bg_hotel_room_danger",
                    transition = "blur",
                    time = 0.3,
                    roleOut = true
                },
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    cameraShake = true,
                    count = 10,
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 我落回地面，眼前的场景陌生而安静，耳边、脑子里再也没有那个怪物的声音。
        {
            role = 0,
            say = "story_801608_072"
        },
        -- ——我切出到了新的层级。
        {
            role = 0,
            say = "story_801608_073"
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
                    time = 1.5
                },
                {
                    delay = 2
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
                    filter = "bg_black",
                    layer = "forward",
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            jump = "Story_054"
        }
    }
}
