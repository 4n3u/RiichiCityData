return {
    title = "story_801422_title",
    desc = "story_801422_desc",
    chapter_id = "801422",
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
                --     state = "normal"
                -- },
                {
                    delay = 1.0
                },
            }
        },
        -- 此前，我从未尝试过西洋酒，更别提将它们以如此奇妙的手法混在一起。
        {
            role = 10014,
            say = "story_801422_001"
        },
        -- 我更常饮用的是东国传统的清酒，味道清冽直爽，正如我手中之剑。
        {
            role = 10014,
            say = "story_801422_002"
        },
        -- 西洋酒的口味则醇厚浓烈，与清酒的差别，或许比新阴流和天然理心流的派别差距还要遥远。
        {
            role = 10014,
            say = "story_801422_003"
        },
        -- 而你的调酒技法又如此独特，只是一点辅料的不同，便能造成如此巨大的口味差，真是神奇。
        {
            role = 10014,
            say = "story_801422_004",
            -- state = "smile"
        },
        -- 酒液入口之前，完全无法预测会在口腔中炸开何等味道，如此奇妙的体验，我很喜欢。
        {
            role = 10014,
            say = "story_801422_005"
        },
    },
}
