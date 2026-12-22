--通讯录
local UIListView = require "UIView/Common/UIListView"
local TimerTable = require "Common/TimerTable"
local PageBase   = require "UIView/StarChat/PageBase"
local M          = class(PageBase)
local StarChatPageType   = EnumDefine.StarChatPageType
local BdayActive =  Color.New(245 / 255,110 / 255,150 / 255,1)
local BdayNormal = Color.New(163 / 255,190 / 255,204 / 255,1)

local emoji_2_msg = {
    ["kuku"]        = "starLink_text_emoji_kuku",
    ["wuyu"]        = "starLink_text_emoji_wuyu",
    ["shaozi"]      = "starLink_text_emoji_shaozi",
    ["ele"]         = "starLink_text_emoji_ele",
    ["jirou"]       = "starLink_text_emoji_jirou",
    ["aixin"]       = "starLink_text_emoji_aixin",
    ["shaitaiyang"] = "starLink_text_emoji_shaitaiyang",
    ["bixin"]       = "starLink_text_emoji_bixin",
    ["fa"]          = "starLink_text_emoji_fa",
    ["xiaoqu"]      = "starLink_text_emoji_xiaoqu",
    ["kuye"]        = "starLink_text_emoji_kuye",
    ["shanzi"]      = "starLink_text_emoji_shanzi"
}



function M:Init()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.toTopBtn,self.OnClickToTop) 
    self.list_view = UIListView.new(elemsBinder.adListView, self.OnInitAdItem,self.OnUpdateAdItem, self)
    self.list_view:SetOnScrolling(self.OnScrolling)
    self.data = nil
    self.timerTable = TimerTable.new()
    self.delay_timer = nil
end

function M:InitEvent()
    Event.AddSelfListener(self, NetEvt.chatRoomTop, self.OnChatRoomTop)
    Event.AddSelfListener(self, NetEvt.chatRoomChatList, self.OnChatRoomChatList)
    Event.AddSelfListener(self, InternalEvt.star_chat_enter_notice, self.OnStarChatEnterNotice)
    
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RequestData()
    self.starChatModel:chatRoomChatList(nil,0,80) 
end

function M:SetData(data)
    self.data = data
    self.list_view:UpdateListData(data)
end

function M:OnScrolling()
    local elemsBinder = self.elemsBinder
    local list_view = elemsBinder.adListView 
    self:StopDelayTimer()
    self.delay_timer = self.timerTable:Append(function ()
        local offset = list_view.scrollOffset
        if self.data and #self.data >= 5 then        
            if math.abs(offset) >= 170 then
                elemsBinder.toTopBtn:SetActive(true)
            else
                elemsBinder.toTopBtn:SetActive(false)
            end
        end
    end,0.2,1)
end

function M:OnInitAdItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickAdItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.head.gameObject, self.OnClickAdHead, item_info)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateAdItem(item_info, data, data_idx)
    local ele = item_info.elemsBinder 
    local roleId = data.roleId
    local roleInfo = data.role
    local bday,in_today,in_this_week = self.starChatModel:GetBirthday(roleId)
    local feelLevel = self.starChatModel:GetCurFeelLevel(roleInfo.feelValue,roleInfo.isAwaken,roleInfo.oathValue)
    local ad_cfg = self.starChatModel:GetAdCfg(data.accountId)
    if ad_cfg then
        ele.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(ad_cfg.head)
        ele.name.text = i18NStr[ad_cfg.name]
    end
    ele.topNormal:SetActive(not data.isTop)
    ele.topActive:SetActive(data.isTop)
    ele.feelNormal:SetActive(not roleInfo.isAwaken)
    ele.feelAwake:SetActive(roleInfo.isAwaken)
    ele.feelVal.text = feelLevel
    ele.birthdayTime.text = bday

    ele.recentMsg.text = self:GetRecentMsg(data)
    if in_today then
        ele.birthday:SetActive(true)
        ele.birthdayActive:SetActive(true)
        ele.birthdayNormal:SetActive(false)
        ele.birthdayTime.color = BdayActive
    elseif in_this_week then
        ele.birthday:SetActive(true)
        ele.birthdayActive:SetActive(false)
        ele.birthdayNormal:SetActive(true)
        ele.birthdayTime.color = BdayNormal
    else
        ele.birthday:SetActive(false)
    end
    ele.redPoint:SetActive(data.redPoint)
end

function M:GetRecentMsg(data)

    table.sort(data.nodes,function (a,b)
        return a.id < b.id
    end)

    if data.currentEventID == 0 then
        return ""
    end
    local last_block = self:LoadLastBlock(data.currentEventID,"Start",0,data.nodes,false)
    if last_block then
        return last_block.say
    end
    return "" 
end

function M:LoadLastBlock(eventId,block_name,node_idx,nodes,isJump)
    local last_block = nil
    local story_cfg = self.starChatModel:GetPriavteStory(eventId,block_name,isJump)
    for k,v in ipairs(story_cfg or {}) do
        if v.menu then
            node_idx = node_idx + 1
            local node_data = nodes[node_idx]
            if node_data == nil or node_data.choice == 0 then
                local say = i18NStr.starLink_text_info_say
                last_block = {wait_replay = true,say = say }
            else
                local menu_bk = v.menu[node_data.choice]
                if menu_bk == nil then
                    menu_bk = v.menu[1]
                end
                local jump_block_name = menu_bk.jump
                last_block = self:LoadLastBlock(eventId,jump_block_name,node_idx,nodes,false)
            end
        end

        if v.jump then
            last_block = self:LoadLastBlock(eventId,v.jump,node_idx,nodes,false)
        end

        if v.invite then
            node_idx = node_idx + 1
            last_block = v
            local say = i18NStr.starLink_text_info_invite
            last_block = {wait_replay = false,say = say }
        end
        if v.gift then
            node_idx = node_idx + 1
            last_block = v
            local say = i18NStr.starLink_text_info_gift
            last_block = {wait_replay = false,say = say }
        end
        if v.story then
            local say = i18NStr.starLink_text_info_story
            last_block = {wait_replay = false,say = say }
        end
        if v.say then
            last_block = {wait_replay = false,say = i18NStr[v.say] }
        end
        if v.img then
            local say = i18NStr.starLink_text_info_img
            last_block = {wait_replay = false,say = say }
        end
        
        if v.emoji then
            local key = emoji_2_msg[v.emoji]
            last_block = {wait_replay = false,say = i18NStr[key] }
        end
    end
    return last_block
end

function M:OnClickToTop()
    self.list_view:ScrollTo(1)
end

function M:OnClickAdItem(go,item_info)
    local data = item_info.data
    if data.redPoint then
        CommonHelper.GameFlowLog("starLink_collection_trigger",nil,nil,data.currentEventID)
    end
    Event.Brocast(InternalEvt.star_chat_page_open,StarChatPageType.ChatMsgPage,data)
end

function M:OnClickAdHead(go,item_info)
    local data = item_info.data
    Event.Brocast(InternalEvt.star_chat_page_open,StarChatPageType.InfoPage,data,false)
end

function M:OnChatRoomTop(_,req_data)
    if not self.is_active then
        return
    end
end

function M:OnChatRoomChatList(data,req_data)
    local data = self.starChatModel:GetAdList()
    self:SetData(data)
    if req_data.back then
        local idx = 1
        for k,v in pairs(data or {}) do
            if v.accountId == req_data.back then
                idx = k
                break
            end
        end
        self.list_view:ScrollTo(idx)
    end
end

function M:OnStarChatEnterNotice()

end

function M:StopDelayTimer()
    if self.delay_timer then
        self.delay_timer:Stop()
        self.delay_timer = nil
    end
end

function M:UpdateLanguage()

end

function M:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopDelayTimer()
    self:OnUnInitEvent()
end



return M