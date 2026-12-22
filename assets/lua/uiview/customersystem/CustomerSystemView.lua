--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/09/27 18:20:11
    Comment:    客服系统
]]
local UIViewBase      = require "Modules/UIView/UIViewBase"
local ToolBarCmp      = require "UIView/CustomerSystem/ToolBarCmp"
local AssistantCmp    = require "UIView/CustomerSystem/AssistantCmp"
local MsgCmp          = require "UIView/CustomerSystem/MsgCmp"
local ChatCmp         = require "UIView/CustomerSystem/ChatCmp"
local TabCmp          = require "UIView/CustomerSystem/TabCmp"
local CopyCmp         = require "UIView/CustomerSystem/CopyCmp"
local M               = class(UIViewBase)

local TabType = {
    Ass  = 1,   --Q&A
    Chat = 2,   --人工客服
}

local AssMsgCount = 20 --每页数据
local ChatMsgCount = 20 --每页数据

--固定的Q&A数据
local AssQAList = {
    {
        category = 1,
        content = "ASSISTANT_FAQ_TYPE_1",
        questionID = 0
    },
    {
        category = 2,
        content = "ASSISTANT_FAQ_TYPE_2",
        questionID = 0
    },
    {
        category = 3,
        content = "ASSISTANT_FAQ_TYPE_3",
        questionID = 0
    },
    {
        category = 4,
        content = "ASSISTANT_FAQ_TYPE_4",
        questionID = 0
    },
    {
        category = 5,
        content = "ASSISTANT_FAQ_TYPE_5",
        questionID = 0
    },
    {
        category = 6,
        content = "ASSISTANT_FAQ_TYPE_6",
        questionID = 0
    },
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.customerSystemModel  = GameModules.ModelMgr:GetModel(EModelType.CustomerSystemModel)    
    self.playerModel          = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.shopModel            = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.toolBarCmp           = ToolBarCmp.new(uiElemsBinder.toolBar,self.uiResLoaderCmptCache,self)
    self.tabCmp               = TabCmp.new(uiElemsBinder.tabs, 1,self.OnTabChange, self)
    self.assistantCmp         = AssistantCmp.new(uiElemsBinder.assistantNode,self.uiResLoaderCmptCache,self)
    self.assMsgCmp            = MsgCmp.new(uiElemsBinder.assNode,self.uiResLoaderCmptCache,80,680,self) 
    self.chatMsgCmp           = ChatCmp.new(uiElemsBinder.chatNode,self.uiResLoaderCmptCache,150,700,self) 
    self.copyCmp              = CopyCmp.new(uiElemsBinder.rightClickCopyPanel,self) 
    self.uiCamera             = GameModules.UIMgr:GetCamera()
    self.lang_type            = LocalizationUtil.GetLanguageCode()
    self.cur_msg_type         = nil
end

function M:OnShow(tab_type)
    self.cur_msg_type = tab_type or TabType.Ass
    self.toolBarCmp:SetEmojiAble(false)
    self.customerSystemModel:csChatInfo()
    self.customerSystemModel:faqRecordList(self.lang_type,AssMsgCount,0)
    self.assistantCmp:SetDisplayData(AssQAList)

    self.customerSystemModel:CleanQACacheMsg()
    self.customerSystemModel:CleanChatCacheMsg()

    self:InitChatInfo()
    self:RefreshConnectState()
    CommonHelper.GameFlowLog("common_online_assistant_display")
    self.customerSystemModel:csChatMsgList(self.lang_type,ChatMsgCount,0)
    self:OnMsgUnReadUpdate()

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.connectBtn, self.OnClickConnect)
    
    --组件事件
    self.toolBarCmp:BindSendCallBack(self.OnCustumerSysMsgSend)
    self.assistantCmp:BindAssCallBack(self.OnCustumerSysAssSelect)
    self.assMsgCmp:BindKeyWordCallBack(self.OnCustumerSysKeyWordSelect)
    self.assMsgCmp:BindLoadCallBack(self.OnAssMsgLoad)
    self.assMsgCmp:BindRightClickCallBack(self.OnRightClick)
    self.assMsgCmp:BindEndDragCallBack(self.OnAssEndDrag)

    self.chatMsgCmp:BindLoadCallBack(self.OnChatMsgLoad)    
    self.chatMsgCmp:BindEndDragCallBack(self.OnChatEndDrag)
    self.chatMsgCmp:BindRightClickCallBack(self.OnRightClick)

    --网络事件
    --QA
    Event.AddSelfListener(self, NetEvt.csChatInfo, self.OnCsChatInfo)
    Event.AddSelfListener(self, NetEvt.faqRecordList, self.OnFaqRecordList)
    Event.AddSelfListener(self, NetEvt.faqSubmit, self.OnFaqSubmit)
    --Chat
    Event.AddSelfListener(self, NetEvt.csChatMsgList, self.OnCsChatMsgList)
    Event.AddSelfListener(self, NetEvt.csChatConnect, self.OnCsChatConnect)
    Event.AddSelfListener(self, NetEvt.csChatSend, self.OnCsChatSend)
    Event.AddSelfListener(self, NetEvt.cmd_cs_chat_msg, self.OnCmdCsChatMsg)
    Event.AddSelfListener(self, NetEvt.msg_unread_update, self.OnMsgUnReadUpdate)
    Event.AddSelfListener(self, InternalEvt.customer_guide_trigger, self.OnCustomerGuideTrigger)
    Event.AddSelfListener(self, InternalEvt.on_guide_trigger_end, self.OnGuideTriggerEnd)

    
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
    self.assistantCmp:Destroy()
    self.assMsgCmp:Destroy()
    self.chatMsgCmp:Destroy()
    self.toolBarCmp:Destroy()
    self.tabCmp:Destroy()
    self.copyCmp:Destroy()
end

function M:InitChatInfo()
    local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    local nick_name = self.playerModel:GetNickName()
    local head_spr = UIHelper.LoadCustomHead(user_base_data.headID,user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache)
    self.chatMsgCmp:SetMyChatInfo(nick_name,head_spr)
end

function M:OnTabChange(idx,pre_idx)
    self.cur_msg_type = idx
    if self.cur_msg_type == TabType.Ass then
        self.assMsgCmp:SetActive(true)
        self.chatMsgCmp:SetActive(false)
        self.assistantCmp:SetActive(true)
    else
        self.assMsgCmp:SetActive(false)
        self.chatMsgCmp:SetActive(true)
        self.assistantCmp:SetActive(false)
        self.customerSystemModel:SetUnReadMsgCount(0)
    end
    CommonHelper.GameFlowLog("common_online_assistant_tab_click",self.cur_msg_type)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickConnect()
    local zone = DateUtil.GetLocalTimeZone()
    self.customerSystemModel:csChatConnect(self.lang_type,zone)
end

function M:OnCustumerSysMsgSend(msg)
    if self.cur_msg_type == TabType.Ass then
        self.customerSystemModel:faqSubmit(self.lang_type,msg,0,0)
    else
        self.customerSystemModel:csChatSend(self.lang_type,msg)
    end
end

function M:OnCustumerSysAssSelect(data)
    if data == nil then
        return
    end
    CommonHelper.GameFlowLog("common_online_assistant_faq_click",data.category)
    local msg = i18NStr[data.content]
    self.customerSystemModel:faqSubmit(self.lang_type,msg,data.category,data.questionID)
end

function M:OnCustumerSysKeyWordSelect(keyword,data,question_id)
    if question_id == nil then
        log("question_id is nil!")
        return
    end
    self.customerSystemModel:faqSubmit(self.lang_type,keyword,0,question_id)
end

function M:OnAssMsgLoad(total_count,last_id)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.dropRefresh:SetActive(true)
    self.customerSystemModel:faqRecordList(self.lang_type,AssMsgCount,last_id)
    self:SetDropRefreshState(false)
end

function M:OnAssEndDrag()
    self:SetDropRefreshState(true)
end

function M:OnRightClick(position,chat_msg)
    position.z = 0
    local world_pos = self.uiCamera:ScreenToWorldPoint(position)
    self.copyCmp:ShowCopy(world_pos,chat_msg)
end

function M:OnChatMsgLoad(total_count,last_id)
    self.customerSystemModel:csChatMsgList(self.lang_type,ChatMsgCount,last_id)
    self:SetDropRefreshState(false)
end

function M:OnChatEndDrag()
    self:SetDropRefreshState(true)
end

function M:OnCsChatInfo(data,req_data)
    if data.show then
        self.tabCmp:SetTabActive(2,true)
    else
        self.tabCmp:SetTabActive(2,false)
        self.cur_msg_type = TabType.Ass
    end
    self.tabCmp:SetSelect(self.cur_msg_type,true)
end

function M:RefreshConnectState()
    local uiElemsBinder = self.uiElemsBinder
    local is_connect = self.customerSystemModel:GetIsConnect()
    uiElemsBinder.connectBtn:SetActive(not is_connect)
end

function M:SetDropRefreshState(state)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.dropRefresh:SetActive(state)
end

-----------------------------------------QA----------------------------------------------------

function M:OnFaqRecordList(data,req_data)
    local qa_msg_data = self.customerSystemModel:GetQAMsg()
    if req_data.lastID > 0 then
        self.assMsgCmp:LoadMsg(qa_msg_data,#data)
    else
        self.assMsgCmp:SetMsgDatas(qa_msg_data)
    end
    self.toolBarCmp:SetEditorAble(true)
    self.assistantCmp:SetEditorAble(true)
    self.assMsgCmp:SetEditorAble(true)
    self:SetDropRefreshState(false)
end

function M:OnFaqSubmit(data,req_data)
    local qa_msg_data = self.customerSystemModel:GetQAMsg()
    self.assMsgCmp:SetMsgDatas(qa_msg_data,true)
end

-----------------------------------------CHAT----------------------------------------------------

function M:OnCsChatMsgList(data,req_data)
    local chat_msg_data = self.customerSystemModel:GetChatMsg()
    if req_data.lastID > 0 then
        self.chatMsgCmp:LoadMsg(chat_msg_data,#data)
    else
        self.chatMsgCmp:SetMsgDatas(chat_msg_data)
    end
    self.toolBarCmp:SetEditorAble(true)
    self.chatMsgCmp:SetEditorAble(true)
    self:SetDropRefreshState(false)
end

function M:OnCsChatConnect(data,ret_data)
    local chat_msg_data = self.customerSystemModel:GetChatMsg()
    local uiElemsBinder = self.uiElemsBinder
    self.chatMsgCmp:SetMsgDatas(chat_msg_data,true)
    self:RefreshConnectState()
end

function M:OnCsChatSend(data,req_data)
    local chat_msg_data = self.customerSystemModel:GetChatMsg()
    self.chatMsgCmp:SetMsgDatas(chat_msg_data,true)
end

function M:OnCmdCsChatMsg(data)
    local chat_msg_data = self.customerSystemModel:GetChatMsg()
    self.chatMsgCmp:SetMsgDatas(chat_msg_data,true)
    self:RefreshConnectState()
    if self.cur_msg_type == TabType.Chat then
        self.customerSystemModel:SetUnReadMsgCount(0)
    end
end

function M:OnMsgUnReadUpdate()
    local uiElemsBinder = self.uiElemsBinder
    local unread_count = self.customerSystemModel:GetUnReadMsgCount()
    uiElemsBinder.chatRedPoint:SetActive(unread_count > 0)
end

function M:OnCustomerGuideTrigger(flag,screen_pos)
    if screen_pos then
       local idx,data = self.assistantCmp:GetClickAssItemIdx(screen_pos)
       if idx then
          self:OnCustumerSysAssSelect(data)
       end
    end
    self.tabCmp:SetTabActive(2,flag)
end

function M:OnGuideTriggerEnd()
    self.tabCmp:SetTabActive(2,false)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.connectTxt.text = i18NStr.ASSISTANT_ENTRANCE_1
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.assistantCmp:UpdateLanguage()
    self.assMsgCmp:UpdateLanguage()
    self.tabCmp:UpdateLanguage()
    self.toolBarCmp:UpdateLanguage()
    self.chatMsgCmp:UpdateLanguage()
    self.copyCmp:UpdateLanguage()
end

return M