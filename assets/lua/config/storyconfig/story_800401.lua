-- 角色已标识
-- 序章
-- 场景添加 - 完成
-- BGM添加
-- 角色入场与退场
-- 角色入场与动作
-- 场景切换优化

return {
    title = "story_800401_title",
    desc = "story_800401_desc",
    chapter_id = "800401",
    Controller = "MoStoryCtrl",

    -- 角色ID暂用：
    -- 10025：白河萤
    -- 10026：陵祈
    -- 10027：克罗艾
    -- 10028：诺埃尔
    Actors = {
        [99999] = {
            role_id = 0,
            name = "role_name_800420",
            sex = 1
        },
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
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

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
            role = 10025,
            say = "story_800401_001",
            commends = {
                {
                    roleVoice = "vo_mo_op_001",
                    role = 10025
                }
            }
        },
        -- 场景出现+延迟
        {
            commends = {
                {
                    scene = "bg_mo_op1",
                    transition = "blur",
                    time = 2
                },
                {
                    shot = {
                        {
                            path = {83},
                            typer = "line",
                            time = 0,
                            focal = 1.2
                        },
                    }
                },
                {
                    bgm = "bgm_mo_Palpitation_AfterRain",
                    loopStart = 3.306,
                    loopEnd = 146.814,
                    time = 3
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 对话出现+运镜
        {
            role = 10025,
            say = "story_800401_002",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    roleVoice = "vo_mo_op_002",
                    role = 10025
                },
                {
                    shot = {
                        {
                            path = {83,105},
                            typer = "line",
                            time = 4,
                            focal = 1.2
                        }
                    }
                },
                {
                    delay = 9
                },
            }
        },
        -- 场景切换
        {
            commends = {
                {
                    scene = "black",
                    time = 1,
                    transition = "black"
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_mo_op2",
                    transition = "blur",
                    time = 1
                },
                {
                    shot = {
                        {
                            path = {127},
                            typer = "line",
                            time = 0,
                            focal = 1.2
                        },
                        {
                            path = {127,105},
                            typer = "line",
                            time = 4,
                            focal = 1.2
                        }
                    }
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10025,
            say = "story_800401_003",
            commends = {
                {
                    roleVoice = "vo_mo_op_003",
                    role = 10025
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_mo_char1_ep1_1",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 10025,
            say = "story_800401_004",
            commends = {
                {
                    roleVoice = "vo_mo_op_004",
                    role = 10025
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_mo_op3",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 10025,
            say = "story_800401_005",
            commends = {
                {
                    roleVoice = "vo_mo_op_005",
                    role = 10025
                }
            }
        },
        {
            role = 10025,
            say = "story_800401_006",
            commends = {
                {
                    roleVoice = "vo_mo_op_006",
                    role = 10025
                }
            }
        },
        {
            role = 10025,
            say = "story_800401_007",
            commends = {
                {
                    roleVoice = "vo_mo_op_007",
                    role = 10025
                }
            }
        },
        {
            role = 10025,
            say = "story_800401_008",
            commends = {
                {
                    roleVoice = "vo_mo_op_008",
                    role = 10025
                }
            }
        },
        {
            role = 10025,
            say = "story_800401_009",
            commends = {
                {
                    roleVoice = "vo_mo_op_009",
                    role = 10025
                }
            }
        },
        {
            role = 10025,
            say = "story_800401_010",
            commends = {
                {
                    roleVoice = "vo_mo_op_010",
                    role = 10025
                }
            }
        },

        -- 人物切换
        {
            commends = {
                {
                    scene = "black",
                    transition = "black",
                    time = 2
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            role = 10026,
            say = "story_800401_011",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    roleVoice = "vo_mo_op_011",
                    role = 10026
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_riichicity_rainy",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 10026,
            say = "story_800401_012",
            commends = {
                {
                    roleVoice = "vo_mo_op_012",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800401_013",
            commends = {
                {
                    roleVoice = "vo_mo_op_013",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800401_014",
            commends = {
                {
                    roleVoice = "vo_mo_op_014",
                    role = 10026
                }
            }
        },

        -- 人物切换
        {
            role = 10027,
            say = "story_800401_015",
            commends = {
                {
                    roleVoice = "vo_mo_op_015",
                    role = 10027
                }
            }
        },
        {
            role = 10027,
            say = "story_800401_016",
            commends = {
                {
                    roleVoice = "vo_mo_op_016",
                    role = 10027
                }
            }
        },
        {
            role = 10027,
            say = "story_800401_017",
            commends = {
                {
                    roleVoice = "vo_mo_op_017",
                    role = 10027
                }
            }
        },
        {
            role = 10027,
            say = "story_800401_018",
            commends = {
                {
                    roleVoice = "vo_mo_op_018",
                    role = 10027
                }
            }
        },
        {
            role = 10027,
            say = "story_800401_019",
            commends = {
                {
                    roleVoice = "vo_mo_op_019",
                    role = 10027
                }
            }
        },
        -- 人物切换
        {
            role = 10028,
            say = "story_800401_020",
            commends = {
                {
                    roleVoice = "vo_mo_op_020",
                    role = 10028
                }
            }
        },
        {
            role = 10028,
            say = "story_800401_021",
            commends = {
                {
                    roleVoice = "vo_mo_op_021",
                    role = 10028
                }
            }
        },
        {
            role = 10028,
            say = "story_800401_022",
            commends = {
                {
                    roleVoice = "vo_mo_op_022",
                    role = 10028
                }
            }
        },
        -- 结尾
        {
            commends = {
                {
                    scene = "black",
                    time = 2,
                    transition = "blur"
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_800401_023",
            commends = {
                {
                    setSayDialog = "NarrationSayDialog"
                },
                {
                    soundEffect = "vo_mo_op_023"
                },
                {
                    delay = 3.2
                }
            }
        },
        {
            role = 0,
            say = "story_800401_024",
            commends = {
                {
                    soundEffect = "vo_mo_op_024"
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_800401_025",
            commends = {
                {
                    soundEffect = "vo_mo_op_025"
                },
                {
                    delay = 3.6
                }
            }
        },
    }
}