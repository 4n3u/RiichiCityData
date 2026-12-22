--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/5/30 11:50:13
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"
local TaskStatus = EnumDefine.TaskStatus
local cache_vec3 = Vector3.New(0, 0, 0)

local reward_progress = {
    [1] = "25%",
    [2] = "50%",
    [3] = "75%",
    [4] = "100%"
}
local M = class(UIViewBase)

local progress_fill = {
    [1] = 0,
    [2] = 0.268,
    [3] = 0.559,
    [4] = 0.846,
    [5] = 0.159,
    [6] = 0.445,
    [7] = 0.731,
    [8] = 1
}

local get_time_desc = function(timestamp)
    return os.date("%Y/%m/%d  %H:%M", timestamp)
end

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.summerLiveModel = GameModules.ModelMgr:GetModel(EModelType.SummerLiveModel)
    local uiElemsBinder = self.uiElemsBinder
    self.reward_list = UIListView.new(uiElemsBinder.rewardListView, self.OnInitPageItem, self.OnUpdatePageItem, self)
    self.reward_list:SetCenterOnFun(uiElemsBinder.swipe, self.OnPageCenterOn)
    self.req_idx = nil
end

function M:OnShow(round)

    local page_datas = {}
    for i = 1,20 do
        table.insert(page_datas,i)
    end
    self.reward_list:UpdateListData(page_datas)
    self.activity_data = self.ParentView:GetActivityData()
    self:RefreshShow(round)

    self:RefreshLiveEndTime()
end

function M:RefreshShow(round)

    self.req_idx = nil
    self.max_rec_round = round or 1
    local aim_page = self.max_rec_round
    self.req_idx = round
    self.summerLiveModel:pointTaskDetail(self.activity_data.activityId,round)

    self:UpdateArrowShow(aim_page)
    self.reward_list:SmoothScrollTo(aim_page)

    --请求打赏回馈数据
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.timesTxt.text =  string.format("<color=#44769d>%s</color>",string.format(i18NStr.STAR_FEEDBACK_TIMES,aim_page)) 
    uiElemsBinder.curRound.text = string.format(i18NStr.STAR_FEEDBACK_TIMES,aim_page)
    uiElemsBinder.arrowBtns.transform:DOMove(uiElemsBinder.arrowBtns.transform.position,0.5):OnComplete(function()
        uiElemsBinder.arrowBtnsAni.enabled = false
        uiElemsBinder.arrowBtnsAni.enabled = true
    end)
end

--订阅事件
function M:OnInitEvent()
  
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.rightArrow,self.OnClickRightArrow)
    UITools.AddSelfClickHandle(self,uiElemsBinder.leftArrow,self.OnClickLeftArrow)    
    Event.AddSelfListener(self, InternalEvt.pointTaskDetail, self.pointTaskDetail)
    Event.AddSelfListener(self, InternalEvt.pointTaskAward, self.pointTaskAward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    
end

--界面销毁
function M:OnDestroy()
    
end

function M:RefreshLiveEndTime()

    local uiElemsBinder = self.uiElemsBinder
    local currentTime = self.ParentView:GetCurTime()
    local is_exchange_time = currentTime >= self.activity_data.endTime
    local content = "" 
    local timestr = ""
    if is_exchange_time then
        timestr = get_time_desc(self.activity_data.receiveEndTime)
        content = i18NStr.STAR_LIVE_EX_TIME
    else
        timestr = get_time_desc(self.activity_data.endTime)
        content = i18NStr.STAR_LIVE_END_TIME
    end
    uiElemsBinder.liveEndTImeTxt.text = string.format("%s   %s",content,timestr) 
    uiElemsBinder.liveEndTxt.text = content
end

function M:OnClickClose()
    self.ViewGo:SetActive(false)
    self.ParentView:ShowMainContent()
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivitySummerTip,i18NStr.STAR_ACT_RULE_REWARD)
end

function M:OnInitPageItem(itemGo)

    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    for k , v in ipairs(elemsBinder.reward_list) do
        UITools.AddSelfClickHandle(self, v, self.OnClickRewardItem, item_info,k)
        local ele = CommonHelper.GetUIElemBinder(v)
        UITools.AddSelfClickHandle(self,ele.icon.gameObject,self.OnClickGoods,item_info,k)
    end
    return item_info
end

function M:OnUpdatePageItem(item_info, data, data_idx)

    local person_data = self.summerLiveModel:GetLivePointRewardBackData(data_idx)
    local elemsBinder = item_info.elemsBinder
    if person_data == nil then
        return 
    end
    local max_count = 0
    for idx = 1,8 do
        local go = elemsBinder.reward_list[idx]
        local ele = CommonHelper.GetUIElemBinder(go)
        local reward_data = person_data[idx]
        if ele then
            ele.progress.text = reward_data.point
            local item_cfg = Configuration.item_config[reward_data.award.itemId]
            if item_cfg then
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                local item_type = item_cfg.type
            
                ele.icon:SetNativeSize()
                if item_type == EnumDefine.ItemType.AvatarFrame then
                    ele.icon.gameObject:SetActive(false)
                    ele.avatar.gameObject:SetActive(true)
                    CommonHelper.SetAvatarFrame(reward_data.award.itemId,ele.avatar.transform)
                else
                    ele.icon.gameObject:SetActive(true)
                    ele.avatar.gameObject:SetActive(false)
                end

                if item_type == EnumDefine.ItemType.Tablecloth then
                    ele.frame:SetActive(true)
                    ele.icon.transform.localScale = cache_vec3:Set(0.98,0.98,0.98)
                else
                    ele.icon.transform.localScale = cache_vec3:Set(1,1,1)
                    ele.frame:SetActive(false)
                end
            end

            local spr1 = "activity_starlivesummer_frame_number_01"
            local spr2 = "activity_starlivesummer_frame_ponits_01"
            local color_fm = "<color=#ed7024>%s</color>"
            local status = reward_data.status 
            if status == TaskStatus.Finish then
                if self:GetThatItemCanRewardDone(data_idx,idx) then
                    ele.bg2:SetActive(true)
                    ele.icon.raycastTarget = false
                    ele.mask:SetActive(false)
                    ele.bg:SetActive(false)
                else
                    ele.icon.raycastTarget = true
                    ele.bg2:SetActive(false)
                    ele.mask:SetActive(false)
                    ele.bg:SetActive(true)
                end
                max_count = idx
            elseif status == TaskStatus.Todo then
                ele.icon.raycastTarget = true
                ele.bg2:SetActive(false)
                ele.mask:SetActive(false)
                ele.bg:SetActive(true)
                spr1 = "activity_starlivesummer_frame_number_02"
                spr2 = "activity_starlivesummer_frame_points_02"
                color_fm = "<color=#227fc1>%s</color>"
            elseif status == TaskStatus.Received then
                ele.icon.raycastTarget = true
                ele.bg2:SetActive(false)
                ele.mask:SetActive(true)
                max_count = idx 
            end
            --打赏
            ele.node.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySLReward",spr1)
            ele.pg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySLReward",spr2)
            local show_num = idx + (data_idx - 1) * 8
            local str = string.format(color_fm,show_num)
            if show_num >= 100 then
                str = string.format("<size=25>%s</size>",str)
            end
            ele.num.text = str 
            local is_big_reward = reward_data.isBig 
            if is_big_reward then
                ele.tag.gameObject:SetActive(true)
            else
                ele.tag.gameObject:SetActive(false)
            end
        end
    end

    self:RefreshProgress(elemsBinder,max_count,person_data)
end

function M:OnPageCenterOn(item_info, idx, pre_item_info)

    if self.req_idx ~= idx then
        self.summerLiveModel:pointTaskDetail(self.activity_data.activityId,idx)
        self.req_idx = idx
    end
    local uiElemsBinder = self.uiElemsBinder
    local times = string.format(i18NStr.STAR_FEEDBACK_TIMES,idx)
    local fm = idx <= 10 and "<color=#1689b3>%s</color>" or "%s" 
    local sname = idx <= 10 and "activity_starlivesummer_frame_round_01" or "activity_starlivesummer_frame_round_02"
    uiElemsBinder.timesTxt.text =  string.format(fm,times)
    uiElemsBinder.timesBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySLReward",sname)
    uiElemsBinder.timesBg:SetNativeSize()
    self:UpdateArrowShow(idx)
end

function M:OnClickRewardItem(go, item_info,k)

    local activity_id = self.activity_data.activityId
    local cur_round = self.reward_list.select_data_idx or 1
    local index = (cur_round - 1) * 8 + k
    local isFull = false
    local truelyIdx = k
    local data_idx = item_info.data_idx
    local can_rec = self:GetThatItemCanRewardDone(data_idx,k)

    local person_data = self.summerLiveModel:GetLivePointRewardBackData(data_idx)
    if person_data then
        local data = person_data[k]
        if data and data.status == TaskStatus.Finish and  can_rec then
           self.summerLiveModel:pointTaskAward(activity_id,index,isFull,cur_round,truelyIdx)
        end
    end
end

function M:OnClickGoods(go,item_info,k)

    local data_idx = item_info.data_idx
    local person_data = self.summerLiveModel:GetLivePointRewardBackData(data_idx)

    if person_data then
        local data = person_data[k]
        if data and data.award then
            local id = data.award.itemId
            local num = data.award.count
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
        end
    end
end

function M:UpdateArrowShow(cur)

    if self.reward_list then
        if cur == nil then
            cur = self.reward_list.select_data_idx or 1
        end
        local before = self.reward_list:CheckHasAfter(cur - 1)
        local after = self.reward_list:CheckHasAfter(cur + 1)
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.leftArrow.gameObject:SetActive(before)
        uiElemsBinder.rightArrow.gameObject:SetActive(after)
    end
end

function M:OnClickRightArrow()
    if self.reward_list then
        local curIndex = self.reward_list.select_data_idx or 1
        local after = self.reward_list:CheckHasAfter(curIndex + 1)
        if after then
            self.reward_list:SmoothScrollTo(curIndex + 1)
        end
    end
end

function M:OnClickLeftArrow()
    if self.reward_list then
        local curIndex = self.reward_list.select_data_idx or 1
        local before = self.reward_list:CheckHasAfter(curIndex - 1)        
        if before then
            self.reward_list:SmoothScrollTo(curIndex - 1)
        end             
    end
end

function M:RefreshProgress(ele,max_count,person_data)
    
    if max_count <= 0 then
        ele.progress1.fillAmount = 0
        ele.progress2.fillAmount = 0
        ele.progress3.fillAmount = 0
        return
    end
    local reward_base_data = self.summerLiveModel:GetPointRewardBaseData()
    local now_num = reward_base_data.point
    if max_count >= 5 then
        ele.progress1.fillAmount = 1
        ele.progress2.fillAmount = 1
        local val = progress_fill[max_count]
        local nex_count = max_count + 1 
        local cur_num = person_data[max_count].point  
        if nex_count <= 8 then
            local next_num = person_data[nex_count].point
            local nex_val = progress_fill[nex_count]
            local add_val = (now_num - cur_num ) / (next_num - cur_num) * (nex_val - val)
            ele.progress3.fillAmount = val + add_val
        else
            ele.progress3.fillAmount = val
        end
    elseif max_count < 4 then
        ele.progress2.fillAmount = 0
        ele.progress3.fillAmount = 0
        local val = progress_fill[max_count]
        local nex_count = max_count + 1 
        local cur_num = person_data[max_count].point
        local next_num = person_data[nex_count].point
        local nex_val = progress_fill[nex_count]
        local add_val = (now_num - cur_num ) / (next_num - cur_num) * (nex_val - val)
        ele.progress1.fillAmount = val + add_val
    elseif max_count == 4 then

        local val = progress_fill[max_count]
        local nex_count = max_count + 1 
        local cur_num = person_data[max_count].point
        local next_num = person_data[nex_count].point
        local add_precent =  (now_num - cur_num ) / (next_num - cur_num) 
        local simple_len = add_precent * (343 + 158 * 2) 
        if simple_len < 158 then
            local end_point = 158 / (343 + 158 * 2) * (next_num - cur_num)
            local add_p = (now_num - cur_num) / (cur_num + end_point - cur_num)
            ele.progress1.fillAmount = val + (add_p *  (1 - val))
            ele.progress2.fillAmount = 0
            ele.progress3.fillAmount = 0
        elseif simple_len >= 343+ 158 then
            ele.progress1.fillAmount = 1
            ele.progress2.fillAmount = 1
            local start_point = (158 + 343) / (343 + 158 * 2) *  (next_num - cur_num)
            local add_p = (now_num - cur_num + start_point) / (next_num - cur_num + start_point)
            ele.progress3.fillAmount = add_p * progress_fill[nex_count]
        else
            local start_point = 158 / (343 + 158 * 2) *  (next_num - cur_num)
            local end_point = (158 + 343) / (343 + 158 * 2) *  (next_num - cur_num)
            local add_p = (now_num - cur_num + start_point) / (cur_num + end_point - cur_num + start_point)
            ele.progress2.fillAmount = add_p
            ele.progress1.fillAmount = 1
            ele.progress3.fillAmount = 0
        end
    end

end

function M:pointTaskDetail(data,req_data)
    self.reward_list:ReloadDatas()
    local reward_base_data = self.summerLiveModel:GetPointRewardBaseData()
    if reward_base_data then
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.fenScore.text = reward_base_data.point
        uiElemsBinder.fenLevel.text = reward_base_data.level
        local need = reward_base_data.nextLevelPoint - reward_base_data.point
        if need <= 0 then
            need = i18NStr.ACT_ROLE_FULL_LV
        end
        uiElemsBinder.nextNeed.text = need
    end
end

--判断这个item是否可领取
function M:GetThatItemCanRewardDone(round,idx)
    if round < self.max_rec_round then
        return true
    else
        if round == self.max_rec_round then
            local the_round_data = self.summerLiveModel:GetLivePointRewardBackData(round)
            if the_round_data then
                if idx == 1 then
                    return true
                else
                    local bef_task = the_round_data[idx - 1]
                    if bef_task.status == TaskStatus.Received then
                        return true
                    else
                        return false
                    end
                end
            end
        else
            local bef_round = round - 1
            local person_data = self.summerLiveModel:GetLivePointRewardBackData(bef_round)
            if person_data then
                local all_rec = true
                for k,item in pairs(person_data) do
             
                    if item.status ~= TaskStatus.Received then
                        all_rec = false
                        break
                    end
                end
                if all_rec == false then
                    return false
                else
                    if idx == 1 then
                        return true
                    else
                        local the_round_data  = self.summerLiveModel:GetLivePointRewardBackData(round)
                        if the_round_data then
                            local bef_task = the_round_data[idx - 1]
                            if bef_task.status == TaskStatus.Received then
                                return true
                            else
                                return false
                            end
                        end
                    end
                end
            end
        end
    end
    return false
end

function M:pointTaskAward(data,req_data)
    if req_data.isFull then
        return 
    end
    local round = req_data.round
    local truelyIdx = req_data.truelyIdx

    local activity_id = self.activity_data.activityId
    local lang = LocalizationUtil.GetLanguageCode()
    local live_id = self.ParentView:GetCurLiveRoleId()

    local person_data = self.summerLiveModel:GetLivePointRewardBackData(round)
    if person_data then
        local task = person_data[truelyIdx]
        if task then
            local award_data = task.award
            local awards = {}
            awards[1] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
            CommonHelper.ShowReward(awards,function()
                self.summerLiveModel:liveDetail(activity_id,live_id,lang,false)
            end)
        end
    end
    --刷新數據
    self.summerLiveModel:pointTaskDetail(activity_id,round)
    self.summerLiveModel:liveRedPoint(activity_id)

    if truelyIdx == 8 and self.max_rec_round < 20 then
        --跳转到下一轮
        local lang = LocalizationUtil.GetLanguageCode()
        local activity_id = self.activity_data.activityId
        local cur_live_role_id = self.ParentView:GetCurLiveRoleId()
        self.summerLiveModel:liveDetail(activity_id,cur_live_role_id,lang,false)
        local uiElemsBinder = self.uiElemsBinder
        self.max_rec_round = self.max_rec_round + 1
        uiElemsBinder.timesTxt.text = string.format("<color=#44769d>%s</color>",string.format(i18NStr.STAR_FEEDBACK_TIMES, self.max_rec_round))  
        uiElemsBinder.curRound.text = string.format(i18NStr.STAR_FEEDBACK_TIMES,self.max_rec_round)
        self.reward_list:SmoothScrollTo(self.max_rec_round)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)

    uiElemsBinder.roundTxt.text = i18NStr.STAR_FEEDBACK_NOW
    uiElemsBinder.fenTxt.text = i18NStr.STAR_LIVE_SCORE
    uiElemsBinder.fenLvTxt.text = i18NStr.STAR_FEEDBACK_LV
    uiElemsBinder.nextNeedTxt.text = i18NStr.STAR_FEEDBACK_NEXT
    uiElemsBinder.giftGetWayTxt.text = i18NStr.STAR_FEEDBACK_INTRO_1
    uiElemsBinder.liveEndTxt.text = i18NStr.STAR_FEEDBACK_CLOSE
    uiElemsBinder.tipTxt.text = i18NStr.STAR_FEEDBACK_INTRO_2

    local ele = CommonHelper.GetUIElemBinder(uiElemsBinder.contentItem) 
    if ele then
        for k,v in pairs(ele.reward_list or {}) do
            local e = CommonHelper.GetUIElemBinder(v)
            LocalizationUtil.UpdateUILanguage(e)
        end
    end

end

return M
