--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/9/27 18:50:54
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)
--有些物品需要判断活动显示不同的获取方式
local specialJump = {
    [13074]={EnumDefine.ActivityType.NewbieRoleGiveAway,399001},--活动类型，活动Id
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.getway_list = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.getWayItem, self.OnInitGetWayItem, self.OnUpdateGetWayItem, self)
    self.item_id = nil
end

function M:OnShow(item_id)
    self.item_id = item_id
    local item_cfg = Configuration.item_config[item_id]
    if item_cfg then
        local _getways = self:GetResultWays(item_id,item_cfg.getways)
        self.getway_list:UpdateListData(_getways)
    end
end

function M:GetResultWays(item_id,_getways)
    if specialJump[item_id] then
        ---@type ActivityModel
        local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
        local activity_data = activityModel:GetActivityData(specialJump[item_id][1])
        if activity_data then
            return {specialJump[item_id][2]};
        end
    end
    return _getways;
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnInitGetWayItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.goBtn, self.OnClickGo, item_info)
end

function M:OnUpdateGetWayItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.getWayName.text = string.format("%s",i18NStr["item_get_ways_"..data])
    elemsBinder.goTxt.text = i18NStr.BAG_GO_TO_GET
end

function M:OnClickClose()
    
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickGo(go,item_info)
    local data = item_info.data
    if data then
        local config = Configuration.item_config[self.item_id]
        ItemHelper.ItemGetWayJump(data,self.item_id,config.getwayParam)
        self:OnClickClose()
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.BAG_GET_WAY
end


return M
