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
    title = "story_800124_title",
    desc = "story_800124_desc",
    chapter_id = "800124",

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
        -- 我曾经灭亡过一个国家。
        {
            role = 10009,
            say = "story_800124_001",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800102",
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
        -- 数万人因我而死，国王的头颅被悬吊在城墙上。
        {
            role = 10009,
            say = "story_800124_002",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800102"
        },
        -- ——他在临死前，还希望能带着我逃出生天。
        {
            role = 10009,
            say = "story_800124_003",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800102"
        },
        -- 而更多的人，那些死去的士兵，家庭遭受毁灭的妇女和孩童……
        {
            role = 10009,
            say = "story_800124_004",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800102"
        },
        -- 他们连自己的国家为何而战都不知道，他们连自己想要守护的东西都守护不了……
        {
            role = 10009,
            say = "story_800124_005",
            -- state = "sad",
            sayRoleName = "story_role_name_800102"
        },
        -- 却想要守护我——一个无意中闯入某个庆典……
        {
            role = 10009,
            say = "story_800124_006",
            -- state = "sad",
            sayRoleName = "story_role_name_800102"
        },
        -- 却因此被国王选中，成为了王后的乡下女人。
        {
            role = 10009,
            say = "story_800124_007",
            -- state = "sad",
            sayRoleName = "story_role_name_800102"
        },
        -- 如果我不曾因好奇而去那个庆典，如果我能够好好戴着母亲给我的面罩……
        {
            role = 10009,
            say = "story_800124_008",
            -- state = "however",
            sayRoleName = "story_role_name_800102"
        },
        -- 如果我能早点下定决心，将自己毁容……或许这一切都不会发生。
        {
            role = 10009,
            say = "story_800124_009",
            -- state = "sad",
            sayRoleName = "story_role_name_800102"
        },
        -- 选项：究竟发生了什么？
        {
            menu = {
                {
                    text = "story_800124_010",
                    jump = "Story_011"
                }
            }
        }
    },
    Story_011 = {
        -- 在那次庆典上，不仅有国王，还有另外两个国家的王子和公主。
        {
            role = 10009,
            say = "story_800124_011",
            -- state = "however",
            sayRoleName = "story_role_name_800102"
        },
        -- 在那以后不久，他们都派出了使者来向我求婚。
        {
            role = 10009,
            say = "story_800124_012",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800102"
        },
        -- 国王大怒，下令将他们驱逐，在那以后不久，三个国家间的战争爆发了。
        {
            role = 10009,
            say = "story_800124_013",
            -- state = "conscientious",
            sayRoleName = "story_role_name_800102"
        },
        -- 我所在的国家因此而灭亡，另外两个国家也反目成仇……
        {
            role = 10009,
            say = "story_800124_014",
            -- state = "sad",
            sayRoleName = "story_role_name_800102"
        },
        -- 渐渐地，我明白了，这是一个诅咒，来自神明的诅咒。
        {
            role = 10009,
            say = "story_800124_015",
            -- state = "however",
            sayRoleName = "story_role_name_800102"
        },
        -- 如同神谕所言，我的降生就是为了给这片大地带来战争与苦难，既然如此……
        {
            role = 10009,
            say = "story_800124_016",
            -- state = "normal",
            sayRoleName = "story_role_name_800102"
        },
        -- 我消失了的话，一切就都会结束了吧？
        {
            role = 10009,
            say = "story_800124_017",
            -- state = "smile",
            sayRoleName = "story_role_name_800102"
        },
        -- 第一次，我尝试饮鸩自尽，却被以几十名少女的血液为代价，靠换血疗法救活。
        {
            role = 10009,
            say = "story_800124_018",
            -- state = "smile",
            sayRoleName = "story_role_name_800102"
        },
        -- 第二次，我染上了瘟疫，浑身迸射脓血而死，却被黑巫师以禁忌的死灵术复生。
        {
            role = 10009,
            say = "story_800124_019",
            -- state = "smile",
            sayRoleName = "story_role_name_800102"
        },
        -- 第三次，我终于成功了——我自火山口一跃而下，投入赤红的岩浆中……
        {
            role = 10009,
            say = "story_800124_020",
            -- state = "smile",
            sayRoleName = "story_role_name_800102"
        },
        -- 没有人能再取回我的身体，一切都被焚烧殆尽，诅咒的轮回……终于得以结束了。
        {
            role = 10009,
            say = "story_800124_021",
            -- state = "smile",
            sayRoleName = "story_role_name_800102"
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