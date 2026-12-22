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
    title = "story_800121_title",
    desc = "story_800121_desc",
    chapter_id = "800121",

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
        -- 在这无月的夜晚，就连群星也为我闪烁。
        {
            role = 10009,
            say = "story_800121_001",
            -- state = "sad",
            sayRoleName = "story_role_name_2",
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
        -- 唯有这密不透风的城堡，才可将罪恶的美貌囚困。
        {
            role = 10009,
            say = "story_800121_002",
            -- state = "sad",
            sayRoleName = "story_role_name_2"
        },
        -- 为何，为何……命运要使我承受这诅咒？
        {
            role = 10009,
            say = "story_800121_003",
            -- state = "sad",
            sayRoleName = "story_role_name_2"
        },
        -- 选项：诅咒？
        {
            menu = {
                {
                    text = "story_800121_004",
                    jump = "Story_005"
                }
            }
        }
    },
    Story_005 = {
        -- ……咦？竟有人能闯入这秘密的城堡？
        {
            role = 10009,
            say = "story_800121_005",
            -- state = "amazed",
            sayRoleName = "story_role_name_2",
            commends = {
                {
                    action = "shake",
                    role = 10009,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 就连这唯一的静谧，也要被纷扰所打破了吗？
        {
            role = 10009,
            say = "story_800121_006",
            -- state = "sad",
            sayRoleName = "story_role_name_2"
        },
        -- 选项：你在说什么？
        {
            menu = {
                {
                    text = "story_800121_007",
                    jump = "Story_008"
                }
            }
        }
    },
    Story_008 = {
        -- 这个反应……难道你并未被我的美貌所迷惑？
        {
            role = 10009,
            say = "story_800121_008",
            -- state = "amazed",
            sayRoleName = "story_role_name_2"
        },
        -- 不，这不可能，以前从未有过例外。
        {
            role = 10009,
            say = "story_800121_009",
            -- state = "normal",
            sayRoleName = "story_role_name_2"
        },
        -- 虽然不知道你是在伪装，亦或是逞强……
        {
            role = 10009,
            say = "story_800121_010",
            -- state = "sad",
            sayRoleName = "story_role_name_2"
        },
        -- 绝对——不要靠近我！！
        {
            role = 10009,
            say = "story_800121_011",
            -- state = "conscientious",
            sayRoleName = "story_role_name_2",
            commends = {
                {
                    action = "shake",
                    role = 10009,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 话音落下的瞬间，她转身逃走了。
        {
            role = 0,
            say = "story_800121_012",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10009,

                }
            }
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