--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/30
    Comment     : 周报关键词与宜忌，编号对应需求表行序。
                  配置保存正式多语言Key，界面刷新时读取当前语言；不重新选取条目。
]]
local M = {Keyword = {},Fortune = {}}

M.Keyword[1] = {titleKey = "weekly_report_weeklykey_title_1",contentKey = "weekly_report_weeklykey_des_1"}
M.Keyword[2] = {titleKey = "weekly_report_weeklykey_title_2",contentKey = "weekly_report_weeklykey_des_2"}
M.Keyword[3] = {titleKey = "weekly_report_weeklykey_title_3",contentKey = "weekly_report_weeklykey_des_3"}
M.Keyword[4] = {titleKey = "weekly_report_weeklykey_title_4",contentKey = "weekly_report_weeklykey_des_4"}
M.Keyword[5] = {titleKey = "weekly_report_weeklykey_title_5",contentKey = "weekly_report_weeklykey_des_5"}
M.Keyword[6] = {titleKey = "weekly_report_weeklykey_title_6",contentKey = "weekly_report_weeklykey_des_6"}
M.Keyword[7] = {titleKey = "weekly_report_weeklykey_title_7",contentKey = "weekly_report_weeklykey_des_7"}
M.Keyword[8] = {titleKey = "weekly_report_weeklykey_title_8",contentKey = "weekly_report_weeklykey_des_8"}
M.Keyword[9] = {titleKey = "weekly_report_weeklykey_title_9",contentKey = "weekly_report_weeklykey_des_9"}
M.Keyword[10] = {titleKey = "weekly_report_weeklykey_title_10",contentKey = "weekly_report_weeklykey_des_10"}
M.Keyword[11] = {titleKey = "weekly_report_weeklykey_title_11",contentKey = "weekly_report_weeklykey_des_11"}
M.Keyword[12] = {titleKey = "weekly_report_weeklykey_title_12",contentKey = "weekly_report_weeklykey_des_12"}
M.Keyword[13] = {titleKey = "weekly_report_weeklykey_title_13",contentKey = "weekly_report_weeklykey_des_13"}
M.Keyword[14] = {titleKey = "weekly_report_weeklykey_title_14",contentKey = "weekly_report_weeklykey_des_14"}
M.Keyword[15] = {titleKey = "weekly_report_weeklykey_title_15",contentKey = "weekly_report_weeklykey_des_15"}
M.Keyword[16] = {titleKey = "weekly_report_weeklykey_title_16",contentKey = "weekly_report_weeklykey_des_16"}
M.Keyword[17] = {titleKey = "weekly_report_weeklykey_title_17",contentKey = "weekly_report_weeklykey_des_17"}
M.Keyword[18] = {titleKey = "weekly_report_weeklykey_title_18",contentKey = "weekly_report_weeklykey_des_18"}
M.Keyword[19] = {titleKey = "weekly_report_weeklykey_title_19",contentKey = "weekly_report_weeklykey_des_19"}
M.Keyword[20] = {titleKey = "weekly_report_weeklykey_title_20",contentKey = "weekly_report_weeklykey_des_20"}
M.Keyword[21] = {titleKey = "weekly_report_weeklykey_title_21",contentKey = "weekly_report_weeklykey_des_21"}
M.Keyword[22] = {titleKey = "weekly_report_weeklykey_title_22",contentKey = "weekly_report_weeklykey_des_22"}
M.Keyword[23] = {titleKey = "weekly_report_weeklykey_title_23",contentKey = "weekly_report_weeklykey_des_23"}
M.Keyword[24] = {titleKey = "weekly_report_weeklykey_title_24",contentKey = "weekly_report_weeklykey_des_24"}
M.Keyword[25] = {titleKey = "weekly_report_weeklykey_title_25",contentKey = "weekly_report_weeklykey_des_25"}
M.Keyword[26] = {titleKey = "weekly_report_weeklykey_title_26",contentKey = "weekly_report_weeklykey_des_26"}
M.Keyword[27] = {titleKey = "weekly_report_weeklykey_title_27",contentKey = "weekly_report_weeklykey_des_27"}
M.Keyword[28] = {titleKey = "weekly_report_weeklykey_title_28",contentKey = "weekly_report_weeklykey_des_28"}
M.Keyword[29] = {titleKey = "weekly_report_weeklykey_title_29",contentKey = "weekly_report_weeklykey_des_29"}
M.Keyword[30] = {titleKey = "weekly_report_weeklykey_title_30",contentKey = "weekly_report_weeklykey_des_30"}
M.Keyword[31] = {titleKey = "weekly_report_weeklykey_title_31",contentKey = "weekly_report_weeklykey_des_31"}
M.Keyword[32] = {titleKey = "weekly_report_weeklykey_title_32",contentKey = "weekly_report_weeklykey_des_32"}
M.Keyword[33] = {titleKey = "weekly_report_weeklykey_title_33",contentKey = "weekly_report_weeklykey_des_33"}
M.Keyword[34] = {titleKey = "weekly_report_weeklykey_title_34",contentKey = "weekly_report_weeklykey_des_34"}
M.Keyword[35] = {titleKey = "weekly_report_weeklykey_title_35",contentKey = "weekly_report_weeklykey_des_35"}
M.Keyword[36] = {titleKey = "weekly_report_weeklykey_title_36",contentKey = "weekly_report_weeklykey_des_36"}
M.Keyword[37] = {titleKey = "weekly_report_weeklykey_title_37",contentKey = "weekly_report_weeklykey_des_37"}

--分类沿用需求表；效果图仅作为四类关键词配色的参考。
for idx,keyword in ipairs(M.Keyword) do
    keyword.category = idx <= 10 and "victory" or idx <= 23 and "effort" or idx <= 31 and "active" or "fallback"
end

M.Fortune[1] = {advisableKey = "weekly_report_yunshi_yi_1",avoidKey = "weekly_report_yunshi_ji_1"}
M.Fortune[2] = {advisableKey = "weekly_report_yunshi_yi_2",avoidKey = "weekly_report_yunshi_ji_2"}
M.Fortune[3] = {advisableKey = "weekly_report_yunshi_yi_3",avoidKey = "weekly_report_yunshi_ji_3"}
M.Fortune[4] = {advisableKey = "weekly_report_yunshi_yi_4",avoidKey = "weekly_report_yunshi_ji_4"}
M.Fortune[5] = {advisableKey = "weekly_report_yunshi_yi_5",avoidKey = "weekly_report_yunshi_ji_5"}
M.Fortune[6] = {advisableKey = "weekly_report_yunshi_yi_6",avoidKey = "weekly_report_yunshi_ji_6"}
M.Fortune[7] = {advisableKey = "weekly_report_yunshi_yi_7",avoidKey = "weekly_report_yunshi_ji_7"}
M.Fortune[8] = {advisableKey = "weekly_report_yunshi_yi_8",avoidKey = "weekly_report_yunshi_ji_8"}
M.Fortune[9] = {advisableKey = "weekly_report_yunshi_yi_9",avoidKey = "weekly_report_yunshi_ji_9"}
M.Fortune[10] = {advisableKey = "weekly_report_yunshi_yi_10",avoidKey = "weekly_report_yunshi_ji_10"}
M.Fortune[11] = {advisableKey = "weekly_report_yunshi_yi_11",avoidKey = "weekly_report_yunshi_ji_11"}
M.Fortune[12] = {advisableKey = "weekly_report_yunshi_yi_12",avoidKey = "weekly_report_yunshi_ji_12"}
M.Fortune[13] = {advisableKey = "weekly_report_yunshi_yi_13",avoidKey = "weekly_report_yunshi_ji_13"}
M.Fortune[14] = {advisableKey = "weekly_report_yunshi_yi_14",avoidKey = "weekly_report_yunshi_ji_14"}
M.Fortune[15] = {advisableKey = "weekly_report_yunshi_yi_15",avoidKey = "weekly_report_yunshi_ji_15"}
M.Fortune[16] = {advisableKey = "weekly_report_yunshi_yi_16",avoidKey = "weekly_report_yunshi_ji_16"}
M.Fortune[17] = {advisableKey = "weekly_report_yunshi_yi_17",avoidKey = "weekly_report_yunshi_ji_17"}
M.Fortune[18] = {advisableKey = "weekly_report_yunshi_yi_18",avoidKey = "weekly_report_yunshi_ji_18"}
M.Fortune[19] = {advisableKey = "weekly_report_yunshi_yi_19",avoidKey = "weekly_report_yunshi_ji_19"}
M.Fortune[20] = {advisableKey = "weekly_report_yunshi_yi_20",avoidKey = "weekly_report_yunshi_ji_20"}
M.Fortune[21] = {advisableKey = "weekly_report_yunshi_yi_21",avoidKey = "weekly_report_yunshi_ji_21"}
M.Fortune[22] = {advisableKey = "weekly_report_yunshi_yi_22",avoidKey = "weekly_report_yunshi_ji_22"}
M.Fortune[23] = {advisableKey = "weekly_report_yunshi_yi_23",avoidKey = "weekly_report_yunshi_ji_23"}
M.Fortune[24] = {advisableKey = "weekly_report_yunshi_yi_24",avoidKey = "weekly_report_yunshi_ji_24"}
M.Fortune[25] = {advisableKey = "weekly_report_yunshi_yi_25",avoidKey = "weekly_report_yunshi_ji_25"}
M.Fortune[26] = {advisableKey = "weekly_report_yunshi_yi_26",avoidKey = "weekly_report_yunshi_ji_26"}
M.Fortune[27] = {advisableKey = "weekly_report_yunshi_yi_27",avoidKey = "weekly_report_yunshi_ji_27"}
M.Fortune[28] = {advisableKey = "weekly_report_yunshi_yi_28",avoidKey = "weekly_report_yunshi_ji_28"}
M.Fortune[29] = {advisableKey = "weekly_report_yunshi_yi_29",avoidKey = "weekly_report_yunshi_ji_29"}
M.Fortune[30] = {advisableKey = "weekly_report_yunshi_yi_30",avoidKey = "weekly_report_yunshi_ji_30"}
M.Fortune[31] = {advisableKey = "weekly_report_yunshi_yi_31",avoidKey = "weekly_report_yunshi_ji_31"}
M.Fortune[32] = {advisableKey = "weekly_report_yunshi_yi_32",avoidKey = "weekly_report_yunshi_ji_32"}
M.Fortune[33] = {advisableKey = "weekly_report_yunshi_yi_33",avoidKey = "weekly_report_yunshi_ji_33"}
M.Fortune[34] = {advisableKey = "weekly_report_yunshi_yi_34",avoidKey = "weekly_report_yunshi_ji_34"}
M.Fortune[35] = {advisableKey = "weekly_report_yunshi_yi_35",avoidKey = "weekly_report_yunshi_ji_35"}
M.Fortune[36] = {advisableKey = "weekly_report_yunshi_yi_36",avoidKey = "weekly_report_yunshi_ji_36"}

return M
