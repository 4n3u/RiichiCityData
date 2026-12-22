return {
    -- 场景：万圣节活动主场景
    -- 角色：10021：小仓奏：role_name_10021

    -- 使用到的其他名称：
    -- story_role_name_800101:虚荣魔女
    -- story_role_name_800106：虚荣魔女？
    -- story_role_name_1：小仓奏？

    -- normal：待机
    -- smile：微笑
    -- however：无奈
    -- angry：生气
    -- shy：害羞
    title = "story_800116_title",
    desc = "story_800116_desc",
    chapter_id = "800116",

    -- 剧情开始
    StoryStart = {
        -- ……………………
        {
            role = 10021,
            say = "story_800116_001",
            state = "however",
            sayRoleName = "story_role_name_800106",
            commends = {
                {
                    fadeIn = true,
                    role = 10021
                },
                {
                    move = true,
                    role = 10021,
                    to = "center"
                },
                {
                    scene = "bg_halloween"
                },
                {
                    resumeBgm = true
                }
            }
        },
        -- 噗——你在紧张什么呀，队长？
        {
            role = 10021,
            say = "story_800116_002",
            state = "smile",
            sayRoleName = "story_role_name_800106"
        },
        -- 选项：“队长”？难道说？
        {
            menu = true,
            items = {
                {
                    text = "story_800116_003",
                    jump = "Story_004"
                }
            }
        }
    },
    Story_004 = {
        -- 她已经离开了哦，那个“虚荣魔女”。
        {
            role = 10021,
            say = "story_800116_004",
            state = "smile"
        },
        -- 托她的福，我的SNS粉丝量一下子增加了好多！
        {
            role = 10021,
            say = "story_800116_005",
            state = "smile"
        },
        -- 啊，这里面也有队长你的功劳哦！
        {
            role = 10021,
            say = "story_800116_006",
            state = "smile"
        },
        -- 再加把劲的话，说不定真的可以达到“百万粉丝”的目标呢！
        {
            role = 10021,
            say = "story_800116_007",
            state = "smile"
        },
        -- 选项：还来？！
        {
            menu = true,
            items = {
                {
                    text = "story_800116_008",
                    jump = "Story_009"
                }
            }
        }
    },
    Story_009 = {
        -- 诶？人家也想要获得流量和关注嘛！
        {
            role = 10021,
            say = "story_800116_009",
            state = "however"
        },
        -- 队长，你就只肯帮那个魔女，不肯帮人家，是吗？
        {
            role = 10021,
            say = "story_800116_010",
            state = "angry",
            commends = {
                {
                    shake = true,
                    role = 10021,
                    count = 2
                }
            }
        },
        -- 选项：可是她……她最后……
        {
            menu = true,
            items = {
                {
                    text = "story_800116_011",
                    jump = "Story_012"
                }
            }
        }
    },
    Story_012 = {
        -- ……………………
        {
            role = 10021,
            say = "story_800116_012",
            state = "angry"
        },
        -- 我不会变成她那样哦。
        {
            role = 10021,
            say = "story_800116_013",
            state = "angry"
        },
        -- 因为，相比起那些陌生的关注和爱意，我有更加、更加重要的东西想去珍惜。
        {
            role = 10021,
            say = "story_800116_014",
            state = "smile"
        },
        -- 那可是十亿、百亿关注都比不过的，仅仅一个就够的珍宝！
        {
            role = 10021,
            say = "story_800116_015",
            state = "smile"
        },
        -- 我有点好奇……是什么？
        {
            menu = true,
            items = {
                {
                    text = "story_800116_016",
                    jump = "Story_017"
                }
            }
        }
    },
    Story_017 = {
        -- 诶……好奇？
        {
            role = 10021,
            say = "story_800116_017",
            state = "shy",
            commends = {
                {
                    shake = true,
                    role = 10021,
                    count = 1
                }
            }
        },
        -- 嗯哼，要不要告诉队长呢？
        {
            role = 10021,
            say = "story_800116_018",
            state = "smile"
        },
        -- 嘻嘻嘻……
        {
            role = 10021,
            say = "story_800116_019",
            state = "smile"
        },
        -- 最后，奏仍旧没有说出她所珍视的那个“珍宝”为何物。
        {
            role = 0,
            say = "story_800116_020",
            state = "angry"
        },
        -- 幸运的是，虚荣魔女的危机被顺利解决，祝愿她的灵魂能从此获得安宁。
        {
            role = 0,
            say = "story_800116_021",
            state = "angry"
        },
    }
}