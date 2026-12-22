--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/12/23 10:43:08
    Comment: 周年庆
]]
local M = class()


--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.anniversaryTask = "anniversaryTask"
NetEvt.anniversaryTaskAward = "anniversaryTaskAward"
NetEvt.anniversaryStore = "anniversaryStore"
NetEvt.anniversaryProductBuy = "anniversaryProductBuy"
NetEvt.todayNews = "todayNews"
NetEvt.addNewsCommend = "addNewsCommend"
NetEvt.newsCommend = "newsCommend"
NetEvt.anniversaryLikes = "anniversaryLikes"
NetEvt.anniversaryNotLikes = "anniversaryNotLikes"
NetEvt.anniversaryNotice = "anniversaryNotice"
NetEvt.pushCard = "pushCard"
NetEvt.userCircle = "userCircle"
NetEvt.anniversaryMainPage = "anniversaryMainPage"

local _instance
--初始化
function M:Init()
    _instance = self
    self.task_data = nil
    self.group_data = nil
    self.notice_data = nil
    self.header_data = nil
    self.shop_data = nil
    self.main_page_data = nil
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:GetHeaderData()

    return self.header_data
end

function M:GetTaskData()

    return self.task_data
end

function M:GetGroupData()

    return self.group_data
end

function M:GetNoticeData()
    return self.notice_data
end

function M:GetShopData()
    return self.shop_data
end

function M:GetMainPageData()
    return self.main_page_data
end

--endregion--------------------------------------REQ----------------------------
function M:anniversaryTask(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/anniversaryTask", data, RSP.anniversaryTask, data)
end

function M:anniversaryTaskAward(activityId,id)
    local data = {activityId = activityId,id = id}
    HttpUtil.MjGamePost("activity/anniversaryTaskAward", data, RSP.anniversaryTaskAward, data)
end

function M:anniversaryStore(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/anniversaryStore", data, RSP.anniversaryStore, data)
end

function M:anniversaryProductBuy(activityId,id,num)
    local data = {activityId = activityId,id = id,num = num}
    HttpUtil.MjGamePost("activity/anniversaryProductBuy", data, RSP.anniversaryProductBuy, data)
end

function M:todayNews(activityId,lang)
    local data = {activityId = activityId,lang = lang}
    HttpUtil.MjGamePost("activity/todayNews", data, RSP.todayNews, data)
end

function M:addNewsCommend(activityId,newsId,roleId,skinId,model,nickName,option)
    local data = {activityId = activityId,newsId = newsId,roleId = roleId,skinId = skinId,model = model,nickName = nickName,option = option}
    HttpUtil.MjGamePost("activity/addNewsCommend", data, RSP.addNewsCommend, data)
end

function M:newsCommend(activityId,newsId,lang)
    local data = {activityId = activityId,newsId = newsId,lang = lang}
    HttpUtil.MjGamePost("activity/newsCommend", data, RSP.newsCommend, data)
end

function M:anniversaryLikes(activityId,type,id)
    local data = {activityId = activityId,type = type,id = id}
    HttpUtil.MjGamePost("activity/anniversaryLikes", data, RSP.anniversaryLikes, data)
end

function M:anniversaryNotLikes(activityId,type,id)
    local data = {activityId = activityId,type = type,id = id}
    HttpUtil.MjGamePost("activity/anniversaryNotLikes", data, RSP.anniversaryNotLikes, data)
end

function M:anniversaryNotice(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/anniversaryNotice", data, RSP.anniversaryNotice, data)
end

function M:pushCard(text,imgId)
    local data = {text = text,imgId = imgId}
    HttpUtil.MjGamePost("activity/pushCard", data, RSP.pushCard, data)
end

function M:userCircle(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/userCircle", data, RSP.userCircle, data)
end

function M:anniversaryMainPage(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/anniversaryMainPage", data, RSP.anniversaryMainPage, data)
end

--region-----------------------------------------RSP----------------------------

function RSP.anniversaryTask(data,req_data)
    _instance.task_data = data.result.tasks
    Event.Brocast(NetEvt.anniversaryTask, data.result, req_data) 
end

function RSP.anniversaryTaskAward(data,req_data)

    Event.Brocast(NetEvt.anniversaryTaskAward, data, req_data) 
end

function RSP.anniversaryStore(data,req_data)

    _instance.shop_data = data.result
    Event.Brocast(NetEvt.anniversaryStore, data.result, req_data) 
end

function RSP.anniversaryProductBuy(data,req_data)

    Event.Brocast(NetEvt.anniversaryProductBuy, data, req_data) 
end

function RSP.todayNews(data,req_data)

    _instance.header_data = data.result
    Event.Brocast(NetEvt.todayNews, data.result, req_data) 
end

function RSP.addNewsCommend(data,req_data)

    Event.Brocast(NetEvt.addNewsCommend, data, req_data) 
end

function RSP.newsCommend(data,req_data)
    Event.Brocast(NetEvt.newsCommend, data.list, req_data) 
end

function RSP.anniversaryLikes(data,req_data)
    Event.Brocast(NetEvt.anniversaryLikes, data, req_data) 
end

function RSP.anniversaryNotLikes(data,req_data)
    Event.Brocast(NetEvt.anniversaryNotLikes, data, req_data) 
end

function RSP.anniversaryNotice(data,req_data)

    _instance.notice_data = data.result
  Event.Brocast(NetEvt.anniversaryNotice, data.result, req_data) 
end

function RSP.pushCard(data,req_data)

    Event.Brocast(NetEvt.pushCard, data, req_data) 
end

function RSP.userCircle(data,req_data)

    _instance.group_data = data.result
    Event.Brocast(NetEvt.userCircle, data.result, req_data) 
end

function RSP.anniversaryMainPage(data,req_data)
    _instance.main_page_data = data.result
    Event.Brocast(NetEvt.anniversaryMainPage, data.result, req_data) 
end

--endregion--------------------------------------RSP----------------------------
return M
