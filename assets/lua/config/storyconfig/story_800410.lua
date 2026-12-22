-- 角色已标识
-- 祈 - 第四章
-- 场景添加 - 已完成
-- BGM添加
-- 角色入场与退场 - 已完成
-- 角色入场与动作 - 已完成
-- 场景切换优化

return {
    title = "story_800410_title",
    desc = "story_800410_desc",
    chapter_id = "800410",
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
            name = "story_role_name_800402",
            skin_id = 1002602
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
    -- 10026：陵祈
    -- 10003：克罗艾
    -- 10004：诺埃尔
    -- 10005：母亲
    -- 10006：女高中生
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
            say = "story_800410_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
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
                    scene = "cg_mo_10026",
                    transition = "white",
                    time = 4
                },
                {
                    bgm = "bgm_tomoshibi",
                    time = 3
                },
                {
                    shot = {
                        {
                            path = {200},
                            type = "curve",
                            time = 0,
                            focal = 2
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
                            path = {200,189},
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
                            path = {21},
                            focal = 1.5,
                            time = 0,
                            type = "curve"
                        },
                        {
                            path = {21,20},
                            focal = 1.5,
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
                            path = {97},
                            focal = 2,
                            time = 0,
                            type = "curve"
                        },
                        {
                            path = {97,108},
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
            role = 10026,
            say = "story_800410_002",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_001",
                    role = 10026
                },
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_003",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_002",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_004",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_003",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_005",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_004",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_006",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_005",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_007",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_006",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_008",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_007",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_009",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_008",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_010",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_009",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_011",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_010",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_012",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_011",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_013",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_012",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_014",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_013",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_015",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_014",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_016",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_015",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_017",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_016",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_018",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_017",
                    role = 10026
                }
            }
        },
        {
            role = 0,
            say = "story_800410_019",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_018",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_020",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_019",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_021",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_020",
                    role = 10026
                }
            }
        },
        {
            role = 10026,
            say = "story_800410_022",
            commends = {
                {
                    roleVoice = "vo_mo_char2_ep4_021",
                    role = 10026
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