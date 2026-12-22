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
    title = "story_800142_title",
    desc = "story_800142_desc",
    chapter_id = "800142",

    -- 剧情开始
    StoryStart = {
        -- ……………………
        {
            role = 10022,
            say = "story_800142_001",
            state = "normal",
            sayRoleName = "story_role_name_800104",
            commends = {
                {
                    fadeIn = true,
                    role = 10022
                },
                {
                    move = true,
                    role = 10022,
                    to = "center"
                },
                {
                    scene = "bg_halloween"
                },
                {
                    resumeBgm = true
                }
            }
        },
        -- 冒险者，我说过——此处不是你该来的地方。
        {
            role = 10022,
            say = "story_800142_002",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 选项A：我是来解决问题的！
        -- 选项B：“问题”？
        {
            menu = true,
            items = {
                {
                    text = "story_800142_003_1_1",
                    jump = "Story_003_1"
                },
                {
                    text = "story_800142_003_2_1",
                    jump = "Story_003_2"
                }
            }
        }
    },
    Story_003_1 = {
        -- “问题”？
        {
            role = 10022,
            say = "story_800142_003_1_2",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        {
            jump = "Story_004"
        }
    },
    Story_003_2 = {
        -- “谈一谈”？
        {
            role = 10022,
            say = "story_800142_003_2_2",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        {
            jump = "Story_004"
        }
    },
    Story_004 = {
        -- 你真的知道，自己在做什么吗？
        {
            role = 10022,
            say = "story_800142_004",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 选项：记录魔女说……
        {
            menu = true,
            items = {
                {
                    text = "story_800142_005",
                    jump = "Story_006"
                }
            }
        }
    },
    Story_006 = {
        -- 你告诉了她记录魔女对你说过的事情，她面无表情地听着，看不出情绪。
        {
            role = 0,
            say = "story_800142_006",
        },
        -- 阿克夏的记录者么……
        {
            role = 10022,
            say = "story_800142_007",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 原来，他们中也有这样的存在……
        {
            role = 10022,
            say = "story_800142_008",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 选项：那我们……
        {
            menu = true,
            items = {
                {
                    text = "story_800142_009",
                    jump = "Story_010"
                }
            }
        }
    },
    Story_010 = {
        -- 离开吧，不要再来了。
        {
            role = 10022,
            say = "story_800142_010",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 若你真的希望……一切都能结束的话。
        {
            role = 10022,
            say = "story_800142_011",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 刺骨的寒风再次将你吹飞，回过神时，你已在梦限幻界之外。
        {
            role = 0,
            say = "story_800142_012",
            commends = {
                {
                    fadeOut = true,
                    role = 10022
                },
                {
                    cameraShake = true,
                    count = 1
                }
            }
        },
    }
}