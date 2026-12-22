--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/26
    Comment     : 周报Ms入口界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.role_idx = 1
    self.is_show = false
    self.is_destroyed = false
end

function M:OnShow(role_idx)
    local uiElemsBinder = self.uiElemsBinder
    self.is_show  = true
    self.role_idx = (role_idx == 2 or role_idx == 3) and role_idx or 1
    uiElemsBinder.rolePoster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ReportWeeklyMsEnter","center_image_role_"..self.role_idx)
    uiElemsBinder.rolePoster:SetNativeSize()
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.startGameBtn,self.OnClickStartGame)
end

function M:OnUnInitEvent()
    UITools.RemoveSelfClickHandle(self)
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    if not self.is_show or self.is_destroyed then
        return
    end
    self.is_show = false
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickStartGame()
    if not self.is_show or self.is_destroyed then
        return
    end
    local role_idx = self.role_idx
    self:Close()
    UIHelper.ShowView(UIViewDef.ReportWeeklyMsGame,role_idx)
end

function M:OnClose()
    self.is_show = false
end

function M:OnDestroy()
    self.is_show = false
    self.is_destroyed = true
    self.uiResLoaderCmptCache = nil
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.subTitle.text = i18NStr.weekly_report_canan_game_1
    uiElemsBinder.title.text    = i18NStr.weekly_report_canan_game_2
    uiElemsBinder.startTxt.text = i18NStr.weekly_report_canan_game_3

    local lan = LocalizationUtil.GetLanguage()
    local font_size = lan == LanguageType.English and 70 or 76
    uiElemsBinder.title.fontSize = font_size
end

return M
