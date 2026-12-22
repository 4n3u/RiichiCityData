--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/10/30 11:17:27
    Comment: 
]]
local M = class()

--网络消息
local RSP = {}
--此模块使用到的事件定义
InternalEvt.star_chat_select_comment = "star_chat_select_comment"
InternalEvt.star_chat_page_open      = "star_chat_page_open"
InternalEvt.star_chat_enter_notice   = "star_chat_enter_notice"
InternalEvt.star_chat_debug_play     = "star_chat_debug_play"

NetEvt.chatRoomEntrance     = "chatRoomEntrance"
NetEvt.chatRoomChatList     = "chatRoomChatList"
NetEvt.chatRoomChat         = "chatRoomChat"
NetEvt.chatRoomAction       = "chatRoomAction"
NetEvt.chatRoomBlogs        = "chatRoomBlogs"
NetEvt.chatRoomComment      = "chatRoomComment"
NetEvt.chatRoomLike         = "chatRoomLike"
NetEvt.chatRoomTop          = "chatRoomTop"
NetEvt.chatRoomStories      = "chatRoomStories"
NetEvt.chatRoomGroupList    = "chatRoomGroupList"
NetEvt.chatRoomGroupChat    = "chatRoomGroupChat"
NetEvt.chatRoomBlogMarkRead = "chatRoomBlogMarkRead"

local _instance
--初始化
function M:Init()
    _instance              = self
    self.group_list        = {}
    self.ad_list           = {}
    self.blog_list         = {}
    self.like_blog_list    = {}
    self.private_blog_list = {}
    self.birth_roles_list  = {}
    self.notice_roles_list = {}
    self.unlocked_list     = {}
    self.chat_msg_data     = nil
    self.is_debug          = false
    self.can_send_net      = true
end

--清理
function M:Release()
    _instance = nil

end

--有没有雀士今天生日？
function M:HasBirthday()
    local flag = false
    return flag
end

function M:SetIsDebug(flag)
    self.is_debug = flag
end

function M:GetIsDebug()
    return self.is_debug
end

function M:SetDebugData(data)
    self.debug_data = data
end

function M:GetDebugData()
    return self.debug_data
end

function M:GetRecentMsg(eventId)
    return "这是最近的消息"
end


function M:ResetSendNet()
    self.can_send_net = true
end

function M:GetMainPageData()
    return self.main_page_data
end

function M:GetHasMsgNotice()
    if self.main_page_data then
        return self.main_page_data.chatRedPoint or self.main_page_data.groupChatRedPoint or self.main_page_data.blogRedPoint
    end
    return false
end

function M:GetPriavteStory(eventId,block_name,cutting)
    if eventId == nil then
        return
    end

    local link_name = "link_"..eventId
    local cfg = Configuration.GetLinkConfig(link_name)
    if block_name == nil then
        return cfg
    end

    if cfg then
        local cut_cfg = cfg[block_name]
        if cut_cfg and cutting then
            --裁剪掉第一句话
            local new_list = {}
            for k,v in ipairs(cut_cfg or {}) do
                if k ~= 1 then
                    table.insert(new_list,v)
                end
            end
            return new_list
        end
        return cut_cfg
    end
end

function M:GetPriavteStoryBlockByTagId(tag_id,eventId)

    if tag_id == nil then
        return 
    end
    local link_name = "link_"..eventId
    local cfg = Configuration.GetLinkConfig(link_name)
    for k,tb in pairs(cfg or {}) do
        for _,item in pairs(tb or {}) do
            if item.tag_id == tag_id then               
                return tb,_
            end
        end
    end
end

function M:GetBlogCfg(blog_id)
    local cfg = Configuration.blog_config[blog_id]
    return cfg
end


function M:GetChatMsgData()
    return self.chat_msg_data
end

function M:GetLikeNames(ids)

    local suffix = "，"
    local lantype = LocalizationUtil.GetLanguage() 
    if lantype == LanguageType.English or lantype == LanguageType.Korean then
        suffix = ", "
    end
    local names = ""
    for k,v in pairs(ids or {}) do
        local cfg = self:GetAdCfg(v)
        if cfg then
            if names == "" then
                names = i18NStr[cfg.name]
            else
                names = names..suffix..i18NStr[cfg.name]
            end
        end
    end
    return names
end

function M:GetAdCfg(id)
    local cfg = Configuration.ad_config[id]
    return cfg
end

function M:GetGroupCfg(id)
    local cfg = Configuration.group_config[id]
    return cfg
end

function M:GetCurFeelLevel(feel_value,is_awaken,oath_value)
    local charging_config = Configuration.charging_config
    local cur_level = 0
    local cur_feel = feel_value
    for i =1,5 do
        local cur_full_v = charging_config[i].exp
        if cur_feel >= cur_full_v then
            cur_level = i
        end
    end
    if is_awaken then
        if oath_value < 2000 then
            cur_level = 0
        elseif oath_value < 5000 then
            cur_level = 1
        elseif oath_value >= 5000 then
            cur_level = 2
        end
    end
    return cur_level
end

function M:GetBirthday(roleId)
    local role_config = Configuration.role_config
    local in_to_day = false
    local in_this_week = false
    local bday_str = "01.01"
    local cal_m = 1
    local cal_d = 1
    if role_config[roleId] then
        bday_str = role_config[roleId].birthday
        if bday_str == "" then
            return bday_str,in_to_day,in_this_week
        else
            local strs = string.split(bday_str,".")
            cal_m = tonumber(strs[1])
            cal_d = tonumber(strs[2])
        end
    end

    local date = os.date("*t")
    local month = date.month
    local day = date.day

    if month == cal_m and day == cal_d then
        in_to_day = true
        in_this_week = true
    else
        local bt_day,pass = self:GetDayDiff(month,day,cal_m,cal_d)
        if bt_day < 7 and (not pass) then
            in_this_week = true
        end
    end

    return bday_str,in_to_day,in_this_week
end

function M:GetDayDiff(a, b, c, d)
    local monthDays = {31,28,31,30,31,30,31,31,30,31,30,31}
    local function isValidDate(month, day)
        if month < 1 or month > 12 then return false end
        return day >= 1 and day <= monthDays[month]
    end
    if not (isValidDate(a, b) and isValidDate(c, d)) then
        return nil, "params error"
    end
    local function getTotalDays(month, day)
        local total = 0
        for i = 1, month - 1 do
            total = total + monthDays[i]
        end
        return total + day
    end
    local days1 = getTotalDays(a, b)
    local days2 = getTotalDays(c, d)
    return  math.abs(days1 - days2), days1 - days2 > 0 
end

function M:GetBlogList()
    return self.blog_list
end

function M:GetLikeBlogList()
  return self.like_blog_list  
end

function M:GetPrivateBlogList()
    return self.private_blog_list
end

function M:GetAdList()
    return self.ad_list
end

function M:GetAdByAccountId(id)

    for k,v in pairs(self.ad_list or {}) do
        if v.accountId == id then
            return v
        end
    end
end

function M:GetGroupList()
    return self.group_list
end

function M:Notice(data)
    --
    if data == nil then
        return
    end
    --生日的角色id
    self.birth_roles_list = {}
    for k,v in pairs(data.birthdayRoles or {}) do
        table.insert(self.birth_roles_list,v)
    end
    --触发的通信人id
    self.notice_roles_list = {}
    for k,v in pairs(data.msgRoles or {} ) do
        table.insert(self.notice_roles_list,v)
    end
    Event.Brocast(InternalEvt.star_chat_enter_notice)
end


function M:CleanAllNotice()
    self.birth_roles_list = {}
    self.notice_roles_list = {}
    Event.Brocast(InternalEvt.star_chat_enter_notice)
end

function M:GetBirthRoleList()
    return self.birth_roles_list
end

function M:GetNoticeRoleList()
    return self.notice_roles_list
end

function M:GetUnLockedList()
    return self.unlocked_list
end

function M:IsUnlockStory(id)
    for k,v in pairs(self.unlocked_list or {}) do
       if v.storyId == id then
         return true
       end
    end
    return false
end

function M:SetBlogReaded(id)
    
    for k,v in pairs(_instance.blog_list or {}) do
        if v.blogId == id then
            v.isNew = false
            break
        end
    end

    for k,v in pairs(_instance.like_blog_list or {}) do
        if v.blogId == id then
            v.isNew = false
            break
        end
    end

    for k,v in pairs(_instance.private_blog_list or {}) do
        if v.blogId == id then
            v.isNew = false
            break
        end
    end
end

--获取评论的数量
function M:GetCommendCountByBlogId(id,comment_id)
    local comment_count = 0
    local blod_cfg = Configuration.blog_config[id]
    if blod_cfg then

        for k,v in pairs(blod_cfg.comment or {}) do
            comment_count = comment_count + 1
            if v.next then
                comment_count = comment_count + #v.next
            end
        end
        if comment_id > 0 then
            comment_count = comment_count + 1
            --添加next
            local comment_cfg = blod_cfg.playerComment[comment_id]
            if comment_cfg then
                if comment_cfg.next then
                    comment_count = comment_count + #comment_cfg.next
                end 
            end
            --再添加后续评论数量
            local sub_cfg = blod_cfg.subComment
            for k,v in pairs(sub_cfg or {}) do
                comment_count = comment_count + 1
                if v.next then
                    comment_count = comment_count + #v.next
                end
            end
        end
    end
    return comment_count
end

--公用方法
--%@modle_public_fun
--endregion--------------------------------------REQ----------------------------

function M:chatRoomEntrance()
    local data = nil
    HttpUtil.MjGamePost("activity/chatRoomEntrance", data, RSP.chatRoomEntrance, data)
end

function M:chatRoomChatList(accountIds,skip,limit,back)
    local data = {accountIds = accountIds,skip = skip,limit = limit,back = back}
    HttpUtil.MjGamePost("activity/chatRoomChats", data, RSP.chatRoomChatList, data)
end

function M:chatRoomChat(accountId)
    local data = {accountId = accountId}
    HttpUtil.MjGamePost("activity/chatRoomChat", data, RSP.chatRoomChat, data)
end

function M:chatRoomAction(accountId,eventId,nodeId,type,choice,storyId,groupId,awards)

    if not self.can_send_net then
        return
    end
    local data = {accountId = accountId,eventId = eventId,nodeId = nodeId,type = type,choice = choice,storyId = storyId,groupId = groupId}
    local data2 = {accountId = accountId,eventId = eventId,nodeId = nodeId,type = type,choice = choice,storyId = storyId,groupId = groupId,awards = awards}
    HttpUtil.MjGamePost("activity/chatRoomAction", data, RSP.chatRoomAction, data2,true,true,true)
end

--调试模式
function M:debugAction(accountId,eventId,nodeId,type,choice,storyId,groupId,awards)

    local req_data =  {accountId = accountId,eventId = eventId,nodeId = nodeId,type = type,choice = choice,storyId = storyId,groupId = groupId,awards = awards}
    local node_data_tmp = {
        id         = 0,
        choice     = 0,
        updateTime = os.time(),
        status     = 0,
        type       = 0,
        awards     = {}
    }

    local event_data = nil
    for k,v in pairs(self.debug_data.events  or {}) do
        if v.eventId == eventId then
            event_data = v
            break
        end
    end

    node_data_tmp.id = nodeId
    node_data_tmp.choice = choice
    node_data_tmp.type = type
    node_data_tmp.status = EnumDefine.TaskStatus.Received
    table.insert(event_data.nodes,node_data_tmp)

    Event.Brocast(NetEvt.chatRoomAction, nil, req_data)
end

function M:chatRoomBlogs(isLike,accountIds,skip,limit)
    local data = {isLike = isLike,accountIds = accountIds,skip = skip,limit = limit}
    HttpUtil.MjGamePost("activity/chatRoomBlogs", data, RSP.chatRoomBlogs, data)
end

function M:chatRoomComment(blogId,comment,option_data)
    local data = {blogId = blogId,comment = comment}
    local data2 = {blogId = blogId,comment = comment,option_data = option_data}
    HttpUtil.MjGamePost("activity/chatRoomComment", data, RSP.chatRoomComment, data2)
end

function M:chatRoomLike(blogId,isLike) -- 是否收藏 1:收藏 2：取消收藏
    local data = {blogId = blogId,isLike = isLike}
    HttpUtil.MjGamePost("activity/chatRoomLike", data, RSP.chatRoomLike, data)
end

function M:chatRoomTop(accountId,isTop)
    local data = {accountId = accountId,isTop = isTop}
    HttpUtil.MjGamePost("activity/chatRoomTop", data, RSP.chatRoomTop, data)
end

function M:chatRoomStories(accountId)
    local data = {accountId = accountId}
    HttpUtil.MjGamePost("activity/chatRoomStories", data, RSP.chatRoomStories, data)
end

function M:chatRoomGroupList(accountIds,skip,limit)
    local data = {accountId = accountIds,skip = skip,limit = limit}
    HttpUtil.MjGamePost("activity/chatRoomGroupChats", data, RSP.chatRoomGroupList, data)
end

function M:chatRoomGroupChat(accountId)
    local data = {accountId = accountId}
    HttpUtil.MjGamePost("activity/chatRoomGroupChat", data, RSP.chatRoomGroupChat, data)
end

function M:chatRoomBlogMarkRead(blogIds)
    local data = {blogIds = blogIds}
    HttpUtil.MjGamePost("activity/chatRoomBlogMarkRead", data, RSP.chatRoomBlogMarkRead, data)
end

--region-----------------------------------------RSP----------------------------

function RSP.chatRoomEntrance(data,req_data)
    _instance.main_page_data = data.data
    Event.Brocast(NetEvt.chatRoomEntrance, data.data, req_data)
end

function RSP.chatRoomChatList(data,req_data)
    _instance.ad_list = data.data
    Event.Brocast(NetEvt.chatRoomChatList, data.data, req_data)
end

function RSP.chatRoomChat(data,req_data)
    _instance.chat_msg_data = data.data
    Event.Brocast(NetEvt.chatRoomChat, data.data, req_data)
end

function RSP.chatRoomAction(data,req_data,time_out)

    if time_out then
        _instance.can_send_net = true
        return
    end

    if not GameModules.CheckHttpCode(data, true) then
        _instance.can_send_net = true
        return
    end

    --刷新数据
    if req_data then
        local chat_msg_data = _instance.chat_msg_data
        if chat_msg_data then
            local events = chat_msg_data.events
            for k,v in pairs(events or {}) do
                local is_find = false
                if v.eventId == req_data.eventId then
                    for _,node in pairs(v.nodes or {}) do
                        if node.id == req_data.nodeId then
                            is_find = true
                            node.choice = req_data.choice
                            node.updateTime = CommonHelper.GetCurrSrvTime()
                            node.status = 2
                            break
                        end
                    end
                end
                if is_find then
                    break
                end
            end
        end
    end
    _instance.can_send_net = true
    Event.Brocast(NetEvt.chatRoomAction, data.data, req_data)
end

function RSP.chatRoomBlogs(data,req_data)
    if req_data.accountIds == nil then
        if req_data.isLike then
            if req_data.skip == 0 then
                _instance.like_blog_list = data.data
            else
                for k,v in pairs(data.data or {}) do
                    table.insert(_instance.like_blog_list,v)
                end
            end 
        else
            if req_data.skip == 0 then
                _instance.blog_list = data.data
            else
                for k,v in pairs(data.data or {}) do
                    table.insert(_instance.blog_list,v)
                end
            end
        end
    else
        if req_data.skip == 0 then
            _instance.private_blog_list = data.data
        else
            for k,v in pairs(data.data or {}) do
                table.insert(_instance.private_blog_list,v)
            end
        end 
    end
    Event.Brocast(NetEvt.chatRoomBlogs, data.data, req_data)
end

function RSP.chatRoomComment(data,req_data)
    for k,v in pairs(_instance.blog_list or {}) do
        if v.blogId == req_data.blogId then
            v.comment = req_data.comment
            v.commentTime = CommonHelper.GetCurrSrvTime()
            break
        end
    end

    for k,v in pairs(_instance.like_blog_list or {}) do
        if v.blogId == req_data.blogId then
            v.comment = req_data.comment
            v.commentTime = CommonHelper.GetCurrSrvTime()
            break
        end
    end

    for k,v in pairs(_instance.private_blog_list or {}) do
        if v.blogId == req_data.blogId then
            v.comment = req_data.comment
            v.commentTime = CommonHelper.GetCurrSrvTime()
            break
        end
    end

    Event.Brocast(NetEvt.chatRoomComment, data.data, req_data) 
end

function RSP.chatRoomLike(data,req_data)

    for k,v in pairs(_instance.blog_list or {}) do
        if v.blogId == req_data.blogId then
            local isLike = req_data.isLike == 1 and true or false
            v.isLike = isLike 
            break
        end
    end

    for k,v in pairs(_instance.like_blog_list or {}) do
        if v.blogId == req_data.blogId then
            local isLike = req_data.isLike == 1 and true or false
            v.isLike = isLike 
            break
        end
    end

    for k,v in pairs(_instance.private_blog_list or {}) do
        if v.blogId == req_data.blogId then
            local isLike = req_data.isLike == 1 and true or false
            v.isLike = isLike 
            break
        end
    end

    Event.Brocast(NetEvt.chatRoomLike, data.data, req_data) 
end

function RSP.chatRoomTop(data,req_data)

    for k,v in pairs(_instance.ad_list or {}) do
        if v.accountId == req_data.accountId then
            v.isTop = req_data.isTop
            break
        end
    end
    Event.Brocast(NetEvt.chatRoomTop, data.data, req_data) 
end

function RSP.chatRoomStories(data,req_data)
    _instance.unlocked_list = data.data
    Event.Brocast(NetEvt.chatRoomStories, data.data, req_data) 
end

function RSP.chatRoomGroupList(data,req_data)
    _instance.group_list = data.data
    Event.Brocast(NetEvt.chatRoomGroupList, data.data, req_data) 
end

function RSP.chatRoomGroupChat(data,req_data)
    _instance.chat_msg_data = data.data
    Event.Brocast(NetEvt.chatRoomGroupChat, data.data, req_data) 
end

function RSP.chatRoomBlogMarkRead(data,req_data)
    for k,id in pairs(req_data.blogIds) do
        _instance:SetBlogReaded(id)
    end
    Event.Brocast(NetEvt.chatRoomBlogMarkRead,data,req_data)
end

--endregion--------------------------------------RSP----------------------------
return M
