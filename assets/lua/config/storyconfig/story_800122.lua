return {
    -- 场景：万圣节活动主场景
    -- 角色：10009：夏海真凛：role_name_10009

    -- 使用到的其他名称：
    -- story_role_name_800102:魅惑魔女
    -- story_role_name_800107：魅惑魔女？
    -- story_role_name_2：夏海真凛？

    -- normal：待机
    -- doubt：疑惑
    -- smile：微笑
    -- conscientious：认真
    -- amazed：惊讶
    -- however：无奈
    -- angry：生气
    -- shy：害羞
    -- sad：悲伤
    title = "story_800122_title",
    desc = "story_800122_desc",
    chapter_id = "800122",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        -- 夏海万圣
        [10009] = {
            role_id = 10009,
            name = "role_name_10009",
            skin_id = 1000902,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -100, y = -60}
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
                    role = 10009,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 为什么，我都说了不要靠近我，你还要如此紧追不舍？
        {
            role = 10009,
            say = "story_800122_001",
            -- state = "sad",
            sayRoleName = "story_role_name_800102",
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
        -- 果然，你也被我的美貌迷惑住了！
        {
            role = 10009,
            say = "story_800122_002",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800102",
            
        },
        -- 选项：那个，你误会了……
        {
            menu = {
                {
                    text = "story_800122_003",
                    jump = "Story_004"
                }
            }
        }
    },
    Story_004 = {
        -- 诶？该不会……
        {
            role = 10009,
            say = "story_800122_004",
            -- state = "amazed",
            sayRoleName = "story_role_name_800102",
            commends = {
                {
                    action = "shake",
                    role = 10009,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- todo：拉近
        -- 盯——…………
        {
            role = 10009,
            say = "story_800122_005",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800102"
        },
        -- 竟然……真的有这种事？
        {
            role = 10009,
            say = "story_800122_006",
            -- state = "amazed",
            sayRoleName = "story_role_name_800102"
        },
        -- 这个世界上，真的会有不爱我的人存在？
        {
            role = 10009,
            say = "story_800122_007",
            -- state = "amazed",
            sayRoleName = "story_role_name_800102"
        },
        -- 我是在做梦吗？还是说——
        {
            role = 10009,
            say = "story_800122_008",
            -- state = "amazed",
            sayRoleName = "story_role_name_800102"
        },
        -- 其实诅咒已经解开了？！
        {
            role = 10009,
            say = "story_800122_009",
            -- state = "smile",
            sayRoleName = "story_role_name_800102"
        },
        -- 被动物们簇拥、收到抱不下的鲜花、去餐厅用餐被免单、被人赠送豪华游轮之类的事情……
        {
            role = 10009,
            say = "story_800122_010",
            -- state = "smile",
            sayRoleName = "story_role_name_800102"
        },
        -- 终于再也不会发生了！
        {
            role = 10009,
            say = "story_800122_011",
            -- state = "smile",
            sayRoleName = "story_role_name_800102"
        },
        -- 选项：多么豪奢的生活啊……
        {
            menu = {
                {
                    text = "story_800122_012",
                    jump = "Story_013"
                }
            }
        }
    },
    Story_013 = {
        -- 也就是说，我可以不用再待在这座城堡里，
        {
            role = 10009,
            say = "story_800122_013",
            -- state = "normal",
            sayRoleName = "story_role_name_800102"
        },
        -- 而是能自由自在地出行，无拘无束地生活了吗？！
        {
            role = 10009,
            say = "story_800122_014",
            -- state = "smile",
            sayRoleName = "story_role_name_800102"
        },
        -- 简直就像做梦一样，我已经迫不及待想要呼吸外面的空气啦！
        {
            role = 10009,
            say = "story_800122_015",
            -- state = "smile",
            sayRoleName = "story_role_name_800102"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 10009,
                    time = 0.5
                },
                {
                    delay = 0.5
                },
                {
                    fadeOut = 0,
                    role = 10009,
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 魅惑魔女欢呼着奔跑出了城堡，随之而来的是——梦限幻界的范围显著扩张了！
        {
            role = 0,
            say = "story_800122_016",
        },
        -- 做一个黑屏的退场
        {
            commends = {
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