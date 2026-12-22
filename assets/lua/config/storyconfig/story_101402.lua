return {
    title = "role_story_title_2",
    desc = "story_101402_desc",
    chapter_id = "101402",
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
        -- 原道雪
        [10014] = {
            role_id = 10014,
            name = "role_name_10014",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -60, y = -35 }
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
                    scene = "bg_haunted_house",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        -- 游乐园的鬼屋入口处，与原道雪站在等候区，四目相对，相顾无言。
        {
            role = 0,
            say = "story_101402_001",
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
                    bgm = "bgm_activity_room",
                    time = 2.0,
                    gradully = true,
                    autoPlay = true
                },
                {
                    role = 10014,
                    fadeIn = 1,
                    fadePos = "center"

                },
                {
                    delay = 1.5
                },
            }
        },
        -- ……
        {
            role = 10014,
            say = "story_101402_002"
        },
        -- ……
        {
            menu = {
                {
                    jump = "Story_004",
                    text = "story_101402_003"
                },
            }
        },
    },
    Story_004 = {
        -- ……（咽口水）
        {
            role = 10014,
            say = "story_101402_004"
        },
        -- 所以……
        -- 其实道雪你……
        {
            menu = {
                {
                    jump = "Story_006",
                    text = "story_101402_005_A"
                },
                {
                    jump = "Story_006",
                    text = "story_101402_005_B"
                },
            }
        },
    },
    Story_006 = {
        -- ……！
        {
            role = 10014,
            say = "story_101402_006",
            commends = {
                {
                    action = "shake",
                    role = 10014,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 是的，如队长所见……
        {
            role = 10014,
            say = "story_101402_007",
            bubble = "shy",
            commends = {
                {
                    soundEffect = "se_bubble_shy"
                }
            }
        },
        -- 我怕鬼。
        {
            role = 10014,
            say = "story_101402_008"
        },
        -- 还真是意外……
        -- 道雪居然有这样的弱点
        {
            menu = {
                {
                    jump = "Story_010",
                    text = "story_101402_009_A"
                },
                {
                    jump = "Story_010",
                    text = "story_101402_009_B"
                },
            }
        },
    },
    Story_010 = {
        -- 但、但这也是无可厚非的吧！
        {
            role = 10014,
            say = "story_101402_010",
            commends = {
                {
                    roleVoice = "storyVoice_10014_8",
                    role = 10014
                }
            }
        },
        -- 我的刀刃可斩一切有形之物，不惧任何人或挑战。
        {
            role = 10014,
            say = "story_101402_011"
        },
        -- 可是鬼那种东西……
        {
            role = 10014,
            say = "story_101402_012"
        },
        -- 无形无质，免疫剑斩，我确实不知道该怎么应对才好……
        {
            role = 10014,
            say = "story_101402_013",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        -- 要不然就别玩鬼屋了……
        -- 也不是什么没干过的事都要体验一遍的
        {
            menu = {
                {
                    jump = "Story_015",
                    text = "story_101402_014_A"
                },
                {
                    jump = "Story_015",
                    text = "story_101402_014_B"
                },
            }
        },
    },
    Story_015 = {
        -- 不行。
        {
            role = 10014,
            say = "story_101402_015"
        },
        -- 超越自我，迎难而上，这是队长告诉我的信念。
        {
            role = 10014,
            say = "story_101402_016"
        },
        -- 所以，就算是曾经恐惧之物，我也不会后退的！
        {
            role = 10014,
            say = "story_101402_017"
        },
        -- 突破鬼屋，就在此时！此刻！
        {
            role = 10014,
            say = "story_101402_018",
            commends = {
                {
                    action = "jump",
                    role = 10014,
                    time = 0.3,
                    count = 1
                }
            }
        },
        -- 这么有干劲的吗
        -- 信念感太强了！
        {
            menu = {
                {
                    jump = "Story_020",
                    text = "story_101402_019_A"
                },
                {
                    jump = "Story_020",
                    text = "story_101402_019_B"
                },
            }
        },
    },
    Story_020 = {
        -- 来吧，队长！
        {
            role = 10014,
            say = "story_101402_020",
            bubble = "say",
            commends = {
                {
                    soundEffect = "se_bubble_say"
                }
            }
        },
        -- 要上了——！
        {
            role = 10014,
            say = "story_101402_021"
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 10014,
                    time = 0.7
                },
                {
                    fadeOut = 0.7,
                    role = 10014
                },
                {
                    delay = 1
                }
            }
        },
        -- 原道雪转眼消失在了入口处。
        {
            role = 0,
            say = "story_101402_022"
        },
        -- 既然如此，我也进去——
        {
            menu = {
                {
                    jump = "Story_024",
                    text = "story_101402_023"
                },
            }
        },
    },
    Story_024 = {
        -- 呀啊啊啊啊啊啊！！！！
        {
            role = 10014,
            say = "story_101402_024",
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 这不是毫不意外地被吓到破音了吗！
        -- 撑住啊！我这就来！！
        {
            menu = {
                {
                    jump = "Story_026",
                    text = "story_101402_025_A"
                },
                {
                    jump = "Story_026",
                    text = "story_101402_025_B"
                },
            }
        },
    },
    Story_026 = {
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
