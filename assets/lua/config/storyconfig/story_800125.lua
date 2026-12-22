return {
    -- 场景：万圣节活动主场景
    -- 角色：10009：夏海真凛：role_name_10009

    -- 使用到的其他名称：
    -- story_role_name_800102:魅惑魔女
    -- story_role_name_800107：魅惑魔女？
    -- story_role_name_2：夏海真凛？

    -- normal：待机
    -- doubt：疑惑
    -- smile：微笑
    -- conscientious：认真
    -- amazed：惊讶
    -- however：无奈
    -- angry：生气
    -- shy：害羞
    -- sad：悲伤
    title = "story_800125_title",
    desc = "story_800125_desc",
    chapter_id = "800125",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        -- 夏海万圣
        [10009] = {
            role_id = 10009,
            name = "role_name_10009",
            skin_id = 1000902,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -100, y = -60}
        },
    },

    -- 剧情开始
    StoryStart = {
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_halloween",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 10009,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        -- ……
        -- todo：角色近距离
        {
            role = 10009,
            say = "story_800125_001",
            -- state = "normal",
            sayRoleName = "story_role_name_800102",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "bgm_halloween",
                    time = 2
                }
            }
        },
        -- 选项：怎、怎么了？
        {
            menu = {
                {
                    text = "story_800125_002",
                    jump = "Story_003"
                }
            }
        }
    },
    Story_003 = {
        -- 呜哇！！！
        -- todo:角色退后
        {
            role = 10009,
            say = "story_800125_003",
            -- state = "shy",
            sayRoleName = "story_role_name_800102",
            commends = {
                {
                    action = "shake",
                    role = 10009,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 人、人家才没有盯着你看！
        {
            role = 10009,
            say = "story_800125_004",
            -- state = "shy",
            sayRoleName = "story_role_name_800102"
        },
        -- 只是巧合哦！我只是恰巧转过头来而已哦！
        {
            role = 10009,
            say = "story_800125_005",
            -- state = "shy",
            sayRoleName = "story_role_name_800102"
        },
        -- 咦？为什么……我的心脏，跳得好快……
        {
            role = 10009,
            say = "story_800125_006",
            -- state = "doubt",
            sayRoleName = "story_role_name_800102"
        },
        -- 停不下来，扑通扑通的，就像要窒息了一样……
        {
            role = 10009,
            say = "story_800125_007",
            -- state = "doubt",
            sayRoleName = "story_role_name_800102"
        },
        -- 难道说——我生病了吗？！
        {
            role = 10009,
            say = "story_800125_008",
            -- state = "amazed",
            sayRoleName = "story_role_name_800102"
        },
        -- 选项：魔女也会生病？
        {
            menu = {
                {
                    text = "story_800125_009",
                    jump = "Story_010"
                }
            }
        }
    },
    Story_010 = {
        -- 人家不懂啦！明明之前都没事的……
        {
            role = 10009,
            say = "story_800125_010",
            -- state = "angry",
            sayRoleName = "story_role_name_800102",
            commends = {
                {
                    action = "shake",
                    role = 10009,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 可是你一来，人家就变得奇怪了……
        {
            role = 10009,
            say = "story_800125_011",
            -- state = "however",
            sayRoleName = "story_role_name_800102"
        },
        -- 呜……我究竟怎么了？
        {
            role = 10009,
            say = "story_800125_012",
            -- state = "shy",
            sayRoleName = "story_role_name_800102"
        },
        -- 选项：该不会是心绞……
        {
            menu = {
                {
                    text = "story_800125_013",
                    jump = "Story_014"
                }
            }
        }
    },
    Story_014 = {
        -- 该不会是爱、爱上你了吧？！
        {
            role = 10009,
            say = "story_800125_014",
            -- state = "amazed",
            sayRoleName = "story_role_name_800102"
        },
        -- 选项：咦？
        {
            menu = {
                {
                    text = "story_800125_015",
                    jump = "Story_016"
                }
            }
        }
    },
    Story_016 = {
        -- 没、没错……回忆一下的话，和那些求婚者描述的感觉一模一样！
        {
            role = 10009,
            say = "story_800125_016",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800102"
        },
        -- 原来如此，原来这就是……
        {
            role = 10009,
            say = "story_800125_017",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800102"
        },
        -- 这就是——恋爱的感觉……
        {
            role = 10009,
            say = "story_800125_018",
            -- state = "shy",
            sayRoleName = "story_role_name_800102",
            commends = {
                {
                    cameraShake = true,
                    count = 10,
                    time = 0.3
                }
            }
        },
        -- 随着魅惑魔女情绪地愈发高涨，梦限幻界的范围显著扩张了！
        {
            role = 0,
            say = "story_800125_019",
        },
        -- 选项：请你冷静一点！
        {
            menu = {
                {
                    text = "story_800125_020",
                    jump = "Story_021"
                }
            }
        },
    },
    Story_021 = {
        -- 那个，我可以吻你吗？
        {
            role = 10009,
            say = "story_800125_021",
            -- state = "shy",
            sayRoleName = "story_role_name_800102"
        },
        -- 选项：诶？
        {
            menu = {
                {
                    text = "story_800125_022",
                    jump = "Story_023"
                }
            }
        },
    },
    Story_023 = {
        -- 他们向我求婚的时候，总是会请求亲……亲吻。
        {
            role = 10009,
            say = "story_800125_023",
            -- state = "shy",
            sayRoleName = "story_role_name_800102"
        },
        -- 我不知道那样有什么意义，明明毫无感觉……
        {
            role = 10009,
            say = "story_800125_024",
            -- state = "however",
            sayRoleName = "story_role_name_800102"
        },
        -- 我想，会不会是因为我从没有爱上过谁，所以才无法理解呢？
        {
            role = 10009,
            say = "story_800125_025",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800102"
        },
        -- 是不是爱上某人之后，就能感受到那一切的意义了？
        {
            role = 10009,
            say = "story_800125_026",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800102"
        },
        -- 我想要……确证这种猜想。
        {
            role = 10009,
            say = "story_800125_027",
            -- state = "shy",
            sayRoleName = "story_role_name_800102"
        },
        -- ——可以吗？
        {
            role = 10009,
            say = "story_800125_028",
            -- state = "shy",
            sayRoleName = "story_role_name_800102"
        },
        -- 选项A：如果你希望的话
        -- 选项B：抱歉……
        {
            menu = {
                {
                    text = "story_800125_029_1_1",
                    jump = "Story_029_1"
                },
                {
                    text = "story_800125_029_2_1",
                    jump = "Story_029_2"
                }
            }
        },
    },
    Story_029_1 = {
        -- …………请你，把眼睛闭上。
        {
            role = 10009,
            say = "story_800125_029_1_2",
            -- state = "shy",
            sayRoleName = "story_role_name_800102"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10009
                },
                {
                    scene = "",
                    transition = "black",
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            }
        },
        -- 你闭上眼，感受到一股温暖的馨香轻柔地拂过你的脸颊。
        {
            role = 0,
            say = "story_800125_029_1_3",
        },
        -- 唇角，湿润而柔软的触感在那里短暂停留，仿佛一片花瓣坠入湖中。
        {
            role = 0,
            say = "story_800125_029_1_4",
        },
        -- 激起一圈细密的涟漪，然后渺然无踪。
        {
            role = 0,
            say = "story_800125_029_1_5",
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 1
                }
            }
        }
    },
    Story_029_2 = {
        -- 哎……不、不行吗？
        {
            role = 10009,
            say = "story_800125_029_2_2",
            -- state = "shy",
            sayRoleName = "story_role_name_800102"
        },
        -- ……没关系，就算是这种被拒绝的心情也……令人愉悦。
        {
            role = 10009,
            say = "story_800125_029_2_3",
            -- state = "shy",
            sayRoleName = "story_role_name_800102"
        },
        -- 恋爱的感觉……我想，我大概明白了。
        {
            role = 10009,
            say = "story_800125_029_2_4",
            -- state = "shy",
            sayRoleName = "story_role_name_800102"
        },
        -- 谢谢你，教会我这一切的人！
        {
            role = 10009,
            say = "story_800125_029_2_5",
            -- state = "shy",
            sayRoleName = "story_role_name_800102"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadePos = 0.3,
                    role = 10009
                },
                {
                    pauseBgm = true,
                    time = 1.5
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
