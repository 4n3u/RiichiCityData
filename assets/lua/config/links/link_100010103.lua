return {
    ["Start"] = {
        {
            accountID = 1000101,
            say = "link_1000101_3_001"
        },
        {
            menu = {
                {
                    text = "link_1000101_3_002",
                    jump = "link_002"
                },
            }
        }
    },
    ["link_002"] = {
        {
            accountID = 0,
            say = "link_1000101_3_002"
        },
        {
            accountID = 1000101,
            say = "link_1000101_3_003"
        },
        {
            accountID = 1000101,
            say = "link_1000101_3_004"
        },
        {
            accountID = 1000101,
            say = "link_1000101_3_005"
        },
        {
            accountID = 1000101,
            say = "link_1000101_3_006"
        },
        {
            accountID = 1000101,
            say = "link_1000101_3_007"
        },
        {
            accountID = 1000101,
            say = "link_1000101_3_008"
        },
        {
            menu = {
                {
                    text = "link_1000101_3_009_A",
                    -- 跳转到哪个配置
                    jump = "link_009_A"
                },
                {
                    text = "link_1000101_3_009_B",
                    -- 跳转到哪个配置
                    jump = "link_009_B"
                },
            }
        }
    },

    ["link_009_A"] = {
        {
            accountID = 0,
            say = "link_1000101_3_009_A"
        },
        {
            jump = "link_010"
        }
    },
    ["link_009_B"] = {
        {
            accountID = 0,
            say = "link_1000101_3_009_B"
        },
        {
            jump = "link_010"
        }
    },
    ["link_010"] = {
        {
            accountID = 1000101,
            say = "link_1000101_3_010"
        },
        {
            accountID = 1000101,
            say = "link_1000101_3_011"
        },
        {
            accountID = 1000101,
            say = "link_1000101_3_012",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    }
}
