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
    title = "story_800152_title",
    desc = "story_800152_desc",
    chapter_id = "800152",

    -- 剧情开始
    StoryStart = {
        -- 喂喂，助手！
        {
            role = 10002,
            say = "story_800152_001",
            state = "smile",
            sayRoleName = "story_role_name_800105",
            commends = {
                {
                    fadeIn = true,
                    role = 10002
                },
                {
                    move = true,
                    role = 10002,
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
        -- 你有见证过若虫从地下爬到树上，羽化而成蝉的过程吗？
        {
            role = 10002,
            say = "story_800152_002",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 选项A：有哦
        -- 选项B：没有……
        {
            menu = true,
            items = {
                {
                    text = "story_800152_003_1_1",
                    jump = "Story_003_1"
                },
                {
                    text = "story_800152_003_2_1",
                    jump = "Story_003_2"
                }
            }
        }
    },
    Story_003_1 = {
        -- 哎哎？！果然很有趣对吧！
        {
            role = 10002,
            say = "story_800152_003_1_2",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        {
            jump = "Story_004"
        }
    },
    Story_003_2 = {
        -- 嘿嘿，超有趣的哦！
        {
            role = 10002,
            say = "story_800152_003_2_2",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        {
            jump = "Story_004"
        }
    },
    Story_004 = {
        -- 一个生命，从诞生到死亡，
        {
            role = 10002,
            say = "story_800152_004",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 它所经历的事情，做出的反应，
        {
            role = 10002,
            say = "story_800152_005",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 获得的奖励，造成的结果……
        {
            role = 10002,
            say = "story_800152_006",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 我对这些事情超感兴趣哦！一秒钟都不想错过的程度！
        {
            role = 10002,
            say = "story_800152_007",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 真是恨不得多长几双眼睛出来呢！嘛，虽然会很奇怪就是了，嘿嘿嘿！
        {
            role = 10002,
            say = "story_800152_008",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
    }
}