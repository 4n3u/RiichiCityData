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

    title = "story_800111_title",
    desc = "story_800111_desc",
    chapter_id = "800111",

    -- 剧情开始
    StoryStart = {
        -- 小仓奏？：于星辰闪耀的不眠之夜，在数据的彼端倾听罪恶的祷告，
        -- 小仓奏出现
        {
            role = 10021,
            say = "story_800111_001",
            state = "smile",
            sayRoleName = "story_role_name_1",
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
                    scene = "bg_halloween"
                },
                {
                    resumeBgm = true
                }
            }
        },
        -- 为孤独的灵魂带来救赎，温柔可爱的小天使，大家的奏炭——
        {
            role = 10021,
            say = "story_800111_002",
            state = "smile",
            sayRoleName = "story_role_name_1"
        },
        -- 在这个陌生的世界降临啦！
        {
            role = 10021,
            say = "story_800111_003",
            state = "smile",
            sayRoleName = "story_role_name_1"
        },
        -- 选项：这是在做什么？
        {
            menu = true,
            items = {
                {
                    text = "story_800111_004",
                    jump = "Story_005"
                }
            }
        }
    },
    Story_005 = {
        -- 咦？粉丝闯入直播间的意外状况出现了！！
        {
            role = 10021,
            say = "story_800111_005",
            state = "however",
            sayRoleName = "story_role_name_1",
            commends = {
                {
                    shake = true,
                    role = 10021,
                    count = 2
                }
            }
        },
        -- 虽然理解你想见到我的心情，但是直接闯入直播间可是不行的呢！
        {
            role = 10021,
            say = "story_800111_006",
            state = "however",
            sayRoleName = "story_role_name_1"
        },
        -- 所谓虚拟偶像，是必须恪守赛博世界的规则……
        {
            role = 10021,
            say = "story_800111_007",
            state = "however",
            sayRoleName = "story_role_name_1"
        },
        -- 藏身于电子数据海之后，用遥不可及的完美与可爱……
        {
            role = 10021,
            say = "story_800111_008",
            state = "however",
            sayRoleName = "story_role_name_1"
        },
        -- 为所有粉丝——平等创造梦想与爱的艺术品啊！
        {
            role = 10021,
            say = "story_800111_009",
            state = "smile",
            sayRoleName = "story_role_name_1"
        },
        -- 不过，既然是奏炭来到这个世界后的第一位粉丝……
        {
            role = 10021,
            say = "story_800111_010",
            state = "smile",
            sayRoleName = "story_role_name_1"
        },
        -- 就特例给予你小天使奏炭的特殊恩惠，允许你成为我的贴身助手好啦！
        {
            role = 10021,
            say = "story_800111_011",
            state = "smile",
            sayRoleName = "story_role_name_1"
        },
        -- 选项：又是“助手”？
        {
            menu = true,
            items = {
                {
                    text = "story_800111_012",
                    jump = "Story_013"
                }
            }
        }
    },
    Story_013 = {
        -- 那么，就让我们以亿万关注和流量为目标，向着星之海的彼岸共同努力吧，助手！
        {
            role = 10021,
            say = "story_800111_013",
            state = "smile",
            sayRoleName = "story_role_name_1"
        },
    }
}