local CardPoolBase = require "UIView/Draw/CardPoolBase"
local M = class(CardPoolBase)

function M:Init()
    local elemsBinder = self.elemsBinder
    self.cur_show_type = 1 --1正常，2觉醒
    elemsBinder.awakeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawDAL","yulan_1")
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
        GameHelper.PlayPoolDefaultBGM()
        self:RefreshAnim()
    else
        self.go:SetActive(false)
    end
end

function M:InitEvent()
    self.super.InitEvent(self)
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.awakeBtn, self.OnClickDalSwitch)
end

function M:OnClickDalSwitch()
    local elemsBinder = self.elemsBinder
    self.cur_show_type = self.cur_show_type == 1 and 2 or 1
    self:RefreshAnim()
end


function M:PlayAnimation()
    local rootBinder = self.parent.uiElemsBinder
    if rootBinder and rootBinder.drawAnimRoot then
        rootBinder.drawAnimRoot:Play("")
        rootBinder.drawAnimRoot:Play("DrawPanel_vfx_Anima")
        rootBinder.drawAnimRoot:Update(0)
        rootBinder.drawAnimRoot.speed = 0
    end
    self.super.PlayAnimation(self)
end



function M:RefreshAnim()
    local elemsBinder = self.elemsBinder
    if self.cur_show_type == 1 then
        --正常状态
        for k,go in pairs(elemsBinder.wakes_node or {}) do
            go:SetActive(false)
        end
        elemsBinder.wakeTxt.text = i18NStr.AWAKEN
        elemsBinder.awakeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawDAL","yulan_1")
        elemsBinder.rootAnim:Play("")
        elemsBinder.rootAnim:Play("DalGirlRoot_Default")
    else
        --觉醒状态
        for k,go in pairs(elemsBinder.wakes_node or {}) do
            go:SetActive(true)
        end
        elemsBinder.wakeTxt.text = i18NStr.DRAW_DEFAULT_PREVIEW
        elemsBinder.awakeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawDAL","yulan_3")
        elemsBinder.rootAnim:Play("")
        elemsBinder.rootAnim:Play("DalGirlRoot_Awaken")
    end

end

function M:AimationDone()
    local rootBinder = self.parent.uiElemsBinder
    if rootBinder and rootBinder.drawAnimRoot then
        rootBinder.drawAnimRoot:Play("")
        rootBinder.drawAnimRoot:Play("DrawPanel_vfx_Anima")
        rootBinder.drawAnimRoot.speed = 1
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local elemsBinder = self.elemsBinder
    if self.cur_show_type == 1 then
        elemsBinder.wakeTxt.text =  i18NStr.AWAKEN
    else
        elemsBinder.wakeTxt.text = i18NStr.DRAW_DEFAULT_PREVIEW
    end
    for k,txt in pairs(elemsBinder.wakes_txt or {}) do
        txt.text = i18NStr.AWAKEN
    end
end

return M