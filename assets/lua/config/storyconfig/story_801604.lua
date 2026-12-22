return {
    title = "story_801604_title",
    desc = "story_801604_desc",
    chapter_id = "801604",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 场景资源
    -- 场景切换资源:
    --   - bg_black
    --   - bg_pool
    --   - bg_pool_down
    --   - bg_under_pool
    --   - cg_801601_002
    -- 滤镜资源:
    --   - filter_water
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
        -- 'item_8016_002'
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
        -- '队长立绘'
        [2] = {
            role_id = 20007,
            name = "player_name",
            sex = 2,
            scale = { x = 0.9, y = 0.9 },
            offset = { x = 0, y = 0 },
            custom = "4th_role_0"
        },
        -- '大黄鸭'
        [40003] = {
            role_id = 40003,
            name = "story_role_name_50010",
            custom = "4th_monster_4",
            sex = 1,
            scale = { x = 0.7, y = 0.7 },
            offset = { x = -30, y = -0 }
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
                    scene = "bg_black",
                    transition = "blur",
                    time = 0,
                },
                {
                    delay = 0.5
                },
                {
                    soundEffect = "se_story_fall_water"
                },
                {
                    delay = 1
                }
            }
        },
        -- 在从Lv停车场切出的一瞬间，我失去支撑向下坠落，砸进了水中。
        {
            role = 0,
            say = "story_801604_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        -- 眼前是光怪陆离的模糊光晕，耳边不断涌现着气泡和水流的嗡鸣声，我失去了方向感，徒劳地伸手挥舞着。
        {
            role = 0,
            say = "story_801604_002"
        },
        -- 随后，一只手抓住了我的胳膊，随着它的用力拉拽，
        {
            role = 0,
            say = "story_801604_003"
        },
        -- 下一刻，潮水散去，空气重新回到我的肺中。
        {
            role = 0,
            say = "story_801604_004"
        },
        {
            commends = {
                {
                    scene = "bg_pool_down",
                    transition = "blur",
                    time = 1.0,
                    roleOut = true
                },
                {
                    bgm = "amb_poor",
                    time = 2
                },
                {
                    delay = 1.5
                },
                -- {
                --     filter = "filter_water",
                --     layer = "forward",
                --     time = 1.0
                -- },
                {
                    role = 50002,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- %s，你还好吗？
        {
            role = 50002,
            say = "story_801604_005",
            nameInject = true
        },
        -- 我呛了几口水，趴在水池边缘拼命咳嗽，下意识接过椿递来的一张手帕，擦掉黏着眼睛的水花。
        {
            role = 0,
            say = "story_801604_006"
        },
        -- {
        --     commends = {
        --         {
        --             filter = "",
        --             time = 0.5
        --         },
        --     }
        -- },
        -- 谢谢
        -- 好些了
        {
            menu = {
                {
                    jump = "Story_008",
                    text = "story_801604_007_001"
                },
                {
                    jump = "Story_008",
                    text = "story_801604_007_002"
                },
            }
        },
    },
    Story_008 = {
        -- 嗯。
        {
            role = 50002,
            say = "story_801604_008"
        },
        -- 少女向我伸手。
        {
            role = 0,
            say = "story_801604_009"
        },
        -- （交还手帕）
        -- （握住她的手）
        {
            menu = {
                {
                    jump = "Story_010_A",
                    text = "story_801604_010_A_001"
                },
                {
                    jump = "Story_010_B",
                    text = "story_801604_010_B_001"
                },
            }
        },
    },
    Story_010_A = {
        -- 诶？呃……
        {
            role = 50002,
            say = "story_801604_010_A_002",
            state = "HAIXIU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-11"
                }
            }
        },
        -- 少女不知为何有些羞窘，接过了手帕，拧干。
        {
            role = 0,
            say = "story_801604_010_A_003"
        },
        -- 而我顺势撑着泳池边缘爬上了岸。
        {
            role = 0,
            say = "story_801604_010_A_004"
        },
        {
            commends = {
                {
                    scene = "bg_pool",
                    transition = "blur",
                    time = 1.0,
                    roleOut = false
                },
                {
                    delay = 1.3
                }
            }
        },
        {
            jump = "Story_011"
        },
    },
    Story_010_B = {
        -- 来，一、二……三！
        {
            role = 50002,
            say = "story_801604_010_B_002",
            state = "YANSU"
        },
        {
            commends = {
                {
                    scene = "bg_pool",
                    transition = "blur",
                    time = 1.0,
                    roleOut = false
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 借着少女的帮助，我轻松爬上了岸。
        {
            role = 0,
            say = "story_801604_010_B_003"
        },
        -- 再将手帕拧干后，递还给了她。
        {
            role = 0,
            say = "story_801604_010_B_004"
        },
        {
            jump = "Story_011"
        },
    },
    Story_011 = {
        -- 你都湿透了……
        {
            role = 50002,
            say = "story_801604_011",
            state = "WUNAI",
            commends = {
                {
                    phoneBtnDisplay = true
                }
            }
        },
        -- 没关系
        -- 有点倒霉
        {
            menu = {
                {
                    jump = "Story_013",
                    text = "story_801604_012_001"
                },
                {
                    jump = "Story_013",
                    text = "story_801604_012_002"
                },
            }
        },
    },
    Story_013 = {
        -- 这里没有别人，要不然……你把衣服脱掉好了。
        {
            role = 50002,
            say = "story_801604_013",
            state = "HAIXIU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-2"
                }
            }
        },
        -- 我不会偷看的。
        {
            role = 50002,
            say = "story_801604_014"
        },
        -- 被这么一说
        -- 反而有点……
        {
            menu = {
                {
                    jump = "Story_016",
                    text = "story_801604_015_001"
                },
                {
                    jump = "Story_016",
                    text = "story_801604_015_002"
                },
            }
        },
    },
    Story_016 = {
        -- …………
        {
            role = 50002,
            say = "story_801604_016",
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice = "7007"
                }
            }
        },
        -- 咦？那里好像有衣服。
        {
            role = 50002,
            say = "story_801604_017",
            state = "JINGYA",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-11"
                }
            }
        },
        -- 顺着少女的视线望去，在一间同样被水浸湿的房间里，从一个倾倒的货柜中，隐约露出了某种服装的一角。
        {
            role = 0,
            say = "story_801604_018"
        },
        -- 一种白色的工作服，看起来和先前变形者所穿着的服装很像。
        {
            role = 0,
            say = "story_801604_019"
        },
        -- 这个衣服，你能穿上吗？
        {
            role = 50002,
            say = "story_801604_020",
            state = "YANSU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-2"
                }
            }
        },
        -- 虽然有些怪怪的，但是把湿衣服换下比较好吧。
        {
            role = 50002,
            say = "story_801604_021"
        },
        -- 看起来是通用的尺码，对我而言刚刚好。此刻我已经感受到了身上传来的凉意，也没有别的选择了。
        {
            role = 0,
            say = "story_801604_022"
        },
        -- 只能这样了
        -- 可以稍微等我一下吗？
        {
            menu = {
                {
                    jump = "Story_024",
                    text = "story_801604_023_001"
                },
                {
                    jump = "Story_024",
                    text = "story_801604_023_002"
                },
            }
        },
    },
    Story_024 = {
        -- 嗯，我在外面等你。
        {
            role = 50002,
            say = "story_801604_024",
            state = "normal",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-1"
                }
            }
        },
        {
            commends = {
                {
                    role = 50002,
                    time = 1,
                    move = "right_4"
                },
                {
                    role = 50002,
                    fadeOut = 1
                },
                {
                    delay = 1.3
                },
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
        -- （换装中……）
        {
            role = 0,
            say = "story_801604_025",
            commends = {
                {
                    soundEffect = "se_swish"
                }
            }
        },
        -- 折腾了好一番功夫，我终于将这套复杂的装备穿上了身。
        {
            role = 0,
            say = "story_801604_026",
            gray = "none"
        },
        {
            commends = {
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
        -- 舒适性意外不错，并没有想象中的闷热，服装的材质看起来很特殊，面罩可以自由开合。
        {
            role = 0,
            say = "story_801604_027",
            gray = "none"
        },
        -- 内部还配备了一套紧急供氧系统，附上了简单的使用说明，不知是在什么情景下才会用到。
        {
            role = 0,
            say = "story_801604_028",
            gray = "none"
        },
        {
            commends = {
                {
                    role = 2,
                    fadeOut = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 整理完毕后，我走出了房间。
        {
            role = 0,
            say = "story_801604_029"
        },
        {
            commends = {
                {
                    scene = "bg_pool",
                    transition = "blur",
                    time = 1.0,
                    roleOut = true
                },
                {
                    delay = 1.5
                },
                {
                    role = 50002,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                },
            }
        },
        -- 换好了？
        {
            role = 50002,
            say = "story_801604_030"
        },
        -- …………
        -- …………
        {
            role = 50002,
            say = "story_801604_031",
            state = "YANSU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-2"
                }
            }
        },
        -- 怎么了？
        -- 很怪吗？
        {
            menu = {
                {
                    jump = "Story_033",
                    text = "story_801604_032_001"
                },
                {
                    jump = "Story_033",
                    text = "story_801604_032_002"
                },
            }
        },
    },
    Story_033 = {
        -- 不……我只是想，如果发生了什么意外，我们该怎样去分辨对方是不是本人。
        {
            role = 50002,
            say = "story_801604_033",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_15"
                }
            }
        },
        -- 也许会再次遭遇变形者，也许会遇到其他更加复杂的情况，如果把危险实体当作了对方的话……
        {
            role = 50002,
            say = "story_801604_034"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 50002
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 1,
                    roleOut = true
                },
                {
                    delay = 1.3
                },
                {
                    scene = "cg_801601_003",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    filter = "filter_memories",
                    layer = "forward",
                    time = 1.5,
                },
                {
                    delay = 1.7
                }
            }
        },
        -- 椿的担心不无道理，这让我不禁想起了游乐园里的两个“艾拉”。
        {
            role = 0,
            say = "story_801604_035"
        },
        -- 现在回想起来，尽管外表极为相似，但对方的语气却和平时的艾拉有着显著的差异。
        {
            role = 0,
            say = "story_801604_036"
        },
        -- 就比如“队长”和“队长~☆”。
        {
            role = 0,
            say = "story_801604_037"
        },
        {
            commends = {
                {
                    filter = "",
                    time = 1
                },
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 1.0,
                    roleOut = true
                },
                {
                    delay = 1
                },
                {
                    scene = "bg_pool",
                    time = 1.5,
                    transition = "blur",
                },
                {
                    delay = 1.5
                },
                {
                    role = 50002,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 定个暗号怎样？
        -- 一个只有我们知道的暗号
        {
            menu = {
                {
                    jump = "Story_039",
                    text = "story_801604_038_001"
                },
                {
                    jump = "Story_039",
                    text = "story_801604_038_002"
                },
            }
        },
    },
    Story_039 = {
        -- 诶？暗号吗……不知道是否可行。
        {
            role = 50002,
            say = "story_801604_039",
            state = "JINGYA"
        },
        -- 你想定一个什么样的暗号呢？
        {
            role = 50002,
            say = "story_801604_040",
            state = "YANSU"
        },
        -- 还没想好
        -- 一边找路一边想吧
        {
            menu = {
                {
                    jump = "Story_042",
                    text = "story_801604_041_001"
                },
                {
                    jump = "Story_042",
                    text = "story_801604_041_002"
                },
            }
        },
    },
    Story_042 = {
        -- 嗯……我们接下来要去的层级是Lv学校，资料库中说，需要找到一只特殊的小黄鸭。
        {
            role = 50002,
            say = "story_801604_042",
            state = "normal"
        },
        -- 问题在于，什么才能被称为“特殊”？
        {
            role = 50002,
            say = "story_801604_043",
            state = "YANSU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_12"
                }
            }
        },
        -- 周围的水池里有许多一模一样的小黄鸭，是不是要找到其中不同的那只？
        {
            role = 50002,
            say = "story_801604_044"
        },
        -- 按照停车场的经验来看
        -- 那只小黄鸭大概特殊到一眼就能看出来
        {
            menu = {
                {
                    jump = "Story_046",
                    text = "story_801604_045_001"
                },
                {
                    jump = "Story_046",
                    text = "story_801604_045_002"
                },
            }
        },
    },
    Story_046 = {
        -- 我也这么觉得，仅仅是有着细微差异，应该不足以表明它的特殊性，我们暂时用不着去玩找不同的游戏。
        {
            role = 50002,
            say = "story_801604_046",
            state = "WEIXIAO",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_7"
                }
            }
        },
        -- 你看起来松了一口气
        -- 不喜欢这种游戏吗？
        {
            menu = {
                {
                    jump = "Story_048",
                    text = "story_801604_047_001"
                },
                {
                    jump = "Story_048",
                    text = "story_801604_047_002"
                },
            }
        },
    },
    Story_048 = {
        -- 不，不是不喜欢，是不擅长。
        {
            role = 50002,
            say = "story_801604_048",
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_15"
                }
            }
        },
        -- 我很少有机会去接触这类游戏。
        {
            role = 50002,
            say = "story_801604_049"
        },
        -- 这种事情很少有擅不擅长的说法吧
        -- 该说不擅长的才是大多数？
        {
            menu = {
                {
                    jump = "Story_051",
                    text = "story_801604_050_001"
                },
                {
                    jump = "Story_051",
                    text = "story_801604_050_002"
                },
            }
        },
    },
    Story_051 = {
        -- 哎？是吗……我还以为大家小的时候都经常玩，所以会很擅长。
        {
            role = 50002,
            say = "story_801604_051",
            state = "JINGYA",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-11"
                }
            }
        },
        -- 那种大尺寸的系列画册，一整个页面上放着两张画，用彩色笔圈出不同后，可以寄到编辑部抽取奖品。
        {
            role = 50002,
            say = "story_801604_052",
            state = "YANSU"
        },
        -- 大家下课后经常聚到一起，讨论到底有多少处不同，有时候就连印刷错误都要争吵半天。
        {
            role = 50002,
            say = "story_801604_053"
        },
        -- 除此以外，好像还有连线走迷宫、拼图、侦探解谜之类的，我听他们说起过。
        {
            role = 50002,
            say = "story_801604_054"
        },
        -- 有一次他们实在争吵不出结果，来找我出主意，可是我完全看不明白到底有哪里不同，反倒要别人解释。
        {
            role = 50002,
            say = "story_801604_055",
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-2"
                }
            }
        },
        -- 后来我自己买了一本回家，但是……
        {
            role = 50002,
            say = "story_801604_056"
        },
        -- 怎么了？
        -- 但是什么？
        {
            menu = {
                {
                    jump = "Story_057",
                    text = "story_801604_057_001"
                },
                {
                    jump = "Story_057",
                    text = "story_801604_057_002"
                },
            }
        },
    },
    Story_057 = {
        -- ……被父亲扔进炉子里烧掉了。
        {
            role = 50002,
            say = "story_801604_058",
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-8"
                }
            }
        },
        -- 啥？
        -- 他为什么这么做？
        {
            menu = {
                {
                    jump = "Story_060",
                    text = "story_801604_059_001"
                },
                {
                    jump = "Story_060",
                    text = "story_801604_059_002"
                },
            }
        },
    },
    Story_060 = {
        -- 因为那些是“毫无价值的孩童游戏”，我没有时间浪费在那样的东西上。
        {
            role = 50002,
            say = "story_801604_060",
            state = "NANGUO"
        },
        -- 本来就已经很愚钝了，无法像姐姐那样继承家族的荣耀和使命，如果还不思进取，就会成为家族的累赘……
        {
            role = 50002,
            say = "story_801604_061"
        },
        -- 那个时候，父亲一边说着那样的话，一边让女仆为我换上宴会的和服，问我有没有背住亲戚们的名字。
        {
            role = 50002,
            say = "story_801604_062"
        },
        -- 但我满脑子想的都是这里和这里的形状好像不太一样，那里和那里的颜色好像也不同……搞砸了。
        {
            role = 50002,
            say = "story_801604_063"
        },
        -- 虽然不太了解你的家族情况
        -- 但我想那不是你的问题哦
        {
            menu = {
                {
                    jump = "Story_065",
                    text = "story_801604_064_001"
                },
                {
                    jump = "Story_065",
                    text = "story_801604_064_002"
                },
            }
        },
    },
    Story_065 = {
        -- 呵呵……
        {
            role = 50002,
            say = "story_801604_065",
            state = "WEIXIAO",
            roleVoice = "7004"
        },
        -- 当然不是。
        {
            role = 50002,
            say = "story_801604_066",
            state = "normal"
        },
        -- 诶？
        -- 这反应有些出乎意料……
        {
            menu = {
                {
                    jump = "Story_068",
                    text = "story_801604_067_001"
                },
                {
                    jump = "Story_068",
                    text = "story_801604_067_002"
                },
            }
        },
    },
    Story_068 = {
        -- 难道要我承认：违背孩子的天性，禁止她去参与同龄人的娱乐方式，被强迫着学习无聊的大人社交……
        {
            role = 50002,
            say = "story_801604_068"
        },
        -- 结果把只在家族合影上见过一面的陌生人的名字搞错，即便及时更正，仍旧被惩罚抄名字三百遍的事——
        {
            role = 50002,
            say = "story_801604_069"
        },
        -- 是年仅八岁的我咎由自取吗？
        {
            role = 50002,
            say = "story_801604_070"
        },
        -- 虽然我确实在父亲面前那样承认了。
        {
            role = 50002,
            say = "story_801604_071",
            state = "smile"
        },
        -- “我很抱歉，在舅舅面前失礼，丢了父亲和分家的脸面，我认错，下次一定再也不犯……”
        {
            role = 50002,
            say = "story_801604_072"
        },
        -- 我理所当然地承认了自己的错误，就好像自己真的那么认为，尽心尽力扮演着他们想要的角色……
        {
            role = 50002,
            say = "story_801604_073",
            state = "normal"
        },
        -- 一个乖乖女，一个好孩子，一个透明人。直到现在。
        {
            role = 50002,
            say = "story_801604_074"
        },
        -- 这些事情对我说没关系吗？
        -- 当然我保证不会说出去就是了
        {
            menu = {
                {
                    jump = "Story_076",
                    text = "story_801604_075_001"
                },
                {
                    jump = "Story_076",
                    text = "story_801604_075_002"
                },
            }
        },
    },
    Story_076 = {
        -- ……我不知道。
        {
            role = 50002,
            say = "story_801604_076",
            state = "NANGUO",
            roleVoice = "7007"
        },
        -- 不，有关系。不应该对你说的，让她知道了会很麻烦。能请你忘了我刚刚说的那些吗？
        {
            role = 50002,
            say = "story_801604_077",
            state = "WUNAI"
        },
        -- “她”是？
        -- 其实你大可以放心
        {
            menu = {
                {
                    jump = "Story_078_A",
                    text = "story_801604_078_A_001"
                },
                {
                    jump = "Story_078_B",
                    text = "story_801604_078_B_001"
                },
            }
        },
    },
    Story_078_A = {
        -- 我讨厌的人。
        {
            role = 50002,
            say = "story_801604_078_A_002",
            state = "YANSU"
        },
        -- 话虽如此，她根本就不知道我讨厌她，她甚至可能都不记得我的名字。
        {
            role = 50002,
            say = "story_801604_078_A_003",
            state = "WUNAI",
            roleVoice = "storyVoice_10057_12"
        },
        -- 能引起她注意的除了麻雀以外，大概就只有猫和你了。也是，即便你对她说了我的事，她也不会放在心上吧。
        {
            role = 50002,
            say = "story_801604_078_A_004",
            state = "normal"
        },
        -- 已经得到了自己想要的一切，她又怎么会去关心一个无足轻重的庸才妹妹心底在想些什么呢？
        {
            role = 50002,
            say = "story_801604_078_A_005",
            state = "smile"
        },
        {
            jump = "Story_079"
        },
    },
    Story_078_B = {
        -- 我们在现实中没有交集，我不认识你，也不知道你的家族。如果你想的话，把我当树洞也没关系。
        {
            role = 1,
            say = "story_801604_078_B_002"
        },
        -- 就像我的那些雀士们一样，他们都喜欢来找我谈心，虽然我并不总是能给出有用的建议。
        {
            role = 1,
            say = "story_801604_078_B_003"
        },
        -- 但我不是你的雀士。我甚至都不是一个“雀士”。
        {
            role = 50002,
            say = "story_801604_078_B_004",
            state = "normal"
        },
        -- 我讨厌麻雀。
        {
            role = 50002,
            say = "story_801604_078_B_005",
            state = "YANSU",
            roleVoice = "event-8"
        },
        {
            jump = "Story_079"
        },
    },
    Story_079 = {
        -- %s，你很喜欢诱惑别人对你说出自己的心事。获得他人的秘密对你而言是一件愉快的事吗？
        {
            role = 50002,
            say = "story_801604_079",
            nameInject = true,
            state = "normal"
        },
        -- 想必她也告诉了你很多关于她的事情，如果我说出她的名字、她和我的关系……
        {
            role = 50002,
            say = "story_801604_080"
        },
        -- ……你可以把她的秘密告诉我吗？
        {
            role = 50002,
            say = "story_801604_081",
            state = "WEIXIAO"
        },
        -- 抱歉
        -- 这种事情行不通
        {
            menu = {
                {
                    jump = "Story_083",
                    text = "story_801604_082_001"
                },
                {
                    jump = "Story_083",
                    text = "story_801604_082_002"
                },
            }
        },
    },
    Story_083 = {
        -- 那当她问起的时候……假设她会有在意我的那一天，你也不能对她说起我的秘密。
        {
            role = 50002,
            say = "story_801604_083",
            state = "normal"
        },
        -- 当然
        -- 我保证
        {
            menu = {
                {
                    jump = "Story_085",
                    text = "story_801604_084_001"
                },
                {
                    jump = "Story_085",
                    text = "story_801604_084_002"
                },
            }
        },
    },
    Story_085 = {
        -- 我的秘密就是……
        {
            role = 50002,
            say = "story_801604_085",
            roleVoice = "storyVoice_10057_4"
        },
        {
            commends = {
                {
                    role = 50002,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 5000299,
                    fadeIn = 0.3,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                },
            }
        },
        -- 少女忽然向我靠近，伸出手指，触及我的嘴角。
        {
            role = 0,
            say = "story_801604_086"
        },
        -- 我嫉妒姐姐所拥有的一切。
        {
            role = 5000299,
            say = "story_801604_087",
            state = "WEIXIAO"
        },
        -- （后退一步）
        -- （什么也不做）
        {
            menu = {
                {
                    jump = "Story_088_A",
                    text = "story_801604_088_A_001"
                },
                {
                    jump = "Story_088_B",
                    text = "story_801604_088_B_001"
                },
            }
        },
    },
    Story_088_A = {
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
        -- …………
        -- …………
        {
            role = 50002,
            say = "story_801604_088_A_002",
            state = "normal"
        },
        -- 抱歉，我有些得意忘形了。平时明明克制得很好的。让你讨厌了吗？
        {
            role = 50002,
            say = "story_801604_088_A_003",
            state = "NANGUO",
            roleVoice = "storyVoice_10057_27"
        },
        -- 没有没有
        -- 只是被吓了一跳而已
        {
            menu = {
                {
                    jump = "Story_088_A_005",
                    text = "story_801604_088_A_004_001"
                },
                {
                    jump = "Story_088_A_005",
                    text = "story_801604_088_A_004_002"
                },
            }
        },
    },
    Story_088_A_005 = {
        -- …………
        {
            role = 50002,
            say = "story_801604_088_A_005",
            state = "NANGUO"
        },
        -- ……咦？
        {
            role = 50002,
            say = "story_801604_088_A_006",
            state = "JINGYA",
            roleVoice = "event-11"
        },
        {
            jump = "Story_089"
        },
    },
    Story_088_B = {
        -- …………
        -- …………
        {
            role = 5000299,
            say = "story_801604_088_B_002",
            state = "HAIXIU",
            roleVoice = "event-6"
        },
        -- 看来你很习惯这种事呢，经常有人这么触碰你？
        {
            role = 5000299,
            say = "story_801604_088_B_003"
        },
        -- 其实我挺紧张的
        -- 其实我是面瘫
        {
            menu = {
                {
                    jump = "Story_088_B_005",
                    text = "story_801604_088_B_004_001"
                },
                {
                    jump = "Story_088_B_005",
                    text = "story_801604_088_B_004_002"
                },
            }
        },
    },
    Story_088_B_005 = {
        -- 骗人，哪有表情这么丰富的面瘫……
        {
            role = 5000299,
            say = "story_801604_088_B_005",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10057_11"
        },
        -- ……咦？
        {
            role = 5000299,
            say = "story_801604_088_B_006",
            state = "JINGYA",
            roleVoice = "event-11"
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
        {
            jump = "Story_089"
        },
    },
    Story_089 = {
        -- 少女忽然看向不远处，露出惊讶的表情。
        {
            role = 0,
            say = "story_801604_089",
            gray = "none"
        },
        {
            commends = {
                {
                    role = 50002,
                    fadeOut = 0.3
                },
                {
                    delay = 0.5
                },
            }
        },
        {
            commends = {
                {
                    role = 40003,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 顺着她的目光，一只占满整个房间的巨型小黄鸭赫然出现在我眼中。
        {
            role = 0,
            say = "story_801604_090",
            gray = "none"
        },
        -- 特殊的……“小”黄鸭？
        {
            role = 50002,
            say = "story_801604_091",
            gray = "none"
        },
        -- 确实很特殊
        -- 该说是想不注意到都难吗？
        {
            menu = {
                {
                    jump = "Story_093",
                    text = "story_801604_092_001"
                },
                {
                    jump = "Story_093",
                    text = "story_801604_092_002"
                },
            }
        },
    },
    Story_093 = {
        -- 好可爱，以前只在电视上见过，竟然真的有这么大的小黄鸭啊。
        {
            role = 50002,
            say = "story_801604_093",
            gray = "none"
        },
        -- 椿被这只巨大的小黄鸭吸引着目光，走上前伸手触碰，随即消失，看来是已成功切出。
        {
            role = 0,
            say = "story_801604_094",
            gray = "none"
        },
        -- （伸手触碰）
        {
            menu = {
                {
                    jump = "Story_096",
                    text = "story_801604_095",

                },
            }
        },
    },
    Story_096 = {
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 2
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
                    time = 1.5
                },
                {
                    delay = 2
                },
            }
        },
    },
}
