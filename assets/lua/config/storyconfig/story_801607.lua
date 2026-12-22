return {
    title = "story_801607_title",
    desc = "story_801607_desc",
    chapter_id = "801607",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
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
    -- 总延时: 3.8秒
    -- 场景资源
    -- 场景切换资源:
    --   - bg_black
    --   - bg_game
    --   - bg_reverse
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
        -- 小黄鸭
        [49999] = {
            role_id = 49999,
            name = "story_role_name_50010",
            custom = "4th_item",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -0, y = -0 }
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
                {
                    role = 50004,
                    fadeIn = 0.7,
                    fadePos = "center"
                },
                {
                    delay = 1
                }
            }
        },
        -- 竟然选择了逃跑……难以置信。
        {
            role = 50004,
            say = "story_801607_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
                {
                    role = 10057,
                    roleVoice = "event-23"
                }
            }
        },
        -- 这种时候难道不该说着嘲讽的台词，狂妄自大地冲上来，与正义的骑士展开一场激烈战斗……
        {
            role = 50004,
            say = "story_801607_002"
        },
        -- 接着被打得狼狈不堪，留下一句“你一定会失败的”之后，再开启一道神秘传送门逃跑吗？
        {
            role = 50004,
            say = "story_801607_003"
        },
        -- 她甚至是用双腿跑着逃走的！
        {
            role = 50004,
            say = "story_801607_004"
        },
        -- 你大概是电视看多了
        -- 也许她提前预料到了结果
        {
            menu = {
                {
                    jump = "Story_006",
                    text = "story_801607_005_001"
                },
                {
                    jump = "Story_006",
                    text = "story_801607_005_002"
                },
            }
        },
    },
    Story_006 = {
        -- 啧……这次没能消灭她，以后不知道还会策划些什么阴谋诡计。
        {
            role = 50004,
            say = "story_801607_006",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-9"
                }
            }
        },
        -- 而且说不定她掌握着离开地下室的方法，我都错过了些什么……
        {
            role = 50004,
            say = "story_801607_007"
        },
        -- 我可以问一些问题吗
        -- 椿
        {
            menu = {
                {
                    jump = "Story_009",
                    text = "story_801607_008_001"
                },
                {
                    jump = "Story_009",
                    text = "story_801607_008_002"
                },
            }
        },
    },
    Story_009 = {
        -- 嗯，你想知道些什——
        {
            role = 50004,
            say = "story_801607_009",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-16"
                }
            }
        },
        {
            commends = {
                {
                    role = 50004,
                    action = "shake",
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 我不是椿！
        {
            role = 50004,
            say = "story_801607_010"
        },
        {
            commends = {
                {
                    role = 50004,
                    action = "jump",
                    time = 0.2,
                    count = 1
                },
                {
                    delay = 0.2
                },
                {
                    role = 50004,
                    action = "jump",
                    time = 0.2,
                    count = 1
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 我是驰骋于天和市的银色闪光，神秘的正义英雄，信标骑士刃椿！
        {
            role = 50004,
            say = "story_801607_011"
        },
        -- ……
        -- …………
        {
            menu = {
                {
                    jump = "Story_013",
                    text = "story_801607_012_001"
                },
                {
                    jump = "Story_013",
                    text = "story_801607_012_002"
                },
            }
        },
    },
    Story_013 = {
        -- …………
        -- …………
        {
            role = 50004,
            say = "story_801607_013",
            commends = {
                {
                    role = 10057,
                    roleVoice = "7007"
                }
            }
        },
        {
            commends = {
                {
                    filter = "white",
                    layer = "forward",
                    time = 1,
                    -- color = { 255, 255, 255, 1 },
                },
                {
                    delay = 1.5
                },
                {
                    role = 50004,
                    fadeOut = 0
                },
                {
                    role = 50002,
                    fadeIn = 0,
                    fadePos = "center",
                    state = "WUNAI"
                },
                {
                    delay = 0.1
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
        -- 没想到我的演技竟然这么差。
        {
            role = 50002,
            say = "story_801607_014",
            roleVoice = "event-5"
        },
        -- 倒不是演技问题
        -- 这种情况下猜不出来更难吧
        {
            menu = {
                {
                    jump = "Story_015",
                    text = "story_801607_015_001"
                },
                {
                    jump = "Story_015",
                    text = "story_801607_015_002"
                },
            }
        },
    },
    Story_015 = {
        -- 怎样都好，信标骑士是我这件事，请你不要告诉任何人。
        {
            role = 50002,
            say = "story_801607_015",
        },
        -- 界限被打破，会让我很困扰。
        {
            role = 50002,
            say = "story_801607_016",
            roleVoice = "event-6"
        },
        -- 我甚至都不知道你真名是什么
        -- “椿”也是假名吧？
        {
            menu = {
                {
                    jump = "Story_017",
                    text = "story_801607_017_001"
                },
                {
                    jump = "Story_017",
                    text = "story_801607_017_002"
                },
            }
        }
    },
    Story_017 = {
        -- ……不愧是姐姐口中的传奇雀士，洞察力这么敏锐，什么都被你看穿了。
        {
            role = 50002,
            say = "story_801607_018",
            state = "NANGUO"
        },
        -- 但我是谁对你不重要，你知道了也没有好处，隐藏这个秘密也不止与我利益相关。
        {
            role = 50002,
            say = "story_801607_019",
            state = "normal",
            roleVoice = "storyVoice_10057_12"
        },
        -- 信标骑士在黑暗里树敌众多，让那些穷凶极恶的犯罪分子知道你和我有关，会给你带来危险。
        {
            role = 50002,
            say = "story_801607_020"
        },
        -- 就让我们维持先前的默契吧，搭档。你刚才说想问什么？
        {
            role = 50002,
            say = "story_801607_021"
        },
        {
            jump = "Story_022"
        },
    },
    Story_022 = {
        -- （关于信标骑士）
        -- （关于假艾拉）
        -- （关于暗域）
        {
            menu = {
                {
                    jump = "Story_022_A",
                    text = "story_801607_022_A_001",
                    count = 1
                },
                {
                    jump = "Story_022_B",
                    text = "story_801607_022_B_001",
                    count = 1
                },
                {
                    jump = "Story_022_C",
                    text = "story_801607_022_C_001",
                    count = 1
                },
                {
                    text = "story_800802_090",
                    jump = "Story_023",
                    lock = 2
                }
            }
        },
    },
    Story_022_A = {
        -- 抛开身份问题，刚才那身铠甲究竟是什么原理？你穿着这身铁疙瘩还能高速移动过来把假艾拉一拳打飞？
        {
            role = 1,
            say = "story_801607_022_A_002"
        },
        -- 那是变身。并不仅仅是穿了一套防护装备那么简单，而是整个身体的生理特性都被重构改变了。
        {
            role = 50002,
            say = "story_801607_022_A_003",
            state = "YANSU",
            roleVoice = "event-2"
        },
        -- 疾风般的移动速度、炮弹般的出拳力量、坦克般的防护强度……这一切都是以人类之躯无法企及的超能力。
        {
            role = 50002,
            say = "story_801607_022_A_004"
        },
        -- 换句话说，没有变身的、此刻的我，也不过是个能被像你这样的成年人轻松制服的女高中生罢了。
        {
            role = 50002,
            say = "story_801607_022_A_005",
            state = "normal"
        },
        -- 最后这句话就没必要了……把这些说给我听没关系吗？
        {
            role = 1,
            say = "story_801607_022_A_006"
        },
        -- 我只能侥幸地希望你能为我保守这个秘密了，一旦被心怀不轨的人知晓，恐怕我会面临极为悲惨的结局吧。
        {
            role = 50002,
            say = "story_801607_022_A_007",
            state = "YANSU"
        },
        -- 少女矛盾的言行令我一时不禁怀疑她说的究竟是真话还是假话。
        {
            role = 0,
            say = "story_801607_022_A_008"
        },
        -- 你是怎么变身的？
        {
            role = 1,
            say = "story_801607_022_A_009"
        },
        -- …………
        {
            role = 50002,
            say = "story_801607_022_A_010",
            state = "HAIXIU"
        },
        -- 怎么了？
        {
            role = 1,
            say = "story_801607_022_A_011"
        },
        {
            commends = {
                {
                    role = 50002,
                    time = 0.5,
                    move = "left_1"

                },
                {
                    role = 49999,
                    state = "henshin",
                    fadeIn = 0.5,
                    fadePos = "right_1"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 这个东西，叫作信标变身器。
        {
            role = 50002,
            say = "story_801607_022_A_012"
        },
        -- 对应的，我身上有一道叫作CODE的标记。用它在标记上划过……就能完成变身。
        {
            role = 50002,
            say = "story_801607_022_A_013"
        },
        -- CODE在哪
        -- 我能看看吗？
        {
            menu = {
                {
                    jump = "Story_022_A_015",
                    text = "story_801607_022_A_014_001"
                },
                {
                    jump = "Story_022_A_015",
                    text = "story_801607_022_A_014_002"
                },
            }
        },
    },
    Story_022_A_015 = {
        {
            commends = {
                {
                    role = 49999,
                    fadeOut = 0.3
                },
                {
                    role = 50002,
                    time = 0.3,
                    move = "center"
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
        -- 不能！下一个问题！
        {
            role = 50002,
            say = "story_801607_022_A_015"
        },
        -- 椿不知为何涨红了脸庞，似乎触及到了什么羞耻的秘密，于是我也不便再继续追问，只好换了话题。
        {
            role = 0,
            say = "story_801607_022_A_016"
        },
        -- 你已经用信标骑士的身份活动很久了？
        {
            role = 1,
            say = "story_801607_022_A_017"
        },
        -- 我还以为自己很出名……明明偶尔也会在社交媒体上个热搜的。
        {
            role = 50002,
            say = "story_801607_022_A_018",
            state = "JINGYA"
        },
        -- 从罪犯手中拯救了一名少女、在火灾现场帮助救援、把小猫从房顶上抱下来……
        {
            role = 50002,
            say = "story_801607_022_A_019"
        },
        -- 披坚执锐的神秘骑士、撕裂夜幕的高能闪光之类的……这些你都没听过？
        {
            role = 50002,
            say = "story_801607_022_A_020",
            state = "YANSU"
        },
        -- （摇摇头）
        -- 好像有点印象
        {
            menu = {
                {
                    jump = "Story_022_A_21_A",
                    text = "story_801607_022_A_021_A_001"
                },
                {
                    jump = "Story_022_A_21_B",
                    text = "story_801607_022_A_021_B_001"
                },
            }
        },
    },
    Story_022_A_21_A = {
        -- 怎么会……
        {
            role = 50002,
            say = "story_801607_022_A_021_A_002",
            state = "NANGUO",
            roleVoice = "7007"
        },
        {
            jump = "Story_022_A_22"
        },
    },
    Story_022_A_21_B = {
        -- 只是“有点印象”吗……
        {
            role = 50002,
            say = "story_801607_022_A_021_B_002",
            state = "NANGUO",
            roleVoice = "7007"
        },
        {
            jump = "Story_022_A_22"
        },
    },
    Story_022_A_22 = {
        -- 信标骑士刃椿，回去后关注这个账号。记得要确认是不是官方认证，别傻乎乎地关注到假货了。
        {
            role = 50002,
            say = "story_801607_022_A_022",
            state = "YANSU"
        },
        -- 好、好的……
        {
            role = 1,
            say = "story_801607_022_A_023"
        },
        -- 还有其他问题吗？
        {
            role = 50002,
            say = "story_801607_022_A_024",
            state = "normal",
            roleVoice = "event-2"
        },
        {
            jump = "Story_022"
        },
    },
    Story_022_B = {
        -- 假艾拉……就是刚刚那个女孩，她到底是什么，和我们被困在这里有什么关系？
        {
            role = 1,
            say = "story_801607_022_B_002"
        },
        -- 她是一个暗俑，是被外太空邪恶物质所异化的人类。
        {
            role = 50002,
            say = "story_801607_022_B_003",
            state = "YANSU"
        },
        -- 虽然外表看起来还是和从前没什么两样，但其实已成为“暗域”的信徒。
        {
            role = 50002,
            say = "story_801607_022_B_004"
        },
        -- 不仅思想完全被改造，言行被支配，还获得了强大的超能力。
        {
            role = 50002,
            say = "story_801607_022_B_005"
        },
        -- 虽然不知道她的超能力具体是什么，但想必与空间有关，才能如此轻易地将我们诱入地下室中。
        {
            role = 50002,
            say = "story_801607_022_B_006"
        },
        -- 可我在乐园中还见过另一个正常的艾拉，两个人同时出现过。
        {
            role = 1,
            say = "story_801607_022_B_007"
        },
        -- ……什么？
        {
            role = 50002,
            say = "story_801607_022_B_008",
            state = "YANSU",
            roleVoice = "event-11"
        },
        -- 你确定看到的不是幻象？
        {
            role = 50002,
            say = "story_801607_022_B_009"
        },
        -- 应该不是，当时我在摩天轮上与暗俑在一起，真的艾拉在地面和我打电话，我看见她了。
        {
            role = 1,
            say = "story_801607_022_B_010"
        },
        -- 也就是说，在天和市内竟然存在着一个能独立于宿主活动的特殊暗俑？不过……
        {
            role = 50002,
            say = "story_801607_022_B_011",
            state = "YANSU",
            roleVoice = "event-2"
        },
        -- 这也许是个好消息，至少表明你的那个大明星朋友此刻平安无事。
        {
            role = 50002,
            say = "story_801607_022_B_012",
            state = "WEIXIAO",
            roleVoice = "storyVoice_10057_24"
        },
        -- 其他变成暗俑的人会怎样？
        {
            role = 1,
            say = "story_801607_022_B_013"
        },
        -- 破坏他们的暗域信标后，能够让他们恢复为普通人类，但在此期间受到的伤害会转嫁于他们自身。
        {
            role = 50002,
            say = "story_801607_022_B_014",
            state = "YANSU"
        },
        -- 如果被异化太久，思维也说不定会受到不可逆的损伤，最后会变成什么样，无法保证。
        {
            role = 50002,
            say = "story_801607_022_B_015",
            state = "WUNAI"
        },
        {
            jump = "Story_022"
        },
    },
    Story_022_C = {
        -- 你们提到的“暗域”究竟是什么？
        {
            role = 1,
            say = "story_801607_022_C_002"
        },
        -- 虽然名字听起来像是某个空间概念，但实际上，那种东西更贴近“神明”和“服务器”。
        {
            role = 50002,
            say = "story_801607_022_C_003",
            state = "YANSU"
        },
        -- 它存在于更高的维度上，所以很难解释它的外形、大小以及同我们之间的距离。
        {
            role = 50002,
            say = "story_801607_022_C_004"
        },
        -- 我通常会把它理解为一块橡皮泥，这块橡皮泥中的每一个部分都与整体相同，代表整体的意志和决策。
        {
            role = 50002,
            say = "story_801607_022_C_005"
        },
        -- 而这块橡皮泥的本能是吞噬和同化自己发现的一切文明，将其化作橡皮泥的一部分。
        {
            role = 50002,
            say = "story_801607_022_C_006"
        },
        -- 很不幸，蔚星……准确地说，天和市，在一年前的某个时刻被它发现了。
        {
            role = 50002,
            say = "story_801607_022_C_007",
            state = "WUNAI"
        },
        -- 据说是捕捉到了从岭上区产生的异常波动，但我并没有调查到真相，具体情况无从得知。
        {
            role = 50002,
            say = "story_801607_022_C_008",
            roleVoice = "event-2"
        },
        -- 去年的这个时候我恰巧在岭上区，当时确实发生了一系列的奇异事件……
        {
            role = 0,
            say = "story_801607_022_C_009"
        },
        -- 然后，暗域为了持续地追踪天和市的位置，发射了名为“暗域信标”的东西。
        {
            role = 50002,
            say = "story_801607_022_C_010",
            state = "YANSU"
        },
        -- 这种东西会寻找并附身在降落地点附近的生物上，将其转化为暗俑。
        {
            role = 50002,
            say = "story_801607_022_C_011"
        },
        -- 暗俑就像工蚁，用信息素为整个蚁穴留下路径标记，以此引导暗域完成最终的吞噬。
        {
            role = 50002,
            say = "story_801607_022_C_012"
        },
        -- 暗域信标和信标骑士有关吗？
        {
            role = 1,
            say = "story_801607_022_C_013"
        },
        -- ……我还没想好这部分该怎么回答。事先声明，我没有受到暗域的控制，也并不希望成为暗域的一部分。
        {
            role = 50002,
            say = "story_801607_022_C_014",
            state = "WUNAI",
            roleVoice = "event-5"
        },
        -- 我能够变身成信标骑士，正是因为我拥有其中一道暗域信标。
        {
            role = 50002,
            say = "story_801607_022_C_015",
            state = "YANSU"
        },
        -- 暗域一共向天和市发送了十二道信标，而我手中的，却是第十三号。
        {
            role = 50002,
            say = "story_801607_022_C_016"
        },
        {
            jump = "Story_022"
        },
    },
    Story_023 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 50002
                },
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 1.0,
                    roleOut = true
                },
                {
                    delay = 1.5
                },
                {
                    scene = "bg_game",
                    transition = "blur",
                    time = 1.0,
                    roleOut = true
                },
                {
                    role = 10049,
                    fadeIn = 1,
                    fadePos = "center",
                    state = "JINGYA",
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
        -- 难怪假艾拉会称椿为十三号，也许在她眼中，椿并不是椿，而是一个叛变的暗俑。
        {
            role = 0,
            say = "story_801607_025"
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
                    time = 0.5
                },
                {
                    delay = 1.3
                },
                {
                    scene = "bg_game",
                    transition = "blur",
                    time = 1.0,
                    roleOut = true
                },
                {
                    delay = 1.3
                },
                {
                    role = 50002,
                    fadeIn = 0.3,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 然而整个事件中还有一个最关键的问题未被解答——
        {
            role = 0,
            say = "story_801607_026"
        },
        -- 这与我有什么关系
        -- 为什么我会被卷进来？
        {
            menu = {
                {
                    jump = "Story_028",
                    text = "story_801607_027_001"
                },
                {
                    jump = "Story_028",
                    text = "story_801607_027_002"
                },
            }
        },
    },
    Story_028 = {
        -- 这个……我也不太清楚。可能是意外吧。
        {
            role = 50002,
            say = "story_801607_028",
            state = "NANGUO",
            roleVoice = "event-8"
        },
        -- %s，我们在这耽误的时间已经太多，下一个层级就是Lv存在，离出口很近了，我们尽快切出吧。
        {
            role = 50002,
            say = "story_801607_029",
            nameInject = true,
            state = "YANSU"
        },
        -- 听起来像是在转移话题，然而她不想回答的话，我继续追问也毫无意义。
        {
            role = 0,
            say = "story_801607_030"
        },
        -- （点头）
        -- 明白了
        {
            menu = {
                {
                    jump = "Story_032",
                    text = "story_801607_031_001"
                },
                {
                    jump = "Story_032",
                    text = "story_801607_031_002"
                },
            }
        },
    },
    Story_032 = {
        -- 这次的规则很明确，通关一款名为《地下室的Doradora》的街机游戏即可切出到Lv存在，那个街机……
        {
            role = 50002,
            say = "story_801607_032",
            roleVoice = "event-2"
        },
        -- 咦？这台难道就是？没想到会这么巧。
        {
            role = 50002,
            say = "story_801607_033",
            state = "JINGYA",
            roleVoice = "storyVoice_10057_3"
        },
        -- 显示着“地下室的Doradora”像素标志的街机恰巧就在我们身旁，上面还放着两枚游戏币。
        {
            role = 0,
            say = "story_801607_034"
        },
        -- 不知为何，看着它，我总觉得自己似乎忘记了什么事情。
        {
            role = 0,
            say = "story_801607_035"
        },
        -- 我没有玩过街机，这个东西……具体要怎么操作呢？%s，你知不知道？
        {
            role = 50002,
            say = "story_801607_036",
            nameInject = true,
            state = "WUNAI",
            roleVoice = "event-2"
        },
        -- 当然
        -- 我可是游戏高手
        {
            menu = {
                {
                    jump = "Story_037",
                    text = "story_801607_037_001"
                },
                {
                    jump = "Story_037",
                    text = "story_801607_037_002"
                },
            }
        },
    },
    Story_037 = {
        -- 我将一枚游戏币投入街机，这是一款仅有单人模式的游戏，需要操纵Doradora躲避怪物的追击，抵达终点。
        {
            role = 0,
            say = "story_801607_038"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 50002,
                },
                {
                    delay = 0.3,
                },
                {
                    fadeIn = 0.3,
                    role = 5000299,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 原来如此，我大概看懂操作方式了。
        {
            role = 5000299,
            say = "story_801607_039",
            roleVoice = "event-2",
            state = "normal"
        },
        -- 诶！它是不是发现你了……它好像过来了！
        {
            role = 5000299,
            say = "story_801607_040",
            state = "YANSU",
            roleVoice = "event-11"
        },
        -- 要被碰到了……%s快跑呀！
        {
            role = 5000299,
            say = "story_801607_041",
            nameInject = true
        },
        -- 什么？好厉害，这样也能躲过去！
        {
            role = 5000299,
            say = "story_801607_042",
            state = "JINGYA",
            roleVoice = "storyVoice_10057_3"
        },
        -- 这里又该怎么办呢？看起来好可怕……
        {
            role = 5000299,
            say = "story_801607_043",
            state = "YANSU",
            roleVoice = "event-3"
        },
        -- 哎？竟然还能这样做吗？好聪明。
        {
            role = 5000299,
            say = "story_801607_044",
            state = "JINGYA"
        },
        -- %s很擅长玩这种游戏呢。
        {
            role = 5000299,
            say = "story_801607_045",
            nameInject = true,
            state = "KAIXIN",
            roleVoice = "7004"
        },
        -- 前面就是终点了？是不是已经通关——
        {
            role = 5000299,
            say = "story_801607_046",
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
                    pauseBgm = true,
                    time = 0.3
                },
                {
                    scene = "bg_reverse",
                    transition = "blur",
                    time = 0.3,
                    roleOut = true
                },
                {
                    delay = 0.5
                }
            }
        },
        -- ……？
        -- 椿？
        {
            menu = {
                {
                    jump = "Story_048",
                    text = "story_801607_047_001",
                    
                },
                {
                    jump = "Story_048",
                    text = "story_801607_047_002",
                    
                },
            }
        },
    },
    Story_048 = {
        -- 无人应答。
        {
            role = 0,
            say = "story_801607_048"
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
}
