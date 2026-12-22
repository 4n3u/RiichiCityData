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
            accountID = 1000101,
            img = "link_1000101_1_003"
        },
        {
            menu = {
                {
                    text = "link_1000101_1_004_A",
                    -- 跳转到哪个配置
                    jump = "link_1000101_1_2_A",
                    -- 跳转到哪个配置
                },
                {
                    text = "link_1000101_1_004_B",
                    -- 跳转到哪个配置
                    jump = "link_1000101_1_2_B",
                }
            }    
        }
    },
    
    ["link_1000101_1_2_A"] = {
       
        {
            accountID = 0,
            say = "link_1000101_1_005"
        },
        {
            accountID = 1000101,
            say = "link_1000101_1_006"
        }, 
        {
            tips = "hello"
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
                    jump = "link_1000101_1_3"
                }
            }
        }
    },  

    ["link_1000101_1_2_B"] = {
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
                    jump = "link_1000101_1_3"
                },
            }
        }
    },

    ------------------------------------------------------------------------------------------------------------------------------
    
    ["link_1000101_1_3"] = {
        {
            accountID = 0,
            say = "link_1000101_1_012"
        },
    },
}
