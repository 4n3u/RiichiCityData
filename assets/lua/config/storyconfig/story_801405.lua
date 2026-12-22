return {
    title = "story_801403_title",
    desc = "story_801403_desc",
    chapter_id = "801405",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.0秒
    Actors = {
        -- 10050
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
        [10050] = {
            role_id = 10050,
            name = "role_name_10050",
            sex = 1,
            scale = {x = 1, y = 1},
            offset = {x = -130, y = -70}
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
                    role = 10050,
                    fadeIn = 0.5,
                    fadePos = "center"

                },
                {
                    role = 10050,
                    state = "happy"
                },
                {
                    delay = 1.0
                },
            }
        },
        -- 要和我聊聊调酒的心得吗？另外，我也很想听听你做调酒师的感受呢。
        {
            role = 10050,
            say = "story_801405_001"
        },
    },
}
