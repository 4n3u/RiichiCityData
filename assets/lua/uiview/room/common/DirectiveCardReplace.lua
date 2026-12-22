local DirectiveCardBase = require "UIView/Room/Common/DirectiveCardBase"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(DirectiveCardBase)

function M:Init()
    self.super.Init(self)
    self.is_select = false
    self.bind_pass_call = nil
    self.hander = nil
    self.can_editor = true
    self.idx = 0
    self:InitEvent()
end

function M:SetIdx(idx)
    self.idx = idx
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.go,self.OnClickCardPass) 
end

function M:BindPassEvent(call_back,hander)
    self.bind_pass_call = call_back
    self.hander = hander
end

function M:SetCanEditor(can_editor)
    self.can_editor = can_editor
end

function M:OnClickCardPass(go,is_select)
    
    if not self.can_editor then
        return
    end
    local elemsBinder = self.elemsBinder
    if is_select ~= nil then
        self.is_select = is_select
    else
        self.is_select = not self.is_select
    end
    if self.is_select then
        elemsBinder.replace:SetActive(true)
        self:SetGreenHighLight(false)
        self:SetLocalScale(cache_vec3:Set(0.7,0.7,0.7))
    else
        elemsBinder.replace:SetActive(false)
        self:SetGreenHighLight(true)
        self:SetLocalScale(cache_vec3:Set(0.75,0.75,0.75))
    end
    if self.bind_pass_call then
        self.bind_pass_call(self.hander,self.is_select,self.data.card,self.idx)
    end
    SoundManager.Play(EnumDefine.SoundName.BtnClick, SoundType.UI)
end

function M:ReSetSelect()
    
    local elemsBinder = self.elemsBinder
    self.is_select = false
    elemsBinder.replace:SetActive(false)
    self:SetGreenHighLight(true)
    self:SetLocalScale(cache_vec3:Set(0.75,0.75,0.75))
end

return M
