--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/29 19:42:54
    Comment: 邮件和公告
]]
---@class MailAndNoticeModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.markMailRead = "markMailRead"
NetEvt.receiveAward = "receiveAward"
NetEvt.removeMail = "removeMail"
NetEvt.mailList = "mailList"
NetEvt.userMessage = "userMessage"

NetEvt.stopServingNotice = "stopServingNotice"
NetEvt.userNotice = "userNotice"
NetEvt.markNoticeRead = "markNoticeRead"
NetEvt.collectMail = "collectMail"
InternalEvt.ON_NOTICE_VIEW_CLOSE = "ON_NOTICE_VIEW_CLOSE"

local _instance
--初始化
function M:Init()
    _instance = self
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:GetUserMessageData()
    return self.user_message_data
end

function M:GetCurMailListData(mailType)
    return self.mail_list_data[mailType] or {}
end

function M:IsLoadMailListOver(mailType)
    return self.mailLoadOverMap[mailType] or false
end

function M:GetMailCount(mailType)
    return self.mailCountMap and self.mailCountMap[mailType] or 0
end

--region-----------------------------------------REQ----------------------------
function M:markMailRead(mailIds)
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    local data = {userID = userID, mailIds = mailIds}
    HttpUtil.MjGamePost("message/markMailRead", data, RSP.markMailRead, data)
end

function M:receiveAward(mailIds,mailType)
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    local data = {userID = userID, mailIds = mailIds,mailType = mailType}
    HttpUtil.MjGamePost("message/receiveAward", data, RSP.receiveAward, data)
end

function M:removeMail(mailIds,mailType)
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    local data = {userID = userID, mailIds = mailIds,mailType = mailType}
    HttpUtil.MjGamePost("message/removeMail", data, RSP.removeMail, data)
end

function M:mailList(mailType,isLoadNext)
    local lastMailId,lastCreatedAt
    local mailIds = {}
    if isLoadNext then
        local mail_list_data = self:GetCurMailListData(mailType)
        if #mail_list_data > 0 then
            local lastData = mail_list_data[#mail_list_data]
            lastCreatedAt = lastData.createdAt
            lastMailId = lastData.mailId
            for i,v in pairs(mail_list_data) do
                table.insert(mailIds,v.mailId)
            end
        end
    end
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    local lang = LocalizationUtil.GetLanguageCode()
    local limit = 100
    if #mailIds <= 0 then
        mailIds = nil
    end
    local data = {userID = userID, lang = lang, lastMailId = lastMailId, lastCreatedAt = lastCreatedAt,limit = limit,mailType = mailType,mailIds = mailIds}
    HttpUtil.MjGamePost("message/mailList", data, RSP.mailList, data)
end

function M:userMessage()
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    local data = {userID = userID, lang = LocalizationUtil.GetLanguageCode()}
    HttpUtil.MjGamePost("message/userMessage", data, RSP.userMessage, data)
end


function M:stopServingNotice()
    local data = {lang = LocalizationUtil.GetLanguageCode()}
    HttpUtil.MjGamePost("message/stopServingNotice", data, RSP.stopServingNotice, data)
end

function M:userNotice(noticeType)
    local data = {lang = LocalizationUtil.GetLanguageCode(),noticeType = noticeType}
    HttpUtil.MjGamePost("message/userNotice", data, RSP.userNotice, data)
end

function M:markNoticeRead(noticeId)
    local data = {noticeId = noticeId}
    HttpUtil.MjGamePost("message/markNoticeRead", data, RSP.markNoticeRead, data)
end

function M:collectMail(mailIds,isCollect)
    local data = {mailIds = mailIds,isCollect = isCollect}
    HttpUtil.MjGamePost("message/collectMail", data, RSP.collectMail, data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.markMailRead(data, req_data)
    Event.Brocast(NetEvt.markMailRead, data.data, req_data)
end

function RSP.receiveAward(data, req_data)
    Event.Brocast(NetEvt.receiveAward, data.awards, req_data)
end

function RSP.removeMail(data, req_data)
    local self = _instance
    if self.mailCountMap == nil then
        self.mailCountMap = {}
    end
    if data.data and data.data.total then
        self.mailCountMap[req_data.mailType] = data.data.total
    end
    Event.Brocast(NetEvt.removeMail, data.data, req_data)
end

function RSP.mailList(data, req_data)
    local self = _instance
    local mailType = req_data.mailType
    if self.mail_list_data == nil then
        self.mail_list_data = {}
    end
    if self.mailLoadOverMap == nil then
        self.mailLoadOverMap = {}
    end
    if self.mailCountMap == nil then
        self.mailCountMap = {}
    end
    if data.data and data.data.total then
        self.mailCountMap[mailType] = data.data.total
    end
    for i,v in pairs(data.mailList or {}) do
        if v.deleteAt ~= nil and v.deleteA ~= 0 then
            local left_time = v.deleteAt - v.now
            local deleteRealTime = left_time
            v.deleteRealTime = deleteRealTime
        end
    end
    if req_data.lastCreatedAt and req_data.lastCreatedAt > 0 then
        for i,v in pairs(data.mailList or {}) do
            table.insert(self.mail_list_data[mailType],v)
        end
        self.mailLoadOverMap[mailType] = req_data.limit > #data.mailList
    else
        self.mail_list_data[mailType] = data.mailList
        self.mailLoadOverMap[mailType] = false
    end
    Event.Brocast(NetEvt.mailList, data.mailList, req_data)
end

function RSP.userMessage(data, req_data)
    if _instance ~= nil then
        _instance.user_message_data = data.data
    end
    Event.Brocast(NetEvt.userMessage, data.data, req_data)
end


function RSP.stopServingNotice(data, req_data)
    Event.Brocast(NetEvt.stopServingNotice, data.list, req_data)
end

function RSP.userNotice(data, req_data)
    Event.Brocast(NetEvt.userNotice, data.list, req_data)
end

function RSP.markNoticeRead(data, req_data)
    Event.Brocast(NetEvt.markNoticeRead, data.data, req_data)
end

function RSP.collectMail(data,req_data)

    Event.Brocast(NetEvt.collectMail, data.data, req_data)
end
--endregion--------------------------------------RSP----------------------------
return M
