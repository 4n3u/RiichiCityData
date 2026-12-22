return {
    -- 场景：万圣节活动主场景
    -- 角色：10022：不破真昼：role_name_10022

    -- 使用到的其他名称：
    -- story_role_name_800104:冻结魔女
    -- story_role_name_800109：冻结魔女？
    -- story_role_name_4：不破真昼？

    -- normal：待机
    -- smile：微笑
    -- however：无奈
    -- angry：生气
    -- shy：害羞
    title = "story_800145_title",
    desc = "story_800145_desc",
    chapter_id = "800145",
    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        -- 不破真昼冰雪
        [10022] = {
            role_id = 10022,
            name = "role_name_10022",
            skin_id = 1002202,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -50, y = -75}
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
                    role = 10022,
                    fadePos = "center",
                    state = "normal",
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 我还以为听见真相后，你就不会再来了。
        {
            role = 10022,
            say = "story_800145_001",
            state = "smile",
            sayRoleName = "story_role_name_800104",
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
        -- 这一次，你仍旧带来了很多糖果呢。
        {
            role = 10022,
            say = "story_800145_002",
            state = "smile",
            sayRoleName = "story_role_name_800104"
        },
        -- 选项：不能放任不管。
        {
            menu = {
                {
                    text = "story_800145_003",
                    jump = "Story_004"
                }
            }
        }
    },
    Story_004 = {
        -- 是吗……真是有责任心。
        {
            role = 10022,
            say = "story_800145_004",
            state = "however",
            sayRoleName = "story_role_name_800104"
        },
        -- 不过，阿克夏的记录者可能要失望了。
        {
            role = 10022,
            say = "story_800145_005",
            state = "smile",
            sayRoleName = "story_role_name_800104"
        },
        -- 我的命运早已被冻结，这里的故事再也不会继续。
        {
            role = 10022,
            say = "story_800145_006",
            state = "smile",
            sayRoleName = "story_role_name_800104"
        },
        -- 即便外界时间的流逝速度是魔境内的千万倍，她再等上亿万年，记录上也无法再多出一个字。
        {
            role = 10022,
            say = "story_800145_007",
            state = "smile",
            sayRoleName = "story_role_name_800104"
        },
        -- 你也不必介意她利用了你，毕竟，若是没有她的助力，我们也无法相遇。
        {
            role = 10022,
            say = "story_800145_008",
            state = "smile",
            sayRoleName = "story_role_name_800104"
        },
        -- 命运的齿轮所发出的“咔哒”声，是我在这里听过的最悦耳的音符。
        {
            role = 10022,
            say = "story_800145_009",
            state = "smile",
            sayRoleName = "story_role_name_800104"
        },
        -- 选项：那你呢？
        {
            menu = {
                {
                    text = "story_800145_010",
                    jump = "Story_011"
                }
            }
        }
    },
    Story_011 = {
        -- 我已经习惯了，现在的我，早已对外界失去了兴趣。
        {
            role = 10022,
            say = "story_800145_011",
            state = "smile",
            sayRoleName = "story_role_name_800104"
        },
        -- 我的情感，连同我的心脏一起被冻结，再也不会产生波动。
        {
            role = 10022,
            say = "story_800145_012",
            state = "smile",
            sayRoleName = "story_role_name_800104"
        },
        -- 因此，现在，你可以放心离去了。
        {
            role = 10022,
            say = "story_800145_013",
            state = "smile",
            sayRoleName = "story_role_name_800104"
        },
        -- 待多余的魔力自然消失之后，这里的一切就都将恢复原状。
        {
            role = 10022,
            say = "story_800145_014",
            state = "smile",
            sayRoleName = "story_role_name_800104"
        },
        -- 选项A：我想再多陪陪你
        -- 选项B：谢谢你，保重
        {
            menu = {
                {
                    text = "story_800145_015_1_1",
                    jump = "Story_015_1"
                },
                {
                    text = "story_800145_015_2_1",
                    jump = "Story_015_2"
                }
            }
        }
    },
    Story_015_1 = {
        -- 呵呵呵……明明我都那样警告你了，却还是这么一意孤行。
        {
            role = 10022,
            say = "story_800145_015_1_2",
            state = "smile",
            sayRoleName = "story_role_name_800104"
        },
        -- 该说你是同情心泛滥，还是不负责任呢？
        {
            role = 10022,
            say = "story_800145_015_1_3",
            state = "smile",
            sayRoleName = "story_role_name_800104"
        },
        -- ——立刻出去，不要再让我看见你。
        {
            role = 10022,
            say = "story_800145_015_1_4",
            state = "however",
            sayRoleName = "story_role_name_800104"
        },
        -- 冰冷又熟悉的狂风再度将你裹挟，仿佛又回到了最初的相遇。
        {
            role = 0,
            say = "story_800145_015_1_5",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10022,
                },
                {
                    cameraShake = true,
                    counnt = 10,
                    time = 0.3
                }
            }
        },
        -- 在被推出魔境之前，从弥漫视野的雪花中，你瞥见她的嘴角似乎流露出了……
        {
            role = 0,
            say = "story_800145_015_1_6"
        },
        -- 一丝温柔的笑意。
        {
            role = 0,
            say = "story_800145_015_1_7",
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
                    scene = "",
                    transition = "black",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        }
    },
    Story_015_2 = {
        -- 嗯……保重。
        {
            role = 10022,
            say = "story_800145_015_2_2",
            state = "smile",
            sayRoleName = "story_role_name_800104"
        },
        -- 你转身向外走去，她的目光似乎一直追随着你的背影。
        {
            role = 0,
            say = "story_800145_015_2_3",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10022
                }
            }
        },
        -- 在往外踏出的瞬间，你蓦地想回头再看她一眼，而魔境却已在此刻关上了大门。
        {
            role = 0,
            say = "story_800145_015_2_4"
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