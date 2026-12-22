--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/12/23 10:28:38
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)


function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.anniversaryModel = GameModules.ModelMgr:GetModel(EModelType.AnniversaryModel)
    self.call_back = nil
end

function M:OnShow(call_back)
    self.call_back = call_back 
    self.uiElemsBinder.inputField.text = i18NStr.ACT_ANN_CHECK_IN_HOLDER
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.publishBtn,self.OnClickPublish)
    UITools.AddSelfClickHandle(self,uiElemsBinder.emojiBtn,self.OnClickEmoji)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.emojiMask,self.OnClickEmojiMask)
    for k,v in pairs(uiElemsBinder.emoji_list or {}) do
        UITools.AddSelfClickHandle(self,v,self.ClickEmojiItem,k)
    end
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

function M:OnClickClose()
    self:Close()
end

function M:OnClickEmojiMask()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.emojiMask:SetActive(false)
end

function M:OnClickPublish()
    local uiElemsBinder = self.uiElemsBinder
    local msg = uiElemsBinder.inputField.text
    if utf8.len(msg) <= 0 then
        CommonHelper.ShowTips(i18NStr.ACT_ANN_CHECK_IN_EMPTY)
        return 
    end

    if utf8.len(msg) > 40 then
        CommonHelper.ShowTips(i18NStr.ACT_ANN_CHECK_IN_MAX)
        return 
    end
    local emoji_idx = 0
    local has = string.match(msg,"%[(%d+)%]")
    if has ~= nil and tonumber(has) ~= nil and tonumber(has) > 0 and tonumber(has) < 5 then
        emoji_idx = tonumber(has)
    end
    if self.call_back then
        self.call_back(msg,emoji_idx)
        self:Close()
    end
end

function M:OnClickEmoji()

    local uiElemsBinder = self.uiElemsBinder
    local is_show = uiElemsBinder.emojiMask.activeSelf 
    uiElemsBinder.emojiMask:SetActive(not is_show)
end

function M:ClickEmojiItem(go,idx)
    local uiElemsBinder = self.uiElemsBinder
    local msg = uiElemsBinder.inputField.text
    local has = string.match(msg,"%[(%d+)%]")
    log("the has is %s",has)
    if has ~= nil and tonumber(has) ~= nil and tonumber(has) > 0 and tonumber(has) < 5 then
        CommonHelper.ShowTips(i18NStr.ACT_ANN_EMOJI_OUT_OF)
        return 
    end
    local emoji_str = string.format("[%s]",idx)
    local content = msg..emoji_str
    uiElemsBinder.inputField.text = content
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.publicTxt.text = i18NStr.ACT_ANN_TO_PUB
    uiElemsBinder.placeholder.text = i18NStr.ACT_ANN_CHECK_IN_HOLDER
end


return M
