--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/2/2 15:37:42
    Comment: 信誉系统-局内弹窗(挂机/弃赛弹窗)
]]
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.callback = nil
end

function M:OnShow(content,callback)
    self:OnRefresh(content)
    self.callback = callback
    local eventStr = UIHelper.CreateEventKey("time_out_popup");
    CommonHelper.GameFlowLog(eventStr);
end

function M:OnRefresh(content)
    self.uiElemsBinder.descText.text = content
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    --UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.sureBtn, self.OnClickClose)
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

function M:OnClickClose()
    if CommonHelper.IsInGameScene() then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        if game ~= nil then
            game:SetTableHosting(false)
        end        
    end
    local eventStr = UIHelper.CreateEventKey("time_out_popup_return");
    CommonHelper.GameFlowLog(eventStr);
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    if self.callback then
        self.callback()
    end
end

return M
