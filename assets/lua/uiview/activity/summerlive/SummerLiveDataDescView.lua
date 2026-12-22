--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/6/6 11:39:33
    Comment: 
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local role_infos = {
    [10013] = {roleId = 10013,skinId = 1001303},
    [10014] = {roleId = 10014,skinId = 1001402},
    [10015] = {roleId = 10015,skinId = 1001502},
    [10009] = {roleId = 10009,skinId = 1000904}, 
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.summerLiveModel = GameModules.ModelMgr:GetModel(EModelType.SummerLiveModel)
    self.rankList = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.rankItem, self.OnInitRankItem, self.OnUpdateRankItem, self)
end

function M:OnShow(activity_id,data)
    self.activity_id = activity_id
    if data == nil then
        self.summerLiveModel:userLivePoint(self.activity_id)
    end
end

--订阅事件
function M:OnInitEvent()
   
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    ---
    Event.AddSelfListener(self, InternalEvt.userLivePoint, self.userLivePoint)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnInitRankItem(item_info)

end

function M:OnUpdateRankItem(item_info, data, data_idx)

    local elemsBinder = item_info.elemsBinder
    local point_data = data
    local role_data = role_infos[point_data.liveId]
    local color_format = data_idx == 1 and "<color=#357eeb>%s</color>" or "<color=#223561>%s</color>"
    elemsBinder.roleName.text = string.format(color_format,i18NStr["role_name_"..point_data.liveId]) 
    elemsBinder.totalTimes.text = string.format(color_format,point_data.count)
    elemsBinder.totalScore.text = string.format(color_format,point_data.point)
end

function M:OnClose()
end

function M:OnClickClose()
    
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

--界面销毁
function M:OnDestroy()
end

function M:userLivePoint(data,req_data)
    local live_point_data = self.summerLiveModel:GetLivePointData()
    if live_point_data then
        local point_list = live_point_data.list
        table.sort(point_list,function(a,b)
            local score_a = a.point
            local score_b = b.point
            return score_a > score_b
        end)
        self.rankList:UpdateListData(point_list)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tabName1.text = i18NStr.STAR_STA_TAB_1
    uiElemsBinder.tabName2.text = i18NStr.STAR_STA_TAB_2
    uiElemsBinder.tabName3.text = i18NStr.STAR_STA_TAB_3
    uiElemsBinder.title.text = i18NStr.STAR_DATA_STA
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)

end

return M
