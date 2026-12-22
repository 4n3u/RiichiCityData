return {
    title = "story_801602_title",
    desc = "story_801602_desc",
    chapter_id = "801602",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 2.3秒
    -- 场景资源
    -- 场景切换资源:
    --   - CG_801602_001
    --   - CG_801602_002
    --   - bg_black
    --   - bg_underground_parking
    --   - bg_utility_room_2
    -- 滤镜资源:
    --   - bg_black
    lan_set = {
        ["en"] = true,
        ["ko"] = true,
        ["cn"] = true,
        ["chs"] = true,
    },
    Phone = {
        -- 3000101:翡月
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
    },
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
        -- '啵啵'
        [30001] = {
            role_id = 30001,
            name = "story_role_name_801004",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -200, y = -150 },
            custom = "4th_monster_1"
        },
        -- '啵啵_贴脸'
        [30002] = {
            role_id = 30002,
            name = "story_role_name_801004",
            sex = 1,
            scale = { x = 1.3, y = 1.3 },
            offset = { x = -280, y = -330 },
            custom = "4th_monster_1"
        },
        -- '啵啵_贴脸2'
        [30003] = {
            role_id = 30003,
            name = "story_role_name_801004",
            sex = 1,
            scale = { x = 1.6, y = 1.6 },
            offset = { x = -330, y = -600 },
            custom = "4th_monster_1"
        },
        -- '文件'
        [40001] = {
            role_id = 0,
            sex = 2,
            name = "story_role_name_801607"
        },
        -- '提示'
        [40002] = {
            role_id = 0,
            sex = 2,
            name = "story_role_name_801608",
        },
        -- '黑发少女'
        [50001] = {
            role_id = 10057,
            name = "story_role_name_801601",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -50, y = -45 }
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
        }
    },
    StoryStart = {
        {
            commends = {
                -- 场景-黄色房间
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
                    scene = "bg_yellowRoom",
                    transition = "blur",
                    time = 2,
                },
                {
                    bgm = "amb_lamp",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        -- 一个贴满黄色墙纸的古怪房间，白炽灯在头顶嗡鸣闪烁，潮湿的地毯上散发着腐臭的味道。
        {
            role = 0,
            say = "story_801602_001",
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
        -- 四通八达的走廊无限延伸，相同的景色不断重复，我宛如置身于一座巨型的室内迷宫。
        {
            role = 0,
            say = "story_801602_002"
        },
        -- （取出手机）
        {
            menu = {
                {
                    jump = "Story_004",
                    text = "story_801602_003"
                },
            }
        },
    },
    Story_004 = {
        {
            commends = {
                {
                    phoneActive = true,
                    phoneView = "LockPage",
                    phoneClose = true,
                    phonePopup = false
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 搜索不到信号，是被屏蔽了吗？
        {
            role = 0,
            say = "story_801602_004"
        },
        {
            commends = {
                {
                    phoneActive = false,
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            jump = "Story_004_menu"
        }
    },
    Story_004_menu = {
        -- （大声呼喊）
        -- （四处探索）
        -- （寻找画着Doradora的门）
        {
            menu = {
                {
                    jump = "Story_005_A",
                    text = "story_801602_005_A_001",
                    count = 1
                },
                {
                    jump = "Story_005_B",
                    text = "story_801602_005_B_001",
                    count = 1
                },
                {
                    jump = "Story_005_C",
                    text = "story_801602_005_C_001",
                    lock = 2
                },
            }
        },
    },
    Story_005_A = {
        -- 请问，这里有人吗？
        {
            role = 1,
            say = "story_801602_005_A_002"
        },
        -- 乐园的工作人员在吗，有没有其他游客？
        {
            role = 1,
            say = "story_801602_005_A_003"
        },
        -- 喂？有人的话麻烦回答一声，我好像迷路了。
        {
            role = 1,
            say = "story_801602_005_A_004"
        },
        -- 无人应答。
        {
            role = 0,
            say = "story_801602_005_A_005"
        },
        {
            jump = "Story_004_menu"
        },
    },
    Story_005_B = {
        -- 据说沿着迷宫的一侧墙壁一直走，就能够找到出口。但许久之后，周围仍是满目的黄色墙纸。
        {
            role = 0,
            say = "story_801602_005_B_002"
        },
        -- 我开始怀疑，也许这座迷宫根本就没有终点，也没有尽头。
        {
            role = 0,
            say = "story_801602_005_B_003"
        },
        -- 直到我在某条走廊的拐角，捡起了这样一份文件。
        {
            role = 0,
            say = "story_801602_005_B_004"
        },
        -- 亲爱的朋友，如果你看见这份文件，那么很遗憾，这证明你已经掉入了一处有来无回的空间，我们管它叫“地下室”。
        {
            role = 40001,
            say = "story_801602_005_B_005"
        },
        -- 你所在的这个黄色房间是地下室的Lv0，找到一扇画着卡通Doradora的门即可通往下一层级。
        {
            role = 40001,
            say = "story_801602_005_B_006"
        },
        -- 切记：Lv0里只有你一个活着的生物，遇到任何试图来与你套近乎的家伙——跑！
        {
            role = 40001,
            say = "story_801602_005_B_007"
        },
        -- 是乐园里某个迷宫设施的解谜游戏吗？
        {
            role = 0,
            say = "story_801602_005_B_008"
        },
        {
            jump = "Story_004_menu"
        },
    },
    Story_005_C = {
        -- 无论如何行走，目之所及始终是毫无变化的粘贴着黄色壁纸的墙。
        {
            role = 0,
            say = "story_801602_005_C_002"
        },
        -- 我无法得知自己是在距离门越来越近，抑或越来越远。也许根本就不存在这样的一扇门，也许我只是在做梦。
        {
            role = 0,
            say = "story_801602_005_C_003"
        },
        {
            jump = "Story_006"
        },
    },
    Story_006 = {
        -- 啵啵~
        {
            role = 30001,
            say = "story_801602_006",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    uiDisplay = false
                },
                {
                    soundEffect = "se_story_bo"
                }
            }
        },
        {
            commends = {
                {
                    delay = 1.3
                },
            }
        },
        -- 我忽然听见了奇怪的声音，在走廊一侧的墙角，出现了一道奇怪的身影。
        {
            role = 0,
            say = "story_801602_007"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30001,
                    fadePos = "right_4"
                },
                {
                    role = 30001,
                    time = 0.5,
                    move = "right_2"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 啵啵~
        {
            role = 30001,
            say = "story_801602_008",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    soundEffect = "se_story_bo"
                }
            }
        },
        -- （打招呼）
        -- （尝试逃跑）
        {
            menu = {
                {
                    jump = "Story_009_A",
                    text = "story_801602_009_A_001",
                    lockPlotId4Anniv = 2
                },
                {
                    jump = "Story_010",
                    text = "story_801602_009_B_001",

                },
            }
        },
    },
    Story_009_A = {
        -- 请问你是这里的工作人员吗？
        {
            role = 1,
            say = "story_801602_009_A_002",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    skipTo = "Story_end_2"
                }
            }
        },
        -- 啵啵~啵啵~啵啵~
        {
            commends = {
                {
                    move = "center",
                    role = 30001,
                    time = 0.5
                },
                {
                    delay = 0.7
                },
                {
                    soundEffect = "se_story_bo"
                }
            }
        },
        {
            role = 30001,
            say = "story_801602_009_A_003",
        },
        -- 抱歉，我是误入这里的，找不到出去的路了，能否麻烦你带我出去一下？
        {
            role = 1,
            say = "story_801602_009_A_004"
        },
        -- 啵啵~啵啵~啵啵~啵啵~
        {
            role = 30001,
            say = "story_801602_009_A_005",
            commends = {
                {
                    soundEffect = "se_story_bo"
                }
            }
        },
        -- 嘿，你能听见我说话吗？我有急事，得离开这里！
        {
            role = 1,
            say = "story_801602_009_A_006"
        },
        -- 啵啵~
        {
            role = 30001,
            say = "story_801602_009_A_007",
            commends = {
                {
                    soundEffect = "se_story_bo"
                }
            }
        },
        {
            commends = {
                {
                    role = 30001,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 30002,
                    fadeIn = 0.3,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                },
            }
        },
        -- 啵啵~啵啵~啵啵~
        {
            role = 30002,
            say = "story_801602_009_A_008",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    soundEffect = "se_story_bo"
                }
            }
        },
        {
            commends = {
                {
                    role = 30002,
                    fadeOut = 0
                },
                {
                    role = 30003,
                    fadeIn = 0,
                    fadePos = "center"
                },
                {
                    delay = 0.1
                },
            }
        },
        -- 啵啵~啵啵~啵啵~啵啵~啵啵~啵啵~啵啵~啵啵~啵啵~啵啵~啵啵~
        {
            role = 30003,
            say = "story_801602_009_A_009",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    soundEffect = "se_story_bo"
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "normal",
                    time = 0,
                    roleOut = true
                },
            }
        },
        -- 黑影骤然逼近我眼前，此刻我才注意到它足有接近三米高，头几乎顶到天花板上的白炽灯。
        {
            role = 0,
            say = "story_801602_009_A_010"
        },
        -- 当我意识到危险的时候，一切为时已晚……
        {
            role = 0,
            say = "story_801602_009_A_011"
        },
        {
            jump = "Story_end_2"
        }
    },
    Story_end_2 = {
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
                    scene = "cg_4th_end_2_jp",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "amb_heart_slow",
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
    Story_010 = {
        -- 我察觉到了异样，那个东西似乎过于高大，头几乎顶到了天花板上的白炽灯，而手脚又细长如橡皮泥。
        {
            role = 0,
            say = "story_801602_010",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    skipTo = ""
                }
            }
        },
        -- 不知道那究竟是什么，但直觉告诉我此刻应当远离。
        {
            role = 0,
            say = "story_801602_011"
        },
        -- 啵啵~啵啵~
        {
            role = 30001,
            say = "story_801602_012",
            commends = {
                {
                    soundEffect = "se_story_bo"
                }
            }
        },
        {
            commends = {
                {
                    role = 30001,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 30002,
                    fadeIn = 0.3,
                    fadePos = "center"
                },
                {
                    delay = 1
                },
                {
                    role = 30002,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 30001,
                    fadeIn = 0.3,
                    fadePos = "center"
                },
                {
                    delay = 1
                },
            }
        },
        -- 它在靠近，我不由得加快了离开的脚步。
        {
            role = 0,
            say = "story_801602_013",
            commends = {
                {
                    bgm = "bgm_chase",
                    time = 2
                }
            }
        },
        -- 啵啵~啵啵~啵啵~
        {
            role = 30001,
            say = "story_801602_014",
            commends = {
                {
                    soundEffect = "se_story_bo"
                }
            }
        },
        {
            commends = {
                {
                    role = 30001,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 30002,
                    fadeIn = 0.3,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                },
            }
        },
        -- （转身全力奔跑！）
        {
            menu = {
                {
                    jump = "Story_016",
                    text = "story_801602_015"
                },
            }
        },
    },
    Story_016 = {
        {
            commends = {
                {
                    role = 30002,
                    fadeOut = 0.5
                },
                {
                    delay = 0.5
                },
                {
                    filter = "bg_black",
                    time = 1,
                    layer = "forward"
                },
                {
                    delay = 1
                }
            }
        },
        -- 再也顾不得其他，我开始慌不择路地拼命奔跑！
        {
            role = 0,
            say = "story_801602_016"
        },
        -- 我听不见它的脚步声，但那令人恐惧的“啵啵”声始终在脑后回荡，并且越来越近。
        {
            role = 0,
            say = "story_801602_017"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    soundEffect = "se_iron_gate"
                },
                {
                    scene = "bg_underground_parking",
                    transition = "black",
                    time = 0,
                    roleOut = true
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 1.7
                }
            }
        },
        -- 在推开一道画着卡通Doradora的门后，眼前的景象骤然转换，仿佛我突然从室内进入了一处地下停车场。
        {
            role = 0,
            say = "story_801602_018"
        },
        -- （将门合拢）
        {
            menu = {
                {
                    jump = "Story_020",
                    text = "story_801602_019"
                },
            }
        },
    },
    Story_020 = {
        -- 我将门关上，试图以此阻隔怪物的追击，但门板上传来的剧烈撞击让我不禁怀疑此举是否可行。
        {
            role = 0,
            say = "story_801602_020",
            commends = {
                {
                    soundEffect = "se_door_iron_close"
                }
            }
        },
        {
            commends = {
                {
                    soundEffect = "se_hit"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 0.5,
                    roleOut = true
                },
                {
                    delay = 0.7
                }
            }
        },
        -- ！
        {
            role = 0,
            say = "story_801602_021"
        },
        {
            commends = {
                {
                    scene = "cg_801602_001",
                    transition = "blur",
                    time = 1.0,
                    roleOut = true
                },
                {
                    delay = 1
                }
            }
        },
        -- 嘘！
        {
            role = 50001,
            say = "story_801602_022",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801602_1"
                }
            }
        },
        -- 别出声，它就在外面。
        {
            role = 50001,
            say = "story_801602_023",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801602_2"
                }
            }
        },
        -- 忽然出现的黑发少女将我拽到了一个房间里，用手捂住我的嘴。隔着门，那诡异的声音清晰可见。
        {
            role = 0,
            say = "story_801602_024"
        },
        -- 啵啵~啵啵~啵啵~啵啵~
        {
            role = 30001,
            say = "story_801602_025",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    soundEffect = "se_story_bo"
                }
            }
        },
        {
            commends = {
                {
                    scene = "cg_801602_002",
                    transition = "blur",
                    time = 0,
                    roleOut = true
                },
                {
                    delay = 0.5
                }
            }
        },
        -- …………
        {
            role = 50001,
            say = "story_801602_026"
        },
        -- …………
        {
            role = 50001,
            say = "story_801602_027"
        },
        -- 啵啵~啵啵~啵啵~
        {
            role = 30001,
            say = "story_801602_028",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    soundEffect = "se_story_bo"
                }
            }
        },
        -- 啵啵~
        {
            role = 30001,
            say = "story_801602_029",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    soundEffect = "se_story_bo"
                }
            }
        },
        -- …………
        -- …………
        {
            role = 50001,
            say = "story_801602_030"
        },
        -- 它走了。
        {
            role = 50001,
            say = "story_801602_031",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_801602_3"
                }
            }
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 1,
                    color = { 255, 255, 255, 1.0 }
                },
                {
                    delay = 1.5
                },
                {
                    scene = "bg_utility_room_2",
                    transition = "normal",
                    time = 0.0,
                    roleOut = true
                },
                {
                    role = 50002,
                    fadeIn = 0,
                    fadePos = "center",
                    state = "WUNAI"
                },
                {
                    bgm = "amb_underground_parking",
                    time = 2
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        -- 抱歉，刚刚情况紧急，如有冒犯，还请原谅。
        {
            role = 50002,
            say = "story_801602_032",
            sayRoleName = "story_role_name_801601",
            commends = {
                {
                    role = 10057,
                    roleVoice = "7003"
                }
            }
        },
        -- 你是人还是……？
        -- 我好像见过你
        {
            menu = {
                {
                    jump = "Story_034",
                    text = "story_801602_033_001"
                },
                {
                    jump = "Story_034",
                    text = "story_801602_033_002"
                },
            }
        },
    },
    Story_034 = {
        -- 我叫……椿。和你一样，是误入这里的普通人。我们之前没有见过。
        {
            role = 50002,
            say = "story_801602_034",
            sayRoleName = "story_role_name_801602",
            state = "normal",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-1"
                }
            }
        },
        {
            jump = "Story_035_menu"
        }
    },
    Story_035_menu = {
        -- （提起乐园中的事）
        -- （说出自己的名字）
        -- （询问这里的情况）
        {
            menu = {
                {
                    jump = "Story_035_A",
                    text = "story_801602_035_A_001",
                    count = 1
                },
                {
                    jump = "Story_035_B",
                    text = "story_801602_035_B_001",
                    count = 1
                },
                {
                    jump = "Story_035_C",
                    text = "story_801602_035_C_002",
                    lock = 2
                },
            }
        },
    },
    Story_035_A = {
        -- 在乐园里的时候，我见过你，那时我身旁还有一个巨型机甲。
        {
            role = 1,
            say = "story_801602_035_A_002"
        },
        {
            commends = {
                {
                    role = 50002,
                    state = "JINGYA"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 我不记得有这回事了。
        {
            role = 50002,
            say = "story_801602_035_A_003",
            state = "YANSU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-2"
                }
            }
        },
        {
            jump = "Story_035_menu"
        }
    },
    Story_035_B = {
        -- 很高兴认识你，%s。虽然在这样的场合相遇算不得什么幸运的事。
        {
            role = 50002,
            say = "story_801602_035_B_002",
            state = "WEIXIAO",
            nameInject = true,
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_7"
                }
            }
        },
        {
            jump = "Story_035_menu"
        }
    },
    Story_035_C = {
        -- 这究竟是什么地方，我们还在一番街的乐园里吗？
        {
            role = 1,
            say = "story_801602_035_C_003"
        },
        -- 不，我们已经不在那里面了。
        {
            role = 50002,
            say = "story_801602_035_C_004",
            state = "normal",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_15"
                }
            }
        },
        {
            jump = "Story_036"
        },
    },
    Story_036 = {
        -- 这里是一个被先来者称作“地下室”的阈限空间，但它并不在地下，而是位于时空的夹缝中。
        {
            role = 50002,
            say = "story_801602_036",
            state = "normal"
        },
        -- 当物体在现实中触及时空不稳定区域的边缘，就有概率意外掉落到这里。
        {
            role = 50002,
            say = "story_801602_037"
        },
        -- 所有人在刚进来时，都会先经过一个叫做Lv0的黄色的房间。你应该也是从那里过来的吧？
        {
            role = 50002,
            say = "story_801602_038"
        },
        -- 所有人都会经过那里？
        -- 为什么我在那里没有遇见别人？
        {
            menu = {
                {
                    jump = "Story_040",
                    text = "story_801602_039_001"
                },
                {
                    jump = "Story_040",
                    text = "story_801602_039_002"
                },
            }
        },
    },
    Story_040 = {
        -- “阈限空间”是抽象、破碎、无限的，简单来说，地下室里的每一层级都无限大且不规则。
        {
            role = 50002,
            say = "story_801602_040",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-3"
                }
            }
        },
        -- 而在Lv0，我们被某种律法或者意志隔开了，只有跨过那扇门切出到这里或其他层级，我们才有可能相遇。
        {
            role = 50002,
            say = "story_801602_041"
        },
        {
            jump = "Story_042_menu"
        }
    },
    Story_042_menu = {
        -- 什么是“层级”？
        -- 什么是“切出”？
        -- 那个律法或意志是指什么？
        -- 刚才的那个怪物是什么？
        -- 你怎么知道这些的，对这里很熟悉？
        {
            menu = {
                {
                    jump = "Story_042_A",
                    text = "story_801602_042_A_001",
                    count = 1
                },
                {
                    jump = "Story_042_B",
                    text = "story_801602_042_B_001",
                    count = 1
                },
                {
                    jump = "Story_042_C",
                    text = "story_801602_042_C_001",
                    count = 1
                },
                {
                    jump = "Story_042_D",
                    text = "story_801602_042_D_001",
                    count = 1
                },
                {
                    jump = "Story_044",
                    text = "story_801602_043",
                    lock = 2
                },
            }
        },
    },
    Story_042_A = {
        -- 就像一栋楼有许多个楼层，地下室也是如此。只不过每一层楼之间并不互相挨着，也不是上下排列。
        {
            role = 50002,
            say = "story_801602_042_A_002",
            state = "YANSU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-2"
                }
            }
        },
        -- 我们此刻所处的层级为“停车场”，但是从Lv0不止可以切出到Lv停车场，也可能切出到其他未知层级。
        {
            role = 50002,
            say = "story_801602_042_A_003"
        },
        -- 每一个层级都很独特，如果不想好应对策略就乱闯，会很危险。
        {
            role = 50002,
            say = "story_801602_042_A_004"
        },
        {
            jump = "Story_042_menu"
        }
    },
    Story_042_B = {
        -- 是指在不同层级间穿梭的行为，而这并非正常地通过一扇门或者一段楼梯那么简单。
        {
            role = 50002,
            say = "story_801602_042_B_002",
            state = "YANSU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-21"
                }
            }
        },
        -- 在层级之间充斥着无限的虚空，从Lv0到Lv停车场，看起来只是经过了一扇门，实际上却经历了一次传送。
        {
            role = 50002,
            say = "story_801602_042_B_003"
        },
        -- 我们的时空坐标在切出的一瞬间，发生了根本性的、不连续的改变。
        {
            role = 50002,
            say = "story_801602_042_B_004"
        },
        {
            jump = "Story_042_menu"
        }
    },
    Story_042_C = {
        -- 不清楚，但显然这里的一切并非自然形成。
        {
            role = 50002,
            say = "story_801602_042_C_002",
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-10"
                }
            }
        },
        -- 也许是一种人类的集体潜意识，也许是一种超出生命范畴的存在，也许一种更高级别的文明。
        {
            role = 50002,
            say = "story_801602_042_C_003"
        },
        -- 无论它是什么……都与我们的生存本能相悖。
        {
            role = 50002,
            say = "story_801602_042_C_004"
        },
        {
            jump = "Story_042_menu"
        }
    },
    Story_042_D = {
        -- 一种被称作“啵啵”的危险实体。一切可以自主行动的存在都叫实体，啵啵是其中对我们具有攻击性的一种。
        {
            role = 50002,
            say = "story_801602_042_D_002",
            state = "YANSU"
        },
        -- 除此以外，地下室中还散布着诸多各不相同的实体，并不是每种实体都具有威胁，但大多很麻烦。
        {
            role = 50002,
            say = "story_801602_042_D_003"
        },
        -- 需要掌握合适的应对方法，否则即便是无害实体也可能造成意想不到的麻烦。
        {
            role = 50002,
            say = "story_801602_042_D_004"
        },
        {
            jump = "Story_042_menu"
        }
    },
    Story_044 = {
        -- 倒也不算很熟悉……因为有资料库，可以很方便地查看这些信息。
        {
            role = 50002,
            say = "story_801602_044",
            state = "normal",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-5"
                }
            }
        },
        -- 你看，这里有WIFI，用手机连上以后就能查看资料库了。
        {
            role = 50002,
            say = "story_801602_046"
        },
        -- FREE Wi-Fi
        -- SSID: CodE13
        -- PASSWORD: Riichi202201019
        {
            role = 0,
            say = "story_801602_045"
        },
        -- 那是不是可以向外界求援？
        -- 资料库是谁建的？
        {
            menu = {
                {
                    jump = "Story_048",
                    text = "story_801602_047_001"
                },
                {
                    jump = "Story_048",
                    text = "story_801602_047_002"
                },
            }
        },
    },
    Story_048 = {
        -- 这些WIFI连接了地下室的局域网，先来者们发现这个网络后，通过自身的调查和经验建立了资料库。
        {
            role = 50002,
            say = "story_801602_048",
            state = "normal"
        },
        -- 而自然，局域网是无法连接到现实世界的网络的。即便可以，求援也毫无意义。
        {
            role = 50002,
            say = "story_801602_049"
        },
        -- 时空处在变化中，不存在稳定进出地下室的方法，外界的人们只会把这当成一个都市传说而已。
        {
            role = 50002,
            say = "story_801602_050"
        },
        -- 资料库里有说怎样回到现实吗？
        {
            menu = {
                {
                    jump = "Story_052",
                    text = "story_801602_051"
                },
            }
        },
    },
    Story_052 = {
        -- 没有，他们称这里为有来无回之处，而即便真的有人逃脱成功，也没法把方法传回来了。
        {
            role = 50002,
            say = "story_801602_052",
            state = "NANGUO",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_15"
                }
            }
        },
        -- （尝试连上WIFI）
        {
            menu = {
                {
                    jump = "Story_054",
                    text = "story_801602_053"
                },
            }
        },
    },
    Story_054 = {
        {
            commends = {
                {
                    move = "left_2",
                    role = 50002,
                    time = 0.7
                },
                {
                    delay = 0.7
                },
                {
                    phoneActive = true,
                    phoneView = "MenuPage",
                    phonePopup = false,
                    phoneClose = true
                },
                {
                    phoneOffset = { x = 300, y = -0 }
                },
                {
                    delay = 1
                }
            }
        },
        -- 通过层级板块，可以查看已经有所调查的层级的大致信息，我们最好在行动前就对各个层级有所了解。
        {
            role = 50002,
            say = "story_801602_054",
            commends = {
                {
                    phoneView = "KnowledgePage"
                }
            }
        },
        -- 如果遭遇了实体，也许能从资料库的相应版块中找到一些应对的方法，一定要谨慎行动。
        {
            role = 50002,
            say = "story_801602_055"
        },
        -- 各种SNS平台依旧可以使用，但似乎被某种分流机制进行了过滤，数据只能在局域网内互通。
        {
            role = 50002,
            say = "story_801602_056",
            commends = {
                {
                    phoneView = "AdBookPage"
                }
            }
        },
        -- 资料库随时可以浏览，信息了解得越多，我们在这里生存下去的几率就越高。
        {
            role = 50002,
            say = "story_801602_057"
        },
        -- -- 现在可以自行使用手机和浏览数据库了 --
        {
            role = 40002,
            say = "story_801602_058",
        },
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    soundEffect = "se_phone_hang_up"
                },
                {
                    phoneView = "ChatPage",
                    accountID = 3000101,
                    link = "storyLink_801602_1",
                },
                {
                    delay = 13
                }
            }
        },
        {
            jump = "Story_065"
        }
    },
    Story_065 = {
        -- 怎么了，你看起来有些困惑？
        {
            role = 50002,
            say = "story_801602_066",
            state = "YANSU",
            commends = {
                {
                    roleVoice = "7008",
                    role = 10057
                }
            }
        },
        -- 我收到了一条短信
        -- 有人叫我前往Lv存在
        {
            menu = {
                {
                    jump = "Story_068",
                    text = "story_801602_067_001"
                },
                {
                    jump = "Story_068",
                    text = "story_801602_067_002"
                },
            }
        },
    },
    Story_068 = {
        -- 咦？按理来说，从这里只能收到同样自地下室发出的短信……
        {
            role = 50002,
            say = "story_801602_068",
            state = "JINGYA",
            commends = {
                {
                    roleVoice = "event-11",
                    role = 10057
                }
            }
        },
        {
            commends = {
                {
                    phoneActive = false
                },
                {
                    delay = 0.3
                },
                {
                    move = "center",
                    role = 50002,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 你知道对方是谁吗？
        {
            role = 50002,
            say = "story_801602_069",
            state = "YANSU"
        },
        -- 没见过的ID
        -- 没见过的名字
        {
            menu = {
                {
                    jump = "Story_071",
                    text = "story_801602_070_001"
                },
                {
                    jump = "Story_071",
                    text = "story_801602_070_002"
                },
            }
        },
    },
    Story_071 = {
        -- 不清楚这是不是一个陷阱……不过资料库里说Lv存在是一个稳定的安全层级。
        {
            role = 50002,
            say = "story_801602_071",
            state = "YANSU",
            commends = {
                {
                    roleVoice = "event-8",
                    role = 10057
                }
            }
        },
        -- 目前没有其他的信息可供参考，也许我们只能去看看了。就算是误导信息，能够和其他人遇见也是好的。
        {
            role = 50002,
            say = "story_801602_072",
            state = "normal",
        },
        -- 你不担心遇到危险吗？
        -- 如果是坏人怎么办？
        {
            menu = {
                {
                    jump = "Story_074",
                    text = "story_801602_073_001"
                },
                {
                    jump = "Story_074",
                    text = "story_801602_073_002"
                },
            }
        },
    },
    Story_074 = {
        -- 我会保护你——
        {
            role = 50002,
            say = "story_801602_074",
            state = "YANSU",
            commends = {
                {
                    roleVoice = "storyVoice_10057_7",
                    role = 10057
                }
            }
        },
        -- 呃不是，我是说……我们有两个人，可以相互照应。
        {
            role = 50002,
            say = "story_801602_075",
            state = "HAIXIU",
            commends = {
                {
                    roleVoice = "storyVoice_10057_2",
                    role = 10057
                }
            }
        },
        -- 为了防止走散
        -- 添加一下彼此的联系方式吧
        {
            menu = {
                {
                    jump = "Story_077",
                    text = "story_801602_076_001"
                },
                {
                    jump = "Story_077",
                    text = "story_801602_076_002"
                },
            }
        },
    },
    Story_077 = {
        -- …………好。
        {
            role = 50002,
            say = "story_801602_077",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-6"
                }
            }
        },
        {
            commends = {
                {
                    move = "left_2",
                    role = 50002,
                    time = 0.7
                },
                {
                    delay = 0.7
                },
                {
                    soundEffect = "se_phone_hang_up"
                },
                {
                    phoneActive = true,
                    phoneView = "ChatPage",
                    accountID = 3000201,
                    link = "storyLink_801602_2",
                    phoneClose = true,
                    phonePopup = false
                },
                {
                    phoneOffset = { x = 300, y = -0 }
                },
                {
                    delay = 3
                }
            }
        },
        -- 与椿交换了联系方式，并趁机看了眼她的个人资料与社交媒体内容。
        {
            role = 0,
            say = "story_801602_078"
        },
        {
            commends = {
                {
                    phoneView = "InfoPage",
                    accountID = 3000201
                },
                {
                    delay = 1
                }
            }
        },
        -- #秀樱学园  #秀樱学园风纪委员会
        {
            role = 0,
            say = "story_801602_079_001"
        },
        -- 看起来是秀樱学园风纪委员会的一员，手臂上的袖章也印证了这点，但除此以外没再找到其他有用的信息。
        {
            role = 0,
            say = "story_801602_079_002"
        },
        {
            commends = {
                {
                    phoneActive = false
                },
                {
                    delay = 0.3
                },
                {
                    phoneBtnDisplay = true
                },
                {
                    phonePopup = true
                },
                {
                    phoneOffset = { x = 0, y = -0 }
                },
                {
                    phoneClose = false
                },
                {
                    move = "center",
                    role = 50002,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            commends = {
                {
                    move = "center",
                    role = 50002,
                    time = 0.5
                },
            }
        },
        -- 我们现在要规划一条前往Lv存在的路径，以Lv停车场为起点，应该……
        {
            role = 50002,
            say = "story_801602_080",
            state = "YANSU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-2"
                }
            }
        },
        -- 少女浏览着资料库，陷入了思索。
        {
            role = 0,
            say = "story_801602_081"
        },
        -- （考虑路径规划）
        {
            menu = {
                {
                    jump = "Story_083",
                    text = "story_801602_082"
                },
            }
        },
    },
    Story_083 = {
        -- 地下室的各层级之间存在着千奇百怪的通道，如果依照生存难度和可行性选择一条能够连通的路线的话……
        {
            role = 0,
            say = "story_801602_083"
        },
        -- ——也许这样比较可行
        -- 关于路径我已经有想法了
        {
            menu = {
                {
                    jump = "Story_085",
                    text = "story_801602_084_001"
                },
                {
                    jump = "Story_085",
                    text = "story_801602_084_002"
                },
            }
        },
    },
    Story_085 = {
        -- 诶？有想法了吗……
        {
            role = 50002,
            say = "story_801602_085",
            state = "JINGYA",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-11"
                }
            }
        },
        -- 那就……拜托你讲解一下吧。
        {
            role = 50002,
            say = "story_801602_086",
            state = "normal",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-1"
                }
            }
        },
        -- 做一个黑屏的快速退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 50002
                },
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    scene = "",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        }
        -- 结束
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
                    scene = "bg_yellowRoom",
                    transition = "blur",
                    time = 1.5
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    bgm = "amb_lamp",
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            }
        },

        {
            jump = "Story_006"
        }
    }
}
