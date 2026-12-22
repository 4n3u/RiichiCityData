return {
    title = "role_story_title_1",
    desc = "story_100701_desc",
    chapter_id = "100701",
    lock = "starlink_story_unlock_1",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- '五月女百合香'
        [10007] = {
            role_id = 10007,
            name = "role_name_10007",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -80, y = -50}
        },
    },
    StoryStart = {
        {
            commends = {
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
                    scene = "bg_cafe",
                    transition = "blur",
                    time = 2,
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        -- 看着时间，来到了与百合香约定的咖啡厅。
        {
            role = 0,
            say = "story_100701_001",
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
                    fadeIn = 0.5,
                    role = 10007,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 队长，在这边哦。
        {
            role = 10007,
            say = "story_100701_002"
        },
        -- 非常感谢队长能来会面……
        {
            role = 10007,
            say = "story_100701_003"
        },
        -- 不用这么客气
        -- 只是普通的出来玩
        {
            menu = {
                {
                    jump = "Story_005",
                    text = "story_100701_004_A"
                },
                {
                    jump = "Story_005",
                    text = "story_100701_004_B"
                },
            }
        },
    },
    Story_005 = {
        -- 啊……
        {
            role = 10007,
            say = "story_100701_005"
        },
        -- 是的，队长！
        {
            role = 10007,
            say = "story_100701_006"
        },
        -- 以前，因为眼睛的缘故，除了打麻雀，我很少与外人接触，尤其是……嗯，亲密关系……
        {
            role = 10007,
            say = "story_100701_007"
        },
        -- 所以，如果我哪里做的不够妥当，还请队长一定要告诉我。
        {
            role = 10007,
            say = "story_100701_008"
        },
        -- 百合香做自己就很好
        -- 不用拘谨太多
        {
            menu = {
                {
                    jump = "Story_010",
                    text = "story_100701_009_A"
                },
                {
                    jump = "Story_010",
                    text = "story_100701_009_B"
                },
            }
        },
    },
    Story_010 = {
        -- 谢谢队长！
        {
            role = 10007,
            say = "story_100701_010",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        -- 其实，这次约队长出来，是对新曲子有些不太成熟的想法，想问问队长的建议。
        {
            role = 10007,
            say = "story_100701_011"
        },
        -- 队长知道音乐对我来说意味着什么吗？
        {
            role = 10007,
            say = "story_100701_012"
        },
        -- 在我还看不见的时候，音乐就是我唯一的色彩。
        {
            role = 10007,
            say = "story_100701_013"
        },
        -- 它让我“看见”颜色，同时，也传达我的颜色给大家……
        {
            role = 10007,
            say = "story_100701_014"
        },
        -- 那时候，我的音乐是绚烂多变的，充满幻想的风景。
        {
            role = 10007,
            say = "story_100701_015"
        },
        -- 但是，在真正看见了那么多色彩之后，我有了新的想法，我觉得自己的音乐能传达更多东西。
        {
            role = 10007,
            say = "story_100701_016",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        -- 这就是我上次和队长说的“灵感”，但是实际动手做之后，我却发现这和想象的不一样。
        {
            role = 10007,
            say = "story_100701_017"
        },
        -- 描绘现实固有色彩的音乐，与我内心梦幻的风景，他们似乎并不是相等的。
        {
            role = 10007,
            say = "story_100701_018"
        },
        -- 他们不止一次在创作中冲突，甚至完全相反，我不知道这样的描绘该怎样选择……
        {
            role = 10007,
            say = "story_100701_019"
        },
        -- 音乐是百合香心灵的乐章
        -- 基于现实色彩的乐章也同样是百合香的色彩
        {
            menu = {
                {
                    jump = "Story_020_A",
                    text = "story_100701_020_A"
                },
                {
                    jump = "Story_020_B",
                    text = "story_100701_020_B"
                },
            }
        },
    },
    Story_020_A = {
        -- 我的心灵……
        {
            role = 10007,
            say = "story_100701_020_A_1"
        },
        {
            jump = "Story_021"
        },
    },
    Story_020_B = {
        -- 我的色彩……
        {
            role = 10007,
            say = "story_100701_020_B_1"
        },
        {
            jump = "Story_021"
        },
    },
    Story_021 = {
        -- 所以只要是百合香自己的感动
        -- 那就一定没问题！
        {
            menu = {
                {
                    jump = "Story_022",
                    text = "story_100701_021_A"
                },
                {
                    jump = "Story_022",
                    text = "story_100701_021_B"
                },
            }
        },
    },
    Story_022 = {
        -- 我自己的……！
        {
            role = 10007,
            say = "story_100701_022"
        },
        -- 我明白了，队长！
        {
            role = 10007,
            say = "story_100701_023"
        },
        -- 太感谢你了，我会再试试看的！
        {
            role = 10007,
            say = "story_100701_024",
            bubble = "kirakira",
            commends = {
                {
                    soundEffect = "se_bubble_kirakira"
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
