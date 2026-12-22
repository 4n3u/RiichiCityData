--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/05/11 17:27:18
    Comment:      pause view
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(game_end_data)
    local uiElemsBinder = self.uiElemsBinder
    if game_end_data == nil then
        self:Close()
        return
    end
    uiElemsBinder.totalScore.text = game_end_data.score
    uiElemsBinder.comboCount.text = game_end_data.combo
    uiElemsBinder.score[1].text = game_end_data.perfect
    uiElemsBinder.score[2].text = game_end_data.great
    uiElemsBinder.score[3].text = game_end_data.miss
    SoundManager.PlayWithRole(10034,1003406,0,7017, SoundType.Voice)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.againBtn, self.OnClickAgain)
    UITools.AddSelfClickHandle(self, uiElemsBinder.exitBtn, self.OnClickExit)   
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

function M:OnClickAgain()
    UIHelper.HideView(UIViewDef.AierXiRhythmGameMain)
    UIHelper.ShowView(UIViewDef.AierXiRhythmGameMain,true)
    self:Close()
end

function M:OnClickExit()
    Event.Brocast(InternalEvt.aierxi_music_game_ctrl,2)
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.aginTxt.text = i18NStr.modeling_game_btn_005
    uiElemsBinder.exitTxt.text = i18NStr.modeling_game_btn_002
end

return M
