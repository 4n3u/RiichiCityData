--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/10/16 14:24:23
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local Director = require "UIView/KindFungus/Director"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.call_back = nil
    self.story_config = nil
end

--剧本，其他配置
function M:OnShow(story_config,call_back)
    self.call_back = call_back
    self.story_config = story_config
    self:RefreshDisplay()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancelBtn, self.OnClickCancel)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:OnDestroy()

end

function M:RefreshDisplay()
    
    if self.story_config == nil then
        return
    end
    local story_config = self.story_config
    local uiElemsBinder = self.uiElemsBinder
    local title_key = story_config.title or ""
    local title_ct = i18NStr[title_key]
    local desc_key = story_config.desc or ""
    local desc_ct = i18NStr[desc_key]
    uiElemsBinder.subTitle.text = title_ct
    uiElemsBinder.content.text = desc_ct
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickOk()
    self:Close()
    if self.call_back then
        self.call_back()
    end
end

function M:OnClickCancel()
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_QUEREN
    uiElemsBinder.cancelTxt.text = i18NStr.COMMON_NAME_QUXIAO
    uiElemsBinder.title.text = i18NStr.story_window_skip_title
    uiElemsBinder.skipTip.text = i18NStr.story_window_skip_tip
end

return M
