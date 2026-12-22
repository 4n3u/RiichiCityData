--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 10:28:38
    Comment:    
]]
local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local TaskStatus = EnumDefine.TaskStatus
function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.lycorisRecoilModel = GameModules.ModelMgr:GetModel(EModelType.LycorisRecoilModel)
    self.supply_list_view = UIListView.new(uiElemsBinder.piyoList, self.OnInitSupplyItem, self.OnUpdateSupplyItem, self)
    self.activity_id = nil
    self.count_down_timer = nil
    self.timerTable = nil
    self.is_can_rec = false
    self.show_anim = true
end

function M:OnShow(activity_data)
    if activity_data == nil then
       self:Close()
       return
    end
    local uiElemsBinder = self.uiElemsBinder
    self.timerTable = TimerTable.new()
    self.activity_id = activity_data.activityId
    self.lycorisRecoilModel:tenHouSupplyTaskInfo(self.activity_id)

    --计算view的大小
    uiElemsBinder.endNodeAim.transform.position = uiElemsBinder.endNode.transform.position
    local start_y = uiElemsBinder.startNode.anchoredPosition.y
    local end_y = uiElemsBinder.endNodeAim.anchoredPosition.y
    local h = end_y - start_y
    uiElemsBinder.piyoListRtf.sizeDelta = cache_vec3:Set(1194,math.abs(h),0)
    uiElemsBinder.piyoListRtf.anchoredPosition = cache_vec3:Set(139.5,math.abs(h/2),0)
    self:OnTenHouSupplyTaskInfo()
    self:OnTenHouInfo()
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.homeBtn, self.OnClickHome)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.infoMask, self.OnClickInfoMask)
    UITools.AddSelfClickHandle(self, uiElemsBinder.addCurrencyBtn, self.OnClickAddCurrency)

    ---------------------NET_EVENT
    Event.AddSelfListener(self, InternalEvt.tenHouSupplyTaskInfo, self.OnTenHouSupplyTaskInfo)    
    Event.AddSelfListener(self, InternalEvt.tenHouReceiveTaskAward, self.OnTenHouReceiveTaskAward)    
    Event.AddSelfListener(self, InternalEvt.tenHouInfo, self.OnTenHouInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.is_can_rec and self.lycorisRecoilModel:GetIsActEnd() == false then
        self.lycorisRecoilModel:tenHouInfo(self.activity_id)
    end
end

--界面销毁
function M:OnDestroy()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopCountDownTimer()
end

--------------------------------------------------------------

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:ShowWelcomeBubble()
    
    local uiElemsBinder = self.uiElemsBinder
    self:StopCountDownTimer()
    uiElemsBinder.sayContent.text = "多赢几盘回来呀！"
    uiElemsBinder.dialog:SetActive(true)
    self.count_down_timer = self.timerTable:Append(function()
        uiElemsBinder.sayContent.text = ""
        uiElemsBinder.dialog:SetActive(false)
    end,5,1)
end


function M:OnClickClose()
    self:Close()
end

function M:OnClickHome()
    if UIHelper.IsViewShow(UIViewDef.ActivityLycorisRecoilMain) then
        UIHelper.HideView(UIViewDef.ActivityLycorisRecoilMain)
    end
    self:Close()
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilTip,i18NStr.act_lycoris_help_003)
end

function M:OnClickAddCurrency()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.infoMask:SetActive(true)
end

function M:OnClickInfoMask()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.infoMask:SetActive(false)
end

--------------------------------------------------------------

function M:OnInitSupplyItem(itemGo)

    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.jumpBtn, self.OnClickSupplyJump, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.recBtn, self.OnClickSupplyRec, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.frame, self.OnClickGoodsItem, item_info)
    return item_info
end

function M:OnUpdateSupplyItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local task_status = data.status

    if self.show_anim then
        elemsBinder.root:SetActive(true)
        elemsBinder.itemAnim:Update(-data_idx * 0.04)
    else
        elemsBinder.root:SetActive(true)
        elemsBinder.itemAnim:Update(1)
    end

    if i18NStr["ACTIVITY_ACTION_"..data.action] then
        local progress = string.format("<color=#b1ee1e>%s</color>/%s", math.min(data.times,data.awardTimes), data.awardTimes)
        local task_name = string.format(i18NStr["ACTIVITY_ACTION_"..data.action], progress)
        elemsBinder.name.text = task_name
    else
        elemsBinder.name.text = "activity_action_"..data.action
    end

    elemsBinder.jumpBtn:SetActive(task_status == EnumDefine.TaskStatus.Todo and data.action ~= 2000)
    elemsBinder.recBtn:SetActive(task_status == EnumDefine.TaskStatus.Finish)
    elemsBinder.doneBtn:SetActive(task_status == EnumDefine.TaskStatus.Received)

    local awards = data.award
    --奖励
    if awards and #awards > 0 then
        local award = awards[1]
        local itemId = award.itemId
        local item_cfg = Configuration.item_config[itemId]
        if item_cfg then
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            elemsBinder.icon:SetNativeSize()
            if item_cfg.type == EnumDefine.ItemType.Tablecloth then
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.9, 0.9, 0.9)
            else
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
            end
            elemsBinder.reward.text = string.format("%s x%s",item_cfg.name,award.count) 
        end
    end
end

function M:OnClickSupplyJump(go,item_info)
    local is_end = self.lycorisRecoilModel:GetIsExTime()
    if is_end then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return 
    end
    local player_count = 4
    local last_join_stage = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetLastJoinStageInfo()
    if last_join_stage == nil then
        player_count = 4
    else
        player_count = last_join_stage.player_count
    end           
    UIHelper.ShowView(UIViewDef.Matching, false,player_count)
end

function M:OnClickSupplyRec(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    self.lycorisRecoilModel:tenHouReceiveTaskAward(self.activity_id,data.id,3)
end

function M:OnClickGoodsItem(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local id = data.award[1].itemId
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end


function M:SortTask(task_list_data)

    table.sort(task_list_data,function(a,b)
        local progress_a = a
        local progress_b = b
        if progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Finish then
            return a.id < b.id
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Todo then
            return true
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status == TaskStatus.Todo and  progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Todo then           
            return a.id < b.id
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Received and  progress_b.status == TaskStatus.Todo then
            return false
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Received then
            return a.id < b.id
        end
    end)
    return task_list_data
end

function M:OnTenHouSupplyTaskInfo(data,req_data)
    local supply_data = self.lycorisRecoilModel:GetSupplyData()
    if supply_data == nil then
        return
    end
    local show_list = self:SortTask(supply_data)
    self.supply_list_view:UpdateListData(show_list)
    if self.show_anim then
        self.timerTable:Append(function ()
            self.show_anim = false
        end,0.4,1)
    end
end

function M:OnTenHouReceiveTaskAward(data,req_data,rewards)
    if rewards and #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    self.is_can_rec = true
    self:OnTenHouSupplyTaskInfo()
end

function M:OnTenHouInfo(data,req_data)
    local main_page_data = self.lycorisRecoilModel:GetMainPageData()
    if main_page_data == nil then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.currencyNum.text = main_page_data.bullet
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    local ele = CommonHelper.GetUIElemBinder(uiElemsBinder.item)
    ele.doneTxt.text = i18NStr.act_lycoris_btn_006
    ele.recTxt.text = i18NStr.act_lycoris_btn_007
    ele.jumpTxt.text = i18NStr.act_lycoris_btn_005

    uiElemsBinder.infoContent.text = i18NStr.act_lycoris_tip_001
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        uiElemsBinder.infoContent.fontSize = 24
    end

    if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
        uiElemsBinder.iconTitleJp:SetActive(true)
        uiElemsBinder.iconJp:SetActive(true)
        uiElemsBinder.iconTitle:SetActive(false)
    else
        uiElemsBinder.iconTitle:SetActive(true)
        uiElemsBinder.iconTitleJp:SetActive(false)
        uiElemsBinder.iconJp:SetActive(false)
    end
end

return M
