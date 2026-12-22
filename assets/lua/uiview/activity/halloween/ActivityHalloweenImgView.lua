--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/9/22 11:04:30
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local function get_time_str(timestamp)
    return os.date("%m/%d  %H:%M", timestamp)
end

local function get_time_str2(timestamp)
    return os.date("%m/%d", timestamp)

end

local get_goods_short_name= function(origin_name,split_char)
    if origin_name == nil  then
        return 
    end
    local names = string.split(origin_name, split_char)
    if #names > 1 then
        local res = names[2]
        for i = 3,#names do
            res = res..split_char..names[i]
        end
      return  FormatUtil.Trim(res) 
    end
    return names[1]
end

function M:ctor()
end

function M:OnInit(viewGo)
end

function M:OnShow(activity_data)
    if activity_data then

        self.activity_data = activity_data
        local uiElemsBinder = self.uiElemsBinder
        local curTime = activity_data.currentTime
        local endTime = activity_data.endTime
        if uiElemsBinder.timeDesc1 ~= nil then
            uiElemsBinder.timeDesc1.text = i18NStr.ACTIVITY_TIME_ROUND
        end
        if uiElemsBinder.timeDesc2 ~= nil then
            uiElemsBinder.timeDesc2.text = i18NStr.EXCHANGE_TIME_ROUND
        end
        
        -- body
        if uiElemsBinder.timeTxt ~= nil then
            uiElemsBinder.timeTxt.text = string.format("%s - %s", get_time_str2(activity_data.startTime), get_time_str(activity_data.endTime))          
        end
        if uiElemsBinder.exTime ~= nil then
            uiElemsBinder.exTime.text = string.format("%s - %s",get_time_str2(activity_data.receiveStartTime),get_time_str(activity_data.receiveEndTime))          
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    local item_ids = {16011,15026,14032}
    UITools.AddSelfClickHandle(self,uiElemsBinder.go_btn,self.OnClickImg)
    UITools.AddSelfClickHandle(self,uiElemsBinder.bg,self.OnClickImg)
    for k,v in pairs(uiElemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(v)
        local short_name = i18NStr["item_name_"..item_ids[k]]
        local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "・"
        short_name = get_goods_short_name(short_name,split_char)
        ele.shopName.text = short_name
        UITools.AddSelfClickHandle(self,ele.goodsItem,self.OnClickGoods,item_ids[k]) 
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickGo()

    CommonHelper.GameFlowLog("activity_sweet_activity_click")
    UIHelper.ShowView(UIViewDef.ActivityHalloweenMain,self.activity_data)
end

function M:OnClickImg()
    self:OnClickGo()
end

function M:OnClickGoods(go,id)
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = 1}, go.transform.position)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
