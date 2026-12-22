--通讯录
local UIListView   = require "UIView/Common/CustomerListView"
local PageBase     = require "UIView/StarChat/PageBase"   
local TimerTable   = require "Common/TimerTable"
local StarChatPageType = EnumDefine.StarChatPageType
local M          = class(PageBase)

local MsgStatus = {
    Todo     = 0,
    Finish    = 1,
    Received = 2
}

local DelayTime = 0.5
--气泡类型
local BubbleType = {
    Normal  = 1,   --正常带角气泡
    Keep    = 2,   --连续
    Options = 3,   --选项
    Poster  = 4,   --图片
    Accept  = 5,   --接受
    Invited = 6,   --邀请
    Gift    = 7,   --赠礼
    Group   = 8,   --群组
    Tips    = 9,   --tips
    Emoji   = 10,  --表情
}

local CtrlType = {
    Reply        = 0, --回复
    Receive      = 1, --领取奖励
    EnterStory   = 2, --进入剧情
    AcceptInvite = 3, --接受邀请
    EndStory     = 99, --终止
}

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
    self.playerModel          = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.msg_list_view        = nil
    self.checkEle             = nil
    self.is_group             = false
    self.friend_data          = nil
    self.root_data            = nil
    self.cache_list           = {}
    self.msg_list             = {}
    self.forAccountID         = 0
    self.next_trigger_block   = nil
    self.timerTable           = TimerTable.new()
    self.delayTimer           = nil
    self.keyNodeId            = 0
    self.delay_msg_list       = {}
    self.play_msg_cor         = nil
    self.play_idx             = nil
    self.rec_history          = false
    self.last_action_time     = 0
    self.page_idx             = 0
    self.page_count           = 20
    self.my_nick_name         = self.playerModel:GetNickName()
    self.checkEle = CommonHelper.GetUIElemBinder(elemsBinder.checkGo)
    self.msg_list_view = UIListView.new(elemsBinder.chatListView, self.OnInitMsgItem, self.OnUpdateMsgItem, self)
    self.msg_list_view:SetItemSizeFun(self.OnSetMsgItemSize)
    self.msg_list_view:AddDragLoad(self.OnDragLoad, -250, self.OnDragToEnd)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.backBtn,self.OnClickBack) 
    UITools.AddSelfClickHandle(self,elemsBinder.menuBtn,self.OnClickMenu) 
    Event.AddSelfListener(self, NetEvt.chatRoomAction, self.OnChatRoomAction)
    Event.AddSelfListener(self, NetEvt.chatRoomChat, self.OnChatRoomChat)
    Event.AddSelfListener(self,NetEvt.chatRoomGroupChat,self.OnChatRoomGroupChat)

    Event.AddSelfListener(self,NetEvt.NET_CMD_LOGIN_BACK, self.OnLoginBack)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:SetData(data,is_group)

    local elemsBinder = self.elemsBinder
    self.friend_data  = data
    self.is_group     = is_group
    self.msg_list     = {}
    self.msg_list_view:UpdateListData(self.msg_list)
    self.keyNodeId    = 0
    if self.is_group then
        self.forAccountID = data.accountId
        local group_cfg  = self.starChatModel:GetGroupCfg(data.accountId)
        if group_cfg then
            elemsBinder.title.text = i18NStr[group_cfg.name]
        end
        self.rec_history = false
        self.starChatModel:chatRoomGroupChat(data.accountId)
    else
        self.forAccountID = data.accountId
        CommonHelper.GameFlowLog("starLink_channel_display",nil,nil,data.accountId)
        local ad_cfg  = self.starChatModel:GetAdCfg(data.accountId)
        if ad_cfg then
            elemsBinder.title.text = i18NStr[ad_cfg.name]
        end
        self.rec_history = false
        self.starChatModel:chatRoomChat(data.accountId)
    end
    self.starChatModel:ResetSendNet()
end

function M:Debug(data)

    local elemsBinder = self.elemsBinder
    self.msg_list = {}
    self.msg_list_view:UpdateListData(self.msg_list)
    self.keyNodeId = 0

    self.root_data = data
    local cur_event_id = data.currentEventID  --当前的event id
    local cur_node_id  = data.currentNodeID   --当前node id
    local events = data.events
    for k,v in ipairs(events or {}) do
        table.sort( v.nodes,function (a,b)
            return a.id < b.id
        end)
        self:LoadBlockMsg(v,1,v.eventId,"Start",cur_event_id,cur_node_id,false)
    end

    --设置标题等信息
    local accountId = 0
    local story_cfg = self.starChatModel:GetPriavteStory(cur_event_id,"Start")
    for k,v in pairs(story_cfg or { }) do
        if v.accountID ~= 0 then
            accountId = v.accountID 
            break
        end
    end
    
    local ad_cfg  = self.starChatModel:GetAdCfg(accountId)
    if ad_cfg then
        elemsBinder.title.text = i18NStr[ad_cfg.name]
    end
    self.msg_list_view:UpdateListData(self.msg_list)
    self.msg_list_view:ScrollTo(#self.msg_list)
end

function M:IsChatWithGroup()
    return self.is_group
end

function M:OnSetMsgItemSize(item_data, data, data_idx)
    --获取size
    local item_height = self:GetItemHeight(data)
    item_data.cachedItemSize = item_height
end


--这个方法是计算每条信息的高度，需要借助checkEle GameObject计算出来
function M:GetItemHeight(data)
    local bubble_type = data.bubbleType
    local item_height = 40
    local name_h = 45
    local eable_limit = false
    local set_pos = {x = 0,y = 0,z = 0}
    local set_w = 0

    if data.size then
        return data.size.item_height
    end

    if bubble_type == BubbleType.Poster then
        --发送了一张图片
        if data.isMe then
            item_height = 302
            local targetSprite = self.uiResLoaderCmptCache:LoadStarLinkPoster(data.poster)
            local get_w = targetSprite.rect.width
            local get_h = targetSprite.rect.height
            local rix = 262 / get_h  
            set_w  = get_w * rix + 50
        else
            local targetSprite = self.uiResLoaderCmptCache:LoadStarLinkPoster(data.poster)
            local get_w = targetSprite.rect.width
            local get_h = targetSprite.rect.height
            local rix = 262 / get_h  
            set_w  = get_w * rix + 50
            if data.showHead then
                item_height = 302 + name_h
                --高度固定好，去自适应宽度
                set_pos = {x = 160,y = -19,z = 0}
            else
                item_height = 302
                set_pos = {x = 160,y = 29,z = 0}
            end
        end
    elseif bubble_type == BubbleType.Gift then
        --发送礼物
        if data.isMe then
            item_height = 238
        else
            if data.showHead then   
                item_height =  238 + name_h
                set_pos = {x = 574,y = -137,z = 0}
            else
                item_height = 238
                set_pos = {x = 574,y = -90,z = 0}
            end
        end
    elseif bubble_type == BubbleType.Group then
        --发送群组
        if data.isMe then
            item_height = 238
        else
            if data.showHead then   
                item_height =  238 + name_h
                set_pos = {x = 574,y = -137,z = 0}
            else
                item_height = 238
                set_pos = {x = 574,y = -90,z = 0}
            end
        end
    elseif bubble_type == BubbleType.Invited then
        --发送邀请
        if data.isMe then
            item_height = 238
        else
            if data.showHead then   
                item_height =  238 + name_h
                set_pos = {x = 574,y = -137,z = 0}
            else
                item_height = 238
                set_pos = {x = 574,y = -90,z = 0}
            end
        end
    elseif bubble_type == BubbleType.Accept then
        --发送接受
        if data.isMe then
            item_height = 238
        else
            if data.showHead then   
                item_height =  238 + name_h
                set_pos = {x = 520,y = -80,z = 0}
            else
                item_height = 238
                set_pos = {x = 520,y = -34,z = 0}
            end
        end

    elseif bubble_type == BubbleType.Options then
        local count = #data.options
        item_height = count * 102 + 40

    elseif bubble_type == BubbleType.Normal then
        local checkEle = self.checkEle
        local msg = i18NStr[data.say]
        local oneLineMsg = checkEle.oneLineMsg
        --判断一行的长度
        oneLineMsg.text = msg
        csharp.Util.ForceRebuildLayoutImmediate(checkEle.oneLineMsgRtf)
        local rect = checkEle.oneLineMsgRtf.rect
        if rect.size.x >= 400 then
            eable_limit = true
        end
        checkEle.msgBgEle.enabled = eable_limit
        --设置文本
        checkEle.msg.text = msg
        local bgRtf = checkEle.msgBgRtf
        csharp.Util.ForceRebuildLayoutImmediate(bgRtf)
        local rect2 = bgRtf.rect
        item_height = rect2.size.y 

        if not data.isMe then
            item_height = item_height + name_h
        end

    elseif bubble_type == BubbleType.Keep then
        local checkEle = self.checkEle
        local msg = i18NStr[data.say]
        local oneLineMsg = checkEle.oneLineMsg
        --判断一行的长度
        oneLineMsg.text = msg
        csharp.Util.ForceRebuildLayoutImmediate(checkEle.oneLineMsgRtf)
        local rect = checkEle.oneLineMsgRtf.rect

        if rect.size.x >= 400 then
            eable_limit = true
        end
        checkEle.keepBgEle.enabled = eable_limit
        --设置文本
        checkEle.keep.text = msg
        local bgRtf = checkEle.keepBgRtf
        csharp.Util.ForceRebuildLayoutImmediate(bgRtf)
        local rect2 = bgRtf.rect
        item_height = rect2.size.y 

    elseif bubble_type == BubbleType.Emoji then

        if data.showHead then   
            item_height = 250 + name_h
            set_pos = {x = 231,y = -88,z = 0}
        else
            item_height = 250
            set_pos = {x = 231,y = -53,z = 0}
        end

    elseif bubble_type == BubbleType.Tips then
        item_height = 60
    end

    data.size = {
        eable_limit = eable_limit,
        item_height = item_height,
        set_pos = set_pos,
        set_w = set_w,
    }
    return item_height
end

function M:OnDragLoad()
    --开始加载----
    if #self.cache_list > 0 then
        --补充数据到msg_list里面
        if #self.cache_list >= self.page_count then
            for i = #self.cache_list, #self.cache_list - self.page_count + 1 ,-1 do
                local item = self.cache_list[i]
                table.remove(self.cache_list,i)
                table.insert(self.msg_list,1,item)
            end
            self.msg_list_view:UpdateListData(self.msg_list)
        else
            for i = #self.cache_list, #self.cache_list - #self.cache_list + 1 ,-1 do
                local item = self.cache_list[i]
                table.remove(self.cache_list,i)
                table.insert(self.msg_list,1,item)
                
            end
            self.msg_list_view:UpdateListData(self.msg_list)
        end
    end
end

function M:OnDragToEnd()
    if self.end_drag_callback then
        self.end_drag_callback(self.parent)
    end
end


function M:OnInitMsgItem(itemGo)
    local item_info             = {}
    local elemsBinder           = CommonHelper.GetUIElemBinder(itemGo)
    local leftBinder            = CommonHelper.GetUIElemBinder(elemsBinder.left)
    local rightBinder           = CommonHelper.GetUIElemBinder(elemsBinder.right)
    local middleBinder          = CommonHelper.GetUIElemBinder(elemsBinder.middle)
    local headBox               = leftBinder.headBox
    item_info.itemGo            = itemGo
    item_info.elemsBinder       = elemsBinder
    item_info.leftBinder        = leftBinder
    item_info.rightBinder       = rightBinder 
    item_info.middleBinder      = middleBinder

    item_info.right    = {
        go             = rightBinder.go,
        nickName       = rightBinder.nickName,
        headBinder     = nil,
        optionsBinder  = CommonHelper.GetUIElemBinder(rightBinder.selection),
        posterBinder   = CommonHelper.GetUIElemBinder(rightBinder.poster),
        msgBinder      = CommonHelper.GetUIElemBinder(rightBinder.msgBg),    
        keepBinder     = CommonHelper.GetUIElemBinder(rightBinder.keepBg),    
        acceptBinder   = CommonHelper.GetUIElemBinder(rightBinder.accept),
        emojiBinder    = CommonHelper.GetUIElemBinder(rightBinder.emoji),
    }
    item_info.left     = {
        go             = leftBinder.go,
        nickName       = leftBinder.nickName,
        headBinder     = CommonHelper.GetUIElemBinder(leftBinder.headBox),   
        msgBinder      = CommonHelper.GetUIElemBinder(leftBinder.msgBg),   
        keepBinder     = CommonHelper.GetUIElemBinder(leftBinder.keepBg), 
        posterBinder   = CommonHelper.GetUIElemBinder(leftBinder.poster),
        invitedBinder  = CommonHelper.GetUIElemBinder(leftBinder.invited),
        giftBinder     = CommonHelper.GetUIElemBinder(leftBinder.gift),
        groupBinder    = CommonHelper.GetUIElemBinder(leftBinder.group),
        acceptBinder   = CommonHelper.GetUIElemBinder(leftBinder.accept),
        waitBinder     = CommonHelper.GetUIElemBinder(leftBinder.waitBg),
        emojiBinder    = CommonHelper.GetUIElemBinder(leftBinder.emoji),
    }

    item_info.middle = {
        go   = middleBinder.go,
        tips = middleBinder.tips,
    }

    --添加事件进去
    local left = item_info.left
    local right = item_info.right
    UITools.AddSelfClickHandle(self, headBox, self.OnClickHead,item_info)
    UITools.AddSelfClickHandle(self, left.invitedBinder.enterBtn, self.OnClickEnter,item_info)
    UITools.AddSelfClickHandle(self, left.giftBinder.reciveBtn, self.OnClickRecive,item_info)
    UITools.AddSelfClickHandle(self, left.groupBinder.joinBtn, self.OnClickJoin,item_info)
    UITools.AddSelfClickHandle(self, left.acceptBinder.reviewBtn, self.OnClickReview,item_info)
    UITools.AddSelfClickHandle(self, left.posterBinder.imgContent.gameObject, self.OnClickPoster,item_info)
    UITools.AddSelfClickHandle(self, right.posterBinder.imgContent.gameObject, self.OnClickPoster,item_info)
   
    for idx, go in pairs(right.optionsBinder.options or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickOption,idx,item_info)
    end

    return item_info
end


function M:GetMsgDataTemp()
    local item = {
        head         = nil,  --头像
        name         = "",   --昵称
        accountID    = 0,    --id
        forAccountID = 0,    --回复对象
        say          = "",   --消息
        bubbleType   = BubbleType.Normal,   --气泡类型
        curEventId   = 0,    
        curNodeId    = 0,    --
        blongEventId = 0,    --所属事件id
        updateTime   = 0,    --更新时间
        status       = 0,    --状态
        accept       = false, --领取奖励没有？ 
        options      = {},   --选项
        awards       = {},   --奖励
        poster       = "",   --图片资源
        group        = {},   --群组信息
        invite       = {},   --邀请信息
        keyNodeId    = 0,    --关键节点
        storyFile    = "",   --剧情文件
        storyId      = 0,
        isMe         = false,--自身？
        showHead     = false,
        eventIdx     = 0,
        nodeIdx      = 0,
        over         = false, --结束标记
        waitting     = false, --等待输入
    }
    return item
end

--重新构造msg数据
function M:CreateMsgData(cfg,node_data,eventId)

    local end_block = false
    local skip_one = true
    local jump_block = nil
    local node_offset = false
    local msg_count = #self.msg_list
    local bef_data = self.msg_list[msg_count]
    local data = self:GetMsgDataTemp()    
    local ad_cfg = self.starChatModel:GetAdCfg(cfg.accountID)
    --昵称
    if ad_cfg then
        data.name = i18NStr[ad_cfg.name]
        data.head = ad_cfg.head
    end

    if cfg.tips then
        data.accountID = cfg.accountID
        data.say       = cfg.tips
        data.bubbleType = BubbleType.Tips
        data.showHead   = false
    end

    --普通对话
    if cfg.say then
        data.accountID = cfg.accountID
        data.say       = cfg.say
        data.bubbleType = BubbleType.Normal
        data.showHead   = true
        if bef_data  then
            if bef_data.accountID == cfg.accountID  then
                data.bubbleType = BubbleType.Keep
                data.showHead = false
            end
        end
    end

    --自身
    if cfg.accountID == 0 then
        data.showHead = false
        data.bubbleType = BubbleType.Normal
        data.isMe = true
    end

    --选项
    if cfg.menu then
        self.keyNodeId = self.keyNodeId + 1
        data.accountID = 0
        data.keyNodeId = self.keyNodeId
        data.isMe = true


        local is_select = false
        if node_data and node_data.choice ~= 0 then
            is_select = true
        end
        if is_select then
            local choose_item = cfg.menu[node_data.choice]
            if choose_item == nil then
                choose_item = cfg.menu[1]
            end
            if choose_item then
                jump_block = {jump = choose_item.jump,file = choose_item.file}            
            end
            local new_event_id = eventId
            if choose_item.file then
                new_event_id = choose_item.file
            end
            local new_story_cfg = self.starChatModel:GetPriavteStory(new_event_id,choose_item.jump)
            self:UpdateMsgData(data,new_story_cfg[1])
            if data.over then
                self.keyNodeId = self.keyNodeId + 1
                data.keyNodeId = self.keyNodeId
            end
        else
            data.bubbleType = BubbleType.Options
            local options = {}
            for k,v in ipairs(cfg.menu or {}) do
                local item = { text = v.text,jump = v.jump}
                table.insert(options,item)
            end
            data.options = options
        end
        node_offset = true
    end

    --图片
    if cfg.img then
        data.accountID = cfg.accountID
        data.bubbleType = BubbleType.Poster
        data.showHead = true
        data.poster = cfg.img
        if bef_data  then
            if bef_data.accountID == cfg.accountID then
                data.showHead = false
            end
        end
    end
    
    --Emoji 

    if cfg.emoji then
        data.accountID = cfg.accountID
        data.bubbleType = BubbleType.Emoji
        data.showHead = true
        data.emoji = cfg.emoji
        if bef_data  then
            if bef_data.accountID == cfg.accountID then
                data.showHead = false
            end
        end
    end


    --邀请
    if cfg.invite then
        node_offset = true
        data.accountID = cfg.accountID
        data.bubbleType = BubbleType.Group
        data.showHead = true
        self.keyNodeId = self.keyNodeId + 1
        data.keyNodeId = self.keyNodeId
        cfg.tag_id = self.keyNodeId
        if bef_data  then
            if bef_data.accountID == cfg.accountID then
                data.showHead = false
            end
        end

        if node_data then
            data.accept = node_data.status ~= MsgStatus.Todo 
        end

        if not data.accept then
            end_block = true
        end

        local group_cfg = self.starChatModel:GetGroupCfg(cfg.invite)
        if group_cfg then
            data.group = {
                name = group_cfg.name,
                head = group_cfg.head,
                id   = cfg.invite,
            }
        end
    end

    --故事
    if cfg.story then
        data.accountID = cfg.accountID
        data.bubbleType = BubbleType.Invited
        data.showHead = true
        self.keyNodeId = self.keyNodeId + 1
        data.keyNodeId = self.keyNodeId
        cfg.tag_id = self.keyNodeId

        if bef_data  then
            if bef_data.accountID == cfg.accountID then
                data.showHead = false
            end
        end

        if node_data then
            if node_data.status ~= MsgStatus.Todo  then
                data.accept = true
                data.bubbleType = BubbleType.Accept 
            end
        end

        if not data.accept then
            end_block = true
        end
        

        data.storyFile = cfg.story
        local num_str = string.match(cfg.story,"%d+")
        data.storyId = tonumber(num_str)
        node_offset = true
    end

    --礼物
    if cfg.gift then
        node_offset = true
        data.accountID = cfg.accountID
        data.bubbleType = BubbleType.Gift
        data.showHead = true
        self.keyNodeId = self.keyNodeId + 1
        data.keyNodeId = self.keyNodeId
        cfg.tag_id     = self.keyNodeId
        if bef_data  then
            if bef_data.accountID == cfg.accountID then
                data.showHead = false
            end
        end
        if node_data then
            data.accept = node_data.status ~= MsgStatus.Todo 
        end

        if not data.accept then
            end_block = true
        end

        local awards = {}
        for k,v in pairs(cfg.gift or {}) do
            local item_cfg  = Configuration.item_config[v.itemID]
            if item_cfg then
                local item = {count = v.count,itemId = v.itemID, icon = item_cfg.icon,category = v.category,name = i18NStr["item_name_"..v.itemID]}
                table.insert(awards,item)
            end
        end
        data.awards = awards
    end

    if cfg.over then
        self.keyNodeId = self.keyNodeId + 1
        data.keyNodeId = self.keyNodeId
        data.over = true
        
        if node_data then
            if node_data.status ~= MsgStatus.Todo then
                data.over = false
            end
        end
        node_offset = true
    end

    if cfg.jump then
        jump_block = {jump = cfg.jump,file = nil}    
        data = nil
        skip_one = false
    end

    return data,node_offset,jump_block,skip_one,end_block
end

function M:OnUpdateMsgItem(item_info, data, data_idx)    
    local elemsBinder = item_info.elemsBinder
    local leftBinder  = item_info.leftBinder
    local rightBinder = item_info.rightBinder
    local middleBinder = item_info.middleBinder
    local is_me = data.isMe
    local target = item_info.left
    local dir = -1

    if is_me then
        target = item_info.right
        dir = 1
    end

    --系统提示
    if data.bubbleType == BubbleType.Tips then
        target = item_info.middle
        dir = 0
    end

    --方向
    if dir == 1 then
        target.optionsBinder.go:SetActive(false)
        target.posterBinder.go:SetActive(false)
        target.msgBinder.go:SetActive(false)
        target.keepBinder.go:SetActive(false)
        target.acceptBinder.go:SetActive(false)
        leftBinder.go:SetActive(false)
        middleBinder.go:SetActive(false)
        target.emojiBinder.go:SetActive(false)
    elseif dir == -1 then
        target.msgBinder.go:SetActive(false)
        target.keepBinder.go:SetActive(false)
        target.posterBinder.go:SetActive(false)
        target.invitedBinder.go:SetActive(false)
        target.groupBinder.go:SetActive(false)
        target.acceptBinder.go:SetActive(false)
        target.giftBinder.go:SetActive(false)
        target.waitBinder.go:SetActive(false)
        target.emojiBinder.go:SetActive(false)
        rightBinder.go:SetActive(false)
        middleBinder.go:SetActive(false)
    elseif dir == 0 then
        rightBinder.go:SetActive(false)
        leftBinder.go:SetActive(false)
    end

    target.go:SetActive(true)
    local bubble_type = data.bubbleType

    if data.showHead then
        local headBinder = target.headBinder
        headBinder.go:SetActive(true)
        headBinder.nickName.text = data.name
        headBinder.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(data.head)
    else
        local headBinder = target.headBinder
        if headBinder then
            headBinder.go:SetActive(false)
        end
    end


    --等待输入
    if data.waitting then
         local waitBinder = target.waitBinder
         waitBinder.go:SetActive(true)

         if data.showHead then
            waitBinder.waitBgRtf.anchoredPosition = Vector2.New(159.5,-18.4)
        else
            waitBinder.waitBgRtf.anchoredPosition = Vector2.New(159.5,29)
        end
        return
    end

    if bubble_type == BubbleType.Tips then
        middleBinder.tips.text = i18NStr[data.say]
    end

    if bubble_type == BubbleType.Normal then
        --正常消息
        local msgBinder = target.msgBinder
        msgBinder.go:SetActive(true)
        msgBinder.msg.text = i18NStr[data.say]
        local sizeInfo = data.size
        msgBinder.msgBgEle.enabled = sizeInfo.eable_limit
    end

    if bubble_type == BubbleType.Keep then
        --继续对话
        local keepBinder = target.keepBinder
        keepBinder.go:SetActive(true)
        keepBinder.msg.text = i18NStr[data.say]
        local sizeInfo = data.size
        keepBinder.keepBgEle.enabled = sizeInfo.eable_limit
    end

    if bubble_type == BubbleType.Options then
        --选项
        local options = data.options
        local optionsBinder = target.optionsBinder
        optionsBinder.go:SetActive(true)
        for k,go in pairs(optionsBinder.options or {}) do
            local item = options[k]
            if item then
                local ele = CommonHelper.GetUIElemBinder(go)
                ele.optionTxt.text = i18NStr[item.text]
                go:SetActive(true)
            else
                go:SetActive(false)
            end
        end
    end

    if bubble_type == BubbleType.Emoji then
        local emojiBinder = target.emojiBinder
        emojiBinder.go:SetActive(true)
        local truly_name = emoji_2_msg[data.emoji]
        emojiBinder.emoji.sprite = self.uiResLoaderCmptCache:LoadStarEmoji(truly_name)
        if not data.isMe then
            local sizeInfo = data.size
            local set_pos = sizeInfo.set_pos
            emojiBinder.rtf.anchoredPosition = Vector3.New(set_pos.x,set_pos.y,set_pos.z)
        end
    end

    if bubble_type == BubbleType.Poster then
        --图片
        local posterBinder = target.posterBinder
        posterBinder.go:SetActive(true)
        posterBinder.imgContent.sprite = self.uiResLoaderCmptCache:LoadStarLinkPoster(data.poster)
        local sizeInfo = data.size
       
        local set_w = sizeInfo.set_w
        if set_w > 0 then
            posterBinder.imgContentRtf.sizeDelta = Vector2.New(set_w - 50,262 )
            posterBinder.rtf.sizeDelta = Vector3.New(set_w,302)

        end

        if not data.isMe then
            local set_pos = sizeInfo.set_pos
            posterBinder.rtf.anchoredPosition = Vector3.New(set_pos.x,set_pos.y,set_pos.z)
        end
    end

    if bubble_type == BubbleType.Accept then
        --接受邀请
        local acceptBinder = target.acceptBinder
        acceptBinder.go:SetActive(true)
        acceptBinder.acceptName.text = i18NStr.starlink_talk_text_story_title
        acceptBinder.reviewTxt.text = i18NStr.starlink_talk_text_story_review
        local sizeInfo = data.size
        if not data.isMe then
            local set_pos = sizeInfo.set_pos
            acceptBinder.rtf.anchoredPosition = Vector3.New(set_pos.x,set_pos.y,set_pos.z)
        end
    end

    if bubble_type == BubbleType.Invited then
        -- 邀请
        local invitedBinder = target.invitedBinder
        invitedBinder.go:SetActive(true)
        invitedBinder.invitedName.text = i18NStr.starlink_talk_text_story_title
        invitedBinder.enterTxt.text = string.format(i18NStr.starlink_talk_text_story_connect,data.name) 
        local sizeInfo = data.size
        if not data.isMe then
            local set_pos = sizeInfo.set_pos
            invitedBinder.rtf.anchoredPosition = Vector3.New(set_pos.x,set_pos.y,set_pos.z)
        end
    end

    if bubble_type == BubbleType.Group then
        --群组邀请
        local groupBinder = target.groupBinder
        groupBinder.go:SetActive(true)
        groupBinder.joinTxt.text = i18NStr.starlink_talk_text_invite_join
        groupBinder.joinAldTxt.text = i18NStr.starlink_talk_text_invite_joined
        groupBinder.invitedName.text = i18NStr.starlink_talk_text_invite_title
        groupBinder.groupTip.text = i18NStr.starlink_talk_text_invite_text
        local group = data.group
        groupBinder.groupName.text = i18NStr[group.name]
        groupBinder.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(group.head)
        local sizeInfo = data.size
        if not data.isMe then
            local set_pos = sizeInfo.set_pos
            groupBinder.rtf.anchoredPosition = Vector3.New(set_pos.x,set_pos.y,set_pos.z)
        end
        if data.accept then
            groupBinder.joinAldBtn:SetActive(true)
            groupBinder.joinBtn:SetActive(false)
        else
            groupBinder.joinAldBtn:SetActive(false)
            groupBinder.joinBtn:SetActive(true)
        end
    end

    if bubble_type == BubbleType.Gift then
        --收到礼物
        local giftBinder = target.giftBinder
        giftBinder.go:SetActive(true)
        giftBinder.invitedName.text = i18NStr.starlink_talk_text_gift_title
        giftBinder.reciveTip.text = i18NStr.starlink_talk_text_gift_text
        giftBinder.reciveTxt.text = i18NStr.starlink_talk_text_gift_claim
        giftBinder.reciveAldTxt.text = i18NStr.starlink_talk_text_gift_claimed
        local award = data.awards[1]
        giftBinder.goodsName.text = string.format("%s*%s", award.name,award.count)
        giftBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(award.icon)
        giftBinder.icon:SetNativeSize()
        local sizeInfo = data.size
        if not data.isMe then
            local set_pos = sizeInfo.set_pos
            giftBinder.rtf.anchoredPosition = Vector3.New(set_pos.x,set_pos.y,set_pos.z)
        end
        if data.accept then
            giftBinder.reciveAldBtn:SetActive(true)
            giftBinder.reciveBtn:SetActive(false)
        else
            giftBinder.reciveAldBtn:SetActive(false)
            giftBinder.reciveBtn:SetActive(true)
        end
    end
end

function M:TriggerNextBlock(next_block_info)
    --继续追加对话
    local is_debug = self.starChatModel:GetIsDebug()
    if next_block_info == nil then
        log("中断！！！！！")
        return
    end
    local eventId = next_block_info.file
    local story_cfg = self.starChatModel:GetPriavteStory(eventId,next_block_info.jump,next_block_info.skip_one)
    for k,cfg in pairs(story_cfg or {}) do
        local item,_,jump_block,skip_one,end_block = self:CreateMsgData(cfg,nil,eventId)
        if item then
            item.blongEventId = eventId
            item.curEventId   = eventId
            item.forAccountID = self.forAccountID
            table.insert(self.delay_msg_list,item)
            --这里做事件标记处理
            if item.over then
                local send_over = true
                if item.bubbleType == BubbleType.Gift or item.bubbleType == BubbleType.Invited or item.bubbleType == BubbleType.Group then
                    if item.accept then
                        send_over = true
                    else
                        send_over = false
                    end
                end

                if send_over and (not is_debug) then
                    -- log("发送事件结束。。。。x0")
                    self.starChatModel:chatRoomAction(item.forAccountID,item.curEventId,item.keyNodeId,CtrlType.EndStory,1)  
                end
            end
        end
        --跳转
        if jump_block then
            local jump_eventId = eventId
            if jump_block.file then
                jump_eventId = jump_block.file
                self.keyNodeId = 0
            end
            local new_next_block_info ={file = eventId,jump = jump_block.jump,text = "",skip_one = false} 
            self:TriggerNextBlock(new_next_block_info)
        end

        if end_block then
            break
        end
    end
    
end


function M:TriggerLinearBlock(liner_cfg)

    local is_debug = self.starChatModel:GetIsDebug()
    local eventId = liner_cfg.eventId
    local find_block,start_idx = self.starChatModel:GetPriavteStoryBlockByTagId(liner_cfg.tag_id,eventId)
    if find_block == nil then
        return
    end
    for _,cfg in ipairs(find_block or {}) do
        if _ > start_idx then
            local item,_,jump_block,skip_one,end_block = self:CreateMsgData(cfg,nil,eventId)

            if item then
                item.blongEventId = eventId
                item.curEventId   = eventId
                item.forAccountID = self.forAccountID
                table.insert(self.delay_msg_list,item)
                --这里做事件标记处理
                if item.over then
                    local send_over = true
                    if item.bubbleType == BubbleType.Gift or item.bubbleType == BubbleType.Invited or item.bubbleType == BubbleType.Group then
                        if item.accept then
                            send_over = true
                        else
                            send_over = false
                        end
                    end

                    if send_over and (not is_debug) then
                        -- log("发送事件结束。。。。x0")
                        self.starChatModel:chatRoomAction(item.forAccountID,item.curEventId,item.keyNodeId,CtrlType.EndStory,1)  
                    end
                end
            end

            --跳转
            if jump_block then
                local jump_eventId = eventId
                if jump_block.file then
                    jump_eventId = jump_block.file
                    self.keyNodeId = 0
                end
                local new_next_block_info ={file = eventId,jump = jump_block.jump,text = "",skip_one = false} 
                self:TriggerNextBlock(new_next_block_info)
            end

            if end_block then
                break
            end
        end
    end
end

function M:PlayDelayMsg()
    self:StopPlayCor()
    self.play_msg_cor = coroutine.start(self.PlayMsgOneByOneCor, self,1)
end

function M:PlayMsgOneByOneCor(start_idx)
    local count = #self.delay_msg_list
    start_idx = start_idx  or 1
    for i = start_idx,count do 
        local len = #self.msg_list
        local bef_data = self.msg_list[len]
        local item = self.delay_msg_list[i]

        if i >= count then
            self.delay_msg_list = {}
        end

        if (not item.isMe) and item.bubbleType ~= BubbleType.Tips then
            item.waitting = true
        end

        if bef_data then
            if bef_data.accountID == item.accountID and item.bubbleType == BubbleType.Normal  then
                item.bubbleType = BubbleType.Keep
                item.showHead = false
            end
        end

        table.insert(self.msg_list,item)
        if self.is_active then
            self.msg_list_view:UpdateListData(self.msg_list)
        end
        self:ScrollToBottom()
        coroutine.wait(1.5)
        if self.is_active then
            item.waitting = false
            self.msg_list_view:UpdateListData(self.msg_list)
        end
        self.play_idx = i
      
        coroutine.wait(0.5)
    end
    self.delay_msg_list = {}
    self.play_idx = nil
end

function M:ScrollToBottom()
    self.msg_list_view:ScrollTo(#self.msg_list)
end

function M:OnClickHead(go,item_info)
    
    if self.is_group then
        local data = item_info.data
        local page_data = {accountId = data.accountID }
        Event.Brocast(InternalEvt.star_chat_page_open,StarChatPageType.InfoPage,page_data,self.is_group)
    else
        CommonHelper.GameFlowLog("starLink_channel_btn_info_click",nil,nil,self.friend_data.accountId)
        Event.Brocast(InternalEvt.star_chat_page_open,StarChatPageType.InfoPage,self.friend_data,self.is_group)
    end

end

function M:OnClickEnter(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local is_debug = self.starChatModel:GetIsDebug()
    if is_debug then
        self.starChatModel:debugAction(data.forAccountID,data.curEventId,data.keyNodeId,CtrlType.EnterStory,0,data.storyId,nil)  
    else
        if os.time() - self.last_action_time >= 1 then
            self.last_action_time = os.time()
            self.starChatModel:chatRoomAction(data.forAccountID,data.curEventId,data.keyNodeId,CtrlType.EnterStory,0,data.storyId,nil)  
        end
       
    end
end

function M:OnClickRecive(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
  
    local awards = data.awards
    local is_debug = self.starChatModel:GetIsDebug()
    if is_debug then
        self.starChatModel:debugAction(data.forAccountID,data.curEventId,data.keyNodeId,CtrlType.Receive,0,nil,nil,awards) 
    else
        if os.time() - self.last_action_time >= 1 then
            self.last_action_time = os.time()
            self.starChatModel:chatRoomAction(data.forAccountID,data.curEventId,data.keyNodeId,CtrlType.Receive,0,nil,nil,awards)  
        end
    end
end

function M:OnClickJoin(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local group = data.group
    local is_debug = self.starChatModel:GetIsDebug()
    if is_debug then
        self.starChatModel:debugAction(data.forAccountID,data.curEventId,data.keyNodeId,CtrlType.AcceptInvite,0,nil,group.id)
    else
        if os.time() - self.last_action_time >= 1 then
            self.last_action_time = os.time()
            self.starChatModel:chatRoomAction(data.forAccountID,data.curEventId,data.keyNodeId,CtrlType.AcceptInvite,0,nil,group.id)  
        end
    end
end

function M:OnClickReview(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local file_name = data.storyFile
    CommonHelper.PlayStoryByFileName(file_name,nil,true)
end

function M:OnClickOption(go,idx,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local options = data.options

    local is_debug = self.starChatModel:GetIsDebug()
    if is_debug then
        self.starChatModel:debugAction(data.forAccountID,data.curEventId,data.keyNodeId,CtrlType.Reply,idx)
    else
        if os.time() - self.last_action_time >= 1 then
            self.last_action_time = os.time()
            self.starChatModel:chatRoomAction(data.forAccountID,data.curEventId,data.keyNodeId,CtrlType.Reply,idx)
        end
        
    end 
end

function M:OnClickPoster(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local posters = {data.poster}
    UIHelper.ShowView(UIViewDef.StarChatImg,posters)
end

function M:OnClickBack()
    CommonHelper.GameFlowLog("starLink_channel_btn_back_click",nil,nil,self.friend_data.accountId)
    self:SetActive(false)
end

function M:OnClickMenu()
    CommonHelper.GameFlowLog("starLink_channel_btn_info_click",nil,nil,self.friend_data.accountId)
    Event.Brocast(InternalEvt.star_chat_page_open,StarChatPageType.InfoPage,self.friend_data,self.is_group)
end

function M:OnChatRoomAction(data,req_data)

    --same page ???
    if not self.rec_history then
        return
    end
    if req_data.accountId ~= self.friend_data.accountId then
        return
    end

    if not self.is_active then
        return
    end

    local is_debug = self.starChatModel:GetIsDebug()
    if req_data.type == CtrlType.Reply then

        if #self.delay_msg_list > 0 then
           return
        end
        local next_block_info = nil
        --这里就需要改变，list data的数据了，如果是正常回复，那么找到最新的menu做数据修改，再刷新，不在执行最初的数据
        for _,item in ipairs(self.msg_list or {}) do
            if item.bubbleType == BubbleType.Options then
                local select_item = item.options[req_data.choice]
                item.bubbleType = BubbleType.Normal
                local eventId = item.blongEventId 
                if select_item.file then
                    self.keyNodeId = 0
                    eventId = select_item.file
                end
                local story_cfg = self.starChatModel:GetPriavteStory(eventId,select_item.jump)
                --更新数据
                self:UpdateMsgData(item,story_cfg[1])
                if story_cfg[1] and story_cfg[1].over then
                    item.over = true
                end

                item.size = nil
                if item.over then
                   --新的回复，那么keyNodeId + 1
                    self.keyNodeId = self.keyNodeId + 1
                    item.keyNodeId = self.keyNodeId
                    if not is_debug then
                        -- log("发送事件结束。。。。x-1")
                        self.starChatModel:chatRoomAction(item.forAccountID,item.curEventId,item.keyNodeId,CtrlType.EndStory,1)  
                    end
                end
                --这时候，需要触发新的对话
                next_block_info = {file = eventId,jump = select_item.jump,text = select_item.text,skip_one = true} 
                break
            end
        end



        --先刷新，模拟发送
        self.msg_list_view:UpdateListData(self.msg_list)
        self:ScrollToBottom()

    
        --wait pop msg item 
        --等待0.5s触发下一段对话
        self.delay_msg_list = {}
        self:StopDelayTimer()
        self:TriggerNextBlock(next_block_info)
        self.delayTimer = self.timerTable:Append(function ()
            self:ScrollToBottom()
            self:PlayDelayMsg()
        end,DelayTime,1)     

    elseif req_data.type == CtrlType.Receive then
        local liner_cfg = nil
        for _,item in ipairs(self.msg_list or {}) do
            if item.bubbleType == BubbleType.Gift and item.accept == false then
                item.accept = true
                liner_cfg = {tag_id = item.keyNodeId,eventId = item.blongEventId}
                if item.over then
                    self.keyNodeId = self.keyNodeId + 1
                    item.keyNodeId = self.keyNodeId
                    if not is_debug then
                        -- log("发送事件结束。。。。x1")
                        self.starChatModel:chatRoomAction(item.forAccountID,item.curEventId,item.keyNodeId,CtrlType.EndStory,1)  
                    end
                end
                break
            end
        end
        --先刷新
        self.msg_list_view:UpdateListData(self.msg_list)
        self:ScrollToBottom()

        --等待0.5s触发下一段对话
        self.delay_msg_list = {}
        self:StopDelayTimer()
        self.delayTimer = self.timerTable:Append(function ()
            self:TriggerLinearBlock(liner_cfg)
            self:ScrollToBottom()
            self:PlayDelayMsg()
        end,DelayTime,1)

        if req_data.awards and #req_data.awards > 0 then
            CommonHelper.ShowReward(req_data.awards)
        end
    elseif req_data.type == CtrlType.EnterStory then
        local liner_cfg = nil
        local play_story_name = nil
        for _,item in ipairs(self.msg_list or {}) do
            if item.bubbleType == BubbleType.Invited and item.accept == false then

                --这里修改表现
                item.accept = true
                item.bubbleType = BubbleType.Accept
                if item.showHead then
                    item.size.set_pos = {x = 520,y = -80,z = 0}
                else
                    item.size.set_pos = {x = 520,y = -34,z = 0}
                end
                play_story_name = item.storyFile
                liner_cfg = {tag_id = item.keyNodeId,eventId = item.blongEventId}
                if item.over then
                    self.keyNodeId = self.keyNodeId + 1
                    item.keyNodeId = self.keyNodeId
                    if not is_debug then
                        -- log("发送事件结束。。。。x2")
                        self.starChatModel:chatRoomAction(item.forAccountID,item.curEventId,item.keyNodeId,CtrlType.EndStory,1)  
                    end
                end
                break
            end
        end
        self.msg_list_view:UpdateListData(self.msg_list)
        self:ScrollToBottom()

        --等待0.5s触发下一段对话
        self.delay_msg_list = {}
        self:StopDelayTimer()
        self.delayTimer = self.timerTable:Append(function ()
            self:TriggerLinearBlock(liner_cfg)
            self:ScrollToBottom()
            self:PlayDelayMsg()
        end,DelayTime,1)
        
        if play_story_name then
            CommonHelper.PlayStoryByFileName(play_story_name,nil,true)
        end
    elseif req_data.type == CtrlType.AcceptInvite then
        local liner_cfg = nil
        for _,item in ipairs(self.msg_list or {}) do
            if item.bubbleType == BubbleType.Group and item.accept == false then
                item.accept = true
                liner_cfg = {tag_id = item.keyNodeId,eventId= item.eventId}
                if item.over then
                    self.keyNodeId = self.keyNodeId + 1
                    item.keyNodeId = self.keyNodeId
                    if not is_debug then
                        self.starChatModel:chatRoomAction(item.forAccountID,item.curEventId,item.keyNodeId,CtrlType.EndStory,1)  
                    end
                end
                break
            end
        end

        self.msg_list_view:UpdateListData(self.msg_list)
        self:ScrollToBottom()

        --等待0.5s触发下一段对话
        self.delay_msg_list = {}
        self:StopDelayTimer()
        self.delayTimer = self.timerTable:Append(function ()
            self:TriggerLinearBlock(liner_cfg)
            self:ScrollToBottom()
            self:PlayDelayMsg()
        end,DelayTime,1)
    elseif req_data.type == CtrlType.EndStory then
        log("do something....")
    end
end

function M:OnChatRoomGroupChat(_,req_data)
    
    self:OnChatRoomChat(_,req_data)
end

function M:OnChatRoomChat(_,req_data)    
    if not self.is_active then
        return
    end

    if req_data.accountId ~= self.friend_data.accountId then
        return
    end

    self.rec_history = true
    local data = self.starChatModel:GetChatMsgData()
    self.root_data = data
    local cur_event_id = data.currentEventID  --当前的event id
    local cur_node_id  = data.currentNodeID   --当前node id
    local events = data.events
    for k,v in ipairs(events or {}) do
        table.sort( v.nodes,function (a,b)
            return a.id < b.id
        end)
        self.keyNodeId = 0
        self:LoadBlockMsg(v,1,v.eventId,"Start",cur_event_id,cur_node_id,false)
    end

    self.cache_list = {}
    --这里处理一下数据多过的情况
    if #self.msg_list >= 20 then
        --只把最后的20条新先放出来
        local temp_list = TableUtil.CloneTable(self.msg_list)
        self.msg_list = {}
        for i = 1,#temp_list do
            local item = temp_list[i]
            if i >= #temp_list - 19 then
                table.insert(self.msg_list,item)
            else
                table.insert(self.cache_list,item)
            end
        end
    end

    self.msg_list_view:UpdateListData(self.msg_list)
    self.msg_list_view:ScrollTo(#self.msg_list)
end

function M:OnLoginBack()


end

--递归完成
function M:LoadBlockMsg(event_data,node_idx,eventId,_block_name,cur_event_id,cur_node_id,is_jump,_end_block)

    if _end_block then
        return
    end

    local block_name = _block_name == nil and "Start" or _block_name
    local story_cfg = self.starChatModel:GetPriavteStory(eventId,block_name,is_jump)
    for _,cfg in ipairs(story_cfg or {}) do
        local node_data = event_data.nodes[node_idx]
        local item,node_offset,jump_block,skip_one,end_block = self:CreateMsgData(cfg,node_data,eventId)
        if item then
            item.blongEventId = eventId
            item.curEventId   = cur_event_id
            item.curNodeId    = cur_node_id
            item.forAccountID = self.forAccountID



            table.insert(self.msg_list,item)
            if item.over then
                --这里需要判断到底要不要end ,因为这个end会附带到一些事件之内
                local send_over = true
                if item.bubbleType == BubbleType.Gift  or item.bubbleType == BubbleType.Invited or item.bubbleType == BubbleType.Group then
                    if item.accept then
                        send_over = true
                    else
                        send_over = false
                    end
                end

                local is_debug = self.starChatModel:GetIsDebug()
                if send_over and (not is_debug) then
                    local check_node_data = event_data.nodes[item.keyNodeId]
                    if check_node_data == nil or check_node_data.status == MsgStatus.Todo then
                        self.starChatModel:chatRoomAction(item.forAccountID,item.curEventId,item.keyNodeId,CtrlType.EndStory,1)  
                    end
                end
            end
        end

        if node_offset then
            node_idx = node_idx + 1
        end
        if jump_block then
            --跳转到其他的块
            local jump_eventId = eventId
            if jump_block.file then
                jump_eventId = jump_block.file
                self.keyNodeId = 0
            end
            self:LoadBlockMsg(event_data,node_idx,jump_eventId,jump_block.jump,cur_event_id,cur_node_id,skip_one,end_block)
        end

        if end_block then
            break
        end
    end
end


function M:UpdateMsgData(orgin_data,cfg)

    local data = orgin_data
    if cfg.say then
        data.say        = cfg.say
        data.bubbleType = BubbleType.Normal
    end

    --选项
    if cfg.menu then
        local is_select = false
        data.bubbleType = BubbleType.Options
        local options = {}
        for k,v in ipairs(cfg.menu or {}) do
            local item = { text = v.text,jump = v.jump}
            table.insert(options,item)
        end
        data.options = options
        data.keyNodeId = self.keyNodeId + 1
    end

    --图片
    if cfg.img then
        data.bubbleType = BubbleType.Poster
        data.poster = cfg.img
    end

    --表情
    if cfg.emoji then
        data.bubbleType = BubbleType.Emoji
        data.emoji = cfg.emoji
    end

    if cfg.over then
        data.over = cfg.over
    end
    
    return data
end

function M:StopDelayTimer()
    if self.delayTimer then
        self.delayTimer:Stop()
        self.delayTimer = nil
    end
end

function M:OnHide()

    if self.is_group then
        self.starChatModel:chatRoomGroupList(nil,0,80)     
    else
        self.starChatModel:chatRoomChatList(nil,0,80,self.friend_data.accountId) 
    end

    self:StopPlayCor()
    self:StopDelayTimer()
    self.play_idx = nil
    self.delay_msg_list = {}
    self.rec_history = false
    self.last_action_time = 0
end

function M:StopPlayCor()
    if self.play_msg_cor ~= nil then
        coroutine.stop(self.play_msg_cor)
        self.play_msg_cor = nil
    end
end

function M:UpdateLanguage()
    
end

function M:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopPlayCor()
    self:OnUnInitEvent()
end

return M