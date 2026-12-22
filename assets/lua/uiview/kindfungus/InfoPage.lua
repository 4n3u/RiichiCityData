--个人信息
local PageBase   = require "UIView/KindFungus/PageBase"
local M          = class(PageBase)

function M:Init()
    local elemsBinder = self.elemsBinder
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.backBtn,self.OnClickBack) 
end

function M:OnClickBack()
    self:SetActive(false)
end

function M:SetData(data)
    local elemsBinder = self.elemsBinder
    elemsBinder.name.text = i18NStr[data.name]
    elemsBinder.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(data.head)
    elemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadStarLinkBg(data.bg)
    elemsBinder.desc.text = i18NStr[data.sign or ""]
end

return M