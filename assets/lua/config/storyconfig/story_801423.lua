return {
    title = "story_801423_title",
    desc = "story_801423_desc",
    chapter_id = "801423",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.0秒
    Actors = {
        -- 10014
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
        [10014] = {
            role_id = 10014,
            name = "role_name_10014",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -60, y = -35}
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
                    role = 10014,
                    fadeIn = 0.5,
                    fadePos = "center"

                },
                -- {
                --     role = 10014,
                --     state = "smile"
                -- },
                {
                    delay = 1.0
                },
            }
        },
        -- 道场的生活并非一味的习剑和管理，有时，我也会在闲暇之余亲手酿造一些美酒。
        {
            role = 10014,
            say = "story_801423_001"
        },
        -- 每到春樱开放的时节，我就会在道场的樱树下搜集飘落的花瓣，酿造成新阴道场特有的樱花酒。
        {
            role = 10014,
            say = "story_801423_002"
        },
        -- 清爽的口感中带着一丝樱花的甘甜……那一向是我最喜欢的味道。
        {
            role = 10014,
            say = "story_801423_003"
        },
        -- 队长，下次我给你带一些自酿的樱花酒吧？我保证你会喜欢的。
        {
            role = 10014,
            say = "story_801423_004",
            -- state = "smile"
        },
    },
}
