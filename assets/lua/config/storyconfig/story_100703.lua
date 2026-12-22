return {
    title = "role_story_title_3",
    desc = "story_100703_desc",
    chapter_id = "100703",
    lock = "starlink_story_unlock_3",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- '五月女百合香'
        [10007] = {
            role_id = 10007,
            skin_id = 1000701,
            name = "role_name_10007",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -80, y = -0}
        }
    },
    StoryStart = {
        {
            commends = {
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
                    scene = "bg_bedroom_10007",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        -- 没有耽误时间，来到了百合香的住址处。
        {
            role = 0,
            say = "story_100703_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        -- 好大的房间
        {
            menu = {
                {
                    jump = "Story_003",
                    text = "story_100703_002_A"
                },
            }
        },
    },
    Story_003 = {
        -- 百合香的家并不算大，但就在这样的家里，居然划出一块大房间，用于女孩的琴房。
        {
            role = 0,
            say = "story_100703_003"
        },
        {
            commends = {
                {
                    scene = "white",
                    time = 1.5,
                    transition = "white"
                },
                {
                    delay = 2
                },
            }
        },
        -- ♪~
        {
            role = 0,
            say = "story_100703_004"
        },
        -- ♪♪~
        {
            role = 0,
            say = "story_100703_005"
        },
        {
            commends = {
                {
                    filter= "white",
                    color = {255,255,255,1},
                    layer = "forward",
                    time = 0
                },
                {
                    scene = "cg_1007_1",
                    time = 0
                },
                {
                    bgm = "bgm_aloft",
                    time = 2
                },
                {
                    filter = "",
                    time = 1.3
                },
                {
                    delay = 1.5
                }
            }
        },
        -- 少女正在弹琴。
        {
            role = 0,
            say = "story_100703_006"
        },
        -- 美妙的音符从她的指尖流淌出来，汇聚成美妙的调子，仿佛能抚平一切不安与躁动。
        {
            role = 0,
            say = "story_100703_007"
        },
        -- 仔细倾听，仿佛置身原野，听见频分花朵舒展的声音，听见幻想的精灵与蝴蝶嬉戏。
        {
            role = 0,
            say = "story_100703_008"
        },
        -- 真好听……
        {
            menu = {
                {
                    jump = "Story_010",
                    text = "story_100703_009_A"
                },
            }
        },
    },
    Story_010 = {
        {
            commends = {
                {
                    scene = "white",
                    time = 1.5,
                    transition = "white"
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_bedroom_10007",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 10007,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 听起来怎么样，队长？
        {
            role = 10007,
            say = "story_100703_010"
        },
        -- 很美妙
        -- 太好听了！
        {
            menu = {
                {
                    jump = "Story_012",
                    text = "story_100703_011_A"
                },
                {
                    jump = "Story_012",
                    text = "story_100703_011_B"
                },
            }
        },
    },
    Story_012 = {
        -- 谢谢队长的赞美！
        {
            role = 10007,
            say = "story_100703_012",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        -- 这首曲子同样离不开队长的帮助！
        {
            role = 10007,
            say = "story_100703_013"
        },
        -- 这首曲子还没有名字，队长要给它命名吗？
        {
            role = 10007,
            say = "story_100703_014"
        },
        -- 梦幻合奏曲
        -- 百合香的梦
        {
            menu = {
                {
                    jump = "Story_016",
                    text = "story_100703_015_A"
                },
                {
                    jump = "Story_016",
                    text = "story_100703_015_B"
                },
            }
        },
    },
    Story_016 = {
        -- 好棒的名字！它一定会是我最棒的钢琴曲！
        {
            role = 10007,
            say = "story_100703_016",
            bubble = "kirakira",
            commends = {
                {
                    soundEffect = "se_bubble_kirakira"
                }
            }
        },
        -- ……嗯。
        {
            role = 10007,
            say = "story_100703_017"
        },
        -- 队长，你知道吗？
        {
            role = 10007,
            say = "story_100703_018"
        },
        -- 我复明以来，已经看过了各种各样美丽的色彩。
        {
            role = 10007,
            say = "story_100703_019"
        },
        -- 它们有些不够好，有些美妙得不可思议，但不论是哪种，它们都令我沉醉。
        {
            role = 10007,
            say = "story_100703_020"
        },
        -- 而这其中……
        {
            role = 10007,
            say = "story_100703_021"
        },
        -- 队长，你是我生命中最棒的“色彩”。
        {
            role = 10007,
            say = "story_100703_022",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        -- 我吗……
        -- 百合香……
        {
            menu = {
                {
                    jump = "Story_024",
                    text = "story_100703_023_A"
                },
                {
                    jump = "Story_024",
                    text = "story_100703_023_B"
                },
            }
        },
    },
    Story_024 = {
        -- 以前还看不见的时候，队长就在支持着我，鼓励我在麻雀的道路上前进。
        {
            role = 10007,
            say = "story_100703_024"
        },
        -- 那时候我就在想……队长，到底是什么样的人呢？
        {
            role = 10007,
            say = "story_100703_025"
        },
        -- 一定……很温柔吧。那样的声音，那样的帮助，仅仅是幻想，就是世界上最温柔的颜色。
        {
            role = 10007,
            say = "story_100703_026"
        },
        -- 而在复明后看见的队长，嗯，比想象中还要温柔了一百……不，一万倍！
        {
            role = 10007,
            say = "story_100703_027"
        },
        -- 连这首曲子，都是在队长的温柔中诞生的。
        {
            role = 10007,
            say = "story_100703_028"
        },
        -- 以前我喜欢听队长的声音，现在，我更喜欢注视队长的样子。
        {
            role = 10007,
            say = "story_100703_029"
        },
        -- 队长，如果可以的话，能否允许我……用这双眼睛看着你，直到永远呢？
        {
            role = 10007,
            say = "story_100703_030"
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
                    time = 1
                },
                {
                    delay = 1.5
                },
            }
        },
    },
}
