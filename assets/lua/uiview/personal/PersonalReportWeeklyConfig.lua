--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/12/01
    Comment     : 周报封面显示配置；说明使用正式多语言Key。
]]
local M = {}

--复用ReportWeeklySummaryConfig.Keyword的分类，对应需求表“封面展示表情包”。
M.CategoryExpressions = {
    victory = "center_image_character_1",
    effort = "center_image_character_2",
    active = "center_image_character_3",
    fallback = "center_image_character_4",
}

M.TipKey = "weekly_report_qipao_rule_des_1"

return M
