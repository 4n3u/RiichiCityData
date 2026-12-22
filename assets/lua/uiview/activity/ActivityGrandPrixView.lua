--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/9/22 11:04:30
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local rewardList = {{itemID=10007,num=10},{itemID=10025,num=300}}
local function get_time_str(timestamp)
    return os.date("%Y/%m/%d", timestamp)
end

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.itemBinders = {};
    for k,v in pairs(self.uiElemsBinder.itemList) do
        self.itemBinders[k] = CommonHelper.GetUIElemBinder(v)
    end
end

function M:OnShow(activity_data)
    if activity_data then
        local uiElemsBinder = self.uiElemsBinder
        for k,v in pairs(self.uiElemsBinder.itemList) do
            local binder = self.itemBinders[k]
            local reward = rewardList[k]
            if reward ~= nil then
                v:SetActive(true)
                UITools.AddSelfClickHandle(self, binder.go, self.OnClickIcon, k)
                local cfg_item = Configuration.item_config[reward.itemID]
                binder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
                binder.icon:SetNativeSize()
                binder.num.text = reward.num
            else
                v:SetActive(false)
            end
        end
        -- local start_time = activity_data.startTime
        -- local rec_end_time = activity_data.receiveEndTime
        -- local time_desc = string.format("%s~%s",get_time_str(start_time),get_time_str(rec_end_time))
        -- uiElemsBinder.timeDes.text = time_desc
    end
end

function M:OnClickIcon(go, k)
    UIHelper.ShowView(UIViewDef.ItemTips, rewardList[k], go.transform.position)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.activityImg,self.OnClickImg)
    UITools.AddSelfClickHandle(self,uiElemsBinder.goSign,self.OnClickImg)
    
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

function M:OnClickGo()
    UIHelper.ShowView(UIViewDef.TournamentOffice)
end

function M:OnClickImg()
    self:OnClickGo()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
   
end

return M
