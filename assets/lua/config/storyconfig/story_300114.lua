return {
    chapter_id = "300114",
    -- Controller = "MoStoryCtrl",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 0.85, y = 0.85},
            offset = {x = -110, y = -50}
        },
        -- 三宅
        [10002] = {
            role_id = 10002,
            name = "role_name_10002",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -140, y = -100}
        },
        [10006] = {
            role_id = 10006,
            name = "role_name_10006",
            sex = 1,
            scale = {x = 1.05,y = 1.05},
            offset = {x = -130, y = -40}
        },
        [0] = {
            role_id = 0,
            sex = 2
        },
    },

    StoryStart = {
        {
            commends = {
                {
                    viewColor = {0,0,0,0}
                },
                {
                    sceneColor = {0,0,0,0.75}
                },
                {
                    setSayDialog = "GuideSayDialog",
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.4,
                    role = 10006,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10006,
            say = "guide_new_study_12010"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10006
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.4,
                    role = 10002,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10002,
            say = "guide_new_study_12011"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10002
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.4,
                    role = 10001,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "guide_new_study_12012"
        },
        {
            menu = {
                {
                    text = "guide_new_study_12013",
                    jump = "Story_014"
                },
            }
        },
    },
    Story_014 = {
        {
            role = 10001,
            say = "guide_new_study_12014"
        },
        {
            menu = {
                {
                    text = "guide_new_study_12015",
                    jump = "Story_016"
                },
            }
        }
    },
    Story_016 = {
        {
            role = 10001,
            say = "guide_new_study_12016"
        },
    },
}