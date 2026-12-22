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
    title = "story_800156_title",
    desc = "story_800156_desc",
    chapter_id = "800156",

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
        -- 嗯嗯！真是一个好故事呢！
        {
            role = 10002,
            say = "story_800156_001",
            state = "smile",
            sayRoleName = "story_role_name_800110",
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
        -- 在百鬼夜行的万圣节，一生一次，与来自异世界的魔女们相遇。
        {
            role = 10002,
            say = "story_800156_002",
            state = "normal",
            sayRoleName = "story_role_name_800110"
        },
        -- 虽然结局早已注定，却因人们的期待而生出新的可能性，
        {
            role = 10002,
            say = "story_800156_003",
            state = "normal",
            sayRoleName = "story_role_name_800110"
        },
        -- 在魔女们既定的命运轨迹之外，延伸出的这曲聊以慰藉的旋律……
        {
            role = 10002,
            say = "story_800156_004",
            state = "normal",
            sayRoleName = "story_role_name_800110"
        },
        -- 就像生命本身的形状一样，是无法用“意义”去衡量的珍宝呢！
        {
            role = 10002,
            say = "story_800156_005",
            state = "smile",
            sayRoleName = "story_role_name_800110"
        },
        -- 记录魔女……还是奈酱？
        {
            menu = {
                {
                    text = "story_800156_006",
                    jump = "Story_007"
                }
            }
        }
    },
    Story_007 = {
        -- 唉……这可不行哦，队长酱！
        {
            role = 10002,
            say = "story_800156_007",
            state = "however",
            sayRoleName = "role_name_10002",
        },
        -- 明明承诺了要好好记住“记录酱”的，要是把她和奈酱搞混可就太糟糕了！
        {
            role = 10002,
            say = "story_800156_008",
            state = "however"
        },
        -- 不过，奈酱我也觉得自己和她很相似呢。
        {
            role = 10002,
            say = "story_800156_009",
            state = "smile",
            sayRoleName = "role_name_10002",
        },
        -- 说不定她就是奈酱在另一个世界的化身——作为阿克夏记录者而存在的奈酱！
        {
            role = 10002,
            say = "story_800156_010",
            state = "smile",
            sayRoleName = "role_name_10002",
        },
        -- 呀！不能再浪费时间了！得趁记忆还完整的时候赶快把一切都写下来！
        {
            role = 10002,
            say = "story_800156_011",
            state = "smile",
            sayRoleName = "role_name_10002",
        },
        -- 就像记录酱所说的那样，人类，真的是一种很擅长遗忘的生物呢！
        {
            role = 10002,
            say = "story_800156_012",
            state = "smile",
            sayRoleName = "role_name_10002",
        },
        -- 过于兴奋的环奈似乎忘了身上还穿着万圣节的服装，急着跑回家去记录这里发生过的一切了。
        {
            role = 0,
            say = "story_800156_013"
        },
        -- 幸运的是，记录魔女的心愿被顺利达成，祝愿她未来能见证更多精彩的人生。
        {
            role = 0,
            say = "story_800156_014",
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