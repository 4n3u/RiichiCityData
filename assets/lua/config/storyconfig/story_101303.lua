return {
    title = "role_story_title_3",
    desc = "story_101303_desc",
    chapter_id = "101303",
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
        -- '白羽飞鸟'
        [10013] = {
            role_id = 10013,
            skin_id = 1001301,
            name = "role_name_10013",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -125, y = -90 }
        },
        -- '白羽飞鸟'
        [1001301] = {
            role_id = 10013,
            skin_id = 1001301,
            name = "role_name_10013",
            sex = 1,
            scale = { x = 1.5, y = 1.5 },
            offset = { x = -125, y = -200 }
        },
        -- '观众A'
        -- '观众B'
        [30001] = {
            role_id = 30004,
            name = "story_role_name_12",
            sex = 2,
            custom = "npc_30004"
        },
        [30002] = {
            role_id = 0,
            model = 0,
            name = "story_role_name_13",
            sex = 1,
            custom = "npc_30002"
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
                    scene = "bg_comic_convention",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        -- 漫展现场，人声鼎沸，到处是穿着奇怪cos装扮的人，爱好者们在现场自由交流着自己的爱好。
        {
            role = 0,
            say = "story_101303_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
                {
                    bgm = "amb_noisyVoices",
                    time = 2
                },
                {
                    bgm = "bgm_music_room",
                    time = 2.0,
                    gradully = true,
                    autoPlay = true
                },
            }
        },
        -- 真糟糕……
        -- 排队太久，演出已经开始了！
        {
            menu = {
                {
                    jump = "Story_003",
                    text = "story_101303_002_A"
                },
                {
                    jump = "Story_003",
                    text = "story_101303_002_B"
                },
            }
        },
    },
    Story_003 = {
        -- 原本就是大型漫展，加上宣布了高人气coser白羽氏要出演舞台剧，参与者差点挤爆场馆。
        {
            role = 0,
            say = "story_101303_003"
        },
        -- 内心隐约担忧着舞台剧是否已经结束，我加快了脚步。
        {
            role = 0,
            say = "story_101303_004"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 2
                },
                {
                    delay = 4
                }
            }
        },
        -- C-3展馆舞台……
        -- 就是这里！
        {
            menu = {
                {
                    jump = "Story_006",
                    text = "story_101303_005_A"
                },
                {
                    jump = "Story_006",
                    text = "story_101303_005_B"
                },
            }
        },
    },
    Story_006 = {
        -- 巨大的舞台在场馆中搭建着，书架与雕花窗户形成了神秘华丽的氛围造景。
        {
            role = 0,
            say = "story_101303_006"
        },
        {
            commends = {
                {
                    scene = "cg_1013_1",
                    transition = "blur",
                    time = 0
                },
                {
                    shot = {
                        {
                            path = {72},
                            type = "curve",
                            time = 0,
                            focal = 1.5
                        },
                    }
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            time = 1,
                            focal = 1.5
                        },
                    }
                },
                {
                    delay = 1.3
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            time = 1,
                            focal = 1
                        },
                    }
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 少女穿着华丽的cos服，站在舞台正中央，与其他演员进行着演出。
        {
            role = 0,
            say = "story_101303_007"
        },
        -- “第三封印已解除！黑狼呦，迈向你既定的命运吧！”
        {
            role = 10013,
            say = "story_101303_008",
        },
        -- “吾将予你圣剑，予你星光，予你祝福！”
        {
            role = 10013,
            say = "story_101303_009"
        },
        -- “终结那寂灭的预言吧！”
        {
            role = 10013,
            say = "story_101303_010"
        },
        -- 少女完全沉浸在舞台剧的演出中，将全部的感情与热爱投入，仿佛真的身处想象中的第二世界。
        {
            role = 0,
            say = "story_101303_011"
        },
        -- 唔哦哦哦！卡丝缇娜的演出太有感觉了！
        {
            role = 30001,
            say = "story_101303_012"
        },
        -- 没想到白羽氏除了静态的cos照，连舞台剧演出都这么得心应手！
        {
            role = 30002,
            say = "story_101303_013"
        },
        -- 周围的观众兴奋地讨论着，用手机拍摄现场，沉浸在飞鸟精妙的表演中。
        {
            role = 0,
            say = "story_101303_014"
        },
        -- 现场的气氛火热，仿佛所有的光都被舞台上精彩的表演吸过去了。
        {
            role = 0,
            say = "story_101303_015"
        },
        -- 看来不用担心了
        -- 是相当成功的演出呢！
        {
            menu = {
                {
                    jump = "Story_017",
                    text = "story_101303_016_A"
                },
                {
                    jump = "Story_017",
                    text = "story_101303_016_B"
                },
            }
        },
    },
    Story_017 = {
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 2,
                    layer = "forward"
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_comic_convention",
                    time = 0,
                    transition = "blur"
                },
                {
                    fadeOut = 0,
                    role = 10013
                },
                {
                    delay = 1
                }
            }
        },
        -- 舞台剧很快结束了。
        {
            role = 0,
            say = "story_101303_017"
        },
        -- 舞台上的布景被撤下，下一个节目上台演出，飞鸟在后台等候着。
        {
            role = 0,
            say = "story_101303_018"
        },
        {
            commends = {
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 0,
                    fadePos = "center_down",
                    role = 1001301
                },
                {
                    move = "center",
                    role = 1001301,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 吾之伙伴啊，看到刚才的演出了吗？
        {
            role = 1001301,
            say = "story_101303_019",
            commends = {
                {
                    roleVoice = "6009",
                    role = 1001301
                }
            }
        },
        -- 当然看到了
        -- 小飞鸟真棒！
        {
            menu = {
                {
                    jump = "Story_021",
                    text = "story_101303_020_A"
                },
                {
                    jump = "Story_021",
                    text = "story_101303_020_B"
                },
            }
        },
    },
    Story_021 = {
        -- 魔女的魔法，加上伙伴的支援，其创造的奇迹连星光都能超越！
        {
            role = 1001301,
            say = "story_101303_021"
        },
        -- 队长的信念，在那时传递给了我，这正是羁绊的力量……我与队长之间的力量。
        {
            role = 1001301,
            say = "story_101303_022"
        },
        -- 队长知道吗？原著中，不老魔女卡丝缇娜有一个重要的人。
        {
            role = 1001301,
            say = "story_101303_023"
        },
        -- 初代黑狼救主斯坦利……正是这个人支撑着她活过千年的岁月，并且为主角带来救世的关键。
        {
            role = 1001301,
            say = "story_101303_024"
        },
        -- 我想……队长大概也是这样的人吧。
        {
            role = 1001301,
            say = "story_101303_025",
            commends = {
                {
                    roleVoice = "storyVoice_10013_14",
                    role = 10013
                }
            }
        },
        -- 就像守望千年的不老魔女一样，永眠的魔女白羽飞鸟，如今也有了最重要的人。
        {
            role = 1001301,
            say = "story_101303_026"
        },
        -- 小飞鸟……
        {
            menu = {
                {
                    jump = "Story_028",
                    text = "story_101303_027"
                },
            }
        },
    },
    Story_028 = {
        -- 要与我缔结契约吗？队长。
        {
            role = 1001301,
            say = "story_101303_028",
            commends = {
                {
                    roleVoice = "storyVoice_10013_15",
                    role = 10013
                }
            }
        },
        -- 与永眠魔女缔结永恒的契约……和卡丝缇娜一样。我们的羁绊，千年、万年，都不会改变。
        {
            role = 1001301,
            say = "story_101303_029"
        },
        -- 要……试试看吗？
        {
            role = 1001301,
            say = "story_101303_030",
            commends = {
                {
                    roleVoice = "storyVoice_10013_13",
                    role = 10013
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
