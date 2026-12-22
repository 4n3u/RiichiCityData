return {
    title = "story_800829_title",
    desc = "story_800829_desc",
    chapter_id = "800829",
    chapter_unlock = "story_800829_unlock",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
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
    },
    
    StoryStart = {
        {
            commends = {
                {
                    scene = "cg_800827_1",
                    transition = "blur",
                    time = 2
                },
                {
                    uiDisplay = false
                },
                {
                    setSayDialog = "CGSayDialog"
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 0,
            say = "story_800827_099",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    bgm = "bgm_tomoshibi"
                }
            }
        },
        {
            role = 10001,
            say = "story_800827_100"
        },
        {
            role = 0,
            say = "story_800827_101"
        },
        {
            menu = {
                {
                    text = "story_800827_102",
                    jump = "Story_103"
                }
            }
        }
    },
    Story_103 = {
        {
            role = 10001,
            say = "story_800827_103"
        },
        {
            menu = {
                {
                    text = "story_800827_104",
                    jump = "Story_105"
                }
            }
        }
    },
    Story_105 = {
        {
            role = 10001,
            say = "story_800827_105"
        },
        {
            role = 10001,
            say = "story_800827_106"
        },
        {
            role = 10001,
            say = "story_800827_107"
        },
        {
            role = 10001,
            say = "story_800827_108"
        },
        {
            role = 10001,
            say = "story_800827_109"
        },
        {
            role = 10001,
            say = "story_800827_110"
        },
        {
            menu = {
                {
                    text = "story_800827_111",
                    jump = "Story_112"
                }
            }
        }
    },
    Story_112 = {
        {
            role = 10001,
            say = "story_800827_112"
        },
        {
            role = 10001,
            say = "story_800827_113"
        },
        {
            role = 0,
            say = "story_800827_114"
        },
        {
            role = 0,
            say = "story_800827_115"
        },
        {
            menu = {
                {
                    text = "story_800827_116",
                    jump = "Story_117"
                }
            }
        }
    },
    Story_117 = {
        {
            role = 10001,
            say = "story_800827_117"
        },
        {
            menu = {
                {
                    text = "story_800827_118",
                    jump = "Story_119"
                }
            }
        }
    },
    Story_119 = {
        {
            role = 10001,
            say = "story_800827_119"
        },
        {
            menu = {
                {
                    text = "story_800827_120",
                    jump = "Story_121"
                }
            }
        }
    },
    Story_121 = {
        {
            role = 10001,
            say = "story_800827_121"
        },
        -- 转场
        {
            commends = {
                {
                    scene = "cg_800827_2",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 2
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "black",
                    transition = "blur",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    shot = {
                        {
                            path = {94},
                            type = "curve",
                            time = 0,
                            focal = 1.1
                        }
                    }
                },
                {
                    scene = "cg_800827_3",
                    transition = "blur",
                    time = 1
                },
                {
                    delay = 0.3
                },
                {
                    shot = {
                        {
                            path = {94,116},
                            type = "line",
                            time = 5,
                            focal = 1.1
                        }
                    }
                },
                {
                    delay = 6
                },
                {
                    scene = "cg_800827_4",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 0.5
                },
                {
                    shot = {
                        {
                            path = {0},
                            type = "line",
                            time = 2,
                            focal = 1
                        }
                    }
                },
                {
                    delay = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800827_122",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 10001,
            say = "story_800827_123"
        },
        {
            role = 10001,
            say = "story_800827_124"
        },
        {
            role = 0,
            say = "story_800827_125"
        },
        {
            role = 10001,
            say = "story_800827_126"
        },
        {
            role = 0,
            say = "story_800827_127"
        },
        {
            role = 10001,
            say = "story_800827_128"
        },
        {
            role = 10001,
            say = "story_800827_129"
        },
        -- 转场
        {
            commends = {
                {
                    scene = "cg_800827_5",
                    transition = "blur",
                    time = 2
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 10001,
            say = "story_800827_130",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 0,
            say = "story_800827_131"
        },
        {
            menu = {
                {
                    text = "story_800827_132",
                    jump = "Story_133"
                }
            }
        }
    },
    Story_133 = {
        {
            role = 10001,
            say = "story_800827_133"
        },
        {
            role = 10001,
            say = "story_800827_134"
        },
        {
            role = 10001,
            say = "story_800827_135"
        },
        {
            role = 10001,
            say = "story_800827_136"
        },
        -- 转场
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    scene = "black",
                    transition = "blur",
                    time = 3
                },
                {
                    delay = 3
                },
                {
                    setSayDialog = "NarrationSayDialog"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_800827_137",
            commends = {
                {
                    sayDisplay = true
                },
            }
        },
        {
            role = 0,
            say = "story_800827_138"
        },
        {
            role = 0,
            say = "story_800827_139"
        },
        {
            role = 0,
            say = "story_800827_140"
        },
    },
}