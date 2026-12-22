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
    title = "story_800133_title",
    desc = "story_800133_desc",
    chapter_id = "800133",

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
        -- 我要怎样才能将舞蹈之美，传递给更多人呢？
        {
            role = 10007,
            say = "story_800133_001",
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
        -- 在这个世界上，还有好多好多不幸的人，因为不懂舞蹈、不懂艺术，
        {
            role = 10007,
            say = "story_800133_002",
            -- state = "however",
            sayRoleName = "story_role_name_800103"
        },
        -- 而活在悲伤、难过与痛苦之中。
        {
            role = 10007,
            say = "story_800133_003",
            -- state = "sad",
            sayRoleName = "story_role_name_800103"
        },
        -- 我想要拯救他们！用舞蹈，来让这个世界变得幸福！
        {
            role = 10007,
            say = "story_800133_004",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800103"
        },
        -- 只要所有人都学会了舞蹈，都理解了如何去欣赏舞蹈的美……
        {
            role = 10007,
            say = "story_800133_005",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 就再也不会有人露出难过的表情了！
        {
            role = 10007,
            say = "story_800133_006",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 选项：……
        {
            menu = {
                {
                    text = "story_800133_007",
                    jump = "Story_008"
                }
            }
        }
    },
    Story_008 = {
        -- 咦……？
        {
            role = 10007,
            say = "story_800133_008",
            -- state = "amazed",
            sayRoleName = "story_role_name_800103"
        },
        -- 为什么，明明你跳得那么好，却还是有些不开心呢？
        {
            role = 10007,
            say = "story_800133_009",
            -- state = "doubt",
            sayRoleName = "story_role_name_800103"
        },
        -- 是因为程度还不够么……看来有必要将更加高深的理论教给你呢！
        {
            role = 10007,
            say = "story_800133_010",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800103",
            commends = {
                {
                    action = "shake",
                    role = 10007,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 选项：是因为快累死了……
        {
            menu = {
                {
                    text = "story_800133_011",
                    jump = "Story_012"
                }
            }
        }
    },
    Story_012 = {
        -- 累？……哎？
        {
            role = 10007,
            say = "story_800133_012",
            -- state = "amazed",
            sayRoleName = "story_role_name_800103"
        },
        -- 跳舞太剧烈的话……好像确实会觉得累来着。
        {
            role = 10007,
            say = "story_800133_013",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800103"
        },
        -- 抱歉，不知道为什么，我忘了这件事。
        {
            role = 10007,
            say = "story_800133_014",
            -- state = "shy",
            sayRoleName = "story_role_name_800103"
        },
        -- 那么，大家，休息一会儿吧！
        {
            role = 10007,
            say = "story_800133_015",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 选项：终于……
        {
            menu = {
                {
                    text = "story_800133_016",
                    jump = "Story_017"
                }
            }
        }
    },
    Story_017 = {
        -- todo：断句
        -- 十分钟后，让我们再接着起舞吧~
        {
            role = 10007,
            say = "story_800133_017",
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