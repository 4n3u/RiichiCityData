-- 角色已标识
-- 诺艾尔 - 第四章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化

return {
    title = "story_800420_title",
    desc = "story_800420_desc",
    chapter_id = "800420",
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
        },
        [99999] = {
            role_id = 10028,
            skin_id = 1002802,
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
            say = "story_800420_001",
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
                    scene = "bg_mo_char4_ep4_1",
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
            say = "story_800420_002",
            commends = {
                {
                    bgm = "bgm_doubt",
                    time = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800420_003"
        },
        {
            role = 0,
            say = "story_800420_004"
        },
        {
            role = 0,
            say = "story_800420_005"
        },
        {
            role = 0,
            say = "story_800420_006"
        },
        {
            role = 0,
            say = "story_800420_007"
        },
        {
            role = 0,
            say = "story_800420_008"
        },
        {
            role = 10028,
            say = "story_800420_009",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep4_001",
                    role = 10028
                }
            }
        },
        {
            role = 10028,
            say = "story_800420_010",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep4_002",
                    role = 10028
                },
            }
        },
        {
            role = 0,
            say = "story_800420_011",
            
        },
        {
            commends = {
                {
                    scene = "black",
                    transition = "blur",
                    time = 2
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 3
                }
            }
        },
        {
            role = 10028,
            say = "story_800420_012",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep4_003",
                    role = 10028
                },
                {
                    setSayDialog = "NarrationSayDialog"
                },
                {
                    delay = 3
                }
            }
        },
        {
            commends = {
                {
                    setSayDialog = "MoSayDialog"
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    scene = "cg_mo_10028",
                    transition = "blur",
                    time = 2
                },
                {
                    shot = {
                        {
                            path = {78},
                            type = "curve",
                            time = 0,
                            focal = 2
                        },
                        {
                            path = {78,111},
                            type = "curve",
                            time = 4,
                            focal = 2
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
                    scene = "black",
                    transition = "blur",
                    time = 1.2
                },
                {
                    delay = 1.2
                }
            }
        },
        {
            commends = {
                {
                    scene = "cg_mo_10028",
                    transition = "blur",
                    time = 1.2
                },
                {
                    shot = {
                        {
                            path = {203},
                            focal = 2,
                            time = 0,
                            type = "curve"
                        },
                        {
                            path = {203,170},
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
                    scene = "black",
                    transition = "blur",
                    time = 1.2
                },
                {
                    delay = 1.2
                }
            }
        },
        {
            commends = {
                {
                    scene = "cg_mo_10028",
                    transition = "blur",
                    time = 1.2
                },
                {
                    shot = {
                        {
                            path = {44},
                            focal = 2,
                            time = 0,
                            type = "curve"
                        },
                        {
                            path = {44,77},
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
                    scene = "black",
                    transition = "blur",
                    time = 1.2
                },
                {
                    delay = 1.2
                }
            }
        },
        {
            commends = {
                {
                    scene = "cg_mo_10028",
                    transition = "blur",
                    time = 1.2
                },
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
            say = "story_800420_013",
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
            say = "story_800420_014"
        },
        {
            role = 0,
            say = "story_800420_015",
            commends = {
                {
                    pauseBgm = true,
                    time = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800420_016"
        },
        {
            role = 0,
            say = "story_800420_017"
        },
        {
            role = 0,
            say = "story_800420_018"
        },
        {
            role = 0,
            say = "story_800420_019",
            commends = {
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
            say = "story_800420_020"
        },
        {
            role = 0,
            say = "story_800420_021"
        },
        {
            role = 0,
            say = "story_800420_022"
        },
        {
            role = 0,
            say = "story_800420_023"
        },
        {
            role = 0,
            say = "story_800420_024"
        },
        {
            role = 0,
            say = "story_800420_025"
        },
        {
            role = 0,
            say = "story_800420_026"
        },
        {
            role = 0,
            say = "story_800420_027"
        },
        {
            role = 0,
            say = "story_800420_028"
        },
        {
            role = 0,
            say = "story_800420_029"
        },
        {
            role = 99999,
            say = "story_800420_030",
            commends = {
                {
                    roleVoice = "vo_mo_char4_ep4_004",
                    role = 10028
                }
            }
        },
        {
            role = 0,
            say = "story_800420_031"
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