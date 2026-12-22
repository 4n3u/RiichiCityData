return {
    title = "story_800811_title",
    desc = "story_800811_desc",
    chapter_id = "800811",
    chapter_unlock = "story_800811_unlock",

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
        -- 冈部伦太郎
        [2000701] = {
            role_id = 20007,
            sex = 2,
            custom = "npc_2000701",
            scale = {x = 0.78,y = 0.78},
            offset = {x = -60, y = -35}
        },
        -- 牧濑红莉栖
        [10037] = {
            role_id = 10037,
            sex = 1,
            scale = {x = 0.91,y = 0.91},
            offset = {x = -150, y = -60}
        },
        -- 椎名真由理
        [10038] = {
            role_id = 10038,
            sex = 1,
            scale = {x = 0.88,y = 0.88},
            offset = {x = -110, y = -90}
        },
        -- 冈部伦太郎&牧濑红莉栖
        [99999] = {
            role_id = 0,
            sex = 1,
            name = "story_role_name_800808"
        },
        [41004] = {
            role_id = 41004,
            sex = 1,
            name = "story_role_name_800809"
        }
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
                    scene = "dr_prologue_bg02",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800811_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "BGM_SG_Cycle",
                    time = 2
                }
            }
        },
        {
            role = 41004,
            say = "story_800811_002"
        },
        {
            role = 20007,
            say = "story_800811_003",
            bubble = "say",
        },
        {
            role = 41004,
            say = "story_800811_004",
        },
        {
            role = 20007,
            say = "story_800811_005"
        },
        {
            role = 20007,
            say = "story_800811_006"
        },
        {
            role = 20007,
            say = "story_800811_007"
        },
        {
            role = 20007,
            say = "story_800811_008"
        },
        {
            role = 20007,
            say = "story_800811_009"
        },
        {
            role = 41004,
            say = "story_800811_010"
        },
        {
            role = 20007,
            say = "story_800811_011",
            state = "angry",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 20007,
            say = "story_800811_012"
        },
        {
            role = 20007,
            say = "story_800811_013"
        },
        {
            role = 20007,
            say = "story_800811_014"
        },
        {
            role = 20007,
            say = "story_800811_015",
            state = "shy"
        },
        {
            role = 41004,
            say = "story_800811_016"
        },
        {
            role = 41004,
            say = "story_800811_017"
        },
        {
            role = 41004,
            say = "story_800811_018"
        },
        {
            role = 20007,
            say = "story_800811_019",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800811_020",
            state = "normal"
        },
        {
            role = 20007,
            say = "story_800811_021",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 41004,
            say = "story_800811_022"
        },
        {
            role = 20007,
            say = "story_800811_023"
        },
        {
            role = 20007,
            say = "story_800811_024"
        },
        {
            role = 20007,
            say = "story_800811_025",
            state = "angry"
        },
        {
            role = 41004,
            say = "story_800811_026"
        },
        {
            role = 20007,
            say = "story_800811_027",
            state = "shy"
        },
        {
            role = 41004,
            say = "story_800811_028"
        },
        {
            role = 41004,
            say = "story_800811_029"
        },
        {
            role = 20007,
            say = "story_800811_030",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800811_031",
            state = "smile"
        },
        {
            role = 41004,
            say = "story_800811_032"
        },
        {
            role = 41004,
            say = "story_800811_033"
        },
        {
            role = 20007,
            say = "story_800811_034",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800811_035"
        },
        {
            role = 10037,
            say = "story_800811_036"
        },
        {
            role = 0,
            say = "story_800811_037"
        },
        {
            role = 10037,
            say = "story_800811_038"
        },
        {
            role = 10037,
            say = "story_800811_039"
        },
        {
            role = 20007,
            say = "story_800811_040",
            state = "shy"
        },
        {
            role = 0,
            say = "story_800811_041"
        },
        {
            role = 41004,
            say = "story_800811_042"
        },
        {
            role = 20007,
            say = "story_800811_043",
            state = "smile"
        },
        {
            role = 20007,
            say = "story_800811_044",
            state = "shy"
        },
        {
            role = 41004,
            say = "story_800811_045"
        },
        {
            role = 20007,
            say = "story_800811_046",
            state = "smile"
        },
        {
            role = 20007,
            say = "story_800811_047"
        },
        {
            role = 20007,
            say = "story_800811_048",
            state = "shy"
        },
        {
            role = 10037,
            say = "story_800811_049",
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    action = "shake",
                    role = 20007,
                    time = 0.3,
                    count = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800811_050",
            commends = {
                {
                    role = 20007,
                    state = "angry"
                }
            }
        },
        {
            role = 20007,
            say = "story_800811_051"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 20007,
                    time = 0.5,
                    effect = "ruin"
                },
                {
                    delay = 0.7
                },
                
            }
        },
        {
            role = 41004,
            say = "story_800811_052"
        },
        {
            role = 0,
            say = "story_800811_053"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    fadeOut = 0.3,
                    role = 20007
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
    },


}