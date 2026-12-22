-- 角色已标识
-- 萤 - 第一章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化
-- 语音添加


return {
    title = "story_800402_title",
    desc = "story_800402_desc",
    chapter_id = "800402",
    Controller = "MoStoryCtrl",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        [10025] = {
            role_id = 10025,
            name = "story_role_name_800401"
        },
        [10026] = {
            role_id = 10026,
            name = "story_role_name_800402"
        },
        [10027] = {
            role_id = 10027,
            name = "story_role_name_800403"
        },
        [10028] = {
            role_id = 10028,
            name = "story_role_name_800404"
        }
    },

    -- 角色ID暂用：
    -- 10025：白河萤
    -- 10002：陵祈
    -- 10003：克罗艾
    -- 10004：诺埃尔
    -- 20001：健

    StoryStart = {
        -- 入场 - 黑屏处理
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
                    setSayDialog = "MoSayDialog"
                },
                {
                    delay = 1.3
                },
            }
        },
        {
            role = 0,
            say = "story_800402_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        -- 角色和场景入场
        {
            commends = {
                {
                    scene = "bg_mo_char1_ep1_1",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10025,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10025,
            say = "story_800402_002",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep1_001",
                    role = 10025
                },
                {
                    bgm = "bgm_mo_With_memories_LP",
                    loopStart = 10.324,
                    loopEnd = 178.773,
                    time = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800402_003"
        },
        {
            role = 0,
            say = "story_800402_004"
        },
        {
            role = 0,
            say = "story_800402_005"
        },
        {
            role = 0,
            say = "story_800402_006"
        },
        {
            role = 0,
            say = "story_800402_007"
        },
        {
            role = 0,
            say = "story_800402_008"
        },
        {
            role = 0,
            say = "story_800402_009"
        },
        {
            role = 0,
            say = "story_800402_010"
        },
        {
            role = 0,
            say = "story_800402_011"
        },
        {
            menu = {
                {
                    text = "story_800402_012",
                    jump = "Story_013"
                }
            }
        }
    },
    Story_013 = {
        {
            role = 0,
            say = "story_800402_013"
        },
        {
            menu = {
                {
                    text = "story_800402_014",
                    jump = "Story_015"
                }
            }
        }
    },
    Story_015 = {
        {
            role = 0,
            say = "story_800402_015"
        },
        {
            role = 10025,
            say = "story_800402_016",
            bubble = "shock",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep1_002",
                    role = 10025
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800402_017",
                    jump = "Story_018"
                }
            }
        }
    },
    Story_018 = {
        {
            role = 10025,
            say = "story_800402_018",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep1_003",
                    role = 10025
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800402_019",
                    jump = "Story_020"
                }
            }
        }
    },
    Story_020 = {
        {
            role = 10025,
            say = "story_800402_020",
            bubble = "happy",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep1_004",
                    role = 10025
                }
            }
        },
        {
            role = 0,
            say = "story_800402_021",
            commends = {
                {
                    pauseBgm = true,
                    time = 3
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800402_022",
                    jump = "Story_023"
                }
            }
        }
    },
    Story_023 = {
        {
            role = 10025,
            say = "story_800402_023",
            state = "normal",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep1_005",
                    role = 10025
                }
            }
        },
        {
            role = 10025,
            say = "story_800402_024",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep1_006",
                    role = 10025
                },
                {
                    bgm = "bgm_mo_Palpitation_AfterRain",
                    loopStart = 3.306,
                    loopEnd = 146.814,
                    time = 3
                }
            }
        },
        {
            role = 10025,
            say = "story_800402_025",
            bubble = "kirakira",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep1_007",
                    role = 10025
                }
            }
        },
        {
            role = 0,
            say = "story_800402_026",
        },
        {
            role = 10025,
            say = "story_800402_027",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep1_008",
                    role = 10025
                }
            }
        },
        {
            role = 0,
            say = "story_800402_028"
        },
        {
            role = 0,
            say = "story_800402_029"
        },
        {
            role = 0,
            say = "story_800402_030"
        },
        {
            role = 0,
            say = "story_800402_031"
        },
        {
            role = 0,
            say = "story_800402_032"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10025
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