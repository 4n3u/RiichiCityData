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

    title = "story_800113_title",
    desc = "story_800113_desc",
    chapter_id = "800113",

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
                    state = "smile"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 感谢“机车骑士哈姆雷特”的礼物！礼物留言是“想让奏炭嫁给我”……
        {
            role = 10021,
            say = "story_800113_001",
            state = "smile",
            sayRoleName = "story_role_name_800101",
            commends = {
                {
                    sayDisplay = true,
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
        -- 如果我能够化作七十亿个分身，其中一个的我就会成为你的妻子，与你相伴一生。
        {
            role = 10021,
            say = "story_800113_002",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 可惜，奏炭只有一个，为了让其他粉丝也能在孤独的黑夜感受到奏炭带来的温暖……
        {
            role = 10021,
            say = "story_800113_003",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 奏炭最好的归宿果然还是这里，在这座虚拟而透明的数据茧房中，陪伴着你们每一个人！
        {
            role = 10021,
            say = "story_800113_004",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 为这个世界的大家带来幸福与温暖，就是奏炭我身为天使的使命呀！
        {
            role = 10021,
            say = "story_800113_005",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 今天的直播就到此结束啦，期望在下一个星光闪耀的夜晚也与大家相遇！
        {
            role = 10021,
            say = "story_800113_006",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- ……………………
        {
            role = 10021,
            say = "story_800113_007",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 太慢了！人气增长的速度太慢了啦！
        {
            role = 10021,
            say = "story_800113_008",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 为什么？明明特意选了一副看起来还不错的外壳……
        {
            role = 10021,
            say = "story_800113_009",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 弱小博主在SNS上可是连呼吸的权利都会被剥夺的呀！
        {
            role = 10021,
            say = "story_800113_010",
            state = "angry",
            sayRoleName = "story_role_name_800101",
            fontSize = 48,
            commends = {
                {
                    action = "shake",
                    role = 10021,
                    time = 0.3,
                    count = 10
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 随着虚荣魔女情绪的波动，梦限幻界的扩张速度明显加快了。
        {
            role = 0,
            say = "story_800113_011",
            fontSize = 36
        },
        -- 证据是她的SNS关注人数突然不正常地暴涨了近一万。
        {
            role = 0,
            say = "story_800113_012",
        },
        -- 这意味着有几乎相同数字的人在一刹那被卷入到这个扭曲的空间中。
        {
            role = 0,
            say = "story_800113_013",
        },
        -- 选项：冷静！
        {
            menu = {
                {
                    text = "story_800113_014",
                    jump = "Story_015"
                }
            }
        }
    },
    Story_015 = {
        -- 助手！现在是你该发挥作用的时候了！
        {
            role = 10021,
            say = "story_800113_015",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 快告诉我，在这个世界涨粉最快的方法是什么！
        {
            role = 10021,
            say = "story_800113_016",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 选项A：硬核游戏
        -- 选项B：歌舞创作
        -- 选项C：福利直播
        {
            menu = {
                {
                    text = "story_800113_017_1_1",
                    jump = "Story_017_1"
                },
                {
                    text = "story_800113_017_2_1",
                    jump = "Story_017_2"
                },
                {
                    text = "story_800113_017_3_1",
                    jump = "Story_017_3"
                },
            }
        }
    },
    Story_017_1 = {
        -- 哎？你该不会说的是那种，只要不小心死掉一次，身上的金钱、经验值就会全部掉光……
        {
            role = 10021,
            say = "story_800113_017_1_2",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 以折磨玩家为乐的超高难度游戏吧？要玩这种游戏吗？！
        {
            role = 10021,
            say = "story_800113_017_1_3",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        {
            jump = "Story_018"
        }
    },
    Story_017_2 = {
        -- 歌舞……虽然以前有尝试学习过，但人家完全没自信啊……
        {
            role = 10021,
            say = "story_800113_017_2_2",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 不过，既然是你提出来的方案，作曲、编舞什么的你应该能解决吧？
        {
            role = 10021,
            say = "story_800113_017_2_3",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        {
            jump = "Story_018"
        }
    },
    Story_017_3 = {
        -- 福、福利……？现在这样还不够吗？
        {
            role = 10021,
            say = "story_800113_017_3_2",
            state = "shy",
            sayRoleName = "story_role_name_800101",
            commends = {
                {
                    action = "shake",
                    role = 10021,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 等等，让我看看那些热门博主是怎么做的……喔喔……原来如此……
        {
            role = 10021,
            say = "story_800113_017_3_3",
            state = "shy",
            sayRoleName = "story_role_name_800101"
        },
        {
            jump = "Story_018"
        }
    },
    Story_018 = {
        -- 虽然不知道到底会不会有效，总之，只能先尝试着做一做了。
        {
            role = 10021,
            say = "story_800113_018",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 助手，你可要全力协助我才行哦！
        {
            role = 10021,
            say = "story_800113_019",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 选项：我尽力
        {
            menu = {
                {
                    text = "story_800113_020",
                    jump = "Story_021"
                }
            }
        }
    },
    Story_021 = {
        -- 经过一番努力后，奏炭的粉丝量显著提升了！
        {
            role = 0,
            say = "story_800113_021",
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