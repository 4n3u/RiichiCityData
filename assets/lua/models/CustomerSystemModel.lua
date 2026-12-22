--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/09/29 14:26:42
    Comment: 
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.faqRecordList               = "faqRecordList"
NetEvt.faqSubmit                   = "faqSubmit"
NetEvt.csChatMsgList               = "csChatMsgList"
NetEvt.csChatConnect               = "csChatConnect"
NetEvt.csChatSend                  = "csChatSend"
NetEvt.msg_unread_update           = "msg_unread_update"
NetEvt.csChatRead                  = "csChatRead"
NetEvt.csChatInfo                  = "csChatInfo"
InternalEvt.customer_guide_trigger = "customer_guide_trigger"
local _instance
--初始化
function M:Init()
    _instance             = self
    self.qa_msg_data      = {}
    self.load_cache_flags = {}
    self.chat_msg_data    = {}
    self.chat_cache_flags = {}
    self.cur_csr          = {}
    self.is_connect       = false
    self.unread_msg_count = 0
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun
function M:GetQAMsg()

    return self.qa_msg_data
end

function M:GetChatMsg()
    return self.chat_msg_data
end

function M:CleanQACacheMsg()
    
    self.qa_msg_data = {} 
    self.load_cache_flags = {}
end

function M:CleanChatCacheMsg()
    
    self.chat_msg_data = {} 
    self.chat_cache_flags = {}
end

function M:GetIsConnect()
    return self.is_connect
end

function M:SetIsConnect(is_connect)
    self.is_connect = is_connect
end

function M:PushNewMsg(data)

    self.is_connect = not data.disconnected
    if type(data.msgList) ~= "userdata" then
        for k,item in pairs(data.msgList or {}) do
            table.insert(self.chat_msg_data,item)
        end
    end
    self.unread_msg_count = data.unreadNum
    self:SetUnReadMsgCount(self.unread_msg_count)
end

function M:GetUnReadMsgCount()
    return self.unread_msg_count
end

function M:SetUnReadMsgCount(new_count)

    if self.unread_msg_count > 0 and new_count <= 0 then
        self:csChatRead()
    end
    self.unread_msg_count = new_count
    Event.Brocast(NetEvt.msg_unread_update, self.unread_msg_count)
end

--region-----------------------------------------REQ----------------------------

function M:faqRecordList(lang,limit,lastID)
   local data = {lang = lang,limit = limit,lastID = lastID}
   HttpUtil.MjGamePost("users/faqRecordList", data, RSP.faqRecordList, data)
end

function M:faqSubmit(lang,content,category,questionID)
    local data = {lang = lang,content = content,category = category,questionID = questionID}
    HttpUtil.MjGamePost("users/faqSubmit", data, RSP.faqSubmit, data)
end

function M:csChatMsgList(lang,limit,lastID)
    local data = {lang = lang,limit = limit,lastID = lastID}
    HttpUtil.MjGamePost("users/csChatMsgList", data, RSP.csChatMsgList, data)
end

function M:csChatConnect(lang,timezoneOffset)
    local data = {lang = lang,timezoneOffset = timezoneOffset;}
    HttpUtil.MjGamePost("users/csChatConnect", data, RSP.csChatConnect, data)
end

function M:csChatSend(lang,content)
    local data = {lang = lang,content = content}
    HttpUtil.MjGamePost("users/csChatSend", data, RSP.csChatSend, data)
end

function M:csChatRead()
    HttpUtil.MjGamePost("users/csChatRead", nil, RSP.csChatRead, nil)
end

function M:csChatInfo()
    HttpUtil.MjGamePost("users/csChatInfo", nil, RSP.csChatInfo, nil)
end

--endregion--------------------------------------REQ----------------------------


--region-----------------------------------------RSP----------------------------
function RSP.faqRecordList(ret_data,req_data)
    local cache_key = req_data.lastID
    local cache_flag = _instance.load_cache_flags[cache_key] 
    local data = ret_data.data
    if cache_flag == nil and data and #data > 0 then
        for i = 1,#data do
            local item = data[i]
            table.insert(_instance.qa_msg_data,1,item)
        end
        _instance.load_cache_flags[cache_key] = true
    end   
    Event.Brocast(NetEvt.faqRecordList, ret_data.data, req_data)
end

function RSP.faqSubmit(ret_data,req_data)
    local data = ret_data.data
    if data == nil then
        return
    end
    for k,v in pairs(data.recordList or {}) do
        table.insert(_instance.qa_msg_data,v)
    end
    Event.Brocast(NetEvt.faqSubmit, ret_data.data, req_data)
end

function RSP.csChatMsgList(ret_data,req_data)
    local cache_key = req_data.lastID
    local cache_flag = _instance.chat_cache_flags[cache_key] 
    local data = ret_data.data
    if cache_flag == nil and data and #data > 0 then
        for i = 1,#data do
            local item = data[i]
            table.insert(_instance.chat_msg_data,1,item)
        end
        _instance.chat_cache_flags[cache_key] = true
    end   
    Event.Brocast(NetEvt.csChatMsgList, ret_data.data, req_data)
end

function RSP.csChatConnect(ret_data,req_data)
    --push到聊天信息中去    
    local data = ret_data.data
    if data == nil then
        return
    end
    for k,item in pairs(data.msgList or {}) do
        table.insert(_instance.chat_msg_data,item)
    end


    _instance.is_connect = data.connected
    Event.Brocast(NetEvt.csChatConnect, ret_data.data, req_data)
end

function RSP.csChatSend(ret_data,req_data)
    
    local data = ret_data.data
    if data == nil then
        return
    end
    --返回的消息
    for k,item in pairs(data.msgList or {}) do
        table.insert(_instance.chat_msg_data,item)
    end
    Event.Brocast(NetEvt.csChatSend, ret_data.data, req_data)
end

function RSP.csChatRead(ret_data,req_data)
    
    Event.Brocast(NetEvt.csChatRead)
end

function RSP.csChatInfo(ret_data,req_data)
    Event.Brocast(NetEvt.csChatInfo,ret_data.data)
end


--endregion--------------------------------------RSP----------------------------
return M
