return {
    title = "story_801431_title",
    desc = "story_801431_desc",
    chapter_id = "801431",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.0秒
    Actors = {
        -- 10010
        -- 旁白
        [0] = {
            role_id = 0,
            sex = 2
        },
        [1] = {
            role_id = 0,
            sex = 2,
            name = "player_name",
        },
        [10010] = {
            role_id = 10010,
            name = "role_name_10010",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -30, y = -60}
        },
    },
    StoryStart = {
        {
            commends = {
                {
                    viewColor = { 0, 0, 0, 0.0 }
                },
                {
                    sceneColor = { 0, 0, 0, 0.75 }
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    role = 10010,
                    fadeIn = 0.5,
                    fadePos = "center"

                },
                -- {
                --     role = 10010,
                --     state = "normal"
                -- },
                {
                    delay = 1.0
                },
            }
        },
        -- 以前，家里曾经请过有特级执照的专业调酒师，专为庄园的小吧台服务。
        {
            role = 10010,
            say = "story_801431_001"
        },
        -- 所以，论起品鉴调酒，爱丽丝可是相当有一套哦。普普通通的作品爱丽丝是不会承认的。
        {
            role = 10010,
            say = "story_801431_002"
        },
        -- 呵呵，有些紧张了？放轻松，适度的压力可以转化成动力，但过度的压力就适得其反了。
        {
            role = 10010,
            say = "story_801431_003",
            -- state = "smile"
        },
        -- 这样吧，让爱丽丝看看菜单……嗯，给爱丽丝来一杯“破碎的锚”如何？
        {
            role = 10010,
            say = "story_801431_004",
            -- state = "normal"
        },
        -- 用来固定船只的锚如果碎了，也就失去了其意义，既然不需要了，那彻底丢弃就好了。
        {
            role = 10010,
            say = "story_801431_005",
            -- state = "smile"
        },
        -- 像丢掉坏船锚那样丢掉压力吧，爱丽丝期待你的作品哦。
        {
            role = 10010,
            say = "story_801431_006",
            -- state = "happy"
        },
    },
}
