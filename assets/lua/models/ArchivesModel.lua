--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/8/30 15:22:23
    Comment: 
]]
---@class ArchivesModel
local M = class()
---@class UserRoleCombineRspInfo
---@field roleCombineList UserRoleCombineInfo[]


---@class UserRoleCombineInfo
---@field combineId number
---@field taskType number  FeelLevel = 1,OathLevel = 2,
---@field taskNum number
---@field status TaskStatus
---@field awards Award[]
---@field roleIds number[]
---@field campList number[]


---@class ArchivesSkinInfo
---@field skinID number
---@field roleID number
---@field isSale boolean
---@field isHas boolean


---@class UserStoryInfo
---@field storyId number
---@field unlockItemId number
---@field unlockItemNum number
---@field status number 0未解锁  1已解锁  2已购买解锁

---@class UserStoryChapterInfo
---@field storyId number
---@field chapterId number
---@field status number 0未解锁  1未观看  2skip完成观看 3完整观看



--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.userRoleCombineInfo = "userRoleCombineInfo"
NetEvt.userRoleCombineReceive ="userRoleCombineReceive"
NetEvt.getAllSkinInfo="getAllSkinInfo"
NetEvt.userStoryInfo="userStoryInfo"
NetEvt.userStoryChapterInfo="userStoryChapterInfo"
NetEvt.userStoryMarkView="userStoryMarkView"
NetEvt.userUnlockStory="userUnlockStory"
NetEvt.InnerUnlockStory="InnerUnlockStory"
NetEvt.RefreshArchivesSkin1="RefreshArchivesSkin1"
NetEvt.RefreshArchivesSkin2="RefreshArchivesSkin2"

local _instance
--初始化
function M:Init()
    _instance = self
    ---@type UserRoleCombineRspInfo
    self.campRoleCombineData=nil
    ---@type ArchivesSkinInfo[]
    self.allSkinInfo=nil
    ---@type UserStoryInfo[]
    self.storyInfo=nil
    ---@type UserStoryChapterInfo[]
    self.chapterInfo=nil
end

--清理
function M:Release()
    _instance = nil
end
--获取战队角色羁绊数据
---@return UserRoleCombineInfo[]
function M:GetCamRoleCombines(campId)
    local campData=self.campRoleCombineData[campId]
    if campData ==nil then
        logError("camp data is null !! campId:"..tostring(campId))
        return nil
    end

    return campData
end

function M:GetSkinInfo(skinId)
    -- 送审期屏蔽: 图鉴列表/详情的成员资格由本函数是否返回 nil 决定, 改这一处即可覆盖。
    -- 收集进度的分母同样靠本函数累加(ArchivesModelingMainView), 分子分母一起缩, 计数仍自洽。
    if SkinReviewFilter.IsHidden(skinId) then
        return nil
    end
    for k,v in pairs(self.allSkinInfo or {}) do
        if v.skinID==skinId then
            return v
        end
    end
    return nil
end

--获取卷信息(卷)
function M:GetReelInfo(reelId)
    for k,v in pairs(self.storyInfo or {}) do
        if v.storyId == reelId then
            return v
        end
    end
    return nil
end

--获取单章信息(章节)
function M:GetChapterInfo(reelId,chapterId)
    for k, v in pairs(self.chapterInfo) do
        if v.storyId == reelId and v.chapterId==chapterId then
            return v
        end
    end
    return nil
end
--请求所有战队的羁绊
function M:userRoleCombineInfoAll()
    for k,v in pairs(Configuration.aossier_team_config)do
        self:userRoleCombineInfo(v.camp_id)
    end
end

--检查羁绊是否有红点(检查总体)
function M:checkCombineRedDot()

    if self.campRoleCombineData == nil then
        return false
    end
    for k,v in pairs(self.campRoleCombineData) do
        local compId=k
        for p,q in pairs(v)do
            ---@type UserRoleCombineInfo
            local combineInfo=q
            if combineInfo.status ==2 then
                return true
            end
        end
    end
    return false

end

--检查队伍羁绊(只检查单个队伍)
function M:checkCombineRedDotByCamp(campId)

    if self.campRoleCombineData == nil then
        return false
    end

    local campData=self:GetCamRoleCombines(campId)
    for k,v in pairs(campData) do
        if v.status ==2 then
            return true
        end
    end
    return false

end



--region-----------------------------------------REQ----------------------------
-- 雀士羁绊页
function M:userRoleCombineInfo(campId)
    local data = {camp = campId}
    HttpUtil.MjGamePost("users/userRoleCombineInfo", data, RSP.userRoleCombineInfo, data)
end
--取羁绊任务奖励
function M:userRoleCombineReceive(combineId)
    local data={combineId=combineId}
    HttpUtil.MjGamePost("users/userRoleCombineReceive", data, RSP.userRoleCombineReceive, data)
end

--造型图鉴
function M:getAllSkinInfo()
    local data={}
    HttpUtil.MjGamePost("users/getAllSkinInfo", data, RSP.getAllSkinInfo, data)
end

--剧情回顾
function M:userStoryInfo(refreshBg)
    local data={refreshBg=refreshBg}
    HttpUtil.MjGamePost("users/userStoryInfo", {}, RSP.userStoryInfo, data)
end

--剧情章节信息
function M:userStoryChapterInfo(storyId)
    local data={storyId=storyId}
    HttpUtil.MjGamePost("users/userStoryChapterInfo", data, RSP.userStoryChapterInfo, data)
end

--剧情章节标记观看
function M:userStoryMarkView(storyId,chapterId,status)
    local data={storyId=storyId,chapterId=chapterId,status=status}
    HttpUtil.MjGamePost("users/userStoryMarkView", data, RSP.userStoryMarkView, data)
end

--购买解锁剧情
function M:userUnlockStory(storyId)
    local data={storyId=storyId}
    HttpUtil.MjGamePost("users/userUnlockStory", data, RSP.userUnlockStory, data)
end

--购买解锁剧情
function M:InnerUnlockStory(userId,storyId,chapterId,status)
    local data={ustoryId = userId, storyId=storyId,chapterId=chapterId,status=status}
    HttpUtil.MjGamePost("users/InnerUnlockStory", data, RSP.InnerUnlockStory, data)
end



--endregion--------------------------------------REQ----------------------------


--region-----------------------------------------RSP----------------------------
function RSP.userRoleCombineInfo(data,req_data)
    if _instance.campRoleCombineData == nil then
        _instance.campRoleCombineData={}
    end
    local campData={}
    for k,v in pairs(data.data) do
        local index=1
        for p,q in pairs(v)do
            --logError(string.format("------campId:%s  index %s ",q.combineId,index))
            for w,y in pairs(q.roleIds) do
                --logError(string.format("campId:%s     combineId:%s  roleId:%s ",req_data.camp,q.combineId,y))
            end
            campData[index]=q
            index=index+1
        end

    end
    _instance.campRoleCombineData[req_data.camp] = campData
    Event.Brocast(NetEvt.userRoleCombineInfo, data.data, req_data)

end

function RSP.userRoleCombineReceive(data,req_data)
    Event.Brocast(NetEvt.userRoleCombineReceive, data.data, req_data)
end


function RSP.getAllSkinInfo(data,req_data)
    if _instance~=nil then
        _instance.allSkinInfo=data.data
    end
    Event.Brocast(NetEvt.getAllSkinInfo, data.data, req_data)
end

function RSP.userStoryInfo(data,req_data)
    if _instance ~=nil then
        _instance.storyInfo=data.data
    end
    Event.Brocast(NetEvt.userStoryInfo, data.data, req_data)
end

function RSP.userStoryChapterInfo(data,req_data)
    if _instance ~=nil then
        _instance.chapterInfo=data.data
    end
    Event.Brocast(NetEvt.userStoryChapterInfo, data.data, req_data)
end

function RSP.userStoryMarkView(data,req_data)
    if _instance ~=nil then
        _instance.chapterInfo=data.data.chapterInfo
    end
    Event.Brocast(NetEvt.userStoryChapterInfo, data.data, req_data)
    --Event.Brocast(NetEvt.userStoryMarkView, data.data, req_data)
end

function RSP.userUnlockStory(data,req_data)
    if _instance ~=nil then
        _instance.chapterInfo=data.data.chapterInfo
        local changeIndex
        for i,v in pairs(_instance.storyInfo or {}) do
            if v.storyId == data.data.storyInfo.storyId then
                changeIndex = i
                break
            end
        end
        if changeIndex then
            _instance.storyInfo[changeIndex] = data.data.storyInfo
        end
    end
    req_data = req_data or {}
    req_data.refreshBg = false
    Event.Brocast(NetEvt.userStoryInfo, data.data.storyInfo, req_data)
    Event.Brocast(NetEvt.userStoryChapterInfo, data.data.chapterInfo, req_data)
    --Event.Brocast(NetEvt.userUnlockStory, data.data, req_data)
end
function RSP.InnerUnlockStory(data,req_data)
    Event.Brocast(NetEvt.InnerUnlockStory, data.data, req_data)
end



--endregion--------------------------------------RSP----------------------------

return M
