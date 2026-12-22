return {
    title = "story_801303_title",
    desc = "story_801303_desc",
    chapter_id = "801303",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    -- 旁白 = 0
    -- 我 = 1
    -- V = 1004801
    -- 持枪士兵A = 40001
    -- 持枪士兵B = 40002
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
        [10048] = {
            role_id = 10048,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -470, y = 0 },
            custom = "story_role_10048_a",
            custom_head = true
        },
        [1004801] = {
            role_id = 10048,
            name = "story_role_name_801315",
            sex = 1,
            scale = { x = 1.6, y = 1.6 },
            offset = { x = -760, y = -900 },
            custom = "story_role_10048_a",
            custom_head = true
        },
        -- 黑衣人ABC
        [40001] = {
            role_id = 40001,
            sex = 2,
            name = "story_role_name_801312",
            scale = { x = 1.1, y = 1.1 },
            offset = { x = 0, y = -300 },
            custom = "35rd_npc_2"
        },
        [40002] = {
            role_id = 40002,
            sex = 2,
            name = "story_role_name_801313",
            scale = { x = 1.1, y = 1.1 },
            offset = { x = 0, y = -300 },
            custom = "35rd_npc_2"
        },
        [4000201] = {
            role_id = 40002,
            sex = 2,
            name = "story_role_name_801313",
            scale = { x = 1.1, y = 1.1 },
            offset = { x = 0, y = -300 },
            custom = "35rd_npc_2"
        },
        [4000202] = {
            role_id = 40002,
            sex = 2,
            name = "story_role_name_801313",
            scale = { x = 1.1, y = 1.1 },
            offset = { x = 0, y = -300 },
            custom = "35rd_npc_2"
        },
    },
    StoryStart = {
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0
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
                    scene = "bg_8013_5",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2.5
                },
                {
                    fadeIn = 1,
                    role = 40001,
                    fadePos = "left_1",
                },
                {
                    fadeIn = 1,
                    role = 40002,
                    fadePos = "right_1"
                },
                {
                    delay = 1.5
                },
                {
                    soundEffect = "se_glock_fire_auto"
                },
                {
                    delay = 3.5
                }
            }
        },
        {
            role = 40001,
            say = "story_801303_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        {
            role = 40002,
            say = "story_801303_002"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 40002,
                    time = 1
                },
                {
                    move = "right_4",
                    role = 40001,
                    time = 1
                },
                {
                    fadeOut = 1,
                    role = 40002
                },
                {
                    fadeOut = 1,
                    role = 40001
                },
                {
                    delay = 1.5
                },
                {
                    fadeIn = 0,
                    role = 1004801,
                    fadePos = "left_4",
                    state = "a/a12"
                },
                {
                    move = "left_2",
                    role = 1004801,
                    time = 0.5
                },
                {
                    delay = 1
                },
                {
                    move = "center",
                    role = 1004801,
                    time = 0.5
                },
                {
                    bgm = "amb_forset_terrorSE",
                    time = 2
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 1004801,
            say = "story_801303_003"
        },
        {
            menu = {
                {
                    text = "story_801303_004",
                    jump = "Story_005"
                }
            }
        }
    },
    Story_005 = {
        {
            role = 1,
            say = "story_801303_005"
        },
        -- todo:item-cg
        {
            role = 1,
            say = "story_801303_006"
        },
        {
            role = 1004801,
            say = "story_801303_007",
            nameInject = true,
            state = "a/a14",
            fontSize = 48,
            commends = {
                {
                    action = "shake",
                    role = 1004801,
                    time = 0.3,
                    count = 10
                },
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_8"
                }
            }
        },
        {
            role = 0,
            say = "story_801303_008",
            fontSize = 36,
            commends = {
                {
                    role = 1004801,
                    state = "a/a15"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801303_009",
                    jump = "Story_010"
                }
            }
        }
    },
    Story_010 = {
        {
            role = 1,
            say = "story_801303_010"
        },
        {
            role = 1,
            say = "story_801303_011"
        },
        {
            role = 1004801,
            say = "story_801303_012",
            state = "a/a12",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_10"
                }
            }
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 1004801,
                    time = 0.7
                },
                {
                    fadeOut = 0.7,
                    role = 1004801
                },
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 1.5
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        }
    }
}
