--通讯录
local UIListView = require "UIView/Common/UIListView"
local PageBase   = require "UIView/KindFungus/PageBase"
local TimerTable   = require "Common/TimerTable"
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
}

local CtrlType = {
    Reply        = 0, --回复
    Receive      = 1, --领取奖励
    EnterStory   = 2, --进入剧情
    AcceptInvite = 3, --接受邀请
    EndStory     = 99, --终止
}

function M:Init()
    local elemsBinder = self.elemsBinder
    self.msg_list_view        = nil
    self.checkEle             = nil
    self.is_group             = false
    self.friend_data          = nil
    self.root_data            = nil
    self.msg_list             = {}
    self.forAccountID         = 0
    self.next_trigger_block   = nil
    self.timerTable           = TimerTable.new()
    self.delayTimer           = nil
    self.keyNodeId            = 0
    self.delay_msg_list       = {}
    self.play_msg_cor         = nil
    self.ad_cfgs              = nil
    self.friend_id            = nil
    self.checkEle             = CommonHelper.GetUIElemBinder(elemsBinder.checkGo)
    self.msg_list_view        = UIListView.new(elemsBinder.chatListView, self.OnInitMsgItem, self.OnUpdateMsgItem, self)
    self.msg_list_view:SetItemSizeFun(self.OnSetMsgItemSize)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.backBtn,self.OnClickBack) 
    UITools.AddSelfClickHandle(self,elemsBinder.menuBtn,self.OnClickMenu) 
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:SetData(accountID,link_file)
    local elemsBinder   = self.elemsBinder
    self.friend_id      = accountID
    self.is_group       = false
    self.msg_list       = {}
    self.delay_msg_list = {}
    self.keyNodeId      = 0
    self.msg_list_view:UpdateListData(self.msg_list)
    --处理下hisory
    local cfg = self:GetAdCfg(accountID)
    for k, v in pairs(cfg.history or {}) do
        self.keyNodeId = 0
        self:LoadBlockMsgLinear(v,"Start",false,false)
    end

    if cfg then
        elemsBinder.title.text = i18NStr[cfg.name]
    end

    self.msg_list_view:UpdateListData(self.msg_list)
    self.msg_list_view:ScrollTo(#self.msg_list)

    ---现在加入，待播放的msg list
    if link_file then
        self:LoadBlockMsgLinear(link_file,"Start",false,true)
        self:PlayDelayMsg()
        self:PushHistory(link_file)
    end
end

function M:SetAdCfg(cfg)

    self.ad_cfgs = TableUtil.CloneTable(cfg)
end

function M:PushHistory(accountID,link_name)
    for k,v in pairs(self.ad_cfgs or {}) do
        if v.accountID == accountID then
            if v.history == nil then
                v.history = {link_name}
            else
                table.insert(v.history,link_name)
            end
            break
        end
    end
end

function M:GetAdCfg(id)
    if self.ad_cfgs then
       return self.ad_cfgs[id]
    end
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
                set_pos = {x = 29,y = -24,z = 0}
            else
                item_height = 302
                set_pos = {x = 29,y = 24,z = 0}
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
    elseif bubble_type == BubbleType.Tips then
        item_height = 40
    end

    data.size = {
        eable_limit = eable_limit,
        item_height = item_height,
        set_pos     = set_pos,
        set_w       = set_w
    }
    return item_height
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
    }

    item_info.middle = {
        go   = middleBinder.go,
        tips = middleBinder.tips,
    }

    --添加事件进去
    local left = item_info.left
    local right = item_info.right
    UITools.AddSelfClickHandle(self, headBox, self.OnClickHead,item_info)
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
function M:CreateMsgData(cfg) 
    local jump_block = nil
    local bef_data =  nil
    local msg_count = #self.msg_list
    bef_data = self.msg_list[msg_count]
 
    local data = self:GetMsgDataTemp()    
    local ad_cfg = self:GetAdCfg(cfg.accountID)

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
            if bef_data.accountID == cfg.accountID then
                data.bubbleType = BubbleType.Keep
                data.showHead = false
            end
        end
    end

    --选项
    if cfg.menu then
        self.keyNodeId = self.keyNodeId + 1
        data.accountID = 0
        data.isMe = true
        data.keyNodeId = self.keyNodeId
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

    if cfg.accountID == 0 then
        data.showHead = false
        data.isMe = true
    end

    --邀请
    if cfg.invite then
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

        data.storyFile = cfg.story
        local num_str = string.match(cfg.story,"%d+")
        data.storyId = tonumber(num_str)
    end

    --礼物
    if cfg.gift then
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
    end

    if cfg.jump then
        jump_block = {jump = cfg.jump,file = nil}    
        data = nil
    end

    return data,jump_block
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

    elseif dir == -1 then
        target.msgBinder.go:SetActive(false)
        target.keepBinder.go:SetActive(false)
        target.posterBinder.go:SetActive(false)
        target.invitedBinder.go:SetActive(false)
        target.groupBinder.go:SetActive(false)
        target.acceptBinder.go:SetActive(false)
        target.giftBinder.go:SetActive(false)
        target.waitBinder.go:SetActive(false)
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
            waitBinder.waitBgRtf.anchoredPosition = Vector2.New(159.5,29.4)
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

    if bubble_type == BubbleType.Poster then
        --图片
        local posterBinder = target.posterBinder
        posterBinder.go:SetActive(true)
        posterBinder.imgContent.sprite = nil
        local sizeInfo = data.size

        if not data.isMe then
            local set_pos = sizeInfo.set_pos
            posterBinder.rtf.anchoredPosition = Vector3.New(set_pos.x,set_pos.y,set_pos.z)
        end
        local set_w = sizeInfo.set_w
        if set_w > 0 then
            posterBinder.imgContentRtf.sizeDelta = Vector2.New(set_w - 50,262 )
            posterBinder.rtf.sizeDelta = Vector3.New(set_w,302)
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
        giftBinder.invitedName.text = i18NStr.starLink_text_info_gift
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


function M:PlayDelayMsg()
    self:StopPlayCor()
    self.play_msg_cor = coroutine.start(self.PlayMsgOneByOneCor, self)
end

function M:OnHide()
    self:StopPlayCor()
end

function M:PlayMsgOneByOneCor()

    local bef_msg = nil
    local count = #self.delay_msg_list
    for i = 1,count do 
        local len = #self.msg_list
        local item = self.delay_msg_list[i]
        if (not item.isMe) and item.bubbleType ~= BubbleType.Tips then
            item.waitting = true
        end
        local bef_data = self.msg_list[len]
        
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
        coroutine.wait(0.5)
    end
    self.delay_msg_list = {}
end

function M:ScrollToBottom()
    self.msg_list_view:ScrollTo(#self.msg_list)
end

function M:OnClickHead(go,item_info)


end

function M:OnClickOption(go,idx,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local options = data.options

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
    self:SetActive(false)
end

function M:OnClickMenu()

    local ad_cfg = self:GetAdCfg(self.friend_id)
    Event.Brocast(InternalEvt.on_phone_jump_page,9,ad_cfg)
end


function M:LoadLinkCfg(link_name,block_name)
    local cfg = Configuration.GetLinkConfig(link_name)
    if block_name == nil then
        return cfg
    end
    local cut_cfg = cfg[block_name]
    return cut_cfg
end


--递归完成线性对话
function M:LoadBlockMsgLinear(link_name,_block_name,is_jump,is_delay_list)
    local block_name = _block_name == nil and "Start" or _block_name
    local story_cfg = self:LoadLinkCfg(link_name,block_name)
    for _,cfg in ipairs(story_cfg or {}) do
        local item,jump_block = self:CreateMsgData(cfg,nil,0)
        if item then
            item.forAccountID = self.forAccountID
            if is_delay_list then
                table.insert(self.delay_msg_list,item)
            else
                table.insert(self.msg_list,item)
            end
        end
        if jump_block then
            --跳转到其他的块
            local jump_eventId = nil
            if jump_block.file then
                jump_eventId = jump_block.file
                self.keyNodeId = 0
            end
            self:LoadBlockMsgLinear(link_name,jump_block.jump,true,is_delay_list)
        end
    end
end


function M:StopDelayTimer()
    if self.delayTimer then
        self.delayTimer:Stop()
        self.delayTimer = nil
    end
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