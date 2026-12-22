return {
    title = "story_801411_title",
    desc = "story_801411_desc",
    chapter_id = "801411",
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
        -- 事实上，除了圣餐，我平日里甚少饮酒。
        {
            role = 10034,
            say = "story_801411_001"
        },
        -- 并非厌恶它的味道，而是酒精会令灵魂晦暗，令心间蒙尘。
        {
            role = 10034,
            say = "story_801411_002"
        },
        -- 灵命蒙昧有悖于主的教导，自心中萌发的恶将污秽身躯，行诸般恶事而无愧悔……这便是酒。
        {
            role = 10034,
            say = "story_801411_003"
        },
        -- 不过，队长亲手调制的酒除外。
        {
            role = 10034,
            say = "story_801411_004",
            state = "smile"
        },
        -- 您是我的灯与火，是主施与我的救赎，您的相赐于我而言，便是最大的眷顾。
        {
            role = 10034,
            say = "story_801411_005"
        },
        -- 如此，队长，能否烦请您为我调制一杯“集梦港湾”？愿世间一切流离之梦都能找到它应有的归处。
        {
            role = 10034,
            say = "story_801411_006"
        },
    },
}
