-- 角色已标识
-- 克罗艾 - 第四章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化
return {
    title = "story_800415_title",
    desc = "story_800415_desc",
    chapter_id = "800415",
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
            name = "story_role_name_800403",
            skin_id = 1002702
        },
        [10028] = {
            role_id = 10028,
            name = "story_role_name_800404"
        }
    },

    -- 角色ID暂用：
    -- 10001：白河萤
    -- 10002：陵祈
    -- 10027：克罗艾
    -- 10004：诺埃尔
    -- 10005：母亲
    -- 10006：女高中生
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
            say = "story_800415_001",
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
                    scene = "bg_mo_char3_ep4_1",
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
            say = "story_800415_002",
            commends = {
                {
                    bgm = "bgm_tomoshibi",
                    time = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800415_003"
        },
        -- 
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    scene = "white",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            commends = {

                {
                    scene = "cg_mo_10027",
                    transition = "white",
                    time = 2.5
                },
                {
                    shot = {
                        {
                            path = {213},
                            type = "curve",
                            time = 0,
                            focal = 2
                        }
                    }
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    shot = {
                        {
                            path = {213,217},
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
                    shot = {
                        {
                            path = {4},
                            focal = 2,
                            time = 0,
                            type = "curve"
                        },
                        {
                            path = {4,1},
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
                            path = {105},
                            focal = 2.5,
                            time = 0,
                            type = "curve"
                        },
                        {
                            path = {105,109},
                            focal = 2.5,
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
            say = "story_800415_004",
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
            say = "story_800415_005"
        },
        {
            role = 10027,
            say = "story_800415_006",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep4_001",
                    role = 10027
                }
            }
        },
        {
            role = 0,
            say = "story_800415_007"
        },
        {
            role = 0,
            say = "story_800415_008"
        },
        {
            role = 10027,
            say = "story_800415_009",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep4_002",
                    role = 10027
                }
            }
        },
        {
            role = 0,
            say = "story_800415_010"
        },
        {
            role = 0,
            say = "story_800415_011"
        },
        {
            role = 10027,
            say = "story_800415_012",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep4_003",
                    role = 10027
                }
            }
        },
        {
            role = 0,
            say = "story_800415_013"
        },
        {
            role = 0,
            say = "story_800415_014"
        },
        {
            role = 10027,
            say = "story_800415_015",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep4_004",
                    role = 10027
                }
            }
        },
        {
            role = 0,
            say = "story_800415_016"
        },
        {
            role = 0,
            say = "story_800415_017"
        },
        {
            role = 0,
            say = "story_800415_018"
        },
        {
            role = 10027,
            say = "story_800415_019",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep4_005",
                    role = 10027
                }
            }
        },
        {
            role = 0,
            say = "story_800415_020"
        },
        {
            role = 0,
            say = "story_800415_021"
        },
        {
            role = 0,
            say = "story_800415_022"
        },
        {
            role = 10027,
            say = "story_800415_023",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep4_006",
                    role = 10027
                }
            }
        },
        {
            role = 0,
            say = "story_800415_024"
        },
        {
            role = 10027,
            say = "story_800415_025",
            commends = {
                {
                    roleVoice = "vo_mo_char3_ep4_007",
                    role = 10027
                }
            }
        },
        {
            role = 0,
            say = "story_800415_026"
        },
        {
            role = 0,
            say = "story_800415_027"
        },
        {
            role = 0,
            say = "story_800415_028"
        },
        {
            role = 0,
            say = "story_800415_029"
        },
        {
            role = 0,
            say = "story_800415_030"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10027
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