return {
    title = "story_800894_title",
    desc = "story_800894_desc",
    chapter_id = "800894",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        -- 旁白
        [0] = {
            role_id = 0,
            sex = 2
        },
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 0.85, y = 0.85},
            offset = {x = -110, y = -50}
        },
        -- 冈部伦太郎
        [20007] = {
            role_id = 20007,
            sex = 2,
            scale = {x = 0.83,y = 0.83},
            offset = {x = -180, y = 0}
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
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    delay = 0.1
                },
            }
        },
        {
            role = 0,
            say = "story_800894_001",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800894_002",
                    jump = "Story_004_1"
                },
                {
                    text = "story_800894_003",
                    jump = "Story_004_2"
                },
            }
        }
    },
    Story_004_1 = {
        {
            commends = {
                {
                    fadeIn = 0.7,
                    role = 20007,
                    fadePos = "center"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 20007,
            say = "story_800894_004",
            state = "shy"
        },
        {
            role = 20007,
            say = "story_800894_005"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 20007,
                    time = 0.5
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800894_006"
        },
    },
    Story_004_2 = {
        {
            commends = {
                {
                    fadeIn = 0.7,
                    role = 20007,
                    fadePos = "center"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 20007,
            say = "story_800894_004",
            state = "shy"
        },
        {
            role = 20007,
            say = "story_800894_005"
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 20007,
                    time = 0.5
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800894_006"
        },
    }
}