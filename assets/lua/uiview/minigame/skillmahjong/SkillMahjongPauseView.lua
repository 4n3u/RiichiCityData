--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/05 14:31:59
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)

    self.in_game = false
end

function M:OnShow(in_game)
    local uiElemsBinder = self.uiElemsBinder
    self.in_game = in_game
    if self.in_game then
        uiElemsBinder.endBtn:SetActive(false)
    else
        uiElemsBinder.endBtn:SetActive(true)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.exitBtn, self.OnClickExit)
    UITools.AddSelfClickHandle(self, uiElemsBinder.endBtn, self.OnClickEnd)
    UITools.AddSelfClickHandle(self, uiElemsBinder.keepBtn, self.OnClickKeep)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRule)
    UITools.AddSelfClickHandle(self, uiElemsBinder.bookBtn, self.OnClickBook)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickExit()
    Event.Brocast(InternalEvt.skill_mahjong_game_ctrl,1)
    self:Close()
end

function M:OnClickEnd()
    Event.Brocast(InternalEvt.skill_mahjong_game_ctrl,2)
    self:Close()
end

function M:OnClickKeep()
    Event.Brocast(InternalEvt.skill_mahjong_game_ctrl,3)
    self:Close()
end

function M:OnClickRule()

    UIHelper.ShowView(UIViewDef.SkillMahjongGuide)
end

function M:OnClickBook()
    UIHelper.ShowView(UIViewDef.SkillMahjongBook)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.nameTxt1.text = i18NStr.act_4anniv_game_btn_009
    uiElemsBinder.nameTxt2.text = i18NStr.act_4anniv_game_btn_010
    uiElemsBinder.nameTxt3.text = i18NStr.act_4anniv_game_btn_011
    uiElemsBinder.nameTxt4.text = i18NStr.act_4anniv_game_btn_012
    uiElemsBinder.nameTxt5.text = i18NStr.act_4anniv_game_btn_013
end


return M