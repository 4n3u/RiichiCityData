--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/9/23 17:27:18
    Comment: ...
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()
    
end

function M:OnInit(viewGo)
    local uiElemsBinder    = self.uiElemsBinder
    self.skillMahjongModel = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
end

function M:OnShow(w_pos,card_ins)
    local uiElemsBinder = self.uiElemsBinder
    if w_pos == nil  or card_ins == nil then
        return
    end
    w_pos.y = w_pos.y + 0.2
    uiElemsBinder.rootRtf.transform.position = w_pos
    local flag = card_ins:GetFlag()
    local point = card_ins:GetPoint()

    local card_name = GameHelper.GetCardNameByFlag(flag)
    uiElemsBinder.cardName.text = card_name
    uiElemsBinder.cardPoint.text = point
    uiElemsBinder.cardEffect.text = ""

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.maskEv.onPointEvent = function()
        self:OnClickClose()
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:OnClickClose()
    self:Close()
end

--界面销毁
function M:OnDestroy()
    
end

function M:UpdateLanguage()


end

return M
