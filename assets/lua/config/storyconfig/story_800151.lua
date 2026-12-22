return {
    -- 场景：万圣节活动主场景
    -- 角色：10002：三宅环奈：role_name_10002

    -- 使用到的其他名称：
    -- story_role_name_800105:记录魔女
    -- story_role_name_800110：记录魔女？
    -- story_role_name_5：三宅环奈？

    -- normal：待机
    -- smile：微笑
    -- however：无奈
    -- angry：生气
    -- shy：害羞
    title = "story_800151_title",
    desc = "story_800151_desc",
    chapter_id = "800151",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        -- 三宅-万圣
        [10002] = {
            role_id = 10002,
            skin_id = 1000206,
            name = "role_name_10002",
            sex = 1,
            scale = {x = 0.93,y = 0.93},
            offset = {x = -120, y = -100}
        },
    },

    -- 剧情开始
    StoryStart = {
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
                    role = 10002,
                    fadePos = "center",
                    state = "smile",
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 本以为你光是对付那几位魔女就已经够头疼了，没想到还有多的糖果可以送给我。
        {
            role = 10002,
            say = "story_800151_001",
            state = "smile",
            sayRoleName = "story_role_name_800105",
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
        -- 谢谢你啦，助手！
        {
            role = 10002,
            say = "story_800151_002",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 记录魔女剥开一颗糖的包装，含进了嘴里，不知为何，忽然如人偶般静止了。
        {
            role = 0,
            say = "story_800151_003",
        },
        -- 选项：你还好吗？
        {
            menu = {
                {
                    text = "story_800151_004",
                    jump = "Story_005"
                }
            }
        }
    },
    Story_005 = {
        -- ……………………
        {
            role = 10002,
            say = "story_800151_005",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- ……！
        {
            role = 10002,
            say = "story_800151_006",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 她没有出声，而是又剥了一颗糖，递到你的嘴边。
        {
            role = 10002,
            say = "story_800151_007",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 嗯嗯！！
        {
            role = 10002,
            say = "story_800151_008",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 选项A：吃下
        -- 选项B：拒绝
        {
            menu = {
                {
                    text = "story_800151_009_1_1",
                    jump = "Story_009_1"
                },
                {
                    text = "story_800151_009_2_1",
                    jump = "Story_009_2"
                }
            }
        }
    },
    Story_009_1 = {
        -- 一瞬间，令人神经麻痹的酸涩感如同冰冷的火焰冲向你的大脑和脊椎。
        {
            role = 0,
            say = "story_800151_009_1_2",
            commends = {
                {
                    cameraShake = true,
                    count = 10,
                    time = 0.3
                }
            }
        },
        -- 在模糊的泪水中，你从记录魔女的脸上看见了与自己相同的表情……
        {
            role = 0,
            say = "story_800151_009_1_3"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadePos = 0.3,
                    role = 10002
                },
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
    },
    Story_009_2 = {
        -- ！！
        {
            role = 10002,
            say = "story_800151_009_2_2",
            state = "angry",
            sayRoleName = "story_role_name_800105"
        },
        -- 记录魔女对你做了个鬼脸，接着以奇怪的表情将糖果吞了下去。
        {
            role = 0,
            say = "story_800151_009_2_3",
            commends = {
                {
                    action = "shake",
                    role = 10002,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 你暗自庆幸自己并未接受那颗诡异的糖果。
        {
            role = 0,
            say = "story_800151_009_2_4"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadePos = 0.3,
                    role = 10002
                },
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