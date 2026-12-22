local CardPoolBase = require "UIView/Draw/CardPoolBase"
local M = class(CardPoolBase)

function M:Init()
    self.mo_cur_show_type = 1
end

function M:SetActive(flag)

    if not flag then
        local elemsBinder = self.elemsBinder
        if elemsBinder.rootAnim then
            elemsBinder.rootAnim:Update(9)
        end
    end

    if flag then
        self.go:SetActive(true)
        SoundManager.PlayBgMusic(EnumDefine.SoundName.MoPoolBgm)
    else
        self.go:SetActive(false)
    end
end

function M:InitEvent()
    self.super.InitEvent(self)
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.switchBtn, self.OnClickMoSwitch)
end

function M:OnClickMoSwitch()

    self.mo_cur_show_type = self.mo_cur_show_type == 1 and 2 or 1
    local elemsBinder = self.elemsBinder
    elemsBinder.canvasGroup2:SetActive(self.mo_cur_show_type == 2)
    elemsBinder.canvasGroup1:SetActive(self.mo_cur_show_type == 1)
    local spr = self.mo_cur_show_type == 1 and "center_awakening-button_image" or "center_normal-button_image" 
    local bg = self.mo_cur_show_type == 1 and "background_mo_1" or "background_mo_2"
    elemsBinder.switchIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawMo",spr)
    elemsBinder.switchTxt.text = self.mo_cur_show_type == 1 and i18NStr.DRAW_AWAKENED_PREVIEW or i18NStr.DRAW_DEFAULT_PREVIEW
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EResType.UIBg, bg)
    elemsBinder.rootAnim:Play("")
    elemsBinder.rootAnim:Play("MoRoot_Base")
end

function M:AimationDone()
    local rootBinder = self.parent.uiElemsBinder
    if rootBinder and rootBinder.drawAnimRoot then
        rootBinder.drawAnimRoot:Play("")
        rootBinder.drawAnimRoot:Play("DrawPanel_vfx_Anima")
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local elemsBinder = self.elemsBinder
    elemsBinder.switchTxt.text = self.mo_cur_show_type == 1 and i18NStr.DRAW_AWAKENED_PREVIEW or i18NStr.DRAW_DEFAULT_PREVIEW
    elemsBinder.tipTxt.text = i18NStr.DRAW_LIMIT_ROLE_TIP 
end

return M