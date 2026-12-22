return {
    title = "story_801603_title",
    desc = "story_801603_desc",
    chapter_id = "801603",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    lan_set = {
        ["en"] = true,
        ["ko"] = true,
        ["cn"] = true,
        ["chs"] = true,
    },
    Phone = {
        -- 3000201:翡月
        -- 3000201：椿
        [3000101] = {
            name = "story_role_name_801604",
            sign = "",
            head = "starLink_head_3000101",
            bg = "starLink_bg_3000101",
            history = {
                "storyLink_801602_1"
            }
        },
        [3000201] = {
            name = "story_role_name_801602",
            sign = "story_801602_079_001",
            head = "starLink_head_3000201",
            bg = "starLink_bg_3000201",
            history = {
                "storyLink_801602_2"
            }
        },
    },
    
    -- 总延时: 3.7秒
    -- 场景资源
    -- 场景切换资源:
    --   - bg_black
    --   - bg_underground_parking
    --   - bg_utility_room
    --   - cg_801603_001
    --   - cg_801603_002
    --   - cg_801603_003
    Actors = {
        -- 旁白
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
        -- '变形者'
        [30004] = {
            role_id = 30004,
            name = "story_role_name_801609",
            sex = 1,
            scale = { x = 0.9, y = 0.9 },
            offset = { x = 0, y = -0 },
            custom = "4th_monster_3"
        },
        -- '变形者_贴脸'
        [3000401] = {
            role_id = 30004,
            name = "story_role_name_801609",
            sex = 1,
            scale = { x = 1.5, y = 1.5 },
            offset = { x = 30, y = -300 },
            custom = "4th_monster_3"
        },
        -- '黄色防护服'
        [30005] = {
            role_id = 30005,
            name = "story_role_name_0",
            sex = 1,
            scale = { x = 1.2, y = 1.2 },
            offset = { x = -30, y = 0 },
            custom = "4th_monster_2"
        },
        -- '黄色防护服_贴脸'
        [3000501] = {
            role_id = 3000501,
            name = "story_role_name_0",
            sex = 1,
            scale = { x = 1.5, y = 1.5 },
            offset = { x = -30, y = -20 },
            custom = "4th_monster_2"
        },
        -- '椿'
        [50002] = {
            role_id = 10057,
            name = "story_role_name_801602",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -150, y = -60 }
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
                    scene = "bg_underground_parking",
                    transition = "blur",
                    time = 2,
                },
                {
                    bgm = "amb_underground_parking",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    phoneBtnDisplay = true
                },
                {
                    role = 50002,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- ……所以整条路径就是：停车场、水池、学校、霓虹商厦、存在。
        {
            role = 1,
            say = "story_801603_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
                {
                    skipTo = "Story_SkipTo"
                }
            }
        },
        -- 原来如此，确实比我原本预想的那条路径要安全许多，不过稍微绕了点远路……
        {
            role = 50002,
            say = "story_801603_002",
            state = "YANSU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-2"
                }
            }
        },
        -- 在阈限空间里节省时间也并没有太大的意义，就按照你说的去做吧。
        {
            role = 50002,
            say = "story_801603_003",
            state = "WEIXIAO"
        },
        -- 那么，我们第一个要前往的层级是Lv水池，以防万一，最好再确认一下切出的方法。
        {
            role = 50002,
            say = "story_801603_004",
            state = "YANSU",
        },
        -- 进入Lv水池的方法是……
        -- （查看资料库）
        {
            menu = {
                {
                    jump = "Story_006",
                    text = "story_801603_005_001"
                },
                {
                    jump = "Story_006",
                    text = "story_801603_005_002"
                },
            }
        },
    },
    Story_006 = {
        -- 可以通过坐进一辆停放在错误位置的被定义为“车”的物品切出到Lv水池……
        {
            role = 50002,
            say = "story_801603_006",
            state = "normal",
            commends = {
                {
                    roleVoice = "event-2",
                    role = 10057
                }
            }
        },
        -- 任何满足该条件的带轮子的东西都具备此特效……
        {
            role = 50002,
            say = "story_801603_007"
        },
        -- 这两句话是什么意思呢？
        {
            role = 50002,
            say = "story_801603_008",
            state = "YANSU",
            commends = {
                {
                    roleVoice = "event-3",
                    role = 10057
                }
            }
        },
        -- 仅从第一句话来看，也许是要我们找到一辆没有正确停在停车位里的车。
        {
            role = 50002,
            say = "story_801603_009"
        },
        -- 像是停歪了、停在了通道上、车头对着里面而不是外面……大概会让人想到这些情况。
        {
            role = 50002,
            say = "story_801603_010"
        },
        -- 但是第二句话又说任何带轮子的东西都具备此特效，那水车算不算呢？滑轮呢？
        {
            role = 50002,
            say = "story_801603_011",
            state = "normal",
            commends = {
                {
                    roleVoice = "7008",
                    role = 10057
                }
            }
        },
        -- 这么一看可能性还真多
        -- 总之先找找看吧
        {
            menu = {
                {
                    jump = "Story_013",
                    text = "story_801603_012_001"
                },
                {
                    jump = "Story_013",
                    text = "story_801603_012_002"
                },
            }
        },
    },
    Story_013 = {
        -- 嗯，只好走一步看一步了。
        {
            role = 50002,
            say = "story_801603_013",
            commends = {
                {
                    roleVoice = "event-1",
                    role = 10057
                }
            }
        },
        {
            commends = {
                {
                    role = 50002,
                    time = 1,
                    move = "right_4"
                },
                {
                    role = 50002,
                    fadeOut = 1
                },
                {
                    delay = 1.3
                },
                {
                    filter = "bg_black",
                    time = 1.5,
                    layer = "forward"
                },
                {
                    delay = 2
                }
            }
        },
        -- 于是我们开始了在Lv停车场内的搜寻，虽然设想的可能性很多，但实际的情况却恰恰相反。
        {
            role = 0,
            say = "story_801603_014"
        },
        -- 没有停错位置的车，也没有看到水车或者滑轮，
        {
            role = 0,
            say = "story_801603_015_001"
        },
        -- 眼前的景象千篇一律，却又总在细节上呈现微妙的不同。
        {
            role = 0,
            say = "story_801603_015_002"
        },
        {
            commends = {
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2.5
                },
                {
                    role = 50002,
                    fadeIn = 0,
                    fadePos = "left_4",
                    state = "WUNAI"
                },
                {
                    role = 50002,
                    time = 1,
                    move = "center",
                },
                {
                    delay = 1.3
                },
            }
        },
        -- 我们真的有在前进吗，会不会其实是在同一个地方打转？
        {
            role = 50002,
            say = "story_801603_016"
        },
        -- 不……仔细分辨的话，还是能看出一些区别。这种情景，简直就像被困在醒不过来的噩梦里一样。
        {
            role = 50002,
            say = "story_801603_017",
            state = "YANSU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_15"
                }
            }
        },
        -- 确实和那种感觉很像
        -- 你有做过类似的噩梦吗？
        {
            menu = {
                {
                    jump = "Story_019",
                    text = "story_801603_018_001"
                },
                {
                    jump = "Story_019",
                    text = "story_801603_018_002"
                },
            }
        },
    },
    Story_019 = {
        -- 该说是经常吗……
        {
            role = 50002,
            say = "story_801603_019",
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-6"
                }
            }
        },
        -- 突然发现自己身处某个孤寂的地方，有时是无人的教学楼，有时是地铁站深处，有时是苍白的庭院。
        {
            role = 50002,
            say = "story_801603_020"
        },
        -- 在梦中察觉不到和现实的不同，人们忽而出现又忽而消失，预定的路线总是被莫名打乱。
        {
            role = 50002,
            say = "story_801603_021"
        },
        -- 好像所有的人和物都离自己而去，而自己……就像被抛弃了一样……
        {
            role = 50002,
            say = "story_801603_022",
            state = "NANGUO"
        },
        -- 呃…………
        {
            role = 50002,
            say = "story_801603_023",
            state = "JINGYA",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-5"
                }
            }
        },
        -- 抱歉，只顾着自言自语了，都是些无聊的事情，请不要放在心上。
        {
            role = 50002,
            say = "story_801603_024",
            state = "HAIXIU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_27"
                }
            }
        },
        -- 虽然这里的一切很像噩梦
        -- 但至少我们俩应该是真的
        {
            menu = {
                {
                    jump = "Story_026",
                    text = "story_801603_025_001"
                },
                {
                    jump = "Story_026",
                    text = "story_801603_025_002"
                },
            }
        },
    },
    Story_026 = {
        -- …………
        -- …………
        {
            role = 50002,
            say = "story_801603_026",
            state = "JINGYA",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-3"
                }
            }
            
        },
        -- 何以见得？
        {
            role = 50002,
            say = "story_801603_027",
            state = "WUNAI"
        },
        -- 没见过的人应该无法出现在梦中吧？
        -- 要我向你证明我真实存在吗？
        {
            menu = {
                {
                    jump = "Story_028_A",
                    text = "story_801603_028_A_001"
                },
                {
                    jump = "Story_028_B",
                    text = "story_801603_028_B_001"
                },
            }
        },
    },
    Story_028_A = {
        -- …………是吗。
        {
            role = 50002,
            say = "story_801603_028_A_002",
            state = "WUNAI"
        },
        -- 那要是我见过呢？
        {
            role = 50002,
            say = "story_801603_028_A_003",
            state = "YANSU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-2"
                }
            }
        },
        -- 咦？
        -- 什么时候？
        {
            menu = {
                {
                    jump = "Story_028_A_005",
                    text = "story_801603_028_A_004_001"
                },
                {
                    jump = "Story_028_A_005",
                    text = "story_801603_028_A_004_002"
                },
            }
        },
    },
    Story_028_A_005 = {
        -- 只是假设而已，并没有那样。
        {
            role = 50002,
            say = "story_801603_028_A_005",
            state = "normal",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_15"
                }
            }
        },
        {
            jump = "Story_029"
        },
    },
    Story_028_B = {
        -- 哎？
        {
            role = 50002,
            say = "story_801603_028_B_002",
            state = "JINGYA",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-11"
                }
            }
        },
        -- 那种事情……能做到吗？
        {
            role = 50002,
            say = "story_801603_028_B_003",
            state = "YANSU"
        },
        -- 做不到
        -- 感觉会很困难……
        {
            menu = {
                {
                    jump = "Story_028_B_005",
                    text = "story_801603_028_B_004_001"
                },
                {
                    jump = "Story_028_B_005",
                    text = "story_801603_028_B_004_002"
                },
            }
        },
    },
    Story_028_B_005 = {
        -- 倒也是。
        {
            role = 50002,
            say = "story_801603_028_B_005",
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-10"
                }
            }
        },
        {
            jump = "Story_029"
        },
    },
    Story_029 = {
        -- 说起来
        -- 你为什么穿着校服？
        {
            menu = {
                {
                    jump = "story_030",
                    text = "story_801603_029_001"
                },
                {
                    jump = "story_030",
                    text = "story_801603_029_002"
                },
            }
        },
    },
    story_030 = {
        -- 那是因为……我……
        {
            role = 50002,
            say = "story_801603_030",
            state = "WUNAI",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_4"
                }
            }
        },
        -- 现在这个时代，穿着校服逛街也挺常见的吧？
        {
            role = 50002,
            say = "story_801603_031",
            state = "YANSU"
        },
        -- 可你还戴着风纪委员袖章
        {
            menu = {
                {
                    jump = "Story_033",
                    text = "story_801603_032"
                },
            }
        },
    },
    Story_033 = {
        -- …………！
        {
            role = 50002,
            say = "story_801603_033",
            state = "JINGYA",
            commends = {
                {
                    action = "shake",
                    role = 50002,
                    time = 0.3,
                    count = 10
                },
                {
                    role = 10057,
                    roleVoice = "event-5"
                }
            }
        },
        -- 呃……说不定只是装饰用的道具而已。
        {
            role = 50002,
            say = "story_801603_034",
            state = "HAIXIU"
        },
        -- 说不定？
        -- 还真是
        {
            menu = {
                {
                    jump = "Story_035_A",
                    text = "story_801603_035_A_001"
                },
                {
                    jump = "Story_035_B",
                    text = "story_801603_035_B_001"
                },
            }
        },
    },
    Story_035_A = {
        -- 抱歉，这个话题可以略过了吗？
        {
            role = 50002,
            say = "story_801603_035_A_002",
            state = "YANSU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "7003"
                }
            }
        },
        -- 我们最好还是将注意力集中到寻找出口上比较好，在这里待得太久，说不定会发生什么不好的事。
        {
            role = 50002,
            say = "story_801603_035_A_003"
        },
        {
            jump = "Story_036"
        },
    },
    Story_035_B = {
        -- 哎？……呃，嗯。
        {
            role = 50002,
            say = "story_801603_035_B_002",
            state = "JINGYA",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-11"
                }
            }
        },
        -- 没错，就是那样。
        {
            role = 50002,
            say = "story_801603_035_B_003",
            state = "HAIXIU"
        },
        {
            jump = "Story_036"
        },
    },
    Story_036 = {
        -- 嘿！你好！
        {
            role = 30005,
            say = "story_801603_036",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    action = "shake",
                    role = 50002,
                    time = 0.3,
                    count = 10
                },
                {
                    role = 50002,
                    state = "JINGYA"
                },
                {
                    pauseBgm = true,
                    time = 2
                }
            }
        },
        -- 咦？
        {
            role = 50002,
            say = "story_801603_037",
        },
        {
            commends = {
                {
                    role = 50002,
                    fadeOut = 0.3
                },
                {
                    delay = 0.5
                },
                {
                    role = 30005,
                    fadeIn = 0.5,
                    fadePos = "center"

                },
                {
                    delay = 0.7
                },
            }
        },
        -- 嘿！你好！
        {
            role = 30005,
            say = "story_801603_038"
        },
        -- 循着声音望去，一名身着黄色防护服的不明人员正站在不远处的电灯下，面朝我们发出喊声。
        {
            role = 0,
            say = "story_801603_039"
        },
        -- 嘿！你好！
        {
            role = 30005,
            say = "story_801603_040"
        },
        -- 呃……你好？
        -- （示意噤声）
        {
            menu = {
                {
                    jump = "Story_041_A",
                    text = "story_801603_041_A_001"
                },
                {
                    jump = "Story_041_B",
                    text = "story_801603_041_B_001"
                },
            }
        },
    },
    Story_041_A = {
        -- 等等，回答的话——
        {
            role = 50002,
            say = "story_801603_041_A_002"
        },
        -- …………
        {
            role = 30005,
            say = "story_801603_041_A_003"
        },
        -- …………
        {
            role = 30005,
            say = "story_801603_041_A_004"
        },
        {
            commends = {
                {
                    role = 30005,
                    fadeOut = 0.3
                },
                {
                    role = 30004,
                    fadeIn = 0.3,
                    fadePos = "center"
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 呜嗷嗷嗷嗷嗷嗷！！！
        {
            role = 30004,
            say = "story_801603_041_A_005",
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 15
                },
                {
                    bgm = "bgm_chase",
                    time = 2
                }
            }
        },
        -- 是变形者！
        {
            role = 50002,
            say = "story_801603_041_A_006"
        },
        -- 显然我犯下了一个巨大的错误，将一个危险实体误当成了人类，而此刻它正朝我们冲来，我必须做出选择——
        {
            role = 0,
            say = "story_801603_041_A_007"
        },
        {
            jump = "Story_042"
        },
    },
    Story_041_B = {
        -- 我注意到了某些异常，那个人似乎并没有看见我们，只是在重复着完全相同的一句话，如同卡带的录音机。
        {
            role = 0,
            say = "story_801603_041_B_002"
        },
        -- （用手势示意我们从旁边绕过）
        {
            role = 1,
            say = "story_801603_041_B_003"
        },
        {
            commends = {
                {
                    role = 30005,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 50002,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- （点头）
        {
            role = 50002,
            say = "story_801603_041_B_004",
            state = "YANSU"
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 50002,
                    time = 0.5
                },
                {
                    delay = 0.8
                },
                {
                    move = "left_2",
                    role = 50002,
                    time = 0.5
                },
                {
                    delay = 0.1
                },
                {
                    soundEffect = "se_bottles_2"
                },
                {
                    role = 50002,
                    state = "JINGYA"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- ——？！
        {
            role = 50002,
            say = "story_801603_041_B_005",
            bubble = "surprise"
        },
        {
            commends = {
                {
                    role = 50002,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 30005,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- …………
        {
            role = 30005,
            say = "story_801603_041_B_006"
        },
        {
            commends = {
                {
                    role = 30005,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 3000501,
                    fadeIn = 0.3,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                },
            }
        },
        -- …………
        {
            role = 3000501,
            say = "story_801603_041_B_007"
        },
        {
            commends = {
                {
                    role = 3000501,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 30004,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 呜嗷嗷嗷嗷嗷嗷！！！
        {
            role = 30004,
            say = "story_801603_041_B_008",
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 15
                },
                {
                    bgm = "bgm_chase",
                    time = 2
                }
            }
        },
        -- 我还没想明白为何自己的脚下会突然多出来一个罐子，危险实体已然朝我们冲来，我必须做出选择——
        {
            role = 0,
            say = "story_801603_041_B_009"
        },
        {
            jump = "Story_042"
        },
    },
    Story_042 = {
        -- （迎面对抗）
        -- （拉着椿逃进附近的房间）
        {
            menu = {
                {
                    jump = "Story_042_A",
                    text = "story_801603_042_A_001",
                    lockPlotId4Anniv = 2
                },
                {
                    jump = "Story_042_B",
                    text = "story_801603_042_B_001",
                    
                },
            }
        },
    },
    Story_042_A = {
        {
            commends = {
                {
                    role = 30004,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 50002,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- %s？！你要做什么？
        {
            role = 50002,
            say = "story_801603_042_A_002",
            nameInject = true,
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    skipTo = "Story_end_2"
                },
                {
                    phoneBtnDisplay = false
                }
            }
        },
        {
            commends = {
                {
                    role = 50002,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 30004,
                    fadeIn = 0.5,
                    fadePos = "center",
                    state = "JINGYA"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 对方体格不见得比我强壮多少，如果我先发制人，也许会产生意想不到的效果，抱着这样的想法我冲了上去。
        {
            role = 0,
            say = "story_801603_042_A_003"
        },
        {
            commends = {
                {
                    role = 30004,
                    fadeOut = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    role = 3000401,
                    fadeIn = 0.3,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                },
            }
        },
        -- 呜嗷嗷嗷嗷嗷嗷嗷嗷嗷嗷嗷嗷！！！
        {
            role = 3000401,
            say = "story_801603_042_A_004",
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 我的攻击没有起到任何作用，而当我反应过来的时候——
        {
            role = 0,
            say = "story_801603_042_A_005"
        },
        -- 它扭断了我的脖子。
        {
            role = 0,
            say = "story_801603_042_A_006"
        },
        -- todo：END
        {
            jump = "Story_end_2"
        }
    },
    Story_end_2 = {
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 1.5
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    delay = 2
                },
                {
                    filter = "",
                    time = 0
                },
                {
                    scene = "cg_4th_end_2_jp",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "amb_heart_slow",
                    time = 2
                },
            }
        },
        {
            commends = {
                {
                    delay = 3,
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 3
                },
                {
                    pauseBgm = true,
                    time = 3
                },
                {
                    delay = 3
                }
            }
        }
    },
    Story_042_B = {
        {
            commends = {
                {
                    role = 30004,
                    fadeOut = 0.3
                },
                {
                    role = 50002,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 哎？手……
        {
            role = 50002,
            say = "story_801603_042_B_002",
            state = "HAIXIU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-11"
                },
                {
                    uiDisplay = true
                },
                {
                    skipTo = ""
                }
            }
        },
        -- 进房间躲起来！
        {
            role = 1,
            say = "story_801603_042_B_003"
        },
        -- 呃……嗯。
        {
            role = 50002,
            say = "story_801603_042_B_004"
        },
        {
            commends = {
                {
                    role = 50002,
                    time = 0.3,
                    move = "left_4"
                },
                {
                    role = 50002,
                    fadeOut = 0.3
                },
                {
                    delay = 0.5
                },
            }
        },
        {
            commends = {
                {
                    scene = "bg_utility_room_2",
                    transition = "black",
                    time = 2,
                    roleOut = true
                },
                {
                    delay = 2.3
                }
            }
        },
        -- 呜嗷嗷嗷嗷嗷嗷嗷！
        {
            role = 30004,
            say = "story_801603_042_B_005",
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 门外传来变形者恐怖的嚎叫声，但奇怪的是，它却似乎并没有尝试破门。
        {
            role = 0,
            say = "story_801603_042_B_006"
        },
        -- 片刻后，嚎叫声消失了，门外再无任何动静。
        {
            role = 0,
            say = "story_801603_042_B_007",
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                }
            }
        },
        {
            commends = {
                {
                    role = 50002,
                    fadeIn = 0.5,
                    fadePos = "center",
                    state = "HAIXIU"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- …………
        {
            role = 50002,
            say = "story_801603_042_B_008",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-6"
                }
            }
        },
        -- 它已经离开了……那个，手……
        {
            role = 50002,
            say = "story_801603_042_B_009"
        },
        -- 抱歉！
        -- （松手）
        {
            menu = {
                {
                    jump = "story_042_B_012",
                    text = "story_801603_042_B_010"
                },
                {
                    jump = "story_042_B_012",
                    text = "story_801603_042_B_011"
                },
            }
        },
    },
    story_042_B_012 = {
        -- …………
        {
            role = 50002,
            say = "story_801603_042_B_012",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-5"
                }
            }
        },
        -- 我们出去吧。
        {
            role = 50002,
            say = "story_801603_042_B_013"
        },
        {
            jump = "Story_043"
        },
    },
    Story_043 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 50002
                },
                {
                    scene = "bg_underground_parking",
                    transition = "black",
                    time = 2,
                    roleOut = true
                },
                {
                    delay = 2.3
                },
                {
                    role = 50002,
                    fadeIn = 0.5,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    bgm = "amb_underground_parking",
                    time = 2
                },
                {
                    delay = 0.7
                },
            }
        },
        -- …………
        {
            role = 50002,
            say = "story_801603_043"
        },
        -- 从刚刚开始，少女就用奇怪的眼神看着我，又始终一言不发。
        {
            role = 0,
            say = "story_801603_044"
        },
        -- 刚刚情况紧急……
        -- 虽然是我的错……
        {
            menu = {
                {
                    jump = "Story_046",
                    text = "story_801603_045_001"
                },
                {
                    jump = "Story_046",
                    text = "story_801603_045_002"
                },
            }
        },
    },
    Story_046 = {
        -- 不用解释，我没有怪你的意思，刚刚只是一场意外。
        {
            role = 50002,
            say = "story_801603_046",
            state = "normal"
        },
        -- 我只是在想，你的手好大，而且……好暖和。
        {
            role = 50002,
            say = "story_801603_047",
            state = "HAIXIU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "4001"
                },
                {
                    action = "shake",
                    role = 10057,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 暖和？
        -- 是……是吗？
        {
            menu = {
                {
                    jump = "Story_049",
                    text = "story_801603_048_001"
                },
                {
                    jump = "Story_049",
                    text = "story_801603_048_002"
                },
            }
        },
    },
    Story_049 = {
        -- 不，没、没什么。
        {
            role = 50002,
            say = "story_801603_049",
            state = "HAIXIU",
            commends = {
                {
                    roleVoice = "storyVoice_10057_15",
                    role = 10057
                }
            }
        },
        -- 我们还是继续寻找那个轮子吧。
        {
            role = 50002,
            say = "story_801603_050",
            state = "HAIXIU"
        },
        -- 是车吧？
        -- 是带轮子的某种物品吧？
        {
            menu = {
                {
                    jump = "Story_052",
                    text = "story_801603_051_001"
                },
                {
                    jump = "Story_052",
                    text = "story_801603_051_002"
                },
            }
        },
    },
    Story_052 = {
        -- 诶？
        {
            role = 50002,
            say = "story_801603_052",
            state = "JINGYA",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "storyVoice_10057_2"
                }
            }
        },
        -- 啊……是，带轮子的、被放在错误位置上的东西。
        {
            role = 50002,
            say = "story_801603_053",
            state = "WUNAI"
        },
        -- 咦？那个……算吗？
        {
            role = 50002,
            say = "story_801603_054",
            state = "JINGYA",
            commends = {
                {
                    role = 10057,
                    roleVoice=  "event-3"
                }
            }
        },
        {
            commends = {
                {
                    scene = "cg_801603_001",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 2
                }
            }
        },
        -- 一个商场购物车，不知为何被放置在了一辆家用汽车的顶上。
        {
            role = 0,
            say = "story_801603_055"
        },
        -- 看起来让人不禁担心它会滑下来，但伸手触碰后，却发现粘黏得极为牢固。
        {
            role = 0,
            say = "story_801603_056"
        },
        {
            commends = {
                {
                    scene = "bg_underground_parking",
                    transition = "blur",
                    time = 1.5,
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 50002,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 似乎满足要求
        -- 要试一下吗？
        {
            menu = {
                {
                    jump = "Story_058",
                    text = "story_801603_057_001"
                },
                {
                    jump = "Story_058",
                    text = "story_801603_057_002"
                },
            }
        },
    },
    Story_058 = {
        -- 可是……该怎么做？要坐进汽车里吗？
        {
            role = 50002,
            say = "story_801603_058",
            state = "YANSU",
            commends = {
                {
                    role = 10057,
                    roleVoice = "storyVoice_10057_12"
                }
            }
        },
        -- 按照字面意思
        -- 应该是坐进购物车里
        {
            menu = {
                {
                    jump = "Story_060",
                    text = "story_801603_059_001"
                },
                {
                    jump = "Story_060",
                    text = "story_801603_059_002"
                },
            }
        },
    },
    Story_060 = {
        -- …………
        -- …………
        {
            role = 50002,
            say = "story_801603_060",
            state = "WUNAI"
        },
        -- 我觉得我们应该再找找看还有没有其他可能性。
        {
            role = 50002,
            say = "story_801603_061",
            state = "HAIXIU"
        },
        {
            menu = {
                {
                    jump = "Story_063",
                    text = "story_801603_062_001"
                },
                {
                    jump = "Story_063",
                    text = "story_801603_062_002"
                },
            }
        },
    },
    Story_063 = {

        -- 总之……不行。
        {
            role = 50002,
            say = "story_801603_063",
            commends = {
                {
                    role = 10057,
                    roleVoice = "4001"
                }
            }
        },
        {
            commends = {
                {
                    role = 50002,
                    time = 0.7,
                    move = "left_4"
                },
                {
                    role = 50002,
                    fadeOut = 0.7
                },
                {
                    delay = 1.0
                },
                {
                    scene = "bg_black",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 2
                },
            }
        },
        -- 别无他法，我们只好在附近又找了一会儿，确实发现了一些其他满足条件的物品，比如说……
        {
            role = 0,
            say = "story_801603_064"
        },
        -- 倒着被固定在天花板上的自行车、嵌在墙壁里的玩具车、以极快速度在墙上飞驰的滑板车……
        {
            role = 0,
            say = "story_801603_065"
        },
        {
            commends = {
                {
                    scene = "bg_underground_parking",
                    transition = "blur",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 2
                },
                {
                    role = 50002,
                    fadeIn = 0,
                    fadePos = "right_4",
                    state = "WUNAI"

                },
                {
                    role = 50002,
                    time = 1,
                    move = "center"
                },
                {
                    delay = 1.3
                },
            }
        },
        -- …………
        -- …………
        {
            role = 50002,
            say = "story_801603_066"
        },
        -- 还要再找下去吗？
        -- 刚刚的购物车……
        {
            menu = {
                {
                    jump = "Story_068",
                    text = "story_801603_067_001"
                },
                {
                    jump = "Story_068",
                    text = "story_801603_067_002"
                },
            }
        },
    },
    Story_068 = {
        -- 抱歉，是我任性了。再这样下去不知道还会耽搁多久，不能让你一直陪着我浪费时间。
        {
            role = 50002,
            say = "story_801603_068",
            state = "WUNAI"
        },
        -- 回去吧，刚刚的购物车那里。
        {
            role = 50002,
            say = "story_801603_069"
        },
        -- 于是，我们又再度返回了购物车前。
        {
            role = 0,
            say = "story_801603_070"
        },
        {
            commends = {
                {
                    scene = "cg_801603_001",
                    transition = "black",
                    time = 1.5,
                    roleOut = true
                },
                {
                    delay = 2
                }
            }
        },
        -- 虽然已经确认购物车被粘黏得很牢靠，但仍不免让人担心它会忽然从车顶滑落下来。
        {
            role = 0,
            say = "story_801603_071"
        },
        -- 你先吧
        -- 我扶着购物车
        {
            menu = {
                {
                    jump = "Story_073",
                    text = "story_801603_072_001"
                },
                {
                    jump = "Story_073",
                    text = "story_801603_072_002"
                },
            }
        },
    },
    Story_073 = {
        -- 好……
        {
            role = 50002,
            say = "story_801603_073",
            commends = {
                {
                    role = 10057,
                    roleVoice = "event-6"
                }
            }
        },
        {
            commends = {
                {
                    filter = "bg_black",
                    time = 0.5,
                    layer=  "forward"
                },
                {
                    delay = 0.5
                },
                {
                    scene = "cg_801603_002",
                    time = 0,
                    roleOut = true
                },
                {
                    delay = 0.2
                },
                {
                    filter = "",
                    time = 0.5,
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 少女聚拢裙摆，眼睛躲避着我的目光，扶着购物车边缘，用力撑起身体，坐了进去——
        {
            role = 0,
            say = "story_801603_074"
        },
        {
            commends = {
                {
                    scene = "cg_801603_003",
                    transition = "blur",
                    time = 0.1,
                    roleOut = true
                },
                {
                    delay = 0.2
                }
            }
        },
        -- 呀啊！别看！
        {
            role = 50002,
            say = "story_801603_075",
            commends = {
                {
                    role = 10057,
                    roleVoice = "7020"
                }
            }
        },
        -- 尽管她已经十分小心，购物车窄小的空间还是令她失去平衡，以蜷缩着的姿势颇为狼狈地陷了进去。
        {
            role = 0,
            say = "story_801603_076"
        },
        -- 穿着学校制服、戴着风纪委员的她，此刻看起来颇为羞窘，但却什么也做不到，只能抬手遮住自己的脸。
        {
            role = 0,
            say = "story_801603_077"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    scene = "cg_801603_001",
                    transition = "blur",
                    time = 0.1,
                    roleOut = true
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 眨眼之间，她消失了，在我面前只剩下一个空荡荡的购物车，想必她已成功进行了切出。
        {
            role = 0,
            say = "story_801603_078"
        },
        -- （尝试以同样的方法坐进购物车）
        {
            menu = {
                {
                    jump = "Story_080",
                    text = "story_801603_079"
                },
            }
        },
    },
    Story_080 = {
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
        },
    },
    Story_SkipTo = {
        {
            commends = {
                {
                    uiDisplay = false
                },
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 1.5
                },
                {
                    filter = "bg_black",
                    time = 1.5,
                    layer = "forward"
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1.5
                },
                {
                    scene = "bg_underground_parking",
                    transition = "blur",
                    time = 0
                },
                {
                    fadeIn = 0,
                    fadePos = "center",
                    role = 30004
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    bgm = "bgm_chase",
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            jump = "Story_042"
        }
    }
}
