return {
    title = "story_900001_title",
    desc = "story_900001_desc",
    chapter_id = "900001",
    GlobalPath = {
        AudioPath = "comeback",
        EffectPath = "comeback",
        ImgPath = "ComeBackMain",
    },
    Actors = {
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 0.85, y = 0.85},
            offset = {x = -110, y = -50}
        },
        -- 三宅
        [10002] = {
            role_id = 10002,
            name = "role_name_10002",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -140, y = -100}
        },
        [0] = {
            role_id = 0,
            sex = 2
        },
        [99999] = {
            role_id = 10001,
            name = "story_role_name_0",
            sex = 1
        }
    },

    StoryStart = {
        {
            role = 0,
            say = "story_900001_001",
            commends = {
                {
                    pauseBgm = true,
                },
                {
                    soundEffect = "effect_opendoor",
                }
            }
        },
        {
            commends = {
                {
                    scene = "activity_room",
                    transition = "black",
                    time = 2,
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_900001_002",
            commends = {
                {
                    bgm = "bgm_activity_room"
                }
            }
        },
        {
            role = 0,
            say = "story_900001_003"
        },
        {
            role = 0,
            say = "story_900001_004"
        },
        {
            role = 99999,
            say = "story_900001_005"
        },
        {
            role = 0,
            say = "story_900001_006"
        },
        {
            menu = {
                {
                    text = "story_900001_007",
                    jump = "Story_008",
                }
            }
        }
    },
    Story_008 = {
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10001,
                    fadePos = "right_4"
                },
                {
                    move = "center",
                    role = 10001,
                    state = "shy",
                    time = 1.2
                },
                {
                    delay = 1.5
                }
            }
            
        },
        {
            role = 10001,
            say = "story_900001_008"
        },
        {
            role = 10001,
            say = "story_900001_009"
        },
        {
            menu = {
                {
                    text = "story_900001_010_A",
                    jump = "Story_Ep2_A"
                },
                {
                    text = "story_900001_010_B",
                    jump = "Story_Ep2_B"
                }
            }
        }
    },
    Story_Ep2_A = {
        {
            role = 10001,
            state = "normal",
            say = "story_900001_011_A"
        },
        {
            jump = "Story_Ep3"
        }
    },
    Story_Ep2_B = {
        {
            role = 10001,
            state = "normal",
            say = "story_900001_011_B"
        },
        {
            jump = "Story_Ep3"
        }
    },
    Story_Ep3 = {
        {
            role = 10001,
            state = "smile",
            say = "story_900001_012"
        },
        {
            role = 10001,
            state = "normal",
            say = "story_900001_013"
        },
        {
            role = 10001,
            say = "story_900001_014"
        },
        {
            role = 10001,
            state = "smile",
            say = "story_900001_015"
            -- 欢迎回来，队长。
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 10001,
                    time = 1
                },
                {
                    fadeIn = 0,
                    role = 10002,
                    fadePos = "right_4"
                },
                {
                    move = "right_1",
                    role = 10002,
                    time = 1
                },
                {
                    delay = 1.3
                }
            }
        },
        {
            role = 10002,
            say = "story_900001_016"
        },
        {
            role = 10002,
            say = "story_900001_017",
            state = "normal"
        },
        {
            menu = {
                {
                    text = "story_900001_018",
                    -- 环奈
                    jump = "Story_Ep4"
                }
            }
        }
    },
    Story_Ep4 = {
        {
            role = 10002,
            say = "story_900001_019",
            -- 好久不见呀，队长酱~假期过得开心吗？(。-ω-)
        },
        {
            role = 10002,
            say = "story_900001_020",
            -- 队长酱不在的这些日子里，奈酱和清美酱可是从没间断过训练呢。
        },
        {
            role = 10002,
            say = "story_900001_021",
            -- 每一天，每一天，我们都在努力地提升着自己。因为清美酱说，队长酱一定会回来的。
        },
        {
            role = 10002,
            say = "story_900001_022",
            state = "smile"
            -- 奈酱也是这么相信的哦~(。-ω-)
        },
        {
            menu = {
                {
                    text = "story_900001_023_A",
                    -- 让你们久等了
                    jump = "Story_Ep5"
                },
                {
                    text = "story_900001_023_B",
                    -- 我回来了
                    jump = "Story_Ep5"
                },
            }
        }
    },
    Story_Ep5 = {
        {
            role = 10001,
            say = "story_900001_024",
            state = "shy"
        },
        {
            role = 10002,
            say = "story_900001_025",
            -- 看来，队长酱并不只是路过顺便看看而已呢。
            state = "normal"
        },
        {
            role = 10002,
            say = "story_900001_026",
            -- 要重新开始吗，清美酱、队长酱？
        },
        {
            menu = {
                {
                    text = "story_900001_027",
                    -- 当然！
                    jump = "Story_Ep6"
                }
            }
        }
    },
    Story_Ep6 = {
        {
            role = 10001,
            say = "story_900001_028"
            -- ……
        },
        {
            role = 10002,
            say = "story_900001_029",
            -- 怎么了？清美酱不是一直在为今天做准备吗~
            state = "smile"
        },
        {
            role = 10001,
            say = "story_900001_030",
            -- 是的，我们已经准备好久了，为了让队长一回来就能立刻接手战队。
            state = "shy"
        },
        {
            role = 10001,
            say = "story_900001_031",
            -- 虽然也有担心过,队长可能真的永远不会回来了……
            state = "normal"
        },
        {
            role = 10001,
            say = "story_900001_032",
            -- 能够一直坚持着，没有放弃，真是太好了。
            state = "smile"
        },
        {
            role = 10001,
            say = "story_900001_033",
            -- 队长，环奈，现在——
            state = "happy"
        },
        {
            role = 10001,
            say = "story_900001_034"
            -- 让我们重新出发吧！
        },
        {
            role = 0,
            say = "story_900001_035"
            -- 久违的重逢、熟悉的队员
        },
        {
            role = 0,
            say = "story_900001_036"
            -- 曾一起待过的部室，少女们充满斗志的话音
        },
        {
            role = 0,
            say = "story_900001_037"
            -- 与一番街雀士们的相逢物语,属于队长和雀丘战队的麻雀之道——
        },
        {
            role = 0,
            say = "story_900001_038"
            -- 一切都在此刻,重新开始！
        },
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
                    role = 10001
                },
                {
                    fadeOut = 0.3,
                    role = 10002
                },
                {
                    scene = "black",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        }
    }
}