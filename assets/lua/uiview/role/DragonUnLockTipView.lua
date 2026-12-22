--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/01/02 10:48:42
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.cur_time = 0
end

function M:OnShow(content)
    local uiElemsBinder = self.uiElemsBinder
    self.cur_time = os.time()
    uiElemsBinder.unlockAlert:SetActive(false)
    uiElemsBinder.unlockAlert:SetActive(true)
    SoundManager.Play("role_charging_unlocktips", SoundType.UI)
    uiElemsBinder.desc.text =  content 
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickMask)
end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClose()
    if self.call_back then
        self.call_back(self.cur_select_model)
    end
end

function M:OnClickMask()
    if os.time() - self.cur_time > 1 then
       self:Close()
    end
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder

end

return M
