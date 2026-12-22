--菜单
local PageBase   = require "UIView/KindFungus/PageBase"
local M          = class(PageBase)

function M:Init()
    self.super.Init(self)
    local elemsBinder = self.elemsBinder
    elemsBinder.phoneTime.text = DateUtil.FormatServerTimeHM(os.time())
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.photoBtn, self.OnClickPhoto)
    UITools.AddSelfClickHandle(self, elemsBinder.knowBtn, self.OnClickKnow)
    UITools.AddSelfClickHandle(self, elemsBinder.chatBtn, self.OnClickChat)
    UITools.AddSelfClickHandle(self, elemsBinder.newBtn, self.OnClickNew)
    UITools.AddSelfClickHandle(self, elemsBinder.gameBtn, self.OnClickGame)
end

function M:SetStarChatActive(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.chatBtn:SetActive(flag)
end

function M:OnClickPhoto(go)
    
    Event.Brocast(InternalEvt.on_phone_jump_page,4)
end

function M:OnClickKnow(go)
    Event.Brocast(InternalEvt.on_phone_jump_page,3)
end

function M:OnClickChat(go)

    Event.Brocast(InternalEvt.on_phone_jump_page,8)
end

function M:OnClickNew()
    Event.Brocast(InternalEvt.on_phone_jump_page,7)
end

function M:OnClickGame()
    Event.Brocast(InternalEvt.on_phone_jump_page,6)
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.photoTxt.text = "相册"
    elemsBinder.knowTxt.text  = i18NStr.act_4th_phone_database_title
    elemsBinder.chatTxt.text  = "StarLink"
    elemsBinder.newTxt.text   = "绘芽子的来了哦"
    elemsBinder.gameTxt.text  = "麻雀一番街"
    elemsBinder.title.text    = i18NStr.act_4th_phone_quote_title
    elemsBinder.toDayTxt.text = "Never gonna give you up" 
end

return M








