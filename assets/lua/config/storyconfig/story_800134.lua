return {
    -- 场景：万圣节活动主场景
    -- 角色：10007：五月女百合香：role_name_10007

    -- 使用到的其他名称：
    -- story_role_name_800103:狂热魔女
    -- story_role_name_800108：狂热魔女？
    -- story_role_name_3：五月女百合香？

    -- normal：待机
    -- doubt：疑惑
    -- smile：微笑
    -- conscientious：认真
    -- amazed：惊讶
    -- however：无奈
    -- angry：生气
    -- shy：害羞
    -- sad：悲伤
    title = "story_800134_title",
    desc = "story_800134_desc",
    chapter_id = "800134",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        -- 百合香万圣
        [10007] = {
            role_id = 10007,
            skin_id = 1000703,
            name = "role_name_10007",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -100, y = -55}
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
                    role = 10007,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 无法领略舞蹈的魅力的人生，会过得非常痛苦的哦！
        {
            role = 10007,
            say = "story_800134_001",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800103",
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
        -- 曾经，我遇见过那样的一群人，他们住在一个被称为“贫民窟”的地方。
        {
            role = 10007,
            say = "story_800134_002",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800103"
        },
        -- 从那里经过的时候，我看见了他们的眼睛——
        {
            role = 10007,
            say = "story_800134_003",
            -- state = "sad",
            sayRoleName = "story_role_name_800103"
        },
        -- 灰暗，浑浊，毫无生机。
        {
            role = 10007,
            say = "story_800134_004",
            -- state = "sad",
            sayRoleName = "story_role_name_800103"
        },
        -- 我想，如果我为他们跳一支舞，他们是不是就能变得快乐起来了呢？
        {
            role = 10007,
            say = "story_800134_005",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 可惜并没有呢，在他们脑海中，并不存在欣赏舞蹈之美的方法。
        {
            role = 10007,
            say = "story_800134_006",
            -- state = "however",
            sayRoleName = "story_role_name_800103"
        },
        -- 那样实在是太可怜了，我无法放任不管……
        {
            role = 10007,
            say = "story_800134_007",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800103"
        },
        -- 于是，我决定举办“黎明前舞会”，我要教会他们关于舞蹈的一切！
        {
            role = 10007,
            say = "story_800134_008",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800103"
        },
        -- 每天晚上，我都派人去邀请他们中的一部分来参加舞会，由我亲自教导他们跳舞。
        {
            role = 10007,
            say = "story_800134_009",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 为了提高效率，我从书上学会了能使人随着音乐自动起舞的魔法。
        {
            role = 10007,
            say = "story_800134_010",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 效果非常好哦，大家很快就跳得有模有样了！欢乐的笑容也终于展露在了大家的脸上！
        {
            role = 10007,
            say = "story_800134_011",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 就这么持续了好几个月，虽然有些累，但那却是一段十分开心的时光。
        {
            role = 10007,
            say = "story_800134_012",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 所以，即便后来被坏人憎恨，使我喝下剧毒的红酒而死，我也并不后悔。
        {
            role = 10007,
            say = "story_800134_013",
            -- state = "smile",
            sayRoleName = "story_role_name_800103",
        },
        -- 选项：剧毒的红酒？
        {
            menu = {
                {
                    text = "story_800134_014",
                    jump = "Story_015"
                }
            }
        }
    },
    Story_015 = {
        -- ……贫民窟的孩子想要感谢我，将一瓶红酒赠与了我。
        {
            role = 10007,
            say = "story_800134_015",
            -- state = "sad",
            sayRoleName = "story_role_name_800103"
        },
        -- 那瓶红酒里，含有世界上最毒的毒药……
        {
            role = 10007,
            say = "story_800134_016",
            -- state = "sad",
            sayRoleName = "story_role_name_800103"
        },
        -- 我明白，在这个世界上，并不是谁都希望他人也能获得相同的幸福。
        {
            role = 10007,
            say = "story_800134_017",
            -- state = "however",
            sayRoleName = "story_role_name_800103"
        },
        -- 一定是某些坏心眼的人，利用了那个一心只想感谢我的孩子的好意，真是可恶！
        {
            role = 10007,
            say = "story_800134_018",
            -- state = "angry",
            sayRoleName = "story_role_name_800103"
        },
        -- 呼…………
        {
            role = 10007,
            say = "story_800134_019",
            -- state = "however",
            sayRoleName = "story_role_name_800103"
        },
        -- 不过还好，感谢上帝，我现在拥有了在另一个世界继续传播舞蹈之美的机会。
        {
            role = 10007,
            say = "story_800134_020",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
        },
        -- 这一次，我一定要让所有人都获得幸福！
        {
            role = 10007,
            say = "story_800134_021",
            -- state = "smile",
            sayRoleName = "story_role_name_800103"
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
    }
}