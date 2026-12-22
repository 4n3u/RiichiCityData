return {
    -- 场景：万圣节活动主场景
    -- 角色：10002：三宅环奈：role_name_10002

    -- 使用到的其他名称：
    -- story_role_name_800105:记录魔女
    -- story_role_name_800110：记录魔女？
    -- story_role_name_5：三宅环奈？

    -- normal：待机
    -- smile：微笑
    -- however：无奈
    -- angry：生气
    -- shy：害羞
    title = "story_800155_title",
    desc = "story_800155_desc",
    chapter_id = "800155",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        -- 三宅-万圣
        [10002] = {
            role_id = 10002,
            skin_id = 1000206,
            name = "role_name_10002",
            sex = 1,
            scale = {x = 0.93,y = 0.93},
            offset = {x = -120, y = -100}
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
                    role = 10002,
                    fadePos = "center",
                    state = "smile",
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 嗯嗯……又记录下了一些有趣的事情！
        {
            role = 10002,
            say = "story_800155_001",
            state = "smile",
            sayRoleName = "story_role_name_800105",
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
        -- 按照这个速度，魔女危机很快就能顺利解决了吧！
        {
            role = 10002,
            say = "story_800155_002",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 这里结束以后，我也要准备前往下一个事件节点了。
        {
            role = 10002,
            say = "story_800155_003",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 助手，以后我们可能就很难再相遇了，
        {
            role = 10002,
            say = "story_800155_004",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 非常感谢你的帮助，我也有将你好好地记录下来哦！
        {
            role = 10002,
            say = "story_800155_005",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 是怎么记录的呢？
        {
            menu = {
                {
                    text = "story_800155_006",
                    jump = "Story_007"
                }
            }
        }
    },
    Story_007 = {
        -- “阿克夏之书的协助者”！怎么样，很厉害的名号吧！
        {
            role = 10002,
            say = "story_800155_007",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 为什么不是“记录魔女的助手”？
        {
            menu = {
                {
                    text = "story_800155_008",
                    jump = "Story_009"
                }
            }
        }
    },
    Story_009 = {
        -- ……………………
        {
            role = 10002,
            say = "story_800155_009",
            state = "however",
            sayRoleName = "story_role_name_800105"
        },
        -- 虽然是这样没错，不过，记录者本人可是不能被写进书里的呢。
        {
            role = 10002,
            say = "story_800155_010",
            state = "however",
            sayRoleName = "story_role_name_800105"
        },
        -- 虽然我用“奈酱”与你一同经历了这段时光，但本质上我只是阿克夏之书的一部分。
        {
            role = 10002,
            say = "story_800155_011",
            state = "normal",
            sayRoleName = "story_role_name_800105"
        },
        -- 绝对的超脱于任何载体，仅仅作为一双眼睛而存在，
        {
            role = 10002,
            say = "story_800155_012",
            state = "normal",
            sayRoleName = "story_role_name_800105"
        },
        -- 这样的我……不能存在于任何故事里，更不能成为某个故事的一部分。
        {
            role = 10002,
            say = "story_800155_013",
            state = "normal",
            sayRoleName = "story_role_name_800105"
        },
        -- 就连你脑海中关于我的记忆，也会因此而成为“虚假之物”。
        {
            role = 10002,
            say = "story_800155_014",
            state = "normal",
            sayRoleName = "story_role_name_800105"
        },
        -- 很快，你就会开始怀疑我的真实性，接下来，就是漫长的遗忘……
        {
            role = 10002,
            say = "story_800155_015",
            state = "however",
            sayRoleName = "story_role_name_800105"
        },
        -- 不过没关系，因为人类，本来就是擅长遗忘的生物嘛！
        {
            role = 10002,
            say = "story_800155_016",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        {
            menu = {
                {
                    text = "story_800155_017",
                    jump = "Story_018"
                }
            }
        }
    },
    Story_018 = {
        -- ……………………
        {
            role = 10002,
            say = "story_800155_018",
            state = "however",
            sayRoleName = "story_role_name_800105"
        },
        -- 明明我都那样说了，而且，和记忆做斗争可是非常辛苦的哦！
        {
            role = 10002,
            say = "story_800155_019",
            state = "however",
            sayRoleName = "story_role_name_800105"
        },
        -- ……但是，助手你是个很坚定的人呢。
        {
            role = 10002,
            say = "story_800155_020",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 我可以问一下吗，你……会记住我的什么？
        {
            role = 10002,
            say = "story_800155_021",
            state = "shy",
            sayRoleName = "story_role_name_800105"
        },
        -- 选项A：可爱的一面！
        -- 选项B：认真的一面！
        -- 选项C：坏心眼的一面！
        {
            menu = {
                {
                    text = "story_800155_022_1_1",
                    jump = "Story_022_1"
                },
                {
                    text = "story_800155_022_2_1",
                    jump = "Story_022_2"
                },
                {
                    text = "story_800155_022_3_1",
                    jump = "Story_022_3"
                },
            }
        }
    },
    Story_022_1 = {
        -- 嗯嗯，确实，爸爸也说过我很可爱呢！
        {
            role = 10002,
            say = "story_800155_022_1_2",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        {
            jump = "Story_023"
        }
    },
    Story_022_2 = {
        -- 身为记录者，听见你这么说我很高兴喔！
        {
            role = 10002,
            say = "story_800155_022_2_2",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        {
            jump = "Story_023"
        }
    },
    Story_022_3 = {
        -- 哎？？居然记住的是坏的方面吗！
        {
            role = 10002,
            say = "story_800155_022_3_2",
            state = "angry",
            sayRoleName = "story_role_name_800105",
            commends = {
                {
                    shake = true,
                    count = 1
                }
            }
        },
        {
            jump = "Story_023"
        }
    },
    Story_023 = {
        -- 除此之外呢，还有其他的吗！
        {
            role = 10002,
            say = "story_800155_023",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 啊……抱歉，我问太多了。
        {
            role = 10002,
            say = "story_800155_024",
            state = "however",
            sayRoleName = "story_role_name_800105"
        },
        -- 说到底，仅仅是知道你会记住我这件事，我就已经很开心了，谢谢你！
        {
            role = 10002,
            say = "story_800155_025",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 这一次，不是作为阿克夏之书的一部分，而是作为我自己，向你表达感谢。
        {
            role = 10002,
            say = "story_800155_026",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 我也会好好记住你的，助手——“记录魔女的助手”！
        {
            role = 10002,
            say = "story_800155_027",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadePos = 0.3,
                    role = 10002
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