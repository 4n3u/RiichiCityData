return {
    title = "story_801610_title",
    desc = "story_801610_desc",
    chapter_id = "801610",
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
                "storyLink_801602_1",
                "storyLink_801609_1"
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
                "storyLink_801609_2"
            }
        },
    },
    -- 场景资源
    -- 场景切换资源:
    --   - bg_amusement_part_night
    --   - bg_japanese_room
    --   - cg_801610_1
    Actors = {
        -- 'Story_003'
        -- '不破真昼？''
        [60004] = {
            role_id = 10022,
            name = "story_role_name_doubt_10022",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -50, y = -45}
        },
        -- '十三号'
        [50006] = {
            role_id = 10057,
            skin_id = 1005702,
            name = "story_role_name_801612",
            sex = 1,
            scale = { x = 1.2, y = 1.2 },
            offset = { x = -60, y = -60 }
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
        -- '绘芽子'
        [10036] = {
            role_id = 10036,
            sex = 1,
            name = "role_name_10036",
            scale = { x = 1, y = 1 },
            offset = { x = -50, y = -70 }
        },
        -- '艾拉'
        [10049] = {
            role_id = 10049,
            sex = 1,
            name = "role_name_10049",
            scale = { x = 1, y = 1 },
            offset = { x = -100, y = -20 }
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
                    scene = "bg_amusement_part_night",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
                {
                    role = 10036,
                    fadeIn = 1,
                    fadePos = "center"
                },
                {
                    delay = 1.5
                }
            }
        },
        -- 呀！大家快来！队长醒了！
        {
            role = 10036,
            say = "story_801610_001",
            roleVoice = "7006",
            state = "WEIXIAO",
            subState = "KAIXIN",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    skipTo = "Story_SkipTo"
                }
            }
        },
        -- 绘芽子？
        -- 我在哪？
        {
            menu = {
                {
                    jump = "Story_003",
                    text = "story_801610_002_001"
                },
                {
                    jump = "Story_003",
                    text = "story_801610_002_002"
                },
            }
        },
    },
    Story_003 = {
        -- 当然是在一番街主题乐园呀！队长刚刚从摩天轮上坠落，好危险！
        {
            role = 10036,
            say = "story_801610_003",
            subState = "WEIXIAO"
        },
        -- 幸好绘芽子当时正在天空表演，一发现异常马上就冲过来接住你了！
        {
            role = 10036,
            say = "story_801610_004"
        },
        -- 你刚刚晕了34秒，现在感觉怎样，有没有哪里不适？
        {
            role = 10036,
            say = "story_801610_005",
        },
        -- 有什么地方不对劲。
        {
            role = 0,
            say = "story_801610_006"
        },
        -- 我还好
        {
            menu = {
                {
                    jump = "Story_007",
                    text = "story_801610_007"
                },
            }
        },
    },
    Story_007 = {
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
            say = "story_801610_008",
            roleVoice = "6009"
        },
        -- 刹那间，我刚刚放松的神经变得紧张起来。
        {
            role = 0,
            say = "story_801610_009"
        },
        -- 哈啊……你没事真是太好了！
        {
            role = 10049,
            say = "story_801610_010",
            state = "KAIXIN"
        },
        -- 刚刚把我吓坏了~☆
        {
            role = 10049,
            say = "story_801610_011"
        },
        -- 我松了口气——是真的艾拉。
        {
            role = 0,
            say = "story_801610_012"
        },
        -- 你看见我掉下来了？
        {
            menu = {
                {
                    jump = "Story_014",
                    text = "story_801610_013"
                },
            }
        },
    },
    Story_014 = {
        -- 是啊！好危险！那个时候我还以为你身后有人，但工作人员说只有队长你一个人在上面……
        {
            role = 10049,
            say = "story_801610_014",
            state = "JINGYA"
        },
        -- 究竟发生什么了呀？
        {
            role = 10049,
            say = "story_801610_015"
        },
        -- 我应该还没有离开地下室才对。
        {
            role = 0,
            say = "story_801610_016"
        },
        -- 总之，你没事就好啦~☆
        {
            role = 10049,
            say = "story_801610_017",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10049_13"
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
                    scene = "cg_801610_1",
                    transition = "black",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 1.8
                }
            }
        },
        -- 乐园大游行和烟花秀就快开始了，我们赶紧找个地方一起去看吧~☆
        {
            role = 10049,
            say = "story_801610_018",
            roleVoice=  "storyVoice_10049_19"
        },
        -- 绘芽子附议！这次不仅有超级帅气的大机器人，还有雀丘战队所有成员的无人机肖像排列呢！
        {
            role = 10036,
            say = "story_801610_019",
            roleVoice=  "storyVoice_10036_3"
        },
        -- 那是什么？
        {
            menu = {
                {
                    jump = "Story_020",
                    text = "story_801610_020"
                },
            }
        },
    },
    Story_020 = {
        -- 就是把战队成员的肖像，用上万架无人机排列出来，在天空进行展示。
        {
            role = 10036,
            say = "story_801610_021",
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                }
            }
        },
        -- 这可是天下一番赏冠军队伍才享有的特权哦！
        {
            role = 10036,
            say = "story_801610_022"
        },
        -- 真好啊，我也想有一天能够成为冠军，要不要干脆加入队长你的雀丘战队好了呢？~☆
        {
            role = 10049,
            say = "story_801610_023"
        },
        -- 虽然我无比坚信，凭雀丘战队那些孩子的天赋和努力，将来一定能够成为一番街最顶尖的那批职业雀士。
        {
            role = 0,
            say = "story_801610_024"
        },
        -- 然而我更加清楚地知道，现在的他们仍在为着这个梦想奋斗拼搏。
        {
            role = 0,
            say = "story_801610_025"
        },
        -- 这是名为Lv美梦的地下室层级，并非现实。
        {
            role = 0,
            say = "story_801610_026"
        },
        -- 我知道有个地方可以近距离观看游行，一起去吧队长！~☆
        {
            role = 10049,
            say = "story_801610_027",
            roleVoice = "storyVoice_10049_18"
        },
        -- 还有我还有我！绘芽子也要！
        {
            role = 10036,
            say = "story_801610_028",
            roleVoice = "storyVoice_10036_4"
        },
        {
            jump = "Story_029"
        }
    },
    Story_029 = {
        -- 艾拉和绘芽子一同向我伸出了手，我的选择是——
        {
            role = 0,
            say = "story_801610_029",
            commends = {
                {
                    uiDisplay = false
                }
            }
        },
        -- （牵起两人的手）
        -- 抱歉……
        {
            menu = {
                {
                    jump = "Story_030_A",
                    text = "story_801610_030_A_001",
                    lockPlotId4Anniv = 9
                },
                {
                    jump = "Story_030_B",
                    text = "story_801610_030_B_001",
                    
                },
            }
        },
    },
    Story_030_A = {
        -- 我触碰到了少女的手指，一只纤长细腻，合拢时有力而灼热；一只稍显幼小，手心的肌肤柔滑温润。
        {
            role = 0,
            say = "story_801610_030_A_002",
            commends = {
                {
                    bgm = "bgm_sad_winter",
                    time = 2
                },
                {
                    skipTo = "Story_end_9"
                },
                {
                    uiDisplay = true
                }
            }
        },
        -- 队长，你知道“缸中之脑”吗？
        {
            role = 10049,
            say = "story_801610_030_A_003",
            roleVoice = "storyVoice_10049_9"
        },
        -- 等等，这个绘芽子知道！
        {
            role = 10036,
            say = "story_801610_030_A_004",
            roleVoice = "storyVoice_10036_2"
        },
        -- “缸中之脑”是问：一个人要怎么分辨自己是真实世界的个体，还是被泡在缸里插满管子的大脑？
        {
            role = 10036,
            say = "story_801610_030_A_005"
        },
        -- 是啊，我经常思考这个问题。真实和虚幻的界限到底是什么呢，人应不应该沉溺于幻想？
        {
            role = 10049,
            say = "story_801610_030_A_006"
        },
        -- 不过就在刚刚，我已经想通了~☆
        {
            role = 10049,
            say = "story_801610_030_A_007",
            roleVoice = "storyVoice_10049_17"
        },
        -- 想通什么？
        {
            menu = {
                {
                    jump = "Story_030_A_009",
                    text = "story_801610_030_A_008"
                },
            }
        },
    },
    Story_030_A_009 = {
        -- 只要能珍惜和队长在一起的每分每秒，让自己觉得幸福快乐，这个世界是真是假又有什么关系呢！~☆
        {
            role = 10049,
            say = "story_801610_030_A_009"
        },
        -- 绘芽子也是这么认为的哦！
        {
            role = 10036,
            say = "story_801610_030_A_010"
        },
        -- 不完美的代码也可以运行，反复修改反而可能出错，因为人生——
        {
            role = 10036,
            say = "story_801610_030_A_011"
        },
        -- 本就是幻梦一场嘛！
        {
            role = 10036,
            say = "story_801610_030_A_012"
        },
        {
            jump = "Story_end_9"
        }
    },
    Story_030_B = {
        -- 我知道你们并非真实。
        {
            role = 1,
            say = "story_801610_030_B_002"
        },
        {
            commends = {
                {
                    scene = "bg_amusement_part_night",
                    transition = "blur",
                    time = 1.0,
                    roleOut = true
                },
                {
                    delay = 1.5
                },
                {
                    uiDisplay =true
                },
                {
                    skipTo = ""
                }
            }
        },
        -- 等我真的返回现实以后，再一起去看游行和烟花吧。
        {
            role = 1,
            say = "story_801610_030_B_003"
        },
        -- 至于现在——
        {
            role = 1,
            say = "story_801610_030_B_004"
        },
        {
            jump = "Story_031"
        },
    },
    Story_031 = {
        -- 这就是蔚星上的娱乐设施啊，真是无聊无聊~
        {
            role = 50006,
            say = "story_801610_031",
            sayRoleName = "story_role_name_0",
            roleVoice = "storyVoice_10057_801610_1",
            state = "JINGYA"
        },
        -- 咦？
        {
            menu = {
                {
                    jump = "Story_033",
                    text = "story_801610_032"
                },
            }
        },
    },
    Story_033 = {
        {
            commends = {
                {
                    role = 50006,
                    fadeIn = 0.5,
                    fadePos = "center",
                    state = "WEIXIAO"
                },
                {
                    bgm = "bgm_neao",
                    time = 2
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 呜哇，刚才的尖叫声是认真的吗？从那个高度俯冲下来也会害怕？人类可还真是脆弱。
        {
            role = 50006,
            say = "story_801610_033",
            roleVoice = "storyVoice_10057_801610_2",
        },
        {
            commends = {
                {
                    role = 50006,
                    time = 0.3,
                    move = "left_1"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 哈哈哈！那个慢腾腾地转圈圈的东西是什么？旋转木马？一群人坐在上面感觉好傻啊！
        {
            role = 50006,
            say = "story_801610_034",
            state = "KAIXIN",
            roleVoice = "storyVoice_10057_801610_3",
        },
        {
            commends = {
                {
                    role = 50006,
                    time = 0.7,
                    move = "right_1"
                },
                {
                    delay = 1
                }
            }
        },
        -- 那个人在戴着面具吓唬其他人诶！暗域里可没法做到这种事啊，我也能去吓唬吓唬他吗？
        {
            role = 50006,
            say = "story_801610_035",
            roleVoice = "storyVoice_10057_801610_4",
        },
        -- 一名奇怪的少女在我面前走来走去，对着乐园里的各种游乐项目指指点点。
        {
            role = 0,
            say = "story_801610_036"
        },
        -- 不仅那身奇怪的衣着与周围格格不入，更令人在意的是，她有着一张与椿极其相似的脸。
        {
            role = 0,
            say = "story_801610_037"
        },
        -- 不——简直就是一模一样。
        {
            role = 0,
            say = "story_801610_038"
        },
        -- 椿……？
        -- 是你吗？
        {
            menu = {
                {
                    jump = "Story_040",
                    text = "story_801610_039_001"
                },
                {
                    jump = "Story_040",
                    text = "story_801610_039_002"
                },
            }
        },
    },
    Story_040 = {
        {
            commends = {
                {
                    role = 50006,
                    time = 0.5,
                    move = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- …………
        -- …………
        {
            role = 50006,
            say = "story_801610_040",
            state = "normal",
            roleVoice = "storyVoice_10057_801610_5",
        },
        -- 是的哟！我就是椿哟！
        {
            role = 50006,
            say = "story_801610_041",
            state = "KAIXIN",
            roleVoice = "storyVoice_10057_801610_6",
        },
        -- 好久不见啊博士！
        {
            role = 50006,
            say = "story_801610_042",
            roleVoice = "storyVoice_10057_801610_7",
        },
        -- ……
        -- 抱歉我认错了
        {
            menu = {
                {
                    jump = "Story_044",
                    text = "story_801610_043_001"
                },
                {
                    jump = "Story_044",
                    text = "story_801610_043_002"
                },
            }
        },
    },
    Story_044 = {
        -- 似乎又是某种未知的实体，还是谨慎远离比较好。
        {
            role = 0,
            say = "story_801610_044",
        },
        -- 你要是把我当作“实体”那种低级的东西，我会让你变得可爱可爱哦博士~
        {
            role = 50006,
            say = "story_801610_045",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10057_801610_8",
        },
        -- 我意识到自己没法轻易脱身了。
        {
            role = 0,
            say = "story_801610_046"
        },
        -- 你是谁？
        -- 刚才你提到了“暗域”？
        {
            menu = {
                {
                    jump = "Story_048",
                    text = "story_801610_047_001"
                },
                {
                    jump = "Story_048",
                    text = "story_801610_047_002"
                },
            }
        },
    },
    Story_048 = {
        -- 我没有名字，在暗域中不需要名字，因为个体即集合，集合即个体。
        {
            role = 50006,
            say = "story_801610_048",
            state = "KAIXIN",
            roleVoice = "storyVoice_10057_801610_9",
        },
        -- 但如果你跟那女孩一样一定要找个称呼来指代我的话——十三号。
        {
            role = 50006,
            say = "story_801610_049",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10057_801610_10",
        },
        -- 一起来这里的大家都是这么称呼我的
        {
            role = 50006,
            say = "story_801610_050",
            sayRoleName = "story_role_name_801612",
            roleVoice = "storyVoice_10057_801610_11",
        },
        -- 十三号，这个在假艾拉口中频繁出现过的名字，我一直以为是暗俑对椿的称呼。
        {
            role = 0,
            say = "story_801610_051"
        },
        -- 现在我才意识到自己的理解出现了偏差，我下意识地看向手心，发现信标变身器早已不见。
        {
            role = 0,
            say = "story_801610_052"
        },
        -- 你是第十三号信标？
        -- 那椿又是什么？
        {
            menu = {
                {
                    jump = "Story_054",
                    text = "story_801610_053_001"
                },
                {
                    jump = "Story_054",
                    text = "story_801610_053_002"
                },
            }
        },
    },
    Story_054 = {
        -- 我是我，那女孩是那女孩，我们只是搭档而已，你要是把我俩当作同一个体……
        {
            role = 50006,
            say = "story_801610_054",
            state = "BINGJIAO",
            roleVoice = "storyVoice_10057_801610_12",
        },
        -- 那女孩保准回家哭唧唧呢！
        {
            role = 50006,
            say = "story_801610_055",
            state = "KAIXIN",
            roleVoice = "storyVoice_10057_801610_13",
        },
        -- ……？
        {
            menu = {
                {
                    jump = "Story_057",
                    text = "story_801610_056"
                },
            }
        },
    },
    Story_057 = {
        -- 你还真是笨诶，那女孩不都说了，依靠信标——也就是我借给她的力量——变身。
        {
            role = 50006,
            say = "story_801610_057",
            state = "WUNAI",
            roleVoice = "storyVoice_10057_801610_14",
        },
        -- 至于我自己，和其他信标一样，没法单独行动，就是这么一回事咯。
        {
            role = 50006,
            say = "story_801610_058",
            roleVoice = "storyVoice_10057_801610_15",
        },
        -- 可你现在不就单独行动？
        -- 而且长得和椿一模一样？
        {
            menu = {
                {
                    jump = "Story_060",
                    text = "story_801610_059_001"
                },
                {
                    jump = "Story_060",
                    text = "story_801610_059_002"
                },
            }
        },
    },
    Story_060 = {
        -- 这里可是Lv美梦啊，就许你做做梦，不许我做了？真是小气小气呢博士！
        {
            role = 50006,
            say = "story_801610_060",
            state = "BEISHANG",
            roleVoice = "storyVoice_10057_801610_16",
        },
        -- 说到底，我现在的模样就是那女孩原本应该变成的暗俑形态，当然会长得一样啦！
        {
            role = 50006,
            say = "story_801610_061",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10057_801610_17",
        },
        -- 从刚才起
        -- 你就一直叫我“博士”？
        {
            menu = {
                {
                    jump = "Story_063",
                    text = "story_801610_062_001"
                },
                {
                    jump = "Story_063",
                    text = "story_801610_062_002"
                },
            }
        },
    },
    Story_063 = {
        -- 咦？……哎呀！仔细一看原来不是博士呢！
        {
            role = 50006,
            say = "story_801610_063",
            state = "JINGYA",
            roleVoice = "storyVoice_10057_801610_18",
        },
        -- 头顶没有柔软的触角，身体也不是透明的黏黏的胶质，并不具备雌雄同体以及非碳基生物的特征……
        {
            role = 50006,
            say = "story_801610_064",
            state = "normal",
            roleVoice = "storyVoice_10057_801610_19",
        },
        -- 虽然一直觉得你俩的行为和说话方式很像，但原来是另一个独立个体吗？
        {
            role = 50006,
            say = "story_801610_065",
            roleVoice = "storyVoice_10057_801610_20",
        },
        -- 这种好比鸡蛋与石头的差别
        -- 你是怎么能认错的？
        {
            menu = {
                {
                    jump = "Story_067",
                    text = "story_801610_066_001"
                },
                {
                    jump = "Story_067",
                    text = "story_801610_066_002"
                },
            }
        },
    },
    Story_067 = {
        -- 哎呀哎呀~人家脸盲嘛！
        {
            role = 50006,
            say = "story_801610_067",
            state = "KAIXIN",
            roleVoice = "storyVoice_10057_801610_21",
        },
        -- 虽然已经过了千万年，那个生物早已湮灭在了宇宙热寂的进程中……
        {
            role = 50006,
            say = "story_801610_068",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10057_801610_22",
        },
        -- 但果然还是有些怀念呢，以后就继续用“博士”来称呼你吧，不、许、反、对！
        {
            role = 50006,
            say = "story_801610_069",
            roleVoice = "storyVoice_10057_801610_23",
        },
        -- 从十三号不经意吐露的言语中，似乎已然能够瞥见暗域和宇宙这两个庞大概念的冰山一角。
        {
            role = 0,
            say = "story_801610_070"
        },
        -- 但相比起那些遥不可及的事物，更令我在意的是——
        {
            role = 0,
            say = "story_801610_071"
        },
        -- 你刚刚说自己是椿
        -- 可暗俑不会说谎才对
        {
            menu = {
                {
                    jump = "Story_072",
                    text = "story_801610_072_001"
                },
                {
                    jump = "Story_072",
                    text = "story_801610_072_002"
                },
            }
        },
    },
    Story_072 = {
        -- 难道人类就是一成不变的吗？
        {
            role = 50006,
            say = "story_801610_073",
            state = "normal",
            roleVoice = "storyVoice_10057_801610_24",
        },
        -- 从诚实的孩子变成说谎的孩子，从守规矩的学生变成不道德的学生，从纯洁的少女变成污秽的少女……
        {
            role = 50006,
            say = "story_801610_074",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10057_801610_25",
        },
        -- 我也不过是在向你们学习而已，我可是个优秀优秀的好学生！
        {
            role = 50006,
            say = "story_801610_075",
            state = "KAIXIN",
            roleVoice = "storyVoice_10057_801610_26",
        },
        -- 这么说，假艾拉的言语其实不见得可信，或许她也已经发生了改变。
        {
            role = 0,
            say = "story_801610_076"
        },
        {
            commends = {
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
        -- 哎呀，因为博士你的无情拒绝，这个层级所制造的梦境就快崩塌了呢！
        {
            role = 50006,
            say = "story_801610_077",
            state = "JINGYA",
            roleVoice = "storyVoice_10057_801610_27",
        },
        -- 难得有机会独立活动，唔……
        {
            role = 50006,
            say = "story_801610_078",
            state = "WUNAI",
            roleVoice = "storyVoice_10057_801610_28",
        },
        -- 博士，快带我去玩！
        {
            role = 50006,
            say = "story_801610_079",
            state = "KAIXIN",
            roleVoice = "storyVoice_10057_801610_29",
        },
        -- 诶？
        {
            menu = {
                {
                    jump = "Story_081",
                    text = "story_801610_080"
                },
            }
        },
    },
    Story_081 = {
        -- 趁现在呀趁现在！我也想试试那女孩心心念念的乐园约会是什么感觉嘛！
        {
            role = 50006,
            say = "story_801610_081",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10057_801610_30",
        },
        -- 就从那个会俯冲转圈的小车车开始好了！
        {
            role = 50006,
            say = "story_801610_082",
            roleVoice = "storyVoice_10057_801610_31",
        },
        -- 十三号伸手指向了这个乐园中最负盛名的惊险项目——云巅飞龙过山车。
        {
            role = 0,
            say = "story_801610_083"
        },
        -- 等等——
        {
            menu = {
                {
                    jump = "Story_085",
                    text = "story_801610_084"
                },
            }
        },
    },
    Story_085 = {
        -- 走咯！
        {
            role = 50006,
            say = "story_801610_085",
            state = "KAIXIN",
            roleVoice = "storyVoice_10057_801610_32",
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    filter = "white",
                    layer = "forward",
                    time = 1.5,
                },
                {
                    delay = 4
                },
                {
                    filter = "",
                    time = 1.0
                },
                {
                    delay = 1.5
                }
            }
        },
        -- 十三号拉着我，简单粗暴地把所有排队的人挤开，一刻不停地将乐园里全部惊险刺激项目玩了个遍。
        {
            role = 0,
            say = "story_801610_086"
        },
        -- 此刻，我的胃里仍在翻江倒海，脚步虚浮，也许我在不经意间经历了自进入地下室后的最大危机。
        {
            role = 0,
            say = "story_801610_087"
        },
        -- 无聊无聊。
        {
            role = 50006,
            say = "story_801610_088",
            state = "WUNAI",
            roleVoice = "storyVoice_10057_801610_33",
        },
        -- 一点都不好玩嘛，搞不懂他们为什么要兴奋得大吼大叫，这样的下坠速度还没我一个转弯快。
        {
            role = 50006,
            say = "story_801610_089",
            roleVoice = "storyVoice_10057_801610_34",
        },
        -- 嘛，就这样吧，想玩的已经玩过了，那么……博士！
        {
            role = 50006,
            say = "story_801610_090",
            state = "normal",
            roleVoice = "storyVoice_10057_801610_35",
        },
        -- 嗯？
        {
            menu = {
                {
                    jump = "Story_091",
                    text = "story_801610_091"
                },
            }
        },
    },
    Story_091 = {
        -- 我和那女孩还有约定，所以你得把她带回去。
        {
            role = 50006,
            say = "story_801610_092",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10057_801610_36",
        },
        -- 而且，她很喜欢你不是吗？
        {
            role = 50006,
            say = "story_801610_093",
            roleVoice = "storyVoice_10057_801610_37",
        },
        -- 下次再一起玩啦！
        {
            role = 50006,
            say = "story_801610_094",
            state = "KAIXIN",
            roleVoice = "storyVoice_10057_801610_38",
        },
        {
            commends = {
                {
                    role = 50006,
                    action = "shake",
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.3
                },
                {
                    role = 50006,
                    fadeOut = 0.5
                },
                {
                    delay = 0.5
                },
                {
                    scene = "bg_japanese_room",
                    transition = "blur",
                    time = 1.0,
                    roleOut = true
                },
                {
                    delay = 1.5
                }
            }
        },
        -- 自说自话地出现，自说自话地拉着我体验了一遍地狱之旅，又自说自话地突然消失。
        {
            role = 0,
            say = "story_801610_095"
        },
        -- 手心里传来一股温暖的感觉，低头看去，那枚信标变身器似乎从来没有离开过。
        {
            role = 0,
            say = "story_801610_096"
        },
        {
            commends = {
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
        -- 队长，你来了。
        {
            role = 60004,
            say = "story_801610_097",
            commends = {
                {
                    roleVoice = "6009",
                    role = 10022
                }
            }
        },
        -- 真昼？
        -- 不对……实体？
        {
            menu = {
                {
                    jump = "Story_099",
                    text = "story_801610_098_001"
                },
                {
                    jump = "Story_099",
                    text = "story_801610_098_002"
                },
            }
        },
    },
    Story_099 = {
        -- 妹妹大人正在等你，请随我来。
        {
            role = 60004,
            say = "story_801610_099"
        },
        -- 妹妹……大人？
        {
            role = 0,
            say = "story_801610_100"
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
                    scene = "cg_801610_1",
                    transition = "blur",
                    time = 0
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
            jump = "Story_029"
        }
    },
    Story_end_9 = {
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
                    delay = 2
                },
                {
                    filter = "",
                    time = 0
                },
                {
                    scene = "cg_4th_end_9_jp",
                    transition = "blur",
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
                    scene = "cg_4th_end_9_change_jp",
                    transition = "blur",
                    time = 0.1
                },
                {
                    delay = 0.1
                },
                {
                    scene = "cg_4th_end_9_jp",
                    transition = "blur",
                    time = 0.1
                },
                {
                    delay = 0.1
                },
                {
                    scene = "cg_4th_end_9_change_jp",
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
}
