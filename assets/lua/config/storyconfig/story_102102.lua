return {
    title = "role_story_title_2",
    desc = "story_102102_desc",
    chapter_id = "102102",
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
        -- '小仓奏'
        [10021] = {
            role_id = 10021,
            name = "role_name_10021",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -100, y = -55}
        },
        -- '旁白'
        [0] = {
            role_id = 0,
            sex = 2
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
                    scene = "bg_sea",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        -- 黄昏的海岸，温柔的海风轻轻吹拂脸颊，周围没有路人，只有小仓奏在无聊地踩水。
        {
            role = 0,
            say = "story_102102_001",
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
                    bgm = "bgm_summer_wave",
                    time = 2.0,
                    gradully = true,
                    autoPlay = true
                },
                {
                    role = 10021,
                    fadeIn = 1,
                    fadePos = "center"

                },
                {
                    role = 10021,
                    state = "KAIXIN"
                },
                {
                    delay = 1.5
                },
            }
        },
        -- 啊，队长，你终于来了。
        {
            role = 10021,
            say = "story_102102_002",
            state = "KAIXIN",
            commends = {
                {
                    roleVoice = "storyVoice_10021_33",
                    role = 10021
                }
            }
        },
        -- 看，我这次找的地方不错吧？
        {
            role = 10021,
            say = "story_102102_003",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10021_11",
                    role = 10021
                }
            }
        },
        -- 这片海岸不在天和市的开发规划内，很少人知道，平时都没有什么人来，非常安静呢。
        {
            role = 10021,
            say = "story_102102_004",
            state = "normal"
        },
        -- 所以完全不用担心因为意外导致计划泡汤啦！是不是超棒呢？
        {
            role = 10021,
            say = "story_102102_005",
            state = "KAIXIN"
        },
        -- 奏居然也会来这种没什么人气的地方吗
        {
            menu = {
                {
                    jump = "Story_007",
                    text = "story_102102_006"
                },
            }
        },
    },
    Story_007 = {
        -- 啊哈哈，这是什么话。
        {
            role = 10021,
            say = "story_102102_007",
            state = "normal",
            commends = {
                {
                    roleVoice = "storyVoice_10021_12",
                    role = 10021
                }
            }
        },
        -- 虽然我是很喜欢追求潮流没错啦……
        {
            role = 10021,
            say = "story_102102_008",
            commends = {
                {
                    roleVoice = "storyVoice_10021_51",
                    role = 10021
                }
            }
        },
        -- 但是，偶尔，需要思考一些事情的时候，需要心灵获得平静的时候……
        {
            role = 10021,
            say = "story_102102_009",
            state = "HAIXIU",
            commends = {
                {
                    roleVoice = "storyVoice_10021_45",
                    role = 10021
                }
            }
        },
        -- 我啊，也是需要做一些“不那么时尚的事”呢。
        {
            role = 10021,
            say = "story_102102_010"
        },
        -- 更何况，你看，这里的海面和沙滩都很漂亮不是吗？
        {
            role = 10021,
            say = "story_102102_011",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10021_35",
                    role = 10021
                }
            }
        },
        -- 的确很美
        -- 下次带你去更好看的地方
        {
            menu = {
                {
                    jump = "Story_012_A",
                    text = "story_102102_012_A"
                },
                {
                    jump = "Story_012_B",
                    text = "story_102102_012_B"
                },
            }
        },
    },
    Story_012_A = {
        -- 是吧！
        {
            role = 10021,
            say = "story_102102_012_A_001",
            state = "KAIXIN",
            commends = {
                {
                    roleVoice = "7004",
                    role = 10021
                }
            }
        },
        {
            jump = "Story_013"
        },
    },
    Story_012_B = {
        -- 呜哇，那真是超期待呢。
        {
            role = 10021,
            say = "story_102102_012_B_001",
            state = "JINGHUANG",
            commends = {
                {
                    roleVoice = "storyVoice_10021_71",
                    role = 10021
                }
            }
        },
        {
            jump = "Story_013"
        },
    },
    Story_013 = {
        -- ……
        {
            role = 10021,
            say = "story_102102_013",
            state = "normal"
        },
        -- 队长，你知道吗？
        {
            role = 10021,
            say = "story_102102_014",
            state = "HAIXIU",
            commends = {
                {
                    roleVoice = "storyVoice_10021_58",
                    role = 10021
                }
            }
        },
        -- 其实……这片海滩算是我的秘密基地呢。
        {
            role = 10021,
            say = "story_102102_015",
            commends = {
                {
                    roleVoice = "storyVoice_10021_51",
                    role = 10021
                }
            }
        },
        -- 从第一天发现这里开始，我就没有和任何人分享过，这里……一直是独属于我一个人的。
        {
            role = 10021,
            say = "story_102102_016"
        },
        -- 这里没有商业街，没有游戏机和流行乐，但……也没有认识小仓奏的人。
        {
            role = 10021,
            say = "story_102102_017"
        },
        -- 奏……
        {
            menu = {
                {
                    jump = "Story_019",
                    text = "story_102102_018"
                },
            }
        },
    },
    Story_019 = {
        -- 队长，有的时候，我也会茫然。
        {
            role = 10021,
            say = "story_102102_019",
            commends = {
                {
                    roleVoice = "storyVoice_10021_60",
                    role = 10021
                }
            }
        },
        -- 追求时尚，引领潮流，获得人们的喜爱和跟风，然后再转战下一个地方……
        {
            role = 10021,
            say = "story_102102_020"
        },
        -- 人们的目光、生活的不便，还有永不停歇的疲惫，这些事情统统不去在意……
        {
            role = 10021,
            say = "story_102102_021"
        },
        -- 这样的自己，到底是真的希望成为时尚的人，还是……仅仅是时尚的傀儡呢？
        {
            role = 10021,
            say = "story_102102_022",
            commends = {
                {
                    roleVoice = "storyVoice_10021_51",
                    role = 10021
                }
            }
        },
        -- 奏就是奏
        -- 是真正的喜欢就没问题
        {
            menu = {
                {
                    jump = "Story_024",
                    text = "story_102102_023_A"
                },
                {
                    jump = "Story_024",
                    text = "story_102102_023_B"
                },
            }
        },
    },
    Story_024 = {
        -- 哈哈，队长一向这样呢。
        {
            role = 10021,
            say = "story_102102_024",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10021_11",
                    role = 10021
                }
            }
        },
        -- 不迷茫，不逃避，永远向着自己认定的目标向前。
        {
            role = 10021,
            say = "story_102102_025",
            state = "normal"
        },
        -- 我要向队长学习的东西还有很多呢。
        {
            role = 10021,
            say = "story_102102_026",
            state = "KAIXIN"
        },
        -- 如果有什么苦恼的……
        -- 释放出来就好了
        {
            menu = {
                {
                    jump = "Story_028",
                    text = "story_102102_027_A"
                },
                {
                    jump = "Story_028",
                    text = "story_102102_027_B"
                },
            }
        },
    },
    Story_028 = {
        -- 释放……
        {
            role = 10021,
            say = "story_102102_028",
            state = "normal"
        },
        -- 好主意！
        {
            role = 10021,
            say = "story_102102_029",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10021_19",
                    role = 10021
                }
            }
        },
        -- 少女回身快走几步，面向辽阔的大海，将双手环在嘴边，随后深吸一口气——
        {
            role = 0,
            say = "story_102102_030"
        },
        -- 喝啊——！
        {
            role = 10021,
            say = "story_102102_031",
            state = "KAIXIN"
        },
        -- 她迎着晚霞，大声呼喊着没有意义的音节，双眼却亮晶晶的，脸上满是畅快的笑意。
        {
            role = 0,
            say = "story_102102_032",
            commends = {
                {
                    role = 10021,
                    state = "WEIXIAO"
                }
            }
        },
        -- 呜哈，爽！
        {
            role = 10021,
            say = "story_102102_033",
            state = "KAIXIN",
            commends = {
                {
                    roleVoice = "storyVoice_10021_71",
                    role = 10021
                }
            }
        },
        -- 队长的建议真不错啊！感觉又充满力量了呢！
        {
            role = 10021,
            say = "story_102102_034",
            commends = {
                {
                    roleVoice = "storyVoice_10021_3",
                    role = 10021
                }
            }
        },
        -- 果然属于自己的秘密基地就是用来干这个的嘛！啊，现在该说是属于我们两人的秘密基地了？
        {
            role = 10021,
            say = "story_102102_035",
            state = "WEIXIAO"
        },
        -- 队长要不要来一起试试？
        {
            role = 10021,
            say = "story_102102_036",
            state = "KAIXIN",
            commends = {
                {
                    roleVoice = "storyVoice_10021_30",
                    role = 10021
                }
            }
        },
        -- 好啊！来啊！
        -- 我就不……
        {
            menu = {
                {
                    jump = "Story_038",
                    text = "story_102102_037_A"
                },
                {
                    jump = "Story_038",
                    text = "story_102102_037_B"
                },
            }
        },
    },
    Story_038 = {
        -- 来嘛来嘛，看，就在这里站好……
        {
            role = 10021,
            say = "story_102102_038",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10021_36",
                    role = 10021
                }
            }
        },
        -- 这里只有大海和我，只有我会知道队长的烦恼……就像只有队长知道我的一样。
        {
            role = 10021,
            say = "story_102102_039",
            state = "HAIXIU"
        },
        -- 来，把所有的烦恼，统统都释放出来吧~
        {
            role = 10021,
            say = "story_102102_040",
            state = "KAIXIN",
            commends = {
                {
                    roleVoice = "storyVoice_10021_62",
                    role = 10021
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
                    time = 1
                },
                {
                    delay = 1.5
                },
            }
        },
    },
}
