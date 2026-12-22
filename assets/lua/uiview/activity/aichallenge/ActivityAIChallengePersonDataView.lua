--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityAIChallengePersonDataView:UIViewBase
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field conentItem UnityEngine.GameObject
---@field animator UnityEngine.Animator
---@field lBg UnityEngine.GameObject
---@field rBg UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field score_root UnityEngine.GameObject
---@field scoreItem UnityEngine.GameObject
---@field lineChart UnityEngine.GameObject



function M:OnBindVariable()
    ---@type ActivityAIChallengePersonDataView
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

---@param data userAIGameDetailStatsInfo
function M:OnShow(data)
    --self.timerTable = TimerTable.new()
    self.detailStatsInfo=data
    local round_data =data.detailStats
    if round_data ==nil then
        round_data = {}
        round_data.firstTimes = 0
        round_data.secondTimes = 0
        round_data.thirdTimes = 0
        round_data.fourthTimes = 0
        round_data.totalEndTimes = 0

        round_data.heLiZhiCount = 0
        round_data.heFuLouCount = 0
        round_data.heMoTingCount = 0
        round_data.chongLiZhiCount = 0
        round_data.chongFuLouCount = 0
        round_data.chongMoTingCount = 0
        round_data.huangLiZhiCount = 0
        round_data.huangFuLouCount = 0
        round_data.huangMoTingCount = 0

        round_data.oneFangCount = 0
        round_data.twoFangCount = 0
        round_data.threeFangCount = 0
        round_data.fourFangCount = 0
        round_data.manGuanCount = 0
        round_data.tiaoManCount = 0
        round_data.beiManCount = 0
        round_data.threeBeiManCount = 0
        round_data.addUpYiManCount = 0
        round_data.yiManCount = 0

        round_data.maxDealerCount = 0
        round_data.maxChongPoints = 0

        round_data.chiHuTotalCount = 0
        round_data.ziMoCount = 0
        round_data.huRoundTotal = 0
        round_data.liZhiChiCount = 0
        round_data.gameCount = 0
        round_data.liZhiZiMoCount = 0

        round_data.qingChiCount = 0
    end

    local average_position =  self:GetPercent((round_data.firstTimes + round_data.secondTimes * 2 + round_data.thirdTimes * 3 + round_data.fourthTimes * 4), round_data.totalEndTimes) --平均顺位
    local first_percent = self:GetPercent(round_data.firstTimes, round_data.totalEndTimes)--连对率 一位率+二位率
    local second_percent = self:GetPercent(round_data.secondTimes, round_data.totalEndTimes)
    local third_percent = self:GetPercent(round_data.thirdTimes, round_data.totalEndTimes)
    local fourth_percent = self:GetPercent(round_data.fourthTimes, round_data.totalEndTimes)
    local fangcong_percent = self:GetPercent(round_data.chongTotalCount, round_data.gameCount) --放铳率
    local lizhi_percent = self:GetPercent(round_data.existLiZhiCount, round_data.gameCount)--立直率
    local fulou_percent = self:GetPercent(round_data.existFuLouCount, round_data.gameCount)--附露率

    local hu_total_num = round_data.chiHuTotalCount + round_data.ziMoCount
    local average_changci
    local he_percent

    if hu_total_num == 0 then
        average_changci = 0
        he_percent = 0
    else
        average_changci = round_data.huRoundTotal / hu_total_num
        he_percent = (round_data.chiHuTotalCount + round_data.ziMoCount) / round_data.gameCount
    end

    local average_points
    if round_data.huTotalCount == nil or round_data.huTotalCount == 0 then
        average_points = 0
    else
        average_points = round_data.huTotalScore / round_data.huTotalCount
    end

    local average_chong_points
    if round_data.chongTotalCount == nil or round_data.chongTotalCount == 0 then
        average_chong_points = 0
    else
        average_chong_points = round_data.chongTotalScore / round_data.chongTotalCount
    end


    local l_data =
    {
        {i18NStr.PERSONAL_GAMECOUNT, round_data.totalEndTimes}, --总对局数
        {i18NStr.PROFILE_DATA_1ST_RATE, self:FormatePercentNum(first_percent)}, --1位率
        {i18NStr.PROFILE_DATA_2ND_RATE, self:FormatePercentNum(second_percent)}, --2位率
        {i18NStr.PROFILE_DATA_3RD_RATE, self:FormatePercentNum(third_percent)}, --3位率
        {i18NStr.PROFILE_DATA_4TH_RATE, self:FormatePercentNum(fourth_percent)}, --4位率
        {i18NStr.PERSONAL_AVERAGE_POSITION, self:FormateNum(average_position)}, --平均顺位
        {i18NStr.PERSONAL_LIANDUILV, self:FormatePercentNum(first_percent + second_percent)}, --连对率
    }

    local r_data=
    {
        {i18NStr.PERSONAL_HE_PERCENT, self:FormatePercentNum(he_percent)},--和牌率
        {i18NStr.PERSONAL_FANGCHONG_PERCENT, self:FormatePercentNum(fangcong_percent)}, --放铳率
        {i18NStr.PERSONAL_LIZHI_PERCENT, self:FormatePercentNum(lizhi_percent)},--立直率
        {i18NStr.PERSONAL_FULOU_PERCENT, self:FormatePercentNum(fulou_percent)}, --副露率
        {i18NStr.PERSONAL_AVERAGE_POINTS, math.floor(average_points)}, --平均打点
        {i18NStr.PERSONAL_AVERAGE_CHONG, math.floor(average_chong_points)}, --平均放铳点
        {i18NStr.PERSONAL_RENEWAL_EDIT_HIGHLIGHT_HIGHSCORE, math.floor(round_data.maxHuPoints)}, --最近大和

    }
    self:SetUserDetailInfo(self.uiElemsBinder.lBg,l_data)
    self:SetUserDetailInfo(self.uiElemsBinder.rBg,r_data)
    self:UpdataLineChartShow(self.detailStatsInfo.lastRankList)

end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:GetPercent(num , total_num)
    if num == nil then
        return 0
    end
    if total_num == nil or total_num == 0 then
        return 0
    end
    return num / total_num
end

function M:FormatePercentNum(num)
    if num == 0 then
        return "0%"
    end
    return string.format("%.2f%%", num * 100)
end

function M:FormateNum(num)
return string.format("%.2f", num)
end

function M:SetUserDetailInfo(detailBg,connectData)
    local uiElem=CommonHelper.GetUIElemBinder(detailBg)
    local connectList=uiElem.dataList

    for i = 1, #connectList do
        connectList[i]:SetActive(false)
    end

    for k,v in pairs(connectData) do
        local curConnectItem=connectList[k]
        if curConnectItem ~=nil then
            curConnectItem:SetActive(true)
            local connetLine=CommonHelper.GetUIElemBinder(curConnectItem)
            connetLine.title.text=v[1]..":"
            connetLine.value.text=v[2] or "--"
        end
    end
end

function M:UpdataLineChartShow(rankList)
    local uiElemsBinder = self.uiElemsBinder
    local lineChart = uiElemsBinder.lineChart
    --最近十场名次
    csharp.XChartHelper.ClearData(lineChart, 0)
    UIHelper.HideLeftObj(uiElemsBinder.score_root, 0)
    local special_flag_num = 0
    local lastRankList = rankList
    if not FunctionUtil.IsLuaNil(lastRankList) and #lastRankList > 0 then
        local json_data = {}
        local len = #lastRankList
        local idx = 1
        for i = len, 1, -1 do
            json_data[idx] = lastRankList[i]
            if lastRankList[i] == 1 then
                --if true then
                special_flag_num = special_flag_num + 1
                local scoreItem = UIHelper.GetChildObj(uiElemsBinder.score_root, uiElemsBinder.scoreItem, special_flag_num)
                scoreItem.transform.localPosition = Vector3.New(131 * (idx - 1)+48, -41 * (lastRankList[i] - 1)-91)
            end
            idx = idx + 1
        end
        local json_str = Json.encode(json_data)
        log("base user data line chart %s", json_str)
        csharp.XChartHelper.LoadFromJson(lineChart, 0, json_str)
        csharp.XChartHelper.RefreshChart(lineChart)
    end
end
-------------------事件-------------------------------------

function M:OnClickClose()
    self:Close();
end


return M
