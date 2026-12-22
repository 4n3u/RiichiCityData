--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/10/21 14:31:59
    Comment: 
]]
local UIViewBase      = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local TabUnRead       = require "UIView/StarChat/TabUnRead"
local AdBookPage      = require "UIView/StarChat/AdBookPage"
local GroupPage       = require "UIView/StarChat/GroupPage"
local SpacePage       = require "UIView/StarChat/SpacePage"
local ChatMsgPage     = require "UIView/StarChat/ChatMsgPage"
local DynamicPage     = require "UIView/StarChat/DynamicPage"   
local InfoPage        = require "UIView/StarChat/InfoPage"   
local PrivatePage     = require "UIView/StarChat/PrivatePage"   
local CollectPage     = require "UIView/StarChat/CollectPage"   
local M               = class(UIViewBase)

local StarChatPageType = EnumDefine.StarChatPageType
local TabType = {
    AdBook  = 1,
    Group   = 2,
    Space   = 3
}

function M:ctor()
    
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.starChatModel  = GameModules.ModelMgr:GetModel(EModelType.StarChatModel)
    self.redTreeModel   = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    self.tabs           = MultiToggleComp.new(uiElemsBinder.tabs, 1, nil, self.OnChangeTab, self)
    self.adBookPage     = AdBookPage.new(uiElemsBinder.adBookPage,self.uiResLoaderCmptCache,self)
   
    self.groupPage      = GroupPage.new(uiElemsBinder.groupPage,self.uiResLoaderCmptCache,self)
    self.spacePage      = SpacePage.new(uiElemsBinder.spacePage,self.uiResLoaderCmptCache,self)
    self.chatMsgPage    = ChatMsgPage.new(uiElemsBinder.chatMsgPage,self.uiResLoaderCmptCache,self)
    self.dynamicPage    = DynamicPage.new(uiElemsBinder.dynamicPage,self.uiResLoaderCmptCache,self)
    self.infoPage       = InfoPage.new(uiElemsBinder.infoPage,self.uiResLoaderCmptCache,self)
    self.privatePage    = PrivatePage.new(uiElemsBinder.privatePage,self.uiResLoaderCmptCache,self)
    self.collectPage    = CollectPage.new(uiElemsBinder.collectPage,self.uiResLoaderCmptCache,self)

    self.adBookPage:SetContainer(uiElemsBinder.maskFree,uiElemsBinder.maskRtf)
    self.spacePage:SetContainer(uiElemsBinder.maskFree,uiElemsBinder.maskRtf)
    self.chatMsgPage:SetContainer(uiElemsBinder.maskFree,uiElemsBinder.maskRtf)
    self.dynamicPage:SetContainer(uiElemsBinder.maskFree,uiElemsBinder.maskRtf)
    self.infoPage:SetContainer(uiElemsBinder.maskFree,uiElemsBinder.maskRtf)
    self.privatePage:SetContainer(uiElemsBinder.maskFree,uiElemsBinder.maskRtf)
    self.collectPage:SetContainer(uiElemsBinder.maskFree,uiElemsBinder.maskRtf)
    self.groupPage:SetContainer(uiElemsBinder.maskFree,uiElemsBinder.maskRtf)
    --注册红点
    self:RegisterRed(RedEnumDefine.RedName.StarChatAdBook,uiElemsBinder.reds[1])
    self:RegisterRed(RedEnumDefine.RedName.StarChatGroup,uiElemsBinder.reds[2])
    self:RegisterRed(RedEnumDefine.RedName.StarChatSpace,uiElemsBinder.reds[3])
    self.is_debug = false
end

function M:OnShow(tab_type)
    local default_tab = tab_type or TabType.AdBook
    self:OnChangeTab(default_tab)
    self.starChatModel:CleanAllNotice()
end

-- 
--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    Event.AddSelfListener(self,InternalEvt.star_chat_page_open,self.OnStarChatPageOpen)
    Event.AddSelfListener(self, NetEvt.chatRoomEntrance, self.OnChatRoomEntrance)
    Event.AddSelfListener(self,InternalEvt.star_chat_debug_play,self.OnStarChatDebugPlay)
end

--取消订阅时间
function M:OnUnInitEvent()

    Event.RemoveSelfListener(self)
end

function M:OnClose()
    
    self.starChatModel:SetIsDebug(false)
    self.starChatModel:chatRoomEntrance()
end

--界面销毁
function M:OnDestroy()
    self.adBookPage:Destroy()
    self.groupPage:Destroy()
    self.spacePage:Destroy()
    self.chatMsgPage:Destroy()
    self.dynamicPage:Destroy()
    self.infoPage:Destroy()
    self.privatePage:Destroy()
end

function M:OnChangeTab(idx,pre_idx)
    self.adBookPage:SetActive(idx == TabType.AdBook)
    self.groupPage:SetActive(idx == TabType.Group)
    self.spacePage:SetActive(idx == TabType.Space)

    if idx == TabType.AdBook then
      self.adBookPage:RequestData()
    end

    if idx == TabType.Group then
        self.groupPage:RequestData()
    end

    if idx == TabType.Space then
        self.spacePage:RequestData()
    end
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("starLink_close_click")
    self:Close()
end

function M:OnStarChatSpace(data)
    self.dynamicPage:SetActive(true)
    self.dynamicPage:SetData(data)
end

function M:OnStarChatPageOpen(page,arg1,arg2)

    if page == StarChatPageType.ChatMsgPage then
        self.chatMsgPage:SetActive(true)
        self.chatMsgPage:SetData(arg1,arg2)
    end

    if page == StarChatPageType.DynamicPage then
        self.dynamicPage:SetActive(true)
        self.dynamicPage:SetData(arg1)
    end

    if page == StarChatPageType.InfoPage then
        self.infoPage:SetActive(true)
        self.infoPage:SetData(arg1,arg2)
    end

    if page == StarChatPageType.PrivatePage then
        self.privatePage:SetActive(true)
        self.privatePage:SetData(arg1)
    end

    if page == StarChatPageType.CollectPage then
        self.collectPage:SetActive(true)
    end

end

function M:OnChatRoomChat(data,req_data)
    self.chatMsgPage:SetActive(true)
    self.chatMsgPage:SetData(data,false)
end

function M:OnChatRoomEntrance(data,req_data)

    
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    
    local names = {
        [1] = i18NStr.starlink_head_1,
        [2] = i18NStr.starlink_head_2,
        [3] = i18NStr.starlink_head_3
    }

    for k, go in pairs(uiElemsBinder.tabs or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.nameNormal.text = names[k] 
        ele.nameSelect.text = names[k]
    end

    self.adBookPage:UpdateLanguage()
    self.groupPage:UpdateLanguage()
    self.spacePage:UpdateLanguage()
    self.chatMsgPage:UpdateLanguage()
    self.dynamicPage:UpdateLanguage()
    self.infoPage:UpdateLanguage()
    self.privatePage:UpdateLanguage()
end



-- 调试相关
----------------------------------------------------------------------
function M:SetI18Cfg(cfg)
    self.i18Cfg = cfg
end


function M:OnStarChatDebugPlay(data)

    self.starChatModel:SetIsDebug(true)
    self.starChatModel:SetDebugData(data)
    self.chatMsgPage:SetActive(true)
    self.chatMsgPage:Debug(data)
end

return M
