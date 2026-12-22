local CardPoolBase = require "UIView/Draw/CardPoolBase"
local M = class(CardPoolBase)


local lightColor2 = Color.New(162 / 255,62 / 255, 14 / 255, 1)
local lightColor1 = Color.New(175 / 255,18 / 255, 37 / 255, 1)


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
        if not SoundManager.IsPlayBgMusic(EnumDefine.SoundName.DRBgm) then
            SoundManager.PlayBgMusic(EnumDefine.SoundName.DRBgm)
        end
    else
        self.go:SetActive(false)
    end
end

function M:InitEvent()
    self.super.InitEvent(self)
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.switchBtn, self.OnClickDRSwitch)
end

function M:OnClickDRSwitch()
    self.mo_cur_show_type = self.mo_cur_show_type == 1 and 2 or 1
    local elemsBinder = self.elemsBinder
    elemsBinder.canvasGroup2:SetActive(self.mo_cur_show_type == 2)
    elemsBinder.canvasGroup1:SetActive(self.mo_cur_show_type == 1)
    local spr = self.mo_cur_show_type == 1 and "yulan_2" or "yulan_4"
    local bg = self.mo_cur_show_type == 1 and "DRlinkgeBg1" or "DRlinkgeBg2"
    elemsBinder.switchIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DRLinkagePool",spr)
    elemsBinder.switchTxt.gameObject:SetActive(self.mo_cur_show_type == 1)
    elemsBinder.switchTxt2.gameObject:SetActive(self.mo_cur_show_type == 2)
    elemsBinder.switchTxt.text = self.mo_cur_show_type == 1 and i18NStr.DRAW_AWAKENED_PREVIEW or i18NStr.DRAW_DEFAULT_PREVIEW
    elemsBinder.switchTxt2.text = self.mo_cur_show_type == 1 and i18NStr.DRAW_AWAKENED_PREVIEW or i18NStr.DRAW_DEFAULT_PREVIEW
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EResType.UIBg, bg)
    elemsBinder.rootAnim:Play("")
    elemsBinder.rootAnim:Play("DRFemale_Base")
end

function M:AimationDone()
    local rootBinder = self.parent.uiElemsBinder
    if rootBinder and rootBinder.drawAnimRoot then
        rootBinder.drawAnimRoot:Play("")
        rootBinder.drawAnimRoot:Play("DRFemale_Special")
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local elemsBinder = self.elemsBinder
    elemsBinder.switchTxt.text = self.mo_cur_show_type == 1 and i18NStr.DRAW_AWAKENED_PREVIEW or i18NStr.DRAW_DEFAULT_PREVIEW
    elemsBinder.switchTxt2.text = self.mo_cur_show_type == 1 and i18NStr.DRAW_AWAKENED_PREVIEW or i18NStr.DRAW_DEFAULT_PREVIEW
    --elemsBinder.tipTxt.text = i18NStr.DRAW_LIMIT_ROLE_TIP
end

return M