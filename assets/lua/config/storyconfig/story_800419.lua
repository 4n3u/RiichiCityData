-- 角色已标识
-- 诺艾尔 - 第三章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化

return {
    title = "story_800419_title",
    desc = "story_800419_desc",
    chapter_id = "800419",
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
    -- 10001：白河萤
    -- 10002：陵祈
    -- 10003：克罗艾
    -- 10028：诺埃尔
    -- 10005：母亲
    -- 10006：女高中生
    -- 10007：小孩
    -- 10008：女大学生
    -- 20001：健
    -- 20002：教授
    -- 20003：青年
    -- 20004：前辈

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
            say = "story_800419_001",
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
            commends = {
                {
                    scene = "bg_mo_char4_ep3_1",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10028,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10028,
            say = "story_800419_002",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep3_001",
                    role = 10028
                },
                {
                    bgm = "bgm_mo_Fairy",
                    loopStart = 16.32,
                    loopEnd = 97.519,
                    time = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800419_003"
        },
        {
            role = 0,
            say = "story_800419_004"
        },
        {
            role = 0,
            say = "story_800419_005"
        },
        {
            role = 0,
            say = "story_800419_006"
        },
        {
            role = 10028,
            say = "story_800419_007",
            state = "angry",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep3_002",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800419_008"
        },
        {
            role = 10028,
            say = "story_800419_009",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep3_003",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800419_010"
        },
        {
            role = 0,
            say = "story_800419_011"
        },
        {
            role = 0,
            say = "story_800419_012"
        },
        {
            role = 10028,
            say = "story_800419_013",
            state = "happy",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep3_004",
                    role = 10028
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800419_014",
                    jump = "Story_015"
                }
            }
        }
    },
    Story_015 = {
        {
            role = 10028,
            say = "story_800419_015",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep3_005",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800419_016"
        },
        {
            role = 0,
            say = "story_800419_017"
        },
        {
            role = 10028,
            say = "story_800419_018",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep3_006",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800419_019"
        },
        {
            role = 0,
            say = "story_800419_020"
        },
        {
            role = 10028,
            say = "story_800419_021",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep3_007",
                    role = 10028
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800419_022",
                    jump = "Story_023"
                }
            }
        }
    },
    Story_023 = {
        {
            role = 10028,
            say = "story_800419_023",
            state = "shy",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep3_008",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800419_024"
        },
        {
            role = 0,
            say = "story_800419_025"
        },
        {
            role = 10028,
            say = "story_800419_026",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep3_009",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800419_027"
        },
        {
            role = 10028,
            say = "story_800419_028",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep3_010",
                    role = 10028
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800419_029",
                    jump = "Story_030"
                }
            }
        }
    },
    Story_030 = {
        {
            role = 10028,
            say = "story_800419_030",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep3_011",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800419_031"
        },
        {
            role = 10028,
            say = "story_800419_032",
            state = "however",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep3_012",
                    role = 10028
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800419_033",
                    jump = "Story_034"
                }
            }
        }
    },
    Story_034 = {
        {
            role = 0,
            say = "story_800419_033"
        },
        {
            role = 0,
            say = "story_800419_034"
        },
        {
            role = 0,
            say = "story_800419_035"
        },
        {
            role = 0,
            say = "story_800419_036"
        },
        {
            role = 10028,
            say = "story_800419_037",
            state = "happy",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep3_013",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800419_038"
        },
        {
            role = 0,
            say = "story_800419_039"
        },
        {
            role = 0,
            say = "story_800419_040"
        },
        {
            role = 10028,
            say = "story_800419_041",
            state = "shy",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep3_014",
                    role = 10028
                }
            }
        },
         -- 做一个黑屏的退场
         {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10028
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