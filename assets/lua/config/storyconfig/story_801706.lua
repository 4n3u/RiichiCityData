return {
    title = "story_801706_title",
    desc = "story_801706_desc",
    chapter_id = "801706",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        -- '弥宵'
        [50002] = {
            role_id = 10057,
            name = "role_name_10057",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -150, y = -60 }
        },
        -- 洛琪娅
        [10066] = {
            role_id = 10066,
            name = "role_name_10066",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -180, y = -100 }
        },
        -- 钰烛-青年
        [1002401] = {
            role_id = 10024,
            skin_id = 1002401,
            name = "role_name_10024",
            sex = 1,
            scale = { x = 1.05, y = 1.05 },
            offset = { x = -60, y = -50 }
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
                    scene = "bg_livingroom",
                    transition = "blur",
                    time = 2,
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 1002401,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 那么，我出门了。
        {
            role = 1002401,
            say = "story_801706_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10066,
                    fadePos = "left_4",
                    state = "WENROU"
                },
                {
                    move = "left_1",
                    role = 10066,
                    time = 0.7
                },
                {
                    move = "right_1",
                    role = 1002401,
                    time = 0.5
                },
                {
                    delay = 1
                }
            }
        },
        -- 等等，小钰！
        {
            role = 10066,
            say = "story_801706_002"
        },
        -- 待会儿可能有雨，把伞带上。
        {
            role = 10066,
            say = "story_801706_003"
        },
        -- 呃……谢谢。
        {
            role = 1002401,
            say = "story_801706_004",
            state = "SHENGQI"
        },
        {
            commends = {
                {
                    move = "center",
                    role = 10066,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 衣领整理好，这样才显得有精神。
        {
            role = 10066,
            say = "story_801706_005"
        },
        -- 要是练习得太晚，回来时就打车或者让队长去接你，记得注意安全。
        {
            role = 10066,
            say = "story_801706_006",
            state = "WEIXIAO"
        },
        {
            commends = {
                {
                    move = "right_2",
                    role = 1002401,
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 那个……洛琪娅？
        {
            role = 1002401,
            say = "story_801706_007"
        },
        -- 嗯？
        {
            role = 10066,
            say = "story_801706_008"
        },
        -- 我还没同意。
        {
            role = 1002401,
            say = "story_801706_009",
            state = "SHENGQI"
        },
        -- 再见。
        {
            role = 1002401,
            say = "story_801706_010"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 1002401,
                    time = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 1002401
                },
                {
                    delay = 0.5
                }
            }
        },
        -- …………
        {
            role = 10066,
            say = "story_801706_011"
        },
        -- 什么意思？
        {
            role = 10066,
            say = "story_801706_012",
            state = "JINGYA"
        },
        {
            commends = {
                {
                    soundEffect = "se_door_knock"
                },
                {
                    delay = 1
                }
            }
        },
        -- 是有什么东西忘了——
        {
            role = 10066,
            say = "story_801706_013",
            state = "WEIXIAO"
        },
        {
            commends = {
                {
                    soundEffect = "se_door_open"
                },
                {
                    fadeIn = 0,
                    role = 50002,
                    fadePos = "right_4"
                },
                {
                    move = "right_1",
                    role = 50002,
                    time = 0.7
                },
                {
                    move = "left_1",
                    role = 10066,
                    time = 0.5
                },
                {
                    role = 10066,
                    state = "JINGYA"
                },
                {
                    delay = 1
                }
            }
        },
        -- 呃，弥宵？
        {
            role = 10066,
            say = "story_801706_014"
        },
        -- 这一次有好好叫出我的名字呢，洛琪娅。
        {
            role = 50002,
            say = "story_801706_015"
        },
        -- 你也是。
        {
            role = 10066,
            say = "story_801706_016",
            state = "KAIXIN"
        },
        -- 欢迎光临，请坐到沙发上，我去给你倒茶。
        {
            role = 10066,
            say = "story_801706_017",
            state = "WEIXIAO"
        },
        -- 不用了，我只是过来看一眼，马上就走。
        {
            role = 50002,
            say = "story_801706_018"
        },
        -- 坐一会儿也没关系吧？队长很快就回来了，你一定很想和队长——
        {
            role = 10066,
            say = "story_801706_019"
        },
        -- 你还真像这个家的女主人呢。
        {
            role = 50002,
            say = "story_801706_020",
            state = "WUNAI"
        },
        -- 难道说，你打算一直在这里待下去吗？
        {
            role = 50002,
            say = "story_801706_021",
            state = "YANSU"
        },
        -- 唔……除了这里，我还有哪里可去呢？
        {
            role = 10066,
            say = "story_801706_022",
            state = "JINGYA"
        },
        -- 弥宵愿意收留我吗？
        {
            role = 10066,
            say = "story_801706_023",
            state = "WEIXIAO"
        },
        -- 要跟我走吗？
        {
            role = 50002,
            say = "story_801706_024",
            state = "YANSU"
        },
        -- 不要，我更想和队长在一起。
        {
            role = 10066,
            say = "story_801706_025",
            state = "KAIXIN"
        },
        -- 有时候真羡慕你的诚实。
        {
            role = 50002,
            say = "story_801706_026",
            state = "YANSU"
        },
        -- 呵呵……弥宵，把我当作敌人，和挥拳攻击一团棉花没什么差别哦。
        {
            role = 10066,
            say = "story_801706_027",
            state = "KAIXIN"
        },
        -- 你是我的救命恩人，多亏你将我从渊隙里带回来，为我修复了信标提灯，我才能苟延残喘地存活至今。
        {
            role = 10066,
            say = "story_801706_028",
            state = "WENROU"
        },
        -- 平时，我就待在信标提灯里缓慢积攒能量，偶尔才能像现在这样化作人形出现在你们面前。
        {
            role = 10066,
            say = "story_801706_029",
            state = "WEIXIAO"
        },
        -- 这样的我，是无法对你造成任何威胁的。
        {
            role = 10066,
            say = "story_801706_030",
            state = "BIYAN"
        },
        -- 反过来，如果你希望的话，我可以尝试诱劝队长和你交往，甚至提名让你做这个家的女主人——
        {
            role = 10066,
            say = "story_801706_031",
            state = "KAIXIN"
        },
        -- 你在说什么呀！
        {
            role = 50002,
            say = "story_801706_032",
            state = "HAIXIU"
        },
        -- 那种事情怎么能依赖别人的帮助？
        {
            role = 50002,
            say = "story_801706_033"
        },
        -- 在乎的是这方面吗……
        {
            role = 10066,
            say = "story_801706_034",
            state = "JINGYA"
        },
        -- 总之，别说这些傻话了！
        {
            role = 50002,
            say = "story_801706_035",
            state = "YANSU"
        },
        -- 我这次来，是为了向你寻求合作。
        {
            role = 50002,
            say = "story_801706_036"
        },
        -- 合作？难道说……
        {
            role = 10066,
            say = "story_801706_037",
            state = "RENZHEN"
        },
        -- 新的暗俑在天和市出现了。
        {
            role = 50002,
            say = "story_801706_038"
        },
        -- 我在一杯口街发现了它留下的痕迹，但线索太少，尚无法进行追踪。
        {
            role = 50002,
            say = "story_801706_039"
        },
        -- 根据第五号临死前的证词，你叛变暗域的消息还没有流传出去，这对我们来说是个机会。
        {
            role = 50002,
            say = "story_801706_040"
        },
        -- 你想用我去“钓鱼”？
        {
            role = 10066,
            say = "story_801706_041",
            state = "WEIXIAO"
        },
        -- 听说你是个好演员。
        {
            role = 50002,
            say = "story_801706_042",
            state = "KAIXIN"
        },
        -- 当然，我很敬业。
        {
            role = 10066,
            say = "story_801706_043",
            state = "XIXUE"
        },
        -- 想要我怎么配合你都行，期待合作愉快，不破弥宵。
        {
            role = 10066,
            say = "story_801706_044",
            state = "WEIXIAO"
        },
        -- 合作愉快，西园寺洛琪娅。
        {
            role = 50002,
            say = "story_801706_045",
        },
        {
            commends = {
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 1
                },
                {
                    delay = 1.5
                },
            }
        }
    },
}
