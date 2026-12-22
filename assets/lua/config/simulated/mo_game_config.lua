
return {
    --各种事件对应的选项
    Ask = {
        [10000] = {
            question = "act_mor_sugoroku_e7_text1",
            optionA = "act_mor_sugoroku_e7_text2",
            optionB = "act_mor_sugoroku_e7_text3",
            emoji = "center_pop_street_icon", --路口
        },
        [11100] = {
            question = "act_mor_sugoroku_e7_text4",
            optionA = "act_mor_sugoroku_e7_text5",
            optionB = "act_mor_sugoroku_e7_text6",
            emoji = "center_pop-up3_item1_icon",--爱丽丝
        },
        [11101] = {
            question = "act_mor_sugoroku_e7_pan6",
            format = "act_mor_sugoroku_e7_text17", 
            emoji = "center_pop_owl_icon", --面包
        },
        [11102] = {
            question = "act_mor_sugoroku_e7_pan4",
            format = "act_mor_sugoroku_e7_text18", 
            emoji = "center_pop_owl_icon", --面包
        },
        [11210] = {
            question = "act_mor_sugoroku_e7_text7",
            optionA = "act_mor_sugoroku_e7_text8",
            optionB = "act_mor_sugoroku_e7_text9",
            emoji = "center_pop_bakery_icon", --面包店
        },
        [11211] = {
            
            question = "act_mor_sugoroku_e7_pan1",
            format = "act_mor_sugoroku_e7_text19", 
            emoji = "center_pop_owl_icon", --面包
        },
        [11212] = {
            question = "act_mor_sugoroku_e7_pan2",
            format = "act_mor_sugoroku_e7_text18",
            emoji = "center_pop_owl_icon", --面包
        },
        [11221] = {
            question = "act_mor_sugoroku_e7_pan3",
            format = "act_mor_sugoroku_e7_text19", 
            emoji = "center_pop_owl_icon", --面包
        },
        [11222] = {
            question = "act_mor_sugoroku_e7_pan4",
            format = "act_mor_sugoroku_e7_text18", 
            emoji = "center_pop_owl_icon", --面包
        },
        ---分界----
        [12100] = {
            question = "act_mor_sugoroku_e7_text10",
            optionA = "act_mor_sugoroku_e7_text11",
            optionB = "act_mor_sugoroku_e7_text6",
            emoji = "center_pop-up3_item2_icon",--不二一気
        },
        [12101] = {
            question = "act_mor_sugoroku_e7_pan2",
            format = "act_mor_sugoroku_e7_text18", 
            emoji = "center_pop_owl_icon", --面包
        },
        [12102] = {
            question = "act_mor_sugoroku_e7_pan5",
            format = "act_mor_sugoroku_e7_text17",
            emoji = "center_pop_owl_icon", --面包
        },
    
        [12210] = {
            question = "act_mor_sugoroku_e7_text14",
            optionA = "act_mor_sugoroku_e7_text15",
            optionB = "act_mor_sugoroku_e7_text16",
            emoji = "center_pop_bakery_icon", --面包店
        },
    
        [12211] = {
            question = "act_mor_sugoroku_e7_pan1",
            format = "act_mor_sugoroku_e7_text19", 
            emoji = "center_pop_owl_icon", --面包
        },
        [12212] = {
            question = "act_mor_sugoroku_e7_pan3",
            format = "act_mor_sugoroku_e7_text19", 
            emoji = "center_pop_owl_icon", --面包
        },
        [12221] = {
            question = "act_mor_sugoroku_e7_pan2",
            format = "act_mor_sugoroku_e7_text18", 
            emoji = "center_pop_owl_icon", --面包
        },
        [12222] = {
            question = "act_mor_sugoroku_e7_pan4",
            format = "act_mor_sugoroku_e7_text18", 
            emoji = "center_pop_owl_icon", --面包
        },
    },
    Effect = {
        [100] = "act_mor_sugoroku_e7_result1",
        [101] = "act_mor_sugoroku_e7_result2",
        [102] = "act_mor_sugoroku_e7_result3"
    },
    --角色配置
    RoleCfg = {
        [1] = {
            head = "left_avatar4",
            name = "story_role_name_800401",
            roleId = 10025,
            spine = "Q_10025",
            fragment = "mo_icon_memory_2",
            story = {
                "story_800402",
                "story_800403",
                "story_800404",
                "story_800405",
                "story_800406"
            },
            size = {x = 1072,y = 2048,z = 0},
            pos = {x = -24,y = -536,z = 0},
            bgm = "bgm_mo_Palpitation_AfterRain",
        },
        [2] = {
            head = "left_avatar2",
            name = "story_role_name_800402",
            roleId = 10026,
            spine = "Q_10026",
            fragment = "mo_icon_memory_1",
            story = {
                "story_800407",
                "story_800408",
                "story_800409",
                "story_800410",
                "story_800411"
            },
            size = {x = 1040,y = 2048,z = 0},
            pos = {x = -110,y = -570,z = 0},
            bgm = "bgm_mo_Inori_sweet_note",
        },
        [3] = {
            head = "left_avatar3",
            name = "story_role_name_800403",
            roleId = 10027,
            spine = "Q_10027",
            fragment = "mo_icon_memory_3",
            story = {

                "story_800412",
                "story_800413",
                "story_800414",
                "story_800415",
                "story_800416"
            },
            size = {x = 1312,y = 2048,z = 0},
            pos = {x = 23,y = -536,z = 0},
            bgm = "bgm_mo_Chloe_I_Senior",
        },
        [4] = {
            head = "left_avatar1",
            name = "story_role_name_800404",
            roleId = 10028,
            spine = "Q_10028",
            fragment = "mo_icon_memory_4",
            story = {
                "story_800417",
                "story_800418",
                "story_800419",
                "story_800420",
                "story_800421"
            },
            size = {x = 1000,y = 2048,z = 0},
            pos = {x = 0,y = -536,z = 0},
            bgm = "bgm_mo_Fairy",
        },
    },
}