-- 角色已标识
-- 萤 - 第四章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化

return {
    title = "story_800405_title",
    desc = "story_800405_desc",
    chapter_id = "800405",
    Controller = "MoStoryCtrl",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        [10025] = {
            role_id = 10025,
            name = "story_role_name_800401",
            skin_id = 1002502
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
    -- 20002：教授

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
            say = "story_800405_001",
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
            role = 0,
            say = "story_800405_002",
            commends = {
                {
                    bgm = "bgm_umikaze",
                    time = 3
                },
                {
                    scene = "bg_mo_plot_bg_icon_black",
                    transition = "blur",
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_800405_003"
        },
        {
            role = 0,
            say = "story_800405_004"
        },
        {
            role = 0,
            say = "story_800405_005"
        },
        {
            role = 0,
            say = "story_800405_006"
        },
        {
            role = 0,
            say = "story_800405_007"
        },
        {
            role = 0,
            say = "story_800405_008"
        },
        {
            role = 0,
            say = "story_800405_009",
            commends = {
                {
                    scene = "black",
                    transition = "blur",
                    time = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800405_010",
            commends = {
                {
                    pauseBgm = true,
                    time = 3
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_mo_char1_ep4_2",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_800405_011"
        },
        {
            role = 0,
            say = "story_800405_012"
        },
        {
            role = 0,
            say = "story_800405_013"
        },
        {
            role = 0,
            say = "story_800405_014",
            commends = {
                {
                    scene = "black",
                    transition = "blur",
                    time = 2
                }
            }
        },
        {
            role = 0,
            say = "story_800405_015"
        },
        {
            role = 0,
            say = "story_800405_016"
        },
        {
            role = 0,
            say = "story_800405_017"
        },
        {
            role = 0,
            say = "story_800405_018",
            commends = {
                {
                    bgm = "bgm_mo_Palpitation_AfterRain",
                    loopStart = 3.306,
                    loopEnd = 146.814,
                    time = 3
                }
            }
        },
        -- CG插入

        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    scene = "cg_mo_10025",
                    transition = "white",
                    time = 4
                },
                {
                    shot = {
                        {
                            path = {42},
                            type = "curve",
                            time = 0,
                            focal = 1.7
                        }
                    }
                },
                {
                    delay = 2
                }
            }
        },
        {
            commends = {
                {
                    shot = {
                        {
                            path = {42,41},
                            type = "curve",
                            time = 4,
                            focal = 1.7
                        }
                    }
                },
                {
                    delay = 3.5
                }
            }
        },
        {
            commends = {
                {
                    shot = {
                        {
                            path = {133},
                            focal = 2,
                            time = 0,
                            type = "curve"
                        },
                        {
                            path = {133,144},
                            focal = 2,
                            time = 4,
                            type = "curve"
                        }
                    }
                },
                {
                    delay = 3.5
                }
            }
        },
        {
            commends = {
                {
                    shot = {
                        {
                            path = {197},
                            focal = 2,
                            time = 0,
                            type = "curve"
                        },
                        {
                            path = {197,186},
                            focal = 2,
                            time = 4,
                            type = "curve"
                        }
                    }
                },
                {
                    delay = 3.5
                }
            }
        },
        {
            commends = {
                {
                    shot = {
                        {
                            path = {0},
                            focal = 1.2,
                            time = 0,
                        },
                        {
                            path = {0},
                            focal = 1,
                            time = 3,
                        }
                    }
                },
                {
                    delay = 3.5
                }
            }
        },
        {
            role = 0,
            say = "story_800405_019",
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
            role = 0,
            say = "story_800405_020"
        },
        {
            role = 0,
            say = "story_800405_021"
        },
        {
            role = 0,
            say = "story_800405_022"
        },
        {
            role = 0,
            say = "story_800405_023"
        },
        {
            role = 0,
            say = "story_800405_024"
        },
        {
            role = 0,
            say = "story_800405_025"
        },
        {
            role = 10025,
            say = "story_800405_026",
            commends = {
                {
                    roleVoice = "vo_mo_char1_ep4_001",
                    role = 10025
                }
            }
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