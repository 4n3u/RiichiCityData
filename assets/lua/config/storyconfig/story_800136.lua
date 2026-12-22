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
    title = "story_800136_title",
    desc = "story_800136_desc",
    chapter_id = "800136",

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
        -- 你來啦，今天的目標是練習一千遍《天鵝湖》。
        {
            role = 10007,
            say = "story_800136_001",
            -- state = "smile",
            sayRoleName = "story_role_name_800108",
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
        -- 准备好了吗，队长？
        {
            role = 10007,
            say = "story_800136_002",
            -- state = "smile",
            sayRoleName = "story_role_name_800108"
        },
        -- 已经暴露了哦
        {
            menu = {
                {
                    text = "story_800136_003",
                    jump = "Story_004"
                }
            }
        }
    },
    Story_004 = {
        -- 哎呀！不小心将熟悉的称呼叫出口了~
        {
            role = 10007,
            say = "story_800136_004",
            sayRoleName = "role_name_10007"
            -- state = "smile",
        },
        -- 既然被队长识破了，那今天就轻松地坐下来，听我演奏这首曲子好了。
        {
            role = 10007,
            say = "story_800136_005",
            sayRoleName = "role_name_10007"
            -- state = "smile",
        },
        -- 百合香在她熟悉的那架钢琴旁坐下，手指在空中略微停顿后，落到了交错的黑白琴键上。
        {
            role = 0,
            say = "story_800136_006"
        },
        -- 如水般的音符从她的指尖涌出，在空气中荡漾，带着一丝忧郁的意味。
        {
            role = 0,
            say = "story_800136_007"
        },
        -- 那个人，很可笑吧？
        {
            role = 10007,
            say = "story_800136_008",
            sayRoleName = "role_name_10007"
            -- state = "smile",
        },
        -- 明明什么也不懂，一心沉浸在自己的世界中，只顾着将自己的意愿强加给他人……
        {
            role = 10007,
            say = "story_800136_009",
            sayRoleName = "role_name_10007"
            -- state = "smile",
        },
        -- 可是，我却能理解她——一个眼中除了舞蹈，再无其他的痴人。
        {
            role = 10007,
            say = "story_800136_010",
            sayRoleName = "role_name_10007"
            -- state = "conscientious",
        },
        -- 那个人，希望通过自己所热爱的事物，表达对生活的全部看法……
        {
            role = 10007,
            say = "story_800136_011",
            sayRoleName = "role_name_10007"
            -- state = "conscientious",
        },
        -- 将所有的希望与祝福，通过它传达给整个世界。
        {
            role = 10007,
            say = "story_800136_012",
            sayRoleName = "role_name_10007"
            -- state = "conscientious",
        },
        -- 多么纯粹，又多么丑陋。
        {
            role = 10007,
            say = "story_800136_013",
            sayRoleName = "role_name_10007"
            -- state = "sad",
        },
        -- 我们是不是，也沉沦在这样的自我满足中呢？
        {
            role = 10007,
            say = "story_800136_014",
            sayRoleName = "role_name_10007"
            -- state = "sad",
        },
        -- 百合香的话语仿佛融入了这深邃的钢琴声中，成为了其中的曲折间奏。
        {
            role = 0,
            say = "story_800136_015"
        },
        -- 幸运的是，狂热魔女的危机被顺利解决，祝愿她的灵魂能从此获得安宁。
        {
            role = 0,
            say = "story_800136_016"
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