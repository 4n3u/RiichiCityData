return {
    title = "story_801704_title",
    desc = "story_801704_desc",
    chapter_id = "801704",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {

        [0] = {
            role_id = 0,
            sex = 2
        },
        -- '我'
        [1] = {
            role_id = 0,
            sex = 2,
            name = "player_name",
        },
        -- '第五号'
        [30001] = {
            role_id = 30001,
            name = "story_role_name_801701",
            sex = 1,
            scale = { x = 0.8, y = 0.8 },
            offset = { x = 0, y = -180 },
            custom = "45th_role_1"
        },
        -- 30003
        [30003] = {
            role_id = 30003,
            custom = "45th_role_3",
            name = "story_role_name_801703",
            sex = 1,
            scale = { x = 0.79, y = 0.79 },
            offset = { x = -180, y = -455 }
        },
        -- 洛琪娅
        [10066] = {
            role_id = 10066,
            name = "role_name_10066",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -180, y = -100 }
        },
        -- 洛琪娅
        [1006601] = {
            role_id = 10066,
            skin_id = 1006601,
            name = "role_name_10066",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -210, y = -100 }
        },
        -- 洛琪娅
        [1006602] = {
            role_id = 10066,
            skin_id = 1006602,
            name = "story_role_name_801705",
            sex = 1,
            scale = { x = 1.2, y = 1.2 },
            offset = { x = -0, y = -0 }
        },
        -- 洛琪娅贴脸
        [1006680] = {
            role_id = 10066,
            name = "role_name_10066",
            sex = 1,
            scale = { x = 1.5, y = 1.5 },
            offset = { x = -220, y = -180 }
        },
        [1006698] = {
            role_id = 1006698,
            name = "role_name_10066",
            sex = 1,
            custom = "45th_role_1006602"
        },
        -- 花
        [49999] = {
            role_id = 49999,
            custom = "45th_item",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -0, y = -0 }
        },
        -- 洛琪娅CG
        [10066999] = {
            role_id = 10066999,
            name = "role_name_10066",
            sex = 1,
            custom = "45th_cg_801704_2"
        },
        -- 洛琪娅CG
        [10066998] = {
            role_id = 10066998,
            sex = 1,
            custom = "45th_cg_801704_3"
        },
        -- 洛琪娅CG
        [1006699] = {
            role_id = 1006699,
            name = "role_name_10066",
            sex = 1,
            custom = "45th_cg_801704_1"
        },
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
                {
                    scene = "bg_8017_10_1",
                    time = 2,
                    transition = "blur"
                },
                {
                    delay = 2.3
                },
            }
        },
        -- 奇形怪状的贴纸、卡通画般的小人、迷幻无序的线条，光怪陆离地充斥在目之所及的每一个角落。
        {
            role = 0,
            say = "story_801704_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        -- 掉入裂缝以后，不知过了多久，再度恢复意识时，眼前便是这样一个奇异的空间。
        {
            role = 0,
            say = "story_801704_002"
        },
        -- 而在这一切难以理解的事物之间，飘浮着一个静静沉睡着的、瑰丽而奇特的生命体。
        {
            role = 0,
            say = "story_801704_003",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 1006698,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- （触碰她）
        -- （唤醒她）
        -- （悄悄离开）
        {
            menu = {
                {
                    jump = "Story_004_A",
                    text = "story_801704_004_A"
                },
                {
                    jump = "Story_004_B",
                    text = "story_801704_004_B"
                },
                {
                    jump = "Story_004_C",
                    text = "story_801704_004_C"
                },
            }
        },
    },
    Story_004_A = {
        -- 唔嗯……
        {
            role = 1006698,
            say = "story_801704_004_A_1",
            sayRoleName = "story_role_name_0"
        },
        -- 半透明的部分摸起来光滑柔软，指尖稍稍用力，便会微陷其中，如同被微凉的果冻所包裹。
        {
            role = 0,
            say = "story_801704_004_A_2"
        },
        -- 不明生命体并未醒来，只是嘴角微微上扬，是觉得痒，还是舒服呢？
        {
            role = 0,
            say = "story_801704_004_A_3"
        },
        -- （深入触摸）
        -- （停止触摸）
        {
            menu = {
                {
                    jump = "Story_004_A_4_A",
                    text = "story_801704_004_A_4_A"
                },
                {
                    jump = "Story_004_A_4_B",
                    text = "story_801704_004_A_4_B"
                },
            }
        },
    },
    Story_004_A_4_A = {
        -- 右手渐渐浸入那柔软的半透明躯体中，奇异的包裹感渗入指缝，如半凝固的凝胶般缓缓流转。
        {
            role = 0,
            say = "story_801704_004_A_4_A_1"
        },
        -- 就在此时，我忽然感受到一道羞赧的目光，抬头，与那双不知何时睁开的昳丽眼眸相对。
        {
            role = 0,
            say = "story_801704_004_A_4_A_2"
        },
        -- 队长，越来越过分了……
        {
            role = 1006698,
            say = "story_801704_004_A_4_A_3",
            state = "shy",
            commends = {
                {
                    role = 1006602,
                    roleVoice = "1308_2"
                }
            }
        },
        -- 把手伸进我的肚子里搅来搅去的，就这么好玩吗？
        {
            role = 1006698,
            say = "story_801704_004_A_4_A_4",
            state = "smile"
        },
        -- 抱歉！
        -- （将手抽出）
        {
            menu = {
                {
                    jump = "Story_004_A_4_A_6",
                    text = "story_801704_004_A_4_A_5_A"
                },
                {
                    jump = "Story_004_A_4_A_6",
                    text = "story_801704_004_A_4_A_5_B"
                },
            }
        },
    },
    Story_004_A_4_A_6 = {
        -- 嗯啊！
        {
            role = 1006698,
            say = "story_801704_004_A_4_A_6",
            commends = {
                {
                    role = 1006602,
                    roleVoice = "7020"
                }
            }
        },
        -- 手指从那股奇异的包裹中抽离，那柔软的肌肤霎时恢复原状。
        {
            role = 0,
            say = "story_801704_004_A_4_A_7"
        },
        {
            jump = "Story_005"
        },
    },
    Story_004_A_4_B = {
        -- （触碰她）
        -- （唤醒她）
        -- （悄悄离开）
        {
            menu = {
                {
                    jump = "Story_004_A",
                    text = "story_801704_004_A"
                },
                {
                    jump = "Story_004_B",
                    text = "story_801704_004_B"
                },
                {
                    jump = "Story_004_C",
                    text = "story_801704_004_C"
                },
            }
        },
    },
    Story_004_B = {
        -- 嗯……
        {
            role = 1006698,
            say = "story_801704_004_B_1",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    role = 10066,
                    roleVoice = "7021"
                }
            }
        },
        -- 神秘生物对我的呼唤毫无反应。
        {
            role = 0,
            say = "story_801704_004_B_2"
        },
        -- （触碰她）
        -- （唤醒她）
        -- （悄悄离开）
        {
            menu = {
                {
                    jump = "Story_004_A",
                    text = "story_801704_004_A"
                },
                {
                    jump = "Story_004_B",
                    text = "story_801704_004_B"
                },
                {
                    jump = "Story_004_C",
                    text = "story_801704_004_C"
                },
            }
        },
    },
    Story_004_C = {
        -- 在这种情况下，还是不要随意靠近未知的东西比较好，我踮着脚转身欲离开。
        {
            role = 0,
            say = "story_801704_004_C_1"
        },
        -- 唉……
        {
            role = 1006698,
            say = "story_801704_004_C_2",
            state = "however"
        },
        -- 队长~
        {
            role = 1006698,
            say = "story_801704_004_C_3",
            state = "smile"
        },
        -- 一声拖长语调的呼唤，停下了我的脚步。
        {
            role = 0,
            say = "story_801704_004_C_4"
        },
        -- 别无视我啊。
        {
            role = 1006698,
            say = "story_801704_004_C_5"
        },
        {
            jump = "Story_005"
        },
    },
    Story_005 = {
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    fadeOut = 0,
                    role = 1006698
                },
                {
                    fadeIn = 0,
                    role = 1006602,
                    fadePos = "center",
                    state = "HAIXIU"
                },
                {
                    delay = 0.5
                },
                {
                    bgm = "bgm_story_sad",
                    time = 2
                },
                {
                    filter = "",
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        -- 洛琪娅？
        -- 第七号？
        {
            menu = {
                {
                    jump = "Story_005_A",
                    text = "story_801704_005_A"
                },
                {
                    jump = "Story_005_B",
                    text = "story_801704_005_B"
                },
            }
        },
    },
    Story_005_A = {
        -- 谢谢你还用这个名字叫我，但我已经不能使用它了，你还是称我为第七号吧。
        {
            role = 1006602,
            say = "story_801704_005_A_1",
            state = "WEIXIAO"
        },
        {
            jump = "Story_006"
        },
    },

    Story_005_B = {
        -- ……嗯。
        {
            role = 1006602,
            say = "story_801704_005_B_1",
            state = "normal"
        },
        {
            jump = "Story_006"
        },
    },
    Story_006 = {
        -- 结果，最终我们还是落入这里了——梦境的渊隙。
        {
            role = 1006602,
            say = "story_801704_006",
        },
        -- 你怎么了？
        -- 什么是渊隙？
        {
            menu = {
                {
                    jump = "Story_008",
                    text = "story_801704_007_A"
                },
                {
                    jump = "Story_008",
                    text = "story_801704_007_B"
                },
            }
        },
    },
    Story_008 = {
        -- 梦境渊隙是人类潜意识的合集，由混沌的、无序的、无意义的元素构成。
        {
            role = 1006602,
            say = "story_801704_008",
        },
        -- 在这里，一切认知都会回归其本质，被拆解成形成人类思维的基本单元。
        {
            role = 1006602,
            say = "story_801704_009"
        },
        -- 此刻我所呈现的，就是这副趋近于原始混沌的模样。并且……
        {
            role = 1006602,
            say = "story_801704_010"
        },
        -- 随着时间和能量的流逝，将会愈发地接近非人、非物的状态。
        {
            role = 1006602,
            say = "story_801704_011",
            state = "SHANGXIN"
        },
        -- 队长，你现在看起来也是这样哦。
        {
            role = 1006602,
            say = "story_801704_012",
            state = "WEIXIAO"
        },
        -- 我现在看起来是什么样？
        -- 我也变得和你一样了？
        {
            menu = {
                {
                    jump = "Story_014",
                    text = "story_801704_013_A"
                },
                {
                    jump = "Story_014",
                    text = "story_801704_013_B"
                },
            }
        },
    },
    Story_014 = {
        -- 一团蠕动着的、发出破碎音节的血肉，要类比的话，大概就像扁面蛸那样，很可爱。
        {
            role = 1006602,
            say = "story_801704_014"
        },
        -- 不过，在这里待得太久，自我主体意识将会渐渐消散，到那时就算是你，也无法恢复原样了。
        {
            role = 1006602,
            say = "story_801704_015",
            state = "SHANGXIN"
        },
        -- 明明承诺过很多次，道别完成就让你离开……
        {
            role = 1006602,
            say = "story_801704_016",
            state = "HAIXIU"
        },
        -- 现在这样，不就像是我一直在骗你了么？
        {
            role = 1006602,
            say = "story_801704_017",
            state = "SHANGXIN"
        },
        -- 那个洛琪娅说自己是梦？
        -- 为什么要救她？
        {
            menu = {
                {
                    jump = "Story_019",
                    text = "story_801704_018_A"
                },
                {
                    jump = "Story_019",
                    text = "story_801704_018_B"
                },
            }
        },
    },
    Story_019 = {
        -- 队长，这个问题，听起来更像是在责问我，当时为什么没有先救你。
        {
            role = 1006602,
            say = "story_801704_019"
        },
        -- 毕竟我只是个不重要的工具
        -- 但你自己也掉进这里了
        {
            menu = {
                {
                    jump = "Story_020_A",
                    text = "story_801704_020_A"
                },
                {
                    jump = "Story_020_B",
                    text = "story_801704_020_B"
                },
            }
        },
    },
    Story_020_A = {
        -- 不是那样的，你很重要。正是因为你太过重要，才让我下意识地……将你当作了站在我这边的同伴。
        {
            role = 1006602,
            say = "story_801704_020_A_1"
        },
        -- 可以和我一起面对麻烦的难题，可以和我一起坠入棘手的困境，可以和我一起从这个世界上消失……
        {
            role = 1006602,
            say = "story_801704_020_A_2",
            state = "HAIXIU"
        },
        -- 不知道从什么时候起，潜意识里产生了这种毫无缘由的想法。
        {
            role = 1006602,
            say = "story_801704_020_A_3",
            state = "WEIXIAO"
        },
        -- 从而忘记了你只是一个被我要挟着、身不由己地卷入这堆破事中的陌生人。
        {
            role = 1006602,
            say = "story_801704_020_A_4",
            state = "normal"
        },
        {
            jump = "Story_021"
        },
    },
    Story_020_B = {
        -- 一向很擅长逃跑的第七号，这次连自己都顾不上了，脑子里变得一片空白，做出的行为也荒诞不经。
        {
            role = 1006602,
            say = "story_801704_020_B_1",
            state = "SHANGXIN"
        },
        -- 如果当时好好冷静下来，理智地思考，很轻易就能想清楚到底哪边更重要。
        {
            role = 1006602,
            say = "story_801704_020_B_2",
            state = "HAIXIU"
        },
        -- 但也许……最后的结果依旧不会改变。我还是会选择把你留在身边，让你陪我一起面对最糟的情况。
        {
            role = 1006602,
            say = "story_801704_020_B_3",
            state = "WEIXIAO"
        },
        -- 就像小孩子一样抱着自己喜欢的布娃娃，仅仅是那样，就能从无尽的黑夜中获取些许安宁。
        {
            role = 1006602,
            say = "story_801704_020_B_4",
            state = "normal"
        },
        {
            jump = "Story_021"
        },
    },
    Story_021 = {
        -- 现在已经不重要了
        -- 我们还能出去吗？
        {
            menu = {
                {
                    jump = "Story_022",
                    text = "story_801704_021_A"
                },
                {
                    jump = "Story_022",
                    text = "story_801704_021_B"
                },
            }
        },
    },
    Story_022 = {
        -- 能，无论是你，还是洛琪娅的哥哥，都会安全地从这里离开，在现实中醒来。
        {
            role = 1006602,
            say = "story_801704_022"
        },
        -- 列车到站了，检票上车吧。
        {
            role = 1006602,
            say = "story_801704_023",
            state = "WEIXIAO"
        },
        -- 在一幅拼贴艺术般的场景中，有什么东西在我们身前缓缓停下，我不太能分辨得出那是一辆列车。
        {
            role = 0,
            say = "story_801704_024"
        },
        -- 要去哪？
        -- 我该怎么上？
        {
            menu = {
                {
                    jump = "Story_026",
                    text = "story_801704_025_A"
                },
                {
                    jump = "Story_026",
                    text = "story_801704_025_B"
                },
            }
        },
    },
    Story_026 = {
        -- 握住我的手——嘿~咻！
        {
            role = 1006602,
            say = "story_801704_026",
        },
        {
            commends = {
                {
                    filter= "bg_black",
                    layer = "forward",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    scene = "bg_8017_10_2",
                    transition = "blur",
                    time = 0,
                    roleOut = false
                },
                {
                    delay = 0.5
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 这样就上来了。
        {
            role = 1006602,
            say = "story_801704_027",
            state = "KAIXIN"
        },
        -- 列车似乎出发了，但我仍旧没有实感，在这个空间里，动与静的边界模糊不清，前进与后退都似乎没有分别。
        {
            role = 0,
            say = "story_801704_028"
        },
        -- 队长小时候听过银河列车的故事吗？在梦里，这样的交通工具往往会将我们带向旅途的终点。
        {
            role = 1006602,
            say = "story_801704_029",
            state = "normal"
        },
        -- 第五号此刻应该正在出口守株待兔，要想将洛琪娅的哥哥也带走，势必会遭遇一场避无可避的战斗。
        {
            role = 1006602,
            say = "story_801704_030"
        },
        -- 队长，这朵花送给你。
        {
            role = 1006602,
            say = "story_801704_031",
            state = "WEIXIAO",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1006602,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 49999,
                    state = "flower",
                    fadePos = "center"
                },
                {
                    delay = 1
                }
            }
        },
        -- 你从身上摘下来的？
        -- 不会疼吗？
        {
            menu = {
                {
                    jump = "Story_032_A",
                    text = "story_801704_032_A"
                },
                {
                    jump = "Story_032_B",
                    text = "story_801704_032_B"
                },
            }
        },
    },
    Story_032_A = {
        -- 队长还嫌弃不成？可以闻一闻哦，很香的。
        {
            role = 1006602,
            say = "story_801704_032_A_1",
            gray = "none"
        },
        {
            jump = "Story_033"
        },
    },
    Story_032_B = {
        -- 最后的时刻，也顾不上这么多了。
        {
            role = 1006602,
            say = "story_801704_032_B_1",
            gray = "none"
        },
        {
            jump = "Story_033"
        },
    },
    Story_033 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 49999,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1006602,
                    fadePos = "center",
                    state = "WEIXIAO"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 从渊隙离开，回到梦境深层后，这朵花就能发挥作用，让你和哥哥的意识脱离梦境。
        {
            role = 1006602,
            say = "story_801704_033"
        },
        -- 这可能需要花费一点时间，但是没关系，我会帮你们引开第五号。
        {
            role = 1006602,
            say = "story_801704_034"
        },
        -- 到时候，就拜托队长关照一下哥哥了，只要抓住他的手臂，然后等待着在一个阳光明媚的清晨醒来就行。
        {
            role = 1006602,
            say = "story_801704_035"
        },
        -- 和你的伙伴们，继续去享受这个愉快的海边假日吧。
        {
            role = 1006602,
            say = "story_801704_036"
        },
        -- 你要怎样从第五号手中逃脱？
        -- 你的状态看起来很糟
        {
            menu = {
                {
                    jump = "Story_038",
                    text = "story_801704_037_A"
                },
                {
                    jump = "Story_038",
                    text = "story_801704_037_B"
                },
            }
        },
    },
    Story_038 = {
        -- …………
        {
            role = 1006602,
            say = "story_801704_038",
            state = "normal"
        },
        -- 我可以不回应这句话吗？
        {
            role = 1006602,
            say = "story_801704_039",
            state = "KAIXIN"
        },
        -- 你不打算活着离开
        -- 你想为我们牺牲你自己？
        {
            menu = {
                {
                    jump = "Story_041",
                    text = "story_801704_040_A"
                },
                {
                    jump = "Story_041",
                    text = "story_801704_040_B"
                },
            }
        },
    },
    Story_041 = {
        -- 我并没有那种想法。
        {
            role = 1006602,
            say = "story_801704_041",
            STATE = "normal"
        },
        -- 少女说完这句话便陷入了沉默，窗外不断掠过迷幻的景色，就像毫无逻辑的简笔画，就像永无休止的连环梦。
        {
            role = 0,
            say = "story_801704_042"
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 1.5
                },
                {
                    delay = 2.5
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        },
        -- 过了不知多久，少女忽然对我开口——
        {
            role = 0,
            say = "story_801704_043"
        },
        -- 队长，在抵达终点前，我们还要经过一段很长的旅途，无聊的话，要听听我和洛琪娅的故事吗？
        {
            role = 1006602,
            say = "story_801704_044",
            state = "WEIXIAO"
        },
        -- 行
        -- 我很好奇
        {
            menu = {
                {
                    jump = "Story_045_A",
                    text = "story_801704_045_A"
                },
                {
                    jump = "Story_045_B",
                    text = "story_801704_045_B"
                },
            }
        },
    },
    Story_045_A = {
        -- 一副不感兴趣的样子呢。
        {
            role = 1006602,
            say = "story_801704_045_A_1",
            state = "KAIXIN"
        },
        {
            jump = "Story_046"
        },
    },
    Story_045_B = {
        -- 并不是多么有趣的故事哦。
        {
            role = 1006602,
            say = "story_801704_045_B_1",
            state = "KAIXIN"
        },
        {
            jump = "Story_046"
        },
    },
    Story_046 = {

        -- 不如……就由你亲自去体验吧。
        {
            role = 1006602,
            say = "story_801704_046",
            state = "WEIXIAO"
        },
        {
            commends = {
                {
                    soundEffect = "se_finger_snap"
                },
                {
                    filter = "white",
                    layer = "forward",
                    time = 1.5
                },
                {
                    delay = 1
                }
            }
        },
        -- 第七号打了个响指，霎时间，眼前的景色如水波般漾开，我的意识脱离了身躯，开始下沉。
        {
            role = 0,
            say = "story_801704_047"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "cg_801704_bg",
                    transition = "normal",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 1006699,
                    fadePos = "center",
                    state = "smile"
                },
                {
                    sayDisplay = false
                },
                {
                    bgm = "amb_wind",
                    time = 2
                },
                {
                    bgm = "bgm_ferrisWheel",
                    time = 2
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        -- 啊，找到你了！
        {
            role = 1006699,
            say = "story_801704_048",
            sayRoleName = "story_role_name_8",
            commends = {
                {
                    setSayDialog = "CGSayDialog"
                },
                {
                    sayDisplay = true
                },
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_6_1"
                }
            }
        },
        -- 在一团浓雾般刺眼的光芒中，一道人影渐渐显现，阳光从她身后落下，使我一时看不清她的面貌。
        {
            role = 0,
            say = "story_801704_049",
            gray = "none"
        },
        -- 苏珊把你当成了普通盆栽，和其他盆栽一起挪到这了，真是抱歉！
        {
            role = 1006699,
            say = "story_801704_050",
            gray = "none",
            state = "however",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_6_2"
                }
            }
        },
        -- 不过……偶尔来花园晒晒太阳也蛮不错的吧？今天的阳光暖烘烘的。
        {
            role = 1006699,
            say = "story_801704_051",
            gray = "none",
            state = "smile",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_6_3"
                }
            }
        },
        -- 直到她开口呼唤了我的名字——
        {
            role = 0,
            say = "story_801704_052",
            gray = "none"
        },
        -- 小七。
        {
            role = 1006699,
            say = "story_801704_053",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_6_4"
                }
            }
        },
        -- 小七？
        -- 什么？
        {
            menu = {
                {
                    jump = "Story_055",
                    text = "story_801704_054_A"
                },
                {
                    jump = "Story_055",
                    text = "story_801704_054_B"
                },
            }
        },
    },
    Story_055 = {
        -- 唔嗯？这疑惑的语气……
        {
            role = 1006699,
            say = "story_801704_055",
            gray = "none",
            state = "doubt"
        },
        -- 咦，难道你不是第七号，而是它的同伴，第六号或者第八号？
        {
            role = 1006699,
            say = "story_801704_056",
            gray = "none",
            state = "normal"
        },
        -- 真是失礼，没想到你们长得都一样呢！
        {
            role = 1006699,
            say = "story_801704_057",
            gray = "none"
        },
        -- 我是蔚星人西园寺洛琪娅，欢迎来到我的花园。远道而来辛苦了，我这就去铲些肥料来款待你！
        {
            role = 1006699,
            say = "story_801704_058",
            gray = "none",
            sayRoleName = "role_name_10066",
            state = "smile"
        },
        -- 哎？
        -- 等等……
        {
            menu = {
                {
                    jump = "Story_060",
                    text = "story_801704_059_A"
                },
                {
                    jump = "Story_060",
                    text = "story_801704_059_B"
                },
            }
        },
    },
    Story_060 = {
        {
            commends = {
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_8017_11_1",
                    transition = "normal",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 30003,
                    fadePos = "center",
                    state = "KAIXIN"
                },
                {
                    delay = 0.5
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 噗~呵呵呵……
        {
            role = 30003,
            say = "story_801704_060",
            sayRoleName = "role_name_10066",
            commends = {
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    sayDisplay = true
                }
            }
        },
        -- 果然一说到肥料，你就很紧张呢。为什么明明是一盆花的样子，却那么抗拒施肥呢？
        {
            role = 30003,
            say = "story_801704_061",
            state = "smile"
        },
        -- 挑食可是会营养不良的哦，小七。
        {
            role = 30003,
            say = "story_801704_062"
        },
        -- 我终于意识到，少女口中的“小七”指的是我——一株长相怪异的盆栽。
        {
            role = 0,
            say = "story_801704_063"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0.5
                },
                {
                    soundEffect = "se_lighting"
                },
                {
                    scene = "bg_8017_11_2",
                    transition = "blur",
                    time = 0.3,
                    roleOut = false
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 诶？刚刚还晴空万里……
        {
            role = 30003,
            say = "story_801704_064",
            state = "JINGYA"
        },
        -- …………
        {
            role = 30003,
            say = "story_801704_065",
            state = "NANGUO"
        },
        -- 少女望着渐渐被阴云爬满的天空，脸庞像是被风中的潮湿所沾染，显出几分冷清。
        {
            role = 0,
            say = "story_801704_066"
        },
        -- 讨厌下雨天？
        -- 衣服没收？
        {
            menu = {
                {
                    jump = "Story_068",
                    text = "story_801704_067_A"
                },
                {
                    jump = "Story_068",
                    text = "story_801704_067_B"
                },
            }
        },
    },
    Story_068 = {
        -- 不，不是。只是今天不知为何……格外地眷念阳光。
        {
            role = 30003,
            say = "story_801704_068"
        },
        -- 走吧，该回屋了。
        {
            role = 30003,
            say = "story_801704_069",
            state = "WEIXIAO"
        },
        -- 少女向我靠近，俯身，尝试将我抱起来。
        {
            role = 0,
            say = "story_801704_070"
        },
        -- 唔……
        {
            role = 30003,
            say = "story_801704_071",
            state = "NANSHOU"
        },
        -- 很重吗？
        -- 没事吧？
        {
            menu = {
                {
                    jump = "Story_073",
                    text = "story_801704_072_A"
                },
                {
                    jump = "Story_073",
                    text = "story_801704_072_B"
                },
            }
        },
    },
    Story_073 = {
        -- 放心，这点力气还是有的。
        {
            role = 30003,
            say = "story_801704_073",
            state = "KAIXIN"
        },
        -- 嘿~咻！
        {
            role = 30003,
            say = "story_801704_074",
            state = "RENZHEN"
        },
        -- 冲啊！
        {
            role = 30003,
            say = "story_801704_075",
            state = "KAIXIN",
            commends = {
                {
                    shot = {
                        {
                            path = { 0 },   --点到点
                            type = "curve", --曲线or直线（curve/line）
                            time = 0.3,     --时间
                            focal = 1.2     --焦距
                        },
                    }
                },
                {
                    filter = "filter_spead",
                    layer = "forward",
                    time = 0.3
                },
            }
        },
        -- 有生以来第一次，我在离地两米不到的距离感到了恐高……
        {
            role = 0,
            say = "story_801704_076"
        },
        {
            commends = {
                {
                    scene = "",
                    time = 1,
                    transition = "blur"
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    shot = {
                        {
                            path = { 0 },   --点到点
                            type = "curve", --曲线or直线（curve/line）
                            time = 0,       --时间
                            focal = 1       --焦距
                        },
                    }
                },
                {
                    delay = 0.5
                },
                {
                    scene = "bg_8017_12",
                    transition = "blur",
                    time = 1.5
                },
                {
                    bgm = "amb_rain_2",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 30003,
                    fadePos = "center",
                    state = "JINGYA"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 呼……
        {
            role = 30003,
            say = "story_801704_077"
        },
        -- 有惊无险地回来了呢！
        {
            role = 30003,
            say = "story_801704_078",
            state = "KAIXIN"
        },
        -- 没关系吗？
        -- 你的手在抖
        {
            menu = {
                {
                    jump = "Story_080",
                    text = "story_801704_079_A"
                },
                {
                    jump = "Story_080",
                    text = "story_801704_079_B"
                },
            }
        },
    },
    Story_080 = {
        -- 在床上躺得太久，身体变得软绵绵的。
        {
            role = 30003,
            say = "story_801704_080",
            state = "KUXIAO"
        },
        -- 不过，还能醒来就已经很幸运了。
        {
            role = 30003,
            say = "story_801704_081",
            state = "WEIXIAO"
        },
        -- 告诉父亲以后，他本想连夜赶回来看我，但我让他注意休息，催他改成了明天的班机。
        {
            role = 30003,
            say = "story_801704_082"
        },
        -- 所以，今晚上就只有你陪着我了。
        {
            role = 30003,
            say = "story_801704_083",
            state = "KAIXIN"
        },
        -- 从没有感觉这么精神过，想找点事情做，嗯……做些什么好呢？
        {
            role = 30003,
            say = "story_801704_084",
            state = "WEIXIAO"
        },
        {
            jump = "Story_085_Menu"
        }
    },
    Story_085_Menu = {
        -- 读读书吧
        -- 玩玩游戏如何
        -- 浇浇花怎样
        {
            menu = {
                {
                    jump = "Story_085_A",
                    text = "story_801704_085_A",
                    count = 1
                },
                {
                    jump = "Story_085_B",
                    text = "story_801704_085_B",
                    count = 1
                },
                {
                    jump = "Story_087",
                    text = "story_801704_086_A",
                    lock = 2
                },
            }
        },
    },
    Story_085_A = {
        -- 想起来，之前哥哥给我寄来了一些新的旅行画册和相片，我找找……在这！
        {
            role = 30003,
            say = "story_801704_085_A_1",
            state = "KAIXIN"
        },
        -- 少女翻开一本从书桌上找到的画册，呈现在第一页的，是一幅美丽的热带海岛全景照片。
        {
            role = 0,
            say = "story_801704_085_A_2"
        },
        -- 这个地方叫渡渡岛，一座位于南半球的火山岛。哎……火山的话，会不会哪天突然喷发呢？
        {
            role = 30003,
            say = "story_801704_085_A_3",
            state = "WEIXIAO"
        },
        -- 咦？这是什么！水下瀑布？好神奇，竟然是蔚星上真实存在的景象吗？
        {
            role = 30003,
            say = "story_801704_085_A_4",
            state = "JINGYA"
        },
        -- “由于大陆架边缘突然塌陷形成深海沟，强烈的海流将沿岸的沙子和淤泥推向深渊……”
        {
            role = 30003,
            say = "story_801704_085_A_5",
            state = "RENZHEN"
        },
        -- “从高空俯瞰，仿佛巨大的瀑布在深蓝的海底奔腾，可能是全球最著名的视觉错觉奇观。”
        {
            role = 30003,
            say = "story_801704_085_A_6"
        },
        -- 原来如此，真想亲眼去看看呢。
        {
            role = 30003,
            say = "story_801704_085_A_7",
            state = "WENROU"
        },
        -- 与少女一起翻看了二十分钟图册，她从最初的兴奋，到后来变得一言不发，似乎逐渐失去了兴致。
        {
            role = 0,
            say = "story_801704_085_A_8"
        },
        -- 是因为下雨吗，心情莫名有些烦躁……小七，这本画册你还想继续看吗？
        {
            role = 30003,
            say = "story_801704_085_A_9",
            state = "KUXIAO"
        },
        {
            jump = "Story_085_Menu"
        },
    },
    Story_085_B = {
        -- 啊！上次那个游戏，应该快打到最终BOSS了吧？今晚努努力的话，说不定能一口气通关！
        {
            role = 30003,
            say = "story_801704_085_B_1",
            state = "KAIXIN"
        },
        -- 少女打开电视和游戏主机，在垫子上坐下，取出两只手柄，将其中一只递给我。
        {
            role = 0,
            say = "story_801704_085_B_2"
        },
        -- （伸出枝叶抓起手柄）
        {
            menu = {
                {
                    text = "story_801704_085_B_3",
                    jump = "Story_085_B_4"
                }
            }
        }
    },
    Story_085_B_4 = {
        -- 先说好，这次枪给我，你拿盾，等BOSS放激光的时候要帮我挡住！
        {
            role = 30003,
            say = "story_801704_085_B_4",
            state = "RENZHEN"
        },
        -- Game start！
        {
            role = 30003,
            say = "story_801704_085_B_5"
        },
        -- 片刻后……
        {
            role = 0,
            say = "story_801704_085_B_6"
        },
        -- 诶？这是什么招式？诶诶？为什么你能躲开？？难道不是第一次见吗？？？
        {
            role = 30003,
            say = "story_801704_085_B_7",
            state = "JINGYA"
        },
        -- 啊，game over了……
        {
            role = 30003,
            say = "story_801704_085_B_8",
            state = "SHIHUA"
        },
        -- （叹息）
        {
            role = 30003,
            say = "story_801704_085_B_9",
            state = "NANGUO"
        },
        -- 少女放下手柄，揉了揉眼睛，神色看起来有些疲倦。
        {
            role = 0,
            say = "story_801704_085_B_10"
        },
        -- 抱歉，注意力无法集中呢，才玩一会儿就觉得有些累了。
        {
            role = 30003,
            say = "story_801704_085_B_11",
            state = "KUXIAO"
        },
        {
            jump = "Story_085_Menu"
        },
    },
    Story_087 = {
        -- 对哦，房间里的这些花，在我卧床期间，不知道苏珊有没有给它们浇过水呢……
        {
            role = 30003,
            say = "story_801704_087",
            state = "RENZHEN"
        },
        {
            commends = {
                {
                    soundEffect = "se_lighting"
                },
                {
                    role = 30003,
                    state = "JINGYA"
                },
                {
                    delay = 1
                }
            }
        },
        -- 吓！好厉害的动静……
        {
            role = 30003,
            say = "story_801704_088"
        },
        -- 平时的话，丽兹应该已经害怕地跑来找我了，这段时间没法和我住在一起，要是感到寂寞了该怎么办呢？
        {
            role = 30003,
            say = "story_801704_089",
            state = "NANGUO"
        },
        -- 宛如闸门被开启一般，暴雨倾盆而至，霎时间，万物都静默在瓢泼的雨幕中。
        {
            role = 0,
            say = "story_801704_090",
            commends = {
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    delay = 0.01
                },
                {
                    bgm = "amb_rain_1",
                    time = 0
                }
            }
        },
        -- 雨下大了……希望花园里的防水措施没有问题。
        {
            role = 30003,
            say = "story_801704_091",
            state = "JIAOCHEN"
        },
        -- 说起来，哥哥现在还在图书馆里学习吧？他那么努力，能如愿以偿地考上天和大学就好了。
        {
            role = 30003,
            say = "story_801704_092"
        },
        -- 小七，你也是。
        {
            role = 30003,
            say = "story_801704_093"
        },
        -- 我？
        {
            menu = {
                {
                    jump = "Story_095",
                    text = "story_801704_094_A"
                },
            }
        },
    },
    Story_095 = {
        -- 相遇的时候，你不是说自己看不上病恹恹的我，想找一个更加健壮的人来同化吗？
        {
            role = 30003,
            say = "story_801704_095",
            state = "WEIXIAO"
        },
        -- 那时我还真以为，要不了多久，世界末日就会来临了。
        {
            role = 30003,
            say = "story_801704_096"
        },
        -- 结果一晃眼这么多年过去，你仍旧在我身边，寻找宿主的事，也很久没见你再提。
        {
            role = 30003,
            say = "story_801704_097"
        },
        -- 不过，天天和我关在家里，哪都去不了，当然没机会找到合适的人选吧？
        {
            role = 30003,
            say = "story_801704_098",
            state = "WENROU"
        },
        -- 等身体养好后，我就带你去旅行。我有预感，这次一定会比以往任何时候更有活力——
        {
            role = 30003,
            say = "story_801704_099",
            state = "KAIXIN"
        },
        -- 呃……
        {
            role = 30003,
            say = "story_801704_100",
            state = "NANSHOU",
            commends = {
                {
                    action = "shake",
                    role = 30003,
                    count = 5,
                    time = 0.5
                }
            }
        },
        -- 少女的身形晃了晃，好似突然失去了重心，连忙伸手扶住桌角才重新站稳。
        {
            role = 0,
            say = "story_801704_101"
        },
        -- 还好吗？
        {
            menu = {
                {
                    jump = "Story_103",
                    text = "story_801704_102_A"
                },
            }
        },
    },
    Story_103 = {
        -- 没事，看来还有些后遗症的样子。
        {
            role = 30003,
            say = "story_801704_103",
            state = "KUXIAO"
        },
        -- 这种状况没法浇花了，还是之后吩咐苏珊来帮忙吧。
        {
            role = 30003,
            say = "story_801704_104",
            state = "NANGUO"
        },
        -- 要不要上床休息？
        {
            menu = {
                {
                    jump = "Story_106",
                    text = "story_801704_105_A"
                },
            }
        },
    },
    Story_106 = {
        -- 诶？明明还那么早。虽然天色看起来黑黑的，但连晚餐的时间都还没到哦！
        {
            role = 30003,
            say = "story_801704_106",
            state = "JINGYA",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_1"
                }
            }
        },
        -- 虽然精力不是很充沛，但我的精神可是非常的亢奋！
        {
            role = 30003,
            say = "story_801704_107",
            state = "KAIXIN",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_2"
                }
            }
        },
        -- 想做的事还有好多，想说的话都说不完，那些还没读过的书，没有通关的游戏，没有去过的地方……
        {
            role = 30003,
            say = "story_801704_108",
            state = "WENROU",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_3"
                }
            }
        },
        -- 只要一想到这些，我就一点都……
        {
            role = 30003,
            say = "story_801704_110",
            state = "NANSHOU",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_4"
                }
            }
        },
        -- 不觉得……
        {
            role = 30003,
            say = "story_801704_111",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_5"
                }
            }
        },
        -- 困……
        {
            role = 30003,
            say = "story_801704_112",
            gray = "none",
            state = "BIYAN",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_6"
                }
            }
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0.5
                },
                {
                    move = "center_down",
                    role = 30003,
                    time = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 30003,
                },
                {
                    filter = "bg_black",
                    layer = "forward",
                    time = 0.5
                },
                {
                    delay = 1.5
                },
                {
                    bgm = "bgm_rainy",
                    time = 2
                },
                {
                    fadeIn = 0,
                    role = 10066999,
                    fadePos = "center"
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        },
        -- 少女毫无征兆地倒了下去，身体紧贴着冰冷的地板，血色尽褪的脸庞，在闪电的映照中显出近乎透明的苍白。
        {
            role = 0,
            say = "story_801704_113",
            gray = "none"
        },
        -- 洛琪娅！
        {
            menu = {
                {
                    jump = "Story_114",
                    text = "story_801704_113_A"
                },
            }
        },
    },
    Story_114 = {
        -- 少女没有反应。
        {
            role = 0,
            say = "story_801704_114",
            gray = "none"
        },
        -- 呼吸微不可闻，胸膛几乎没有起伏，仿佛突然之间，生机就从这具孱弱的身体中消散了。
        {
            role = 0,
            say = "story_801704_115",
            gray = "none"
        },
        -- 洛琪娅？
        {
            menu = {
                {
                    jump = "Story_117_A",
                    text = "story_801704_116_A"
                },
            }
        },
    },
    Story_117_A = {
        -- 洛……
        {
            menu = {
                {
                    jump = "Story_118",
                    text = "story_801704_117_A"
                },
            }
        },
    },
    Story_118 = {
        -- 嗯……？
        {
            role = 10066999,
            say = "story_801704_118",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_7"
                }
            }
        },
        -- 啊，是小七。
        {
            role = 10066999,
            state = "look",
            say = "story_801704_119",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_8"
                },
            }
        },
        -- 早上好。
        {
            role = 10066999,
            say = "story_801704_120",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_9"
                }
            }
        },
        -- 少女的声音轻得像一片羽毛，几乎要被从窗户透进的雨声给吞没，然而其中却透着一丝渺茫的笑意。
        {
            role = 0,
            say = "story_801704_121",
            gray = "none"
        },
        -- 现在可不是早上
        -- 你刚刚晕过去了
        {
            menu = {
                {
                    jump = "Story_123",
                    text = "story_801704_122_A"
                },
                {
                    jump = "Story_123",
                    text = "story_801704_122_B"
                },
            }
        },
    },
    Story_123 = {
        -- 嗯，我知道。
        {
            role = 10066999,
            say = "story_801704_123",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_10"
                }
            }
        },
        -- 幸好，最后在我身边的是你。
        {
            role = 10066999,
            say = "story_801704_124",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_11"
                }
            }
        },
        -- 你不懂得怎样撒谎，所以也看不出来。
        {
            role = 10066999,
            say = "story_801704_125",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_12"
                }
            }
        },
        -- 要是其他人，一定早就发现了……
        {
            role = 10066999,
            say = "story_801704_126",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_13"
                }
            }
        },
        -- ——发现她已然病入膏肓，刚刚的清醒不过是回光返照。
        {
            role = 0,
            say = "story_801704_127",
            gray = "none"
        },
        -- 要不要帮你叫医生？
        -- 要不要让苏珊来帮忙？
        {
            menu = {
                {
                    jump = "Story_129",
                    text = "story_801704_128_A"
                },
                {
                    jump = "Story_129",
                    text = "story_801704_128_B"
                },
            }
        },
    },
    Story_129 = {
        -- 不要。
        {
            role = 10066999,
            say = "story_801704_129",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_14"
                }
            }
        },
        -- 被大家看着离开这个世界，那种事，太难过了。
        {
            role = 10066999,
            say = "story_801704_130",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_15"
                }
            }
        },
        -- 我好自私，对吧？
        {
            role = 10066999,
            say = "story_801704_131",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_16"
                }
            }
        },
        -- 连最后一面，都不愿让家人看到……
        {
            role = 10066999,
            say = "story_801704_132",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_17"
                }
            }
        },
        -- 没有那种事
        -- 你只是……很温柔
        {
            menu = {
                {
                    jump = "Story_134",
                    text = "story_801704_133_A"
                },
                {
                    jump = "Story_134",
                    text = "story_801704_133_B"
                },
            }
        },
    },
    Story_134 = {
        -- 谢谢你这么说。
        {
            role = 10066999,
            say = "story_801704_134",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_18"
                }
            }
        },
        -- 可我已经没办法陪你一起去……你说的暗域了。
        {
            role = 10066999,
            say = "story_801704_135",
            gray = "none",
            state = "normal",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_19"
                },
            }
        },
        -- 最后……死亡还是……比世界末日……先到来了……
        {
            role = 10066999,
            say = "story_801704_136",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_20"
                }
            }
        },
        -- 窗外，暴雨越来越大，每一颗雨点砸在窗台，都使少女的言语变得更加零碎。
        {
            role = 0,
            say = "story_801704_137",
            gray = "none"
        },
        -- 为了听清她在说什么，我不得不尽力靠近，待我发觉时，枝叶已化作藤蔓将她缠绕。
        {
            role = 0,
            say = "story_801704_138",
            gray = "none",
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10066998,
                    fadePos = "center"
                }
            }
        },
        -- 你在拥抱我吗……小七？
        {
            role = 30003,
            say = "story_801704_139",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_21"
                },
                {
                    role = 10066999,
                    state = "look"
                }
            }
        },
        -- 拜托……再用力一点……
        {
            role = 30003,
            say = "story_801704_140",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_22"
                }
            }
        },
        -- 嗯
        -- （更加用力地将她缠紧）
        {
            menu = {
                {
                    jump = "Story_142",
                    text = "story_801704_141_A"
                },
                {
                    jump = "Story_142",
                    text = "story_801704_141_B"
                },
            }
        },
    },
    Story_142 = {
        -- 在靠近少女脸庞的枝叶间，恍惚划过了一抹温热的湿意。
        {
            role = 0,
            say = "story_801704_142",
            gray = "none",
            commends = {
                {
                    role = 10066999,
                    state = "cry"
                }
            }
        },
        -- 无休无止的暴雨忽然静止了，这个世界从未如此安静，静到能够清晰地听见少女呓语间的哽咽。
        {
            role = 0,
            say = "story_801704_143",
            gray = "none",
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                }
            }
        },
        -- 我还没有……向大家……道别啊……
        {
            role = 30003,
            say = "story_801704_144",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_23"
                }
            }
        },
        -- 真是个……傻瓜。
        {
            role = 30003,
            say = "story_801704_145",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_24"
                },
                {
                    role = 10066999,
                    state = "cry_2"
                }
            }
        },
        -- 再见……
        {
            role = 30003,
            say = "story_801704_146",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_25"
                }
            }
        },
        -- 小七。
        {
            role = 30003,
            say = "story_801704_147",
            gray = "none",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_7_26"
                }
            }
        },
        -- 静止的雨幕再一次奔涌，少女最后一声心跳被悄悄抹去。
        {
            role = 0,
            say = "story_801704_148",
            gray = "none",
        },
        -- 仿佛这个世界在刻意将她的离去掩盖，仿佛当暴雨结束、黎明到来，阳光仍会落在她微笑的脸庞。
        {
            role = 0,
            say = "story_801704_149",
            gray = "none",
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 1.5,
                    layer = "forward"
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2
                },
            }
        }
    },
}
