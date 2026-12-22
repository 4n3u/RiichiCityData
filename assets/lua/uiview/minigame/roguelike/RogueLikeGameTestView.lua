--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/12/11 10:48:42
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)

end

function M:OnShow()

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.startBtn, self.OnClickStart)
end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClickClose()
    self:Close()
end

function M:OnClickStart()
    local uiElemsBinder = self.uiElemsBinder
    local input1 = uiElemsBinder.input1
    local input2 = uiElemsBinder.input2
    local input3 = uiElemsBinder.input3
    local role_id = tonumber(input1.text)
    local level = tonumber(input2.text)
    local difficulty = tonumber(input3.text)
    UIHelper.ShowView(UIViewDef.RogueLikeGameMain,role_id,level,difficulty)
    self:Close()
end


function M:OnClose()
end


--界面销毁
function M:OnDestroy()

end

return M
