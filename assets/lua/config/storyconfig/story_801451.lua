return {
    title = "story_801451_title",
    desc = "story_801451_desc",
    chapter_id = "801451",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.0秒
    Actors = {
        -- 10007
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
        [10007] = {
            role_id = 10007,
            name = "role_name_10007",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -80, y = -50}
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
                    role = 10007,
                    fadeIn = 0.5,
                    fadePos = "center"

                },
                -- {
                --     role = 10007,
                --     state = "smile"
                -- },
                {
                    delay = 1.0
                },
            }
        },
        -- 这是我第一次来酒吧，也可以说是第一次喝酒。
        {
            role = 10007,
            say = "story_801451_001"
        },
        -- 比起酒来我更喜欢果汁呢，因为水果就像花一样，是色彩缤纷的样子，又有花香一样的甘美。
        {
            role = 10007,
            say = "story_801451_002"
        },
        -- 以前，我很喜欢去想象，想象这样的甜美会拥有怎样的颜色，那颜色又有多么绚烂多姿。
        {
            role = 10007,
            say = "story_801451_003"
        },
        -- 虽然现在的我已经不需要这样的想象，但亲眼看着漂亮的果汁在杯子里流动依旧是我的小爱好。
        {
            role = 10007,
            say = "story_801451_004"
        },
        -- 不过我也很喜欢尝试新的东西呢，比如试试队长亲手调制的酒，我想那一定会是最漂亮的颜色。
        {
            role = 10007,
            say = "story_801451_005",
            -- state = "happy"
        },
        -- 帮我调制一杯“幸福悲伤”吧，幸福与悲伤都是我珍藏的过往，听上去是和我很相配的酒呢。
        {
            role = 10007,
            say = "story_801451_006",
            -- state = "smile"
        },
    },
}
