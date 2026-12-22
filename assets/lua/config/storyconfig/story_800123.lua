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
    title = "story_800123_title",
    desc = "story_800123_desc",
    chapter_id = "800123",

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
        -- 骗子！骗子骗子大骗子！
        {
            role = 10009,
            say = "story_800123_001",
            -- state = "angry",
            sayRoleName = "story_role_name_800102",
            commends = {
                {
                    cameraShake = true,
                    count = 10,
                    time = 0.3
                },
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
        -- 一出去就被簇拥着包围了，诅咒根本就没有解除嘛！
        {
            role = 10009,
            say = "story_800123_002",
            -- state = "sad",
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
        -- 选项：人与人不能一概而论……
        {
            menu = {
                {
                    text = "story_800123_003",
                    jump = "Story_004"
                }
            }
        }
    },
    Story_004 = {
        -- 你想说自己和别人不一样，比较特殊是吗？
        {
            role = 10009,
            say = "story_800123_004",
            -- state = "angry",
            sayRoleName = "story_role_name_800102"
        },
        -- 唔…………看起来你确实比较特殊啦。
        {
            role = 10009,
            say = "story_800123_005",
            -- state = "however",
            sayRoleName = "story_role_name_800102"
        },
        -- 为什么，只有你不会失去理智地爱上我呢？
        {
            role = 10009,
            say = "story_800123_006",
            -- state = "doubt",
            sayRoleName = "story_role_name_800102"
        },
        -- 选项A：爱情需要循序渐进
        -- 选项B：我已经心有所属
        -- 选项C：你对自己的外貌过于自信了
        {
            menu = {
                {
                    text = "story_800123_007_1_1",
                    jump = "Story_007_1"
                },
                {
                    text = "story_800123_007_2_1",
                    jump = "Story_007_2"
                },
                {
                    text = "story_800123_007_3_1",
                    jump = "Story_007_3"
                },
            }
        }
    },
    Story_007_1 = {
        -- 为什么，只有你不会失去理智地爱上我呢？
        {
            role = 10009,
            say = "story_800123_007_1_2",
            -- state = "amazed",
            sayRoleName = "story_role_name_800102"
        },
        {
            jump = "Story_008"
        }
    },
    Story_007_2 = {
        -- 意思是……因为有了别的喜欢的人，所以不会再爱上我了，是吗？
        {
            role = 10009,
            say = "story_800123_007_2_2",
            -- state = "amazed",
            sayRoleName = "story_role_name_800102"
        },
        {
            jump = "Story_008"
        }
    },
    Story_007_3 = {
        -- 过于自信……？你觉得我并不美丽吗？
        {
            role = 10009,
            say = "story_800123_007_3_2",
            -- state = "amazed",
            sayRoleName = "story_role_name_800102"
        },
        {
            jump = "Story_008"
        }
    },
    Story_008 = {
        -- 噗嗤——呵呵呵……哈哈哈……
        {
            role = 10009,
            say = "story_800123_008",
            -- state = "smile",
            sayRoleName = "story_role_name_800102"
        },
        -- 你真是个有趣的人！
        {
            role = 10009,
            say = "story_800123_009",
            -- state = "smile",
            sayRoleName = "story_role_name_800102"
        },
        -- 你是我有生以来，遇到过的第一个……
        {
            role = 10009,
            say = "story_800123_010",
            -- state = "smile",
            sayRoleName = "story_role_name_800102"
        },
        -- 不会被我外貌的诅咒所影响，能与我进行正常交流的人。
        {
            role = 10009,
            say = "story_800123_011",
            -- state = "smile",
            sayRoleName = "story_role_name_800102"
        },
        -- 唔……其实我不太清楚怎样算是“正常交流”啦，所以可能会说错话什么的……
        {
            role = 10009,
            say = "story_800123_012",
            -- state = "however",
            sayRoleName = "story_role_name_800102"
        },
        -- 请你一定、一定不要介意哦！
        {
            role = 10009,
            say = "story_800123_013",
            -- state = "shy",
            sayRoleName = "story_role_name_800102"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadePos = 0.3,
                    role = 10009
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