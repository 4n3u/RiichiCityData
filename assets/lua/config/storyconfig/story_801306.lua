return {
    title = "story_801306_title",
    desc = "story_801306_desc",
    chapter_id = "801306",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 旁白 = 0
    -- 我 = 1
    -- V = 10048
    -- 持枪士兵A = 40001
    -- 持枪士兵B = 40002
    -- 科研人员 = 40003
    -- 被侵蚀的少女（米娅） = 40004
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
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1.6, y = 1.6 },
            offset = { x = -760, y = -900 },
            custom = "story_role_10048_a",
            custom_head = true
        },
        [1004802] = {
            role_id = 10048,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -470, y = -160 },
            custom = "story_role_10048_a",
            custom_head = true
        },
        [100481] = {
            role_id = 10048,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -470, y = 0 },
            custom = "story_role_10048_b",
            custom_head = true
        },
        [1004811] = {
            role_id = 10048,
            name = "story_role_name_801302",
            sex = 1,
            scale = { x = 1.6, y = 1.6 },
            offset = { x = -760, y = -900 },
            custom = "story_role_10048_b",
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
        [40004] = {
            role_id = 40004,
            name = "story_role_name_801002",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -20, y = -50},
            custom = "35rd_npc_3"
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
                    scene = "bg_8013_8",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_event_35rd_1",
                    time = 2
                },
                {
                    delay = 2.5
                },
                {
                    fadeIn = 0.5,
                    role = 40001,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.5,
                    role = 40002,
                    fadePos = "right_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 40001,
            say = "story_801306_001",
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
            say = "story_801306_002"
        },
        {
            role = 40002,
            say = "story_801306_003"
        },
        {
            role = 40001,
            say = "story_801306_004"
        },
        {
            role = 40001,
            say = "story_801306_005"
        },
        {
            commends = {
                {
                    soundEffect = "se_glock_fire"
                },
                {
                    filter = "white",
                    color = { 172, 20, 20, 1 },
                    time = 0.3,
                    layer = "forward"
                },
                {
                    delay = 0.5
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 0.5
                },
                {
                    action = "shake",
                    role = 40002,
                    time = 0.3,
                    count = 10
                },
                {
                    move = "right_down_1",
                    time = 0.5,
                    role = 40002,
                },
                {
                    fadeOut = 0.5,
                    role = 40002
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 40001,
            say = "story_801306_006"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 40004,
                    fadePos = "left_2"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 40004,
            say = "story_801306_007",
            sayRoleName = "story_role_name_0"
        },
        {
            role = 40001,
            say = "story_801306_008",
            commends = {
                {
                    move = "center",
                    role = 40001,
                    time = 0.3
                }
            }
        },
        {
            commends = {
                {
                    action = "shake",
                    role = 40001,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    soundEffect = "se_story_heart"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 40001,
            say = "story_801306_009"
        },
        {
            commends = {
                {
                    soundEffect = "se_glock_fire"
                },
                {
                    filter = "white",
                    color = { 172, 20, 20, 1 },
                    time = 0.3,
                    layer = "forward"
                },
                {
                    delay = 0.5
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 40001
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 40004,
            say = "story_801306_010"
        },
        {
            commends = {
                {
                    move = "center",
                    role = 40004,
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    move = "right_2",
                    role = 40004,
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    move = "right_4",
                    role = 40004,
                    time = 1
                },
                {
                    fadeOut = 1,
                    role = 40004
                },
                {
                    delay = 1.5
                },
                {
                    fadeIn = 0.5,
                    role = 10048,
                    fadePos = "center",
                    state = "a/a4"
                },
                {
                    delay = 0.7
                },
                {
                    move = "right_1",
                    role = 10048,
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    move = "center",
                    role = 10048,
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801306_011",
                    jump = "Story_012"
                }
            }
        }
    },
    Story_012 = {
        {
            role = 10048,
            say = "story_801306_012",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_10"
                }
            }
        },
        {
            role = 0,
            say = "story_801306_013"
        },
        {
            role = 0,
            say = "story_801306_014"
        },
        {
            menu = {
                {
                    text = "story_801306_015",
                    jump = "Story_016"
                }
            }
        }
    },
    Story_016 = {
        {
            role = 1,
            say = "story_801306_016"
        },
        {
            role = 10048,
            say = "story_801306_017",
            state = "a/a7"
        },
        {
            menu = {
                {
                    text = "story_801306_018",
                    jump = "Story_019"
                }
            }
        }
    },
    Story_019 = {
        {
            role = 10048,
            say = "story_801306_019"
        },
        {
            role = 10048,
            say = "story_801306_020"
        },
        {
            role = 10048,
            say = "story_801306_021",
            state = "a/a1"
        },
        {
            role = 10048,
            say = "story_801306_022"
        },
        {
            role = 10048,
            say = "story_801306_023"
        },
        {
            role = 10048,
            say = "story_801306_024"
        },
        {
            role = 0,
            say = "story_801306_025"
        },
        {
            role = 0,
            say = "story_801306_026"
        },
        {
            role = 10048,
            say = "story_801306_027",
            state = "a/a5",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_3"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_801306_028",
                    jump = "Story_029"
                }
            }
        }
    },
    Story_029 = {
        {
            role = 1,
            say = "story_801306_029"
        },
        {
            role = 10048,
            say = "story_801306_030",
            state = "a/a2",
            commends = {
                {
                    role = 10048,
                    roleVoice = "storyVoice_10048_14"
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.7,
                    role = 10048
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
                    time = 2
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    delay = 2.5
                }
            }
        }
    }
}
