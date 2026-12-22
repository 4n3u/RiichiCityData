--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/02/08 12:16:31
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIListView = require "UIView/Common/UIListView"
local M = class(UIViewBase)

local cache_vec3 = Vector3.New(0, 0, 0)

local tab_clolors = {
    Color.New(39 / 255, 76 / 255, 117 / 255, 1),
    Color.New(121 / 255, 161 / 255, 187 / 255, 1),
}

local tab_config = {
    [1] = EnumDefine.MailType.Common, --普通邮件
    [2] = EnumDefine.MailType.Collection --珍藏邮件
}

local get_mail_type_idx = function(mail_type)
    for k,v in pairs(tab_config or {}) do
        if v == mail_type then
            return k
        end
    end
    return 1
end

local mail_sender_config = {
    [1] = {
        name = "Dora·Dora",
        icon = "mail_left_icon1"
    },
    [2] = {
        name = "Dora·Dora",
        icon = "mail_left_icon3"
    },
    [3] = {
        name = "Dora·Dora",
        icon = "mail_left_icon2"
    },
    [4] = {
        name = "Dora·Dora",
        icon = "mail_left_icon4"
    },
}
local link_color = Color.New(23/ 255, 134 / 255, 219 / 255)
local max_mail_count = 1000 --最大邮件数

local get_mail_time_des = function(timestamp)
    return os.date("%Y-%m-%d  %H:%M:%S", timestamp)
end

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type MailAndNoticeModel
    self.mailAndNoticeModel = GameModules.ModelMgr:GetModel(EModelType.MailAndNotice)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.hallPopModel = GameModules.ModelMgr:GetModel(EModelType.HallPopModel)
    self.mail_classfly_tab = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.mail_list_view = UIListView.new(uiElemsBinder.mailList, self.OnInitMailItem, self.OnUpdateMailItem, self)
    self.mail_list_view:AddDragLoad(self.OnDragLoad, nil, self.OnDragToEnd)
    self.reward_list_view = SimpleListView.new(uiElemsBinder.awardContent, uiElemsBinder.awardItem, self.OnInitRewardItem, self.OnUpdateRewardItem, self)

    self.mail_datas = nil
    self.select_mail_idx = nil --当前选中的邮件
    self.select_mail_type = nil  --当前选中的tab
    self.show_aim = true
    self.mail_catch_datas = {}
end

function M:OnShow(mail_type)
    local tab_idx = get_mail_type_idx(mail_type)
    self.mailAndNoticeModel:userMessage()
    self:OnTabChange(tab_idx)
    self:OnUserMessage()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftArrow, self.OnClickLeftArrow)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightArrow, self.OnClickRightArrow)
    UITools.AddSelfClickHandle(self, uiElemsBinder.collectionBtn, self.OnClickCollection)
    UITools.AddSelfClickHandle(self, uiElemsBinder.collectionTipBtn, self.OnClickCollectionTip)

    UITools.AddSelfButtonClick(self, uiElemsBinder.oneKeyRecBtn, self.OnClickOneKeyRec)
    UITools.AddSelfButtonClick(self, uiElemsBinder.oneKeyDeleteBtn, self.OnClickOneKeyDel)
    UITools.AddSelfButtonClick(self, uiElemsBinder.contentRecBtn, self.OnClickContentRec)
    UITools.AddSelfButtonClick(self, uiElemsBinder.contentDelBtn, self.OnClickContentDel)
    UITools.AddSelfButtonClick(self, uiElemsBinder.contentJumpBtn, self.OnClickContentJump)

    UITools.AddSelfUrlClick(self,uiElemsBinder.content, self.OnUrlClick, link_color)
    UITools.AddSelfEmailClick(self,uiElemsBinder.content, self.OnEmailClick, link_color)
    -----------------------
    Event.AddSelfListener(self, NetEvt.mailList, self.OnMailList)
    Event.AddSelfListener(self, NetEvt.removeMail, self.OnRemoveMail)
    Event.AddSelfListener(self, NetEvt.receiveAward, self.OnRecevieAward)
    Event.AddSelfListener(self, NetEvt.markMailRead, self.OnMarkMailRead)
    Event.AddSelfListener(self, NetEvt.userMessage, self.OnUserMessage)
    Event.AddSelfListener(self, NetEvt.collectMail, self.OnCollectMail)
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
function M:OnTabChange(idx,pre_idx)
    if self.select_mail_type ~= tab_config[idx] then
        self.select_mail_type = tab_config[idx] 
        self.select_mail_idx = 1
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.contentNotEmpty:SetActive(false)
        uiElemsBinder.empty:SetActive(false)
        uiElemsBinder.notEmpty:SetActive(false)
        local catch_data = self.mail_catch_datas[self.select_mail_type]
        if catch_data == nil then
            self.mailAndNoticeModel:mailList(self.select_mail_type)
        else
            self:OnMailList(catch_data,{mailType = self.select_mail_type},catch_data)
        end
    end
end

function M:OnInitMailItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
   
    return item_info
end

function M:OnUpdateMailItem(item_info, data, data_idx)

    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.mailItem)
    UITools.AddSelfClickHandle(self, elemsBinder.mailItem, self.OnClickMailItem, item_info,data_idx)
    if data_idx <= 6 and self.show_aim then
         elemsBinder.obj:SetActive(true)
         elemsBinder.mailItemAni:Update(-0.01 * data_idx)
         if data_idx >= 6 or data_idx >= #self.mail_datas then
            self.show_aim = false
         end
    else
        elemsBinder.obj:SetActive(true)
    end

    local is_select = self.select_mail_idx == data_idx
    local color_title = is_select and "<color=#274c75>%s</color>" or "<color=#ffffff>%s</color>"
    local color_other = is_select and "<color=#5896b4>%s</color>" or "<color=#62c1ee>%s</color>"

    local is_collection = data.isCollect
    local past_period_time = self:GetPastPeriodTimeDesc(data.deleteRealTime)
    local has_attachment = data.hasAttachment
    local is_show_redpoint = false
    local spr,sender_name = self:GetMailHeadSpriteAndName(data.fromProfile,data.fromProfileSkin,data.fromProfileModel)
    local text_with = data.isCollect and (596 - 56) or 596
    local title_str = csharp.Util.GetLimitText(elemsBinder.title, data.title, text_with, "...")

    if has_attachment then
        if data.status ~= EnumDefine.MailStatus.Received then
            is_show_redpoint = true
        end
    else
        if data.status == EnumDefine.MailStatus.Unread then
            is_show_redpoint = true
        end
    end 
    
    elemsBinder.default:SetActive(not is_select)
    elemsBinder.select:SetActive(is_select)
    elemsBinder.redPoint:SetActive(is_show_redpoint)
    elemsBinder.collection:SetActive(is_collection)
    elemsBinder.attachment:SetActive(false)
    elemsBinder.sender.text = string.format(color_other,sender_name) 
    elemsBinder.time.text = string.format(color_other,past_period_time) 
    elemsBinder.title.text = string.format(color_title,title_str) 
    elemsBinder.icon.sprite = spr
end

function M:OnInitRewardItem(item_info)

    UITools.RemoveSelfClickHandle(self, item_info.itemGo)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickAwardItem, item_info)
end

function M:OnUpdateRewardItem(item_info, data, data_idx)
    local is_skin = false
    local mail_data = self:GetCurSelectMailData()
    local elemsBinder = item_info.elemsBinder
    local item_cfg
    if data.category == 4 then
        item_cfg = Configuration.title_config[data.itemId]
        elemsBinder.lockRoot:SetActive(false)
    elseif data.category  == EnumDefine.Category.Skin then
        elemsBinder.icon.gameObject:SetActive(true)
        elemsBinder.avatarFrame:SetActive(false)
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        local skin_cfg_item = Configuration.role_skin_config[data.itemId]
        if skin_cfg_item == nil then
            skin_cfg_item = Configuration.role_skin_config[1000101]
        end
        elemsBinder.icon.sprite = UIHelper.LoadHeadSimple(skin_cfg_item.role_id, skin_cfg_item.skin_id,0, self.uiResLoaderCmptCache)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_light")
        elemsBinder.icon:SetNativeSize()
        elemsBinder.numTxt.text = data.count
        is_skin = true
    else
        item_cfg = Configuration.item_config[data.itemId]
        elemsBinder.lockRoot:SetActive(item_cfg.is_lock == 1)
    end

    if not is_skin then

        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
        elemsBinder.numTxt.text = data.count
        if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
            elemsBinder.icon.gameObject:SetActive(false)
            if elemsBinder.avatarFrame ~= nil then
                local frame_id = data.itemId
                elemsBinder.avatarFrame:SetActive(true)
                CommonHelper.SetAvatarFrame(frame_id,elemsBinder.avatarFrame.transform)
            end
        else
            elemsBinder.icon.gameObject:SetActive(true)
            if elemsBinder.avatarFrame ~= nil then
                elemsBinder.avatarFrame:SetActive(false) 
            end
            if item_cfg.type == EnumDefine.ItemType.PersonalHead then
                elemsBinder.icon.sprite = UIHelper.LoadCustomHead(data.itemId,nil,nil,nil,self.uiResLoaderCmptCache)
            else
                elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            end
    
            elemsBinder.icon:SetNativeSize()
            if item_cfg.type == EnumDefine.ItemType.Tablecloth or item_cfg.type == EnumDefine.ItemType.SpecialEffect or  item_cfg.type == EnumDefine.ItemType.LiZhiEffect or item_cfg.type == EnumDefine.ItemType.SceneEffect or item_cfg.type == EnumDefine.ItemType.PersonalHead then
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            else
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
            end
        end
    end

    elemsBinder.received.gameObject:SetActive(mail_data.status == EnumDefine.MailStatus.Received)
    if mail_data.status == EnumDefine.MailStatus.Received then
        elemsBinder.recMask:SetActive(true)
    else
        elemsBinder.recMask:SetActive(false)
    end
end

function M:OnClickAwardItem(go,item_info)
    local data = item_info.data
    if data.category == EnumDefine.Category.Skin then
        return
    end
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = data.itemId, num = data.count, category = data.category}, go.transform.position)
end

function M:OnClickMailItem(go,item_info,data_idx)

    self.select_mail_idx = data_idx
    self.mail_list_view:ReloadDatas()
    local data = item_info.data
    self:RefreshMailContent(data)
end



function M:OnDragLoad()
    --判断是否还有消息未请求完成
    local isOver = self.mailAndNoticeModel:IsLoadMailListOver(self.select_mail_type)
    if not isOver then
        self.mailAndNoticeModel:mailList(self.select_mail_type,true)
    end
    --self.uiElemsBinder.dropRefresh:SetActive(false)
end

function M:OnDragToEnd()
    if not self.mailAndNoticeModel:IsLoadMailListOver(self.select_mail_type) then
        --self.uiElemsBinder.dropRefresh:SetActive(true)
    end
end



--刷新邮件内容
function M:RefreshMailContent(data)
    local uiElemsBinder = self.uiElemsBinder

    if data == nil  then
        uiElemsBinder.contentNotEmpty:SetActive(false)

    else
        local _,sende_name = self:GetMailHeadSpriteAndName(data.fromProfile,data.fromProfileSkin,data.fromProfileModel)
        local mail_time = get_mail_time_des(data.createdAt)
        uiElemsBinder.contentNotEmpty:SetActive(true)
        uiElemsBinder.contentTitle.text = data.title
        uiElemsBinder.contentSenderName.text = sende_name
        uiElemsBinder.contentSenderTime.text = string.format("%s: %s",i18NStr.MAIL_SENDER_TIME,mail_time)
        uiElemsBinder.content.text = DateUtil.TransLocalTimeByStr(data.text)
        -- 是否有附件
        local is_attachment = data.hasAttachment
        if is_attachment then
            local is_rec_ed = data.status ~= EnumDefine.MailStatus.Received
            local rewards = data.MailAttachment or {}
            uiElemsBinder.contentRecBtn.gameObject:SetActive(is_rec_ed)
            uiElemsBinder.contentDelBtn.gameObject:SetActive(not is_rec_ed)
            --uiElemsBinder.leftArrow:SetActive(#rewards > 5)
            --uiElemsBinder.rightArrow:SetActive(#rewards > 5)
            uiElemsBinder.viewRtf.anchoredPosition = Vector2.New(423,16)
            uiElemsBinder.viewRtf.sizeDelta = Vector2.New(915,375)
            self.reward_list_view:UpdateListData(rewards)
            uiElemsBinder.awardNode:SetActive(true)
            csharp.Util.ForceRebuildLayoutImmediate(uiElemsBinder.awardContent)
            self.reward_list_view:ScrollToPercent(0)
        else
            --否标记已读
            if data.ShowAttachment and #data.ShowAttachment > 0 then
                if data.status == EnumDefine.MailStatus.Unread then
                    self.mailAndNoticeModel:markMailRead({data.mailId})
                end
                local is_rec_ed = false
                local rewards = data.ShowAttachment or {}
                uiElemsBinder.contentRecBtn.gameObject:SetActive(is_rec_ed)
                uiElemsBinder.contentDelBtn.gameObject:SetActive(not is_rec_ed)
                --uiElemsBinder.leftArrow:SetActive(#rewards > 5)
                --uiElemsBinder.rightArrow:SetActive(#rewards > 5)
                uiElemsBinder.viewRtf.anchoredPosition = Vector2.New(423,16)
                uiElemsBinder.viewRtf.sizeDelta = Vector2.New(915,375)
                self.reward_list_view:UpdateListData(rewards)
                uiElemsBinder.awardNode:SetActive(true)
                self.reward_list_view:ScrollToPercent(0)
            else
                if data.status == EnumDefine.MailStatus.Unread then
                    self.mailAndNoticeModel:markMailRead({data.mailId})
                end
                uiElemsBinder.awardNode:SetActive(false)
                uiElemsBinder.viewRtf.anchoredPosition = Vector2.New(423,-70)
                uiElemsBinder.viewRtf.sizeDelta = Vector2.New(915,548)
                uiElemsBinder.contentRecBtn.gameObject:SetActive(false)
                uiElemsBinder.contentDelBtn.gameObject:SetActive(true)
            end       
        end

        -- --是否需要显示跳转的按钮
        if data.jumpLocation and data.jumpLocation ~= 0 then
            if data.jumpLocation == EnumDefine.EmailJump.EmailBind then
                local user_data = self.playerModel:GetUserData()
                if user_data and user_data.email == "" then
                    uiElemsBinder.contentJumpBtn.gameObject:SetActive(true)
                else
                    uiElemsBinder.contentJumpBtn.gameObject:SetActive(false)
                end
            end
        else
            uiElemsBinder.contentJumpBtn.gameObject:SetActive(false)
        end

        --是否收藏
        uiElemsBinder.collectionAld:SetActive(data.isCollect)
    end
    --mail base info
    local cur_mail_count = self.mailAndNoticeModel:GetMailCount(self.select_mail_type)
    local cur_unread_count = self:GetUnReadCount()
    uiElemsBinder.mailNum.text = string.format("%s/%s",cur_mail_count,max_mail_count)
    uiElemsBinder.unReadNum.text = string.format(i18NStr.MAIL_UNREAD_FORMAT,cur_unread_count)
end

function M:OnUserMessage()
--[[
    local uiElemsBinder = self.uiElemsBinder
    local data = GameModules.ModelMgr:GetModel(EModelType.MailAndNotice):GetUserMessageData()
    if data ~= nil then
        local common_unread = data.commonMailUnread ~= nil and data.commonMailUnread or 0
        local collection_unread = data.rareMailUnread ~= nil and  data.rareMailUnread or 0
        uiElemsBinder.commonRedPoint:SetActive(common_unread > 0)
        uiElemsBinder.collectionRedPoint:SetActive(collection_unread > 0 )
    end
]]

    self:RegisterRed(RedEnumDefine.RedName.HallMailNormal,self.uiElemsBinder.commonRedPoint)
    self:RegisterRed(RedEnumDefine.RedName.HallMailSpecial,self.uiElemsBinder.collectionRedPoint)
end

function M:RefreshBtnState()
    local uiElemsBinder = self.uiElemsBinder
    local can_rec_ids = self:GetCanRecMailIds()
    local can_del_ids = self:GetCanDeleteMailIds()
    local rec_state = #can_rec_ids > 0 and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray
    local del_state = #can_del_ids > 0 and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray
    uiElemsBinder.oneKeyRecBtn:SetState(rec_state)
    uiElemsBinder.oneKeyDeleteBtn:SetState(del_state)
end

function M:RefreshIsMailEmpty()
    local uiElemsBinder = self.uiElemsBinder
    if self.mail_datas ~= nil and #self.mail_datas > 0 then
        uiElemsBinder.notEmpty:SetActive(true)
        uiElemsBinder.empty:SetActive(false)
    else
        uiElemsBinder.notEmpty:SetActive(false)
        uiElemsBinder.empty:SetActive(true)
    end
end

function M:OnMailList(data,req_data,catch_data)
    local curMailListData = catch_data or self.mailAndNoticeModel:GetCurMailListData(req_data.mailType)
    if req_data then
        self.mail_catch_datas[req_data.mailType] = curMailListData
    end
    --当前选中的邮件类型
    if req_data and req_data.mailType == self.select_mail_type then
        --返回的数据是当前的mailtype类型
        self.mail_datas = curMailListData
        -- self:SortMailList()
        if self.mail_datas ~= nil and #self.mail_datas > 0 then
            --选中一封
            local mail_data = self:GetCurSelectMailData()
            self.mail_list_view:UpdateListData(self.mail_datas)
            self:RefreshMailContent(mail_data)
            self:RefreshBtnState()
            if not req_data.lastCreatedAt then
                self.mail_list_view:ScrollTo(1)
            end
        else
            --为空
            self.mail_list_view:UpdateListData({})
            --清空内容
            self:RefreshMailContent(nil)
        end
        self:RefreshIsMailEmpty()
        
    else
        self.mail_datas = {}
        self.mail_list_view:UpdateListData({})
        self:RefreshMailContent(nil)
    end
end


function M:SortMailList()

    if self.mail_datas == nil then
        return 
    end
    table.sort(self.mail_datas,function(a,b)
        local unread_a = a.status == EnumDefine.MailStatus.Unread
        local unread_b = b.status == EnumDefine.MailStatus.Unread
        local send_time_a = a.createdAt
        local send_time_b = b.createdAt
        if unread_a == true and unread_b == false then
            return true
        elseif unread_a == false and unread_b == true then
            return false
        elseif unread_a == false and unread_b == false then
            return send_time_a > send_time_b
        else
            return send_time_a > send_time_b
        end
    end)
end

function M:OnRemoveMail(data,req_data)
    if req_data.mailIds ~= nil then
        local to_the_top =false
        local new_mail_list = {}
        local remove_mail_ids = {}
        for k,id in pairs(req_data.mailIds or {}) do
            remove_mail_ids[id] = true
        end
        --当前选中的邮件是否被删除
        local cur_select_mail_data = self:GetCurSelectMailData()
        for k, data in pairs(self.mail_datas or {}) do
            if data and (not remove_mail_ids[data.mailId]) then
                table.insert(new_mail_list,data)
            end
        end
        
        if self.select_mail_idx > #new_mail_list then
            self.select_mail_idx = 1 --选中第一封
            to_the_top = true
        end

        self.mail_datas = new_mail_list
        self.mail_catch_datas[self.select_mail_type] = new_mail_list
        
        local cur_new_select_data = self:GetCurSelectMailData()
        self.mail_list_view:UpdateListData(self.mail_datas)
        self:RefreshMailContent(cur_new_select_data)
        self:RefreshIsMailEmpty()
        self:RefreshBtnState()

        --滚动到顶部
        if to_the_top then
            self.mail_list_view:ScrollTo(1)
        end
    else
        self.mailAndNoticeModel:mailList(self.select_mail_type)
    end
    local cur_mail_count = self.mailAndNoticeModel:GetMailCount(self.select_mail_type)
    self.uiElemsBinder.mailNum.text = string.format("%s/%s",cur_mail_count,max_mail_count)
end

--奖励领取
function M:OnRecevieAward(awards,req_data)
    local sevenDayTimes = 7 * 24 * 60 * 60
    if req_data.mailIds ~= nil then
        local rec_mail_ids = {}
        for k,id in pairs(req_data.mailIds or {}) do
            rec_mail_ids[id] = true
        end
        for __, mail_data in pairs(self.mail_datas or {}) do
            if mail_data and rec_mail_ids[mail_data.mailId] then
                mail_data.status = EnumDefine.MailStatus.Received
                if mail_data.deleteRealTime >= sevenDayTimes and mail_data.mailType == EnumDefine.MailType.Common and not mail_data.isCollect then
                    mail_data.deleteRealTime = sevenDayTimes
                end
            end
        end
    else
        for __, mail_data in pairs(self.mail_datas or {}) do
            if mail_data.hasAttachment then
                mail_data.status = EnumDefine.MailStatus.Received
                if mail_data.deleteRealTime >= sevenDayTimes and mail_data.mailType == EnumDefine.MailType.Common and not mail_data.isCollect then
                    mail_data.deleteRealTime = sevenDayTimes
                end
            else  --未读的给变成已读
                if mail_data.status == EnumDefine.MailStatus.Unread then
                    mail_data.status = EnumDefine.MailStatus.Read
                end
            end
        end
    end
    local cur_mail_data = self:GetCurSelectMailData()
    self:RefreshMailContent(cur_mail_data)
    self:RefreshBtnState()
    self.mail_list_view:ReloadDatas()

    --合并奖励
    local margin_rewars = {}
    for k,award in pairs(awards or {}) do
        if award.category ~= 4 then ---称号不要放进奖励列表
            if  margin_rewars[award.itemId] then
                margin_rewars[award.itemId].num = margin_rewars[award.itemId].num  + award.count
            else
                margin_rewars[award.itemId] = { itemID = award.itemId , num = award.count }
            end
        end
    end

    --展示的奖励
    local show_rewards = {}
    for k,item in pairs(margin_rewars) do
        table.insert(show_rewards,item)
    end

    if #show_rewards <= 11 then
        CommonHelper.ShowReward(show_rewards)
    else
        CommonHelper.ShowTips(i18NStr.MAIL_RECEIVE_SUCCESS)
    end
     
end

function M:OnMarkMailRead(data,req_data)
    --标记已读
    if req_data.mailIds ~= nil then
        for _, mail_id in pairs(req_data.mailIds or {}) do
            for __, mail_data in pairs(self.mail_datas or {}) do
                if mail_id == mail_data.mailId then
                    mail_data.status = EnumDefine.MailStatus.Received
                    break
                end
            end
        end
        self.mail_list_view:ReloadDatas()
        local mail_data = self:GetCurSelectMailData()
        self:RefreshMailContent(mail_data)
        self:RefreshBtnState()
    end
end

function M:OnCollectMail(data,req_data)
    --标记收藏
    if req_data.mailIds ~= nil then
        for _,mail_id in pairs(req_data.mailIds or {}) do
            for _,mail_data in pairs(self.mail_datas or {}) do
                if mail_id == mail_data.mailId then
                    mail_data.isCollect = req_data.isCollect
                    mail_data.deleteRealTime = 0
                    break
                end
            end
        end

        self.mail_list_view:ReloadDatas()
        local mail_data = self:GetCurSelectMailData()
        self:RefreshMailContent(mail_data)
        self:RefreshBtnState()
    end
end

function M:OnClickClose()
    Event.Brocast(InternalEvt.ON_NOTICE_VIEW_CLOSE)
    self:Close()
end

function M:OnClickLeftArrow()

end

function M:OnClickRightArrow()

end

function M:OnClickCollection()
    
    local mail_data = self:GetCurSelectMailData()
    if mail_data == nil then
        return 
    end
    local isCollect = not mail_data.isCollect  
    self.mailAndNoticeModel:collectMail({mail_data.mailId},isCollect)
end

function M:OnClickCollectionTip()
    
    UIHelper.ShowView(UIViewDef.MailCollectionTip)
end

function M:OnClickOneKeyRec()
    --一键领取
    local rec_ids = self:GetCanRecMailIds()
    if #rec_ids > 0 then
        self.mailAndNoticeModel:receiveAward(nil,self.select_mail_type)
    else
        CommonHelper.ShowTips(i18NStr.error_code_906) 
    end
end

function M:OnClickOneKeyDel()
    --一键删除
    local del_ids = self:GetCanDeleteMailIds()
    if #del_ids > 0 then
        CommonHelper.ShowConfirm(i18NStr.MAIL_DELETE_CONFIRM,function()
            self.mailAndNoticeModel:removeMail(nil,self.select_mail_type)
        end)
    end
end

function M:OnClickContentRec()
 
    local mail_data = self:GetCurSelectMailData()
    if mail_data == nil then
        return 
    end
    local has_rewards = mail_data.MailAttachment and #mail_data.MailAttachment > 0
    local can_rec = mail_data.status ~= EnumDefine.MailStatus.Received
    local param = {mail_data.mailId}
    if mail_data.hasAttachment and has_rewards and can_rec  then
        --领取
        self.mailAndNoticeModel:receiveAward(param)
    end   
end

function M:OnClickContentDel()
    local mail_data = self:GetCurSelectMailData()
    if mail_data == nil then
        return 
    end
    local param = {mail_data.mailId}
    local mailType = mail_data.mailType
    if mail_data.mailType == EnumDefine.MailType.Common then
        if mail_data.isCollect then
            CommonHelper.ShowConfirm(i18NStr.MAIL_DELETE_CONFIRM_COLLECTION,function()
                self.mailAndNoticeModel:removeMail(param,mailType)
            end)  
        else
            self.mailAndNoticeModel:removeMail(param,mailType)
        end
    elseif mail_data.mailType == EnumDefine.MailType.Collection then
        if mail_data.isCollect then
            CommonHelper.ShowConfirm(i18NStr.MAIL_DELETE_CONFIRM_COLLECTION,function()
                self.mailAndNoticeModel:removeMail(param,mailType)
            end)   
        else
            CommonHelper.ShowConfirm(i18NStr.MAIL_DELETE_CONFIRM_SPECIAL,function()
                self.mailAndNoticeModel:removeMail(param,mailType)
            end)   
        end 
    end
end

function M:OnClickContentJump()
    --跳转
    UIHelper.ShowView(UIViewDef.GameSet,4)
end

function M:OnUrlClick(url)
    CommonHelper.OpenURL(url)
end

function M:OnEmailClick(email)
    csharp.NativeBridge.CopyTextToClipboard(email)
    CommonHelper.ShowTips(i18NStr.NOTICE_COPY_EMAIL_TIPS)
end

function M:GetUnReadCount()

    local unread_count = 0
    for k,v in pairs(self.mail_datas or {}) do
        if v and v.status == EnumDefine.MailStatus.Unread then
            unread_count = unread_count + 1
        end
    end
    return unread_count
end

function M:GetCurSelectMailData()
    if self.mail_datas == nil then
        return 
    end
    return self.mail_datas[self.select_mail_idx]
end

---过期时间显示
function M:GetPastPeriodTimeDesc(time)

    if time <= 0 then
        return ""
    end
    local d,h,m,s  = DateUtil.GetTimeStep(time)
    local str = ""
    if d > 0 then
        str = string.format(i18NStr.MAIL_PAST_PERIOD_TIME_1,d)
    elseif h > 0 then
        str =  string.format(i18NStr.MAIL_PAST_PERIOD_TIME_2,h)
    elseif m > 0 then
        str =  string.format(i18NStr.MAIL_PAST_PERIOD_TIME_3,m)
    else
        str =  string.format(i18NStr.MAIL_PAST_PERIOD_TIME_3,1)
    end
    return str
end

function M:GetMailHeadSpriteAndName(sender_id,fromProfileSkin,fromProfileModel)
    if sender_id == nil then
        return 
    end

    if sender_id > 10000 then
        local spr =  UIHelper.LoadHeadSimple(sender_id, fromProfileSkin or 0,fromProfileModel or 0, self.uiResLoaderCmptCache)
        local name
        if sender_id == 10041 then
            if fromProfileSkin == 0 or fromProfileSkin == 1004101 then
                name = i18NStr.role_name_10041
            elseif fromProfileSkin == 1004102 then
                name = i18NStr.ROLE_TWINS_DETAILS_FUJIWARA
            else
                name = i18NStr["role_name_"..sender_id]
            end
        elseif sender_id == 10057 then
            if fromProfileSkin == 1005702 then
                name = i18NStr.role_name_1005702
            else
                if fromProfileModel == 1 then
                    name = i18NStr["role_name_"..sender_id.."_1"]
                else
                    name = i18NStr["role_name_"..sender_id]
                end
            end
        else
            name = i18NStr["role_name_"..sender_id]
        end
        return spr,name
    else
        local sender = mail_sender_config[sender_id]
        local spr_name = "mail_left_icon1"
        local sender_name = "Dora·Dora"
        if sender then
            spr_name = sender.icon
            sender_name = sender.name
        end
        local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("MailNew",spr_name)
        return spr,sender_name
    end
end

--获取当前可以删除的邮件ids
function M:GetCanDeleteMailIds()

    local remove_ids = {}
    for _, mail_data in pairs(self.mail_datas or {}) do

        if mail_data.hasAttachment then
            if mail_data.status == EnumDefine.MailStatus.Received and mail_data.isCollect ~= true then
                table.insert(remove_ids, mail_data.mailId)
            end
        else
            if mail_data.status == EnumDefine.MailStatus.Received and mail_data.isCollect ~= true then
                table.insert(remove_ids, mail_data.mailId)
            end
        end
    end
    return remove_ids
end

--获取可以领取的邮件ids
function M:GetCanRecMailIds()
    local receive_ids = {}
    for _, mail_data in pairs(self.mail_datas or {}) do
        if mail_data.status ~= EnumDefine.MailStatus.Received and mail_data.hasAttachment and #mail_data.MailAttachment > 0 then
            table.insert(receive_ids, mail_data.mailId)
        end
    end
    return receive_ids
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.contentSender.text = i18NStr.MAIL_SENDER_TEXT
    uiElemsBinder.oneKeyRecTxt.text  = i18NStr.MAIL_ONE_KEY_RECEIVE
    uiElemsBinder.oneKeyDeleteTxt.text = i18NStr.MAIL_ONE_KEY_DEL_BTN_NAME
    uiElemsBinder.emptyText.text = i18NStr.MAIL_IS_EMPTY_TIP
    uiElemsBinder.contentJumpTxt.text = i18NStr.BIND_NOW
    uiElemsBinder.contentRecTxt.text = i18NStr.MAIL_RECEIVE_BTN_NAME
    uiElemsBinder.contentDelTxt.text = i18NStr.MAIL_DEL_BTN_NAME
    uiElemsBinder.title.text = i18NStr.MAIL_TAB_MAIL
    local names = {i18NStr.MAIL_TAB_COMMON,i18NStr.MAIL_TAB_COLLECTION}
    self.mail_classfly_tab:UpdateName(names)
    local reward_ele = CommonHelper.GetUIElemBinder(uiElemsBinder.awardItem)
    LocalizationUtil.UpdateUILanguage(reward_ele)
end


return M
