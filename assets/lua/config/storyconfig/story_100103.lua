return {
    title = "role_story_title_3",
    desc = "story_100103_desc",
    chapter_id = "100103",
    lock = "starlink_story_unlock_3",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 6.0秒
    -- 音频资源
    -- BGM资源:
    --   - bgm_daily
    -- 场景资源
    -- 场景切换资源:
    --   - bg_black
    Actors = {
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- '一色清美'
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 0.85, y = 0.85},
            offset = {x = -110, y = -50}
        },
        -- '一色清美（觉醒）'
        [1000101] = {
            role_id = 10001,
            skin_id = 1000101,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 1, y = 1},
            offset = {x = -130, y = -50}
        }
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
                    scene = "bg_auditorium",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        -- 雀丘中学校园祭，讲堂内人满为患，刚刚结束的女子落语引发了阵阵喝彩。
        {
            role = 0,
            say = "story_100103_001",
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
                    role = 10001,
                    fadeIn = 1,
                    fadePos = "center"

                },
                {
                    role = 10001,
                    state = "however"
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
        -- 呜哇……今天来的人也太多了吧？
        {
            role = 10001,
            say = "story_100103_002",
            commends = {
                {
                    roleVoice = "storyVoice_10001_5",
                    role = 10001
                }
            }
        },
        -- 平时校园里冷冷清清，还以为祭典规模肯定很小……
        {
            role = 10001,
            say = "story_100103_003"
        },
        -- 待会儿要在这么多人的注视下上台演唱吗？
        {
            role = 10001,
            say = "story_100103_004",
            commends = {
                {
                    roleVoice = "storyVoice_10001_13",
                    role = 10001
                }
            }
        },
        -- 你们理事长对校园祭很上心呢
        -- 人多才好
        {
            menu = {
                {
                    jump = "Story_006",
                    text = "story_100103_005_A"
                },
                {
                    jump = "Story_006",
                    text = "story_100103_005_B"
                },
            }
        },
    },
    Story_006 = {
        -- 都走到这一步了，绝对不能在此退缩！
        {
            role = 10001,
            say = "story_100103_006",
            state = "YANSU"
        },
        -- 队长，借你手指用一用！
        {
            role = 10001,
            say = "story_100103_007",
            state = "angry",
            commends = {
                {
                    roleVoice = "6009",
                    role = 10001
                }
            }
        },
        -- 少女握住我的右手食指，在她左手的手心里比画了两下。
        {
            role = 0,
            say = "story_100103_008"
        },
        -- 这样就没问题了！
        {
            role = 10001,
            say = "story_100103_009",
            state = "YANSU",
            commends = {
                {
                    roleVoice = "storyVoice_10001_3",
                    role = 10001
                }
            }
        },
        -- 这是在做什么？
        -- 某种神秘仪式？
        {
            menu = {
                {
                    jump = "Story_011",
                    text = "story_100103_010_A"
                },
                {
                    jump = "Story_011",
                    text = "story_100103_010_B"
                },
            }
        },
    },
    Story_011 = {
        -- 据说只要在手心里写下“人”字，然后一口吞下去，就不会感到紧张了！
        {
            role = 10001,
            say = "story_100103_011",
            state = "angry"
        },
        -- 队长，轮到我的时候，一定要好好看着啊！
        {
            role = 10001,
            say = "story_100103_012",
            state = "YANSU",
        },
        -- 当然
        -- 绝对没问题的！
        {
            menu = {
                {
                    jump = "Story_014",
                    text = "story_100103_013_A"
                },
                {
                    jump = "Story_014",
                    text = "story_100103_013_B"
                },
            }
        },
    },
    Story_014 = {
        {
            commends = {
                {
                    role = 10001,
                    state = "KAIXIN"
                },
                {
                    action = "jump",
                    role = 10001,
                    count = 1,
                    time = 0.3
                },
                {
                    delay = 0.5
                },
                {
                    role = 10001,
                    time = 0.7,
                    move = "right_4"
                },
                {
                    role = 10001,
                    fadeOut = 0.7
                },
                {
                    delay = 1.0
                },
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    delay = 2.0
                },
            }
        },
        -- 在某个滑稽剧结束后，讲堂内的灯光忽然暗了下来。
        {
            role = 0,
            say = "story_100103_014"
        },
        {
            commends = {
                {
                    role = 1000101,
                    fadeIn = 1,
                    fadePos = "center",
                    state = "SHENGQI"
                },
                {
                    delay = 1.5
                },
            }
        },
        -- 聚光灯从上方射下，打在身着演出服的橙发少女身上。
        {
            role = 0,
            say = "story_100103_015"
        },
        -- 她将左手的手心放在唇前，稍微停顿后，举起了手中的话筒。
        {
            role = 0,
            say = "story_100103_016"
        },
        -- 接下来，请听这首歌。
        {
            role = 1000101,
            say = "story_100103_017"
        },
        -- （……开始了！）
        {
            role = 1000101,
            say = "story_100103_018"
        },
        -- （和想象中不同，站在台上，什么都看不见。）
        {
            role = 1000101,
            say = "story_100103_019",
            state = "HAIXIU"
        },
        -- （聚光灯将舞台隔绝成一个孤立的空间，放眼望去，观众只不过是无数的黑影。）
        {
            role = 1000101,
            say = "story_100103_020"
        },
        -- （那些亮着的是，是手机屏幕散发的荧光吗？是因为我唱得不好听？）
        {
            role = 1000101,
            say = "story_100103_021",
            state = "WUNAI"
        },
        -- （看不见他们的表情，也不知道心里想着什么，更找不到队长在哪……）
        {
            role = 1000101,
            say = "story_100103_022",
            state = "SHENGQI"
        },
        -- （果然，有些可怕呢……）
        {
            role = 1000101,
            say = "story_100103_023",
            state = "SHENGQI"
        },
        -- 清美！
        -- 唱得很好哦！
        {
            menu = {
                {
                    jump = "Story_024",
                    text = "story_100103_023_A"
                },
                {
                    jump = "Story_024",
                    text = "story_100103_023_B"
                },
            }
        },
    },
    Story_024 = {
        -- （……队长的声音？）
        {
            commends = {
                {
                    scene = "bg_auditorium",
                    transition = "blur",
                    time = 1.5,
                    roleOut = false
                },
                {
                    bgm = "bgm_aloft",
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 1000101,
            say = "story_100103_024",
            state = "HAIXIU",
        },
        -- （哈……我在害怕些什么啊，都已经站到这里了。）
        {
            role = 1000101,
            say = "story_100103_025",
        },
        -- （每次遇到困难就想退缩，哪怕终点已经近在眼前，不知道自己究竟想要什么，迷茫无措……）
        {
            role = 1000101,
            say = "story_100103_026"
        },
        -- （就像个傻瓜一样。）
        {
            role = 1000101,
            say = "story_100103_027",
            state = "SHENGQI"
        },
        -- （说到底，这种时候——就该把所有的烦恼通通抛到脑后，全身心地去享受演出才对！）
        {
            role = 1000101,
            say = "story_100103_028",
            state = "WEIXIAO"
        },
        -- （演唱也好麻雀也好，结果根本就不重要，因为此时此刻的我——）
        {
            role = 1000101,
            say = "story_100103_029"
        },
        -- （正在努力地前进着啊！）
        {
            role = 1000101,
            say = "story_100103_030"
        },
        {
            commends = {
                {
                    scene = "white",
                    transition = "blur",
                    time = 4
                },
                {
                    delay = 4
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
    },
}
