--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/09/27 18:20:11
    Comment:    客服系统Emoji
]]
local UIViewBase     = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M              = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.emoji_list_view      = SimpleListView.new(uiElemsBinder.layouts, uiElemsBinder.emojiItem, self.OnInitEmojiItem, self.OnUpdateEmojiItem, self)
    self.position             = nil
    self.callback             = nil   
    self.emoji_datas          = {}
    for i = 1,42 do
        table.insert(self.emoji_datas,{ idx = i,char = "emoji_"..i,spri = "spr_"..i })
    end
end

function M:OnShow(position,callback)
    local uiElemsBinder = self.uiElemsBinder
    self.position       = position
    self.callback       = callback     
    uiElemsBinder.originGo.transform.position = self.position
    self.emoji_list_view:UpdateListData(self.emoji_datas)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.maskRay.onPointEvent = function ()
        self:OnClickClose() 
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.callback then
        self.callback()
    end
end

function M:OnInitEmojiItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickEmoji, item_info)
end

function M:OnUpdateEmojiItem(go,item_info,idx)
    local elemsBinder = item_info.elemsBinder
end

function M:OnClickEmoji(go,item_info)
    local idx = item_info.data_idx
    local char = ""
    local spr = nil
    if self.callback then
        self.callback(idx,char,spr)
    end
    self:Close()
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
