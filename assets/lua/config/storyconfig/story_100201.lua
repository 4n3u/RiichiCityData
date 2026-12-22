return {
    title = "role_story_title_1",
    desc = "story_100201_desc",
    chapter_id = "100201",
    lock = "starlink_story_unlock_1",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 16.5秒
    -- 音频资源
    -- BGM资源:
    --   - bgm_activity_room
    -- 场景资源
    -- 场景切换资源:
    --   - bg_black
    --   - bg_park
    Actors = {
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- '三宅环奈'
        [10002] = {
            role_id = 10002,
            name = "role_name_10002",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -140, y = -100}
        },
        -- '情侣A'
        [30001] = {
            role_id = 30004,
            name = "story_role_name_100201",
            sex = 2,
            custom = "npc_30004"
        },
        -- '情侣B'
        [30002] = {
            role_id = 0,
            model = 0,
            name = "story_role_name_100202",
            sex = 1,
            custom = "npc_30003"
        },
        -- '情侣C'
        [30003] = {
            role_id = 0,
            model = 0,
            name = "story_role_name_100203",
            sex = 1,
            custom = "npc_30006"
        },
        -- '情侣D'
        [30004] = {
            role_id = 30007,
            name = "story_role_name_100204",
            sex = 2,
            custom = "npc_30007"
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
                    scene = "bg_park",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        -- 所以……
        {
            menu = {
                {
                    jump = "Story_002",
                    text = "story_100201_001"
                },
            }
        },
    },
    Story_002 = {
        -- 所谓的新思路……
        {
            menu = {
                {
                    jump = "Story_003",
                    text = "story_100201_002"
                },
            }
        },
    },
    Story_003 = {
        -- 就是加入恋爱？
        {
            menu = {
                {
                    jump = "Story_004",
                    text = "story_100201_003"
                },
            }
        },
    },
    Story_004 = {
        {
            commends = {
                {
                    role = 10002,
                    fadeIn = 1,
                    fadePos = "center"
                },
                {
                    role = 10002,
                    state = "normal"
                },
                {
                    bgm = "bgm_activity_room",
                    time = 2.0,
                    gradully = true,
                    autoPlay = true
                },
                {
                    delay = 1.5
                },
            }
        },
        -- 确切地说，是小女孩对感情的美好幻想。
        {
            role = 10002,
            say = "story_100201_004",
            state = "normal",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    roleVoice = "storyVoice_10002_15",
                    role = 10002
                }
            }
        },
        -- 嘿嘿，队长酱难道小时候没有过吗？看着电视上播放的偶像剧产生懵懂的向往什么的。
        {
            role = 10002,
            say = "story_100201_005",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10002_3",
                    role = 10002
                }
            }
        },
        -- 而且，奈酱想要表现的可不止是恋爱呢……
        {
            role = 10002,
            say = "story_100201_006",
            state = "HAIXIU"
        },
        -- 什么？
        {
            menu = {
                {
                    jump = "Story_008",
                    text = "story_100201_007"
                },
            }
        },
    },
    Story_008 = {
        -- 没什么没什么~♪
        {
            role = 10002,
            say = "story_100201_008",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10002_7",
                    role = 10002
                }
            }
        },
        -- 总而言之，队长酱就和奈酱一起，在公园观察情侣一整天吧。
        {
            role = 10002,
            say = "story_100201_009",
            state = "normal"
        },
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1
                },
                {
                    scene = "bg_park",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 2.0
                },
                {
                    role = 30001,
                    fadeIn = 0.7,
                    fadePos = "left_1"

                },
                {
                    role = 30002,
                    fadeIn = 0.7,
                    fadePos = "center"

                },
                {
                    role = 10002,
                    fadeIn = 0.7,
                    fadePos = "right_2"
                },
                {
                    delay = 1.0
                },
            }
        },
        -- 亲爱的，待会去看场电影怎么样？最近新上映了恐怖片呢~
        {
            role = 30001,
            say = "story_100201_010",
            commends = {
                {
                    sayDisplay = true
                },
            }
        },
        -- 欸~讨厌啦，明知道我害怕那种东西……
        {
            role = 30002,
            say = "story_100201_011"
        },
        -- 所以……你会陪着我，对吧？
        {
            role = 30002,
            say = "story_100201_012"
        },
        -- 哦哦哦！
        {
            role = 10002,
            say = "story_100201_013",
            state = "KAIXIN",
            commends = {
                {
                    roleVoice = "storyVoice_10002_23",
                    role = 10002
                },
                {
                    action = "jump",
                    role = 10002,
                    count = 2,
                    time = 0.6
                }
            }
        },
        -- ……
        {
            menu = {
                {
                    jump = "Story_015",
                    text = "story_100201_014"
                },
            }
        },
    },
    Story_015 = {
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1
                },
                {
                    scene = "bg_park",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 2.0
                },
                {
                    role = 30003,
                    fadeIn = 0.7,
                    fadePos = "center"

                },
                {
                    role = 30004,
                    fadeIn = 0.7,
                    fadePos = "right_1"

                },
                {
                    role = 10002,
                    fadeIn = 0.7,
                    fadePos = "left_2",
                    state = "normal"

                },
                {
                    delay = 1.0
                },
            }
        },
        -- 说好了这周末去游乐园坐摩天轮，你不会忘记吧？
        {
            role = 30003,
            say = "story_100201_015"
        },
        -- 当然没忘！你看，我还查找了很多游乐园相关攻略，据说那个摩天轮还有个都市传说……
        {
            role = 30004,
            say = "story_100201_016"
        },
        -- 嗯嗯嗯！
        {
            role = 10002,
            say = "story_100201_017",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10002_23",
                    role = 10002
                },
            }
        },
        -- ……
        {
            menu = {
                {
                    jump = "Story_019",
                    text = "story_100201_018"
                },
            }
        },
    },
    Story_019 = {
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1
                },
                {
                    scene = "bg_park",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 2.0
                },
                {
                    role = 10002,
                    fadeIn = 0.7,
                    fadePos = "center",
                    state = "WEIXIAO"
                },
                {
                    delay = 1.0
                },
            }
        },
        -- 嗯呐嗯呐，原来情侣们平时都要做这些事吗？
        {
            role = 10002,
            say = "story_100201_019",
            commends = {
                {
                    roleVoice = "storyVoice_10002_24",
                    role = 10002
                }
            }
        },
        -- 奈酱收集到了不少有用的信息呢~
        {
            role = 10002,
            say = "story_100201_020",
            commends = {
                {
                    roleVoice = "storyVoice_10002_21",
                    role = 10002
                }
            }
        },
        -- 这会不会
        -- 有点太像跟踪狂了？
        {
            menu = {
                {
                    jump = "Story_022",
                    text = "story_100201_021_A"
                },
                {
                    jump = "Story_022",
                    text = "story_100201_021_B"
                },
            }
        },
    },
    Story_022 = {
        -- 作家的事，怎么能叫跟踪狂呢！
        {
            role = 10002,
            say = "story_100201_022",
            state = "KAIXIN",
            commends = {
                {
                    roleVoice = "storyVoice_10002_10",
                    role = 10002
                }
            }
        },
        -- 队长酱不要在意太多细节啦(。-ω-)
        {
            role = 10002,
            say = "story_100201_023",
            state = "WEIXIAO"
        },
        -- 总之总之，这次的采风作战大成功！
        {
            role = 10002,
            say = "story_100201_024",
            commends = {
                {
                    roleVoice = "storyVoice_10002_23",
                    role = 10002
                }
            }
        },
        -- 收下奈酱的超级感谢吧，队长酱~
        {
            role = 10002,
            say = "story_100201_025",
            commends = {
                {
                    roleVoice = "6009",
                    role = 10002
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
