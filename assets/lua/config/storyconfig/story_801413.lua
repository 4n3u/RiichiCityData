return {
    title = "story_801413_title",
    desc = "story_801413_desc",
    chapter_id = "801413",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.0秒
    Actors = {
        -- 10034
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
        [10034] = {
            role_id = 10034,
            name = "role_name_10034",
            sex = 1,
            scale = {x = 0.9,y = 0.9},
            offset = {x = -140, y = -20}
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
                    role = 10034,
                    fadeIn = 0.5,
                    fadePos = "center"

                },
                {
                    role = 10034,
                    state = "however"
                },
                {
                    delay = 1.0
                },
            }
        },
        -- 稍微……有些醉了呢。
        {
            role = 10034,
            say = "story_801413_001"
        },
        -- 不论以前还是现在，我从来都不胜酒力，因此我亦时常告诫己身，纵使饮酒亦不贪杯。
        {
            role = 10034,
            say = "story_801413_002"
        },
        -- 但是，该说是因为队长调的酒，还是因为队长您这个人的存在呢……
        {
            role = 10034,
            say = "story_801413_003",
            state = "smile"
        },
        -- 您的酒与我此前啜饮过的佳酿都不尽相同，更甘美，也更……醉人。让人不由自主想饮下更多。
        {
            role = 10034,
            say = "story_801413_004"
        },
        -- 贪食并非主提倡的品德，我放纵了自己，便是犯了罪。
        {
            role = 10034,
            say = "story_801413_005",
            state = "however"
        },
        -- 有罪者，理应受到惩戒。队长，可否请您狠狠地、用力地……惩罚我呢？
        {
            role = 10034,
            say = "story_801413_006",
            state = "happy"
        },
    },
}
