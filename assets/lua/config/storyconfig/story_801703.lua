return {
    title = "story_801703_title",
    desc = "story_801703_desc",
    chapter_id = "801703",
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
        -- 哥哥
        [30002] = {
            role_id = 30002,
            name = "story_role_name_801706",
            sex = 2,
            custom = "45th_role_2",
            scale = { x = 1, y = 1 },
            offset = { x = -90, y = -380 },
        },
        -- "洛琪娅"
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
        -- 洛琪娅贴脸
        [1006680] = {
            role_id = 10066,
            name = "role_name_10066",
            sex = 1,
            scale = { x = 1.5, y = 1.5 },
            offset = { x = -220, y = -180 }
        },
    },
    StoryStart = {
        {
            commends = {
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    pauseBgm = true
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    scene = "bg_8017_8",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_game_center",
                    time = 2
                },
                {
                    delay = 2.3
                },
                {
                    fadeIn = 0.5,
                    role = 10066,
                    fadePos = "center",
                    state = "JINZHANG"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 快！快！就剩一丝血了！
        {
            role = 10066,
            say = "story_801703_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        -- 放个波！放个波呀！
        {
            role = 10066,
            say = "story_801703_002"
        },
        -- 诶？为什么它不掉血？它在做什么？
        {
            role = 10066,
            say = "story_801703_003",
            state = "JINGYA"
        },
        -- 咦？什么？你怎么被秒了？诶？？？！！！
        {
            role = 10066,
            say = "story_801703_004",
            state = "SHIHUA"
        },
        -- 随着屏幕变成黑白，一串硕大的 GAME OVER 出现在画面中，一局的努力又化为了乌有。
        {
            role = 0,
            say = "story_801703_005"
        },
        -- 少女扣在我肩上的手指渐渐松开，随后化作一记小拳头气愤地砸上来。
        {
            role = 0,
            say = "story_801703_006",
            commends = {
                {
                    role = 10066,
                    state = "QIGUGU"
                }
            }
        },
        -- 刚刚明明有必杀，为什么不放啊？
        {
            role = 10066,
            say = "story_801703_007"
        },
        -- BOSS的前摇那么明显，只要用必杀技躲过去就能结束了呀！啊啊……好可惜！好可惜！呜呜呜！
        {
            role = 10066,
            say = "story_801703_008"
        },
        -- 少女一边说着，一边使劲摇晃着我的肩膀，把心中的不甘全发泄到我身上。
        {
            role = 0,
            say = "story_801703_009"
        },
        -- 不是你一直在指挥吗？
        -- 某个早早死掉的人没资格说我吧？
        -- 是是，大小姐
        {
            menu = {
                {
                    jump = "Story_010_A",
                    text = "story_801703_010_A"
                },
                {
                    jump = "Story_010_B",
                    text = "story_801703_010_B"
                },
                {
                    jump = "Story_010_C",
                    text = "story_801703_010_C"
                },
            }
        },
    },
    Story_010_A = {
        -- 那……那也得根据实际情况嘛！
        {
            role = 10066,
            say = "story_801703_010_A_1",
            state = "JINZHANG"
        },
        -- 手柄在你手里，具体要怎么做，该由你自己决定呀！
        {
            role = 10066,
            say = "story_801703_010_A_2"
        },
        -- 最后关头，就要用尽一切手段来赢得胜利啊！
        {
            role = 10066,
            say = "story_801703_010_A_3",
            state = "RENZHEN"
        },
        {
            jump = "Story_011"
        },
    },
    Story_010_B = {
        -- 呃……那也是没办法的嘛，谁让BOSS的技能那么难躲……
        {
            role = 10066,
            say = "story_801703_010_B_1",
            state = "JINZHANG"
        },
        -- 一下子就放出来了，伤害又高，根本反应不过来。
        {
            role = 10066,
            say = "story_801703_010_B_2"
        },
        -- 要是你前面没和我抢盾牌，我肯定能活下来的！
        {
            role = 10066,
            say = "story_801703_010_B_3",
            state = "RENZHEN"
        },
        {
            jump = "Story_011"
        },
    },
    Story_010_C = {
        -- BOSS最后的那招太耍赖了！
        {
            role = 10066,
            say = "story_801703_010_C_1",
            state = "QIGUGU"
        },
        -- 还以为最后努力下的话，一定能把这个游戏打通关。
        {
            role = 10066,
            say = "story_801703_010_C_2",
            state = "RENZHEN"
        },
        -- 怎么办，不想就这么放弃啊……
        {
            role = 10066,
            say = "story_801703_010_C_3",
        },
        {
            jump = "Story_011"
        },
    },
    Story_011 = {
        -- ——哥哥！
        {
            role = 10066,
            say = "story_801703_011",
            state = "WENROU"
        },
        -- 再来一次！
        -- 遗憾也是一种美……
        {
            menu = {
                {
                    jump = "Story_012_A",
                    text = "story_801703_012_A"
                },
                {
                    jump = "Story_012_B",
                    text = "story_801703_012_B"
                },
            }
        },
    },
    Story_012_A = {
        -- 嗯！再来！
        {
            role = 10066,
            say = "story_801703_012_A_1",
            state = "RENZHEN"
        },
        {
            jump = "Story_013"
        },
    },

    Story_012_B = {
        -- 人生的遗憾已经够多了！
        {
            role = 10066,
            say = "story_801703_012_B_1",
            state = "QIGUGU"
        },
        {
            jump = "Story_013"
        },
    },
    Story_013 = {
        {
            commends = {
                {
                    scene = "",
                    transition = "blur",
                    time = 1
                },
                {
                    delay = 1
                },
                {
                    scene = "cg_801703_1",
                    transition = "blur",
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        -- 少女将自己重重地砸进我身旁的垫子里，抓起地上的手柄。
        {
            role = 0,
            say = "story_801703_013"
        },
        -- 我们已经知道BOSS的招式了，再来一次一定能过的！
        {
            role = 10066,
            say = "story_801703_014"
        },
        -- 听我说，等会儿，盾牌爆出来以后留给我，你去拿枪，在BOSS放技能的时候，我们就先这样，再那样……
        {
            role = 10066,
            say = "story_801703_015"
        },
        -- 少女目光灼灼地盯着屏幕，等待游戏重新加载的期间，叽叽喳喳地布置起了战术。
        {
            role = 0,
            say = "story_801703_016"
        },
        -- 这副兴奋而执着的神情，和先前温婉优雅的模样判若两人。
        {
            role = 0,
            say = "story_801703_017"
        },
        -- 若说这一切都是演技，未免过于高超。
        {
            role = 0,
            say = "story_801703_018"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    filter = "bg_black",
                    time = 1.5,
                    layer = "forward"
                },
                {
                    delay = 1.5
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_8017_8",
                    transition = "normal",
                    time = 0
                },
                {
                    bgm = "bgm_story_sad",
                    time = 2
                },
                {
                    fadeIn = 0,
                    role = 10066,
                    fadePos = "center",
                    state = "SHIHUA"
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
        -- …………
        -- …………
        {
            role = 10066,
            say = "story_801703_019"
        },
        -- 盯着屏幕上再度出现的 GAME OVER ，洛琪娅陷入了沉默。
        {
            role = 0,
            say = "story_801703_020"
        },
        -- 这次好像是我的失误……
        -- 也是没办法的事
        {
            menu = {
                {
                    jump = "Story_021_A",
                    text = "story_801703_021_A"
                },
                {
                    jump = "Story_021_B",
                    text = "story_801703_021_B"
                },
            }
        },
    },
    Story_021_A = {
        -- 是哦！要是你没有贪那一点输出，而是去启动机关，我们就不会死了！
        {
            role = 10066,
            say = "story_801703_021_A_1",
            state = "QIGUGU"
        },
        {
            jump = "Story_022"
        },
    },
    Story_021_B = {
        -- ……都怪你。
        {
            role = 10066,
            say = "story_801703_021_B_1",
            state = "QIGUGU"
        },
        {
            jump = "Story_022"
        },
    },
    Story_022 = {
        -- 抱歉！
        -- 再……再来一次？
        {
            menu = {
                {
                    jump = "Story_023",
                    text = "story_801703_022_A"
                },
                {
                    jump = "Story_023",
                    text = "story_801703_022_B"
                },
            }
        },
    },
    Story_023 = {
        -- …………
        -- …………
        {
            role = 10066,
            say = "story_801703_023",
            state = "BIYAN"
        },
        -- 不，今天就到这里吧。
        {
            role = 10066,
            say = "story_801703_024",
            state = "KUXIAO"
        },
        -- 也许真的是命中注定会留有这样的遗憾，在现实里没法完成的事情，在梦里自然也不会有结果。
        {
            role = 10066,
            say = "story_801703_025"
        },
        -- 不过我还是很高兴，能再像从前那样和你一起玩游戏。自从你上大学以后，这样的时光就很难得了。
        {
            role = 10066,
            say = "story_801703_026",
            state = "WEIXIAO"
        },
        -- 不知道为什么，人们总是在分别呢。
        {
            role = 10066,
            say = "story_801703_027",
            state = "KAIXIN"
        },
        -- 虽然很短暂，但这就是洛琪娅人生的最后了，谢谢你的陪伴，哥哥。
        {
            role = 10066,
            say = "story_801703_028",
            state = "WENROU"
        },
        -- 那些从未对你说过的话，都已在此刻说给你听。
        -- 那个未能实现的道别，我已在此处替她传达。
        {
            role = 10066,
            say = "story_801703_029",
            roleVoice = "storyVoice_8017_3_1"
        },
        -- 这就是此生我们最后的交会了。
        {
            role = 10066,
            say = "story_801703_030",
            roleVoice = "storyVoice_8017_3_2"
        },
        -- 再见，哥哥。
        {
            role = 10066,
            say = "story_801703_031",
            state = "WEIXIAO",
            roleVoice = "storyVoice_8017_3_3_4"
        },
        -- ……
        -- 再见，琪琪
        {
            menu = {
                {
                    jump = "Story_033",
                    text = "story_801703_032_A"
                },
                {
                    jump = "Story_033",
                    text = "story_801703_032_B"
                },
            }
        },
    },
    Story_033 = {
        -- …………
        -- …………
        {
            role = 10066,
            say = "story_801703_033",
            state = "NANGUO"
        },
        -- 洛琪娅？
        -- 第七号？
        {
            menu = {
                {
                    jump = "Story_034_A",
                    text = "story_801703_034_A"
                },

                {
                    jump = "Story_034_B",
                    text = "story_801703_034_B"
                },
            }
        },
    },
    Story_034_A = {
        -- 抱歉，请等一下……
        {
            role = 10066,
            say = "story_801703_034_A_1",
            state = "NANGUO"
        },
        -- …………
        {
            role = 10066,
            say = "story_801703_034_A_2"
        },
        {
            jump = "Story_035"
        },
    },
    Story_034_B = {
        -- …………
        {
            role = 10066,
            say = "story_801703_034_B_1",
            state = "NANGUO"
        },
        -- 诶？啊……是在叫我。
        {
            role = 10066,
            say = "story_801703_034_B_2",
            state = "JINGYA"
        },
        {
            jump = "Story_035"
        },
    },
    Story_035 = {
        -- 结束了呢。
        {
            role = 10066,
            say = "story_801703_035",
            state = "WEIXIAO"
        },
        -- 关于洛琪娅的一切。
        {
            role = 10066,
            say = "story_801703_036"
        },
        -- 我终于把属于你的，都还给你了。
        {
            role = 10066,
            say = "story_801703_037",
            state = "NANGUO"
        },
        {
            commends = {
                {
                    soundEffect = "se_story_heart"
                },
                {
                    role = 10066,
                    state = "NANSHOU"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    scene = "bg_8017_8_BW",
                    transition = "normal",
                    time = 0,
                    roleOut = false
                },
                {
                    delay = 0.5
                },
                {
                    scene = "bg_8017_8",
                    transition = "normal",
                    time = 0,
                    roleOut = false
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 呃！又来了……快到极限了吗？
        {
            role = 10066,
            say = "story_801703_038"
        },
        -- 好在，最后的道别已经完成，队长，我们这就——
        {
            role = 10066,
            say = "story_801703_040",
            state = "PINGJING"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10066,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 30002,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 你们是谁？
        {
            role = 30002,
            say = "story_801703_041",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                }
            }
        },
        {
            commends = {
                {
                    role = 10066,
                    state = "JINGYA"
                },
                {
                    fadeIn = 0,
                    role = 10066,
                    fadePos = "left_4"
                },
                {
                    move = "left_1",
                    role = 10066,
                    time = 1
                },
                {
                    move = "right_1",
                    role = 30002,
                    time = 0.5
                },
                {
                    delay = 1
                }
            }
        },
        -- 哥哥？
        {
            role = 10066,
            say = "story_801703_042",
            commends = {
                {
                    bgm = "bgm_story_fog",
                    time = 2
                }
            }
        },
        -- 怎么会突然醒来……是因为刚才的震荡？
        {
            role = 10066,
            say = "story_801703_043"
        },
        -- 琪琪？
        {
            role = 30002,
            say = "story_801703_044"
        },
        -- 哥哥，好久不见。那个，请听我说——
        {
            role = 10066,
            say = "story_801703_045",
            state = "KUXIAO"
        },
        -- 不……不对……
        {
            role = 30002,
            say = "story_801703_046"
        },
        -- 哥哥？
        {
            role = 10066,
            say = "story_801703_047",
            state = "JINGYA"
        },
        -- 你是谁？
        {
            role = 30002,
            say = "story_801703_048",
            sayRoleName = "story_role_name_801706"
        },
        -- 你为什么会藏在琪琪里面？
        {
            role = 30002,
            say = "story_801703_049",
            commends = {
                {
                    move = "center",
                    role = 30002,
                    time = 0.3
                }
            }
        },
        -- 诶？
        {
            role = 10066,
            say = "story_801703_050",
            state = "MIANSECANGBAI"
        },
        -- 你为什么用着她的名字和身份？用她的声音和语气说话？
        {
            role = 30002,
            say = "story_801703_051"
        },
        -- 不……我只是……
        {
            role = 10066,
            say = "story_801703_052"
        },
        -- 琪琪呢？她在哪？你把她还给我！
        {
            role = 30002,
            say = "story_801703_053",
            commends = {
                {
                    move = "left_1",
                    role= 30002,
                    time = 0.3
                },
                {
                    move = "left_2",
                    role = 10066,
                    time = 0.3
                }
            }
        },
        -- 洛……洛琪娅……她……她……
        {
            role = 10066,
            say = "story_801703_054",
            commends = {
                {
                    action = "shake",
                    role = 10066,
                    count = 5,
                    time = 0.3
                }
            }
        },
        -- 在不断后退中，洛琪娅的脚后跟撞到地上的换装娃娃，娃娃的脑袋顿时掉落，像球一般滚出去，消失在床底。
        {
            role = 0,
            say = "story_801703_055"
        },
        -- 洛琪娅因此踉跄了一下，即使重新站稳，嘴唇依旧颤抖着，脸色苍白犹如纸人。
        {
            role = 0,
            say = "story_801703_056"
        },
        -- 别担心
        -- 你只是在做噩梦
        {
            menu = {
                {
                    jump = "Story_058",
                    text = "story_801703_057_A"
                },
                {
                    jump = "Story_058",
                    text = "story_801703_057_B"
                },
            }
        },
    },
    Story_058 = {
        -- ……噩梦？
        {
            role = 30002,
            say = "story_801703_058"
        },
        {
            commends = {
                {
                    move = "right_1",
                    role = 30002,
                    time = 1
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 我是在做梦？
        {
            role = 30002,
            say = "story_801703_059"
        },
        -- 可是……为什么，为什么我会做琪琪被人抢走了身份的梦？为什么会做这种令人不安的梦？
        {
            role = 30002,
            say = "story_801703_060"
        },
        -- 喂，你既然知道这是梦，你也知道琪琪在哪对吧？告诉我，她有没有事？
        {
            role = 30002,
            say = "story_801703_061"
        },
        -- 即便很想回答“没有事”，但如此一来，之前的道别就通通白费了，因此，这里只能回答——
        {
            role = 0,
            say = "story_801703_062"
        },
        -- 很抱歉……
        -- 她是来向你道别的
        {
            menu = {
                {
                    jump = "Story_064",
                    text = "story_801703_063_A"
                },
                {
                    jump = "Story_064",
                    text = "story_801703_063_B"
                },
            }
        },
    },
    Story_064 = {
        -- 也就是说，琪琪已经……死了？
        {
            role = 30002,
            say = "story_801703_064"
        },
        -- 不，不不不，不可能！
        {
            role = 30002,
            say = "story_801703_065"
        },
        -- 琪琪说过她一定会活下去的！她那么拼命地、努力地想要活下去！
        {
            role = 30002,
            say = "story_801703_066"
        },
        -- 她说过自己不会跟任何人道别的！因为那样，就等于承认自己被死神追上了啊！
        {
            role = 30002,
            say = "story_801703_067"
        },
        -- …………
        {
            role = 10066,
            say = "story_801703_068",
            state = "NANSHOU"
        },
        {
            commends = {
                {
                    role = 10066,
                    state = "JINGYA"
                },
                {
                    move = "right_4",
                    role = 30002,
                    time = 0.5
                },
                {
                    fadeOut = 0.5,
                    role = 30002
                },
                {
                    fadeOut = 0.5
                },
                {
                    move = "center",
                    role=  10066,
                    time = 0.5
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 哥哥！
        {
            role = 10066,
            say = "story_801703_069"
        },
        {
            commends = {
                {
                    soundEffect = "se_story_heart"
                },
                {
                    role = 10066,
                    state = "NANSHOU"
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    scene = "bg_8017_8_BW",
                    transition = "normal",
                    time = 0,
                    roleOut = false
                },
                {
                    delay = 0.5
                },
                {
                    scene = "bg_8017_8",
                    transition = "normal",
                    time = 0,
                    roleOut = false
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 呃，越来越频繁了……
        {
            role = 10066,
            say = "story_801703_070"
        },
        -- 在洛琪娅因梦境震荡而受阻时，“哥哥”推门冲了出去，消失在门后斑斓的虚无中。
        {
            role = 0,
            say = "story_801703_071"
        },
        -- 太糟了，偏偏是在这种时候……
        {
            role = 10066,
            say = "story_801703_072",
            state = "JINZHANG"
        },
        -- 抱歉，本来承诺结束后就将你送出去，但现在，我必须先去把哥哥带回来才行了。
        {
            role = 10066,
            say = "story_801703_073"
        },
        -- 那是他本人？
        -- 为什么会发生这种事？
        {
            menu = {
                {
                    jump = "Story_075",
                    text = "story_801703_074_A"
                },
                {
                    jump = "Story_075",
                    text = "story_801703_074_B"
                },
            }
        },
    },
    Story_075 = {
        -- 坦白说，我的能量已经无法再继续维持这个梦境的稳定，第五号带来的冲击比想象中更强烈。
        {
            role = 10066,
            say = "story_801703_075",
            state = "BIYAN"
        },
        -- 哥哥的一部分主体意识，因为刚刚的震荡而醒来，在接收到洛琪娅已经离世的信息后，潜意识选择了逃避。
        {
            role = 10066,
            say = "story_801703_076",
            state = "NANGUO"
        },
        -- 房间外是梦境的深层，如果我现在分神送你出去，很可能导致他落入更加危险的渊隙中，再也无法醒来。
        {
            role = 10066,
            say = "story_801703_077"
        },
        -- 我没法丢下他不管……对不起。
        {
            role = 10066,
            say = "story_801703_078"
        },
        -- 他已经和你无关了吧？
        -- 一起去把他带回来吧
        {
            menu = {
                {
                    jump = "Story_079_A",
                    text = "story_801703_079_A"
                },
                {
                    jump = "Story_079_B",
                    text = "story_801703_079_B"
                },
            }
        },
    },
    Story_079_A = {
        -- 他是我哥哥！
        {
            role = 10066,
            say = "story_801703_079_A_1",
            state = "YANLI"
        },
        -- 他是……洛琪娅的哥哥。
        {
            role = 10066,
            say = "story_801703_079_A_2",
            state = "NANGUO"
        },
        -- 对不起，队长，我不是在征求你的意见。
        {
            role = 10066,
            say = "story_801703_079_A_3",
            state = "NANSHOU"
        },
        {
            jump = "Story_080"
        },
    },
    Story_079_B = {
        -- 你竟然没有生气……
        {
            role = 10066,
            say = "story_801703_079_B_1",
            state = "JINGYA"
        },
        -- 真是的，你到底是有多温柔啊。
        {
            role = 10066,
            say = "story_801703_079_B_2",
            state = "WENROU"
        },
        -- 这不就和……洛琪娅一样了吗？
        {
            role = 10066,
            say = "story_801703_079_B_3",
            state = "DAILEIXIAO"
        },
        {
            jump = "Story_080"
        },
    },
    Story_080 = {
        -- （深呼吸）
        {
            role = 10066,
            say = "story_801703_080",
            state = "BIYAN",
        },
        -- 走吧，陪我一起踏入这个梦境的更深处。
        {
            role = 10066,
            say = "story_801703_081",
            state = "RENZHEN",
        },
        -- 少女牵起我的手，走向房门，迈入其中。
        {
            role = 0,
            say = "story_801703_082"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    filter = "white",
                    time = 1.5,
                    layer = "forward"
                },
                {
                    delay = 1.5
                },
                {
                    scene = "bg_8017_9",
                    transition = "normal",
                    time = 0
                },
                {
                    fadeIn = 0,
                    role = 1006601,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 炫目的光芒如洪流般涌来，大量无法理解的声音和图像环绕周围，时而如置身宇宙，时而如置身深海。
        {
            role = 0,
            say = "story_801703_083"
        },
        -- 唯有手上紧扣的温暖，始终未曾消失。
        {
            role = 0,
            say = "story_801703_084"
        },
        {
            commends = {
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1.3
                }
            }
        },
        -- 我们到了，队长。
        {
            role = 1006601,
            say = "story_801703_085",
            commends = {
                {
                    bgm = "bgm_village",
                    time = 2
                }
            }
        },
        -- 梦境深层的范围很大，四处遍布着通往渊隙的裂缝，你一定要紧跟着我……
        {
            role = 1006601,
            say = "story_801703_086",
            state = "WUNAI"
        },
        -- 怎么了，你的眼神很奇怪？
        {
            role = 1006601,
            say = "story_801703_087",
            state = "normal"
        },
        -- 你好像发生了一些变化？
        -- 你的衣服……
        {
            menu = {
                {
                    jump = "Story_089",
                    text = "story_801703_088_A"
                },
                {
                    jump = "Story_089",
                    text = "story_801703_088_B"
                },
            }
        },
    },
    
    Story_089 = {
        -- 少女闻言，往自己身上看了眼，脸颊如熟透的茄子般迅速涨红。
        {
            role = 0,
            say = "story_801703_089"
        },
        {
            commends = {
                {
                    role = 1006601,
                    state = "JINGYA"
                },
                {
                    action = "shake",
                    role = 1006601,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 诶？怎么会……
        {
            role = 1006601,
            say = "story_801703_090"
        },
        -- 对了，是这样……剩余的能量被调配来维护梦境稳定，维持自身存在的能量就变少了。
        {
            role = 1006601,
            say = "story_801703_091",
            state = "HAIXIU"
        },
        -- 抱歉，这个样子很奇怪吧？让你看到了这么不得体的一面，但这也是本来就会发生的事。
        {
            role = 1006601,
            say = "story_801703_092",
            state = "WUNAI"
        },
        -- 正是因为迟早会变成这样，所以才匆匆举行这场道别的啊。
        {
            role = 1006601,
            say = "story_801703_093"
        },
        -- 这是洛琪娅的样貌？
        -- 还是第七号的样貌？
        {
            menu = {
                {
                    jump = "Story_095",
                    text = "story_801703_094_A"
                },
                {
                    jump = "Story_095",
                    text = "story_801703_094_B"
                },
            }
        },
    },
    Story_095 = {
        -- 都不是。
        {
            role = 1006601,
            say = "story_801703_095"
        },
        -- 洛琪娅是个普通人类，身上怎么会有这些奇奇怪怪的东西？
        {
            role = 1006601,
            say = "story_801703_096",
            state = "WEIXIAO"
        },
        -- 至于第七号……第七号什么也不是。一片混沌、一团以太，又或者一块暗物质？不，她只是暗域的一部分。
        {
            role = 1006601,
            say = "story_801703_097",
            state = "NANGUO"
        },
        -- 在还能凭借人类感官观测到我的时候，出现在你眼中的，就永远既不是洛琪娅，也不是第七号。
        {
            role = 1006601,
            say = "story_801703_098"
        },
        -- 而仅仅是在这两者之间，偏向其中某一侧所形成的“假象”罢了……
        {
            role = 1006601,
            say = "story_801703_099",
            state = "normal"
        },
        -- 诶？哥哥！他在那边！
        {
            role = 1006601,
            say = "story_801703_100",
            state = "JINGYA"
        },
        -- 不好，那里有一道裂缝！队长，我们快追上他！
        {
            role = 1006601,
            say = "story_801703_101"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 1006101,
                    time = 0.3
                },
                {
                    filter = "bg_black",
                    time = 0.3,
                    layer = "forward"
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0,
                    fadePos = "left_1",
                    role = 30002
                },
                {
                    move = "right_1",
                    role = 1006601,
                    time = 0
                },
                {
                    filter = "",
                    time = 0.3
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 洛琪娅如一条鱼儿般漂浮起来，从空中游弋过去，拦到“哥哥”身前。
        {
            role = 0,
            say = "story_801703_102"
        },
        -- 我则从后方包抄，截住他的退路。
        {
            role = 0,
            say = "story_801703_103"
        },
        -- 竟然紧追不舍……这个噩梦，究竟何时才能醒来？
        {
            role = 30002,
            say = "story_801703_104"
        },
        -- 我们是来带你出去的，别担心，哥哥，噩梦很快就结束了。
        {
            role = 1006601,
            say = "story_801703_105",
            state = "WENROU"
        },
        -- 不要过来！怪物！！
        {
            role = 30002,
            say = "story_801703_106"
        },
        -- 呵呵……
        {
            role = 1006601,
            say = "story_801703_107",
            state = "WUNAI"
        },
        -- 队长，抱歉，能请你帮我抓住他吗？我这就把你们一起送出去。
        {
            role = 1006601,
            say = "story_801703_108",
            state = "WEIXIAO"
        },
        -- 你呢？
        -- 我的记忆会怎样？
        {
            menu = {
                {
                    jump = "Story_110",
                    text = "story_801703_109_A"
                },
                {
                    jump = "Story_110",
                    text = "story_801703_109_B"
                },
            }
        },
    },
    Story_110 = {
        -- 我会从你的世界中消失。
        {
            role = 1006601,
            say = "story_801703_110",
            state = "normal"
        },
        -- 放心，再也不会来找你的麻烦了。
        {
            role = 1006601,
            say = "story_801703_111",
            state = "WEIXIAO"
        },
        -- 一团微光在洛琪娅手中汇集，逐渐明亮，那双绿松石般的眼眸低垂着，像是察觉到什么一般，抬起来望向我。
        {
            role = 0,
            say = "story_801703_112"
        },
        -- 接着，她唇角勾起了一丝浅浅的弧度，不知为何，看起来有些寂寞。
        {
            role = 0,
            say = "story_801703_113"
        },
        -- 就在这个时候，变故发生了。
        {
            role = 0,
            say = "story_801703_114"
        },
        -- 哥哥，好久不见，你是来找我的吗？
        {
            role = 30003,
            say = "story_801703_115",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_5_1"
                }
            }
        },
        -- 诶？
        {
            role = 1006601,
            say = "story_801703_116",
            state = "JINGYA",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_5_2"
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    fadePos = "left_4",
                    role = 30003,
                    state = "WEIXIAO"
                },
                {
                    move = "left_2",
                    role = 30003,
                    time = 0.7
                },
                {
                    move = "center",
                    role = 30002,
                    time = 0.5
                },
                {
                    move = "right_2",
                    role = 1006601,
                    time = 0.5
                },
                {
                    delay = 1
                }
            }
        },
        -- 这边还有一位不认识的客人呢，贵安，我是这里的主人——
        {
            role = 30003,
            say = "story_801703_117",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_5_3"
                }
            }
        },
        -- 不……这不可能……
        {
            role = 1006601,
            say = "story_801703_118",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_5_4"
                }
            }
        },
        -- ——西园寺洛琪娅。
        {
            role = 30003,
            say = "story_801703_119",
            sayRoleName = "story_role_name_801703",
            commends = {
                {
                    role = 10066,
                    roleVoice = "storyVoice_8017_5_5"
                }
            }
        },
        -- ！！
        {
            role = 1006601,
            say = "story_801703_120",
            commends = {
                {
                    action = "shake",
                    role = 1006601,
                    count = 10,
                    time = 0.3
                }
            }
        },
        -- 另一个洛琪娅出现在了我们的眼前，她身上没有那些奇异的花卉，看起来只是一名纯粹的普通人。
        {
            role = 0,
            say = "story_801703_121"
        },
        -- 难道是……
        -- 真正的洛琪娅？
        {
            menu = {
                {
                    jump = "Story_123",
                    text = "story_801703_122_A"
                },
                {
                    jump = "Story_123",
                    text = "story_801703_122_B"
                },
            }
        },
    },
    Story_123 = {
        -- 嗯哼~您说“真正的”……是指什么呢？
        {
            role = 30003,
            say = "story_801703_123",
            state = "WEIXIAO"
        },
        -- 难道有人冒充我吗？
        {
            role = 30003,
            say = "story_801703_124"
        },
        -- …………
        {
            role = 1006601,
            say = "story_801703_125"
        },
        -- 琪琪！太好了！我就知道你还活着！
        {
            role = 30002,
            say = "story_801703_126"
        },
        -- 哥哥……
        {
            role = 30003,
            say = "story_801703_127",
            state = "BIYAN"
        },
        -- 虽然很高兴再见到你，但这可真令人头疼。
        {
            role = 30003,
            say = "story_801703_128",
            state = "normal"
        },
        -- 我该怎样向你解释……我已经离世了的事实呢？
        {
            role = 30003,
            say = "story_801703_129",
            state = "KUXIAO"
        },
        -- 什么？琪琪，你……你真的已经……
        {
            role = 30002,
            say = "story_801703_130"
        },
        -- 三年前就已经离世了。
        {
            role = 30003,
            say = "story_801703_131",
            state = "WENROU"
        },
        -- 很抱歉，没能把这件事告诉你，最后也没有道别。
        {
            role = 30003,
            say = "story_801703_132"
        },
        -- 不可能！你明明就在我面前！难道你也不是真的吗？
        {
            role = 30002,
            say = "story_801703_133"
        },
        -- 她的确不是真的，哥哥。
        {
            role = 1006601,
            say = "story_801703_134",
            state = "normal"
        },
        -- 嗯，我不是真的。
        {
            role = 30003,
            say = "story_801703_135",
            state = "WEIXIAO"
        },
        -- 我只是你们其中某个人做的一场梦。
        {
            role = 30003,
            say = "story_801703_136"
        },
        -- 自现身以来的第一次，“洛琪娅”将目光投向了我身旁的少女。
        {
            role = 0,
            say = "story_801703_137"
        },
        -- 呐，你为什么还在这里呢？
        {
            role = 30003,
            say = "story_801703_138",
            state = "WENROU"
        },
        -- ——小七。
        {
            role = 30003,
            say = "story_801703_139"
        },
        -- 我——
        {
            role = 1006601,
            say = "story_801703_140",
            state = "NANGUO"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0.5
                },
                {
                    fadeOut = 0.3,
                    role = 1006601
                },
                {
                    fadeOut = 0.3,
                    role = 30002
                },
                {
                    fadeOut = 0.3,
                    role = 30003
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 找到了，第七号。
        {
            role = 30001,
            say = "story_801703_141",
            commends = {
                {
                    bgm = "bgm_rimei",
                    time = 2
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1006601,
                    fadePos = "center",
                    state = "JINGYA"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- ……？
        {
            role = 1006601,
            say = "story_801703_142"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1006601
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 30001,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 消灭，执行。
        {
            role = 30001,
            say = "story_801703_143"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1006601,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 洛琪娅呆呆地看着第五号的攻击袭来，明明有足够的时间躲避，却毫无反应。
        {
            role = 0,
            say = "story_801703_144"
        },
        -- 躲开啊！
        -- （将她扑倒）
        {
            menu = {
                {
                    jump = "Story_146",
                    text = "story_801703_145_A"
                },
                {
                    jump = "Story_146",
                    text = "story_801703_145_B"
                },
            }
        },
    },
    Story_146 = {
        -- 在第五号的攻击到达之前，我向洛琪娅扑了过去。
        {
            role = 0,
            say = "story_801703_146",
            commends = {
                {
                    shot = {
                        {
                            path = {0},    --点到点
                            type = "curve",  --曲线or直线（curve/line）
                            time = 0.3,          --时间
                            focal = 1.2          --焦距
                        },
                    }
                },
                {
                    filter = "filter_spead",
                    layer = "forward",
                    time = 0.3
                }
            }
        },
        -- 就在这个时刻，她终于有了反应，两根巨大的藤蔓被她召唤出来，将“哥哥”与“洛琪娅”抛向了远处。
        {
            role = 0,
            say = "story_801703_147"
        },
        -- 紧接着，第五号的攻击如炸弹般在我们身旁炸开，骤起的飓风将我们掀飞。
        {
            role = 0,
            say = "story_801703_148",
            commends = {
                commends = {
                    {
                        cameraShake = true,
                        time = 0.3,
                        count = 10
                    },
                }
            }
        },
        -- 不幸的是，身旁并不是一片平地，而是一道裂缝。
        {
            role = 0,
            say = "story_801703_149"
        },
        -- 就这样，我和洛琪娅一同，掉入了梦境的渊隙中。
        {
            role = 0,
            say = "story_801703_150",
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
                    filter = "white",
                    time = 1.5,
                    layer = "forward"
                },
                {
                    delay = 1.5
                },
            }
        }
    },
}
