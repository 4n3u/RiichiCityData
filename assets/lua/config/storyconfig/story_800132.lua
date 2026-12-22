return {
    -- 场景：万圣节活动主场景
    -- 角色：10007：五月女百合香：role_name_10007

    -- 使用到的其他名称：
    -- story_role_name_800103:狂热魔女
    -- story_role_name_800108：狂热魔女？
    -- story_role_name_3：五月女百合香？

    -- normal：待机
    -- doubt：疑惑
    -- smile：微笑
    -- conscientious：认真
    -- amazed：惊讶
    -- however：无奈
    -- angry：生气
    -- shy：害羞
    -- sad：悲伤
    title = "story_800132_title",
    desc = "story_800132_desc",
    chapter_id = "800132",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        -- 百合香万圣
        [10007] = {
            role_id = 10007,
            skin_id = 1000703,
            name = "role_name_10007",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -100, y = -55}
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
                    role = 10007,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 那个，你，为什么……
        {
            role = 10007,
            say = "story_800132_001",
            -- state = "doubt",
            sayRoleName = "story_role_name_800103",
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
        -- 要躺在这里呢？
        {
            role = 10007,
            say = "story_800132_002",
            -- state = "doubt",
            sayRoleName = "story_role_name_800103"
        },
        -- 选项：让我休息一会儿……
        {
            menu = {
                {
                    text = "story_800132_003",
                    jump = "Story_004"
                }
            }
        }
    },
    Story_004 = {
        -- 不行哦！这种消极的行为是不会产生任何意义的！
        {
            role = 10007,
            say = "story_800132_004",
            -- state = "angry",
            sayRoleName = "story_role_name_800103"
        },
        -- 学院里的哲学教授讲过，生物天生有趋于懒惰的倾向。
        {
            role = 10007,
            say = "story_800132_005",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800103"
        },
        -- 每当悲伤、困难或者痛苦的时候，无论人还是动物，都总会本能地想着逃避。
        {
            role = 10007,
            say = "story_800132_006",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800103"
        },
        -- 但这其实是错误的！这种本能只会使我们变得消沉，失去力量！
        {
            role = 10007,
            say = "story_800132_007",
            -- state = "angry",
            sayRoleName = "story_role_name_800103"
        },
        -- 因此，我们必须要战胜自己的天性，勇敢地去面对那些问题！
        {
            role = 10007,
            say = "story_800132_008",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800103"
        },
        -- 而艺术，尤其是舞蹈，就是我们最好的武器！
        {
            role = 10007,
            say = "story_800132_009",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 所以……
        {
            role = 10007,
            say = "story_800132_010",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 一股无形的力量，宛如操纵人偶般将你从地上拉了起来。
        {
            role = 0,
            say = "story_800132_011",
            commends = {
                {
                    cameraShake = true,
                    count = 10,
                    time = 0.3
                }
            }
        },
        -- 魔女微笑着靠近你，将纤细的手臂穿过你的腋下，揽住你近乎瘫软的身躯。
        {
            role = 0,
            say = "story_800132_012",
        },
        -- 让我们继续舞蹈，直至人生的终结吧。
        {
            role = 10007,
            say = "story_800132_013",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadePos = 0.3,
                    role = 10007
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