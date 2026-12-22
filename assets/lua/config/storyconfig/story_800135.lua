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
    title = "story_800135_title",
    desc = "story_800135_desc",
    chapter_id = "800135",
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
        -- 你带来的这些糖果，比我家里的顶级甜点师所制作的更加美味呢！
        {
            role = 10007,
            say = "story_800135_001",
            -- state = "smile",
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
        -- 而且，各种风格和口味都有，还有这些奇异的包装……到底都是怎么制作的呢？
        {
            role = 10007,
            say = "story_800135_002",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 大概算是整个世界共同制作的吧。
        {
            menu = {
                {
                    text = "story_800135_003",
                    jump = "Story_004"
                }
            }
        }
    },
    Story_004 = {
        -- 虽然不是很明白，但听起来很浪漫呢！
        {
            role = 10007,
            say = "story_800135_004",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 真好，生活在这样的世界里的人，一定都很幸福！
        {
            role = 10007,
            say = "story_800135_005",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 不是那样的。
        {
            menu = {
                {
                    text = "story_800135_006",
                    jump = "Story_007"
                }
            }
        }
    },
    Story_007 = {
        -- 诶？
        {
            role = 10007,
            say = "story_800135_007",
            -- state = "doubt",
            sayRoleName = "story_role_name_800103"
        },
        -- 你花费了一些口舌去向她解释糖果的原料来源、制作工艺和售卖程序。
        {
            role = 0,
            say = "story_800135_008",
        },
        -- 提供原料的人可能不仅不知道糖果是什么，甚至赚取的钱都不够一家人的一日三餐。
        {
            role = 10007,
            say = "story_800135_009",
            -- state = "amazed",
            sayRoleName = "story_role_name_800103"
        },
        -- 制作糖果的人每天对着糖浆搅拌，却只有在节日才能攒够钱买几颗给自己的孩子。
        {
            role = 10007,
            say = "story_800135_010",
            -- state = "amazed",
            sayRoleName = "story_role_name_800103"
        },
        -- 还有一些孩子，在万圣节这样的节日去有钱人那里乞求来的糖果……
        {
            role = 10007,
            say = "story_800135_011",
            -- state = "amazed",
            sayRoleName = "story_role_name_800103"
        },
        -- 他们自己却舍不得吃，而是转手卖给别人赚取生活费。
        {
            role = 10007,
            say = "story_800135_012",
            -- state = "sad",
            sayRoleName = "story_role_name_800103"
        },
        -- ……………………
        {
            role = 10007,
            say = "story_800135_013",
            -- state = "sad",
            sayRoleName = "story_role_name_800103"
        },
        -- 你说的这些，在我听来，简直就像一门从没学过的外语一样难懂呢！
        {
            role = 10007,
            say = "story_800135_014",
            -- state = "however",
            sayRoleName = "story_role_name_800103"
        },
        -- 原来在这个世界，糖果是一种这么奇怪的东西吗？
        {
            role = 10007,
            say = "story_800135_015",
            -- state = "doubt",
            sayRoleName = "story_role_name_800103"
        },
        -- 在你的世界或许也是一样。
        {
            menu = {
                {
                    text = "story_800135_016",
                    jump = "Story_017"
                }
            }
        }
    },
    Story_017 = {
        -- …………在我的世界，也是一样……？
        {
            role = 10007,
            say = "story_800135_017",
            -- state = "amazed",
            sayRoleName = "story_role_name_800103"
        },
        -- 怎么可能啦！在我的世界，糖果的制作可都是由糕点师亲手进行的哦！
        {
            role = 10007,
            say = "story_800135_018",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- ……………………
        {
            role = 10007,
            say = "story_800135_019",
            -- state = "smile",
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
        -- 让我想想，原料的获取途径应该是……
        {
            role = 10007,
            say = "story_800135_020",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 呃……就算是贫民窟里，应该也有糕点师吧？……奇怪，为什么舞会没有邀请过呢……
        {
            role = 10007,
            say = "story_800135_021",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 咦？似乎有哪里不对劲……可是……没有人告诉过我……
        {
            role = 10007,
            say = "story_800135_022",
            -- state = "doubt",
            sayRoleName = "story_role_name_800103"
        },
        -- 那个，该不会……我——
        {
            role = 10007,
            say = "story_800135_023",
            -- state = "however",
            sayRoleName = "story_role_name_800103"
        },
        -- 误会了？
        {
            role = 10007,
            say = "story_800135_024",
            -- state = "sad",
            sayRoleName = "story_role_name_800103"
        },
        -- 选项A：如果你能早点察觉……
        -- 选项B：你们只是生活在不同的世界
        {
            menu = {
                {
                    text = "story_800135_025_1_1",
                    jump = "Story_025_1"
                },
                {
                    text = "story_800135_025_2_1",
                    jump = "Story_025_2"
                }
            }
        }
    },
    Story_025_1 = {
        -- 如果我能早点察觉……他们需要的……并不是舞蹈。
        {
            role = 10007,
            say = "story_800135_025_1_2",
            -- state = "sad",
            sayRoleName = "story_role_name_800103"
        },
        {
            jump = "Story_026"
        }
    },
    Story_025_2 = {
        -- 就像我不懂这个世界的糖果一样，我也不懂他们在经历着什么……
        {
            role = 10007,
            say = "story_800135_025_2_2",
            -- state = "sad",
            sayRoleName = "story_role_name_800103"
        },
        {
            jump = "Story_026"
        }
    },
    Story_026 = {
        -- 抱歉，我想，我可能有点累了……今天的舞会就到此为止吧。
        {
            role = 10007,
            say = "story_800135_026",
            -- state = "however",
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
        -- 临走之前，请听我说……谢谢你将这些事情告诉我。我现在觉得……很痛苦。
        {
            role = 10007,
            say = "story_800135_027",
            -- state = "sad",
            sayRoleName = "story_role_name_800103"
        },
        -- 一种……无法用舞蹈来缓和的痛苦。
        {
            role = 10007,
            say = "story_800135_028",
            -- state = "sad",
            sayRoleName = "story_role_name_800103"
        },
        -- 但是，也稍微有点开心。
        {
            role = 10007,
            say = "story_800135_029",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 原来世界——比我想象中的更加复杂呢。
        {
            role = 10007,
            say = "story_800135_030",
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