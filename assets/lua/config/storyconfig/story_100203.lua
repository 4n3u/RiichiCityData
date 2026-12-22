return {
    title = "role_story_title_3",
    desc = "story_100203_desc",
    chapter_id = "100203",
    lock = "starlink_story_unlock_3",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        -- '三宅环奈（婚纱）'
        -- '旁白'
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- '？？？'
        [10002] = {
            role_id = 10002,
            name = "story_role_name_0",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -140, y = -100 }
        },
        [1000201] = {
            role_id = 10002,
            name = "role_name_10002",
            skin_id = 1000201,
            sex = 1,
            scale = { x = 1.8, y = 1.8 },
            offset = { x = -100, y = 200 }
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
                    scene = "bg_auditorium",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        -- 按照和环奈的约定，在周日来到了雀丘中学的讲堂。
        {
            role = 0,
            say = "story_100203_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        -- 休息日的校园空空荡荡，讲堂里也一个人都没有，站在这里只能感受到空旷的寂静。
        {
            role = 0,
            say = "story_100203_002"
        },
        -- 好安静……
        -- 奈酱还没到吗？
        {
            menu = {
                {
                    jump = "Story_004",
                    text = "story_100203_003_A"
                },
                {
                    jump = "Story_004",
                    text = "story_100203_003_B"
                },
            }
        },
    },
    Story_004 = {
        -- 嗯哼~
        {
            role = 10002,
            say = "story_100203_004"
        },
        -- 突然间，广播中传出少女清嗓的声音，巨大的声响透过设备，在讲堂中缓缓回荡。
        {
            role = 0,
            say = "story_100203_005"
        },
        -- “在每一个静谧的夜晚，女孩总是在睡梦中来到那不可思议的地方。”
        {
            role = 10002,
            say = "story_100203_006"
        },
        -- “月亮的仙子用夜晚的云彩为她编织轻飘飘的衣裙，鲜花的精灵用晨间的花朵为她点缀裙摆。”
        {
            role = 10002,
            say = "story_100203_007"
        },
        -- “她坐上由糖果和甜甜圈组成的摩天轮，在最顶点时亲吻星星，踩上无数知更鸟衔起的红毯。”
        {
            role = 10002,
            say = "story_100203_008"
        },
        -- 少女的声音打着旋从空中飘落。
        {
            role = 0,
            say = "story_100203_009"
        },
        -- 一字一句，天马行空又童趣满满，像在描述一个孩童的梦。
        {
            role = 0,
            say = "story_100203_010"
        },
        -- “红毯的尽头，一座金碧辉煌的城堡正伫立在那里，女孩自红毯走来，踏足城堡的阶梯。”
        {
            role = 10002,
            say = "story_100203_011"
        },
        -- “之后……”
        {
            role = 10002,
            say = "story_100203_012"
        },
        -- todo：婚礼BGM
        {
            commends = {
                {
                    scene = "bg_black",
                    time = 2,
                    transition = "blur"
                },
                {
                    delay = 2.5
                },
                {
                    filter = "white",
                    color = { 0, 0, 0, 0.3 },
                    layer = "back",
                    time = 2
                },
                {
                    bgm = "bgm_hall_wedding",
                    time = 2
                },
                {
                    scene = "bg_auditorium",
                    time = 2,
                    transition = "blur"
                },
                {
                    fadeIn = 1,
                    role = 1000201,
                    fadePos = "center_up"
                },
                {
                    move = "center_down",
                    time = 4,
                    role = 1000201
                },
                {
                    delay = 5
                },
            }
        },
        -- 之后，女孩在城堡遇见了命中注定的王子大人！
        {
            role = 1000201,
            say = "story_100203_013"
        },
        -- 如何呢？奈酱的新作写得不错吧！
        {
            role = 1000201,
            say = "story_100203_014",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10002_3",
                    role = 10002
                }
            }
        },
        -- 写得很好
        -- 有待提升
        {
            menu = {
                {
                    jump = "Story_016",
                    text = "story_100203_015_A"
                },
                {
                    jump = "Story_016",
                    text = "story_100203_015_B"
                },
            }
        },
    },
    Story_016 = {
        -- 哼哼，奈酱对这次的作品可是相当有自信呢(。-ω-)
        {
            role = 1000201,
            say = "story_100203_016",
            state = "KAIXIN",
        },
        -- 不过，虽然对恋爱的部分有所理解了，但果然结婚的部分还是需要演练。
        {
            role = 1000201,
            say = "story_100203_017",
            state = "normal"
        },
        -- 所以……
        -- 这次是结婚演习？
        {
            menu = {
                {
                    jump = "Story_019",
                    text = "story_100203_018_A"
                },
                {
                    jump = "Story_019",
                    text = "story_100203_018_B"
                },
            }
        },
    },
    Story_019 = {
        -- ……嘿嘿。
        {
            role = 1000201,
            say = "story_100203_019",
            state = "KAIXIN",
            commends = {
                {
                    roleVoice = "storyVoice_10002_7",
                    role = 10002
                }
            }
        },
        -- 队长酱想的话，就当做是演习吧~
        {
            role = 1000201,
            say = "story_100203_020"
        },
        -- 比起那个，快看快看，这身衣服可是奈酱花了不少功夫挑选的呢！
        {
            role = 1000201,
            say = "story_100203_021",
            state = "normal",
        },
        -- 如何？是不是特别梦幻，特别华丽，特别适合奈酱？
        {
            role = 1000201,
            say = "story_100203_022",
            state = "WEIXIAO"
        },
        -- 很适合
        -- 奈酱喜欢就好
        {
            menu = {
                {
                    jump = "Story_024",
                    text = "story_100203_023_A"
                },
                {
                    jump = "Story_024",
                    text = "story_100203_023_B"
                },
            }
        },
    },
    Story_024 = {
        -- 奈酱对自己的眼光可是很有信心呦！
        {
            role = 1000201,
            say = "story_100203_024",
            commends = {
                {
                    roleVoice = "storyVoice_10002_7",
                    role = 10002
                }
            }
        },
        -- ……
        {
            role = 1000201,
            say = "story_100203_025",
            state = "WUNAI"
        },
        -- 嗯，这之后，就该到最后一步了。
        {
            role = 1000201,
            say = "story_100203_026",
            state = "normal"
        },
        -- 队长酱，能不能请你……
        {
            role = 1000201,
            say = "story_100203_027",
            commends = {
                {
                    roleVoice = "6009",
                    role = 10002
                }
            }
        },
        -- 牵住我的手呢？
        {
            role = 1000201,
            say = "story_100203_028",
            state=  "KAIXIN"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    tiime = 2.5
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
                    delay = 2.5
                },
            }
        },
    },
}
