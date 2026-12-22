return {
    -- 场景：万圣节活动主场景
    -- 角色：10002：三宅环奈：role_name_10002

    -- 使用到的其他名称：
    -- story_role_name_800105:记录魔女
    -- story_role_name_800110：记录魔女？
    -- story_role_name_5：三宅环奈？

    -- normal：待机
    -- smile：微笑
    -- however：无奈
    -- angry：生气
    -- shy：害羞
    title = "story_800154_title",
    desc = "story_800154_desc",
    chapter_id = "800154",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        -- 三宅-万圣
        [10002] = {
            role_id = 10002,
            skin_id = 1000206,
            name = "role_name_10002",
            sex = 1,
            scale = {x = 0.93,y = 0.93},
            offset = {x = -120, y = -100}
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
                    role = 10002,
                    fadePos = "center",
                    state = "however",
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 咦，想了解我？
        {
            role = 10002,
            say = "story_800154_001",
            state = "however",
            sayRoleName = "story_role_name_800105",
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
        -- 助手是把我也当做攻略的对象了吗？虽然我并不介意啦，不过……
        {
            role = 10002,
            say = "story_800154_002",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 我没有什么特别的事情可以告诉你哦。
        {
            role = 10002,
            say = "story_800154_003",
            state = "normal",
            sayRoleName = "story_role_name_800105"
        },
        -- 选项：哎？
        {
            menu = {
                {
                    text = "story_800154_004",
                    jump = "Story_005"
                }
            }
        }
    },
    Story_005 = {
        -- 因为我的人生很短暂嘛，还没来得及经历什么就已经结束啦。
        {
            role = 10002,
            say = "story_800154_005",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 由于先天体弱多病，在成为阿克夏的记录者以前，我几乎没有出过家门。
        {
            role = 10002,
            say = "story_800154_006",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 我对世界的认知全都来源于爸爸——一名非常出色的航海家。
        {
            role = 10002,
            say = "story_800154_007",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 他去过好多地方、经历过好多事情。
        {
            role = 10002,
            say = "story_800154_008",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 每当他结束航行回到家里，都会给我讲好多好多有趣的故事。
        {
            role = 10002,
            say = "story_800154_009",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 我们约定好，等我长大后，要一起乘船去环游世界！
        {
            role = 10002,
            say = "story_800154_010",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 可是后来，我的病情愈发严重。
        {
            role = 10002,
            say = "story_800154_011",
            state = "however",
            sayRoleName = "story_role_name_800105"
        },
        -- 那个约定，因此没有能够实现呢……
        {
            role = 10002,
            say = "story_800154_012",
            state = "however",
            sayRoleName = "story_role_name_800105"
        },
        -- 选项：抱歉……
        {
            menu = {
                {
                    text = "story_800154_013",
                    jump = "Story_014"
                }
            }
        }
    },
    Story_014 = {
        -- 没关系啦，现在也很好哦！
        {
            role = 10002,
            say = "story_800154_014",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 能被阿克夏之书选为了记录者，见证他人经历的人生……
        {
            role = 10002,
            say = "story_800154_015",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 我觉得，这样已经很幸福了！
        {
            role = 10002,
            say = "story_800154_016",
            state = "smile",
            sayRoleName = "story_role_name_800105"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadePos = 0.3,
                    role = 10002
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