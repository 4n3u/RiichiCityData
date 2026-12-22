return {
    -- 场景：万圣节活动主场景
    -- 角色：10021：小仓奏：role_name_10021

    -- 使用到的其他名称：
    -- story_role_name_800101:虚荣魔女
    -- story_role_name_1：小仓奏？

    -- normal：待机
    -- smile：微笑
    -- however：无奈
    -- angry：生气
    -- shy：害羞
    title = "story_800114_title",
    desc = "story_800114_desc",
    chapter_id = "800114",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        -- 小仓奏万圣
        [10021] = {
            role_id = 10021,
            skin_id = 1002103,
            name = "role_name_10021",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -30, y = -30}
        },
    },

    -- 剧情开始
    StoryStart = {
        -- 为什么……人类不能只生存于虚拟空间呢？
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_halloween",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "center",
                    state = "however"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10021,
            say = "story_800114_001",
            state = "however",
            sayRoleName = "story_role_name_800101",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "bgm_halloween",
                    time = 2
                }
            }
        },
        -- 选项：虚拟空间
        {
            menu = {
                {
                    text = "story_800114_002",
                    jump = "Story_003"
                }
            }
        }
    },
    Story_003 = {
        -- 你知道吗——在未来的世界里，大家都能将自己的意识上传到虚拟空间中。
        {
            role = 10021,
            say = "story_800114_003",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 通过神经模拟系统，营造出与真实世界完全一致的体验。
        {
            role = 10021,
            say = "story_800114_004",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 在那里可以轻易享受到现实中难以体验到的东西，成为任何你想要成为的人。
        {
            role = 10021,
            say = "story_800114_005",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 可以说，虚拟空间就是那个时代最伟大的发明！简直就是伊甸园！
        {
            role = 10021,
            say = "story_800114_006",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 选项：听起来很棒！
        {
            menu = {
                {
                    text = "story_800114_007",
                    jump = "Story_008"
                }
            }
        }
    },
    Story_008 = {
        -- 对吧对吧！就连我这样的人，也能凭借一套超可爱的建模，在那里成为一名虚拟偶像！
        {
            role = 10021,
            say = "story_800114_008",
            state = "smile",
            sayRoleName = "story_role_name_800101",
            commends = {
                {
                    action = "shake",
                    role = 10021,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 虽然现实中的我毫不起眼，不被人关注，也不为人所爱……
        {
            role = 10021,
            say = "story_800114_009",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 但只要进入了虚拟空间，我就是大家的小天使奏炭！
        {
            role = 10021,
            say = "story_800114_010",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 不被出生时的偶然命运所束缚，由自己定义什么是完美与可爱，
        {
            role = 10021,
            say = "story_800114_011",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 给大家带去温暖的同时，享受着被爱的感觉！
        {
            role = 10021,
            say = "story_800114_012",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 那是我在现实中，绝对体会不到的幸福！
        {
            role = 10021,
            say = "story_800114_013",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        {
            menu = {
                {
                    text = "story_800114_014",
                    jump = "Story_015"
                }
            }
        }
    },
    Story_015 = {
        -- 你问……为什么……？
        {
            role = 10021,
            say = "story_800114_015",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 每一次，在大家温暖的告别弹幕中断开连接，回到现实世界时……
        {
            role = 10021,
            say = "story_800114_016",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 看着冰冷的墙壁，空无一人的房屋，安静得好像风都消失了一样的空气……
        {
            role = 10021,
            say = "story_800114_017",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 我都会不由自主地想：像我这样的人，怎么可能是那个小天使奏炭……
        {
            role = 10021,
            say = "story_800114_018",
            state = "however",
            sayRoleName = "story_role_name_800101",
            commends = {
                {
                    action = "shake",
                    role = 10021,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 越来越不想面对现实和现实中的自己，想要将更多的时间投入到虚拟空间中。
        {
            role = 10021,
            say = "story_800114_019",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 用网上查到的教程将神经模拟系统调节到警戒值以上，关掉生理监控系统，
        {
            role = 10021,
            say = "story_800114_020",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 把现实中的房门紧紧锁上，保证不会被任何事情打扰……
        {
            role = 10021,
            say = "story_800114_021",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 然后，在一次长达七十二小时的直播后，小天使奏炭……
        {
            role = 10021,
            say = "story_800114_022",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 黑屏
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    scene = "black",
                    transition = "black",
                    time = 1
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1
                },
                {
                    setSayDialog = "NarrationSayDialog"
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 永远地消失在了虚拟空间中，并且……
        {
            role = 10021,
            say = "story_800114_023",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 再也不会回到现实。
        {
            role = 10021,
            say = "story_800114_024",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    scene = "",
                    transition = "black",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        }
    }
}
