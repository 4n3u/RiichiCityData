return {
    title = "role_story_title_2",
    desc = "story_100702_desc",
    chapter_id = "100702",
    lock = "starlink_story_unlock_2",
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
                    scene = "bg_field",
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
        -- 乘坐交通工具，来到了约定的郊外地点。
        {
            role = 0,
            say = "story_100702_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        -- 天和市还有这种地方？
        -- 真壮观……
        {
            menu = {
                {
                    jump = "Story_003",
                    text = "story_100702_002_A"
                },
                {
                    jump = "Story_003",
                    text = "story_100702_002_B"
                },
            }
        },
    },
    Story_003 = {
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 10007,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 很美吧，队长？
        {
            role = 10007,
            say = "story_100702_003",
        },
        -- 在SNS看到了有关这片田野的分享，就想着无论如何都要来一次看看。
        {
            role = 10007,
            say = "story_100702_004"
        },
        -- 到了这里才发现，真实的色彩比照片上更美……
        {
            role = 10007,
            say = "story_100702_005"
        },
        -- 这样的色彩，如果仅凭我的想象，恐怕一辈子都无法勾勒吧。
        {
            role = 10007,
            say = "story_100702_006"
        },
        -- 听你的描述
        -- 之前苦恼的问题解决了？
        {
            menu = {
                {
                    jump = "Story_008",
                    text = "story_100702_007_A"
                },
                {
                    jump = "Story_008",
                    text = "story_100702_007_B"
                },
            }
        },
    },
    Story_008 = {
        -- 嗯！
        {
            role = 10007,
            say = "story_100702_008",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
            
        },
        -- 现实的色彩，想象的色彩，就像队长说的那样，都是我所“看见”的。
        {
            role = 10007,
            say = "story_100702_009"
        },
        -- 描绘它们，其实并无不同，它们或许会有矛盾，或许难以取舍……但最终殊途同归。
        {
            role = 10007,
            say = "story_100702_010"
        },
        -- 取舍，调和，最终全部融入音乐……嗯，这就是音乐！
        {
            role = 10007,
            say = "story_100702_011"
        },
        -- 理解了这些，我相信我一定能创作出最棒的曲子的！
        {
            role = 10007,
            say = "story_100702_012"
        },
        -- 我也相信！
        -- 百合香的音乐就是最棒的！
        {
            menu = {
                {
                    jump = "Story_014",
                    text = "story_100702_013_A"
                },
                {
                    jump = "Story_014",
                    text = "story_100702_013_B"
                },
            }
        },
    },
    Story_014 = {
        -- 谢谢你，队长！
        {
            role = 10007,
            say = "story_100702_014",
            bubble = "kirakira",
            commends = {
                {
                    soundEffect = "se_bubble_kirakira"
                }
            }
        },
        -- 我的音乐，也有一份是队长的功劳呢！
        {
            role = 10007,
            say = "story_100702_015"
        },
        -- 所以，队长……
        {
            role = 10007,
            say = "story_100702_016"
        },
        -- 等我的曲子创作出来的那一天，你能来做我的听众吗？
        {
            role = 10007,
            say = "story_100702_017"
        },
        -- 我的……第一位听众。
        {
            role = 10007,
            say = "story_100702_018"
        },
        -- 当然可以
        -- 我的荣幸
        {
            menu = {
                {
                    jump = "Story_020",
                    text = "story_100702_019_A"
                },
                {
                    jump = "Story_020",
                    text = "story_100702_019_B"
                },
            }
        },
    },
    Story_020 = {
        -- 太好了！
        {
            role = 10007,
            say = "story_100702_020",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        -- 队长，我真的很开心！
        {
            role = 10007,
            say = "story_100702_021"
        },
        -- 我会创作完成的，哪怕是……为了不辜负队长的期待。
        {
            role = 10007,
            say = "story_100702_022"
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
