return {
    title = "story_801401_title",
    desc = "story_801401_desc",
    chapter_id = "801401",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.0秒
    Actors = {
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
                    state = "smile"
                },
                {
                    delay = 1.0
                },
            }
        },
        -- 没想到这一次，我成了顾客，而队长成了调酒师，趁此机会，让我教你一些酒品推荐的秘诀吧。
        {
            role = 10050,
            say = "story_801401_001"
        },
        -- 这里酒品繁多，每一种都蕴含着独特的风味与故事，就连不同的心境也会影响品尝的口感。
        {
            role = 10050,
            say = "story_801401_002"
        },
        -- 若是旅途疲惫，一缕“迷失的风”将带走眼前的云雾，愿你的每一次驻足，都能收获美丽的风光。
        {
            role = 10050,
            say = "story_801401_003"
        },
        -- 而生活在“大都会”中，每个人的心底都藏了许多秘密，借这一杯威士忌，便可将心事一吐为快。
        {
            role = 10050,
            say = "story_801401_004",
            state = "NANGUO"
        },
        -- 当我们检视自身，身上不知何时已重负累累，不如将这“破碎的锚”沉向海底，轻装再度出发。
        {
            role = 10050,
            say = "story_801401_005"
        },
        -- 但有时，我们什么都不想做，需要的仅仅是一段温柔的时间，将思绪沉浸在这“漫长的夕阳”里。
        {
            role = 10050,
            say = "story_801401_006",
            state = "normal"
        },
        -- 最后，队长，请为我来一杯“序幕”——敬我们的故事，从此刻开始。
        {
            role = 10050,
            say = "story_801401_007",
            state = "smile"
        },
    },
}
