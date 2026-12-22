return {
    title = "role_story_title_2",
    desc = "story_102202_desc",
    chapter_id = "102202",
    lock = "starlink_story_unlock_2",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.5秒
    -- 音频资源
    -- BGM资源:
    --   - bgm_daily
    Actors = {
        -- '不破真昼'
        [10022] = {
            role_id = 10022,
            name = "role_name_10022",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -50, y = -45 }
        },
        -- '旁白'
        [0] = {
            role_id = 0,
            sex = 2
        },
        [1] = {
            role_id = 1,
            sex = 2,
            name = "player_name",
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
                    scene = "bg_private_cinema",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        -- 遵循约定，来到了不破真昼提供的私人影院的地点。
        {
            role = 0,
            say = "story_102202_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_activity_room",
                    time = 2.0,
                    gradully = true,
                    autoPlay = true
                },
                {
                    role = 10022,
                    fadeIn = 1,
                    fadePos = "center"
                },
                {
                    role = 10022,
                    state = "WEIXIAO"
                },
                {
                    delay = 1.5
                },
            }
        },
        -- 队长很准时。
        {
            role = 10022,
            say = "story_102202_002",
            commends = {
                {
                    roleVoice = "storyVoice_10022_19",
                    role = 10022
                }
            }
        },
        -- 准时是一种美德
        -- 打算看什么电影？
        {
            menu = {
                {
                    jump = "Story_004",
                    text = "story_102202_003_A"
                },
                {
                    jump = "Story_004",
                    text = "story_102202_003_B"
                },
            }
        },
    },
    Story_004 = {
        -- 这些！
        {
            role = 10022,
            say = "story_102202_004",
            state = "SHENGQI"
        },
        -- 你看向屏幕上的点播收藏栏，一个个影片封面在屏幕上一字排开：
        {
            role = 0,
            say = "story_102202_005"
        },
        -- 《恶鬼街》、《木锯惊魂》、《金山行》、《黄昏凶灵》……
        {
            role = 0,
            say = "story_102202_006"
        },
        -- ……
        {
            menu = {
                {
                    jump = "Story_008",
                    text = "story_102202_007"
                },
            }
        },
    },
    Story_008 = {
        -- ……？
        {
            role = 10022,
            say = "story_102202_008",
            state = "normal",
            commends = {
                {
                    roleVoice = "7008",
                    role = 10022
                }
            }
        },
        -- 为何，那种表情？
        {
            role = 10022,
            say = "story_102202_009",
            commends = {
                {
                    roleVoice = "storyVoice_10022_10",
                    role = 10022
                }
            }
        },
        -- 真昼……确定要看那么多恐怖片吗？
        -- 我还有事……
        {
            menu = {
                {
                    jump = "Story_011",
                    text = "story_102202_010_A"
                },
                {
                    jump = "Story_011",
                    text = "story_102202_010_B"
                },
            }
        },
    },
    Story_011 = {
        -- 资料说，恐怖片效果最好。
        {
            role = 10022,
            say = "story_102202_011",
        },
        -- 难道，资料错误吗？
        {
            role = 10022,
            say = "story_102202_012",
            state = "WUNAI",
            commends = {
                {
                    roleVoice = "5007",
                    role = 10022
                }
            }
        },
        -- 虽然这么说也不错……
        -- 但这不是对错的问题啦！
        {
            menu = {
                {
                    jump = "Story_014",
                    text = "story_102202_013_A"
                },
                {
                    jump = "Story_014",
                    text = "story_102202_013_B"
                },
            }
        },
    },
    Story_014 = {
        -- ……？
        {
            role = 10022,
            say = "story_102202_014",
            state = "normal",
            commends = {
                {
                    roleVoice = "storyVoice_10022_5",
                    role = 10022
                }
            }
        },
        -- 既然如此，就开始吧。
        {
            role = 10022,
            say = "story_102202_015",
            state = "SHENGQI"
        },
        -- 舍命陪君子……
        -- 你别后悔就行
        {
            menu = {
                {
                    jump = "Story_017",
                    text = "story_102202_016_A"
                },
                {
                    jump = "Story_017",
                    text = "story_102202_016_B"
                },
            }
        },
    },
    Story_017 = {
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        -- ……
        {
            role = 0,
            say = "story_102202_017"
        },
        -- …………
        {
            role = 0,
            say = "story_102202_018"
        },
        -- ………………………………
        -- ……电影结束了。
        {
            role = 0,
            say = "story_102202_019"
        },
        {
            commends = {
                {
                    role = 10022,
                    state = "WUNAI"
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        -- 真昼？
        -- 感觉怎么样？
        {
            menu = {
                {
                    jump = "Story_021",
                    text = "story_102202_020_A"
                },
                {
                    jump = "Story_021",
                    text = "story_102202_020_B"
                },
            }
        },
    },
    Story_021 = {
        -- ……
        {
            role = 10022,
            say = "story_102202_021"
        },
        -- …………
        {
            role = 10022,
            say = "story_102202_022"
        },
        {
            commends = {
                {
                    action = "shake",
                    role = 10022,
                    count = 10,
                    time = 0.3
                },
                {
                    move = "center_down",
                    role = 10022,
                    time = 0.5
                },
                {
                    fadeOut = 0.5,
                    role = 10022
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 真——昼——！！
        -- 振作一点啊！！！
        {
            menu = {
                {
                    jump = "Story_024",
                    text = "story_102202_023_A"
                },
                {
                    jump = "Story_024",
                    text = "story_102202_023_B"
                },
            }
        },
    },
    Story_024 = {
        -- 经过一番兵荒马乱，少女终于清醒过来。
        {
            role = 0,
            say = "story_102202_024"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10022,
                    fadePos = "center_down",
                    state = "WUNAI"
                },
                {
                    move = "center",
                    role = 10022,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 刚才……好像看见奶奶，在对岸招手……
        {
            role = 10022,
            say = "story_102202_025"
        },
        -- 幸亏你没有回应……
        -- 还准备继续看恐怖片吗？
        {
            menu = {
                {
                    jump = "Story_026_A",
                    text = "story_102202_026_A"
                },
                {
                    jump = "Story_026_B",
                    text = "story_102202_026_B"
                },
            }
        },
    },
    Story_026_A = {
        -- 感觉奇怪，所以没回应。
        {
            role = 10022,
            say = "story_102202_026_A_001",
            state = "HAIXIU",
            commends = {
                {
                    roleVoice = "5007",
                    role = 10022
                }
            }
        },
        {
            jump = "Story_027"
        },
    },
    Story_026_B = {
        -- 大概……不了。
        {
            role = 10022,
            say = "story_102202_026_B_001",
            state = "HAIXIU",
            commends = {
                {
                    roleVoice = "5007",
                    role = 10022
                }
            }
        },
        {
            jump = "Story_027"
        },
    },
    Story_027 = {
        -- 恐怖片，不适合我。
        {
            role = 10022,
            say = "story_102202_027",
            state = "WUNAI"
        },
        -- 还是，换个题材……
        {
            role = 10022,
            say = "story_102202_028",
            commends = {
                {
                    roleVoice = "storyVoice_10022_4",
                    role = 10022
                }
            }
        },
        -- 你能认知到这点真是太好了……
        {
            role = 1,
            say = "story_102202_029"
        },
        -- 之后准备看什么？
        {
            role = 1,
            say = "story_102202_030"
        },
        -- 少女思考片刻，默默切换收藏夹，屏幕上的影片封面风格一变：
        {
            role = 0,
            say = "story_102202_031"
        },
        -- 《天和市假日》、《一番街爱情故事》、《日光之城》……
        {
            role = 10022,
            say = "story_102202_032",
            state = "normal"
        },
        -- 资料说，爱情片仅次恐怖片。
        {
            role = 10022,
            say = "story_102202_033",
            commends = {
                {
                    roleVoice = "8001",
                    role = 10022
                }
            }
        },
        -- 我很期待，队长。
        {
            role = 10022,
            say = "story_102202_034",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10022_9",
                    role = 10022
                }
            }
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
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
