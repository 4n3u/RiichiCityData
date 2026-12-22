return {
    -- 场景：圣诞节活动场景
    -- monvdemeimeng_bj
    -- 使用到的角色与名称
    -- 10023：犬饲阳菜，使用圣诞造型
    -- story_role_name_800201：雪魔女

    title = "story_800201_title",
    desc = "story_800201_desc",
    chapter_id = "800201",

    StoryStart = {
        {
            role = 0,
            say = "story_800201_001",
            commends = {
                {
                    scene = "monvdemeimeng_bj"
                },
                {

                    move = true,
                    role = 10023,
                    to = "center"
                },
                {
                    resumeBgm = true
                }
            }
        },
        {
            role = 0,
            say = "story_800201_002",
        },
        {
            role = 10023,
            sayRoleName = "story_role_name_800201",
            say = "story_800201_003",
            state = "smile",
            commends = {
                {
                    fadeIn = true,
                    role = 10023
                }
            }
        },
        {
            role = 10023,
            sayRoleName = "story_role_name_800201",
            say = "story_800201_004"
        },
        {
            role = 10023,
            sayRoleName = "story_role_name_800201",
            say = "story_800201_005"
        },
        {
            role = 10023,
            sayRoleName = "story_role_name_800201",
            say = "story_800201_006"
        },
        {
            role = 10023,
            sayRoleName = "story_role_name_800201",
            say = "story_800201_007"
        },
        {
            role = 10023,
            sayRoleName = "story_role_name_800201",
            say = "story_800201_008"
        },
    }
}