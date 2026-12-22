return {
    -- 场景：万圣节活动主场景
    -- 角色：10002：三宅环奈：role_name_10002

    -- 使用到的其他名称：
    -- story_role_name_0:???
    -- story_role_name_5：三宅环奈？
    -- story_role_name_800105：记录魔女

    -- 三宅环奈的表情：
    -- normal：待机
    -- happy：开心
    -- smile：微笑
    -- however：无奈
    -- angry：生气
    -- shy：害羞

    title = "story_800101_title",
    desc = "story_800101_desc",
    chapter_id = "800101",

    -- 剧情开始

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
        -- 小仓奏万圣
        [10021] = {
            role_id = 10021,
            skin_id = 1002103,
            name = "role_name_10021",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -30, y = -30}
        },
        -- 夏海万圣
        [10009] = {
            role_id = 10009,
            name = "role_name_10009",
            skin_id = 1000902,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -100, y = -60}
        },
        -- 百合香
        [10007] = {
            role_id = 10007,
            skin_id = 1000703,
            name = "role_name_10007",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -100, y = -55}
        },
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
                }
            }
        },
        -- 我：在我看来，此刻无疑是发生了一些状况之外的事。
        {
            role = 0,
            say = "story_800101_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        -- BGM响起，开始时没有响起主要作为过渡。
        -- 我：本该人满为患的万圣节主题公园中，不知为何只有我一个人。
        {
            role = 0,
            say = "story_800101_002",
            commends = {
                {
                    bgm = "bgm_halloween",
                    time = 2
                }
            }
        },
        -- 我：时间没错，地点也是对的，那么，这个情况究竟是……
        {

            role = 0,
            say = "story_800101_003"
        },
        -- ??? : 面对出乎意料的处境，没有惊慌失措，而是立刻展开了冷静的思考。
        {
            role = 10002,
            say = "story_800101_004",
            sayRoleName = "story_role_name_0"
        },
        -- 奈酱出现
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- ？？？:处变不惊、镇定自若，看起来是一名非常可靠的角色呢！
        {
            role = 10002,
            say = "story_800101_005",
            sayRoleName = "story_role_name_0",
        },
        -- 选项A：奈酱？
        -- 选项B：粽子？
        {
            menu = {
                {
                    text = "story_800101_006_1_1",
                    jump = "Story_006_1"
                },
                {
                    text = "story_800101_006_2_1",
                    jump = "Story_006_2"
                }
            }
        }
    },

    Story_006_1 = {
        -- ???:奈酱？你是说这具身体的原主人吗？
        {
            role = 10002,
            say = "story_800101_006_1_2",
            sayRoleName = "story_role_name_0",
            state = "however"
        },
        -- ???:嗯嗯，好好地记住了！真是可爱的名字！
        {
            role = 10002,
            say = "story_800101_006_1_3",
            sayRoleName = "story_role_name_0",
            state = "smile"
        },
        {
            jump = "Story_007"
        }
    },

    Story_006_2 = {
        -- ???:粽子？让我想想……一种食物？
        {
            role = 10002,
            say = "story_800101_006_2_2",
            sayRoleName = "story_role_name_0",
            state = "however"
        },
        -- ???:用竹叶包裹着的糯米团，还有咸的和甜的……哪种更好吃呢？
        {
            role = 10002,
            say = "story_800101_006_2_3",
            sayRoleName = "story_role_name_0",
            state = "smile"
        },
        {
            jump = "Story_007"
        }
    },

    Story_007 = {
        -- 我：不知为何，面前的奈酱让我产生了一种似是而非的陌生感。
        {
            role = 0,
            say = "story_800101_007"
        },
        -- 我：不真实的、冷冰冰的死亡气息，在我的脖颈周围缠绕。
        {
            role = 0,
            say = "story_800101_008"
        },
        -- ???:看来你察觉到了呢，真是敏锐呀！
        {
            role = 10002,
            say = "story_800101_009",
            sayRoleName = "story_role_name_0",
            state = "smile"
        },
        -- 记录魔女：我名为记录魔女，不是你所熟悉的那个孩子哦！
        {
            role = 10002,
            say = "story_800101_010",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 记录魔女：因为某些原因，我和另外四位来自异度位面的幽灵一起穿越到了这个世界，
        {
            role = 10002,
            say = "story_800101_011",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 记录魔女：各自附身在和我们相性相似的人类身上，化作了名为“魔女”的特殊存在。
        {
            role = 10002,
            say = "story_800101_012",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 记录魔女：由我们身上溢出的魔力，形成了你现在所处的这个空间。
        {
            role = 10002,
            say = "story_800101_013",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 记录魔女：——梦限幻界！一个扭曲了位面的次元裂缝！
        {
            role = 10002,
            say = "story_800101_014",
            sayRoleName = "story_role_name_800105",
            state = "smile"
        },
        -- 记录魔女：我们存在的时间越长，梦限幻界的范围就越大，
        {
            role = 10002,
            say = "story_800101_015",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 记录魔女：放任不管的话，说不定最终会吞噬整个世界呢！
        {
            role = 10002,
            say = "story_800101_016",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 选项A：？？？
        -- 选项B：好中二的设定，然后呢？
        {
            menu = {
                {
                    text = "story_800101_017_1_1",
                    jump = "Story_017_1"
                },
                {
                    text = "story_800101_017_2_1",
                    jump = "Story_017_2"
                }
            }
        }
    },

    Story_017_1 = {
        -- 记录魔女：在听到超乎想象的事情时，露出了惊讶而且疑惑的表情。
        {
            role = 10002,
            say = "story_800101_017_1_2",
            sayRoleName = "story_role_name_800105",
            state = "however"
        },
        -- 记录魔女：嗯嗯，好好地记录下来了！
        {
            role = 10002,
            say = "story_800101_017_1_3",
            sayRoleName = "story_role_name_800105",
            state = "smile"
        },
        {
            jump = "Story_018"
        }
    },
    Story_017_2 = {
        -- 记录魔女：中二？是指离奇、夸张还有……呃，令人感到尴尬？
        {
            role = 10002,
            say = "story_800101_017_2_2",
            sayRoleName = "story_role_name_800105",
            state = "however"
        },
        -- 记录魔女：真是一个有趣的词汇！又学到了新的知识呢！
        {
            role = 10002,
            say = "story_800101_017_2_3",
            sayRoleName = "story_role_name_800105",
            state = "smile"
        },
        {
            jump = "Story_018"
        }

    },
    Story_018 = {
        -- 记录魔女：呀！一不小心跑题了！
        {
            role = 10002,
            say = "story_800101_018",
            sayRoleName = "story_role_name_800105",
            state = "however"
        },
        -- 记录魔女：言归正传，梦限幻界的产生是源自魔女的魔力，而魔女的魔力又是源自她们的执念或症结。
        {
            role = 10002,
            say = "story_800101_019",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 记录魔女：比方说我，我的执念是见证和记录另外四名魔女来到这个世界后将会产生的影响和结果。
        {
            role = 10002,
            say = "story_800101_020",
            sayRoleName = "story_role_name_800105",
            state = "smile"
        },
        -- 记录魔女：如果无法完成这件事，我的执念就无法消除，梦限幻界就会无限扩张……
        {
            role = 10002,
            say = "story_800101_021",
            sayRoleName = "story_role_name_800105",
            state = "however"
        },
        -- 记录魔女：反之，如果我成功见证和记录了一切，那么我的魔力就会随着执念一同消失！
        {
            role = 10002,
            say = "story_800101_022",
            sayRoleName = "story_role_name_800105",
            state = "however"
        },
        -- 记录魔女：梦限幻界逐渐消散，我也会回到我原来的世界，奈酱的意识也将重新占据这具身体。
        {
            role = 10002,
            say = "story_800101_023",
            sayRoleName = "story_role_name_800105",
            state = "however"
        },
        -- 记录魔女：一切都会恢复正常哦！听起来很简单吧！
        {
            role = 10002,
            say = "story_800101_024",
            sayRoleName = "story_role_name_800105",
            state = "smile"
        },
        -- 记录魔女：——但其实并不是哦，如果没有助手帮忙的话，这件事会变成一辈子也无法实现的妄想呢。
        {
            role = 10002,
            say = "story_800101_025",
            sayRoleName = "story_role_name_800105",
            state = "however"
        },
        -- 选项：为什么？
        {
            menu = {
                {
                    text = "story_800101_026",
                    jump = "Story_027"
                }
            }
        }
    },
    Story_027 = {
        -- 记录魔女：魔女无法离开自己的梦限幻界，不过随着范围扩大，倒是可能和其他的梦限幻界产生交集。
        {
            role = 10002,
            say = "story_800101_027",
            sayRoleName = "story_role_name_800105",
            state = "however"
        },
        -- 记录魔女：而根本问题在第二点：魔女，只要执念和症结没有消失，自己就会永无止境地存在下去。
        {
            role = 10002,
            say = "story_800101_028",
            sayRoleName = "story_role_name_800105",
            state = "however"
        },
        -- 记录魔女：也就是说——根本没有“结果”可言嘛！！
        {
            role = 10002,
            say = "story_800101_029",
            sayRoleName = "story_role_name_800105",
            state = "angry"
        },
        -- 记录魔女：所谓结果啊，是最终的结局，是不可更改的过往，是被盖棺定论的历史。
        {
            role = 10002,
            say = "story_800101_030",
            sayRoleName = "story_role_name_800105",
            state = "however"
        },
        -- 记录魔女：换句话说，只有当这些魔女们从这个世界真正消失的那一刻，我的执念才有得到满足的可能。
        {
            role = 10002,
            say = "story_800101_031",
            sayRoleName = "story_role_name_800105",
            state = "however"
        },
        -- 记录魔女：而这一点，靠我自己是不可能做到的！
        {
            role = 10002,
            say = "story_800101_032",
            sayRoleName = "story_role_name_800105",
            state = "however"
        },
        -- 记录魔女：我是记录魔女，干预观测对象的做法是绝对——绝对禁止的！！
        {
            role = 10002,
            say = "story_800101_033",
            sayRoleName = "story_role_name_800105",
            state = "however"
        },
        -- 选项A：那这个世界不是完蛋了？
        -- 选项B：靠助手就可以做到？
        {
            menu = {
                {
                    text = "story_800101_034_1_1",
                    jump = "Story_034_1"
                },
                {
                    text = "story_800101_034_2_1",
                    jump = "Story_034_2"
                }
            }
        }
    },
    Story_034_1 = {
        -- 记录魔女：嘛……这倒不是我关心的事啦~
        {
            role = 10002,
            say = "story_800101_034_1_2",
            sayRoleName = "story_role_name_800105",
            state = "smile"
        },
        {
            jump = "Story_035"
        }
    },
    Story_034_2 = {
        -- 记录魔女：不知道，不过说不定哦！
        {
            role = 10002,
            say = "story_800101_034_2_2",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        {
            jump = "Story_035"
        }
    },

    Story_035 = {
        -- 记录魔女：说到底，这其实是“你们”——这个世界的人应该关心的事才对吧？
        {
            role = 10002,
            say = "story_800101_035",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 记录魔女：为了防止世界因此而毁灭，你们所做出的应对魔女们的行动——
        {
            role = 10002,
            say = "story_800101_036",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 记录魔女：本身也是会被我记录下来的事件呢！
        {
            role = 10002,
            say = "story_800101_037",
            sayRoleName = "story_role_name_800105",
            state = "smile"
        },
        -- 选项：我们的行动？
        {
            menu = {
                {
                    text = "story_800101_038",
                    jump = "Story_039"
                }
            }
        }
    },
    Story_039 = {
        -- 记录魔女：看你一头雾水，我就给你提供一些情报好了。
        {
            role = 10002,
            say = "story_800101_039",
            sayRoleName = "story_role_name_800105",
            state = "smile"
        },
        -- 记录魔女：前面已经说过了，一共有五名魔女，除我以外，另外四名魔女和被附身的对象分别是——
        {
            role = 10002,
            say = "story_800101_040",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 将三宅隐藏，出现夏海真凛
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10002
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10009,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 记录魔女：魅惑魔女夏海真凛、
        {
            role = 10009,
            say = "story_800101_041",
            sayRoleName = "story_role_name_800105",
            gray = "none"
        },
        -- 夏海隐藏，出现百合香
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10009
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10007,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 记录魔女：狂热魔女五月女百合香、
        {
            role = 10007,
            say = "story_800101_042",
            sayRoleName = "story_role_name_800105",
            gray = "none"
        },
        -- 夏海隐藏，出现小仓奏
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10007
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 记录魔女：虚荣魔女小仓奏
        {
            role = 10021,
            say = "story_800101_043",
            sayRoleName = "story_role_name_800105",
            gray = "none"
        },
        -- 小仓奏隐藏，出现不破真昼
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10022,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 记录魔女：以及……
        {
            role = 10022,
            say = "story_800101_044",
            sayRoleName = "story_role_name_800105",
            gray = "none"
        },
        -- 记录魔女：唔，最后这位稍微有些特殊——冻结魔女不破真昼。
        {
            role = 10022,
            say = "story_800101_045",
            sayRoleName = "story_role_name_800105",
        },
        -- 记录魔女：她似乎…………
        {
            role = 10022,
            say = "story_800101_046",
            sayRoleName = "story_role_name_800105",
        },
        -- 不破真昼隐藏，三宅环奈出现
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10022
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 记录魔女：总之就是这些啦！
        {
            role = 10002,
            say = "story_800101_047",
            sayRoleName = "story_role_name_800105",
            state = "smile",
        },
        -- 选项A：你是不是隐瞒了什么？
        -- 选项B：你想让我忽略刚刚那个诡异的迟疑吗？
        {
            menu = {
                {
                    text = "story_800101_048_1_1",
                    jump = "Story_048_1"
                },
                {
                    text = "story_800101_048_2_1",
                    jump = "Story_048_2"
                }
            }
        }
    },
    Story_048_1 = {
        -- 记录魔女：我们可是利益一致哦！
        {
            role = 10002,
            say = "story_800101_048_1_2",
            sayRoleName = "story_role_name_800105",
            state = "smile"
        },
        {
            jump = "Story_049"
        }
    },

    Story_048_2 = {
        -- 记录魔女：赶快行动起来吧！
        {
            role = 10002,
            say = "story_800101_048_2_2",
            sayRoleName = "story_role_name_800105",
            state = "smile"
        },
        {
            jump = "Story_049"
        }
    },

    Story_049 = {
        -- 记录魔女：你要做的事情很简单，那就是——去收集万圣节的糖果吧！
        {
            role = 10002,
            say = "story_800101_049",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 选项：糖果？
        {
            menu = {
                {
                    text = "story_800101_050",
                    jump = "Story_051"
                }
            }
        }
    },

    Story_051 = {
        -- 记录魔女：不是普通的糖果，而是“万圣节的糖果”！
        {
            role = 10002,
            say = "story_800101_051",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 记录魔女：我翻查了记录哦，这个世界所谓“万圣节”，原本就是为徘徊于世的死灵们设立的节日。
        {
            role = 10002,
            say = "story_800101_052",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 记录魔女：在这一天，为了让那些死灵们回归死后世界，特别准备了满怀着人们心愿的祭祀品。
        {
            role = 10002,
            say = "story_800101_053",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 记录魔女：将祭祀品送给死灵，使他们得到满足，从而离开生者的世界，驱逐灾祸。
        {
            role = 10002,
            say = "story_800101_054",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 记录魔女：这种仪式演化到如今，就是所谓的“Treat or trick”！
        {
            role = 10002,
            say = "story_800101_055",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 记录魔女：对于魔女们，敬奉糖果虽不能令她们直接返回原世界
        {
            role = 10002,
            say = "story_800101_056",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 记录魔女：但能起到安抚魔力、获取好感的效果！这样，你就能接近并倾听她们的心声
        {
            role = 10002,
            say = "story_800101_057",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 记录魔女：找到解开执念和症结的方法后，就能顺利地解除这场大危机啦！
        {
            role = 10002,
            say = "story_800101_058",
            sayRoleName = "story_role_name_800105",
            state = "smile"
        },
        -- 选项A：你看起来很兴奋的样子。
        -- 选项B：该不会只是你想吃糖果吧？
        {
            menu = {
                {
                    text = "story_800101_059_1_1",
                    jump = "Story_059_1"
                },
                {
                    text = "story_800101_059_2_1",
                    jump = "Story_059_2"
                }
            }
        }
    },

    Story_059_1 = {
        -- 记录魔女：当然了！因为我可是记录的魔女啊！
        {
            role = 10002,
            say = "story_800101_059_1_2",
            sayRoleName = "story_role_name_800105",
            state = "smile"
        },
        {
            jump = "Story_060"
        }
    },
    Story_059_2 = {
        -- 记录魔女：（咽口水）别忘了，我也是魔女之一哦？
        {
            role = 10002,
            say = "story_800101_059_2_2",
            sayRoleName = "story_role_name_800105",
            state = "smile",
            commends = {
                {
                    shake = true,
                    role = 10002,
                    count = 1
                }
            }
        },
        {
            jump = "Story_060"
        }
    },
    Story_060 = {
        -- 记录魔女：抓紧时间，现在就开始行动吧！
        {
            role = 10002,
            say = "story_800101_060",
            sayRoleName = "story_role_name_800105",
            state = "normal"
        },
        -- 记录魔女：——助手！
        {
            role = 10002,
            say = "story_800101_061",
            sayRoleName = "story_role_name_800105",
            state = "happy"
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
                    role = 10002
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
