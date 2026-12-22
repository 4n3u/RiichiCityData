return {
    title = "role_story_title_2",
    desc = "story_100202_desc",
    chapter_id = "100202",
    lock = "starlink_story_unlock_2",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.5秒
    -- 音频资源
    -- BGM资源:
    --   - bgm_music_room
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
        -- '旁白'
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
                    scene = "bg_amusement_part",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        -- 熙熙攘攘的游乐园，远远地就看见白发双马尾少女站在入口处，蹦蹦跳跳地挥手。
        {
            role = 0,
            say = "story_100202_001",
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
                    role = 10002,
                    fadeIn = 1,
                    fadePos = "center"

                },
                {
                    role = 10002,
                    state = "normal"
                },
                {
                    bgm = "bgm_music_room",
                    time = 2.0,
                    gradully = true,
                    autoPlay = true
                },
                {
                    delay = 1.5
                },
            }
        },
        -- 队长酱，这边这边~
        {
            role = 10002,
            say = "story_100202_002",
            commends = {
                {
                    roleVoice = "6009",
                    role = 10002
                }
            }
        },
        -- 久等了
        -- 所以需要我帮忙的是？
        {
            menu = {
                {
                    jump = "Story_003_A",
                    text = "story_100202_003_A"
                },
                {
                    jump = "Story_003_B",
                    text = "story_100202_003_B"
                },
            }
        },
    },
    Story_003_A = {
        -- 很准时呢，队长酱。
        {
            role = 10002,
            say = "story_100202_003_A_001",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10002_23",
                    role = 10002
                }
            }
        },
        {
            jump = "Story_004"
        },
    },
    Story_003_B = {
        -- 队长酱很迫不及待呢~
        {
            role = 10002,
            say = "story_100202_003_B_001",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "storyVoice_10002_23",
                    role = 10002
                }
            }
        },
        {
            jump = "Story_004"
        },
    },
    Story_004 = {
        -- 今天叫队长酱来，想要队长酱帮忙的事情就是……
        {
            role = 10002,
            say = "story_100202_004",
            state = "normal"
        },
        -- 帮奈酱体验情侣关系，和奈酱演习约会一日！
        {
            role = 10002,
            say = "story_100202_005",
            state = "HAIXIU"
        },
        -- 哼哼，很惊讶吧！
        {
            role = 10002,
            say = "story_100202_006",
            state = "WEIXIAO"
        },
        -- 约、约会？！
        -- 猜到了……
        {
            menu = {
                {
                    jump = "Story_008",
                    text = "story_100202_007_A"
                },
                {
                    jump = "Story_008",
                    text = "story_100202_007_B"
                },
            }
        },
    },
    Story_008 = {
        -- 哎嘿嘿，队长酱的表情看上去也很期待呢(。-ω-)
        {
            role = 10002,
            say = "story_100202_008",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "4006",
                    role = 10002
                }
            }
        },
        -- 所以快开始今天的约会演习吧！
        {
            role = 10002,
            say = "story_100202_009",
            state = "KAIXIN"
        },
        -- 来嘛来嘛，让奈酱看看，先从哪里开始呢……
        {
            role = 10002,
            say = "story_100202_010",
            state = "WEIXIAO"
        },
        -- 嗯嗯，过山车看上去不错，鬼屋也很棒……
        {
            role = 10002,
            say = "story_100202_011",
            commends = {
                {
                    roleVoice = "storyVoice_10002_23",
                    role = 10002
                }
            }
        },
        -- 全、全是刺激性项目吗？
        -- 奈酱兴奋过头了……
        {
            menu = {
                {
                    jump = "Story_013",
                    text = "story_100202_012_A"
                },
                {
                    jump = "Story_013",
                    text = "story_100202_012_B"
                },
            }
        },
    },
    Story_013 = {
        -- 唔唔……选项太多了，好难取舍……
        {
            role = 10002,
            say = "story_100202_013",
            state = "HAIXIU",
            commends = {
                {
                    roleVoice = "storyVoice_10002_15",
                    role = 10002
                }
            }
        },
        -- ……
        {
            role = 10002,
            say = "story_100202_014",
        },
        -- 决定了，果然还是要从摩天轮开始！
        {
            role = 10002,
            say = "story_100202_015",
            state = "WEIXIAO"
        },
        -- 队长酱不知道吧，关于那个摩天轮的都市传说。
        {
            role = 10002,
            say = "story_100202_016",
            commends = {
                {
                    roleVoice = "storyVoice_10002_3",
                    role = 10002
                }
            }
        },
        -- 之前从那些情侣那里听说摩天轮的传说后，奈酱回家可是好好查了攻略和资料呢~
        {
            role = 10002,
            say = "story_100202_017",
            state = "WEIXIAO"
        },
        -- 都市传说？
        {
            menu = {
                {
                    jump = "Story_019",
                    text = "story_100202_018_A"
                },
            }
        },
    },
    Story_019 = {
        -- 听我说哦队长酱。
        {
            role = 10002,
            say = "story_100202_019",
            state = "normal"
        },
        -- 听说，在那个游乐园的摩天轮升到最顶端的时候，进行告白或者求婚的话……
        {
            role = 10002,
            say = "story_100202_020"
        },
        -- 百分百会成功呢！
        {
            role = 10002,
            say = "story_100202_021",
            state = "WEIXIAO"
        },
        -- 怎么样怎么样？兴奋吧？激动吧？是不是迫不及待想和奈酱一起登上最顶点呢？！
        {
            role = 10002,
            say = "story_100202_022",
            state = "KAIXIN",
            commends = {
                {
                    roleVoice = "storyVoice_10002_23",
                    role = 10002
                }
            }
        },
        -- 你、你冷静点……
        -- 奈酱才是最兴奋激动的那个吧
        {
            menu = {
                {
                    jump = "Story_024",
                    text = "story_100202_023_A"
                },
                {
                    jump = "Story_024",
                    text = "story_100202_023_B"
                },
            }
        },
    },
    Story_024 = {
        -- 好啦好啦，队长酱快走啦~
        {
            role = 10002,
            say = "story_100202_024",
            state = "normal"
        },
        -- 因为这个传说的缘故，摩天轮设施可是这个游乐园最火的项目呢。
        {
            role = 10002,
            say = "story_100202_025"
        },
        -- 队长酱快和奈酱一起去排队吧(。-ω-)
        {
            role = 10002,
            say = "story_100202_026",
            state = "WEIXIAO"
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
