return {
    -- 场景：万圣节活动主场景
    -- 角色：10021：小仓奏：role_name_10021

    -- 使用到的其他名称：
    -- story_role_name_800101:虚荣魔女
    -- story_role_name_1：小仓奏？

    -- normal：待机
    -- smile：微笑
    -- however：无奈
    -- angry：生气
    -- shy：害羞
    title = "story_800115_title",
    desc = "story_800115_desc",
    chapter_id = "800115",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        -- 小仓奏万圣
        [10021] = {
            role_id = 10021,
            skin_id = 1002103,
            name = "role_name_10021",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -30, y = -30}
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
                    role = 10021,
                    fadePos = "center",
                    state = "however"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 你……好像我的一个朋友。
        {
            role = 10021,
            say = "story_800115_001",
            state = "however",
            sayRoleName = "story_role_name_800101",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "bgm_halloween"
                }
            }
        },
        -- 选项：朋友？
        {
            menu = {
                {
                    text = "story_800115_002",
                    jump = "Story_003"
                }
            }
        }
    },
    Story_003 = {
        -- 是的，她是我的中学同学，“奏炭”最初就是她设计出来的角色哦！
        {
            role = 10021,
            say = "story_800115_003",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 嘻嘻嘻~那个时候，我们是班上有名的阴暗二人组呢！
        {
            role = 10021,
            say = "story_800115_004",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 课后总是聚在一起看漫画、打游戏，和班上的现充女子们格格不入。
        {
            role = 10021,
            say = "story_800115_005",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 她的梦想是成为一名职业插画家，一直为此而努力着，画画的技术超厉害！
        {
            role = 10021,
            say = "story_800115_006",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 我则是用课余时间学习3D建模，以她设计的角色来练习，小天使奏炭是我俩的得意之作呢！
        {
            role = 10021,
            say = "story_800115_007",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 和你一起思考直播方案的时候，我想起了自己和她曾为了让奏炭“活”过来而做的努力——
        {
            role = 10021,
            say = "story_800115_008",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 角色设定怎样才吸引人，行为习惯怎么样会比较可爱，她会穿着怎样的服装……
        {
            role = 10021,
            say = "story_800115_009",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 除了奏炭，我们还尝试过制作绘本和游戏哦！在校园祭展出的时候可是大受好评呢！
        {
            role = 10021,
            say = "story_800115_010",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 还有还有………………
        {
            role = 10021,
            say = "story_800115_011",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 奇怪，那个时候，我们竟然在一起做过那么多事吗？
        {
            role = 10021,
            say = "story_800115_012",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 我们曾一起经历过的那些时光，一起完成过的作品，
        {
            role = 10021,
            say = "story_800115_013",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 还有未来要组建一个同人兴趣社团、制作出堪比《XX幻想》的奇幻世界观的约定……
        {
            role = 10021,
            say = "story_800115_014",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- ……咦？为什么……
        {
            role = 10021,
            say = "story_800115_016",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 为什么，我会将这些……
        {
            role = 10021,
            say = "story_800115_016",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- ……全都忘了呢？
        {
            role = 10021,
            say = "story_800115_017",
            state = "however",
            sayRoleName = "story_role_name_800101",
            fontSize = 24
        },
        -- 选项：或许现实中还是有很多值得留念的东西。
        {
            menu = {
                {
                    text = "story_800115_018",
                    jump = "Story_019"
                }
            }
        }
    },
    Story_019 = {
        -- ……………………
        {
            role = 10021,
            say = "story_800115_019",
            state = "however",
            sayRoleName = "story_role_name_800101",
            fontSize = 36
        },
        -- 可是，现在察觉到的话，已经太晚了啊……我已经没有办法去遵守和她的约定了。
        {
            role = 10021,
            say = "story_800115_020",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 更糟糕的是，我还把我们共同的作品，“奏炭”，占为己有……
        {
            role = 10021,
            say = "story_800115_021",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 什么小天使，我根本只是个人渣而已！
        {
            role = 10021,
            say = "story_800115_022",
            state = "angry",
            sayRoleName = "story_role_name_800101",
            fontSize = 48,
            commends = {
                {
                    action = "shake",
                    role = 10021,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 可是奏炭因你而“活”过来了。
        {
            menu = {
                {
                    text = "story_800115_023",
                    jump = "Story_024"
                }
            }
        }
    },
    Story_024 = {
        -- 哎？因为我，奏炭“活”过来了……？
        {
            role = 10021,
            say = "story_800115_024",
            state = "shy",
            sayRoleName = "story_role_name_800101",
            fontSize = 36
        },
        -- 可是……奏炭的外壳里面，是我……
        {
            role = 10021,
            say = "story_800115_025",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        {
            menu = {
                {
                    text = "story_800115_026",
                    jump = "Story_027"
                }
            }
        }
    },
    Story_027 = {
        -- ……………………
        {
            role = 10021,
            say = "story_800115_027",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 你说得没错。
        {
            role = 10021,
            say = "story_800115_028",
            state = "normal",
            sayRoleName = "story_role_name_800101"
        },
        -- 我不是奏炭，奏炭也不是我。
        {
            role = 10021,
            say = "story_800115_029",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 奏炭——只是奏炭而已！
        {
            role = 10021,
            say = "story_800115_030",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 虚拟空间中，粉丝们的爱意并不是给我的，而是给奏炭的……
        {
            role = 10021,
            say = "story_800115_031",
            state = "normal",
            sayRoleName = "story_role_name_800101"
        },
        -- 呀！我想起来了！用奏炭来进行虚拟偶像活动的最初目的……
        {
            role = 10021,
            say = "story_800115_032",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 不就是要让大家爱上这个由我们创造出来的角色吗！
        {
            role = 10021,
            say = "story_800115_033",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 咦？等等……这样说的话，难道我们已经成功了吗？
        {
            role = 10021,
            say = "story_800115_034",
            state = "shy",
            sayRoleName = "story_role_name_800101"
        },
        -- 奏炭，真的曾在那个世界中，像一个真实存在过的天使一样，
        {
            role = 10021,
            say = "story_800115_035",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 为大家带来快乐……被大家所爱着吗？
        {
            role = 10021,
            say = "story_800115_036",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        {
            menu = {
                {
                    text = "story_800115_037",
                    jump = "Story_038"
                }
            }
        }
    },
    Story_038 = {
        -- ……………………
        {
            role = 10021,
            say = "story_800115_038",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 谢谢你，助手。
        {
            role = 10021,
            say = "story_800115_039",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 能得知这样的消息，真是太好了。
        {
            role = 10021,
            say = "story_800115_040",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 没想到，像我这样爱慕虚荣又喜欢逃避的家伙，竟有一天也能得到来自别人的肯定。
        {
            role = 10021,
            say = "story_800115_041",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 这个世界……
        {
            role = 10021,
            say = "story_800115_042",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 果然是温柔的呢！
        {
            role = 10021,
            say = "story_800115_043",
            state = "smile",
            sayRoleName = "story_role_name_800101"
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
                    fadeOut = 0.3,
                    role = 10021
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
