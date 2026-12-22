return {
    title = "role_story_title_1",
    desc = "story_100401_desc",
    chapter_id = "100401",
    lock = "starlink_story_unlock_1",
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
        -- '九鬼莲心'
        [10004] = {
            role_id = 10004,
            name = "role_name_10004",
            sex = 1,
            scale = {x = 1.15,y = 1.15},
            offset = {x = -110, y = -55}
        },
        -- '九鬼莲心'
        -- '兔子'
        [30001] = {
            role_id = 0,
            name = "story_role_name_100401",
            sex = 1,
        },
        -- '旁白'
        -- '？？？'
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
                    scene = "bg_seaside_promenade",
                    transition = "blur",
                    time = 2,
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        -- 根据定位，来到了一处僻静的街道，我注意到这里似乎距离一家医院的后门并不远。
        {
            role = 0,
            say = "story_100401_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        -- 似乎没人的样子
        -- 莲心是在……
        {
            menu = {
                {
                    jump = "Story_003",
                    text = "story_100401_002_A"
                },
                {
                    jump = "Story_003",
                    text = "story_100401_002_B"
                },
            }
        },
    },
    Story_003 = {
        -- 呀哈哈哈哈哈！！！
        {
            role = 10004,
            sayRoleName = "story_role_name_0",
            say = "story_100401_003"
        },
        -- 乖乖别跑哦！让我扎一针……就一针！！！
        {
            role = 10004,
            sayRoleName = "story_role_name_0",
            say = "story_100401_004"
        },
        -- 咦？
        -- 欸？
        {
            menu = {
                {
                    jump = "Story_006",
                    text = "story_100401_005_A"
                },
                {
                    jump = "Story_006",
                    text = "story_100401_005_B"
                },
            }
        },
    },
    Story_006 = {
        -- 一道黑影从远处快速接近，由于速度过快，你只能隐约辨认出那似乎是一只慌不择路的兔子。
        {
            role = 0,
            say = "story_100401_006"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10004,
                    fadePos = "right_4"
                },
                {
                    move = "right_2",
                    role = 10004,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        -- 呀，队长！太好了！
        {
            role = 10004,
            say = "story_100401_007",
            sayRoleName = "role_name_10004",
            commends = {
                {
                    action = "jump",
                    role = 10004,
                    time = 0.3,
                    count = 1
                }
            }
        },
        -- 队长快点抓住它！！
        {
            role = 10004,
            say = "story_100401_008"
        },
        -- 仅仅是一句话过后，那只风驰电掣的兔子就已经近在眼前，眼看就要擦肩而过——
        {
            role = 0,
            say = "story_100401_009"
        },
        -- 来不及思考了……！
        -- （我抓！）
        {
            menu = {
                {
                    jump = "Story_011",
                    text = "story_100401_010_A"
                },
                {
                    jump = "Story_011",
                    text = "story_100401_010_B"
                },
            }
        },
    },
    Story_011 = {
        -- 兔兔冲撞叽叽哇！！
        -- todo
        {
            role = 30001,
            say = "story_100401_011"
        },
        -- 风驰电掣的兔子一头撞在了我的肚子上！
        {
            role = 0,
            say = "story_100401_012"
        },
        -- 肚子一阵翻江倒海，但是逃跑的兔子也因此停了下来，被我一把抓住。
        {
            role = 0,
            say = "story_100401_013"
        },
        -- 好疼……
        -- 这兔子刚刚是不是说话了？！
        {
            menu = {
                {
                    jump = "Story_015",
                    text = "story_100401_014_A"
                },
                {
                    jump = "Story_015",
                    text = "story_100401_014_B"
                },
            }
        },
    },
    Story_015 = {
        {
            commends = {
                {
                    move = "center",
                    role = 10004,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        -- 噶哈哈！干得漂亮队长！
        {
            role = 10004,
            say = "story_100401_015",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        -- 好了，现在别妄想逃跑了小家伙，嘿嘿嘿……让我扎一针……
        {
            role = 10004,
            say = "story_100401_016"
        },
        -- 莲心扎针的动作快速且高效，不论是我还是兔子都没反应过来的时候，输液已经结束了。
        {
            role = 0,
            say = "story_100401_017"
        },
        -- 这到底……
        {
            menu = {
                {
                    jump = "Story_019",
                    text = "story_100401_018_A"
                },
            }
        },
    },
    Story_019 = {
        -- 呀嘞，原来我没有告诉队长吗？
        {
            role = 10004,
            say = "story_100401_019"
        },
        -- 这是实验出了差错的兔子哦，不知道为什么停不下奔跑的欲望，连我也要小心应付，超厉害吧！
        {
            role = 10004,
            say = "story_100401_020"
        },
        -- 完全可以称呼为“兔子界的狂战士”……什么的！不错的称号吧？简直跟我一样嘛！
        {
            role = 10004,
            say = "story_100401_021"
        },
        -- 根据这个，我认为对它进行治愈研究可以对我缓解精神状态有帮助，所以最近一直在尝试啦。
        {
            role = 10004,
            say = "story_100401_022"
        },
        -- 怎么感觉理由蛮牵强……
        -- 那研究有进展吗？
        {
            menu = {
                {
                    jump = "Story_023_A",
                    text = "story_100401_023_A"
                },
                {
                    jump = "Story_023_B",
                    text = "story_100401_023_B"
                },
            }
        },
    },
    Story_023_A = {
        -- 研究就是需要天才的灵光一现！比如我！
        {
            role = 10004,
            say = "story_100401_023_A_1"
        },
        {
            jump = "Story_024"
        },
    },
    Story_023_B = {
        -- 保密呦！
        {
            role = 10004,
            say = "story_100401_023_B_1"
        },
        {
            jump = "Story_024"
        },
    },
    Story_024 = {
        -- 嘻嘻嘻，我可不会停止研究的，队长到时候就好好看着吧！
        {
            role = 10004,
            say = "story_100401_024"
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
