-- 言弹提示剧情4

return {
    title = "story_800519_title",
    desc = "story_800519_desc",
    chapter_id = "800519",
    Controller = "DRCtrl",
    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        [10031] = {
            role_id = 10031,
            model = 0,
            name = "story_role_name_800502",
            sex = 1
        },
        [10032] = {
            role_id = 10032,
            model = 0,
            name = "story_role_name_800504",
            sex = 1
        },
        [10033] = {
            role_id = 10033,
            model = 0,
            name = "story_role_name_800503",
            sex = 1
        },
        [20006] = {
            role_id = 20006,
            model = 0,
            name = "story_role_name_800501",
            sex = 2
        },
        [10021] = {
            role_id = 10021,
            model = 0,
            name = "story_role_name_800506",
            sex = 1
        },
        [40100] = {
            role_id = 10029,
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            sex = 1
        },
    },
    -- 角色ID暂用：
    -- 10031：雾切
    -- 10032：瑟蕾丝
    -- 10033：江之岛
    -- 20006：苗木
    -- 10021：小仓奏
    -- 30001：DoraDora
    -- 10016：店员
    -- 40100：黑白熊
    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    scene = "dr_prologue_bg05",
                    transition = "blur",
                    time = 1.5
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "DRSayDialog"
                },
                {
                    delay = 1.5
                },
            }
        },
        -- 角色入场：苗木
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 20006,
                    fadePos = "center",
                    state = "smile",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20006,
            say = "DR_ACTIVITY_BULLET_GET_STORY4",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    roleVoice = "8011",
                    role = 20006
                },
            }
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20006
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    scene = "",
                    transition = "black",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        }
    }
}