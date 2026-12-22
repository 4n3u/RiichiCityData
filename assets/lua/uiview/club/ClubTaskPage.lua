local SimpleListView = require "UIView.Common.SimpleListView"
local M           = class()
local TaskStatus = EnumDefine.TaskStatus

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.reBinder             = CommonHelper.GetUIElemBinder(self.elemsBinder.recItem)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.task_list_view       = nil
    self.award_boxs           = nil
    self.box_eles             = {}
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
    self:InitData()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.task_list_view = SimpleListView.new(elemsBinder.content, elemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
     for k,go in pairs(elemsBinder.awards or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.box_eles,ele)
     end
     self:OnCurrencyChange()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    for k,go in ipairs(elemsBinder.awards or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickGoods,k)
    end
    UITools.AddSelfClickHandle(self, elemsBinder.ticketBtn, self.OnClickTicket)
    UITools.AddSelfClickHandle(self,self.reBinder.reciveAllBtn, self.OnClickReciveAll)
    Event.AddSelfListener(self, NetEvt.clubTaskList, self.OnClubTaskList)
    Event.AddSelfListener(self, NetEvt.clubTaskClaim,self.OnClubTaskClaim)
    Event.AddSelfListener(self, NetEvt.cmd_club_notify, self.OnCmdClubNotify)
    Event.AddSelfListener(self, InternalEvt.on_bagpack_view_close, self.OnBagpackViewClose)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
    
end

function M:InitData()

    self.clubModel:clubTaskList()
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:IsActive()
    return self.go.activeSelf
end

function M:OnClickReciveAll()
    self.clubModel:clubTaskClaim(nil,true)
end

function M:OnClickTicket(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_" .. EnumDefine.ItemID.ClubCoin], pos)
end

function M:OnClickGoods(go,idx)
    local data = self.award_boxs[idx]
    if data == nil then
        return
    end

    if data.status == TaskStatus.Finish then
        self.clubModel:clubTaskClaim(nil,false,{data.boxId})
    else
        UIHelper.ShowView(UIViewDef.ClubTaskGoodsInfo,i18NStr["Club_Task_TIPS_TITLE_"..idx],i18NStr["Club_Task_TIPS_"..idx], go.transform.position,data.awards)
    end 
end

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.reciveTxt.gameObject, self.OnClickTaskRec,item_info)
    UITools.AddSelfClickHandle(self,elemsBinder.frame, self.OnClickFrame,item_info,1)
    UITools.AddSelfClickHandle(self,elemsBinder.frame2, self.OnClickFrame,item_info,2)
    UITools.AddSelfClickHandle(self,elemsBinder.goTxt.gameObject, self.OnClickTaskGo,item_info)

end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local status = data.status
    local key = "ACTIVITY_ACTION_"..data.action
    elemsBinder.name.text = string.format(i18NStr[key] or key,data.awardTimes)
    elemsBinder.pgVal.text = string.format("%s/%s",data.times,data.awardTimes)
    elemsBinder.hPSlider.value = data.times / data.awardTimes
    elemsBinder.reciveTxt.gameObject:SetActive(status == TaskStatus.Finish)
    elemsBinder.mask:SetActive(status == TaskStatus.Received)
    elemsBinder.mask2:SetActive(status == TaskStatus.Received)
    elemsBinder.bg3:SetActive(status == TaskStatus.Received)
    elemsBinder.bg2:SetActive(status == TaskStatus.Finish)
    elemsBinder.reciveTxt.text = i18NStr.TASK_STATUS_RECEIVE
    elemsBinder.goTxt.text = i18NStr.TASK_JUMP_TO
    local award = data.awards[1]
    if award then
        elemsBinder.frame:SetActive(true)
        local item_cfg = Configuration.item_config[award.itemId]
        if item_cfg then
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            elemsBinder.icon:SetNativeSize()
            elemsBinder.numTxt.text = award.count
        end
    else
        elemsBinder.frame:SetActive(false)
    end

    local award2 = data.awards[2]
    if award2 then
        elemsBinder.frame2:SetActive(true)
        local item_cfg = Configuration.item_config[award2.itemId]
        if item_cfg then
            elemsBinder.icon2.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            elemsBinder.icon2:SetNativeSize()
            elemsBinder.numTxt2.text = award2.count
        end
    end

    if data.isVip == true then
        elemsBinder.vipTask:SetActive(true)
    else
        elemsBinder.vipTask:SetActive(false)
    end

    if status == EnumDefine.TaskStatus.Received then
        UITools.GrayGraphics(elemsBinder.vipTask)
    else
        UITools.DisableAllGrays(elemsBinder.vipTask)
    end

    elemsBinder.goTxt.gameObject:SetActive(status == TaskStatus.Doing or status == TaskStatus.Todo or status == TaskStatus.Lock)
end

function M:OnClickFrame(go,item_info,idx)
    local data = item_info.data
    local award = data.awards[idx]
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = award.itemId, num = num == nil and 1 or num}, go.transform.position)
end


function M:OnClickTaskRec(go,item_info)
    local data = item_info.data
    local action = data.action
    if data.status == TaskStatus.Lock or data.status == TaskStatus.Todo or data.status == TaskStatus.Doing then
    elseif data.status == TaskStatus.Finish then
       self.clubModel:clubTaskClaim({data.taskId},false)
       return
    end
end

function M:OnClickTaskGo(go,item_info)
    local data = item_info.data
    local action = data.action
    if action == 2110 then--左
        self.parent:JumpMsg()
    else
        CommonHelper.ActivityTaskJump(action)
    end
end

function M:OnClubTaskList(data,req_data)

    local task = self:SortTask(data.tasks)
    self.task_list_view:UpdateListData(task)
    local show_rec_all = false
    for k,v in pairs(task or {}) do
        if v.status == TaskStatus.Finish then
            show_rec_all = true
            break
        end
    end
    local elemsBinder = self.elemsBinder
    if show_rec_all then
        self.reBinder.go:SetActive(true)
        elemsBinder.taskListRtf.anchoredPosition = Vector3.New(155,-37,0)
        elemsBinder.taskListRtf.sizeDelta = Vector2.New(1416,490)
    else
        self.reBinder.go:SetActive(false)
        elemsBinder.taskListRtf.anchoredPosition = Vector3.New(155,17,0)
        elemsBinder.taskListRtf.sizeDelta = Vector2.New(1416,600)
    end
    --设置积分
    elemsBinder.weekVal.text = data.weekActiveNum
    self.award_boxs = data.boxs
    if data.boxs == nil then
        return
    end
    --宝箱
    for k,ele in pairs(self.box_eles or {}) do
        local box_data = data.boxs[k]
        if box_data.status == TaskStatus.Finish then
            ele.animator.enabled = true
            ele.recievingEffect:SetActive(true)
            ele.receivedMask:SetActive(false)
        elseif box_data.status == TaskStatus.Received then
            ele.animator.enabled = false
            ele.recievingEffect:SetActive(false)
            ele.receivedMask:SetActive(true)
        else
            ele.animator.enabled = false
            ele.recievingEffect:SetActive(false)
            ele.receivedMask:SetActive(false)
        end
        elemsBinder.steps[k].text = box_data.awardTimes
    end
    elemsBinder.hPSlider.value = data.weekActiveNum / data.boxs[#data.boxs].awardTimes
    local re_time = DateUtil.Date("%m/%d %H:%M",  data.weekResetTime)
    elemsBinder.refreshTimeTxt.text = string.format(i18NStr.Club_Task_Tips_1,re_time) 
end

function M:OnClubTaskClaim(data,req_data)
    local list = {}
    for k,v in pairs(data.awards or {}) do
        local item = {itemId = v.itemId,num = v.count,category = v.category}
        table.insert(list,item)
    end
    if #list > 0 then
        CommonHelper.ShowReward(list)
    end
    self:InitData()
    self.clubModel:clubMyInfo()
end

function M:OnCmdClubNotify(data)
    if data and data.type == 6 then
        self:InitData()
    end
end

function M:OnBagpackViewClose()
    self:InitData()
end

function M:SortTask(task)

    table.sort(task,function(a,b)
        local progress_a = a
        local progress_b = b

        if progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Finish then
            return a.taskId < b.taskId
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Todo then
            return true
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status == TaskStatus.Todo and  progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Todo then
            return a.taskId < b.taskId
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Received and  progress_b.status == TaskStatus.Todo then
            return false
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Received then
            return a.taskId < b.taskId
        end
    end)
    return task
end

function M:OnCurrencyChange()
    local elemsBinder = self.elemsBinder
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.ClubCoin)
    elemsBinder.ticketText.text = FormatUtil.FormatAmout7(cnt)
end


function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.weekTxt.text = i18NStr.Club_Task_PT
    LocalizationUtil.UpdateUILanguage(elemsBinder, self.uiResLoaderCmptCache)
    local reBinder = self.reBinder
    reBinder.name.text = i18NStr.task_tips_claim_All
    reBinder.reciveAllTxt.text = i18NStr.task_claim_all
end

function M:Destroy()
    Event.RemoveSelfListener(self)
end

return M