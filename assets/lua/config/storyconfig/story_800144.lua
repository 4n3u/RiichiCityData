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
    title = "story_800144_title",
    desc = "story_800144_desc",
    chapter_id = "800144",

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
        -- 我已经忘记了糖果的味道。
        {
            role = 10022,
            say = "story_800144_001",
            state = "normal",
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
        -- 在初识世界后不久，我便因先天魔力充盈，被大魔法师纳入魔法塔，成为他的门徒。
        {
            role = 10022,
            say = "story_800144_002",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 魔法塔内是一个巨大的异次元空间，其中山川纵横、四季变幻。
        {
            role = 10022,
            say = "story_800144_003",
            state = "smile",
            sayRoleName = "story_role_name_800104"
        },
        -- 在塔中潜修的那段时期，至今我还时时记得。
        {
            role = 10022,
            say = "story_800144_004",
            state = "smile",
            sayRoleName = "story_role_name_800104"
        },
        -- 在我十四岁时，大魔法师去世，我继承了他的魔法塔和职能，
        {
            role = 10022,
            say = "story_800144_005",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 开始为各国培养具备潜力的魔法师，主持祭神的典礼、仪式。
        {
            role = 10022,
            say = "story_800144_006",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 在世人眼中，我既是大魔法师，又是神的使者，因此我必须像我的老师那般成熟、威严。
        {
            role = 10022,
            say = "story_800144_007",
            state = "however",
            sayRoleName = "story_role_name_800104"
        },
        -- 平静的时光就像飞雁的羽毛，看似缓慢，却转瞬坠地——
        {
            role = 10022,
            say = "story_800144_008",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 在我十七岁时，神谕显示，万年前的灭世魔兽即将穿越位面，再度降临大地。
        {
            role = 10022,
            say = "story_800144_009",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 而我，成为了被神明选中的“位面之钥”。
        {
            role = 10022,
            say = "story_800144_010",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 所谓“钥”，乃“锁”之掌管者。
        {
            role = 10022,
            say = "story_800144_011",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 以我之“命运”作为施术的献礼，而制造出的这座“永恒冻结魔境”，
        {
            role = 10022,
            say = "story_800144_012",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 将我与灭世魔兽的“时间”，一同冻结于此。
        {
            role = 10022,
            say = "story_800144_013",
            state = "however",
            sayRoleName = "story_role_name_800104"
        },
        -- 借助这样的方法，世界得以不被魔兽毁灭。
        {
            role = 10022,
            say = "story_800144_014",
            state = "however",
            sayRoleName = "story_role_name_800104"
        },
        -- 选项：这里并非是你成为魔女后才形成的？
        {
            menu = {
                {
                    text = "story_800144_015",
                    jump = "Story_016"
                }
            }
        }
    },
    Story_016 = {
        -- 我从未说过自己是魔女。
        {
            role = 10022,
            say = "story_800144_016",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 从我体内逸散而出的魔力，在永恒冻结魔境中不断积聚，造成了暂时性的空间错位。
        {
            role = 10022,
            say = "story_800144_017",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 因此，我、灭世魔兽才会连同这处空间一起，位移到你所在的这个世界。
        {
            role = 10022,
            say = "story_800144_018",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 选项:等等……灭世魔兽？！
        {
            menu = {
                {
                    text = "story_800144_019",
                    jump = "Story_020"
                }
            }
        }
    },
    Story_020 = {
        -- 是的，它就在附近。
        {
            role = 10022,
            say = "story_800144_020",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 我与它共享这个空间，你与我的所有交谈，它都一清二楚，并且……同我一般兴趣斐然。
        {
            role = 10022,
            say = "story_800144_021",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 还记得吗，我是位面之钥，魔境是否能够继续维持，全凭我的一己之见。
        {
            role = 10022,
            say = "story_800144_022",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 原本，在积聚于此的魔力从空间裂隙中消散后，一切都会恢复原状。
        {
            role = 10022,
            say = "story_800144_023",
            state = "normal",
            sayRoleName = "story_role_name_800104"
        },
        -- 倘若我因听了你对外界的讲述，再也无法忍耐此处永恒的孤独，
        {
            role = 10022,
            say = "story_800144_024",
            state = "however",
            sayRoleName = "story_role_name_800104"
        },
        -- 在冲动的驱使下，结束了对魔境的维持，导致灭世魔兽在你的世界中降临——
        {
            role = 10022,
            say = "story_800144_025",
            state = "however",
            sayRoleName = "story_role_name_800104"
        },
        -- 你该如何是好呢？
        {
            role = 10022,
            say = "story_800144_026",
            state = "however",
            sayRoleName = "story_role_name_800104"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadePos = 0.3,
                    role = 10007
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
    },
}