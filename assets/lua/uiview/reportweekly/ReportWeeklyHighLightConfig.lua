--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/27
    Comment     : 周报高光条目，协议编号与正式多语言编号按实际条目对应。
                  服务端已完成条目选取，客户端不重新计算优先级。
]]
local M = {}

M.Hand = {
    [1] = "weekly_report_highlight_danju_title_1",
    [2] = "weekly_report_highlight_danju_title_2",
    [3] = "weekly_report_highlight_danju_title_3",
    [4] = "weekly_report_highlight_danju_title_4",
    [5] = "weekly_report_highlight_danju_title_5",
    [6] = "weekly_report_highlight_danju_title_6",
    [7] = "weekly_report_highlight_danju_title_7",
    [8] = "weekly_report_highlight_danju_title_8",
    [9] = "weekly_report_highlight_danju_title_9",
    [10] = "weekly_report_highlight_danju_title_10",
    [11] = "weekly_report_highlight_danju_title_11",
    [12] = "weekly_report_highlight_danju_title_12",
    [13] = "weekly_report_highlight_danju_title_13",
    [14] = "weekly_report_highlight_danju_title_14",
    [15] = "weekly_report_highlight_danju_title_15",
    [16] = "weekly_report_highlight_danju_title_16",
    [17] = "weekly_report_highlight_danju_title_17",
    [18] = "weekly_report_highlight_danju_title_18",
    [19] = "weekly_report_highlight_danju_title_19",
    [20] = "weekly_report_highlight_danju_title_20",
    [21] = "weekly_report_highlight_danju_title_21",
    [22] = "weekly_report_highlight_danju_title_22",
    [23] = "weekly_report_highlight_danju_title_23",
    [24] = "weekly_report_highlight_danju_title_24",
    [25] = "weekly_report_highlight_danju_title_25",
    [26] = "weekly_report_highlight_danju_title_26",
    [27] = "weekly_report_highlight_danju_title_27",
    [28] = "weekly_report_highlight_danju_title_28",
    [29] = "weekly_report_highlight_danju_title_29",
    [30] = "weekly_report_highlight_danju_title_30",
    [31] = "weekly_report_highlight_danju_title_31",
    [32] = "weekly_report_highlight_danju_title_32",
    [33] = "weekly_report_highlight_danju_title_33",
    [34] = "weekly_report_highlight_danju_title_34",
    [35] = "weekly_report_highlight_danju_title_35",
    [36] = "weekly_report_highlight_danju_title_36",
    [37] = "weekly_report_highlight_danju_title_37",
    [38] = "weekly_report_highlight_danju_title_38",
    [39] = "weekly_report_highlight_danju_title_39",
    [40] = "weekly_report_highlight_danju_title_40",
    [41] = "weekly_report_highlight_danju_title_41",
    [42] = "weekly_report_highlight_danju_title_42",
    [43] = "weekly_report_highlight_danju_title_43",
    [44] = "weekly_report_highlight_danju_title_44",
    [45] = "weekly_report_highlight_danju_title_45",
    [46] = "weekly_report_highlight_danju_title_46",
    [47] = "weekly_report_highlight_danju_title_47",
    [48] = "weekly_report_highlight_danju_title_48",
    [49] = "weekly_report_highlight_danju_title_49",
    [50] = "weekly_report_highlight_danju_title_50",
    [51] = "weekly_report_highlight_danju_title_51",
    [52] = "weekly_report_highlight_danju_title_52",
    [53] = "weekly_report_highlight_danju_title_53",
    [54] = "weekly_report_highlight_danju_title_54",
    [55] = "weekly_report_highlight_danju_title_57",
    [56] = "weekly_report_highlight_danju_title_58",
    [57] = "weekly_report_highlight_danju_title_59",
    [58] = "weekly_report_highlight_danju_title_60",
    [59] = "weekly_report_highlight_danju_title_61",
    [60] = "weekly_report_highlight_danju_title_62",
    [61] = "weekly_report_highlight_danju_title_63",
    [62] = "weekly_report_highlight_danju_title_64",
    [63] = "weekly_report_highlight_danju_title_65",
    [64] = "weekly_report_highlight_danju_title_66",
    [65] = "weekly_report_highlight_danju_title_67",
    [66] = "weekly_report_highlight_danju_title_68",
    [67] = "weekly_report_highlight_danju_title_69",
    [68] = "weekly_report_highlight_danju_title_70",
    [69] = "weekly_report_highlight_danju_title_71",
}

M.Room = {
    [1] = {titleKey = "weekly_report_highlight_danchang_title_1",contentKey = "weekly_report_highlight_danchang_des_1"},
    [2] = {titleKey = "weekly_report_highlight_danchang_title_2",contentKey = "weekly_report_highlight_danchang_des_2"},
    [3] = {titleKey = "weekly_report_highlight_danchang_title_3",contentKey = "weekly_report_highlight_danchang_des_3"},
    [4] = {titleKey = "weekly_report_highlight_danchang_title_4",contentKey = "weekly_report_highlight_danchang_des_4"},
    [5] = {titleKey = "weekly_report_highlight_danchang_title_5",contentKey = "weekly_report_highlight_danchang_des_5"},
    [6] = {titleKey = "weekly_report_highlight_danchang_title_6",contentKey = "weekly_report_highlight_danchang_des_6"},
    [7] = {titleKey = "weekly_report_highlight_danchang_title_7",contentKey = "weekly_report_highlight_danchang_des_7"},
    [8] = {titleKey = "weekly_report_highlight_danchang_title_8",contentKey = "weekly_report_highlight_danchang_des_8"},
    [9] = {titleKey = "weekly_report_highlight_danchang_title_9",contentKey = "weekly_report_highlight_danchang_des_9"},
    [10] = {titleKey = "weekly_report_highlight_danchang_title_10",contentKey = "weekly_report_highlight_danchang_des_10"},
    [11] = {titleKey = "weekly_report_highlight_danchang_title_11",contentKey = "weekly_report_highlight_danchang_des_11"},
    [12] = {titleKey = "weekly_report_highlight_danchang_title_12",contentKey = "weekly_report_highlight_danchang_des_12"},
    [13] = {titleKey = "weekly_report_highlight_danchang_title_13",contentKey = "weekly_report_highlight_danchang_des_13"},
    [14] = {titleKey = "weekly_report_highlight_danchang_title_14",contentKey = "weekly_report_highlight_danchang_des_14"},
    [15] = {titleKey = "weekly_report_highlight_danchang_title_15",contentKey = "weekly_report_highlight_danchang_des_15"},
    [16] = {titleKey = "weekly_report_highlight_danchang_title_16",contentKey = "weekly_report_highlight_danchang_des_16"},
    [17] = {titleKey = "weekly_report_highlight_danchang_title_17",contentKey = "weekly_report_highlight_danchang_des_17"},
    [18] = {titleKey = "weekly_report_highlight_danchang_title_17",contentKey = "weekly_report_highlight_danchang_des_17"},
    [19] = {titleKey = "weekly_report_highlight_danchang_title_18",contentKey = "weekly_report_highlight_danchang_des_18"},
    [20] = {titleKey = "weekly_report_highlight_danchang_title_19",contentKey = "weekly_report_highlight_danchang_des_19"},
    [21] = {titleKey = "weekly_report_highlight_danchang_title_20",contentKey = "weekly_report_highlight_danchang_des_20"},
}

M.Week = {
    [1] = {titleKey = "weekly_report_highlight_week_title_1",contentKey = "weekly_report_highlight_week_des_1"},
    [2] = {titleKey = "weekly_report_highlight_week_title_2",contentKey = "weekly_report_highlight_week_des_2"},
    [3] = {titleKey = "weekly_report_highlight_week_title_3",contentKey = "weekly_report_highlight_week_des_3"},
    [4] = {titleKey = "weekly_report_highlight_week_title_4",contentKey = "weekly_report_highlight_week_des_4"},
    [5] = {titleKey = "weekly_report_highlight_week_title_5",contentKey = "weekly_report_highlight_week_des_5"},
    [6] = {titleKey = "weekly_report_highlight_week_title_6",contentKey = "weekly_report_highlight_week_des_6"},
    [7] = {titleKey = "weekly_report_highlight_week_title_7",contentKey = "weekly_report_highlight_week_des_7"},
    [8] = {titleKey = "weekly_report_highlight_week_title_8",contentKey = "weekly_report_highlight_week_des_8"},
    [9] = {titleKey = "weekly_report_highlight_week_title_9",contentKey = "weekly_report_highlight_week_des_9"},
    [10] = {titleKey = "weekly_report_highlight_week_title_10",contentKey = "weekly_report_highlight_week_des_10"},
    [11] = {titleKey = "weekly_report_highlight_week_title_11",contentKey = "weekly_report_highlight_week_des_11"},
}

--接收原始等级，避免调用方提前截断星数；完整格式化各语言模板。
function M.FormatPromotion(mode,level)
    --星级模板的参数顺序均为模式、星数，与普通英文模板不同。
    if level > 21 then
        return string.format(i18NStr.weekly_report_highlight_week_des_4_1,mode,level - 21)
    end
    local stage = i18NStr["STAGE_NAME_" .. level] or ""
    local text = i18NStr[M.Week[4].contentKey]
    if LocalizationUtil.GetLanPrefix() == "_en" then
        return string.format(text,stage,mode)
    end
    return string.format(text,mode,stage)
end

return M
