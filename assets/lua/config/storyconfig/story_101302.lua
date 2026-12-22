return {
    title = "role_story_title_2",
    desc = "story_101302_desc",
    chapter_id = "101302",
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
        -- '旁白'
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- '白羽飞鸟'
        [10013] = {
            role_id = 10013,
            name = "role_name_10013",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -125, y = -90}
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
                    scene = "bg_comic_store",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        -- 根据白羽飞鸟分享的定位，来到了商业街附近的目标地点。
        {
            role = 0,
            say = "story_101302_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
                {
                    bgm = "bgm_activity_room",
                    time = 2
                }
            }
        },
        {
            commends = {
                {
                    role = 10013,
                    fadeIn = 1,
                    fadePos = "center"

                },
                {
                    delay = 1.5
                },
            }
        },
        -- 风之信使送来了你到来的讯息，队长。
        {
            role = 10013,
            say = "story_101302_002",
            commends = {
                {
                    roleVoice = "6009",
                    role = 10013
                }
            }
        },
        -- 风之信使引领我来时的路！
        -- 之后要做什么？
        {
            menu = {
                {
                    jump = "Story_004",
                    text = "story_101302_003_A"
                },
                {
                    jump = "Story_004",
                    text = "story_101302_003_B"
                },
            }
        },
    },
    Story_004 = {
        -- 如你所见，队长。
        {
            role = 10013,
            say = "story_101302_004"
        },
        -- 命运的织网汇聚于此，辉光的星辰陈列其间，唯独命定之人可窥其一角……
        {
            role = 10013,
            say = "story_101302_005"
        },
        -- 这便是魔女休憩之所，处于永恒夹缝的大图书室，“极·comic show”！
        {
            role = 10013,
            say = "story_101302_006"
        },
        -- 总而言之是漫画店对吧
        -- 魔女大人要阅读魔导书了吗！
        {
            menu = {
                {
                    jump = "Story_008",
                    text = "story_101302_007_A"
                },
                {
                    jump = "Story_008",
                    text = "story_101302_007_B"
                },
            }
        },
    },
    Story_008 = {
        -- 没错！吾——
        {
            role = 10013,
            say = "story_101302_008",
            commends = {
                {
                    roleVoice = "storyVoice_10013_16",
                    role = 10013
                }
            }
        },
        -- ……
        {
            role = 10013,
            say = "story_101302_009",
            commends = {
                {
                    roleVoice = "7006",
                    role = 10013
                }
            }
        },
        -- ？小飞鸟？
        -- 怎么愣住了？
        {
            menu = {
                {
                    jump = "Story_011",
                    text = "story_101302_010_A"
                },
                {
                    jump = "Story_011",
                    text = "story_101302_010_B"
                },
            }
        },
    },
    Story_011 = {
        -- 这、这不是……！
        {
            role = 10013,
            say = "story_101302_011",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        -- 《CAT》五周年纪念版！还是赠送挂坠特典的限量典藏版！！
        {
            role = 10013,
            say = "story_101302_012"
        },
        -- 《CAT》？
        -- 是很有名的漫画哦
        {
            menu = {
                {
                    jump = "Story_014",
                    text = "story_101302_013_A"
                },
                {
                    jump = "Story_014",
                    text = "story_101302_013_B"
                },
            }
        },
    },
    Story_014 = {
        -- 超有名的！
        {
            role = 10013,
            say = "story_101302_014",
            commends = {
                {
                    action = "jump",
                    role = 10013,
                    count = 1,
                    time = 0.3
                }
            }
        },
        -- 市面上少见的以猫咪作为主角的漫画，明明是只猫却有超越人类的超能力！
        {
            role = 10013,
            say = "story_101302_015"
        },
        -- 城市出现危险时就会成为帅气出场的英雄，解决后就变回普通猫咪，与JK主人度过平凡日常……
        {
            role = 10013,
            say = "story_101302_016"
        },
        -- 同时存在热血与温馨，因为这样的反差感，以及作者平衡的刻画，可是斩获了不少粉丝呢！
        {
            role = 10013,
            say = "story_101302_017"
        },
        -- 一向喜欢犯困的少女，说起自己喜欢的事物时却精神百倍，眼睛亮晶晶，仿佛在瞬间有了光。
        {
            role = 0,
            say = "story_101302_018"
        },
        -- 小飞鸟……
        -- 真的很喜欢漫画呢
        {
            menu = {
                {
                    jump = "Story_020",
                    text = "story_101302_019_A"
                },
                {
                    jump = "Story_020",
                    text = "story_101302_019_B"
                },
            }
        },
    },
    Story_020 = {
        -- ……嗯。
        {
            role = 10013,
            say = "story_101302_020",
            commends = {
                {
                    roleVoice = "storyVoice_10013_10",
                    role = 10013
                }
            }
        },
        -- 超喜欢。
        {
            role = 10013,
            say = "story_101302_021"
        },
        -- 所以……也希望队长能喜欢。
        {
            role = 10013,
            say = "story_101302_022",
            commends = {
                {
                    roleVoice = "storyVoice_10013_14",
                    role = 10013
                }
            }
        },
        -- 毕竟……
        {
            role = 10013,
            say = "story_101302_023"
        },
        -- 什么？
        -- 没听清，再说一遍？
        {
            menu = {
                {
                    jump = "Story_025",
                    text = "story_101302_024_A"
                },
                {
                    jump = "Story_025",
                    text = "story_101302_024_B"
                },
            }
        },
    },
    Story_025 = {
        -- 没什么！
        {
            role = 10013,
            say = "story_101302_025"
        },
        -- 话说回来，真是不可思议，明明这次还没有开始阅览漫画，心情却不知不觉间已经平静下来。
        {
            role = 10013,
            say = "story_101302_026"
        },
        -- 莫非，这就是魔女与队长之间的奇妙羁绊？
        {
            role = 10013,
            say = "story_101302_027",
            commends = {
                {
                    roleVoice = "storyVoice_10013_13",
                    role = 10013
                }
            }
        },
        -- 我们就是命中注定的伙伴啊！
        -- 心态平稳就好
        {
            menu = {
                {
                    jump = "Story_029",
                    text = "story_101302_028_A"
                },
                {
                    jump = "Story_029",
                    text = "story_101302_028_B"
                },
            }
        },
    },
    Story_029 = {
        -- 嗯！
        {
            role = 10013,
            say = "story_101302_029",
            commends = {
                {
                    roleVoice = "storyVoice_10013_12",
                    role = 10013
                }
            }
        },
        -- 明日，永眠的魔女将于星月交汇间睁开双眼，涌动的魔力将为世界带来喝彩！
        {
            role = 10013,
            say = "story_101302_030"
        },
        -- 敬请期待吧，队长。
        {
            role = 10013,
            say = "story_101302_031",
            commends = {
                {
                    roleVoice = "7004",
                    role = 10013
                }
            }
        },
        -- 加油！
        -- 我很期待哦~
        {
            menu = {
                {
                    jump = "Story_033",
                    text = "story_101302_032_A"
                },
                {
                    jump = "Story_033",
                    text = "story_101302_032_B"
                },
            }
        },
    },
    Story_033 = {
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
