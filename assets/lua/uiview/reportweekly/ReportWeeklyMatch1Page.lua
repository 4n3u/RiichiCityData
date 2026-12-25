--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 段位战信息1
]]
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local HorizontalCompareBarChartCmp = require "UIView/ReportWeekly/HorizontalCompareBarChartCmp"
local M = class(ReportWeeklyPageBase)

--从顶部顺时针排列，与雷达底图和items2的顺序一致。
local Dimensions = {
    {field = "attackScore",peer = "peerAttackScore",key = "weekly_report_rank_data_9"},
    {field = "defenseScore",peer = "peerDefenseScore",key = "weekly_report_rank_data_10"},
    {field = "stabilityScore",peer = "peerStabilityScore",key = "weekly_report_rank_data_14"},
    {field = "luckScore",peer = "peerLuckScore",key = "weekly_report_rank_data_11"},
    {field = "techniqueScore",peer = "peerTechniqueScore",key = "weekly_report_rank_data_12"},
    {field = "agilityScore",peer = "peerAgilityScore",key = "weekly_report_rank_data_13"},
}

local Rank_Tip_Keys = {[4] = "weekly_report_qipao_rule_des_3",[3] = "weekly_report_qipao_rule_des_4",[16] = "weekly_report_qipao_rule_des_5"}
local Radar_Enter_Duration = 0.5
local Radar_Change_Duration = 0.3

local function SameScores(first,second)
    if not first or not second then
        return false
    end
    for idx = 1,#Dimensions do
        if first[idx] ~= second[idx] then
            return false
        end
    end
    return true
end

function M:Init()
    self.barChartCmp = HorizontalCompareBarChartCmp.new(self.elemsBinder.barChartGo,self)
    self.barChartCmp:SetAnimationActive(false)
    self.mode = 4
    self.player_count = 4
    self.tag_eles = {}
    self.radar_dots = {}
    self.radar_entered = false
    self.radar_rtf = self.elemsBinder.radarChart:GetComponent("RectTransform")
    self.elemsBinder.dotTmp:SetActive(false)
    UITools.AddDimensionsChange(self.radar_rtf.gameObject,function()
        if self.radar_scores and not self.is_destroyed then
            self:RefreshRadarDots()
        end
    end)
    for idx,go in ipairs(self.elemsBinder.items2) do
        self.tag_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    self:RefreshData()
end

--容器切玩法会先取消选中；这次隐藏让柱图和雷达保留当前姿态，随后从此处过渡。
function M:OnBeforeModeChange(mode)
    self.keep_chart_pose = self.is_selected and mode ~= self.mode
end

function M:SetMode(mode)
    if self.is_destroyed or (mode ~= 4 and mode ~= 3 and mode ~= 16) then
        return false
    end
    self.mode = mode
    self:RefreshData()
    self.keep_chart_pose = nil
    return true
end

function M:RefreshData()
    if self.is_destroyed then
        return
    end
    local data = self.reportWeeklyModel:GetRankModeData(self.mode)
    local ele = self.elemsBinder
    self.has_data = data ~= nil and data.panel.roomCnt > 0
    ele.contentRoot:SetActive(self.has_data)
    ele.empty:SetActive(not self.has_data)
    local empty_key = self.mode == 4 and 4 or self.mode == 3 and 5 or 6
    ele.content1.text = i18NStr["weekly_report_rank_des_" .. empty_key]
    ele.content2.text = ""
    ele.detailBtn:SetActive(self.has_data)
    ele.sgTagSub1.gameObject:SetActive(self.has_data and data.panel.rankPeerState == 0)
    ele.sgTagSub2.gameObject:SetActive(self.has_data and data.panel.rankPeerState == 0)
    csharp.XChartHelper.ClearData(ele.radarChart,0)
    if not self.has_data then
        self:StopRadarAnimation()
        self.radar_target_scores = nil
        self.radar_scores = nil
        self.radar_mode = self.mode
        csharp.XChartHelper.ClearData(ele.radarChart,1)
        for _,rtf in ipairs(self.radar_dots) do
            rtf.gameObject:SetActive(false)
        end
        ele.sgTagName1.text,ele.sgTagSub1.text = "",""
        ele.sgTagName2.text,ele.sgTagSub2.text = "",""
        self.barChartCmp:Clear()
        csharp.XChartHelper.RefreshChart(ele.radarChart)
        return
    end
    local panel = data.panel
    local peer_known = panel.rankPeerState == 0
    ele.sgTagName1.text = i18NStr.weekly_report_rank_data_7 .. ": " .. string.format("%.2f",panel.avgRankDisplay)
    ele.sgTagName2.text = i18NStr.weekly_report_rank_data_15 .. ": " .. string.format("%d",panel.averageScore)
    ele.sgTagSub1.text = peer_known and (i18NStr.weekly_report_rank_data_8 .. ": " .. string.format("%.2f",panel.peerAvgRankDisplay)) or ""
    ele.sgTagSub2.text = peer_known and (i18NStr.weekly_report_rank_tab_1 .. ": " .. string.format("%d",panel.peerAverageScore)) or ""
    local values = {}
    self.player_count = self.mode == 3 and 3 or 4
    for idx = 1,self.player_count do
        values[idx] = {id = idx,name = i18NStr["weekly_report_rank_data_" .. idx],
            myValue = panel["rank" .. idx .. "Pct"],
            averageValue = peer_known and panel["peerRank" .. idx .. "Pct"] or nil}
    end
    --组件按双方实际百分数计算坐标轴，沿用已实现的15%留白及最多5段规则。
    self.barChartCmp:SetData(values)
    ele.tag1_1:SetActive(true)
    ele.tag1_2:SetActive(peer_known)
    --本人六维随本模式场数展示；同段位顺位和六维共用rankPeerState。
    ele.tag2_1:SetActive(true)
    ele.tag2_2:SetActive(peer_known)
    local own_scores,peer_scores = {},{}
    for idx,dimension in ipairs(Dimensions) do
        self.tag_eles[idx].val.text = tostring(math.floor(panel[dimension.field] + 0.5))
        own_scores[idx] = panel[dimension.field]
        peer_scores[idx] = panel[dimension.peer]
    end
    if peer_known then
        self:LoadRadarData(0,peer_scores)
    end
    self:RefreshRadar(own_scores)
end

function M:RefreshRadar(scores)
    local changed = self.radar_mode ~= self.mode or not SameScores(self.radar_target_scores,scores)
    self.radar_target_scores = scores
    if self.is_selected and self.parent.is_show then
        if not self.radar_entered then
            self.radar_entered = true
            self:PlayRadarAnimation(Radar_Enter_Duration,true)
        elseif changed then
            self:PlayRadarAnimation(Radar_Change_Duration,false)
        else
            --文字或相同回包只刷新当前姿态，不重启动画。
            self:DrawRadar(self.radar_scores)
        end
    elseif not self.radar_entered then
        --相邻页预览不提前播放进场动画。
        self:DrawRadar({0,0,0,0,0,0})
    elseif self.radar_mode ~= self.mode then
        self:DrawRadar(self.radar_scores or {0,0,0,0,0,0})
    else
        self:StopRadarAnimation()
        self:DrawRadar(scores)
    end
end

--当前显示值同时驱动图形与圆点，网格、文字和同段位虚线保持固定。
function M:DrawRadar(scores)
    self.radar_scores = scores
    self:LoadRadarData(1,scores)
    self:RefreshRadarDots()
    csharp.XChartHelper.RefreshChart(self.elemsBinder.radarChart)
end

function M:PlayRadarAnimation(duration,from_center)
    self:StopRadarAnimation()
    local target = self.radar_target_scores
    local start,display = {},{}
    for idx = 1,#Dimensions do
        start[idx] = from_center and 0 or (self.radar_scores and self.radar_scores[idx] or 0)
        display[idx] = start[idx]
    end
    self.radar_mode = self.mode
    self:DrawRadar(display)
    if SameScores(start,target) then
        return
    end
    self.radar_tween = csharp.Util.DOTweenFloatTo(function(progress)
        for idx = 1,#Dimensions do
            display[idx] = start[idx] + (target[idx] - start[idx]) * progress
        end
        self:DrawRadar(display)
    end,0,1,duration):SetEase(csharp.Ease.OutCubic):SetUpdate(true):OnComplete(function()
        self.radar_tween = nil
        self:DrawRadar(target)
    end)
end

function M:StopRadarAnimation()
    if self.radar_tween then
        self.radar_tween:Kill(false)
        self.radar_tween = nil
    end
end

function M:RefreshRadarDots()
    local rect,pivot = self.radar_rtf.rect,self.radar_rtf.pivot
    --与当前Radar配置一致：居中、radius=0.5、六轴范围0～100，从顶部顺时针排列。
    local radius = math.min(rect.width,rect.height) * 0.5
    local center_x,center_y = (0.5 - pivot.x) * rect.width,(0.5 - pivot.y) * rect.height
    for idx,score in ipairs(self.radar_scores) do
        local rtf = self.radar_dots[idx]
        if not rtf then
            local go = FunctionUtil.newObject(self.elemsBinder.dotTmp,self.elemsBinder.dotTmp.transform.parent)
            go:GetComponent("Image").raycastTarget = false
            rtf = go:GetComponent("RectTransform")
            self.radar_dots[idx] = rtf
        end
        local angle = (idx - 1) * math.pi / 3
        local distance = radius * score / 100
        rtf.position = self.radar_rtf:TransformPoint(Vector3.New(center_x + math.sin(angle) * distance,
            center_y + math.cos(angle) * distance,0))
        rtf.gameObject:SetActive(true)
    end
end

function M:LoadRadarData(index,values)
    --与PersonalDataView相同的数据入口。当前XCharts解析器需要两个内层数组，
    --重复同一组顶点以保留完整六维，避免首尾值被当成标量数组解析。
    --XCharts 按系统区域解析数字。用无小数点的科学计数法保留动画精度，避免小数点被当作千位分隔符。
    local scores = {}
    for idx,value in ipairs(values) do
        local score = math.max(0,math.min(100,value))
        --例如 12.345678 先放大为整数 12345678，再用 e-6 表示除以 1000000。
        local scaledScore = math.floor(score * 1000000 + 0.5)
        scores[idx] = scaledScore .. "e-6"
    end
    local row = "[" .. table.concat(scores,",") .. "]"
    csharp.XChartHelper.LoadFromJson(self.elemsBinder.radarChart,index,"[" .. row .. "," .. row .. "]")
end

--保留独立柱图测试/调试入口；正式展示由RefreshData从模型更新。
function M:SetBarChartData(datas,player_count)
    if self.is_destroyed then
        return false
    end
    if datas ~= nil and type(datas) ~= "table" then
        return false
    end
    if player_count ~= nil and player_count ~= 3 and player_count ~= 4 then
        return false
    end
    local count = player_count or (datas and #datas == 3 and 3 or 4)
    local values = {}
    if datas ~= nil and #datas > 0 then
        for idx = 1,count do
            local data = datas[idx]
            if data ~= nil and type(data) ~= "table" then
                return false
            end
            values[idx] = data or {id = idx}
        end
    end
    if not self.barChartCmp:SetData(values) then
        return false
    end
    self.player_count = count
    return true
end

function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.elemsBinder.detailBtn,self.OnClickDetail)
end

function M:OnClickDetail()
    if self.is_destroyed or not self.is_selected or not self.parent.is_show or not self.has_data then
        return
    end
    local view = self.mode == 16 and UIViewDef.ReportWeeklyTaiDetail or UIViewDef.ReportWeeklyMatchDetail
    UIHelper.ShowView(view,self.mode)
end

function M:OnClickTipBtn(go,tip_key)
    if not self.has_data then
        return
    end
    self.super.OnClickTipBtn(self,go,tip_key)
end

function M:GetTipContent(tip_key)
    return i18NStr[Rank_Tip_Keys[self.mode]]
end

function M:OnShow()
    self:RefreshData()
    self.barChartCmp:SetAnimationActive(true)
end

function M:OnHide()
    self.barChartCmp:SetAnimationActive(false,self.keep_chart_pose)
    self:StopRadarAnimation()
    if self.radar_target_scores and not self.keep_chart_pose then
        self.radar_mode = self.mode
        self:DrawRadar(self.radar_target_scores)
    end
    self.keep_chart_pose = nil
end

function M:OnClose()
    self.barChartCmp:ResetAnimation()
    self:StopRadarAnimation()
    self.radar_entered = false
end

function M:OnDestroy()
    self:StopRadarAnimation()
    UITools.AddDimensionsChange(self.radar_rtf.gameObject,nil)
    for _,rtf in ipairs(self.radar_dots) do
        FunctionUtil.destroy(rtf.gameObject)
    end
    self.radar_dots,self.radar_scores,self.radar_rtf = nil,nil,nil
    self.radar_target_scores = nil
    self.barChartCmp:Destroy()
    self.barChartCmp = nil
    self.tag_eles = nil
end

function M:UpdateLanguage()
    local ele = self.elemsBinder
    ele.title1.text = i18NStr.weekly_report_rank_title_3
    ele.title2.text = i18NStr.weekly_report_rank_title_4
    ele.detailText.text = i18NStr.weekly_report_active_data_bnt_details
    ele.nameData1_1.text = i18NStr.weekly_report_rank_data_5
    ele.nameData1_2.text = i18NStr.weekly_report_rank_data_6
    ele.nameData2_1.text = i18NStr.weekly_report_rank_data_5
    ele.nameData2_2.text = i18NStr.weekly_report_rank_data_6
    for idx,dimension in ipairs(Dimensions) do
        self.tag_eles[idx].name.text = i18NStr[dimension.key]
    end
    self:RefreshData()
end

return M
