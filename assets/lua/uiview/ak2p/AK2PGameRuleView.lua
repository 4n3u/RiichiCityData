local AK2PRuleViewBase = require "UIView/AK2P/AK2PRuleViewBase"

local M = class(AK2PRuleViewBase)

function M:ctor()
    self.ruleConfig = {
        {
            tabName = "act_ak_2p_rules_tab1",
            rules = {
                {
                    title = "act_ak_2p_rules_tab1_sub1",
                    content = "act_ak_2p_rules_tab1_sub1_text",
                },
                {
                    title = "act_ak_2p_rules_tab1_sub2",
                    content = "act_ak_2p_rules_tab1_sub2_text",
                },
                {
                    title = "act_ak_2p_rules_tab1_sub_3",
                    content = "act_ak_2p_rules_tab1_sub3_text",
                },
            },
        },
        {
            tabName = "act_ak_2p_rules_tab2",
            rules = {
                {
                    title = "act_ak_2p_rules_tab2_sub1",
                    content = "act_ak_2p_rules_tab2_sub1_text",
                },
                {
                    title = "act_ak_2p_rules_tab2_sub2",
                    content = "act_ak_2p_rules_tab2_sub2_text",
                },
            },
        },
    }

    self.titleLanKey = "act_ak_2p_rules_title"
end

return M