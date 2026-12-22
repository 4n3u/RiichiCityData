-- 角色已标识
-- 诺艾尔 - 第一章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化

return {
    title = "story_800417_title",
    desc = "story_800417_desc",
    chapter_id = "800417",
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
            say = "story_800417_001",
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
                    scene = "bg_mo_char4_ep1_1",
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
                    fadePos = "center"
                }
            }
        },
        {
            role = 10028,
            say = "story_800417_002",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep1_001",
                    role = 10028
                },
                {
                    bgm = "bgm_mo_Fairy",
                    time = 3,
                    loopStart = 16.32,
                    loopEnd = 97.519,
                }
            }
        },
        {
            role = 0,
            say = "story_800417_003"
        },
        {
            menu = {
                {
                    text = "story_800417_004",
                    jump = "Story_005"
                }
            }
        }
    },
    Story_005 = {
        {
            role = 10028,
            say = "story_800417_005",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep1_002",
                    role = 10028
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800417_006",
                    jump = "Story_007"
                }
            }
        }
    },
    Story_007 = {
        {
            role = 0,
            say = "story_800417_007"
        },
        {
            role = 0,
            say = "story_800417_008"
        },
        {
            role = 0,
            say = "story_800417_009"
        },
        {
            role = 10028,
            say = "story_800417_010",
            bubble = "hubbub",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep1_003",
                    role = 10028
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800417_011",
                    jump = "Story_012"
                }
            }
        }
    },
    Story_012 = {
        {
            role = 0,
            say = "story_800417_012"
        },
        {
            role = 0,
            say = "story_800417_013"
        },
        {
            role = 0,
            say = "story_800417_014"
        },
        {
            role = 0,
            say = "story_800417_015"
        },
        {
            role = 10028,
            say = "story_800417_016",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep1_004",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800417_017"
        },
        {
            role = 0,
            say = "story_800417_018"
        },
        {
            role = 0,
            say = "story_800417_019"
        },
        {
            role = 10028,
            say = "story_800417_020",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep1_005",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800417_021"
        },
        {
            role = 10028,
            say = "story_800417_022",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep1_006",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800417_023"
        },
        {
            role = 0,
            say = "story_800417_024"
        },
        {
            role = 0,
            say = "story_800417_025"
        },
        {
            role = 0,
            say = "story_800417_026"
        },
        {
            role = 0,
            say = "story_800417_027"
        },
        {
            role = 10028,
            say = "story_800417_028",
            state = "happy",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep1_007",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800417_029"
        },
        {
            role = 0,
            say = "story_800417_030"
        },
        {
            role = 0,
            say = "story_800417_031"
        },
        {
            role = 0,
            say = "story_800417_032"
        },
        {
            role = 0,
            say = "story_800417_033"
        },
        {
            role = 0,
            say = "story_800417_034"
        },
        {
            role = 0,
            say = "story_800417_035"
        },
        {
            role = 10028,
            say = "story_800417_036",
            state = "smile",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep1_008",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800417_037"
        },
        {
            role = 0,
            say = "story_800417_038"
        },
        {
            role = 0,
            say = "story_800417_039"
        },
        {
            role = 0,
            say = "story_800417_040"
        },
        {
            role = 0,
            say = "story_800417_041"
        },
        {
            role = 0,
            say = "story_800417_042"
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