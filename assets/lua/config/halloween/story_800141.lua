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
    title = "story_800141_title",
    desc = "story_800141_desc",
    chapter_id = "800141",

    -- 剧情开始
    StoryStart = {
        -- ……………………
        {
            role = 10022,
            say = "story_800141_001",
            state = "normal",
            sayRoleName = "story_role_name_4",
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
        -- 冒险者，此处不是你该来的地方。
        {
            role = 10022,
            say = "story_800141_002",
            state = "normal",
            sayRoleName = "story_role_name_4"
        },
        -- 一阵掺着雪花的寒风迎面涌来，你被这股不可抗拒的力量推出了梦限幻界。
        {
            role = 0,
            say = "story_800141_003",
            commends = {
                {
                    fadeOut = true,
                    role = 10022
                },
                {
                    cameraShake = true,
                    count = 2
                }
            }
        }
    }
}