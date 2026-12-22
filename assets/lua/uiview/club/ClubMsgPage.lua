
local M               = class()
local ClubEmojiCmp    = require "UIView/Club/ClubEmojiCmp"
local ClubMsgCmp    = require "UIView/Club/ClubMsgCmp"
local ClubChatCmp     = require "UIView/Club/ClubChatCmp"
local TimerTable      = require "Common/TimerTable"
local MaxCount        = 30
local MaxDescCount    = 38
local ClubRole = {
    President     = 1, -- 社长
    VicePresident = 2, -- 副社长
    Admin         = 3, -- 管理
    Member        = 4, -- 普通社员
}

local MaxNum = 50

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.playerModel          = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.attr_eles            = {}
    self.tag_eles             = {}
    self.emojCmp              = nil
    self.msgCmp               = nil
    self.chatCmp              = nil
    self.my_club_data         = nil
    self.last_send_time       = 0
    self.is_active            = false
    self.delay_timer          = nil
    self.is_init_data         = false
    self.timerTable           = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
    self:InitChatInfo()
    self:InitData()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    for k,go  in pairs(elemsBinder.atts or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.attr_eles,ele)
    end

    for k,go  in pairs(elemsBinder.tags or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.tag_eles,ele)
    end
    self.emojCmp = ClubEmojiCmp.new(elemsBinder.emjNode,self.uiResLoaderCmptCache,self)
    self.chatCmp = ClubChatCmp.new(elemsBinder.chatNode,self.uiResLoaderCmptCache,150,580,self) 
    self.msgCmp  = ClubMsgCmp.new(elemsBinder.msgNode,self.uiResLoaderCmptCache,self)
    self.chatCmp:BindLoadCallBack(self.OnChatMsgLoad)    
    self.chatCmp:BindEndDragCallBack(self.OnChatEndDrag)
    self.chatCmp:SetEditorAble(true)
    self.timerTable = TimerTable.new()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.emojiBtn, self.OnClickEmoji)
    UITools.AddSelfClickHandle(self, elemsBinder.msgBtn, self.OnClickMsg)
    UITools.AddSelfClickHandle(self, elemsBinder.editDesBtn, self.OnClickEditDes)
    UITools.AddSelfClickHandle(self, elemsBinder.copyBtn, self.OnClickCopy)
    UITools.AddSelfClickHandle(self, elemsBinder.shareBtn, self.OnClickShare)

    Event.AddSelfListener(self, NetEvt.clubShareSetting,self.OnClubShareSetting)
    Event.AddSelfListener(self, NetEvt.clubMyInfo, self.OnClubMyInfo)
    Event.AddSelfListener(self, NetEvt.clubChatHistory, self.OnClubChatHistory)
    Event.AddSelfListener(self, NetEvt.clubChatSend, self.OnClubChatSend)
    Event.AddSelfListener(self, NetEvt.cmd_club_chat, self.OnCmdClubChat)
    Event.AddSelfListener(self, InternalEvt.club_msg_send_emoji, self.OnClubMsgSendEmoji)
    Event.AddSelfListener(self, InternalEvt.club_msg_send_text, self.OnClubMsgSendText)
    Event.AddSelfListener(self,InternalEvt.club_tab_change,self.OnClubTabChange)
 
end

function M:InitData()
    self.clubModel:CleanChatCacheMsg()
    self.clubModel:clubMyInfo()
    self.clubModel:clubChatHistory(nil,MaxNum)
end

function M:InitChatInfo()
    local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    local nick_name = self.playerModel:GetNickName()
    local head_spr = UIHelper.LoadCustomHead(user_base_data.headID,user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache)
    self.chatCmp:SetMyChatInfo(nick_name,head_spr)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
    self.is_active = flag
    if flag then
        if self.is_init_data then 
            local chat_msg_data = self.clubModel:GetChatMsg()
            self.chatCmp:SetMsgDatas(chat_msg_data,false)
        end
    end
end

function M:IsActive()
    return self.go.activeSelf
end

function M:OnClubShareSetting(data,req_data)
    local share_data = self.clubModel:GetShareData()
    if share_data == nil then
        return
    end
    local my_club_data = self.clubModel:GetMyClubData()
    UIHelper.ShowView(UIViewDef.ClubIntroduct,my_club_data,share_data)
end


function M:OnClubMsgSendEmoji(id,roleId)
    self.clubModel:clubChatSend(nil,id,roleId)
end

function M:OnClubMsgSendText(soundId,roleId,skinId,model)
    self.clubModel:clubChatSend(soundId,nil,roleId,skinId,model)
end

function M:OnClubTabChange()
    self.emojCmp:SetActive(false)
    self.msgCmp:SetActive(false)
end

function M:OnClickEmoji()
    local flag = self.emojCmp:IsActive()
    self.emojCmp:SetActive(not flag)
end

function M:OnClickMsg()
    local flag = self.msgCmp:IsActive()
    self.msgCmp:SetActive(not flag)
end

function M:OnClickShare()
    local my_club_data = self.clubModel:GetMyClubData()
    local share_data = self.clubModel:GetShareData()
    if share_data == nil then
        self.clubModel:clubShareSetting()
    else
        UIHelper.ShowView(UIViewDef.ClubIntroduct,my_club_data,share_data)
    end
  
end

function M:OnClickEditDes()
    local elemsBinder = self.elemsBinder
    UIHelper.ShowView(UIViewDef.ClubMgr)
end

function M:OnClickCopy()
    if self.my_club_data == nil then
        return
    end
    csharp.NativeBridge.CopyTextToClipboard(self.my_club_data.clubId)
    CommonHelper.ShowTips(i18NStr.CONTACT_COPY_TIPS)
end

function M:OnClubMyInfo(data,req_data)    
    local elemsBinder = self.elemsBinder
    elemsBinder.clubName.text = data.name
    elemsBinder.clubDesInput.text = data.declaration
    if data.declaration == "" then
        elemsBinder.placeHolder.gameObject:SetActive(true)
    else
        elemsBinder.placeHolder.gameObject:SetActive(false)
    end
    elemsBinder.pgVal.text = string.format("%s/%s",data.totalActivity,data.activityLimit)
    elemsBinder.pgInner.fillAmount = data.totalActivity / data.activityLimit
    elemsBinder.editDesBtn:SetActive(data.myRole < ClubRole.Admin)
    elemsBinder.clubIcon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(data.badgeId)
    self.attr_eles[1].val.text = data.clubId
    self.attr_eles[2].val.text = string.format("%s/%s",data.memberCount,data.memberLimit)
    self.attr_eles[3].val.text = data.level
    self.attr_eles[4].val.text = data.totalActivity  
    for k,ele in pairs(self.tag_eles or {}) do
        local tag_data = data.tags[k]
        if tag_data == nil then
            ele.go:SetActive(false)
        else
            ele.go:SetActive(true)
            ele.tagName.text = i18NStr["Club_Tags_"..tag_data]
        end
    end
    self.my_club_data = data

    local joinPopup = self.clubModel:GetJoinPopup()
    if joinPopup then
        UIHelper.ShowView(UIViewDef.ClubWelcome,data.name,data.badgeId)
        self.clubModel:SetJoinPopup(false)
        self.clubModel:clubJoinPopupRead()
    end
end

function M:OnChatMsgLoad(total_count,last_id)
    self.clubModel:clubChatHistory(last_id,MaxNum)
    self:SetDropRefreshState(false)
end

function M:OnChatEndDrag()
    self:SetDropRefreshState(true)
end

function M:SetDropRefreshState(state)
    local elemsBinder = self.elemsBinder
    elemsBinder.dropRefresh:SetActive(state)
end

function M:OnClubChatHistory(data,req_data)
    local chat_msg_data = self.clubModel:GetChatMsg()
    if req_data.beforeMsgId and req_data.beforeMsgId > 0 then
        self.chatCmp:LoadMsg(chat_msg_data,#data)
    else
        self.chatCmp:SetMsgDatas(chat_msg_data,false)
    end
    self:SetDropRefreshState(false)
    self.is_init_data = true
end

function M:OnClubChatSend(data,req_data)
    local elemsBinder = self.elemsBinder
    if req_data.quickId then
        --插入content
        self.msgCmp:StartCD(os.time())
    end
    
    if req_data.emojiId then
        --加入emoji
        self.emojCmp:StartCD(os.time())
    end
end

function M:OnCmdClubChat(data)
    if self:IsActive() then
        local chat_msg_data = self.clubModel:GetChatMsg()
        self.chatCmp:SetMsgDatas(chat_msg_data,true) 
    end
end

function M:StopDelayTimer()
    if self.delay_timer then
        self.delay_timer:Stop()
        self.delay_timer = nil
    end
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.clubDes.text = i18NStr.Club_Create_Title_1
    self.attr_eles[1].name.text = i18NStr.Club_Info_ID
    self.attr_eles[2].name.text = i18NStr.Club_Join_Show_List_Name_2
    self.attr_eles[3].name.text =  i18NStr.Club_Level
    self.attr_eles[4].name.text = i18NStr.Club_Rank_Activity
    elemsBinder.placeHolder.text = i18NStr.Club_Des_Null
end

function M:Destroy()
    Event.RemoveSelfListener(self)
    self.emojCmp:Destroy()
    self:StopDelayTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.msgCmp:Destroy()
end

return M