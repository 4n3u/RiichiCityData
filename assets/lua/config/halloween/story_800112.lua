return {
    -- 场景：万圣节活动主场景
    -- 角色：10021：小仓奏：role_name_10021

    -- 使用到的其他名称：
    -- story_role_name_800101:虚荣魔女
    -- story_role_name_1：小仓奏？

    -- normal：待机
    -- smile：微笑
    -- however：无奈
    -- angry：生气

    title = "story_800112_title",
    desc = "story_800112_desc",
    chapter_id = "800112",

    -- 剧情开始
    StoryStart = {
        -- 什么？！！那个小鬼头竟然说我“虚荣”？！
        {
            role = 10021,
            say = "story_800112_001",
            state = "angry",
            sayRoleName = "story_role_name_800101",
            commends = {
                {
                    fadeIn = true,
                    role = 10021
                },
                {
                    move = true,
                    role = 10021,
                    to = "center"
                },
                {
                    shake = true,
                    role = 10021,
                    count = 3
                },
                {
                    scene = "bg_halloween"
                },
                {
                    resumeBgm = true
                }
            }
        },
        -- 是“虚荣魔女”。
        {
            menu = true,
            items = {
                {
                    text = "story_800112_002",
                    jump = "Story_003"
                }
            }
        }
    },
    Story_003 = {
        -- 有什么区别啦？都是一个意思！
        {
            role = 10021,
            say = "story_800112_003",
            state = "angry",
            sayRoleName = "story_role_name_800101",
            commends = {
                {
                    cameraShake = true,
                    count = 2
                }
            }
        },
        -- 我才不想要那样的称呼！人家可是从星辰之海降临于此的小天使奏炭！
        {
            role = 10021,
            say = "story_800112_004",
            state = "angry",
            sayRoleName = "story_role_name_800101"
        },
        -- 听好了哦，助手，人是社会性生物，追求关注乃生存的本能！
        {
            role = 10021,
            say = "story_800112_005",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 我们只有依靠他人才能确证自身的存在，无人关注即意味着存在感的缺失……
        {
            role = 10021,
            say = "story_800112_006",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 就会变成如同空气一样的东西，被遗忘、被忽视、被抹除……
        {
            role = 10021,
            say = "story_800112_007",
            state = "however",
            sayRoleName = "story_role_name_800101"
        },
        -- 最终就会消失不见！彻底丧失生存权！！
        {
            role = 10021,
            say = "story_800112_008",
            state = "angry",
            sayRoleName = "story_role_name_800101"
        },
        -- 因此，只是渴求关注就被说成是虚荣什么的，只是资源富裕者的傲慢而已！
        {
            role = 10021,
            say = "story_800112_009",
            state = "angry",
            sayRoleName = "story_role_name_800101"
        },
        -- 助手，你可不许带有那样的想法哦！
        {
            role = 10021,
            say = "story_800112_010",
            state = "angry",
            sayRoleName = "story_role_name_800101"
        },
        {
            menu = true,
            items = {
                {
                    text = "story_800112_011",
                    jump = "Story_012"
                }
            }
        }
    },
    Story_012 = {
        -- 那么从现在起，我们就要为争夺自己的生存权而努力了！
        {
            role = 10021,
            say = "story_800112_012",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
        -- 先从一个小目标开始，让我们的博客获得一百万粉丝吧！
        {
            role = 10021,
            say = "story_800112_013",
            state = "smile",
            sayRoleName = "story_role_name_800101"
        },
    }
}