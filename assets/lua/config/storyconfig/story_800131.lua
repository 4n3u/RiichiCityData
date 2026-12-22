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
    title = "story_800131_title",
    desc = "story_800131_desc",
    chapter_id = "800131",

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
        -- 你也想要起舞吗？
        {
            role = 10007,
            say = "story_800131_001",
            -- state = "smile",
            sayRoleName = "story_role_name_3",
            commends = {
                {
                    bgm = "bgm_halloween",
                    time = 2
                },
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        -- 选项：哈？
        {
            menu = {
                {
                    text = "story_800131_002",
                    jump = "Story_003"
                }
            }
        }
    },
    Story_003 = {
        -- 欢迎来到“黎明前舞会”！
        {
            role = 10007,
            say = "story_800131_003",
            -- state = "smile",
            sayRoleName = "story_role_name_3"
        },
        -- 你听，这萦绕在耳边的动人乐曲。
        {
            role = 10007,
            say = "story_800131_004",
            -- state = "smile",
            sayRoleName = "story_role_name_3",
        },
        -- 随着它，伸展你的双臂，扭动你的躯体，旋转你的脚步……
        {
            role = 10007,
            say = "story_800131_005",
            -- state = "smile",
            sayRoleName = "story_role_name_3",
        },
        -- 让艺术之美浸入你的心灵，让欢乐的灵魂在肉体中燃烧！
        {
            role = 10007,
            say = "story_800131_006",
            -- state = "smile",
            sayRoleName = "story_role_name_3",
        },
        -- 在黎明到来之前，尽情舞蹈吧！
        {
            role = 10007,
            say = "story_800131_007",
            -- state = "smile",
            sayRoleName = "story_role_name_3"
        },
        -- 尽管你并不想起舞，却被一股奇异的力量控制着，不由自主地迈起了脚步。
        {
            role = 0,
            say = "story_800131_008",
            commends = {
                {
                    cameraShake = true,
                    count = 10,
                    time = 0.5
                }
            }
        },
        -- 一股奇异的欢乐涌入你的大脑，你被征服了，忘却了来此的目的，沉浸在狂热的舞会中。
        {
            role = 0,
            say = "story_800131_009",
        },
        -- 没错，就是这样。
        {
            role = 10007,
            say = "story_800131_010",
            -- state = "smile",
            sayRoleName = "story_role_name_3"
        },
        -- 舞蹈是热情的艺术，是欢乐的源泉。
        {
            role = 10007,
            say = "story_800131_011",
            -- state = "smile",
            sayRoleName = "story_role_name_3"
        },
        -- 只要领悟了舞蹈的意义，一切悲伤与烦恼……
        {
            role = 10007,
            say = "story_800131_012",
            -- state = "smile",
            sayRoleName = "story_role_name_3"
        },
        -- 都将烟消云散！
        {
            role = 10007,
            say = "story_800131_013",
            -- state = "smile",
            sayRoleName = "story_role_name_3"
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