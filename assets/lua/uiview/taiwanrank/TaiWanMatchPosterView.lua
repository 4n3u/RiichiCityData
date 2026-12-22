--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/6/3 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
    
end

function M:OnInit(viewGo)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activity_data = nil
end

function M:OnShow(activity_data)
    self.activity_data = activity_data
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goBtn, self.OnClickGo)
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
    local discord_url = "https://discord.com/channels/941185061057888347/1494534289025667162"
    CommonHelper.OpenURL(discord_url)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)    
end

return M
