return {
    -- 场景：雀丘活动室_无装饰物版本
    -- 角色：
    -- 10001:清美：role_name_10001
    -- 10002:三宅环奈:role_name_10002
    -- 99999:？？？;该ID用来表示任何玩家未看到的，但有对话的角色。

    -- 六个表情：
    -- normal:待机
    -- smile:微笑
    -- happy:开心
    -- however:无奈
    -- angry:生气
    -- shy:害羞

    title = "story_900001_title",
    desc = "story_900001_desc",

    -- 剧情开始
    -- 此时场景为全黑
    StoryStart = {
        {
			role = 0,
			say = "story_900001_001",
			-- 咔嚓——钥匙转动门锁，熟悉的景象映入眼帘。
            commends = {
                {
                    pauseBgm = true
                },
				{
                    effect = "effect_opendoor"
                }
            }
        },
        {
            role = 0,
            say = "story_900001_002",
            -- 雀丘的活动部室。

            -- 此时切换场景以及播放BGM
            commends = {
                {
                    scene = "activity_room"
                },
                {
                    bgm = "bgm_activity_room"
                }
            }
        },
        {
            role = 0,
            say = "story_900001_003",
            -- 和离开前似乎没什么不同，仔细观察的话，会发现增添了很多新的东西。
        },
        {
            role = 0,
            say = "story_900001_004",
            -- 部室里没有人。是来得太早了，还是……
        },
        {
            role = 99999,
            -- ???
            say = "story_900001_005"
            -- 队长……？
        },
        {
            role = 0,
            say = "story_900001_006"
            -- 熟悉的声音从身后传来……
        },
        {
            menu = true,
            items = {
                {
                    text = "story_900001_007",
                    jump = "Story_Ep1"
                }
            }
        }
    },

    Story_Ep1 = {
        -- 一色清美出现
        {
            commends = {
                {
                    fadeIn = true,
                    role = 10001,
                    state = "shy"
                },
                {
                    move = true,
                    role = 10001,
                    to = "center"
                }
            },
            role = 10001,
            say = "story_900001_008",
            -- 队长，真的是你！
        },
        {
            role = 10001,
            say = "story_900001_009"
            -- 可是为什么，你会突然离开，又突然……
        },
        {
            menu = true,
            items = {
                {
                    text = "story_900001_010_A",
                    -- ……
                    jump = "Story_Ep2_A"
                },
                {
                    text = "story_900001_010_B",
                    -- 抱歉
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
            -- ……我问了一个没有意义的问题呢。每个人都有自己的生活，队长也是。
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
            -- 不，队长没有道歉的必要。你一定是有自己的理由才不得不突然离开吧。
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
            -- 无论相遇还是分别，都是旅途中很常见的事情。清美我已经习惯啦~
        },
        {
            role = 10001,
            state = "normal",
            say = "story_900001_013"
            -- 相比起来，过去的事情都已经不重要了。虽然有些难以启齿，但请听我说……
        },
        {
            role = 10001,
            say = "story_900001_014"
            -- ……
        },
        {
            role = 10001,
            state = "smile",
            say = "story_900001_015"
            -- 欢迎回来，队长。
        },
        -- 环奈出现，清美退场
        {
            commends = {
                {
                    fadeOut = true,
                    role = 10001
                },
                {
                    fadeIn = true,
                    role = 10002,
                    state = "smile"
                },
                {
                    move = true,
                    role = 10002,
                    to = "center"
                }
            },
            role = 10002,
            say = "story_900001_016"
            -- 清美酱，太急了啦！
        },
        {
            role = 10002,
            say = "story_900001_017",
            state = "normal"
            -- 队长酱既然回来了，就不会连面都不和我们见一见就离开嘛(。-ω-)
        },
        {
            menu = true,
            items = {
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
            menu = true,
            items = {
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
        -- 清美和三宅同时出现
        {
            commends = {
                {
                    move = true,
                    role = 10002,
                    to = "right"
                },
                {
                    fadeIn = true,
                    role = 10001,
                    state = "shy"
                },
                {
                    move = true,
                    role = 10001,
                    to = "left"
                }
            },
            role = 10001,
            say = "story_900001_024"
            -- 队长，难道……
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
            menu = true,
            items = {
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
        }
    }
}