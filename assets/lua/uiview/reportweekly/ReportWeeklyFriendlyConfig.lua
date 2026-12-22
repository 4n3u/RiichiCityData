--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/27
    Comment     : 周报好友高光条目，按协议ruleId映射需求表的十条好友高光。
                  显示文案使用现有正式多语言Key，刷新时按当前语言读取。
]]
local M = {}

M[1] = {titleKey = "weekly_report_friend_highlight_tiaomu_title_1",contentKey = "weekly_report_friend_highlight_tiaomu_des_1",
    countField = "yakumanCnt",multiContentKey = "weekly_report_friend_highlight_tiaomu_des_1_1"}
M[2] = {titleKey = "weekly_report_friend_highlight_tiaomu_title_2",contentKey = "weekly_report_friend_highlight_tiaomu_des_2"}
M[3] = {titleKey = "weekly_report_friend_highlight_tiaomu_title_3",contentKey = "weekly_report_friend_highlight_tiaomu_des_3"}
M[4] = {titleKey = "weekly_report_friend_highlight_tiaomu_title_4",contentKey = "weekly_report_friend_highlight_tiaomu_des_4"}
M[5] = {titleKey = "weekly_report_friend_highlight_tiaomu_title_5",contentKey = "weekly_report_friend_highlight_tiaomu_des_5",countField = "winStreakCnt"}
M[6] = {titleKey = "weekly_report_friend_highlight_tiaomu_title_6",contentKey = "weekly_report_friend_highlight_tiaomu_des_6"}
M[7] = {titleKey = "weekly_report_friend_highlight_tiaomu_title_7",contentKey = "weekly_report_friend_highlight_tiaomu_des_7"}
M[8] = {titleKey = "weekly_report_friend_highlight_tiaomu_title_8",contentKey = "weekly_report_friend_highlight_tiaomu_des_8"}
M[9] = {titleKey = "weekly_report_friend_highlight_tiaomu_title_9",contentKey = "weekly_report_friend_highlight_tiaomu_des_9",countField = "bigWinCnt"}
M[10] = {titleKey = "weekly_report_friend_highlight_tiaomu_title_10",contentKey = "weekly_report_friend_highlight_tiaomu_des_10"}

return M
