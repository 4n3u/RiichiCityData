local DirectiveCardBase = require "UIView/Room/Common/DirectiveCardBase"
local M = class(DirectiveCardBase)

function M:Init()
    self.super.Init(self)
    self.is_select = false
    self.bind_wreck_call = nil
    self.hander = nil
    self.vrIdx = 0
    self:InitEvent()
end


function M:InitEvent()
    
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.go,self.OnClickCardWreck) 
end

function M:SetVrIdx(idx)
    self.vrIdx = idx
end

function M:GetVrIdx()
    return self.vrIdx
end

function M:BindWreckEvent(call_back,hander)
    self.bind_wreck_call = call_back
    self.hander = hander
end

function M:OnClickCardWreck()
    local elemsBinder = self.elemsBinder
    self.is_select = not self.is_select
    if self.bind_wreck_call then
        self.bind_wreck_call(self.hander,self.is_select,self.vrIdx,self.cardIndex)
    end
    SoundManager.Play(EnumDefine.SoundName.BtnClick, SoundType.UI)
end

function M:SetSelect(flag)
    self.is_select = flag
end

return M
