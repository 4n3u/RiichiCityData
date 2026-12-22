return {
    title = "story_800801_title",
    desc = "story_800801_desc",
    chapter_id = "800801",
    chapter_unlock = "story_800801_unlock",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    lan_set = {
        ["en"] = true,
        ["ko"] = true,
        ["cn"] = true,
        ["chs"] = true,
    },
    Objects = {
        ["phone_duizhang"] = {
            name = "phone_duizhang",
            desc = "队长手机"
        }
    },

    Actors = {
        -- 旁白
        [0] = {
            role_id = 0,
            sex = 2
        },
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 0.85, y = 0.85},
            offset = {x = -110, y = -50}
        },
        -- 天气播报员
        [99999] = {
            role_id = 99999,
            sex = 1,
            name = "story_role_name_800810"
        }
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
                -- mark：雀丘活动室_昼_阴雨_开灯
                {
                    scene = "bg_chr_am_rain_on",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "amb_rain_1",
                    time = 1
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 10001,
            say = "story_800801_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        -- mark：开门声
        -- mark：开门，出现雨声、清美从右侧入场
        -- err==
        {
            role = 0,
            say = "story_800801_002",
            commends = {
                {
                    soundEffect = "se_door_open"
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0,
                    role = 10001,
                    fadePos = "right_4",
                    state = "however"
                },
                {
                    move = "right_3",
                    role = 10001,
                    time = 1
                },
            }
        },
        -- mark：关门声
        -- mark：关门、雨声变小、清美来到中间
        {
            role = 0,
            say = "story_800801_003",
            commends = {
                {
                    soundEffect = "se_door_close"
                },
                {
                    bgm = "amb_rain_2",
                    time = 0.3
                },
                {
                    delay = 0.5
                },
                {
                    move = "center",
                    role = 10001,
                    time = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800801_004"
        },
        -- text：我通知过今天不用来了
        {
            menu = {
                {
                    text = "story_800801_005",
                    jump = "Story_006"
                }
            }
        }
    },
    Story_006 = {
        {
            role = 10001,
            say = "story_800801_006",
            state = "smile"
        },
        {
            role = 0,
            say = "story_800801_007"
        },
        {
            role = 10001,
            say = "story_800801_008"
        },
        {
            role = 0,
            say = "story_800801_009"
        },
        {
            menu = {
                {
                    text = "story_800801_010",
                    jump = "Story_011"
                }
            }
        }
    },
    Story_011 = {
        {
            role = 10001,
            say = "story_800801_011"
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 10001,
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    soundEffect = "se_swish"
                },
                {
                    delay = 0.3
                },
            }
        },
        {
            role = 0,
            say = "story_800801_012"
        },
        {
            menu = {
                {
                    text = "story_800801_013",
                    jump = "Story_014"
                }
            }
        }
    },
    Story_014 = {
        -- 目光移走
        {
            role = 0,
            say = "story_800801_014",
            commends = {
                {
                    shot = {
                        {
                            path = {63},
                            type = "curve",
                            time = 1.5,
                            focal = 1.5
                        }
                    }
                }
            }
        },
        {
            role = 0,
            say = "story_800801_015"
        },
        {
            role = 10001,
            say = "story_800801_016"
        },
        {
            role = 0,
            say = "story_800801_017"
        },
        {
            role = 99999,
            say = "story_800801_018"
        },
        -- mark:目光移回
        {
            role = 0,
            say = "story_800801_019",
            commends = {
                {
                    shot = {
                        {
                            path = {0},
                            type = "curve",
                            time = 1.5,
                            focal = 1
                        }
                    }
                }
            }
        },
        {
            role = 99999,
            say = "story_800801_020"
        },
        {
            role = 99999,
            say = "story_800801_021"
        },
        {
            role = 99999,
            say = "story_800801_022"
        },
        -- mark：雀丘活动室_昼_阴雨_开灯_闪电
        {
            commends = {
                {
                    scene = "bg_chr_am_rain_on_light",
                    time = 0.3,
                },
                {
                    delay = 0.3
                },
                -- mark:白屏
                {
                    filter = "white",
                    color = {255,255,255,1},
                    time = 0.3,
                    layer = "forward"
                },
                {
                    delay = 0.3
                },
                -- mark：雀丘活动室_昼_阴雨_开灯
                {
                    scene = "bg_chr_am_rain_on",
                    time = 0
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 0.7
                },
                -- mark：雷声
                {
                    soundEffect = "se_lighting"
                },
                {
                    delay = 0.7
                },
                -- mark：一色清美出现
                {
                    fadeIn = 0,
                    fadePos = "left_4",
                    role = 10001,
                    state = "however"
                },
                {
                    move = "center",
                    role = 10001,
                    time = 0.5
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            role = 10001,
            say = "story_800801_023"
        },
        {
            role = 10001,
            say = "story_800801_024"
        },
        {
            role = 0,
            say = "story_800801_025"
        },
        {
            menu = {
                {
                    text = "story_800801_026",
                    jump = "Story_027"
                }
            }
        }
    },
    Story_027 = {
        {
            role = 10001,
            say = "story_800801_027",
            state = "shy"
        },
        {
            role = 0,
            say = "story_800801_028"
        },
        {
            role = 10001,
            say = "story_800801_029",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800801_030"
        },
        {
            menu = {
                {
                    text = "story_800801_031",
                    jump = "Story_032"
                }
            }
        }
    },
    Story_032 = {
        {
            role = 10001,
            say = "story_800801_032",
            state = "shy"
        },
        {
            role = 10001,
            say = "story_800801_033",
            state = "angry",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        -- mark：掏出手机、显示无信号、sayDisplay = false
        {
            commends = {
                {
                    move = "left_2",
                    role = 10001,
                    time = 1.2
                },
                {
                    object = "phone_duizhang",
                    move = "center",
                    time = 0
                },
                {
                    object = "phone_duizhang",
                    playAnim = "Phone_Open",
                    time = 1
                },
                {
                    object = "phone_duizhang",
                    show = "object_phone_no_signal_bg"
                },
                {
                    object = "phone_duizhang",
                    show = "object_phone_no_signal_text_jp"
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800801_034",
                    jump = "Story_035"
                }
            }
        }
    },
    Story_035 = {
        -- mark：收起手机、sayDisplay = true
        {
            commends = {
                {
                    object = "phone_duizhang",
                    hide = "object_phone_no_signal_bg"
                },
                {
                    object = "phone_duizhang",
                    hide = "object_phone_no_signal_text_jp"
                },
                {
                    object = "phone_duizhang",
                    playAnim = "Phone_Close",
                    time = 1
                },
                {
                    delay = 0.5
                },
                {
                    move = "center",
                    role = 10001,
                    time = 1.2
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_800801_035",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        -- mark：黑屏+清美退场
        -- mark：跳闸声
        {
            commends = {
                {
                    scene = "bg_black",
                    time = 0
                },
                {
                    soundEffect = "se_trip"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10001,
            say = "story_800801_036"
        },
        {
            role = 10001,
            say = "story_800801_037"
        },
        {
            role = 0,
            say = "story_800801_038"
        },
        -- mark：雀丘活动室_昼_阴雨_关灯
        -- mark：清美入场
        {
            commends = {
                {
                    scene = "bg_chr_am_rain_off",
                    transition = "blur",
                    time = 1.5
                },
                {
                    fadeIn = 1.5,
                    role = 10001,
                    fadePos = "center",
                    state = "shy"
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 10001,
            say = "story_800801_039"
        },
        {
            role = 0,
            say = "story_800801_040"
        },
        {
            role = 0,
            say = "story_800801_041"
        },
        {
            role = 0,
            say = "story_800801_042"
        },
        {
            menu = {
                {
                    text = "story_800801_043",
                    jump = "Story_044"
                }
            }
        }
    },
    Story_044 = {
        {
            role = 10001,
            say = "story_800801_044",
            state = "smile"
        },

        {
            commends = {
                -- mark：清美退场
                {
                    fadeOut = 0.5,
                    role = 10001
                },
                {
                    delay = 0.5
                },
                -- mark：黑屏
                {
                    scene = "bg_black",
                    time = 1.5,
                    transition = "blur"
                },
                -- mark：开门关门音效
                {
                    soundEffect = "se_door_open"
                },
                {
                    delay = 0.5
                },
                {
                    soundEffect = "se_door_close"
                },
                {
                    delay = 1
                }
            }
        },

        {
            role = 0,
            say = "story_800801_045"
        },
        {
            role = 0,
            say = "story_800801_046"
        },
        -- 回到活动室
        {
            commends = {
                -- mark：开门声
                {
                    soundEffect = "se_door_open"
                },
                {
                    delay = 0.5
                },
                -- mark：关门声
                {
                    soundEffect = "se_door_close"
                },
                {
                    delay = 0.5
                },
                -- mark：雀丘活动室_昼_阴雨_关灯_开台灯
                {
                    scene = "bg_chr_am_rain_lamp",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.7,
                    role = 10001,
                    fadePos = "center",
                    state = "smile"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800801_047"
        },
        {
            role = 0,
            say = "story_800801_048"
        },
        {
            role = 10001,
            say = "story_800801_049"
        },
        {
            menu = {
                {
                    text = "story_800801_050",
                    jump = "Story_051"
                }
            }
        }
    },
    Story_051 = {
        {
            role = 10001,
            say = "story_800801_051"
        },
        {
            menu = {
                {
                    text = "story_800801_052",
                    jump = "Story_053"
                }
            }
        }
    },
    Story_053 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_800801_053"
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
                    scene = "bg_black",
                    time = 2,
                    transition = "black"
                },
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    delay = 5
                },
                {
                    bgm = "amb_rain_1",
                    time = 2
                },
                {
                    delay = 2
                },
                -- mark:白屏
                {
                    filter = "white",
                    color = {255,255,255,1},
                    time = 0.5,
                    layer = "forward"
                },
                {
                    delay = 0.7
                },
                {
                    scene = "bg_chr_am_rain_lamp_light"
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "story_800801_054",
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
            say = "story_800801_055"
        },
        {
            role = 0,
            say = "story_800801_056"
        },
        {
            role = 0,
            say = "story_800801_057"
        },
        -- mark:CG-雷暴天气
        {
            commends = {
                {
                    scene = "cg_800801_1",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 1.5
                },
            }
        },
        {
            role = 0,
            say = "story_800801_058"
        },
        {
            role = 0,
            say = "story_800801_059"
        },
        {
            role = 0,
            say = "story_800801_060",
            commends = {
                -- mark：光柱
                {
                    scene = "cg_800801_3",
                    transition = "blur",
                    time = 1.5
                },
            }
        },
        {
            role = 0,
            say = "story_800801_061"
        },
        {
            role = 0,
            say = "story_800801_062",
        },
        {
            commends = {
                {
                    scene = "black",
                    transition = "white",
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800801_063"
        },
        {
            commends = {
                -- 碰撞声
                {
                    soundEffect = "se_collision"
                },
                {
                    delay = 0.3
                },
                -- 玻璃瓶
                {
                    soundEffect = "se_bottles_1"
                },
                {
                    bgm = "amb_rain_2"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800801_064"
        },
        {
            role = 10001,
            say = "story_800801_065"
        },
        {
            commends = {
                -- mark：雀丘活动室_昼_阴雨_开灯
                {
                    scene = "bg_chr_am_rain_on",
                    transition = "white",
                    time = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "center",
                    state = "shy"
                }
            }
        },
        {
            role = 10001,
            say = "story_800801_066",
            state = "happy",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        -- 右移去看雨
        {
            commends = {
                {
                    move = "right_2",
                    role = 10001,
                    time = 0.5
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 10001,
            say = "story_800801_067",
            state = "smile",
            commends = {
                {
                    move = "center",
                    role = 10001,
                    time = 0.5,
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800801_068",
                    jump = "Story_069"
                }
            }
        }
    },
    Story_069 = {
        {
            role = 10001,
            say = "story_800801_069",
            state = "shy",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10001,
            say = "story_800801_070",
            state = "happy"
        },
        {
            commends = {
                {
                    move = "right_3",
                    role = 10001,
                    time = 1
                },
                {
                    delay = 1.2
                }
            }
        },
        {
            role = 0,
            say = "story_800801_071"
        },
        {
            role = 0,
            say = "story_800801_072"
        },
        {
            role = 0,
            say = "story_800801_073",
            commends = {
                {
                    role = 10001,
                    state = "shy"
                }
            }
        },
        {
            role = 0,
            say = "story_800801_074"
        },
        {
            commends = {
                {
                    move = "right_2",
                    role = 10001,
                    time = 0.7
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800801_075",
            state = "however",
        },
        {
            commends = {
                {
                    move = "right_1",
                    role = 10001,
                    time = 0.7
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800801_076",
            state = "shy"
        },
        {
            commends = {
                {
                    move = "center",
                    role = 10001,
                    time = 0.7
                },
                {
                    desc = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_800801_077",
            state = "shy",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            commends = {
                {
                    soundEffect = "se_bottles_2"
                },
                {
                    delay = 0.5
                },
                {
                    soundEffect = "se_footstep"
                },
                {
                    delay = 2
                },
                {
                    role = 10001,
                    state = "however"
                }
            }
        },
        {
            role = 10001,
            say = "story_800801_078"
        },
        {
            menu = {
                {
                    text = "story_800801_079",
                    jump = "Story_080"
                }
            }
        }
    },
    Story_080 = {
        {
            role = 10001,
            say = "story_800801_080"
        },
        {
            role = 0,
            say = "story_800801_081"
        },
        {
            role = 0,
            say = "story_800801_082"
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
                    fadeOut = 0.3,
                    role = 10001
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