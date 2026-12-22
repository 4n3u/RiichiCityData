return {
    title = "story_801802_title",
    desc = "story_801802_desc",
    chapter_id = "801802",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 场景资源
    -- 场景切换资源:
    --   - 游轮包厢
    Actors = {
        -- '执事DORA'
        [0] = {
            role_id = 0,
            sex = 2
        },
        [1] = {
            role_id = 0,
            sex = 2,
            name = "player_name",
        },
        -- '远藤（无立绘）'
        [30001] = {
            role_id = 0,
            name = "story_role_name_801802",
            sex = 1,
        },
        -- 20014
        [20014] = {
            role_id = 20014,
            name = "role_name_20014",
            sex = 1,
            scale = { x = 0.95, y = 0.95 },
            offset = { x = -180, y = 0 }
        },
        -- '黑衣人DOAR'
        [30002] = {
            role_id = 30002,
            name = "story_role_name_801803",
            custom = "kj_npc_dora_1",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = 0, y = -100 }
        },
        [30003] = {
            role_id = 30002,
            name = "story_role_name_801804",
            custom = "kj_npc_dora_2",
            sex = 1,
            scale = { x = 0.8, y = 0.8 },
            offset = { x = 0, y = -100 }
        },
    },
    StoryStart = {
        {
            commends = {
                -- 场景-黑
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
                    scene = "",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        -- 一阵刺耳的电流杂音过后，巨大的机械广播声轰然炸响。
        {
            role = 0,
            say = "story_801802_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        -- “欢迎来到炼狱逃杀！”回声在密闭空间里反复冲撞。
        {
            role = 0,
            say = "story_801802_002"
        },
        {
            commends = {
                -- 场景-邮轮包厢
                {
                    scene = "bg_8018_2",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    bgm = "bgm_think",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    role = 20014,
                    fadeIn = 0.5,
                    fadePos = "center"

                },
                {
                    role = 20014,
                    state = "HAIXIU"
                },
                {
                    delay =  0.7
                }
            }
        },
        -- ……什么情况？我现在在哪里？
        {
            role = 20014,
            say = "story_801802_003",
        },
        -- 映入眼帘的是一间宽敞得过分的房间。床铺柔软得不像话，连空气里都浮着淡香。和那间破出租屋相比，这里简直是另一个世界。
        {
            role = 0,
            say = "story_801802_004"
        },
        -- 好疼……
        {
            role = 20014,
            say = "story_801802_005",
            commends = {
                {
                    role = 20014,
                    state = "KUQI"
                },
            }
        },
        -- 后脑还在隐隐作痛。他下意识摸向胸口，指节触到一只硬质信封。有人在他昏迷时，把这东西塞进了衣服里。
        {
            role = 0,
            say = "story_801802_006"
        },
        -- 开司君，上次承蒙关照。也不知道你后来到底拿到了多少，不过那些都不重要了。这次我带来了一笔更丰厚的买卖——不在帝爱的地盘上，凭你的本事，想必一定能大放异彩。机会难得，祝你大放异彩。远藤。
        {
            role = 30001,
            say = "story_801802_007_A"
        },
        {
            role = 30001,
            say = "story_801802_007_B"
        },
        -- 大放异彩……？
        {
            role = 20014,
            say = "story_801802_008",
            commends = {
                {
                    role = 20014,
                    state = "WEIXIAO"
                },
            }
        },
        -- 远藤的字迹工整规矩，每一句都透着生意人的圆滑。
        {
            role = 0,
            say = "story_801802_009"
        },
        -- 卖了我还要特意写信通知吗？
        {
            role = 20014,
            say = "story_801802_010",
            commends = {
                {
                    role = 20014,
                    state = "Normal"
                },
            }
        },
        -- 他盯着信纸，嘴角动了动，那弧度压不住地扬了起来。
        {
            role = 0,
            say = "story_801802_011",
            commends = {
                {
                    role = 20014,
                    state = "KAIXIN"
                },
            }
        },
        -- 开司的思绪被开门声截断。他抬起头，视线撞上那张脸，身体先于意识绷紧了一瞬。随即他又强迫自己松下来，甚至扯了扯嘴角。
        {
            role = 0,
            say = "story_801802_012",
            commends = {
                -- 角色表情
                {
                    role = 20014,
                    state = "WEIXIAO"
                },
            }
        },
        {
            commends = {
                {
                    role = 30003,
                    fadeIn = 0,
                    fadePos = "right_4"

                },
                {
                    role = 30003,
                    time = 1,
                    move = "right_1"
                },
                {
                    role = 20014,
                    time = 1,
                    move = "left_1"

                },
                {
                    delay = 1.5
                },
            }
        },
        -- 开司先生，欢迎来到“炼狱逃杀”。
        {
            role = 30003,
            say = "story_801802_013",
        },
        -- 你们和远藤怎么谈的？
        {
            role = 20014,
            say = "story_801802_014",
            commends = {
                {
                    role = 20014,
                    state = "Normal"
                },
            }
        },
        -- 呵呵，这个等回去以后您可以问问他，但可以告诉您，要价很高，但他说，您值这个价。
        {
            role = 30003,
            say = "story_801802_015"
        },
        -- 值这个价？那我还得谢谢他抬举了。
        {
            role = 20014,
            say = "story_801802_016",
            commends = {
                {
                    role = 20014,
                    state = "WUNAI"
                },
            }
        },
        -- 您如果活到最后，也能拿到相应的回报。
        {
            role = 30003,
            say = "story_801802_017"
        },
        -- 回报……说得好像我能带着钱从这里走出去一样。
        {
            role = 20014,
            say = "story_801802_018",
            commends = {
                {
                    role = 20014,
                    state = "WEIXIAO"
                },
            }
        },
        -- 麻将。不断、不断进行对局，相互淘汰，直到只剩下最后一名。规则只有这一条。
        {
            role = 30003,
            say = "story_801802_019"
        },
        -- ……就这些？
        {
            role = 20014,
            say = "story_801802_020",
            commends = {
                {
                    role = 20014,
                    state = "WEIXIAO"
                },
            }
        },
        -- 就这些。
        {
            role = 30003,
            say = "story_801802_021"
        },
        -- （被出卖，被丢进这种地方……可为什么，我居然一点都不讨厌。）
        {
            role = 20014,
            say = "story_801802_022",
            commends = {
                {
                    role = 20014,
                    state = "WEIXIAO"
                },
            }
        },
        -- 开司把信纸折好，放回胸口。那里跳得有些快，但他没有去管。
        {
            role = 0,
            say = "story_801802_023"
        },
        -- 既然已经醒了，总得去看看。毕竟，他最擅长的就是这个。
        {
            role = 0,
            say = "story_801802_024"
        },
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
                    time = 1
                },
                {
                    delay = 1.5
                },
            }
        },
    },
}
