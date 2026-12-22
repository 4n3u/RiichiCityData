return {
    ["Start"] = {
        {
            accountID = 1000101,
            say = "link_1000101_1_001"
        },
        {
            accountID = 1000101,
            say = "link_1000101_1_002"
        },
        {
            accountID = 1000101,
            say = "link_1000101_1_003"
        },
        {
            menu = {
                {
                    text = "link_1000101_1_004_A",
                    -- 跳转到哪个配置
                    jump = "link_004_A",
                    -- 跳转到哪个配置
                },
                {
                    text = "link_1000101_1_004_B",
                    -- 跳转到哪个配置
                    jump = "link_004_B",
                }
            }
        }
    },

    ["link_004_A"] = {
        {
            accountID = 0,
            say = "link_1000101_1_004_A"
        },
        {
            accountID = 1000101,
            say = "link_1000101_1_005"
        },
        {
            accountID = 1000101,
            say = "link_1000101_1_006"
        },
        {
            accountID = 1000101,
            say = "link_1000101_1_007"
        },
        {
            accountID = 1000101,
            say = "link_1000101_1_008"
        },
        {
            accountID = 1000101,
            say = "link_1000101_1_009"
        },
        {
            accountID = 1000101,
            say = "link_1000101_1_010"
        },
        {
            accountID = 1000101,
            say = "link_1000101_1_011"
        },
        {
            menu = {
                {
                    text = "link_1000101_1_012",
                    -- 跳转到哪个配置
                    jump = "link_012"
                }
            }
        }
    },

    ["link_004_B"] = {
        {
            accountID = 0,
            say = "link_1000101_1_004_B"
        },
        {
            accountID = 1000101,
            say = "link_1000101_1_005"
        },
        {
            accountID = 1000101,
            say = "link_1000101_1_006"
        },
        {
            accountID = 1000101,
            say = "link_1000101_1_007"
        },
        {
            accountID = 1000101,
            say = "link_1000101_1_008"
        },
        {
            accountID = 1000101,
            say = "link_1000101_1_009"
        },

        {
            accountID = 1000101,
            say = "link_1000101_1_010"
        },
        {
            accountID = 1000101,
            say = "link_1000101_1_011"
        },
        {
            menu = {
                {
                    text = "link_1000101_1_012",
                    -- 跳转到哪个配置
                    jump = "link_012"
                },
            }
        }
    },

    ------------------------------------------------------------------------------------------------------------------------------

    ["link_012"] = {
        {
            accountID = 0,
            say = "link_1000101_1_012",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
}
