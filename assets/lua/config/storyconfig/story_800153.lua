return {
    -- 场景：万圣节活动主场景
    -- 角色：10002：三宅环奈：role_name_10002

    -- 使用到的其他名称：
    -- story_role_name_800105:记录魔女
    -- story_role_name_800110：记录魔女？
    -- story_role_name_5：三宅环奈？

    -- normal：待机
    -- doubt：疑惑
    -- smile：微笑
    -- however：无奈
    -- angry：生气
    -- shy：害羞
    title = "story_800153_title",
    desc = "story_800153_desc",
    chapter_id = "800153",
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
                    state = "normal",
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 嗯嗯，原来如此……
        {
            role = 10002,
            say = "story_800153_001",
            state = "normal",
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
        -- 虚荣魔女想要获得关注，魅惑魔女希望不被人所爱，
        {
            role = 10002,
            say = "story_800153_002",
            state = "however",
            sayRoleName = "story_role_name_800105"
        },
        -- 狂热魔女试图教会所有人舞蹈，冻结魔女喜欢听你讲故事……
        {
            role = 10002,
            say = "story_800153_003",
            state = "however",
            sayRoleName = "story_role_name_800105"
        },
        -- 哎？只是听你讲故事而已吗？！
        {
            role = 10002,
            say = "story_800153_004",
            state = "however",
            sayRoleName = "story_role_name_800105"
        },
        -- 奇怪，还以为她会做出什么更加……
        {
            role = 10002,
            say = "story_800153_005",
            state = "however",
            sayRoleName = "story_role_name_800105"
        },
        -- 选项：更加……？
        {
            menu = {
                {
                    text = "story_800153_006",
                    jump = "Story_007"
                }
            }
        }
    },
    Story_007 = {
        -- 更加像一名少女的事情！毕竟你看，她的年龄其实也不大嘛！
        {
            role = 10002,
            say = "story_800153_007",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 果然，大家都很有趣，来到这里是个正确的决定呢！
        {
            role = 10002,
            say = "story_800153_008",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 助手，继续加油吧！
        {
            role = 10002,
            say = "story_800153_009",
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