local AK2PRuleViewBase = require "UIView/AK2P/AK2PRuleViewBase"

local M = class(AK2PRuleViewBase)

function M:ctor()
    self.ruleConfig = {
        {
            tabName = "act_ak_main_rule_tab_1",
            rules = {
                {
                    title = "act_ak_main_rule_tab_1_titile_1",
                    content = "act_ak_main_rule_tab_1_titile_1_detail",
                    contentHasTime = true,
                },
                {
                    title = "act_ak_main_rule_tab_1_titile_2",
                    content = "act_ak_main_rule_tab_1_titile_2_detail",
                },
            },
        },
        {
            tabName = "act_ak_main_rule_tab_2",
            rules = {
                {
                    title = "act_ak_main_rule_tab_2_titile_1",
                    content = "act_ak_main_rule_tab_2_titile_1_detail",
                },
                {
                    title = "act_ak_main_rule_tab_2_titile_2",
                    content = "act_ak_main_rule_tab_2_titile_2_detail",
                },
                {
                    title = "act_ak_main_rule_tab_2_titile_3",
                    content = "act_ak_main_rule_tab_2_titile_3_detail",
                },
                {
                    title = "act_ak_main_rule_tab_2_titile_4",
                    content = "act_ak_main_rule_tab_2_titile_4_detail",
                },
            },
        },
        {
            tabName = "act_ak_main_rule_tab_3",
            rules = {
                {
                    title = "act_ak_main_rule_tab_3_titile_1",
                    content = "act_ak_main_rule_tab_3_titile_1_detail",
                },
                {
                    title = "act_ak_main_rule_tab_3_titile_2",
                    content = "act_ak_main_rule_tab_3_titile_2_detail",
                },
            },
        },
        {
            tabName = "act_ak_main_rule_tab_4",
            rules = {
                {
                    title = "act_ak_main_rule_tab_4_titile_1",
                    content = "act_ak_main_rule_tab_4_titile_1_detail",
                },
                {
                    title = "act_ak_main_rule_tab_4_titile_2",
                    content = "act_ak_main_rule_tab_4_titile_2_detail",
                },
            },
        },
    }

    self.titleLanKey = "act_ak_main_rule_title"
end

return M