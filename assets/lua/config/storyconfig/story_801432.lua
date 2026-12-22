return {
    title = "story_801432_title",
    desc = "story_801432_desc",
    chapter_id = "801432",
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
                --     state = "however"
                -- },
                {
                    delay = 1.0
                },
            }
        },
        -- 普通人的想象中，如爱丽丝这样的大小姐似乎总是骄矜奢侈，连喝的水都是空运的冰泉。
        {
            role = 10010,
            say = "story_801432_001"
        },
        -- ……好吧，他们大部分时候是对的，但是这个身份带来的也不只是物质优渥的生活。
        {
            role = 10010,
            say = "story_801432_002"
        },
        -- 期待，责任，无处不在的巨大压力……处在这个位置，生来就要承受这些。
        {
            role = 10010,
            say = "story_801432_003"
        },
        -- 别小看了这些东西的分量哦，对于我们这样的人来说，承受不住压力，或者平庸，本身就是原罪。
        {
            role = 10010,
            say = "story_801432_004",
            -- state = "normal"
        },
        -- 不过，与那些无能的家伙不同，爱丽丝完全能胜任这些，谁让爱丽丝是爱丽丝呢。
        {
            role = 10010,
            say = "story_801432_005",
            -- state = "happy"
        },
    },
}
