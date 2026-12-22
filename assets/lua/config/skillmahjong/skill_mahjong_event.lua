return {

    {
        id = 1,
        title = "act_4anniv_event_001_title", --传送门
        poster = "",
        war = true,
        desc = [[act_4anniv_event_001_desc_1]],
        options ={
            {
                text = "act_4anniv_event_001_desc_1_choice_1",
                call = "EnterWar",
            },
            {
                text = "act_4anniv_event_001_desc_1_choice_2",
                after = {
                    desc = [[act_4anniv_event_001_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_001_desc_2_choice_1",
                            call = "Exit"
                        }
                    }
                }
            }
        }
    },
    {
        id = 2,
        title = "act_4anniv_event_002_title",--"八尺大……啵啵？",
        poster = "",
        war = true,
        desc = [[act_4anniv_event_002_desc_1]],
        options = {
            {
                text = "act_4anniv_event_002_desc_1_choice_1",
                call = "EnterWar",
            },
            {
                text = "act_4anniv_event_002_desc_1_choice_2",
                after = {
                    desc = [[act_4anniv_event_002_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_002_desc_2_choice_1",
                            call = "Exit"
                        }
                    }
                } 
            }
        }
    },
    {
        id = 3,
        title = "act_4anniv_event_003_title",--"狂欢吧！",
        poster = "",
        war = true,
        desc = [[act_4anniv_event_003_desc_1]],
        options = {
            {
                text = "act_4anniv_event_003_desc_1_choice_1",
                call = "EnterWar",
            },
        }
    },
    {
        id = 4,
        title = "act_4anniv_event_004_title",--"神秘包裹",
        poster = "",
        desc = [[act_4anniv_event_004_desc_1]],
        options = {
            {
                text = "act_4anniv_event_004_desc_1_choice_1",
                call = "",
                after = {
                    desc = [[act_4anniv_event_004_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_004_desc_2_choice_1",
                            call = "SelectGoods",
                        }
                    }                   
                }
            },
            {
                text = "act_4anniv_event_004_desc_1_choice_2",
                call = "",
                after = {
                    desc = "act_4anniv_event_004_desc_3",
                    options = {
                        {
                            text = "act_4anniv_event_004_desc_3_choice_1",
                            call = "Exit",
                        }
                    }     
                }
            },
        }
    },
    {
        id = 5,
        title = "act_4anniv_event_005_title",--"售货机秘籍！",
        poster = "",
        desc = [[act_4anniv_event_005_desc_1]],
        options = {
            {
                text = "act_4anniv_event_005_desc_1_choice_1",
                call = "",
                after = {
                    desc = [[act_4anniv_event_005_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_005_desc_2_choice_1",
                            call = "SelectGoods",
                        }
                    }                   
                }
            },
            {
                text = "act_4anniv_event_005_desc_1_choice_2",
                call = "",
                after = {
                    desc = [[act_4anniv_event_005_desc_3]],
                    options = {
                        {
                            text = "act_4anniv_event_005_desc_3_choice_1",
                            call = "Exit",
                        }
                    }     
                }
            },
        }
    },
    {
        id = 6,
        title = "act_4anniv_event_006_title",--"流浪商人",
        poster = "",
        desc = [[act_4anniv_event_006_desc_1]],
        options = {
            {
                text = "act_4anniv_event_006_desc_1_choice_1",
                call = "EnterShop",
            },
            {
                text = "act_4anniv_event_006_desc_1_choice_2",
                call = "",
                after = {
                    desc = [[act_4anniv_event_006_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_006_desc_2_choice_1",
                            call = "Exit",
                        }
                    }     
                }
            },
        }
    },

    {
        id = 7,
        title = "act_4anniv_event_007_title",-- "昏迷的实体",
        poster = "",
        desc = [[act_4anniv_event_007_desc_1]],
        options = {
            {
                text = "act_4anniv_event_007_desc_1_choice_1",
                call = "",
                after = {
                    desc = [[act_4anniv_event_007_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_007_desc_2_choice_1",
                            call = "PackageEffect"
                        }
                    }  
                }
            },
            {
                text = "act_4anniv_event_007_desc_1_choice_2",
                call = "",
                after = {
                    desc = [[act_4anniv_event_007_desc_3]],
                    options = {
                        {
                            text = "act_4anniv_event_007_desc_3_choice_1",
                            call = "SelectGoods",
                            itemId = 6004,
                        }
                    }     
                }
            },
            {
                text = "act_4anniv_event_007_desc_1_choice_3",
                call = "",
                after = {
                    desc = [[act_4anniv_event_007_desc_4]],
                    options = {
                        {
                            text = "act_4anniv_event_007_desc_4_choice_1",
                            call = "Exit"
                        }
                    }  
                }
            },
        }
    },

    {
        id = 8,
        title = "act_4anniv_event_008_title",---"灵异感应",
        poster = "",
        desc = [[act_4anniv_event_008_desc_1]],
        options = {
            {
                text = "act_4anniv_event_008_desc_1_choice_1",
                call = "",
                after = {
                    desc = [[act_4anniv_event_008_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_008_desc_2_choice_1",
                            call = "PlayCoinEffect",
                            count = 50,
                        }
                    }  
                }
            },
            {
                text = "act_4anniv_event_008_desc_1_choice_2",
                call = "",
                after = {
                    desc = [[act_4anniv_event_008_desc_3]],
                    options = {
                        {
                            text = "act_4anniv_event_008_desc_3_choice_1",
                            call = "PlayCoinAndLostItemEffect",
                            count = 100,
                        }
                    }     
                }
            },
            {
                text = "act_4anniv_event_008_desc_1_choice_3",
                call = "",
                after = {
                    desc = [[act_4anniv_event_008_desc_4]],
                    options = {
                        {
                            text = "act_4anniv_event_008_desc_4_choice_1",
                            call = "Exit"
                        }
                    }  
                }
            },
        }
    },

    {
        id = 9,
        title =  "act_4anniv_event_009_title",--"许愿神灯",
        poster = "",
        desc = [[act_4anniv_event_009_desc_1]],
        options = {
            {
                text = "act_4anniv_event_009_desc_1_choice_1",
                call = "",
                after = {
                    desc = [[act_4anniv_event_009_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_009_desc_2_choice_1",
                            call = "EnterSearch",
                            count = 1,
                        }
                    }  
                }
            },
            {
                text = "act_4anniv_event_009_desc_1_choice_2",
                call = "",
                after = {
                    desc = [[act_4anniv_event_009_desc_3]],
                    options = {
                        {
                            text = "act_4anniv_event_009_desc_3_choice_1",
                            call = "EnterSearch",
                            count = 3,
                        }
                    }     
                }
            },
            {
                text = "act_4anniv_event_009_desc_1_choice_3",
                call = "",
                after = {
                    desc = [[act_4anniv_event_009_desc_4]],
                    options = {
                        {
                            text = "act_4anniv_event_009_desc_4_choice_1",
                            call = "Exit"
                        }
                    }  
                }
            },
        }
    },


    {
        id = 10,
        title = "act_4anniv_event_010_title",--"画家",
        poster = "",
        desc = [[act_4anniv_event_010_desc_1]],
        options = {
            {
                text = "act_4anniv_event_010_desc_1_choice_1",
                call = "",
                after = {
                    desc = [[act_4anniv_event_010_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_010_desc_2_choice_1",
                            itemId = 6003,
                            call = "SelectGoods",
                        }
                    }  
                }
            },
            {
                text = "act_4anniv_event_010_desc_1_choice_2",
                call = "",
                after = {
                    desc = [[act_4anniv_event_010_desc_3]],
                    options = {
                        {
                            text = "act_4anniv_event_010_desc_3_choice_1",
                            itemId = 6004,
                            call = "SelectGoods",
                        }
                    }     
                }
            },
            {
                text = "act_4anniv_event_010_desc_1_choice_3",
                call = "",
                after = {
                    desc = [[act_4anniv_event_010_desc_4]],
                    options = {
                        {
                            text = "act_4anniv_event_010_desc_4_choice_1",
                            call = "PackageEffect",
                            count = 1,
                        }
                    }  
                }
            },
            {
                text = "act_4anniv_event_010_desc_1_choice_4",
                call = "",
                after = {
                    desc = [[act_4anniv_event_010_desc_5]],
                    options = {
                        {
                            text = "act_4anniv_event_008_desc_4_choice_1",
                            call = "Exit"
                        }
                    }  
                }
            },
        }
    },


    {
        id = 11,
        title = "act_4anniv_event_011_title",--"产品推销",
        poster = "",
        desc = [[act_4anniv_event_011_desc_1]],
        options = {
            {
                text = "act_4anniv_event_011_desc_1_choice_1",
                count = 20,
                call = "",
                after = {
                    desc = [[act_4anniv_event_011_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_011_desc_2_choice_1",
                            call = "SelectGoods",
                        }
                    }  
                }
            },
            {
                text = "act_4anniv_event_011_desc_1_choice_2",
                count = 50,
                call = "",
                after = {
                    desc = [[act_4anniv_event_011_desc_3]],
                    options = {
                        {
                            text = "act_4anniv_event_011_desc_3_choice_1",
                            call = "SelectGoods",
                        }
                    }     
                }
            },
            {
                text = "act_4anniv_event_011_desc_1_choice_3",
                count = 200,
                call = "",
                after = {
                    desc = [[act_4anniv_event_011_desc_4]],
                    options = {
                        {
                            text = "act_4anniv_event_011_desc_4_choice_1",
                            call = "SelectGoods",
                        }
                    }  
                }
            },
            {
                text = "act_4anniv_event_011_desc_1_choice_4",
                call = "",
                after = {
                    desc = [[act_4anniv_event_011_desc_5]],
                    options = {
                        {
                            text = "act_4anniv_event_011_desc_5_choice_1",
                            call = "Exit"
                        }
                    }  
                }
            },
        }
    },


    
    {
        id = 12,
        title = "act_4anniv_event_012_title",--"小丑把戏",
        poster = "",
        desc = [[act_4anniv_event_012_desc_1]],
        options = {
            {
                text = "act_4anniv_event_012_desc_1_choice_1",
                call = "",
                after = {
                    desc = [[act_4anniv_event_012_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_012_desc_2_choice_1",
                            call = "SelectGoods",
                        }
                    }  
                }
            },
            {
                text = "act_4anniv_event_012_desc_1_choice_2",
                call = "",
                after = {
                    desc = [[act_4anniv_event_012_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_012_desc_2_choice_2",
                            call = "SelectGoods",
                        }
                    }     
                }
            },
            {
                text = "act_4anniv_event_012_desc_1_choice_3",
                call = "",
                after = {
                    desc = [[act_4anniv_event_012_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_012_desc_2_choice_3",
                            call = "SelectGoods",
                        }
                    }  
                }
            },
            {
                text = "act_4anniv_event_012_desc_1_choice_4",
                call = "",
                after = {
                    desc = [[act_4anniv_event_012_desc_3]],
                    options = {
                        {
                            text = "act_4anniv_event_012_desc_3_choice_1",
                            call = "Exit",
                        }
                    }  
                }
            },
        }
    },


    {
        id = 13,
        title = "act_4anniv_event_013_title",--"",
        poster = "",
        desc = [[act_4anniv_event_013_desc_1]],
        options = {
            {
                text = "act_4anniv_event_013_desc_1_choice_1",
                call = "",
                after = {
                    desc = [[act_4anniv_event_013_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_013_desc_2_choice_1",
                            call = "SelectGoods",
                            count = 2,
                        }
                    }  
                }
            },
            {
                text = "act_4anniv_event_013_desc_1_choice_2",
                call = "",
                after = {
                    desc = [[act_4anniv_event_013_desc_3]],
                    options = {
                        {
                            text = "act_4anniv_event_013_desc_3_choice_1",
                            call = "SelectGoods",
                            count = 2,
                        }
                    }     
                }
            },
            {
                text = "act_4anniv_event_013_desc_1_choice_3",
                call = "",
                after = {
                    desc = [[act_4anniv_event_013_desc_4]],
                    options = {
                        {
                            text = "act_4anniv_event_013_desc_4_choice_1",
                            call = "SelectGoods",
                            count = 1,
                        }
                    }  
                }
            },
            {
                text = "act_4anniv_event_013_desc_1_choice_4",
                call = "",
                after = {
                    desc = [[act_4anniv_event_013_desc_5]],
                    options = {
                        {
                            text = "act_4anniv_event_013_desc_5_choice_1",
                            call = "Exit",
                        }
                    }  
                }
            },
        }
    },

    {
        id = 14,
        title = "act_4anniv_event_014_title",--"一只板条箱",
        poster = "",
        desc = [[act_4anniv_event_014_desc_1]],
        options = {
            {
                text = "act_4anniv_event_014_desc_1_choice_1",
                call = "EnterSearch",
                time = 5,
            },
            {
                text = "act_4anniv_event_014_desc_1_choice_2",
                call = "",
                after = {
                    desc = [[act_4anniv_event_014_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_014_desc_2_choice_1",
                            call = "Exit",
                        }
                    }     
                }
            },
        }
    },


    {
        id = 15,
        title = "act_4anniv_event_015_title",--"一只铁皮箱",
        poster = "",
        desc = [[act_4anniv_event_015_desc_1]],
        options = {
            {
                text = "act_4anniv_event_015_desc_1_choice_1",
                call = "EnterSearch",
                time = 10,
            },
            {
                text = "act_4anniv_event_015_desc_1_choice_2",
                call = "",
                after = {
                    desc = [[act_4anniv_event_015_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_015_desc_2_choice_1",
                            call = "Exit",
                        }
                    }     
                }
            },
        }
    },

    {
        id = 16,
        title = "act_4anniv_event_016_title",--"一只封条箱",
        poster = "",
        desc = [[act_4anniv_event_016_desc_1]],
        options = {
            {
                text = "act_4anniv_event_016_desc_1_choice_1",
                call = "EnterSearch",
                time = 15,
            },
            {
                text = "act_4anniv_event_016_desc_1_choice_2",
                call = "",
                after = {
                    desc = [[act_4anniv_event_016_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_016_desc_2_choice_1",
                            call = "Exit",
                        }
                    }     
                }
            },
        }
    },

    {
        id = 17,
        title = "act_4anniv_event_017_title",--"一只保险箱",
        poster = "",
        desc = [[act_4anniv_event_017_desc_1]],
        options = {
            {
                text = "act_4anniv_event_017_desc_1_choice_1",
                call = "EnterSearch",
                time = 20,
            },
            {
                text = "act_4anniv_event_017_desc_1_choice_2",
                call = "",
                after = {
                    desc = [[act_4anniv_event_017_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_017_desc_2_choice_1",
                            call = "Exit",
                        }
                    }     
                }
            },
        }
    },

    {
        id = 18, -- 讚美太陽
        title = "act_4anniv_event_018_title",
        poster = "",
        desc = [[act_4anniv_event_018_desc_1]],
        options = {
            {
                text = "act_4anniv_event_018_desc_1_choice_1",
                after = {

                    desc = [[act_4anniv_event_018_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_018_desc_2_choice_1",
                            itemId = 6003,
                            call = "SelectGoods",
                        }
                    }
                }
            },
            {
                text = "act_4anniv_event_018_desc_1_choice_2",
                call = "",
                after = {
                    desc = [[act_4anniv_event_018_desc_3]],
                    options = {
                        {
                            text = "act_4anniv_event_018_desc_3_choice_1",
                            call = "Exit",
                        }
                    }     
                }
            },
        }
    },

    {
        id = 19,
        title = "act_4anniv_event_019_title",--"许愿池",
        poster = "",
        desc = [[act_4anniv_event_019_desc_1]],
        options = {
            {
                text = "act_4anniv_event_019_desc_1_choice_1",
                count = 50,
                count2 = 150,
                success = {
                    desc = [[act_4anniv_event_019_desc_2]],
                    call = "PlayCoinEffect",
                    options = {
                        {
                            text = "act_4anniv_event_019_desc_2_choice_1",
                            call = "Exit",
                        }
                    }
                },

                fail = {
                    desc = [[act_4anniv_event_019_desc_3]],
                    call = "PlayCoinEffect",
                    options = {
                        {
                            text = "act_4anniv_event_019_desc_3_choice_1",
                            call = "Exit",
                        }
                    }
                }
            },
            {
                text = "act_4anniv_event_019_desc_1_choice_2",
                count = 100,
                count2 = 300,
                call = "",

                success = {
                    desc = [[act_4anniv_event_019_desc_2]],
                    call = "PlayCoinEffect",
                    options = {
                        {
                            text = "act_4anniv_event_019_desc_3_choice_1",
                            call = "Exit",
                        }
                    }
                },

                fail = {
                    desc = [[act_4anniv_event_019_desc_3]],
                    call = "PlayCoinEffect",
                    options = {
                        {
                            text = "act_4anniv_event_019_desc_3_choice_1",
                            call = "Exit",
                        }
                    }
                }
            },
            {
                text = "act_4anniv_event_019_desc_1_choice_3",
                count = 50,
                call = "",
                after = {
                    desc = [[act_4anniv_event_019_desc_4]],
                    call = "PlayCoinEffect",
                    options = {
                        {
                            text = "act_4anniv_event_019_desc_4_choice_1",
                            call = "Exit",
                        }
                    }     
                }
            },
            {
                text = "act_4anniv_event_019_desc_1_choice_4",
                call = "",
                after = {
                    desc = [[act_4anniv_event_019_desc_5]],
                    options = {
                        {
                            text = "act_4anniv_event_019_desc_5_choice_1",
                            call = "Exit",
                        }
                    }     
                }
            },
        }
    },

    {
        id = 20,
        title = "act_4anniv_event_020_title",--"危险实体？！",
        poster = "",
        war = true,
        desc = [[act_4anniv_event_020_desc_1]],
        options = {
            {
                text = "act_4anniv_event_020_desc_1_choice_1",
                call = "EnterWar",
            },
            {
                text = "act_4anniv_event_020_desc_1_choice_2",
                after = {
                    desc = [[act_4anniv_event_020_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_020_desc_2_choice_1",
                            call = "Exit"
                        }
                    }
                }
            },
        }
    },

    {
        id = 21,
        title = "act_4anniv_event_021_title",--"黑洞",
        poster = "",
        desc = [[act_4anniv_event_021_desc_1]],
        options = {
            {
                text = "act_4anniv_event_021_desc_1_choice_1",
                call = "",
                success = {

                    desc = [[act_4anniv_event_021_desc_2_1]],
                    options = {
                        {
                            text = "act_4anniv_event_021_desc_2_1_choice_1",
                            call = "SelectGoods"
                        }
                    }
                },

                fail = {
                    desc = [[act_4anniv_event_021_desc_2_2]],
                    options = {
                        {
                            text = "act_4anniv_event_021_desc_2_2_choice_1",
                            call = "Exit"
                        }
                    }
                }
            },
            {
                text = "act_4anniv_event_021_desc_1_choice_2",
                after = {
                    desc = [[act_4anniv_event_021_desc_3]],
                    options = {
                        {
                            text = "act_4anniv_event_021_desc_3_choice_1",
                            call = "Exit"
                        }
                    }
                }
            },
        }
    },


    {
        id = 22,
        title = "act_4anniv_event_022_title",--"吃点什么",
        poster = "",
        desc = [[act_4anniv_event_022_desc_1]],
        options = {
            {
                text = "act_4anniv_event_022_desc_1_choice_1",
                count = 150,
                call = "",
                after = {
                    desc = [[act_4anniv_event_022_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_022_desc_2_choice_1",
                            call = "SelectGoods"
                        }
                    }
                }
               
            },
            {
                text = "act_4anniv_event_022_desc_1_choice_2",
                count  = 100,
                after = {
                    desc = [[act_4anniv_event_022_desc_3]],
                    options = {
                        {
                            text = "act_4anniv_event_022_desc_3_choice_1",
                            call = "SelectGoods"
                        }
                    }
                }
            },
            {
                text = "act_4anniv_event_022_desc_1_choice_3",
                call = "",
                after = {
                    desc = [[act_4anniv_event_022_desc_4]],
                    options = {
                        {
                            text = "act_4anniv_event_022_desc_4_choice_1",
                            call = "Exit",
                        }
                    }
                }
            },
        }
    },


    {
        id = 23, 
        title = "act_4anniv_event_023_title",--"资助",
        poster = "",
        desc = [[act_4anniv_event_023_desc_1]],
        options = {
            {
                text = "act_4anniv_event_023_desc_1_choice_1",
                count = 50,
                itemId = 6003,
                call = "",
                after = {
                    desc = [[act_4anniv_event_023_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_023_desc_2_choice_1",
                            call = "SelectGoods"
                        }
                    }
                }
            },
            {
                text = "act_4anniv_event_023_desc_1_choice_2",
                count = 50,
                itemId = 6004,
                after = {
                    desc = [[act_4anniv_event_023_desc_3]],
                    options = {
                        {
                            text = "act_4anniv_event_023_desc_3_choice_1",
                            call = "SelectGoods"
                        }
                    }
                }
            },
            {
                text = "act_4anniv_event_023_desc_1_choice_3",
                call = "",
                after = {
                    desc = [[act_4anniv_event_023_desc_4]],
                    options = {
                        {
                            text = "act_4anniv_event_023_desc_4_choice_1",
                            call = "Exit",
                        }
                    }
                }
            },
        }
    },


    {
        id = 24,
        title = "act_4anniv_event_024_title",--"补给风险",
        poster = "",
        war = true,
        desc = [[act_4anniv_event_024_desc_1]],
        options = {
            {
                text = "act_4anniv_event_024_desc_1_choice_1",
                call = "EnterWar",
            },
            {
                text = "act_4anniv_event_024_desc_1_choice_2",
                after = {
                    desc = [[act_4anniv_event_024_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_024_desc_2_choice_1",
                            call = "Exit"
                        }
                    }
                }
            },
        }
    },

    
    {
        id = 25,
        title = "act_4anniv_event_025_title",--"防沉迷模式",
        poster = "",
        desc = [[act_4anniv_event_025_desc_1]],
        options = {
            {
                text = "act_4anniv_event_025_desc_1_choice_1",
                count = 1,
                count2 = 5,
                after = {
                    desc = [[act_4anniv_event_025_desc_2]],
                    options = {

                        {
                            text = "act_4anniv_event_025_desc_2_choice_1",
                            call = "PlayLostHpEffectAndPackEffect",
                        }
                    }
                }
            },
            {
                text = "act_4anniv_event_025_desc_1_choice_2",
                after = {
                    desc = [[act_4anniv_event_025_desc_3]],
                    options = {
                        {
                            text = "act_4anniv_event_025_desc_3_choice_1",
                            call = "Exit"
                        }
                    }
                }
            },
        }
    },


    {
        id = 26,
        title = "act_4anniv_event_026_title",--"猜拳",
        poster = "",
        war = true,
        desc = [[act_4anniv_event_026_desc_1]],
        options = {
            {
                text = "act_4anniv_event_026_desc_1_choice_1",
                call = "EnterWar",
            },
            {
                text = "act_4anniv_event_026_desc_1_choice_2",
                after = {
                    desc = [[act_4anniv_event_026_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_026_desc_2_choice_1",
                            call = "Exit"
                        }
                    }
                }
            },
        }
    },

    {
        id = 27, 
        title = "act_4anniv_event_027_title",--"螃蟹赛跑",
        poster = "",
        desc = [[act_4anniv_event_027_desc_1]],
        options = {
            {
                text = "act_4anniv_event_027_desc_1_choice_1",
                count = 70,
                count2 = 100,
                after = {
                    desc = [[act_4anniv_event_027_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_027_desc_2_choice_1",
                            call = "Exit"
                        }
                    },
                    success = {
                        call = "PlayCoinEffect",
                    },
                    fail = {
                        call = ""
                    }
                }
            },
            {
                text = "act_4anniv_event_027_desc_1_choice_2",
                count = 30,
                count2 = 200,
                after = {
                    desc = [[act_4anniv_event_027_desc_3]],
                    options = {
                        {
                            text = "act_4anniv_event_027_desc_3_choice_1",
                            call = "Exit"
                        }
                    },
                    success = {
                        call = "PlayCoinEffect",
                    },
                    fail = {
                        call = ""
                    }
                }
            },
            {
                text = "act_4anniv_event_027_desc_1_choice_3",
                after = {
                    desc = [[act_4anniv_event_027_desc_4]],
                    options = {
                        {
                            text = "act_4anniv_event_027_desc_4_choice_1",
                            call = "Exit"
                        }
                    }
                }
            },
        }
    },

    {
        id = 28,
        title = "act_4anniv_event_028_title",-- "悲伤的实体",
        poster = "",
        war = true,
        desc = [[act_4anniv_event_028_desc_1]],
        options = {
            {
                text = "act_4anniv_event_028_desc_1_choice_1",
                after = {
                    desc = [[act_4anniv_event_028_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_028_desc_2_choice_1",
                            call = "EnterWar"
                        }
                    }
                }
            },
            {
                text = "act_4anniv_event_028_desc_1_choice_2",
                after = {
                    desc = [[act_4anniv_event_028_desc_3]],
                    options = {
                        {
                            text = "act_4anniv_event_028_desc_3_choice_1",
                            call = "Exit"
                        }
                    }
                }
            },
        }
    },

    {
        id = 29,
        title = "act_4anniv_event_029_title",-- "终局？",
        poster = "",
        desc = [[act_4anniv_event_029_desc_1]],
        options = {
            {
                text = "act_4anniv_event_029_desc_1_choice_1",
                after = {
                    desc = [[act_4anniv_event_029_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_029_desc_2_choice_1",
                            call = "GoAhead"
                        }
                    }
                }
            },
            {
                text = "act_4anniv_event_029_desc_1_choice_2",
                after = {
                    desc = [[act_4anniv_event_029_desc_3]],
                    options = {
                        {
                            text = "act_4anniv_event_029_desc_3_choice_1",
                            call = "GameOver"
                        }
                    }
                }
            },
        }
    },
    {
        id = 30,
        title = "act_4anniv_event_030_title",--"终局",
        poster = "",
        desc = [[act_4anniv_event_030_desc_1]],
        options = {
            {
                text = "act_4anniv_event_030_desc_1_choice_1",
                after = {
                    desc = [[act_4anniv_event_030_desc_2]],
                    options = {
                        {
                            text = "act_4anniv_event_030_desc_2_choice_1",
                            call = "AllGameOver"
                        }
                    }
                }
            },
        }
    },
    {
        id = 31,
        title = "act_4anniv_event_001_title", --31传送门
        poster = "",
        war = true,
        desc = [[act_4anniv_event_031_desc_1]],
        options ={
            {
                text = "act_4anniv_event_031_desc_1_choice_1",
                call = "OpenNext",
            },
        }
    },
}