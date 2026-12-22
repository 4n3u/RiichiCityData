--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/12/08
    Comment     : 16张周报详情字段、完整多语言Key与格式配置。
]]
local M = {}
local Prefix = "weekly_report_rank_16tiles_detailed_data_"

local function Field(field,index,format)
    return {field = field,key = Prefix .. "des_" .. index,format = format or "%.2f%%"}
end

M.TitleKey = Prefix .. "title_1"
M.TabKeys = {Prefix .. "tab_1",Prefix .. "tab_2"}
M.IncomeTitleKeys = {Prefix .. "title_2",Prefix .. "title_3"}
M.DistributionTitleKey = Prefix .. "title_4"
M.OtherTitleKey = Prefix .. "title_5"
M.Income = {
    Field("winPct",3),Field("dealInPct",4),Field("avgWinPoints",5,"%.0f"),
    Field("avgDealInPoints",6,"%.0f"),Field("winEfficiency",7,"%.0f"),Field("netEfficiency",8,"%.0f"),
}
M.Distribution = {
    Field("winFuLouPct",10),Field("winClosedPct",11),Field("winDeclarePct",12),
    Field("dealInFuLouPct",13),Field("dealInClosedPct",14),Field("dealInDeclarePct",15),
}
M.Other = {
    Field("tsumoWinPct",17),Field("fuLouPct",18),Field("avgWinRound",19,"%.2f"),
    Field("maxContinueNum",20,"%.0f"),Field("maxHuFang",21,"%.0f"),Field("maxHuPoints",22,"%.0f"),
}
M.Tips = {
    ShouZhi = {
        tipBtn1 = Prefix .. "des_1",
        --专用des_2仍按终局点数描述，暂复用净收支口径一致的完整通用说明，见WR-55。
        tipBtn2 = Prefix .. "des_2",
    },
    More = {
        tipBtn1 = Prefix .. "des_9",
        tipBtn2 = Prefix .. "des_16",
    },
}

return M
