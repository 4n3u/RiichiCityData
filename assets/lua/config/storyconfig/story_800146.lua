return {
    -- 场景：万圣节活动主场景
    -- 角色：10022：不破真昼：role_name_10022

    -- 使用到的其他名称：
    -- story_role_name_800104:冻结魔女
    -- story_role_name_800109：冻结魔女？
    -- story_role_name_4：不破真昼？

    -- normal：待机
    -- smile：微笑
    -- however：无奈
    -- angry：生气
    -- shy：害羞
    title = "story_800146_title",
    desc = "story_800146_desc",
    chapter_id = "800146",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        -- 不破真昼冰雪
        [10022] = {
            role_id = 10022,
            name = "role_name_10022",
            skin_id = 1002202,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -50, y = -75}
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
                    role = 10022,
                    fadePos = "center",
                    state = "normal",
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 队长？……
        {
            role = 10022,
            say = "story_800146_001",
            state = "normal",
            sayRoleName = "story_role_name_4",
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
        -- 选项：真昼？
        {
            menu = {
                {
                    text = "story_800146_002",
                    jump = "Story_003"
                }
            }
        }
    },
    Story_003 = {
        -- 嗯，是我。
        {
            role = 10022,
            say = "story_800146_003",
            state = "normal",
            sayRoleName = "role_name_10022",
        },
        -- 她刚刚离开，把剩下的糖果也带走了。
        {
            role = 10022,
            say = "story_800146_004",
            state = "however",
            sayRoleName = "role_name_10022",
        },
        -- 选项：我这里还有一些！
        {
            menu = {
                {
                    text = "story_800146_005",
                    jump = "Story_006"
                }
            }
        }
    },
    Story_006 = {
        -- ……谢谢，糖果很甜。
        {
            role = 10022,
            say = "story_800146_006",
            state = "smile",
            sayRoleName = "role_name_10022",
        },
        -- 在舌尖融化的时候，能感受到她的心跳。
        {
            role = 10022,
            say = "story_800146_007",
            state = "smile",
            sayRoleName = "role_name_10022",
        },
        -- 选项：“心跳”是指？
        {
            menu = {
                {
                    text = "story_800146_008",
                    jump = "Story_009"
                }
            }
        }
    },
    Story_009 = {
        -- 队长，心跳……并不会被冻结。
        {
            role = 10022,
            say = "story_800146_009",
            state = "normal",
            sayRoleName = "role_name_10022",
        },
        -- 她的话语中，藏着无法吐露的心声。
        {
            role = 10022,
            say = "story_800146_010",
            state = "normal",
            sayRoleName = "role_name_10022",
        },
        -- 队长带来的温暖，相比起永恒冻结魔境的寒冷，
        {
            role = 10022,
            say = "story_800146_011",
            state = "normal",
            sayRoleName = "role_name_10022",
        },
        -- 太珍贵，也太短暂了。
        {
            role = 10022,
            say = "story_800146_012",
            state = "however",
            sayRoleName = "role_name_10022",
        },
        -- 选项：我是不是做错了？
        {
            menu = {
                {
                    text = "story_800146_013",
                    jump = "Story_014"
                }
            }
        }
    },
    Story_014 = {
        -- （摇头）我不知道……
        {
            role = 10022,
            say = "story_800146_014",
            state = "normal",
            sayRoleName = "role_name_10022",
        },
        -- 但，如果是我，知道魔境之外有像队长一样温柔的人存在。
        {
            role = 10022,
            say = "story_800146_015",
            state = "smile",
            sayRoleName = "role_name_10022",
        },
        -- 或许……反而会变得更加坚定了吧。
        {
            role = 10022,
            say = "story_800146_016",
            state = "shy",
            sayRoleName = "role_name_10022",
        },
        -- 这句假设性的言语所蕴含的决心，令你恍惚将真昼与那位“魔女”的身影重叠。
        {
            role = 0,
            say = "story_800146_017",
        },
        -- 幸运的是，她所做出的决定，令灭世魔兽的危机未曾在这个世界出现。
        {
            role = 0,
            say = "story_800146_018",
        },
        -- 祝愿那些糖果能令她在接下来的永恒时光中得到些许甜蜜的慰藉。
        {
            role = 0,
            say = "story_800146_019"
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
