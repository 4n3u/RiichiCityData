--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/12/7 16:17:31
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)

local tab_clolors = {
    Color.New(39 / 255, 76 / 255, 117 / 255, 1),
    Color.New(121 / 255, 161 / 255, 187 / 255, 1),
}

--文本类型
local RichType = {
    Txt = 1,
    Img = 2
}

local tab_config = {
    [1] = EnumDefine.NoticeType.Activity,
    [2] = EnumDefine.NoticeType.System
}

local link_color = Color.New(23/ 255, 134 / 255, 219 / 255)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.mailAndNoticeModel = GameModules.ModelMgr:GetModel(EModelType.MailAndNotice)
    self.hallPopModel = GameModules.ModelMgr:GetModel(EModelType.HallPopModel)
    self.notice_classfly_tab = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.notice_list_view = SimpleListView.new(uiElemsBinder.noticeCt, uiElemsBinder.noticeItem, self.OnInitNoticeItem, self.OnUpdateNoticeItem, self)
    self.notice_datas = nil --当前的邮件数据
    self.select_tab_idx = 1 --选中的tab idx
    self.select_notice_idx = 1 --选中的公告idx
    self.is_pop_select = false --是否弹出
    self.is_auto_select = true  --自动选择
    self.catch_notice_data = {}
end

function M:OnShow(tab_type,aim_data)

    self.aim_data = aim_data
    self.is_pop_select = aim_data ~= nil
    local default_select_idx = 1
    --弹出，优先弹出活动公告
    if self.aim_data == nil then
        local act_red =  false
        local sys_red =  false
        local data = GameModules.ModelMgr:GetModel(EModelType.MailAndNotice):GetUserMessageData()
        if data and data.activityNoticeUnread and data.activityNoticeUnread > 0 then
            act_red = true
        end
        if data and data.systemNoticeUnread and data.systemNoticeUnread > 0  then
            sys_red = true
        end
        if act_red == true then
            default_select_idx = 1
        elseif sys_red == true then
            default_select_idx = 2
        end
    else
        if tab_type == EnumDefine.NoticeType.System then
            default_select_idx = 2
        end
    end
    self:OnUserMessage()
    self:OnTabChange(default_select_idx)
    self.notice_classfly_tab:SetSelect(default_select_idx)
  
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    for k,content in pairs(uiElemsBinder.content_list or {}) do
        UITools.AddSelfUrlClick(self,content, self.OnUrlClick, link_color)
        UITools.AddSelfEmailClick(self,content, self.OnEmailClick, link_color)
    end

    for k,banner in pairs(uiElemsBinder.banner_list or {}) do
        UITools.AddSelfClickHandle(self, banner.gameObject, self.OnClickBanner,k)
    end
    Event.AddSelfListener(self, NetEvt.userNotice, self.OnUserNotice)
    Event.AddSelfListener(self, NetEvt.markNoticeRead, self.OnMarkNoticeRead)
    Event.AddSelfListener(self, NetEvt.userMessage, self.OnUserMessage)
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

-------------------------------------------------------

function M:OnUserNotice(data,req_data)

    --缓存
    if req_data then
        self.catch_notice_data[req_data.noticeType] = data
    end

    local cur_tab_type = tab_config[self.select_tab_idx]
    if cur_tab_type == req_data.noticeType then
        self.notice_datas = data
        if #data > 0 then
            --弹出选中某一封公告
            if self.is_pop_select and self.aim_data then
                local idx,aim_data = self:GetAimNotice(self.aim_data.id)
                self.select_notice_idx = idx
                self.notice_list_view:UpdateListData(data)
                self.notice_list_view:ScrollTo(idx)
                self:RefreshNoticeContent(aim_data)
                self.is_pop_select = false
                self.is_auto_select = false
            elseif self.is_auto_select then
                --自动选择一封邮件
                local idx,aim_data = self:GetFirstUnreadNotice()
                self.select_notice_idx = idx
                self.notice_list_view:UpdateListData(data)
                self.notice_list_view:ScrollTo(idx)
                self:RefreshNoticeContent(aim_data)
                self.is_auto_select = false
            else
                --默认选择第一封邮件
                self.select_notice_idx = 1
                self.notice_list_view:UpdateListData(data)
                self:RefreshNoticeContent(data[1])
            end  
        else
            self.select_notice_idx = 1
            self.notice_list_view:UpdateListData({})
            self:RefreshNoticeContent(nil)
        end
    end
end

function M:GetFirstUnreadNotice()
    for k,v in pairs(self.notice_datas or {}) do
        if v and (not v.isRead) then
            return k,v 
        end
    end
    return 1,self.notice_datas[1]
end

function M:GetAimNotice(id)

    for k,v in pairs(self.notice_datas or {}) do
        if v and v.id == id then
            return k,v
        end
    end
    return 1,self.notice_datas[1]
end

function M:OnMarkNoticeRead(data,req_data)
    for _, notice_data in pairs(self.notice_datas or {}) do
        if notice_data.id == req_data.noticeId then
            notice_data.isRead = true
            self.notice_list_view:ReloadDatas()
            break
        end
    end
end

function M:OnUserMessage(data,req_data)
    local data = GameModules.ModelMgr:GetModel(EModelType.MailAndNotice):GetUserMessageData()
    if data ~= nil then
        if data.activityNoticeUnread ~= nil then
            self.uiElemsBinder.actRedPoint:SetActive(data.activityNoticeUnread > 0)
        end
        if data.systemNoticeUnread ~= nil then
            self.uiElemsBinder.sysRedPoint:SetActive(data.systemNoticeUnread > 0)
        end
    end
end

function M:OnClickClose()
    Event.Brocast(InternalEvt.ON_NOTICE_VIEW_CLOSE)
    
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnTabChange(idx,pre_idx)
    --请求数据
    self.select_tab_idx = idx
    local cfg = tab_config[idx]

    local catch_data = self.catch_notice_data[cfg]
    if catch_data == nil then
        self.mailAndNoticeModel:userNotice(cfg)
    else
        self:OnUserNotice(catch_data,{noticeType = cfg})
    end
end

function M:OnInitNoticeItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.item)
    UITools.AddSelfClickHandle(self, elemsBinder.item, self.OnClickNoticeItem, item_info)
end

function M:OnUpdateNoticeItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local is_select = self.select_notice_idx == data_idx
    local color_format = is_select and "<color=#274c75>%s</color>" or "<color=#ffffff>%s</color>" 
    local tab_title = data.tabTitle or ""
    elemsBinder.name_txt.fontSize = 36
    local limit_text = csharp.Util.GetLimitText(elemsBinder.name_txt, data.tabTitle, 366, "...")
    if limit_text ~= tab_title then
        --换行
        elemsBinder.name_txt.fontSize = 30
    else
        elemsBinder.name_txt.fontSize = 36
    end
    elemsBinder.name_txt.text = string.format(color_format,tab_title) 
    elemsBinder.redPoint:SetActive(not data.isRead)
    elemsBinder.select:SetActive(is_select)
end

function M:OnClickNoticeItem(go,item_info)
    if self.select_notice_idx ~= item_info.data_idx then
        self.select_notice_idx = item_info.data_idx
        self.notice_list_view:ReloadDatas()
        local data = item_info.data
        self:RefreshNoticeContent(data)
    end
end

--刷新公告内容显示
function M:RefreshNoticeContent(data)

    local uiElemsBinder = self.uiElemsBinder
    local data = data
    for k,content in pairs(uiElemsBinder.content_list or {}) do
        --先移走
        content.gameObject:SetActive(false)
        content.transform.parent = uiElemsBinder.freeContainer
        content.text = ""
    end
    for k,banner in pairs(uiElemsBinder.banner_list or {}) do
        --先移走
        banner.transform.parent = uiElemsBinder.freeContainer
        banner.sprite = nil
        banner.gameObject:SetActive(false)
    end
    if data == nil then
        uiElemsBinder.titleBg.gameObject:SetActive(false)
        return 
    end
    uiElemsBinder.titleBg.gameObject:SetActive(true)
    uiElemsBinder.titleTxt.text = data.title

    if data.richText ~= nil and data.richText ~= "" then
       
        local rich_json_list = Json.decode(data.richText)
        local banner_show_idx = 1
        local content_show_idx = 1
        for k,v in pairs(rich_json_list or {}) do
            if v then
                if  v.Type == RichType.Img then
                    local aim_idx = banner_show_idx
                    local banner = uiElemsBinder.banner_list[aim_idx]
                    banner.transform.parent = uiElemsBinder.content
                    banner.gameObject:SetActive(true)
                    CommonHelper.SetSpriteByURL(banner,v.Content,true)
                    banner_show_idx = aim_idx + 1
                else
                    local aim_idx = content_show_idx
                    local txt = uiElemsBinder.content_list[aim_idx]
                    txt.transform.parent = uiElemsBinder.content
                    txt.gameObject:SetActive(true)
                    txt.text = DateUtil.TransLocalTimeByStr(v.Content)
                    content_show_idx = aim_idx + 1
                end
            end
        end
    end

    --标记已读
    if data and (not data.isRead) then
        self.mailAndNoticeModel:markNoticeRead(data.id)
    end

    uiElemsBinder.scrollView.verticalNormalizedPosition = 1
end

--当前选中的公告data
function M:GetCurSelectNoticeData()
    local data = self.notice_datas
    if data then
        return data[self.select_notice_idx]
    end
end

function M:OnClickBanner(go,idx)
    local data = self:GetCurSelectNoticeData()
    if data then
        -- local view = UIViewDef.Friend
        -- UIHelper.ShowView(view)
        -- self.hallPopModel:SetJumpViewName(view.viewName)
    end
end

function M:OnUrlClick(url)
    csharp.Application.OpenURL(url)
end

function M:OnEmailClick(email)
    csharp.NativeBridge.CopyTextToClipboard(email)
    CommonHelper.ShowTips(i18NStr.NOTICE_COPY_EMAIL_TIPS)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    local names = {i18NStr.NOTICE_NEW_TAB_ACT,i18NStr.NOTICE_NEW_TAB_SYS}
    self.notice_classfly_tab:UpdateName(names)
end

return M
