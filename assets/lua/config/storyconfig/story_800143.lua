return {
    -- 场景：万圣节活动主场景
    -- 角色：10022：不破真昼：role_name_10022

    -- 使用到的其他名称：
    -- story_role_name_800104:冻结魔女
    -- story_role_name_800109：冻结魔女？
    -- story_role_name_4：不破真昼？

    -- normal：待机
    -- smile：微笑
    -- however：无奈
    -- angry：生气
    -- shy：害羞
    title = "story_800143_title",
    desc = "story_800143_desc",
    chapter_id = "800143",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        -- 不破真昼冰雪
        [10022] = {
            role_id = 10022,
            name = "role_name_10022",
            skin_id = 1002202,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -50, y = -75}
        },
    },

    -- 剧情开始
    StoryStart = {
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_halloween",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 10022,
                    fadePos = "center",
                    state = "however",
                },
                {
                    delay = 0.7
                }
            }
        },
        -- ……………………
        {
            role = 10022,
            say = "story_800143_001",
            state = "however",
            sayRoleName = "story_role_name_800104",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "bgm_halloween",
                    time = 2
                }
            }
        },
        -- 你又来了，上次你带来的糖果也都还未吃完。
        {
            role = 10022,
            say = "story_800143_002",
            state = "however",
            sayRoleName = "story_role_name_800104"
        },
        -- 选项A：合你的口味吗？
        -- 选项B：不喜欢吃吗？
        {
            menu = {
                {
                    text = "story_800143_003_1_1",
                    jump = "Story_003_1"
                },
                {
                    text = "story_800143_003_2_1",
                    jump = "Story_003_2"
                }
            }
        }
    },
    Story_003_1 = {
        -- 大部分都太过甜腻，但黑色的那种我很喜欢。
        {
            role = 10022,
            say = "story_800143_003_1_2",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        {
            jump = "Story_004"
        }
    },
    Story_003_2 = {
        -- 不，我只是……不需要那么多。
        {
            role = 10022,
            say = "story_800143_003_2_2",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        {
            jump = "Story_004"
        }
    },
    Story_004 = {
        -- 你带来的这些糖果，都是万圣节收集的？
        {
            role = 10022,
            say = "story_800143_004",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 为了驱逐徘徊于世的亡者，竟要制作如此多的种类……
        {
            role = 10022,
            say = "story_800143_005",
            state = "however",
            sayRoleName = "story_role_name_800104"
        },
        -- 选项：其实一般是给小孩子吃的哦！真的！
        {
            menu = {
                {
                    text = "story_800143_006",
                    jump = "Story_007"
                }
            }
        }
    },
    Story_007 = {
        -- 这样么？给小孩子的糖果……
        {
            role = 10022,
            say = "story_800143_007",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 由我吃了，会不会不好？
        {
            role = 10022,
            say = "story_800143_008",
            state = "however",
            sayRoleName = "story_role_name_800104"
        },
        -- 选项A：大、大人也会吃哦！
        -- 选项B：在我们这边，你也算小孩子哦！
        {
            menu = {
                {
                    text = "story_800143_009_1_1",
                    jump = "Story_009_1"
                },
                {
                    text = "story_800143_009_2_1",
                    jump = "Story_009_2"
                }
            }
        }
    },
    Story_009_1 = {
        -- 不，我只是……不需要那么多。
        {
            role = 10022,
            say = "story_800143_009_1_2",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        {
            jump = "Story_010"
        }
    },
    Story_009_2 = {
        -- 不，我只是……不需要那么多。
        {
            role = 10022,
            say = "story_800143_009_2_2",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        {
            jump = "Story_010"
        }
    },
    Story_010 = {
        -- 可以和我讲讲么，有关“万圣节”的事情？总觉得是个有趣的节日。
        {
            role = 10022,
            say = "story_800143_010",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 你搜罗着自己的记忆，将所有与万圣节相关的事情讲给她听。
        {
            role = 0,
            say = "story_800143_011",
        },
        -- 其中有你自己的有趣经历，别国的奇趣轶闻，还有那些以万圣节为主题的经典恐怖故事。
        {
            role = 0,
            say = "story_800143_012",
        },
        -- 她静静地听着，很少出声打断你，直到你绞尽脑汁再也想不出任何话题。
        {
            role = 0,
            say = "story_800143_013",
        },
        -- ……万圣节以外，其他的节日，也像这么有趣吗？
        {
            role = 10022,
            say = "story_800143_014",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 选项：像这样的节日还有很多很多！
        {
            menu = {
                {
                    text = "story_800143_015",
                    jump = "Story_016"
                }
            }
        }
    },
    Story_016 = {
        -- 或许你已经察觉到了，在这里，时间不会流动。
        {
            role = 10022,
            say = "story_800143_016",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 或许你已经察觉到了，在这里，时间不会流动。
        {
            role = 10022,
            say = "story_800143_017",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 无论待多久，外面的时间也只是过去了一刹那。所以如果你愿意的话……
        {
            role = 10022,
            say = "story_800143_018",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 能把那些有趣的事情，都讲给我听吗？
        {
            role = 10022,
            say = "story_800143_019",
            state = "smile",
            sayRoleName = "story_role_name_800104"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadePos = 0.3,
                    role = 10007
                },
                {
                    pauseBgm = true,
                    time = 1.5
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
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        }
    }
}