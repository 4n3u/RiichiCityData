--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2023/6/5 11:17:27
    Comment: 
]]
local M = class()

--网络消息
local RSP = {}
--此模块使用到的事件定义
InternalEvt.achieveMainPageInfo    = "achieveMainPageInfo"
InternalEvt.achieveProgressInfo    = "achieveProgressInfo"
InternalEvt.achieveBadgeInfo       = "achieveBadgeInfo"
InternalEvt.achieveSaveBadgeInfo   = "achieveSaveBadgeInfo"
InternalEvt.achieveUserInfo        = "achieveUserInfo"
InternalEvt.achieveReceiveAward    = "achieveReceiveAward"
InternalEvt.achievePublicInfo      = "achievePublicInfo"
InternalEvt.achieveBadgeUpdateAuto = "achieveBadgeUpdateAuto"


local _instance
--初始化
function M:Init()
    _instance = self
    self.main_page_data       = nil
    self.achievement_net_data = {}
    self.ach_save_data        = nil
    self.user_ach_data        = {}  --玩家的成就数据
    self.pop_ach_data         = {}
    self.re_req_state         = {
        [1] = true,
        [2] = true,
        [3] = true,
        [4] = true,
        [5] = true,
        [6] = true,
    }
    self.is_auto = true
end

--清理
function M:Release()
    _instance = nil
end

function M:SetReqState(ctype,flag)

    self.re_req_state[ctype] = flag
end

function M:GetReqState(ctype)

    return  self.re_req_state[ctype]
end

function M:ReSetReqState()
    self.re_req_state = {
        [1] = true,
        [2] = true,
        [3] = true,
        [4] = true,
        [5] = true,
        [6] = true,
    }
end

function M:GetEnterRedPoint()
   local state = csharp.PlayerPrefs.GetInt(PrefsKey.achievement_enter_redpoint,0)
   return state == 0
end

function M:SetEnterRedPointOff()
    csharp.PlayerPrefs.SetInt(PrefsKey.achievement_enter_redpoint,1)
end

-----NETDATA----
function M:GetMainPageData()

    return self.main_page_data
end

function M:GetIsAuto()
    return self.is_auto
end

function M:GetProgressDataByType(ach_type)
    return self.achievement_net_data[ach_type]
end

function M:GetAchSaveData()
    return self.ach_save_data
end

function M:GetAchSaveDataByPlanIdx(idx)
    if self.ach_save_data == nil or self.ach_save_data.infoList == nil then
        return 
    end
    for k,v in pairs(self.ach_save_data.infoList or{}) do
        if v.id == idx then
            return v
        end
    end
end

function M:GetUserAchData(user_id)
    return self.user_ach_data[user_id]
end

function M:UpdateAchievementData(data)
    for k,item in pairs(data.list or {}) do
        local ach_data = self:GetProgressDataByType(item.achieveType)
        if ach_data then
            local new_done_num = 0
            for k,ach in pairs(ach_data.progressList or {}) do
                if ach.achieveId == item.achieveId then
                    local new_status = EnumDefine.TaskStatus.Finish 
                    if ach.award and #ach.award <= 0 then
                        new_status = EnumDefine.TaskStatus.Received
                    end
                    ach.times = item.times
                    ach.finishAt = item.finishAt or 0
                    ach.status = (item.finishAt and item.finishAt > 0) and new_status or ach.status
                    new_done_num = new_done_num + ( (item.finishAt and item.finishAt > 0) and 1 or 0)
                    break
                end
            end
            ach_data.finishCnt = ach_data.finishCnt + new_done_num
        end
    end
end

--------成就通知相关----
function M:TryPopAchNotice()
    if self.pop_ach_data and #self.pop_ach_data >= 1 then 
        if not UIHelper.IsViewShow(UIViewDef.AchievementNotice) then
            UIHelper.ShowView(UIViewDef.AchievementNotice)
        end
    end
end

function M:PopNextAchData()

    self:MerNoticeAchData()
    local data = self.pop_ach_data[1]
    if data then
        table.remove(self.pop_ach_data,1)
    end
    return data
end

function M:SetNoticeAchData(data)
    local pop = false
    --处理
    local list = data.list

    if data.otherNum and data.otherNum > 0 then
        for k,item in pairs(list or {}) do
            if item.finishAt and item.finishAt > 0 then
                pop = true
                item.otherNum = data.otherNum
                table.insert(self.pop_ach_data,item)
            end
        end

    else
        for k,item in pairs(list or {}) do
            if  item.finishAt and item.finishAt > 0 then
                pop = true
                item.otherNum = 0
                table.insert(self.pop_ach_data,item)
            end
        end
    end
    return pop
end

function M:MerNoticeAchData()

    if #self.pop_ach_data > 3 then
        table.sort(self.pop_ach_data,function(a,b)
            return a.achieveId < b.achieveId
        end)
        local max_level = 0
        local aim_item = nil
        local done = #self.pop_ach_data - 1
        for k,v in pairs(self.pop_ach_data or {}) do
            if v.level >= max_level then
                aim_item = v
                max_level = v.level
            end
        end
        if aim_item then
            aim_item.otherNum = done
            self.pop_ach_data = {aim_item}
        end
    else
        table.sort(self.pop_ach_data,function(a,b)

            if a.level > b.level then
                return true
            elseif a.level < b.level then
                return false
            else
                return a.achieveId > b.achieveId
            end
        end)
    end
end


--公用方法
--%@modle_public_fun
--endregion--------------------------------------REQ----------------------------

function M:achieveMainPageInfo()
    local data = nil
    HttpUtil.MjGamePost("activity/achieveMainPageInfo", data, RSP.achieveMainPageInfo, data)
end


function M:achieveProgressInfo(typeList)
    local data = {typeList = typeList or {}}
    HttpUtil.MjGamePost("activity/achieveProgressInfo", data, RSP.achieveProgressInfo, data)
end

function M:achieveBadgeInfo()
    local data = nil
    HttpUtil.MjGamePost("activity/achieveBadgeInfo", data, RSP.achieveBadgeInfo, data)
end

function M:achieveSaveBadgeInfo(id,isUse,posList,needUseTip)

    local data = {id = id,isUse = isUse,posList = posList}
    local data2 = {id = id,isUse = isUse,posList = posList,needUseTip = needUseTip}
    HttpUtil.MjGamePost("activity/achieveSaveBadgeInfo", data, RSP.achieveSaveBadgeInfo, data2)
end

function M:achieveUserInfo(userId)
    local data = {userId = userId}
    HttpUtil.MjGamePost("activity/achieveUserInfo", data, RSP.achieveUserInfo, data)
end

function M:achieveReceiveAward(achieveId)
    local data = {achieveId = achieveId}
    HttpUtil.MjGamePost("activity/achieveReceiveAward", data, RSP.achieveReceiveAward, data)
end

function M:achievePublicInfo(achieveId,userId)
    local data = {achieveId = achieveId,userId = userId}
    HttpUtil.MjGamePost("activity/achievePublicInfo", data, RSP.achievePublicInfo, data)

end

--isAuto  1开启 2关闭
function M:achieveBadgeUpdateAuto(isAuto)
    local data = {isAuto = isAuto}
    HttpUtil.MjGamePost("activity/achieveBadgeUpdateAuto", data, RSP.achieveBadgeUpdateAuto, data)
end


--region-----------------------------------------RSP----------------------------

function RSP.achieveMainPageInfo(data,req_data)
    _instance.main_page_data = data.data
    Event.Brocast(InternalEvt.achieveMainPageInfo, data.data, req_data)
end

function RSP.achieveProgressInfo(data,req_data)
    for _,item in pairs(data.data.infoList or {}) do
        local ach_type = item.type
        _instance:SetReqState(ach_type,false)
        _instance.achievement_net_data[ach_type] = item
    end
    Event.Brocast(InternalEvt.achieveProgressInfo, data.data, req_data)
end

function RSP.achieveBadgeInfo(data,req_data)

    _instance.ach_save_data = data.data
    _instance.is_auto = data.data.isAuto
    Event.Brocast(InternalEvt.achieveBadgeInfo, data.data, req_data)
end

function RSP.achieveSaveBadgeInfo(data,req_data)
    --数据更新了
    if _instance.ach_save_data and _instance.ach_save_data.infoList then
        if req_data.isUse then
            for k,v in pairs( _instance.ach_save_data.infoList) do
                v.isUse = false
            end
        end
        local save_data = _instance:GetAchSaveDataByPlanIdx(req_data.id)
        --创建一个
        if save_data == nil then
            local item = { id = req_data.id,isUse = req_data.isUse,posList = req_data.posList or {}}
            table.insert(_instance.ach_save_data.infoList,item)
        else
            save_data.isUse = req_data.isUse
            save_data.posList = req_data.posList or {}
        end
    end
    if req_data.needUseTip then
        CommonHelper.ShowTips(i18NStr.ACHIEVE_TIP_USE_01)
    else
        CommonHelper.ShowTips(i18NStr.ACHIEVE_TIP_SAVE_02)
    end
    Event.Brocast(InternalEvt.achieveSaveBadgeInfo, data.data, req_data)
end

function RSP.achieveUserInfo(data,req_data)
    _instance.user_ach_data[req_data.userId] = data.data
    Event.Brocast(InternalEvt.achieveUserInfo, data.data, req_data)  
end

function RSP.achieveReceiveAward(data,req_data)
    --刷新数据
    local rewards = nil
    for k,items in pairs(_instance.achievement_net_data or {}) do
        for _,item in pairs(items.progressList or {}) do
            if item.achieveId == req_data.achieveId then
                item.status = EnumDefine.TaskStatus.Received
                rewards = item.award 
                break
            end
        end 
        if rewards then
            break
        end
    end

    local show_list = {}
    for k,v in pairs(rewards or {}) do
        local item = { itemID = v.itemId,num = v.count}
        table.insert(show_list,item)
    end
    if #show_list > 0 then
        CommonHelper.ShowReward(show_list)
    end
    Event.Brocast(InternalEvt.achieveReceiveAward, data, req_data)  
end

function RSP.achievePublicInfo(ret_data,req_data)
    Event.Brocast(InternalEvt.achievePublicInfo, ret_data.data, req_data)  
end

function RSP.achieveBadgeUpdateAuto(ret_data,req_data)
    _instance.is_auto = req_data.isAuto
    Event.Brocast(InternalEvt.achieveBadgeUpdateAuto, ret_data.data, req_data)  
end

--endregion--------------------------------------RSP----------------------------
return M
