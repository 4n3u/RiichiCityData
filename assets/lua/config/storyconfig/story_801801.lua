return {
    title = "story_801801_title",
    desc = "story_801801_desc",
    chapter_id = "801801",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 音频资源
    -- 音效资源:
    --   - se_openLight
    -- 场景资源
    -- 场景切换资源:
    --   - 出租屋
    Actors = {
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
                    scene = "bg_8018_1",
                    transition = "blur",
                    time = 2,
                },
                {
                    bgm = "bgm_low_street",
                    time = 2
                },
                {
                    delay = 2
                },
                -- 开司登场
                {
                    role = 20014,
                    fadeIn = 0.7,
                    fadePos = "center"

                },
                {
                    role = 20014,
                    state = "WUNAI"
                },
                {
                    delay = 1
                }
            }
        },
        -- 今天也的活下来了呢……
        {
            role = 20014,
            say = "story_801801_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        -- 男人靠墙而坐，屋子里到处是过期油脂和烟灰味，但他并不在意。
        {
            role = 0,
            say = "story_801801_002",
        },
        -- 好无聊啊……空虚……回想过去……简直就像是一场梦……
        {
            role = 20014,
            say = "story_801801_003",
            commends = {
                {
                    role = 20014,
                    state = "WUNAI"
                },
            }
        },
        -- 手机铃声突兀响起，仿佛黑暗中切出一道口子。
        {
            role = 0,
            say = "story_801801_004"
        },
        -- 哈哈哈，果然接了。
        {
            role = 30001,
            say = "story_801801_005"
        },
        -- ……谁？
        {
            role = 20014,
            say = "story_801801_006",
            commends = {
                {
                    role = 20014,
                    state = "WUNAI"
                },
            }
        },
        -- 好久不见，开司君。
        {
            role = 30001,
            say = "story_801801_007"
        },
        -- 远藤……？
        {
            role = 20014,
            say = "story_801801_008",
            commends = {
                {
                    role = 20014,
                    state = "WUNAI"
                },
            }
        },
        -- 还在那种地方混日子吗？你现在的日子，比垃圾还不如吧。
        {
            role = 30001,
            say = "story_801801_009"
        },
        -- 你怎么还敢找我！
        {
            role = 20014,
            say = "story_801801_010",
            commends = {
                {
                    role = 20014,
                    state = "WUNAI"
                },
            }
        },
        -- 别生气嘛，这次可是带着你想要的东西来的。
        {
            role = 30001,
            say = "story_801801_011"
        },
        -- 我太清楚了。你这种人，只要钱来得不够快，就毫无意义。什么安稳、工作、未来，全是狗屁。
        {
            role = 30001,
            say = "story_801801_012"
        },
        -- 那声音像从地底钻出，精准掐住开司的喉咙。
        {
            role = 0,
            say = "story_801801_013"
        },
        -- ……你到底想说什么？
        {
            role = 20014,
            say = "story_801801_014",
            commends = {
                {
                    role = 20014,
                    state = "HAIXIU"
                },
            }
        },
        -- 现在，有一场更大的赌局。比“希望之船”更凶险，比“沼泽”更疯狂。
        {
            role = 30001,
            say = "story_801801_015"
        },
        -- ……我没有兴趣。
        {
            role = 20014,
            say = "story_801801_016",
            commends = {
                {
                    role = 20014,
                    state = "HAIXIU"
                },
            }
        },
        -- 哈哈哈，已经开始欺骗自己了吗？我已经替你报名了。接下来，就看你的了。
        {
            role = 30001,
            say = "story_801801_017"
        },
        -- 没有敲门，没有警告。数名黑衣大汉破门而入。
        {
            role = 0,
            say = "story_801801_018",
            commends = {
                {
                    soundEffect = "se_door_open_heavy"  
                },
                {
                    role = 30002,
                    fadeIn = 0,
                    fadePos = "right_4"

                },
                {
                    role = 30002,
                    time = 0.5,
                    move = "right_1"
                },
                {
                    role = 20014,
                    time = 0.5,
                    move = "left_2"
                },
                {
                    role = 20014,
                    state = "KUQI"
                },
            }
        },
        -- 什么人！？
        {
            role = 20014,
            say = "story_801801_019",
        },
        -- 没有给开司更多反应的时间，黑衣人便控制住了开司。
        {
            role = 0,
            say = "story_801801_020",
            commends = {
                {
                    soundEffect = "se_hit"
                },
                {
                    role = 30002,
                    time = 0.5,
                    move = "left_1"
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 0.5
                },
            }
        },
        -- 意识沉入黑暗前，他最后听见的，是电话那头平静的呼吸。
        {
            role = 0,
            say = "story_801801_021"
        },
        {
            commends = {
                {
                    role = 30002,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                },
            }
        },
        -- 远藤先生，人控制住了。
        {
            role = 30002,
            say = "story_801801_022",
        },
        -- 那就交给你们了。
        {
            role = 30001,
            say = "story_801801_023"
        },
        -- 希望你说的“传奇赌徒”，不会让我们失望。
        {
            role = 30002,
            say = "story_801801_024"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0.5
                },
                {
                    role = 30002,
                    fadeOut = 0.5,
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
