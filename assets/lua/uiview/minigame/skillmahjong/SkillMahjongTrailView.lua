--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/07/5 14:31:59
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.free_go_list = {}
    self.effect_go  = uiElemsBinder.effectGo
    self.container = uiElemsBinder.center
end

function M:OnShow()

end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.skill_mahjong_effect_get, self.OnSkillMahjongEffectGet)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    
end

function M:OnSkillMahjongEffectGet(effect_list)
    for k,v in pairs(effect_list or {}) do
        local effect_go = self:GetOrCreateFreeEffectGo()
        local start_pos = v.start_pos
        local end_pos = v.end_pos
        effect_go:SetActive(true)
        effect_go.transform.position = start_pos
        effect_go.transform:DOMove(end_pos,0.5):OnComplete(function()
            effect_go:SetActive(false)
            table.insert(self.free_go_list,effect_go)
        end)
    end
end


function M:GetOrCreateFreeEffectGo()
    local effect_go = self.free_go_list[1]
    if effect_go then
        table.remove(self.free_go_list,1)
        return effect_go
    else      
        effect_go = FunctionUtil.newObject(self.effect_go,self.container)
        return effect_go
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()


end


return M