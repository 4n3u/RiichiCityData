--KJ 麻雀破戒录-剧情
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(enteredGame)
    local uiElemsBinder = self.uiElemsBinder
    self.isStory2Unlocked = enteredGame == true
    uiElemsBinder.lockStory2:SetActive(not self.isStory2Unlocked)
    uiElemsBinder.playText2.gameObject:SetActive(self.isStory2Unlocked)
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.playBtn1, self.OnClickPlay1)
    UITools.AddSelfClickHandle(self,uiElemsBinder.playBtn2, self.OnClickPlay2)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:OnDestroy()

end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.image_story:SetNativeSize()
    self.uiElemsBinder.image_title:SetNativeSize()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(0.3)
end

function M:OnClickPlay1()
    CommonHelper.PlayStoryByFileName("story_801801",function ()

    end,true,true)
end

function M:OnClickPlay2()
    if not self.isStory2Unlocked then
        return
    end

    CommonHelper.PlayStoryByFileName("story_801802",function ()

    end,true,true)
end

return M
