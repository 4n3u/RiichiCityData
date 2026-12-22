--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/12/01
    Comment     : 段位战详情展示配置；说明使用现有正式多语言Key。
]]
local M = {}
local function Field(field,key,format,unit_key)
    return {field = field,key = "weekly_report_rank_data_" .. key,format = format or "%.0f",unitKey = unit_key}
end
M.Bloodline = {
    Field("yakumanCnt",32),Field("countedYakumanCnt",33),Field("nagashiCnt",34),Field("doubleRiichiCnt",35),
    Field("ippatsuPct",26,"%.2f%%"),Field("uraPct",27,"%.2f%%"),Field("tsumoWinPct",28,"%.2f%%"),
    Field("maxHuFang",29),Field("maxDoraCnt",30),Field("maxHuPoints",31),
}
M.Income = {Field("winPct",37,"%.2f%%"),Field("dealInPct",38,"%.2f%%"),Field("avgWinPoints",39),
    Field("avgDealInPoints",40),Field("winEfficiency",41),Field("netEfficiency",42)}
M.RiichiTiming = {Field("riichiFirstPct",50,"%.2f%%"),Field("riichiChasePct",51,"%.2f%%"),
    Field("riichiChasedPct",52,"%.2f%%"),Field("avgRiichiRound",53,"%.2f")}
M.RiichiQuality = {Field("riichiGoodPct",55,"%.2f%%"),Field("riichiMultiPct",56,"%.2f%%")}
M.IncomeResults = {
    Field("expansionCnt",44,nil,"weekly_report_active_data_chang"),
    Field("fluctuationCnt",45,nil,"weekly_report_active_data_chang"),
    Field("lossCnt",46,nil,"weekly_report_active_data_chang"),
}
M.RiichiResults = {
    Field("riichiWinCnt",59,nil,"weekly_report_rank_data_72"),
    Field("riichiDealInCnt",60,nil,"weekly_report_rank_data_72"),
    Field("riichiDrawCnt",61,nil,"weekly_report_rank_data_72"),
    Field("riichiOtherCnt",62,nil,"weekly_report_rank_data_72"),
}
M.WinResults = {
    Field("winRiichiCnt",65,nil,"weekly_report_rank_data_72"),
    Field("winFuLouCnt",66,nil,"weekly_report_rank_data_72"),
    Field("winClosedCnt",67,nil,"weekly_report_rank_data_72"),
}
M.DealResults = {
    Field("dealInRiichiCnt",65,nil,"weekly_report_rank_data_72"),
    Field("dealInFuLouCnt",66,nil,"weekly_report_rank_data_72"),
    Field("dealInClosedCnt",71,nil,"weekly_report_rank_data_72"),
}
M.ReceiveResults = {
    Field("receiveRiichiWinnerCnt",65,nil,"weekly_report_rank_data_72"),
    Field("receiveFuLouWinnerCnt",66,nil,"weekly_report_rank_data_72"),
    Field("receiveClosedWinnerCnt",67,nil,"weekly_report_rank_data_72"),
}
M.WinPercents = {"winRiichiPct","winFuLouPct","winClosedPct"}
M.DealPercents = {"dealInRiichiPct","dealInFuLouPct","dealInClosedPct"}
M.ReceivePercents = {"receiveRiichiPct","receiveFuLouPct","receiveClosedPct"}
--与各页现有图例底图的主色一致。
M.ResultColors = {Color.New(241 / 255,189 / 255,64 / 255,1),Color.New(172 / 255,147 / 255,1,1),
    Color.New(245 / 255,132 / 255,123 / 255,1),Color.New(137 / 255,194 / 255,215 / 255,1)}
M.StyleColors = {Color.New(57 / 255,191 / 255,236 / 255,1),Color.New(112 / 255,152 / 255,244 / 255,1),
    Color.New(222 / 255,150 / 255,231 / 255,1)}
M.Tips = {
    XueTong = {
        tipBtn1 = "weekly_report_qipao_rule_des_6",
        tipBtn2 = "weekly_report_qipao_rule_des_7",
    },
    ShouZhi = {
        tipBtn1 = "weekly_report_qipao_rule_des_8",
        tipBtn2 = "weekly_report_qipao_rule_des_9",
    },
    Lizhi = {
        tipBtn1 = "weekly_report_qipao_rule_des_10",
        tipBtn2 = "weekly_report_qipao_rule_des_11",
        tipBtn3 = "weekly_report_qipao_rule_des_12",
    },
    Wind = {
        tipBtn1 = "weekly_report_qipao_rule_des_13",
        tipBtn2 = "weekly_report_qipao_rule_des_14",
    },
}
return M
