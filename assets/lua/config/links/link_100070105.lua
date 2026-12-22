return {
    ["Start"] = {
        -- 队长，我打算外出采风
        {
            accountID = 1000701,
            say = "link_1000701_5_001"
        },
        -- 我想看见更多不一样的色彩，我想这大概会给创作带来灵感
        {
            accountID = 1000701,
            say = "link_1000701_5_002"
        },
        -- 听说天和市郊区有一片田野，现在正值花季
        {
            accountID = 1000701,
            say = "link_1000701_5_003"
        },
        -- 有很多很多的颜色
        {
            accountID = 1000701,
            say = "link_1000701_5_004"
        },
        -- 队长可以陪我一起去吗？
        {
            accountID = 1000701,
            say = "link_1000701_5_005"
        },
        -- 没问题
        -- 很快就到
        {
            menu = {
                {
                    text = "link_1000701_5_006_A",
                    jump = "link_006_A"
                },
                {
                    text = "link_1000701_5_006_B",
                    jump = "link_006_B"
                }
            }
        },
    },

    ["link_006_A"] = {
        -- 没问题
        {
            accountID = 0,
            say = "link_1000701_5_006_A"
        },
        {
            accountID = 1000701,
            story = "story_100702",
        },
        {
            accountID = 1000701,
            gift = {
                {
                    itemID = 12001,
                    count = 1,
                    category = 0
                }
            },
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    },

    ["link_006_B"] = {
        -- 很快就到
        {
            accountID = 0,
            say = "link_1000701_5_006_B"
        },
        {
            accountID = 1000701,
            story = "story_100702",
        },
        {
            accountID = 1000701,
            gift = {
                {
                    itemID = 12001,
                    count = 1,
                    category = 0
                }
            },
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    }

}