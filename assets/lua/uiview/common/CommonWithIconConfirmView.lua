--[[
    Copyright(c) HappyWoods
    Creator     : chase.chen
    Date        : 2023/2/28 16:25:47
    Comment: 通用的二次带Icon確認框
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(title1,title2,itemInfo,ok_cb, cancle_cb, close_cb, ok_txt, cancle_txt, hide_close_btn,hide_cancel,isShowTips)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title_txt1.text = title1
    local item_config = Configuration.item_config[itemInfo.itemID];
    if item_config ~= nil then
       uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_config.icon);
    end
    uiElemsBinder.title_txt2.text = "x"..itemInfo.num.." "..title2;
    self.ok_cb = ok_cb
    self.cancle_cb = cancle_cb
    self.close_cb = close_cb
    if hide_close_btn then
        uiElemsBinder.closeBtn:SetActive(false)
    end
    if hide_cancel then
        uiElemsBinder.cancleBtn:SetActive(false)
    end
    if ok_txt ~= nil then
        uiElemsBinder.confirm_txt.text = ok_txt
    end
    if cancle_txt ~= nil then
        uiElemsBinder.cancle_txt.text = cancle_txt
    end
    uiElemsBinder.tips.gameObject:SetActive(isShowTips == true)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancleBtn, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickConfirmBtn()
    local ok_cb = self.ok_cb
    self:Close()
    if ok_cb ~= nil then
        ok_cb()
    end
end

function M:OnClickClose()
    local close_cb = self.close_cb
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    if close_cb ~= nil then
        close_cb()
    end
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    
    uiElemsBinder.confirm_txt.text = i18NStr.COMMON_NAME_YES
    uiElemsBinder.cancle_txt.text = i18NStr.COMMON_NAME_NO
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M

