--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2023/7/17 11:17:27
    Comment: 
]]
local M = class()

--网络消息
local RSP = {}
--此模块使用到的事件定义
InternalEvt.returnSignPage = "returnSignPage"
InternalEvt.receiveReturnSignAward = "receiveReturnSignAward"
InternalEvt.returnTaskPage = "returnTaskPage"
InternalEvt.receiveReturnAward = "receiveReturnAward"
InternalEvt.finishStoreStory = "finishStoreStory"
InternalEvt.returnPage = "returnPage"
InternalEvt.returnStore = "returnStore"
InternalEvt.returnSurveySubmit = "returnSurveySubmit"

--礼包显示配置
local item_show_config = {
    [31034] = {
        contentbg = "regression_gift_blue_di",
        dir = "regression_gift_blue_btn",
        color = "<color=#194e8a>%s</color>",
        bg = "regression_gift_pop_di_blue",
        title = "regression_gift_pop_title_blue",
        tip = "",
        gifts = {
            "back_pack_willget",
            "back_pack_willget"
        },
        isfree = true
    },
    [31035] = {
        contentbg = "regression_gift_purple_di",
        dir = "regression_gift_purple_btn",
        color = "<color=#8744ae>%s</color>",
        bg = "regression_gift_pop_di_purple",
        title = "regression_gift_pop_title_purple",
        tip = "back_pack_tips_II",
        gifts = {
            "back_pack_willget",
            "back_pack_serve"
        }
    },
    [31036] = {
        contentbg = "regression_gift_orange_di",
        dir = "regression_gift_orange_btn",
        color = "<color=#d1603e>%s</color>",
        bg = "regression_gift_pop_di_orange",
        title = "regression_gift_pop_tltie_orange",
        tip = "back_pack_tips_III",
        gifts = {
            "back_pack_willget",
            "back_pack_serve"
        }
    },
    [31037] = {
        contentbg = "regression_gift_yellow_di",
        dir = "regression_gift_yellow_btn",
        color = "<color=#d5b60d>%s</color>",
        bg = "regression_gift_pop_di_yellow",
        title = "regression_gift_pop_title_yellow",
        tip = "back_pack_tips_IV",
        gifts = {
            "back_pack_willget",
            "back_pack_willget",
            "back_pack_willget",
        }
    },
}

local _instance
--初始化
function M:Init()
    _instance = self
    self.check_in_data = nil
    self.task_data = nil
    self.main_page_data = nil
    self.red_point_data = { --这个单独拆开
       storeRed = false,
       taskRed = false,
       signRed = false,
       surveyRed = false,
    }
    self.task_day_data = {}
    self.shop_data = nil
    self.is_act_end = false
end

--清理
function M:Release()
    _instance = nil
end

function M:SetIsEnd(is_act_end)
    self.is_act_end = is_act_end
end

function M:GetIsActEnd()
    return self.is_act_end
end

function M:GetPlayMainAimState()
   local val = csharp.PlayerPrefs.GetInt(PrefsKey.comeback_aim_show, 0)
   return val ~= 1
end

function M:SetPlayAimStateDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.comeback_aim_show, 1)
end

function M:ReSetPlayAimState()
    csharp.PlayerPrefs.SetInt(PrefsKey.comeback_aim_show, 0)
end

function M:GetGiftBagDisplayCfg(id)
    return item_show_config[id]
end

function M:GetCheckInData()
    return self.check_in_data
end

function M:GetTaskData()
    return self.task_data 
end

function M:GetTaskDataByDay(day)
    if self.task_data == nil then
        return nil
    end
    if self.task_day_data[day] then
        return self.task_day_data[day]
    end
end

function M:GetMaxOpenDay(cur_time)
    for i = 7,1,-1 do
        local is_open = self:GetIsOpenByDay(i,cur_time)
        if is_open then
            return i
        end
    end
end

function M:GetCanRecMaxDay()
    local can_rec_day = 1
    local has_rec = false
    for i = 7,1,-1 do
        local can_rec = self:GetCanRecByDay(i)
        if can_rec then
            can_rec_day = i
            has_rec = true
            break
        end
    end
    return can_rec_day,has_rec
end

function M:GetCanRecByDay(day)
    if self.task_data == nil then
        return false
    end
    local datas = self.task_day_data[day]
    for k,v in pairs(datas or {} ) do
        if v.status == EnumDefine.TaskStatus.Finish then
            return true
        end
    end
    return false
end

function M:GetIsOpenByDay(day,cur_time)
    if self.task_data == nil then
        return false
    end
    local datas = self.task_day_data[day]
    if datas and datas[1] then
        if datas[1].startAt <= cur_time then
            return true
        end
    end
    return false
end

function M:GetAnyRedPoint()
    --判断红点
    local data = self.red_point_data
    local any_red = data.taskRed or data.signRed or data.storeRed or data.surveyRed
    return any_red
end

function M:GetMainPageData()
    return self.main_page_data
end

function M:GetRedPointData()
    return self.red_point_data
end

function M:GetSurveyData()
    return self.survey_data
end

function M:GetShopData()
    return self.shop_data
end

function M:UpdateTaskData(datas)
    if datas then
        local add_point = 0 
        if self.task_data then
            for k,data in pairs(datas or {}) do
                for k,item in pairs(self.task_data.returnTasks or {}) do
                    if item.id == data.taskId then
                        item.status = data.status 
                        item.times = math.min(data.times,item.awardTimes) 
                        if data.status == EnumDefine.TaskStatus.Finish then
                            add_point = add_point + item.point
                        end
                    end
                end
            end
            if add_point > 0 then
                self.task_data.point = self.task_data.point + add_point
                --刷新point
                for k,v in pairs(self.task_data.stageAward or {}) do
                    if v.point <= self.task_data.point then
                        if v.status == EnumDefine.TaskStatus.Todo then
                            v.status = EnumDefine.TaskStatus.Finish
                        end
                    end
                end
            end
        else
            --还没有任务数据的话，还是要检测一下任务状态
            for k,data in pairs(datas or {}) do
                if data.status == EnumDefine.TaskStatus.Finish then
                    add_point = 1
                    break
                end
            end
        end

        --更新任务红点
        if self.red_point_data.taskRed == false then
            self.red_point_data.taskRed = add_point > 0 
        end
    end
end

--公用方法
--%@modle_public_fun
--endregion--------------------------------------REQ----------------------------
function M:returnSignPage()
    local data = nil
    HttpUtil.MjGamePost("activity/returnSignPage", data, RSP.returnSignPage, data)
end

function M:receiveReturnSignAward(index)
    local data = {index = index}
    HttpUtil.MjGamePost("activity/receiveReturnSignAward", data, RSP.receiveReturnSignAward, data)
end

function M:returnTaskPage()
    local data = nil
    HttpUtil.MjGamePost("activity/returnTaskPage", data, RSP.returnTaskPage, data)
end

function M:receiveReturnAward(rec_type,id)
    local data = {type = rec_type,id = id}
    HttpUtil.MjGamePost("activity/receiveReturnAward", data, RSP.receiveReturnAward, data)
end

function M:finishStoreStory()
    local data = nil
    HttpUtil.MjGamePost("activity/finishStoreStory", data, RSP.finishStoreStory, data)
end

function M:returnPage()
    local data = nil
    HttpUtil.MjGamePost("activity/returnPage", data, RSP.returnPage, data)
end

function M:returnStore()
    local data = nil
    HttpUtil.MjGamePost("activity/returnStore", data, RSP.returnStore, data)
end

--回归问卷
function M:returnSurveySubmit(answers)
    local data = {answers = answers}
    HttpUtil.MjGamePost("activity/returnSurveySubmit", data, RSP.returnSurveySubmit, data)
end

--region-----------------------------------------RSP----------------------------

function RSP.returnSignPage(ret_data,req_data)
    local list = {}
    for idx,v in pairs(ret_data.data.awards or {}) do
        local status = ret_data.data.signStatus[idx]
        local item = {status =status, award = v}
        table.insert(list,item)
    end
    _instance.check_in_data = list
    Event.Brocast(InternalEvt.returnSignPage,ret_data.data,req_data)
end

function RSP.receiveReturnSignAward(ret_data,req_data)
    local day = req_data.index
    local reward = nil
    for idx,v in pairs(_instance.check_in_data or {}) do
        if (idx - 1) == day then
            v.status = EnumDefine.TaskStatus.Received
            reward = v.award
            break
        end
    end

    if reward then
        local show_rewards = {}
        show_rewards[1] = {itemID = reward.itemId, num = reward.count, category = reward.category}
        Event.Brocast(InternalEvt.receiveReturnSignAward,ret_data.data,req_data,show_rewards)
    end
end

function RSP.returnTaskPage(ret_data,req_data)
    local data = ret_data.data
    if data then
        _instance.task_data = data
        _instance.task_day_data = {}
        for idx,v in pairs(data.returnTasks or {}) do
            local day = v.day
            if _instance.task_day_data[day] == nil then
                _instance.task_day_data[day] = {}
            end
            v.netidx = idx
            table.insert(_instance.task_day_data[day],v)
        end
        Event.Brocast(InternalEvt.returnTaskPage,ret_data.data,req_data)
    end
end

function RSP.receiveReturnAward(ret_data,req_data)
    local reward = {}
    --是否是一键领取
    local is_one_key = req_data.type == EnumDefine.AwardType.All
    local is_stage =  req_data.type == EnumDefine.AwardType.Accumulate
    if is_one_key then
        for _, v in pairs(_instance.task_data.stageAward or {}) do
            if v.status == EnumDefine.TaskStatus.Finish then
                v.status = EnumDefine.TaskStatus.Received
                local award = v.awards[1]
                if award then
                   if reward[award.itemId] == nil then
                      reward[award.itemId] = {
                        count = 0,
                        itemId = award.itemId,
                        category = award.category
                      }
                   end
                   reward[award.itemId].count = reward[award.itemId].count + award.count
                end
            end
        end

        for _,v in pairs(_instance.task_data.returnTasks or {}) do
            if v.status == EnumDefine.TaskStatus.Finish then
                v.status = EnumDefine.TaskStatus.Received
                local award = v.award[1]
                if award then
                   if reward[award.itemId] == nil then
                      reward[award.itemId] = {
                        count = 0,
                        itemId = award.itemId,
                        category = award.category
                      }
                   end
                   reward[award.itemId].count = reward[award.itemId].count + award.count
                end
            end
        end
    elseif is_stage then
         local idx = req_data.id
         local aim =_instance.task_data.stageAward[idx]
         if aim then
            reward = aim.awards
            aim.status = EnumDefine.TaskStatus.Received
         end
    else
        local task_id = req_data.id
        for k,data in pairs(_instance.task_data.returnTasks or {}) do
            if data.id == task_id then
                reward = data.award
                data.status = EnumDefine.TaskStatus.Received
                break
            end
        end
    end

    local show_rewards = {}
    for _,v in pairs(reward or {} ) do
        if v.category ~= EnumDefine.Category.Title then
            local item = {itemID = v.itemId, num = v.count, category = v.category}
            table.insert(show_rewards,item)
        end
    end
    Event.Brocast(InternalEvt.receiveReturnAward,ret_data.data,req_data,show_rewards)
end

function RSP.finishStoreStory(ret_data,req_data)
    Event.Brocast(InternalEvt.finishStoreStory,ret_data.data,req_data)
end

function RSP.returnPage(ret_data,req_data)
    _instance.main_page_data = ret_data.data
    _instance.red_point_data = {
        storeRed = ret_data.data.storeRed,
        taskRed = ret_data.data.taskRed,
        signRed = ret_data.data.signRed,
        surveyRed = ret_data.data.surveyStatus == 1,
    }
    _instance.survey_data = {
        surveyStatus = ret_data.data.surveyStatus, -- 问卷状态 0-未解锁，1-已解锁，2-已完成
        surveyAwards = ret_data.data.surveyAwards,
    }
    Event.Brocast(InternalEvt.returnPage,ret_data.data,req_data)
end

function RSP.returnStore(ret_data,req_data)

    local shop_data = ret_data.store
    local normal = {}
    local out = {}
    --排序
    for _,v in pairs(shop_data.productList) do
        if v.isExchangeLimit then
            table.insert(out,v)
        else
            table.insert(normal,v)
        end
    end
    for k,v in pairs(out) do
        table.insert(normal,v)
    end
    shop_data.productList = normal
    _instance.shop_data = shop_data
    Event.Brocast(InternalEvt.returnStore,ret_data.store,req_data)
end

function RSP.returnSurveySubmit(ret_data, req_data)
    Event.Brocast(InternalEvt.returnSurveySubmit, ret_data.data, req_data)
end

--endregion--------------------------------------RSP----------------------------
return M
