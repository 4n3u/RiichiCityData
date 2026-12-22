return {
    title = "role_story_title_3",
    desc = "story_102103_desc",
    chapter_id = "102103",
    lock = "starlink_story_unlock_3",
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
            skin_id = 1002101,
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
                    scene = "bg_readyroom",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        -- 第二天的北风街体育场，Live现场人山人海，到处是拿着应援棒和灯牌的粉丝。
        {
            role = 0,
            say = "story_102103_001",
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
                    bgm = "bgm_music_room",
                    time = 2.0,
                    gradully = true,
                    autoPlay = true
                },
                {
                    bgm = "amb_noisyVoices",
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
                    state = "normal"
                },
                {
                    delay = 1.5
                },
            }
        },
        -- 啊哈，队长你来了~
        {
            role = 10021,
            say = "story_102103_002",
            state = "KAIXIN",
            commends = {
                {
                    action = "jump",
                    role = 10021,
                    count = 1,
                    time = 0.3
                },
                {
                    roleVoice = "storyVoice_10021_33",
                    role = 10021
                },
            }
        },
        -- 真是厉害的Live
        -- 奏的粉丝真的很多呢
        {
            menu = {
                {
                    jump = "Story_004",
                    text = "story_102103_003_A"
                },
                {
                    jump = "Story_004",
                    text = "story_102103_003_B"
                },
            }
        },
    },
    Story_004 = {
        -- 是吧是吧。
        {
            role = 10021,
            say = "story_102103_004",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10021_11",
                    role = 10021
                }
            }
        },
        -- 待会开场后，现场会更棒哦~
        {
            role = 10021,
            say = "story_102103_005",
            state = "normal"
        },
        -- 先别管那个了，快看我今天的造型啦。
        {
            role = 10021,
            say = "story_102103_006",
            state = "KAIXIN",
            commends = {
                {
                    roleVoice = "storyVoice_10021_79",
                    role = 10021
                }
            }
        },
        -- 这身演出服可是我花了好几天亲自和设计师讨论设计的哦，连材质都是根据舞台效果挑选的。
        {
            role = 10021,
            say = "story_102103_007",
            state = "WEIXIAO",
        },
        -- 还有还有，今天的妆造和美甲也是我花了好大的功夫做的，和演出服风格一致。
        {
            role = 10021,
            say = "story_102103_008"
        },
        -- 怎么样？看上去是不是超级时尚？
        {
            role = 10021,
            say = "story_102103_009",
            commends = {
                {
                    roleVoice = "storyVoice_10021_47",
                    role = 10021
                }
            }
        },
        -- 很适合你
        -- 超级时尚！blingbling的！
        {
            menu = {
                {
                    jump = "Story_011",
                    text = "story_102103_010_A"
                },
                {
                    jump = "Story_011",
                    text = "story_102103_010_B"
                },
            }
        },
    },
    Story_011 = {
        -- 最喜欢你了队长！
        {
            role = 10021,
            say = "story_102103_011",
            state = "KAIXIN",
            commends = {
                {
                    roleVoice = "storyVoice_10021_41",
                    role = 10021
                }
            }
        },
        -- 啊，Live快要开始了，队长先去观众席等候吧。
        {
            role = 10021,
            say = "story_102103_012",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10021_8",
                    role = 10021
                }
            }
        },
        -- 记住咯，是第一排最中间的座位，特意给你预留的位置。
        {
            role = 10021,
            say = "story_102103_013",
            state = "KAIXIN",
            commends = {
                {
                    roleVoice = "storyVoice_10021_5",
                    role = 10021
                }
            }
        },
        -- 队长就等着欣赏我的英姿吧~
        {
            role = 10021,
            say = "story_102103_014",
            state = "normal"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 10021,
                    time = 0.7
                },
                {
                    fadeOut = 0.7,
                    role = 10021
                },
                {
                    delay = 1
                },
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        },
        -- 体育场的座位逐渐被坐满，灯光暗下，喧闹的人群逐渐安静，只有荧光棒在座位间闪烁。
        {
            role = 0,
            say = "story_102103_015"
        },
        {
            commends = {
                {
                    filter = "white",
                    layer = "forward",
                    time = 2
                },
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2
                },
                {
                    scene = "cg_1021_1",
                    transition = "normal",
                    time = 0
                },
                {
                    shot = {
                        {
                            path = {171},
                            type = "curve",
                            time = 0,
                            focal = 1.5
                        }
                    }
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            time = 2,
                            focal = 1.5
                        }
                    }
                },
                {
                    delay = 2
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            time = 1.5,
                            focal = 1
                        }
                    }
                },
                {
                    delay = 2
                }
            }
        },
        -- 特制的舞台中央，巨大的地台从下方升起，少女拿着话筒站在地台上，对着台下露出微笑。
        {
            role = 0,
            say = "story_102103_016",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        -- Hello~好久不见，大家有没有想我啊~
        {
            role = 10021,
            say = "story_102103_017",
            commends = {
                {
                    roleVoice = "storyVoice_10021_1",
                    role = 10021
                }
            }
        },
        -- 星辰偶像小仓奏，再次闪亮登场了哦，今天依旧时尚满满呢~
        {
            role = 10021,
            say = "story_102103_018"
        },
        -- ……
        {
            role = 0,
            say = "story_102103_019"
        },
        -- 少女活力四射地在台上挥舞着手臂。
        {
            role = 0,
            say = "story_102103_020"
        },
        -- 那是不同于日常的样子。热情的微笑，华丽的肢体动作，少女一举一动都仿佛在闪闪发光。
        {
            role = 0,
            say = "story_102103_021"
        },
        -- ……在演出开始之前，我想感谢那些一直陪伴在我身边的人。
        {
            role = 10021,
            say = "story_102103_022",
        },
        -- 那些在我苦恼，迷茫，想要躲起来的时候，给予我支持，在我的身边陪伴着我的人。
        {
            role = 10021,
            say = "story_102103_023"
        },
        -- 那些鼓励与教导，都是我能鼓起勇气继续踏出下一步的关键。
        {
            role = 10021,
            say = "story_102103_024"
        },
        -- 我真的，非常、非常感谢你们！
        {
            role = 10021,
            say = "story_102103_025",
        },
        -- 说着这些话的时候，少女的视线一直看向你的方位，眼睛里闪烁的是明亮的星光。
        {
            role = 0,
            say = "story_102103_026"
        },
        -- 总之，今天的演出正式开始！希望大家和我一样享受这个夜晚！
        {
            role = 10021,
            say = "story_102103_027",
            commends = {
                {
                    roleVoice = "storyVoice_10021_5",
                    role = 10021
                }
            }
        },
        -- 第一首歌，敬请欣赏。
        {
            role = 10021,
            say = "story_102103_028"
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
