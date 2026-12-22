return {
    title = "story_801609_title",
    desc = "story_801609_desc",
    chapter_id = "801609",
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
    --   - bg_exit
    --   - bg_hotel_corridor
    --   - bg_hotel_room_danger
    --   - bg_hotel_room_tv_001
    --   - cg_801609_1
    --   - cg_801609_2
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
        -- 电视机
        [3] = {
            role_id = 3,
            sex = 2,
            name = "story_role_name_801611"
        },
        -- '椿'
        [50002] = {
            role_id = 10057,
            name = "story_role_name_801602",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -150, y = -60 }
        },
        -- '月下狮门'
        [50003] = {
            role_id = 10002,
            name = "story_role_name_801604",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -50, y = -45 }
        },
        -- '电视机'
        -- '绘芽子'
        [10036] = {
            role_id = 10036,
            sex = 1,
            name = "role_name_10036",
            scale = { x = 1, y = 1 },
            offset = { x = -50, y = -70 }
        },
        -- '翡月'
        [50005] = {
            role_id = 10043,
            name = "role_name_10043",
            sex = 1,
            scale = { x = 0.95, y = 0.95 },
            offset = { x = -140, y = -60 }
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
            name = "story_role_name_0",
            custom = "4th_role_10049X",
            sex = 1,
            scale = { x = 1.5, y = 1.5 },
            offset = { x = -100, y = -220 }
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
                    scene = "bg_hotel_room_danger",
                    transition = "blur",
                    time = 2,
                },
                {
                    bgm = "amb_underground_parking",
                    time = 2
                },
                {
                    delay = 2.5
                },
            }
        },
        -- 鲜红色的绣花地毯，精致干净的墙纸，明亮的无限回廊，乱序排布的客房门。
        {
            role = 0,
            say = "story_801609_001",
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
        -- 再度回到“正常”的层级，竟令我产生了一种劫后余生的放松感。
        {
            role = 0,
            say = "story_801609_002"
        },
        -- 手里的信标变身器冷硬尖锐，先前的灼痛仿如错觉，当务之急是与椿再度会合，弄清究竟发生了什么。
        {
            role = 0,
            say = "story_801609_003"
        },
        -- （连接附近的Wi-Fi）
        {
            menu = {
                {
                    jump = "Story_005",
                    text = "story_801609_004"
                },
            }
        },
    },
    Story_005 = {
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    soundEffect = "se_phone_hang_up"
                },
                {
                    phoneActive = true,
                    phoneClose = true,
                    phoneView = "ChatPage",
                    accountID = 3000101,
                    link = "storyLink_801609_1",
                    phonePopup = false
                },
                {
                    phoneOffset = { x = 0, y = -0 }
                },
                {
                    delay = 34
                },
                {
                    phoneActive = false
                },
                {
                    delay = 0.3
                },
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
        -- 很快，我便在周围发现了0258号房间，继续沿着0369、0147，找到了0813房间所在。
        {
            role = 0,
            say = "story_801609_021"
        },
        -- （打开电视机）
        {
            menu = {
                {
                    jump = "Story_023",
                    text = "story_801609_022"
                },
            }
        },
    },
    Story_023 = {
        -- （等待）
        -- （调频）
        -- （拍打电视机）
        {
            commends = {
                {
                    filter = "bg_hotel_room_tv_001",
                    time = 1.5,
                    layer = "forward"
                },
                {
                    delay = 2
                }
            }
        },
        {
            jump = "Story_023_menu"
        }
    },
    Story_023_menu = {
        {
            menu = {
                {
                    jump = "Story_023_A",
                    text = "story_801609_023_A_001"
                },
                {
                    jump = "Story_023_B",
                    text = "story_801609_023_B_001"
                },
                {
                    jump = "Story_023_C",
                    text = "story_801609_023_C_001"
                },
            }
        },
    },
    Story_023_A = {
        -- （持续闪烁着雪花和噪点）
        {
            role = 3,
            say = "story_801609_023_A_002"
        },
        {
            jump = "Story_023_menu"
        },
    },
    Story_023_B = {
        -- （持续闪烁着雪花和噪点）
        {
            role = 3,
            say = "story_801609_023_B_002"
        },
        {
            jump = "Story_023_menu"
        },
    },
    Story_023_C = {
        -- （屏幕上隐约有画面显现）
        {
            role = 3,
            say = "story_801609_023_C_002"
        },
        {
            jump = "Story_024"
        },
    },
    Story_024 = {
        -- （用力拍打电视机）
        {
            menu = {
                {
                    jump = "Story_025",
                    text = "story_801609_024"
                },
            }
        },
    },
    Story_025 = {
        {
            commends = {
                {
                    soundEffect = "se_trip"
                },
                {
                    fadeIn = 0.5,
                    role = 50005,
                    fadePos = "center"
                },
                {
                    delay = 1
                }
            }
        },
        -- 喂喂？有信号吗？喂喂……啊，能看见了——
        {
            role = 50005,
            say = "story_801609_025",
        },
        -- ……………………
        {
            role = 50005,
            say = "story_801609_026",
            state = "WUNAI"
        },
        -- 你是？
        {
            role = 50005,
            say = "story_801609_027",
            roleVoice = "storyVoice_10043_8"
        },
        -- 是我啊！
        -- 不得已换了身衣服而已
        {
            menu = {
                {
                    jump = "Story_029",
                    text = "story_801609_028_001"
                },
                {
                    jump = "Story_029",
                    text = "story_801609_028_002"
                },
            }
        },
    },
    Story_029 = {
        -- 一个玩笑，我知道是你，我的守护星。能像这样和你开玩笑的感觉很好。
        {
            role = 50005,
            say = "story_801609_029",
            state = "WEIXIAO",
            roleVoice = "7004"
        },
        -- 我们多久没见了？时值新旧交汇，来占星室询问新年运势的客人多得就像银河里的星星。
        {
            role = 50005,
            say = "story_801609_030"
        },
        -- 为了让客人觉得花钱占卜是值得的，有时我会特意夸大预言中的细节，提供似是而非的建议。
        {
            role = 50005,
            say = "story_801609_031"
        },
        -- 新的一年，新的开始，新的机遇，新的改变——客人们期盼着这些，尽管大部分人的运势几乎没有波动。
        {
            role = 50005,
            say = "story_801609_032",
            state = "normal"
        },
        -- 平凡的一年又一年，平淡的一天又一天，平庸的一分又一秒，我们在死水般的时间里虚度人生，直到老去。
        {
            role = 50005,
            say = "story_801609_033"
        },
        -- 你认为这样的人生有意义吗，我的守护星？
        {
            role = 50005,
            say = "story_801609_034",
            state = "WEIXIAO",
            roleVoice = "7008"
        },
        -- 为什么现在说这些？
        -- 意义是人所创造的
        -- 感觉还挺空虚的
        {
            menu = {
                {
                    jump = "Story_035_A",
                    text = "story_801609_035_A_001"
                },
                {
                    jump = "Story_035_B",
                    text = "story_801609_035_B_001"
                },
                {
                    jump = "Story_035_C",
                    text = "story_801609_035_C_001"
                },
            }
        },
    },
    Story_035_A = {
        -- 因为这很重要。
        {
            role = 50005,
            say = "story_801609_035_A_002",
            state = "normal"
        },
        {
            jump = "Story_036"
        },
    },
    Story_035_B = {
        -- 像是你会说出来的话。
        {
            role = 50005,
            say = "story_801609_035_B_002",
            state = "WEIXIAO"
        },
        {
            jump = "Story_036"
        },
    },
    Story_035_C = {
        -- 果然会这么想吧？
        {
            role = 50005,
            say = "story_801609_035_C_002",
            state = "WUNAI"
        },
        {
            jump = "Story_036"
        },
    },
    Story_036 = {
        -- 接下来我说的，你要牢牢记住。
        {
            role = 50005,
            say = "story_801609_036",
            state = "normal"
        },
        -- 你此刻所处的这个异常空间，无论人们对它的称谓是什么，本质都是虚无。
        {
            role = 50005,
            say = "story_801609_037"
        },
        -- 它借由反映文明发展过程中，那些为集体潜意识所抛弃、恐惧、孤立和静止的意象而形成。
        {
            role = 50005,
            say = "story_801609_038"
        },
        -- 这是一座巨大的废料场，置身其中的人，自然也会为其蒙蔽双眼、感染心智，认为世界不过如此。
        {
            role = 50005,
            say = "story_801609_039"
        },
        -- 但那不是真的，在这座废料场外，世界依旧生机勃勃，有许许多多的人生活着，一切都在不断改变、前进。
        {
            role = 50005,
            say = "story_801609_040",
            state = "WEIXIAO"
        },
        -- 你要走出这座废料场，坚信自己的存在，坚定自己的选择，以及那些你认为正确的事。
        {
            role = 50005,
            say = "story_801609_041"
        },
        -- 这就是我要告诉你的话，这是你唯一能回到我们身边的方法。
        {
            role = 50005,
            say = "story_801609_042"
        },
        -- 我相信你能做到，因为你是我的守护星，所以——
        {
            role = 50005,
            say = "story_801609_043"
        },
        -- 咳——咳咳咳咳咳！等……等等！
        {
            role = 50005,
            say = "story_801609_044",
            state = "TUHUN",
            roleVoice = "storyVoice_10043_11"
        },
        -- 翡月？
        -- （拍打电视机）
        {
            menu = {
                {
                    jump = "Story_046",
                    text = "story_801609_045_001"
                },
                {
                    jump = "Story_046",
                    text = "story_801609_045_002"
                },
            }
        },
    },
    Story_046 = {
        -- 呼……一口气讲太多话，能量开始不足了。
        {
            role = 50005,
            say = "story_801609_046",
            roleVoice = "storyVoice_10043_2"
        },
        -- 也许你看起来我们只是隔了一个电视屏幕，实际上却是相隔着不同的时空，我是在借用星象与你传讯。
        {
            role = 50005,
            say = "story_801609_047",
            state = "WUNAI"
        },
        -- 这次的通讯要到此为止了，队长，我最后还能解答你一个问题，有什么想问的吗？
        {
            role = 50005,
            say = "story_801609_048",
            state = "normal"
        },
        -- 此刻对我而言，最关心的问题只有一个——
        {
            role = 0,
            say = "story_801609_049"
        },
        -- 和我一起的
        -- 有一个叫作椿的女孩
        {
            menu = {
                {
                    jump = "Story_050",
                    text = "story_801609_050_001"
                },
                {
                    jump = "Story_050",
                    text = "story_801609_050_002"
                },
            }
        },
    },
    Story_050 = {
        -- 抱歉，我未能从群星中看见她的存在。
        {
            role = 50005,
            say = "story_801609_050",
            state = "normal",
            roleVoice = "7003"
        },
        -- 她应该是用了假名
        {
            menu = {
                {
                    jump = "Story_052",
                    text = "story_801609_051"
                },
            }
        },
    },
    Story_052 = {
        -- 并不是这样的原因，即便是假名，所指代的对象也不会改变。
        {
            role = 50005,
            say = "story_801609_052",
            state = "WUNAI"
        },
        -- 队长，也许她只是一个幻象，抑或一个暗俑，甚至，她可能已迷失于地下室，存在化作了虚无。
        {
            role = 50005,
            say = "story_801609_053",
        },
        -- 从翡月口中说出的话语令我心情跌到了谷底，而椿的信标变身器正在我手中散发着阵阵寒意。
        {
            role = 0,
            say = "story_801609_054"
        },
        -- …………
        -- …………
        {
            role = 50005,
            say = "story_801609_055",
            state = "normal",
        },
        -- 星象中有一件事很明确，那就是，对我的守护星而言，只要你坚持做自己认为对的事……
        {
            role = 50005,
            say = "story_801609_056",
            state = "WEIXIAO"
        },
        -- 就一定能成功。
        {
            role = 50005,
            say = "story_801609_057"
        },
        -- 所以，想做什么的话，不要犹豫，去做吧。
        {
            role = 50005,
            say = "story_801609_058",
            state = "DUDING"
        },
        -- 咳咳咳咳！这次能量真的耗尽了……等我攒够一波足够的能量……再……
        {
            role = 50005,
            say = "story_801609_059",
            state = "TUHUN",
            roleVoice = "storyVoice_10043_11"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 50005,
                },
                {
                    silentRole = true
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 翡月的身影从屏幕中消失了，画面再度化作一片茫茫的雪花。
        {
            role = 0,
            say = "story_801609_060"
        },
        {
            commends = {
                {
                    soundEffect = "se_door_knock"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 谁会在这里敲门？
        {
            role = 0,
            say = "story_801609_061"
        },
        -- （从猫眼查看）
        {
            menu = {
                {
                    jump = "Story_062",
                    text = "story_801609_062"
                },
            }
        },
    },
    Story_062 = {
        {
            commends = {
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 1.5
                },
                {
                    scene = "cg_801609_001",
                    transition = "black",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 2
                }
            }
        },
        -- 透过猫眼，一对身着裙装的小女孩站在走廊中，手牵手静静地矗立在门前，其中一人手里握着一只小黄鸭。
        {
            role = 0,
            say = "story_801609_063"
        },
        -- 她们的脸被一层奇异的马赛克所覆盖，但不知为何，我似乎仍能透过猫眼察觉到她们的视线。
        {
            role = 0,
            say = "story_801609_064"
        },
        -- （开门查看）
        -- （安静等待）
        {
            menu = {
                {
                    jump = "Story_065_A",
                    text = "story_801609_065_A_001"
                },
                {
                    jump = "Story_065_B",
                    text = "story_801609_065_B_001"
                },
            }
        },
    },
    Story_065_A = {
        {
            commends = {
                {
                    scene = "bg_hotel_room_danger",
                    transition = "black",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 2
                }
            }
        },
        -- 走廊上并没有两个小女孩的身影，只有一个接一个散落在地上的小黄鸭。
        {
            role = 0,
            say = "story_801609_065_A_002"
        },
        {
            jump = "Story_066"
        },
    },
    Story_065_B = {
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 0.5,
                    layer = "forward"
                },
                {
                    delay = 0.7
                },
                {
                    scene = "cg_801609_002",
                    transition = "blur",
                    time = 0,
                    roleOut = true
                },
                {
                    filter = "",
                    time = 0.3,
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 片刻后，在我眨眼的工夫，小女孩消失了。
        {
            role = 0,
            say = "story_801609_065_B_002"
        },
        {
            commends = {
                {
                    scene = "bg_hotel_room_danger",
                    transition = "black",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 2
                }
            }
        },
        -- 推开门，走廊上并没有两个小女孩的身影，只有一个接一个散落在地上的小黄鸭。
        {
            role = 0,
            say = "story_801609_065_B_003"
        },
        {
            jump = "Story_066"
        },
    },
    Story_066 = {
        {
            commends = {
                {
                    soundEffect = "se_phone_hang_up"
                },
                {
                    delay = 0.3
                },
                {
                    sayDisplay = false
                },
                {
                    phoneActive = true,
                    phoneClose = true,
                    phoneView = "ChatPage",
                    accountID = 3000201,
                    link = "storyLink_801609_2",
                    phonePopup = false
                },
                {
                    phoneOffset = { x = 0, y = -0 }
                },
                {
                    delay = 20
                },
                {
                    phoneActive = false
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 对方迟迟没有回复。
        {
            role = 0,
            say = "story_801609_075"
        },
        {
            jump = "Story_076"
        }
    },
    Story_076 = {
        -- 现在我面临两个选择：
        {
            role = 0,
            say = "story_801609_076",
            commends = {
                {
                    uiDisplay = false
                }
            }
        },
        -- 一，独自切出到Lv存在，找到EXit并离开；
        {
            role = 0,
            say = "story_801609_077"
        },
        -- 二，找到椿，和她一起离开。
        {
            role = 0,
            say = "story_801609_078",
        },
        -- （独自离开）
        -- （寻找椿）
        {
            menu = {
                {
                    jump = "Story_078_A",
                    text = "story_801609_078_A_001"
                },
                {
                    jump = "Story_078_B",
                    text = "story_801609_078_B_001",
                },
            }
        },
    },
    Story_078_A = {
        -- 翡月的话语犹在耳边，无论围绕着椿的一系列谜题的真相究竟是什么，也随着她迷失在地下室中失去了意义。
        {
            role = 0,
            say = "story_801609_078_A_002"
        },
        -- 而此刻，从我所处的Lv酒店可以直接切出到Lv存在，根据资料库，只需累计击碎十五盏蓝色廊灯即可。
        {
            role = 0,
            say = "story_801609_078_A_003"
        },
        -- （开始执行）
        {
            menu = {
                {
                    jump = "Story_078_A_005",
                    text = "story_801609_078_A_004"
                },
            }
        },
    },
    Story_078_A_005 = {
        -- 我从客房的柜子里取下一根晾衣用的钢管，从最近的蓝色廊灯开始，一盏接一盏的敲碎。
        {
            role = 0,
            say = "story_801609_078_A_005"
        },
        -- 第一盏、第二盏、第三盏……第十二盏、第十三盏、第十四盏。第十五盏蓝色廊灯就在眼前。
        {
            role = 0,
            say = "story_801609_078_A_006"
        },
        -- （敲碎廊灯）
        -- （寻找椿）
        {
            menu = {
                {
                    jump = "Story_078_A_006_A",
                    text = "story_801609_078_A_006_A_001"
                },
                {
                    jump = "Story_078_A_006_B",
                    text = "story_801609_078_A_006_B_001",

                },
            }
        },
    },
    Story_078_A_006_A = {
        -- 我敲碎了最后一盏蓝色廊灯。
        {
            role = 0,
            say = "story_801609_078_A_006_A_002",
            commends = {
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 0.5
                }
            }
        },
        -- 紧接着……成功切出到了Lv存在。
        {
            role = 0,
            say = "story_801609_078_A_006_A_003"
        },
        {
            jump = "Story_end_001"
        }
    },
    Story_078_A_006_B = {
        -- 我放下钢管，脑海中回想着椿发来的短信，在最后一盏蓝色廊灯前改变了主意。
        {
            role = 0,
            say = "story_801609_078_A_006_B_002"
        },
        {
            jump = "Story_078_B"
        },
    },
    Story_078_B = {
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 1.5,
                },
            }
        },
        -- 那个女孩救过我太多次，如果没有她，我甚至无法存活到现在。
        {
            role = 0,
            say = "story_801609_079"
        },
        -- 既然两个人一起踏上了求生之路，那就要两个人一起逃离出去。
        {
            role = 0,
            say = "story_801609_080"
        },
        -- 至于椿此刻的所在，线索其实已经出现，而且再明显不过。
        {
            role = 0,
            say = "story_801609_081"
        },
    },
    Story_end_001 = {
        {
            commends = {
                {
                    scene = "bg_exit",
                    transition = "black",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 2
                }
            }
        },
        -- 花费了一段时间，我找到了这处标有EXit的电梯。
        {
            role = 0,
            say = "story_801609_end_001",
        },
        -- （尝试操作）
        {
            menu = {
                {
                    jump = "Story_078_end_003",
                    text = "story_801609_end_002"
                },
            }
        },
    },
    Story_078_end_003 = {
        -- 我试着点了点操作盘上的按钮，电梯却毫无反应。
        {
            role = 0,
            say = "story_801609_end_003"
        },
        -- 电梯上的电话响了。
        {
            role = 0,
            say = "story_801609_end_004"
        },
        -- （接起电话）
        {
            menu = {
                {
                    jump = "Story_078_end_006",
                    text = "story_801609_end_005"
                },
            }
        },
    },
    Story_078_end_006 = {
        -- 队长，我是翡月。
        {
            role = 50005,
            say = "story_801609_end_006",
            commends = {
                {
                    soundEffect = "se_intercom_put_through"

                }
            }
        },
        -- 现在你面前应该有个英文键盘，你需要依次输入四个正确的单词，然后才能开启返回现实的通道。
        {
            role = 50005,
            say = "story_801609_end_007"
        },
        -- 密码会跟随星象进行变动，因此每隔一段时间都会不同，确保输入的正确性，否则会遭遇严重的后果。
        {
            role = 50005,
            say = "story_801609_end_008"
        },
        -- 第一个单词是【Riichi】。
        {
            role = 50005,
            say = "story_801609_end_009"
        },
        -- （输入【Riichi】）
        -- （输入【Mahjong】）
        -- （输入【The】）
        {
            menu = {
                {
                    jump = "Story_True_1",
                    text = "story_801609_end_010_001"
                },
                {
                    jump = "Story_Wrong_1",
                    text = "story_801609_end_010_002",
                    lockPlotId4Anniv = 3
                },
                {
                    jump = "Story_True_2",
                    text = "story_801609_end_010_003"
                },
            }
        },
    },
    Story_True_1 = {
        {
            commends = {
                {
                    soundEffect = "se_phone_put_through"
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 输好了。
        {
            role = 1,
            say = "story_801609_end_011"
        },
        -- 第二个单词是【City】。
        {
            role = 50005,
            say = "story_801609_end_012"
        },
        -- （输入【Street】）
        -- （输入【City】）
        -- （输入【Matrix】）
        {
            menu = {
                {
                    jump = "Story_Wrong_2",
                    text = "story_801609_end_013_001",
                    lockPlotId4Anniv = 3
                },
                {
                    jump = "Story_True_1_True",
                    text = "story_801609_end_013_002"
                },
                {
                    jump = "Story_Wrong_2",
                    text = "story_801609_end_013_003",
                    lockPlotId4Anniv = 3
                },
            }
        },
    },
    Story_True_1_True = {
        {
            commends = {
                {
                    soundEffect = "se_phone_put_through"
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 好了。
        {
            role = 1,
            say = "story_801609_end_014"
        },
        -- 第三个单词是【Happy】。
        {
            role = 50005,
            say = "story_801609_end_015"
        },
        -- （输入【Bad】）
        -- （输入【Happy】）
        -- （输入【Has】）
        {
            menu = {
                {
                    jump = "Story_Wrong_3",
                    text = "story_801609_end_016_001",
                    lockPlotId4Anniv = 3
                },
                {
                    jump = "Story_True_1_True_True",
                    text = "story_801609_end_016_002"
                },
                {
                    jump = "Story_Wrong_3",
                    text = "story_801609_end_016_003",
                    lockPlotId4Anniv = 3
                },
            }
        },
    },
    Story_True_1_True_True = {
        {
            commends = {
                {
                    soundEffect = "se_phone_put_through"
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 剩下最后一个。
        {
            role = 1,
            say = "story_801609_end_017"
        },
        -- 最后一个单词是——
        {
            role = 50005,
            say = "story_801609_end_018"
        },
        {
            commends = {
                {
                    soundEffect = "se_intercom_put_through"
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 电话突然被切断
        {
            role = 0,
            say = "story_801609_end_019"
        },
        -- 喂喂？
        {
            menu = {
                {
                    jump = "Story_True_1_21",
                    text = "story_801609_end_020"
                },
            }
        },
    },
    Story_True_1_21 = {
        -- 哈喽队长！
        {
            role = 10049,
            say = "story_801609_end_021"
        },
        -- 暗俑？
        -- 你又要做什么？
        {
            menu = {
                {
                    jump = "Story_True_1_24",
                    text = "story_801609_end_022"
                },
                {
                    jump = "Story_True_1_24",
                    text = "story_801609_end_023"
                },
            }
        },
    },
    Story_True_1_24 = {
        -- 一副不耐烦的语气呢，在摩天轮上的时候也是，在Lv霓虹商厦的时候也是，队长就这么不喜欢我？
        {
            role = 10049,
            say = "story_801609_end_024"
        },
        -- 人家只是想最后再和你说说话而已，没别的想法哦！
        {
            role = 10049,
            say = "story_801609_end_025"
        },
        -- 首先，恭喜你即将逃离成功。那个暗中帮助你的人很厉害呢，竟然会知道地下室的秘密，还能和你通讯。
        {
            role = 10049,
            say = "story_801609_end_026"
        },
        -- 蔚星上有这么多藏龙卧虎的存在，我们的计划实施起来还真是困难重重啊，不过——
        {
            role = 10049,
            say = "story_801609_end_027"
        },
        -- 最棘手的那个已经解决啦！可喜可贺，可喜可贺！
        {
            role = 10049,
            say = "story_801609_end_028"
        },
        -- 椿？
        -- 她怎么了？
        {
            menu = {
                {
                    jump = "Story_True_1_30",
                    text = "story_801609_end_029_001"
                },
                {
                    jump = "Story_True_1_30",
                    text = "story_801609_end_029_002"
                },
            }
        },
    },
    Story_True_1_30 = {
        -- 她现在过得可开心了，用蔚星上的话说叫……乐不思蜀！
        {
            role = 10049,
            say = "story_801609_end_030"
        },
        -- 那些在现实中无法企及的梦想和快乐，在这里都触手可及，至于蔚星嘛，她大概是顾不上啦。
        {
            role = 10049,
            say = "story_801609_end_031"
        },
        -- 呀！再聊下去的话密码要改变了！就不耽误队长回家的旅途啦！
        {
            role = 10049,
            say = "story_801609_end_032"
        },
        -- 最后一个单词是【Anniversary】，祝你庆典愉快，队长！
        {
            role = 10049,
            say = "story_801609_end_033"
        },
        -- 电话挂断了。
        {
            role = 0,
            say = "story_801609_end_034"
        },
        -- 电梯密码每隔一段时间就会改变，我应该继续等翡月的电话，还是输入假艾拉所说的那个【Anniversary】？
        {
            role = 0,
            say = "story_801609_end_035"
        },
        -- 如果翡月不再打电话来了呢？
        {
            role = 0,
            say = "story_801609_end_036"
        },
        -- （等待翡月）
        -- （输入【Anniversary】）
        -- （输入【You】）
        {
            menu = {
                {
                    jump = "Story_True_BadEnd1",
                    text = "story_801609_end_037_A_001",
                    lockPlotId4Anniv = 3
                },
                {
                    jump = "Story_True_TrueEnd",
                    text = "story_801609_end_037_B_001"
                },
                {
                    jump = "Story_True_BadEnd3",
                    text = "story_801609_end_037_C_001",
                    lockPlotId4Anniv = 3
                },
            }
        },
    },
    Story_True_BadEnd1 = {
        -- 我等待了许久，电话始终未曾再响起。
        {
            role = 0,
            say = "story_801609_end_037_A_002",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    skipTo = "Story_end_3"
                }
            }
        },
        -- 后来我尝试向她发送短讯，同样没有回复。
        {
            role = 0,
            say = "story_801609_end_037_A_003"
        },
        -- 时间的概念逐渐消失，我试图寻找另外的办法离开地下室，全部失败。
        {
            role = 0,
            say = "story_801609_end_037_A_004"
        },
        -- 即便抱着侥幸的心理，重新在电梯上输入了那四个单词，电梯门依旧死死闭合。
        {
            role = 0,
            say = "story_801609_end_037_A_005"
        },
        -- 手里的信标变身器始终冰冷如废铁。
        {
            role = 0,
            say = "story_801609_end_037_A_006"
        },
        -- 我再也回不去了。
        {
            role = 0,
            say = "story_801609_end_037_A_007"
        },
        {
            jump = "Story_end_3"
        }
    },
    Story_True_TrueEnd = {
        {
            commends = {
                {
                    soundEffect = "se_phone_put_through"
                },
                {
                    delay = 0.2
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 0.3
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 电梯门在我眼前洞开。
        {
            role = 0,
            say = "story_801609_end_038_A_001"
        },
        -- （走入）
        {
            menu = {
                {
                    jump = "Story_True_TrueEnd_003",
                    text = "story_801609_end_038_A_002",
                    lockPlotId4Anniv = 7
                },
            }
        },
    },
    Story_True_TrueEnd_003 = {
        -- 我走入电梯内，电梯门随即关闭。电梯开始逐渐下降，并且速度越来越快。
        {
            role = 0,
            say = "story_801609_end_038_A_003",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    skipTo = "Story_end_7"
                }
            }
        },
        -- 在高速下坠中，我的视线开始发黑，意识离我远去……
        {
            role = 0,
            say = "story_801609_end_038_A_004"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    delay = 0.5
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1
                },
                {
                    scene = "bg_amusement_part_night",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 10036,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 呀！大家快来！队长醒了！
        {
            role = 10036,
            say = "story_801609_end_038_A_005",
            roleVoice = "7006",
            state = "WEIXIAO",
            subState = "KAIXIN",
            commends = {

                {
                    bgm = "bgm_daily",
                    time = 2
                },
            }
        },
        -- 绘芽子？
        -- 我在哪？
        {
            menu = {
                {
                    jump = "Story_True_TrueEnd_007",
                    text = "story_801609_end_038_A_006_001"
                },
                {
                    jump = "Story_True_TrueEnd_007",
                    text = "story_801609_end_038_A_006_002"
                },
            }
        },
    },
    Story_True_TrueEnd_007 = {
        -- 当然是在一番街主题乐园呀！队长刚刚从摩天轮上坠落，好危险！
        {
            role = 10036,
            say = "story_801609_end_038_A_007",
            subState = "WEIXIAO"
        },
        -- 幸好绘芽子当时正在天空表演，一发现异常马上就冲过来接住你了！
        {
            role = 10036,
            say = "story_801609_end_038_A_008"
        },
        -- 你刚刚晕了34秒，现在感觉怎样，有没有哪里不适？
        {
            role = 10036,
            say = "story_801609_end_038_A_009",
        },
        -- 我还好
        {
            menu = {
                {
                    jump = "Story_True_TrueEnd_011",
                    text = "story_801609_end_038_A_010"
                },
            }
        },
    },
    Story_True_TrueEnd_011 = {
        {
            commends = {
                {
                    role = 10049,
                    fadeIn = 0,
                    fadePos = "left_4",
                    state = "JINGYA"
                },
                {
                    role = 10049,
                    time = 0.5,
                    move = "left_1"
                },
                {
                    role = 10036,
                    time = 0.5,
                    move = "right_1"
                },
                {
                    delay = 0.8
                },
            }
        },
        -- 队长！
        {
            role = 10049,
            say = "story_801609_end_038_A_011",
            roleVoice = "6009",
            sayRoleName = "role_name_10049"
        },
        -- 刹那间，我刚刚放松的神经变得紧张起来。
        {
            role = 0,
            say = "story_801609_end_038_A_012"
        },
        -- 哈啊……你没事真是太好了！
        {
            role = 10049,
            say = "story_801609_end_038_A_013",
            state = "KAIXIN"
        },
        -- 刚刚把我吓坏了~☆
        {
            role = 10049,
            say = "story_801609_end_038_A_014"
        },
        -- 我松了口气——是真的艾拉。
        {
            role = 0,
            say = "story_801609_end_038_A_015"
        },
        -- 你看见我掉下来了？
        {
            menu = {
                {
                    jump = "Story_True_TrueEnd_017",
                    text = "story_801609_end_038_A_016"
                },
            }
        },
    },
    Story_True_TrueEnd_017 = {
        -- 是啊！好危险！那个时候我还以为你身后有人，但工作人员说只有队长你一个人在上面……
        {
            role = 10049,
            say = "story_801609_end_038_A_017",
            state = "JINGYA"
        },
        -- 究竟发生什么了呀？
        {
            role = 10049,
            say = "story_801609_end_038_A_018"
        },
        -- 说来话长……
        {
            menu = {
                {
                    jump = "Story_True_TrueEnd_020",
                    text = "story_801609_end_038_A_019"
                },
            }
        },
    },
    Story_True_TrueEnd_020 = {
        -- 总之，你没事就好啦~☆
        {
            role = 10049,
            say = "story_801609_end_038_A_020",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10049_13"
        },
        -- 虽然看起来没受什么伤，但最好还是去医院看看比较好。虽然很可惜，但今天的约会就到此为止吧。
        {
            role = 10049,
            say = "story_801609_end_038_A_021"
        },
        -- 绘芽子附议！突然从摩天轮上坠落，可是相当严重的问题呢！
        {
            role = 10036,
            say = "story_801609_end_038_A_022",
            subState = "WEIXIAO"
        },
        -- 刚刚已经给队长呼叫的士了，先去乐园外等候吧！
        {
            role = 10036,
            say = "story_801609_end_038_A_023",
            subState = "KAIXIN"
        },
        -- 重新回到大家身边的感觉很好，但有一件事我却始终在意……
        {
            role = 0,
            say = "story_801609_end_038_A_024"
        },
        -- 你们有看见
        -- 一个穿着制服的女孩吗？
        {
            menu = {
                {
                    jump = "Story_True_TrueEnd_026",
                    text = "story_801609_end_038_A_025_001"
                },
                {
                    jump = "Story_True_TrueEnd_026",
                    text = "story_801609_end_038_A_025_002"
                },
            }
        },
    },
    Story_True_TrueEnd_026 = {
        -- 她穿着秀樱学园的制服，手臂上戴着风纪委员袖标，一头黑发，看起来有些冷漠。
        {
            role = 1,
            say = "story_801609_end_038_A_026"
        },
        -- …………
        -- …………
        {
            role = 10049,
            say = "story_801609_end_038_A_027",
            state = "JINGYA"
        },
        -- …………
        -- …………
        {
            role = 10036,
            say = "story_801609_end_038_A_028",
            state = "normal",
            subState = "normal"

        },
        -- 不太清楚队长你指的是哪位呢……
        {
            role = 10049,
            say = "story_801609_end_038_A_029",
            state = "WUNAI"
        },
        -- 绘芽子印象中没有这个人哦。
        {
            role = 10036,
            say = "story_801609_end_038_A_030",
            subState = "normal"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10049
                },
                {
                    fadeOut = 0.3,
                    role = 10036
                },
                {
                    scene = "bg_black",
                    time = 2,
                    transition = "blur"
                },
                {
                    delay = 2
                }
            }
        },
        -- 在那之后，我尝试向天海汐月打听椿的消息，也亲自去秀樱学园探访过，但都一无所获。
        {
            role = 0,
            say = "story_801609_end_038_A_031"
        },
        -- 就仿佛从来不存在这个人一般，一切难道都是我的梦？
        {
            role = 0,
            say = "story_801609_end_038_A_032"
        },
        -- 然而那个随我一同返回这个世界的信标变身器又无时无刻不在提醒着我——
        {
            role = 0,
            say = "story_801609_end_038_A_033"
        },
        -- 并非如此。
        {
            role = 0,
            say = "story_801609_end_038_A_034"
        },
        {
            jump = "Story_end_7"
        }
    },
    Story_RealEnd = {
        {
            commends = {
                {
                    soundEffect = "se_phone_put_through"
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 电梯门在我眼前洞开。
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_801609_end_038_B_001"
        },
        -- （走入）
        {
            menu = {
                {
                    jump = "Story_RealEnd_003",
                    text = "story_801609_end_038_B_002",
                    lockPlotId4Anniv = 8
                },
            }
        },
    },
    Story_RealEnd_003 = {
        -- 我走入电梯内，电梯门随即关闭。电梯开始逐渐上升，并且速度越来越快。
        {
            role = 0,
            say = "story_801609_end_038_B_003"
        },
        -- 在经过漫长得似乎永无止境的运行后，电梯速度终于减慢。
        {
            role = 0,
            say = "story_801609_end_038_B_004"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    scene = "cg_801609_003",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        -- Admin ->  role_emeko.state(\\"shock\\")&say(text_038_005)
        -- System.out -> 绘芽子(惊讶)：呀！大家快来！队长醒了！
        {
            role = 0,
            say = "story_801609_end_038_B_005",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    bgm = "amb_dataWave",
                    time = 2
                },
                {
                    skipTo = "Story_end_8"
                }
            }
        },
        -- Admin -> menu(text_038_006_1,text_038_006_2)
        -- System.out -> 选项1：绘芽子？
        -- System.out -> 选项2：你怎么……
        {
            role = 0,
            say = "story_801609_end_038_B_006"
        },
        -- Admin ->  role_emeko.state(\\"shock\\")&say(text_038_007)
        -- System.out -> 绘芽子(惊讶)：队长刚刚从摩天轮上坠落，好危险！
        {
            role = 0,
            say = "story_801609_end_038_B_007"
        },
        -- Admin ->  role_emeko.state(\\"shock\\")&say(text_038_008)
        -- System.out -> 绘芽子(惊讶)：幸好绘芽子当时正在天空表演，一发现异常马上就冲过来接住你了！
        {
            role = 0,
            say = "story_801609_end_038_B_008"
        },
        -- Admin ->  role_emeko.state(\\"concerned\\")&say(text_038_009)
        -- System.out -> 绘芽子(关切)：你刚刚晕了34秒，现在感觉怎样，有没有哪里不适？
        {
            role = 0,
            say = "story_801609_end_038_B_009"
        },
        -- Admin -> menu(text_038_010_1)
        -- System.out -> 选项1：我还好
        {
            role = 0,
            say = "story_801609_end_038_B_010"
        },
        -- 一切都由数据流构成，二进制代码如瀑布般不断冲刷并构成着这个世界，和我眼前的少女。
        {
            role = 0,
            say = "story_801609_end_038_B_011"
        },
        -- Admin ->  role_ella.state(\\"shock\\")&say(text_038_011)
        -- System.out -> 艾拉(惊讶)：队长！
        {
            role = 0,
            say = "story_801609_end_038_B_012"
        },
        -- Admin ->  role_ella.state(\\"concerned\\")&say(text_038_013)
        -- System.out -> 艾拉(关切)：哈啊……你没事真是太好了！
        {
            role = 0,
            say = "story_801609_end_038_B_013"
        },
        -- 刹那间，我刚刚放松的神经变得紧张起来。但紧接着，我立刻意识到这是真的艾拉，而非暗俑。
        {
            role = 0,
            say = "story_801609_end_038_B_014"
        },
        -- 因为她的数据流中清晰地标示着代表身份的序列，我甚至能从配置表中得知她接下来要说的话——
        {
            role = 0,
            say = "story_801609_end_038_B_015"
        },
        -- Admin ->  role_ella.state(\\"concerned\\")&say(text_038_014)
        -- System.out -> 艾拉(关切)：刚刚把我吓坏了~☆
        {
            role = 0,
            say = "story_801609_end_038_B_016"
        },
        -- 接下来，她们会提议让我去医院。
        {
            role = 0,
            say = "story_801609_end_038_B_017"
        },
        -- Admin ->  role_ella.state(\\"happy\\")&say(text_038_020)
        -- System.out -> 艾拉(开心)：总之，你没事就好啦~☆
        {
            role = 0,
            say = "story_801609_end_038_B_018"
        },
        -- Admin ->  role_ella.state(\\"smile\\")&say(text_038_021)
        -- System.out -> 艾拉(微笑)：虽然看起来没受什么伤，但最好还是去医院看看比较好。虽然很可惜，但今天的约会就到此为止吧。
        {
            role = 0,
            say = "story_801609_end_038_B_019"
        },
        -- Admin ->  role_emeko.state(\\"concerned\\")&say(text_038_022)
        -- System.out -> 绘芽子(关切)：绘芽子附议！突然从摩天轮上坠落，可是相当严重的问题呢！
        {
            role = 0,
            say = "story_801609_end_038_B_020"
        },
        -- Admin ->  role_emeko.state(\\"concerned\\")&say(text_038_023)
        -- System.out -> 绘芽子(关切)：刚刚已经给队长呼叫的士了，先去乐园外等候吧……
        {
            role = 0,
            say = "story_801609_end_038_B_021"
        },
        -- 我没有再去在意两人的言语，因为未来发生的所有事件都已被编入流动的代码中，一目了然。
        {
            role = 0,
            say = "story_801609_end_038_B_022"
        },
        -- 当我试图寻找电梯返回时，却发现它已不见踪影。而这里的一切都不再循环往复，宛如一个真实的世界。
        {
            role = 0,
            say = "story_801609_end_038_B_023"
        },
        -- ——也许这就是真实的世界。
        {
            role = 0,
            say = "story_801609_end_038_B_024"
        },
        -- todo：END
        {
            jump = "Story_end_8"
        }
    },
    Story_True_BadEnd3 = {
        {
            commends = {
                {
                    soundEffect = "se_phone_put_through"
                },
                {
                    delay = 0.2
                },
                {
                    uiDisplay = true
                },
                {
                    skipTo = "Story_end_3"
                }
            }
        },
        -- 操作盘上响起错误的提示音，电梯门没有开启。
        {
            role = 0,
            say = "story_801609_end_038_C_001"
        },
        -- 是我哪里输错了，还是假艾拉给了我错误的密码？接下来该怎么办？
        {
            role = 0,
            say = "story_801609_end_038_C_002"
        },
        -- 我等待了许久，翡月的电话都始终未曾再响起。
        {
            role = 0,
            say = "story_801609_end_038_C_003"
        },
        -- 后来我尝试向她发送短讯，同样没有回复。
        {
            role = 0,
            say = "story_801609_end_038_C_004"
        },
        -- 时间的概念逐渐消失，我试图寻找另外的办法离开地下室，全部失败。
        {
            role = 0,
            say = "story_801609_end_038_C_005"
        },
        -- 即便抱着侥幸的心理，重新在电梯上胡乱输入一通，电梯门依旧死死闭合。
        {
            role = 0,
            say = "story_801609_end_038_C_006"
        },
        -- 手里的信标变身器始终冰冷如废铁。
        {
            role = 0,
            say = "story_801609_end_038_C_007"
        },
        -- 我再也回不去了。
        {
            role = 0,
            say = "story_801609_end_038_C_008"
        },
        {
            jump = "Story_end_3"
        }
    },
    Story_Wrong_1 = {
        {
            commends = {
                {
                    soundEffect = "se_phone_put_through"
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 输好了。
        {
            role = 1,
            say = "story_801609_end_011"
        },
        -- 第二个单词是【City】。
        {
            role = 50005,
            say = "story_801609_end_012"
        },
        -- （输入【Street】）
        -- （输入【City】）
        -- （输入【Matrix】）
        {
            menu = {
                {
                    jump = "Story_Wrong_2",
                    text = "story_801609_end_013_001"
                },
                {
                    jump = "Story_Wrong_2",
                    text = "story_801609_end_013_002"
                },
                {
                    jump = "Story_Wrong_2",
                    text = "story_801609_end_013_003"
                },
            }
        },
    },
    Story_Wrong_2 = {
        {
            commends = {
                {
                    soundEffect = "se_phone_put_through"
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 好了。
        {
            role = 1,
            say = "story_801609_end_014"
        },
        -- 第三个单词是【Happy】。
        {
            role = 50005,
            say = "story_801609_end_015"
        },
        -- （输入【Bad】）
        -- （输入【Happy】）
        -- （输入【Has】）
        {
            menu = {
                {
                    jump = "Story_Wrong_3",
                    text = "story_801609_end_016_001"
                },
                {
                    jump = "Story_Wrong_3",
                    text = "story_801609_end_016_002"
                },
                {
                    jump = "Story_Wrong_3",
                    text = "story_801609_end_016_003"
                },
            }
        },
    },
    Story_Wrong_3 = {
        {
            commends = {
                {
                    soundEffect = "se_phone_put_through"
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 剩下最后一个。
        {
            role = 1,
            say = "story_801609_end_017"
        },
        -- 最后一个单词是——
        {
            role = 50005,
            say = "story_801609_end_018"
        },
        {
            commends = {
                {
                    soundEffect = "se_intercom_put_through"
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 电话突然被切断
        {
            role = 0,
            say = "story_801609_end_019"
        },
        -- 喂喂？
        {
            menu = {
                {
                    jump = "Story_Wrong_3_21",
                    text = "story_801609_end_020"
                },
            }
        },
    },
    Story_Wrong_3_21 = {
        -- 哈喽队长！
        {
            role = 10049,
            say = "story_801609_end_021"
        },
        -- 暗俑？
        {
            menu = {
                {
                    jump = "Story_Wrong_3_24",
                    text = "story_801609_end_022"
                },
            }
        },
        -- 你又要做什么？
        {
            menu = {
                {
                    jump = "Story_Wrong_3_24",
                    text = "story_801609_end_023"
                },
            }
        },
    },
    Story_Wrong_3_24 = {
        -- 一副不耐烦的语气呢，在摩天轮上的时候也是，在Lv霓虹商厦的时候也是，队长就这么不喜欢我？
        {
            role = 10049,
            say = "story_801609_end_024"
        },
        -- 人家只是想最后再和你说说话而已，没别的想法哦！
        {
            role = 10049,
            say = "story_801609_end_025"
        },
        -- 首先，恭喜你即将逃离成功。那个暗中帮助你的人很厉害呢，竟然会知道地下室的秘密，还能和你通讯。
        {
            role = 10049,
            say = "story_801609_end_026"
        },
        -- 蔚星上有这么多藏龙卧虎的存在，我们的计划实施起来还真是困难重重啊，不过——
        {
            role = 10049,
            say = "story_801609_end_027"
        },
        -- 最棘手的那个已经解决啦！可喜可贺，可喜可贺！
        {
            role = 10049,
            say = "story_801609_end_028"
        },
        -- 椿？
        -- 她怎么了？
        {
            menu = {
                {
                    jump = "Story_Wrong_3_30",
                    text = "story_801609_end_029_001"
                },
                {
                    jump = "Story_Wrong_3_30",
                    text = "story_801609_end_029_002"
                },
            }
        },
    },
    Story_Wrong_3_30 = {
        -- 她现在过得可开心了，用蔚星上的话说叫……乐不思蜀！
        {
            role = 10049,
            say = "story_801609_end_030"
        },
        -- 那些在现实中无法企及的梦想和快乐，在这里都触手可及，至于蔚星嘛，她大概是顾不上啦。
        {
            role = 10049,
            say = "story_801609_end_031"
        },
        -- 呀！再聊下去的话密码要改变了！就不耽误队长回家的旅途啦！
        {
            role = 10049,
            say = "story_801609_end_032"
        },
        -- 最后一个单词是【Anniversary】，祝你庆典愉快，队长！
        {
            role = 10049,
            say = "story_801609_end_033"
        },
        -- 电话挂断了。
        {
            role = 0,
            say = "story_801609_end_034"
        },
        -- 电梯密码每隔一段时间就会改变，我应该继续等翡月的电话，还是输入假艾拉所说的那个【Anniversary】？
        {
            role = 0,
            say = "story_801609_end_035"
        },
        -- 如果翡月不再打电话来了呢？
        {
            role = 0,
            say = "story_801609_end_036"
        },
        -- （等待翡月）
        -- （输入【Anniversary】）
        -- （输入【You】）
        {
            menu = {
                {
                    jump = "Story_True_BadEnd1",
                    text = "story_801609_end_037_A_001"
                },
                {
                    jump = "Story_True_BadEnd3",
                    text = "story_801609_end_037_B_001"
                },
                {
                    jump = "Story_True_BadEnd3",
                    text = "story_801609_end_037_C_001"
                },
            }
        },
    },
    Story_True_2 = {
        {
            commends = {
                {
                    soundEffect = "se_phone_put_through"
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 输好了。
        {
            role = 1,
            say = "story_801609_end_011"
        },
        -- 第二个单词是【City】。
        {
            role = 50005,
            say = "story_801609_end_012"
        },
        -- （输入【Street】）
        -- （输入【City】）
        -- （输入【Matrix】）
        {
            menu = {
                {
                    jump = "Story_Wrong_2",
                    text = "story_801609_end_013_001",
                    lockPlotId4Anniv = 3
                },
                {
                    jump = "Story_Wrong_2",
                    text = "story_801609_end_013_002",
                    lockPlotId4Anniv = 3
                },
                {
                    jump = "Story_True_2_True",
                    text = "story_801609_end_013_003"
                },
            }
        },
    },
    Story_True_2_True = {
        {
            commends = {
                {
                    soundEffect = "se_phone_put_through"
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 好了。
        {
            role = 1,
            say = "story_801609_end_014"
        },
        -- 第三个单词是【Happy】。
        {
            role = 50005,
            say = "story_801609_end_015"
        },
        -- （输入【Bad】）
        -- （输入【Happy】）
        -- （输入【Has】）
        {
            menu = {
                {
                    jump = "Story_Wrong_3",
                    text = "story_801609_end_016_001",
                    lockPlotId4Anniv = 3
                },
                {
                    jump = "Story_Wrong_3",
                    text = "story_801609_end_016_002",
                    lockPlotId4Anniv = 3
                },
                {
                    jump = "Story_True_2_True_True",
                    text = "story_801609_end_016_003"
                },
            }
        },
    },
    Story_True_2_True_True = {
        {
            commends = {
                {
                    soundEffect = "se_phone_put_through"
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 剩下最后一个。
        {
            role = 1,
            say = "story_801609_end_017"
        },
        -- 最后一个单词是——
        {
            role = 50005,
            say = "story_801609_end_018"
        },
        {
            commends = {
                {
                    soundEffect = "se_intercom_put_through"
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 电话突然被切断
        {
            role = 0,
            say = "story_801609_end_019"
        },
        -- 喂喂？
        {
            menu = {
                {
                    jump = "Story_Real_3_21",
                    text = "story_801609_end_020"
                },
            }
        },
    },
    Story_Real_3_21 = {
        -- 哈喽队长！
        {
            role = 10049,
            say = "story_801609_end_021"
        },
        -- 暗俑？
        -- 你又要做什么？
        {
            menu = {
                {
                    jump = "Story_Real_3_24",
                    text = "story_801609_end_022"
                },
                {
                    jump = "Story_Real_3_24",
                    text = "story_801609_end_023"
                },
            }
        },
    },
    Story_Real_3_24 = {
        -- 一副不耐烦的语气呢，在摩天轮上的时候也是，在Lv霓虹商厦的时候也是，队长就这么不喜欢我？
        {
            role = 10049,
            say = "story_801609_end_024"
        },
        -- 人家只是想最后再和你说说话而已，没别的想法哦！
        {
            role = 10049,
            say = "story_801609_end_025"
        },
        -- 首先，恭喜你即将逃离成功。那个暗中帮助你的人很厉害呢，竟然会知道地下室的秘密，还能和你通讯。
        {
            role = 10049,
            say = "story_801609_end_026"
        },
        -- 蔚星上有这么多藏龙卧虎的存在，我们的计划实施起来还真是困难重重啊，不过——
        {
            role = 10049,
            say = "story_801609_end_027"
        },
        -- 最棘手的那个已经解决啦！可喜可贺，可喜可贺！
        {
            role = 10049,
            say = "story_801609_end_028"
        },
        -- 椿？
        -- 她怎么了？
        {
            menu = {
                {
                    jump = "Story_Real_3_30",
                    text = "story_801609_end_029_001"
                },
                {
                    jump = "Story_Real_3_30",
                    text = "story_801609_end_029_002"
                },
            }
        },
    },
    Story_Real_3_30 = {
        -- 她现在过得可开心了，用蔚星上的话说叫……乐不思蜀！
        {
            role = 10049,
            say = "story_801609_end_030"
        },
        -- 那些在现实中无法企及的梦想和快乐，在这里都触手可及，至于蔚星嘛，她大概是顾不上啦。
        {
            role = 10049,
            say = "story_801609_end_031"
        },
        -- 呀！再聊下去的话密码要改变了！就不耽误队长回家的旅途啦！
        {
            role = 10049,
            say = "story_801609_end_032"
        },
        -- 最后一个单词是【Anniversary】，祝你庆典愉快，队长！
        {
            role = 10049,
            say = "story_801609_end_033"
        },
        -- 电话挂断了。
        {
            role = 0,
            say = "story_801609_end_034"
        },
        -- 电梯密码每隔一段时间就会改变，我应该继续等翡月的电话，还是输入假艾拉所说的那个【Anniversary】？
        {
            role = 0,
            say = "story_801609_end_035"
        },
        -- 如果翡月不再打电话来了呢？
        {
            role = 0,
            say = "story_801609_end_036"
        },
        -- （等待翡月）
        -- （输入【Anniversary】）
        -- （输入【You】）
        {
            menu = {
                {
                    jump = "Story_True_BadEnd1",
                    text = "story_801609_end_037_A_001"
                },
                {
                    jump = "Story_True_BadEnd3",
                    text = "story_801609_end_037_B_001"
                },
                {
                    jump = "Story_RealEnd",
                    text = "story_801609_end_037_C_001"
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
                    scene = "bg_hotel_room_danger",
                    transition = "blur",
                    time = 0
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    bgm = "amb_underground_parking"
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            jump = "Story_076"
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
    Story_end_7 = {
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
                    scene = "cg_4th_end_7_jp",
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
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "cg_4th_end_7_change_jp",
                    transition = "blur",
                    time = 0.1
                },
                {
                    delay = 0.1
                },
                {
                    scene = "cg_4th_end_7_jp",
                    transition = "blur",
                    time = 0.1
                },
                {
                    delay = 0.1
                },
                {
                    scene = "cg_4th_end_7_change_jp",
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
    Story_end_8 = {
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
                    scene = "cg_4th_end_8",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "amb_dataWave",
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
                    time = 1
                },
                {
                    scene = "cg_4th_end_8_change",
                    transition = "blur",
                    time = 0.1
                },
                {
                    delay = 1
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
}
