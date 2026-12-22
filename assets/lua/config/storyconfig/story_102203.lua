return {
    title = "role_story_title_3",
    desc = "story_102203_desc",
    chapter_id = "102203",
    lock = "starlink_story_unlock_3",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.5秒
    -- 音频资源
    -- BGM资源:
    --   - bgm_daily
    Actors = {
        -- '不破真昼'
        [10022] = {
            role_id = 10022,
            name = "role_name_10022",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -50, y = -45}
        },
        -- '不破真昼'
        [1002201] = {
            role_id = 10022,
            skin_id = 1002201,
            name = "role_name_10022",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -50, y = -45}
        },
        [30001] = {
            role_id = 30001,
            name = "story_role_name_800306",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = 0, y = -100},
            custom = "3rd_npc_1"
        },
        [1] = {
            role_id = 1,
            sex = 2,
            name = "player_name",
        },
        -- '旁白'
        [0] = {
            role_id = 0,
            sex = 2
        },
    },
    StoryStart = {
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
                    setSayDialog = "GuideSayDialog"
                },
                {
                    scene = "bg_mahiru_private_residence",
                    transition = "blur",
                    time = 2,
                },
                {
                    delay = 2
                },
            }
        },
        -- 不破真昼的私宅，位于三元街边缘，有别于不破家宅邸，是不破真昼名下的私有财产。
        {
            role = 0,
            say = "story_102203_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 30001,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 小姐就在前面的房间等待。
        {
            role = 30001,
            say = "story_102203_002"
        },
        -- 那么，我先告退了。
        {
            role = 30001,
            say = "story_102203_003"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 30001,
                    time = 1
                },
                {
                    fadeOut = 1,
                    role = 30001
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 随着女仆逐渐远去的脚步，四周宅院陷入寂静。
        {
            role = 0,
            say = "story_102203_004"
        },
        -- 三元街是富人区，本就没有其他街区的嘈杂，此时除了偶尔的鸟鸣声再无杂音。
        {
            role = 0,
            say = "story_102203_005"
        },
        -- 是因为太过安静吗……
        -- 有种不妙的预感
        {
            menu = {
                {
                    jump = "Story_007",
                    text = "story_102203_006_A"
                },
                {
                    jump = "Story_007",
                    text = "story_102203_006_B"
                },
            }
        },
    },
    Story_007 = {
        -- 依旧准时，队长。
        {
            role = 1002201,
            say = "story_102203_007",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    roleVoice = "storyVoice_10022_9",
                    role = 10022
                }
            }
        },
        -- 少女的声音从身后传来，回过头的瞬间——
        {
            role = 0,
            say = "story_102203_008",
            gray = "none"
        },
        {
            commends = {
                {
                    filter = "white",
                    layer = "forward",
                    time = 2
                },
                {
                    delay = 3
                },
                {
                    role = 1002201,
                    fadeIn = 0,
                    fadePos = "center"
                },
                {
                    shot = {
                        {
                            path = {108},
                            type = "curve",
                            time = 0,
                            focal = 1.5
                        }
                    }
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "line",
                            time = 2,
                            focal = 1.5
                        }
                    }
                },
                {
                    bgm = "bgm_aloft",
                    time = 2
                },
                {
                    delay = 2.5
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            time = 1.5,
                            focal = 1
                        }
                    }
                },
                {
                    delay = 2
                }
            }
        },
        -- ……？
        {
            role = 1002201,
            say = "story_102203_009",
            sayRoleName = "role_name_10022",
            state = "HAIXIU",
            commends = {
                {
                    roleVoice = "5004",
                    role = 10022
                }
            }
        },
        -- 为什么，瞪大双眼？
        {
            role = 1002201,
            say = "story_102203_010",
            commends = {
                {
                    roleVoice = "5007",
                    role = 10022
                }
            }
        },
        -- 我还没准备好……
        -- 节奏也太快了吧！
        {
            menu = {
                {
                    jump = "Story_012",
                    text = "story_102203_011_A"
                },
                {
                    jump = "Story_012",
                    text = "story_102203_011_B"
                },
            }
        },
    },
    Story_012 = {
        -- 节奏……？
        {
            role = 1002201,
            say = "story_102203_012",
            state = "normal",
            commends = {
                {
                    roleVoice = "storyVoice_10022_17",
                    role = 10022
                }
            }
        },
        -- 什么，节奏？
        {
            role = 1002201,
            say = "story_102203_013",
            state = "HAIXIU",
            commends = {
                {
                    roleVoice = "7006",
                    role = 10022
                }
            }
        },
        -- 白无垢什么的……
        -- 这就要结婚吗？
        {
            menu = {
                {
                    jump = "Story_015",
                    text = "story_102203_014_A"
                },
                {
                    jump = "Story_015",
                    text = "story_102203_014_B"
                },
            }
        },
    },
    Story_015 = {
        -- 影片里，主角结婚时的笑容最幸福。
        {
            role = 1002201,
            say = "story_102203_015",
            state = "normal"
        },
        -- 我想体会，那种开心。
        {
            role = 1002201,
            say = "story_102203_016",
            commends = {
                {
                    roleVoice = "storyVoice_10022_1",
                    role = 10022
                }
            }
        },
        -- 但是，我没有结婚的对象，只是，想和队长在一起……
        {
            role = 1002201,
            say = "story_102203_017",
            state = "HAIXIU",
            commends = {
                {
                    roleVoice = "7007",
                    role = 10022
                }
            }
        },
        -- 所以，我穿上了白无垢。
        -- ……不行吗？
        {
            role = 1002201,
            say = "story_102203_018",
            commends = {
                {
                    roleVoice = "storyVoice_10022_10",
                    role = 10022
                }
            }
        },
        -- 你要这么说的话……
        -- 的确也算是一种思路……
        {
            menu = {
                {
                    jump = "Story_020",
                    text = "story_102203_019_A"
                },
                {
                    jump = "Story_020",
                    text = "story_102203_019_B"
                },
            }
        },
    },
    Story_020 = {
        -- 队长认可，就好。
        {
            role = 1002201,
            say = "story_102203_020",
            state = "WEIXIAO",
            commends = {
                {
                    roleVoice = "7005",
                    role = 10022
                }
            }
        },
        -- 酒和戒指，还有其他必要道具，也都准备好了。
        {
            role = 1002201,
            say = "story_102203_021"
        },
        -- 请队长和我一同，完成仪式。
        {
            role = 1002201,
            say = "story_102203_022",
            commends = {
                {
                    roleVoice = "storyVoice_10022_19",
                    role = 10022
                }
            }
        },
        -- 影片里说，这是爱。
        {
            role = 1002201,
            say = "story_102203_023"
        },
        -- 我想体会……源自爱的开心。
        {
            role = 1002201,
            say = "story_102203_024",
            state = "KAIXIN",
            commends = {
                {
                    roleVoice = "8001",
                    role = 10022
                }
            }
        },
        -- 都说到这份上了
        -- 真拿你没办法
        {
            menu = {
                {
                    jump = "Story_026",
                    text = "story_102203_025_A"
                },
                {
                    jump = "Story_026",
                    text = "story_102203_025_B"
                },
            }
        },
    },
    Story_026 = {
        -- 谢谢你，队长。
        {
            role = 1002201,
            say = "story_102203_026",
            commends = {
                {
                    roleVoice = "7002",
                    role = 10022
                }
            }
        },
        -- 请队长开始第一步。
        {
            role = 1002201,
            say = "story_102203_027"
        },
        -- 仪式现场，就在那间屋子里。
        {
            role = 1002201,
            say = "story_102203_028"
        },
        -- 队长，请带我，入场吧。
        {
            role = 1002201,
            say = "story_102203_029",
            commends = {
                {
                    roleVoice = "7005",
                    role = 10022
                }
            }
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 3
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 3
                },
                {
                    delay = 3
                },
            }
        },
    },
}
