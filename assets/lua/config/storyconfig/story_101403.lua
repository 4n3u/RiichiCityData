return {
    title = "role_story_title_3",
    desc = "story_101403_desc",
    chapter_id = "101403",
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
        -- '旁白'
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- 原道雪
        [10014] = {
            role_id = 10014,
            skin_id = 1001401,
            name = "role_name_10014",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -60, y = -35}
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
                    scene = "bg_kendo_dojo",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        -- 由八坂会所划分的场地中，新阴流在天和市设立的分道场就开在这里。
        {
            role = 0,
            say = "story_101403_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        -- 每次看都觉得很夸张……
        -- 在闹市有这么大一片私人道场什么的
        {
            menu = {
                {
                    jump = "Story_003",
                    text = "story_101403_002_A"
                },
                {
                    jump = "Story_003",
                    text = "story_101403_002_B"
                },
            }
        },
    },
    Story_003 = {
        -- 欣赏够了周边的街景，我拾级而上，正准备敲门——
        {
            role = 0,
            say = "story_101403_003"
        },
        -- 吱呀。
        {
            role = 0,
            say = "story_101403_004",
        },
        -- 门开了。
        {
            role = 0,
            say = "story_101403_005"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 1,
                    layer = "forward"
                },
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "cg_1014_1",
                    transition = "blur",
                    time = 0
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            time = 0,
                            focal = 1.5
                        },
                    }
                },
                {
                    delay = 1
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    bgm = "bgm_rank_spring",
                    timee = 2.5
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            time = 2,
                            focal = 1
                        },
                    }
                },
                {
                    delay = 2.5
                }
            }
        },
        -- 队长？
        {
            role = 10014,
            say = "story_101403_006",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    roleVoice = "7007",
                    role = 10014
                }
            }
        },
        -- 哇哦，道雪今天……
        -- 今天的打扮……
        {
            menu = {
                {
                    jump = "Story_008",
                    text = "story_101403_007_A"
                },
                {
                    jump = "Story_008",
                    text = "story_101403_007_B"
                },
            }
        },
    },
    Story_008 = {
        -- 甚是巧合！
        {
            role = 10014,
            say = "story_101403_008"
        },
        -- 太好了！这就开始练剑吧！
        {
            role = 10014,
            say = "story_101403_009",
            commends = {
                {
                    roleVoice = "storyVoice_10014_17",
                    role = 10014
                }
            }
        },
        -- 才刚到就开练吗！
        -- 这么效率！
        {
            menu = {
                {
                    jump = "Story_011",
                    text = "story_101403_010_A"
                },
                {
                    jump = "Story_011",
                    text = "story_101403_010_B"
                },
            }
        },
    },
    Story_011 = {
        -- 嗯？队长想要休息一下吗？
        {
            role = 10014,
            say = "story_101403_011",
            commends = {
                {
                    roleVoice = "7005",
                    role = 10014
                }
            }
        },
        -- 没问题，补充盐分和能量的淡盐水也有准备，队长稍作休息，之后立刻开始练剑！
        {
            role = 10014,
            say = "story_101403_012",
            commends = {
                {
                    roleVoice = "7010",
                    role = 10014
                }
            }
        },
        -- 停停停！
        -- 不是，我觉得比起练剑……
        {
            menu = {
                {
                    jump = "Story_014",
                    text = "story_101403_013_A"
                },
                {
                    jump = "Story_014",
                    text = "story_101403_013_B"
                },
            }
        },
    },
    Story_014 = {
        -- 衣服，很合适
        {
            menu = {
                {
                    jump = "Story_015",
                    text = "story_101403_014"
                },
            }
        },
    },
    Story_015 = {
        -- ……！
        {
            role = 10014,
            say = "story_101403_015",
            commends = {
                {
                    roleVoice = "7009",
                    role = 10014
                }
            }
        },
        -- 队长喜欢……就好。
        {
            role = 10014,
            say = "story_101403_016",
            commends = {
                {
                    roleVoice = "6009",
                    role = 10014
                }
            }
        },
        -- 这是为了今日的练剑特意挑选的衣服，结合了之前队长给的搭配建议，以及我个人的实用需求。
        {
            role = 10014,
            say = "story_101403_017"
        },
        -- 和队长一起练剑很重要，我不想表现得失礼。
        {
            role = 10014,
            say = "story_101403_018"
        },
        -- 很适合道雪的搭配呢
        -- 道雪很用心
        {
            menu = {
                {
                    jump = "Story_020",
                    text = "story_101403_019_A"
                },
                {
                    jump = "Story_020",
                    text = "story_101403_019_B"
                },
            }
        },
    },
    Story_020 = {
        -- 嗯。
        {
            role = 10014,
            say = "story_101403_020"
        },
        -- 毕竟，对象是队长。
        {
            role = 10014,
            say = "story_101403_021"
        },
        -- 和队长一起之后，我改变了很多，又好像什么都没变。
        {
            role = 10014,
            say = "story_101403_022"
        },
        -- 但是毫无疑问，是在变好。
        {
            role = 10014,
            say = "story_101403_023",
            commends = {
                {
                    roleVoice = "storyVoice_10014_8",
                    role = 10014
                }
            }
        },
        -- 谢谢你，队长。
        {
            role = 10014,
            say = "story_101403_024",
            commends = {
                {
                    roleVoice = "storyVoice_10014_12",
                    role = 10014
                }
            }
        },
        -- 能变好就是最好的
        -- 这不是我一个人的功劳
        {
            menu = {
                {
                    jump = "Story_026",
                    text = "story_101403_025_A"
                },
                {
                    jump = "Story_026",
                    text = "story_101403_025_B"
                },
            }
        },
    },
    Story_026 = {
        -- 队长真是一如既往。
        {
            role = 10014,
            say = "story_101403_026"
        },
        -- 好了，队长，时间已经差不多了。
        {
            role = 10014,
            say = "story_101403_027"
        },
        -- 来吧，一起练剑吧！
        {
            role = 10014,
            say = "story_101403_028",
            commends = {
                {
                    roleVoice = "storyVoice_10014_7",
                    role = 10014
                }
            }
        },
        -- 虽然队长是麻雀方面的先行者，但是在剑道这件事上，我可是队长的前辈哦！
        {
            role = 10014,
            say = "story_101403_029"
        },
        -- 我会努力帮助队长的！
        {
            role = 10014,
            say = "story_101403_030",
            commends = {
                {
                    roleVoice = "7004",
                    role = 10014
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
