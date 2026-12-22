--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/11/17 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.simulatedModel = GameModules.ModelMgr:GetModel(EModelType.SimulatedModel)
    self.data = nil
    self.cur_time = 0
end

function M:OnShow(data)
    self.data = data
    self.cur_time = os.time()
    self:RefreshInfo()
    SoundManager.PlayWithPath(EResType.Audios_minigame,"money",SoundType.UIBg)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    Event.Brocast(InternalEvt.simulated_day_close)
    SoundManager.PlayWithPath(EResType.Audios_minigame,"start",SoundType.UIBg)
end

--界面销毁
function M:OnDestroy()

end

function M:RefreshInfo()
    local data = self.data
    if data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.dayNum.text = data.leftDays
    local money_name = i18NStr.act_xmas2023_game_att_009
    local soc_name = i18NStr.act_xmas2023_game_att_007
    uiElemsBinder.moneyVal.text = money_name.." +"..data.salary
    uiElemsBinder.socialVal.text = soc_name.." +"..data.socialChange
end
----------------------------------------------------------------------

function M:OnClickClose()
    local now = os.time()
    if now - self.cur_time <= 2 then
        return
    end
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.dayTxt.text =  i18NStr.act_xmas2023_game_day_word
    uiElemsBinder.lessTxt.text = i18NStr.act_xmas2023_game_day_less
    uiElemsBinder.houseTxt.text = i18NStr.act_xmas2023_game_end_tips_002
    uiElemsBinder.jobTxt.text = i18NStr.act_xmas2023_game_end_tips_001
    uiElemsBinder.title.text = i18NStr.act_xmas2023_game_end_tips
end

return M
