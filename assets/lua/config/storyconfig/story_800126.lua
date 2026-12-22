return {
    -- 场景：万圣节活动主场景
    -- 角色：10009：夏海真凛：role_name_10009

    -- 使用到的其他名称：
    -- story_role_name_800102:魅惑魔女
    -- story_role_name_800107：魅惑魔女？
    -- story_role_name_2：夏海真凛？

    -- normal：待机
    -- doubt：疑惑
    -- smile：微笑
    -- conscientious：认真
    -- amazed：惊讶
    -- however：无奈
    -- angry：生气
    -- shy：害羞
    -- sad：悲伤
    title = "story_800126_title",
    desc = "story_800126_desc",
    chapter_id = "800126",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        -- 夏海万圣
        [10009] = {
            role_id = 10009,
            name = "role_name_10009",
            skin_id = 1000902,
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -100, y = -60}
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
                    role = 10009,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 你来啦，我等你好久了！
        {
            role = 10009,
            say = "story_800126_001",
            -- state = "smile",
            sayRoleName = "story_role_name_800107",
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
        -- 那个，关于恋爱，我还有一些想要了解的地方……
        {
            role = 10009,
            say = "story_800126_002",
            -- state = "shy",
            sayRoleName = "story_role_name_800107"
        },
        -- 除了亲吻，应该还有一些别的事可以做？
        {
            role = 10009,
            say = "story_800126_003",
            -- state = "shy",
            sayRoleName = "story_role_name_800107"
        },
        -- 比如说……
        {
            role = 10009,
            say = "story_800126_004",
            -- state = "smile",
            sayRoleName = "story_role_name_800107"
        },
        -- 她用指尖轻触你的胸口，湿润的眼眸中闪过一丝狡黠的光芒。
        {
            role = 0,
            say = "story_800126_005",
        },
        -- 选项：你不是魔女吧？
        {
            menu = {
                {
                    text = "story_800126_006",
                    jump = "Story_007"
                }
            }
        }
    },
    Story_007 = {
        -- ……………………
        {
            role = 10009,
            say = "story_800126_007",
            -- state = "amazed",
            sayRoleName = "story_role_name_800107"
        },
        -- 嘻嘻嘻，被队长发现啦？
        {
            role = 10009,
            say = "story_800126_008",
            sayRoleName = "role_name_10009"
            -- state = "smile"
        },
        -- 她笑着收回了手指，似乎很享受这样的捉弄。
        {
            role = 0,
            say = "story_800126_009"
        },
        -- 已经离开了哦，那个可怜的女人。
        {
            role = 10009,
            say = "story_800126_010",
            sayRoleName = "role_name_10009"
            -- state = "smile"
        },
        -- 呵呵呵，祸国的美貌，令人嫉妒的诅咒。
        {
            role = 10009,
            say = "story_800126_011",
            sayRoleName = "role_name_10009"
            -- state = "smile"
        },
        -- 拥有举世无双的财富，却不具备掌控财富的力量……
        {
            role = 10009,
            say = "story_800126_012",
            sayRoleName = "role_name_10009"
            -- state = "smile"
        },
        -- 会沦落到那样的结局，其实是命运所给的这份礼物早已标注好的价格呢。
        {
            role = 10009,
            say = "story_800126_013",
            sayRoleName = "role_name_10009"
            -- state = "smile"
        },
        -- 如果从一开始，她就能认识到这份沉重的代价，或许……
        {
            role = 10009,
            say = "story_800126_014",
            sayRoleName = "role_name_10009"
            -- state = "normal"
        },
        -- 她的人生，就会变得有所不同了吧。
        {
            role = 10009,
            say = "story_800126_015",
            sayRoleName = "role_name_10009"
            -- state = "normal"
        },
        -- 真凜的目光似乎透过这片空间，看往了别处，话语似叹息，又似某种警戒。
        {
            role = 0,
            say = "story_800126_016",
        },
        -- 幸运的是，魅惑魔女的危机被顺利解决，祝愿她的灵魂能从此获得安宁。
        {
            role = 0,
            say = "story_800126_017",
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadePos = 0.3,
                    role = 10009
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