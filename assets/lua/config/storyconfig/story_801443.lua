return {
    title = "story_801443_title",
    desc = "story_801443_desc",
    chapter_id = "801443",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.0秒
    Actors = {
        -- 10023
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
        [10023] = {
            role_id = 10023,
            name = "role_name_10023",
            sex = 1,
            scale = {x = 0.88,y = 0.88},
            offset = {x = -80, y = 10}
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
                    role = 10023,
                    fadeIn = 0.5,
                    fadePos = "center"

                },
                {
                    role = 10023,
                    state = "normal"
                },
                {
                    delay = 1.0
                },
            }
        },
        -- 曾经，有许多人问过我，放弃中央雀院的入学邀请有没有后悔过。
        {
            role = 10023,
            say = "story_801443_001"
        },
        -- 答案是，在做出决定前，我或许会犹豫万分，但是当决定真正出现，我就再也没后悔过哪怕一秒。
        {
            role = 10023,
            say = "story_801443_002",
            state = "smile"
        },
        -- 雀丘中学……我不认为它应该就此迎来终局。
        {
            role = 10023,
            say = "story_801443_003"
        },
        -- 而且啊，前辈，看着那些学生后辈们那么努力的样子，真的是相当有成就感的一件事呢。
        {
            role = 10023,
            say = "story_801443_004",
            state = "happy"
        },
        -- 如今，雀丘中学的一切都在蓬勃发展，我也终于能像现在这样，偶尔停下脚步小酌一杯了。
        {
            role = 10023,
            say = "story_801443_005",
            state = "smile"
        },
        -- 尤其是……在这样宁静的时刻，还有前辈的陪伴，这样的生活实在很棒不是吗？
        {
            role = 10023,
            say = "story_801443_006",
            state = "happy"
        },
    },
}
