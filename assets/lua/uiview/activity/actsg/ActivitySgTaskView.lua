--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/08/06 18:20:11
    Comment: 
]]
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIViewBase   = require "Modules/UIView/UIViewBase"
local UIListView   = require "UIView/Common/UIListView"
local TimerTable   = require "Common/TimerTable"
local M            = class(UIViewBase)

local BubbleTime = 5
local RoleId2Idx= {
    [20007] = 1,
    [10037] = 2 ,
    [10038] = 3,
    [10039] = 4,
    [10001] = 5
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.prefabLoader = PrefabLoader.new()
    self.sgProwlerModel = GameModules.ModelMgr:GetModel(EModelType.SgProwlerModel)
    self.task_idx = 0
    self.timerTable = nil
    self.bubbleTimer = nil
    self.activity_id = nil
    self.task_data   = {}
    self.task_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitTask, self.OnUpdateTask, self)
    self.task_list_view:SetCenterOnFun(uiElemsBinder.listwp, self.OnCenterOn)
    self.action_id = nil
    self.call_back = nil
    self.bubble_config = nil
    self.role_id = nil
    self.role_go = nil
    self.countTimer = nil
    self.mm_str = nil
end

function M:OnShow(activity_id,action_id,role_id,bubble_config,call_back)
    local uiElemsBinder = self.uiElemsBinder
    self.activity_id = activity_id
    self.action_id = action_id
    self.bubble_config = bubble_config
    self.call_back = call_back
    self.role_id = role_id
    self.timerTable = TimerTable.new()
    self.sgProwlerModel:sgTaskProgress(self.activity_id,0)
   
    self:ShowSpine()
    SoundManager.PlayWithPath("storyBgm", "se_phone_up", SoundType.UIBg)
    uiElemsBinder.ignore:SetActive(true)
    self.timerTable:Append(function()
        uiElemsBinder.ignore:SetActive(false)
    end,0.8,1)
end

function M:OnRefresh(activity_id,action_id,role_id,bubble_config,call_back)
    self.action_id = action_id
    self.bubble_config = bubble_config
    self.role_id = role_id
    self.call_back = call_back
    self.sgProwlerModel:sgTaskProgress(self.activity_id,0)
    self:ShowSpine()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.lArrow,self.OnClickLeftArrow)
    UITools.AddSelfClickHandle(self,uiElemsBinder.rArrow,self.OnClickRightArrow)
    UITools.AddSelfClickHandle(self,uiElemsBinder.trigger,self.OnClickSpineGo)

    Event.AddSelfListener(self, NetEvt.sgTaskProgress, self.OnSgTaskProgress)
    Event.AddSelfListener(self, NetEvt.sgReceiveTaskAward, self.OnSgReceiveTaskAward)
    Event.AddSelfListener(self, InternalEvt.on_sg_partner_change, self.OnSgPartnerChange)    
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    self:StopBubbleTimer()
    self:StopCountTimer()
end

function M:StopBubbleTimer()
    if self.bubbleTimer then
        self.bubbleTimer:Stop()
        self.bubbleTimer = nil
    end
end

function M:StopCountTimer()
    if self.countTimer then
        self.countTimer:Stop()
        self.countTimer = nil
    end
end

function M:ShowSpine()
    local uiElemsBinder = self.uiElemsBinder
    local role_prfab = self.prefabLoader:Load(EResType.Spine, self.role_id)
    if role_prfab then
        if self.role_go ~= nil then
            FunctionUtil.destroy(self.role_go)
            self.role_go = nil
        end
        self.role_go = FunctionUtil.newObject(role_prfab, uiElemsBinder.spawnNode.transform)
        self.role_go.name = "aimgo"
        local skeleton = self.role_go:GetComponent("Spine.Unity.SkeletonGraphic")
        skeleton.raycastTarget = false
        self.role_go:SetActive(true)
        uiElemsBinder.animator:Rebind()
    end
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("activity_sg_task_btn_back_click")
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animator:Play("ActivitySgTaskPanel_Close")
    SoundManager.PlayWithPath("storyBgm", "se_phone_down", SoundType.UIBg)
    self:DelayClose(0.8)
    if self.call_back then
        self.call_back()
    end
end

function M:OnInitTask(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.itemGo = itemGo
    UITools.AddSelfClickHandle(self, elemsBinder.goods, self.OnClickGoodsItem, item_info)
    return item_info
end

function M:OnUpdateTask(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local action = data.progress.action
    local action_info = self.sgProwlerModel:GetTaskInfoByActionId(action)
    local title_content = i18NStr[action_info.title]
    local is_unlock = false
    local cur_time = CommonHelper.GetCurrSrvTime()
    if cur_time >= data.progress.openAt and data.progress.status ~= EnumDefine.TaskStatus.Lock then
        is_unlock = true
    end
    local show_desc = i18NStr[action_info.desc]
    if not is_unlock then
        show_desc = self:GetTaskEncryptionDesc(2)
        --未解锁
        elemsBinder.title.text = self:GetTaskEncryptionDesc(1)
        elemsBinder.time.text = DateUtil.TransLocalTimeByStr(i18NStr[action_info.open])
    else
        elemsBinder.title.text = title_content
        elemsBinder.time.text = DateUtil.TransLocalTimeByStr(i18NStr[action_info.time])
    end
    elemsBinder.content.text = string.format(show_desc, data.progress.times)
    local status = data.progress.status
    local ele = CommonHelper.GetUIElemBinder(elemsBinder.goods)
    local award = data.progress.award[1]
    --奖励
    if award then
        ele.go:SetActive(true)
        local itemId = award.itemId
        local item_cfg = nil
        if award.category == 4 then
            item_cfg = Configuration.title_config[itemId]
        else
            item_cfg = Configuration.item_config[itemId]
        end
        if item_cfg then
            if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                ele.avatar:SetActive(true)
                ele.icon.gameObject:SetActive(false)
                CommonHelper.SetAvatarFrame(itemId,ele.avatar.transform)
            else
                ele.icon.gameObject:SetActive(true)
                ele.avatar:SetActive(false)
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                ele.icon.transform.localScale = Vector3.New(0.7,0.7,0.7)
                ele.icon:SetNativeSize()
            end
            ele.num.text = award.count
        end
    else
        ele.go:SetActive(false)
    end

    local reward_txt = i18NStr.sg_activity_text_task_undo
    elemsBinder.goodsMask:SetActive(false)
    elemsBinder.fX:SetActive(false)
    if status == EnumDefine.TaskStatus.Finish then
        reward_txt = i18NStr.back_check_tips_click
        elemsBinder.fX:SetActive(true)
    elseif status == EnumDefine.TaskStatus.Received then
        reward_txt = i18NStr.TASK_STATUS_RECEIVED
        elemsBinder.goodsMask:SetActive(true)
    end
    elemsBinder.finishTxt.text = reward_txt
end

function M:OnCenterOn(item_info, idx, pre_item_info)
    if idx then
        self.task_idx = idx
    end
    local uiElemsBinder = self.uiElemsBinder
    if self.task_idx <= 1 then
        uiElemsBinder.lArrow:SetActive(false)
    else
        uiElemsBinder.lArrow:SetActive(true)
    end
    if self.task_idx >= #self.task_data then
        uiElemsBinder.rArrow:SetActive(false)
    else
        uiElemsBinder.rArrow:SetActive(true)
    end

    self:StopCountTimer()
    self.countTimer = self.timerTable:Append(function()
        uiElemsBinder.ignore:SetActive(false)
    end,0.3,1)
end

function M:OnClickGoodsItem(go,item_info)
    local data = item_info.data
    if data == nil then
       return 
    end

    --可领取的时候领取
    if data.progress.status == EnumDefine.TaskStatus.Finish then
        CommonHelper.GameFlowLog("activity_sg_task_btn_item_claim",data.progress.id)
        self.sgProwlerModel:sgReceiveTaskAward(self.activity_id,data.progress.id,0)
        return 
    end
    local award = data.progress.award[1]
    if award then
        CommonHelper.GameFlowLog("activity_sg_task_btn_item_click",data.progress.id)
        local id = award.itemId
        local num = 1
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num,category = award.category}, go.transform.position) 
    end
end

function M:OnClickLeftArrow()
    local uiElemsBinder = self.uiElemsBinder
    self.task_idx = self.task_idx - 1
    if self.task_idx <= 0 then
        self.task_idx = 1
    end
    CommonHelper.GameFlowLog("activity_sg_task_btn_pre_click")
    uiElemsBinder.ignore:SetActive(true)
    self.task_list_view:SmoothScrollTo(self.task_idx)
end

function M:OnClickRightArrow()
    local uiElemsBinder = self.uiElemsBinder
    self.task_idx = self.task_idx + 1
    if self.task_idx >= #self.task_data then
        self.task_idx = #self.task_data
    end
    uiElemsBinder.ignore:SetActive(true)
    CommonHelper.GameFlowLog("activity_sg_task_btn_next_click")
    self.task_list_view:SmoothScrollTo(self.task_idx)
end

function M:ShowBubble()
    self:StopBubbleTimer()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.bubbleNode:SetActive(true)
    local idx = math.random(1,#self.bubble_config.taskSay)
    local key = self.bubble_config.taskSay[idx]
    key = key.."_"..RoleId2Idx[self.role_id]
    local msg = i18NStr[key]
    uiElemsBinder.bubbleContent.text = msg
    self.bubbleTimer = self.timerTable:Append(function ()
        uiElemsBinder.bubbleNode:SetActive(false)
    end,BubbleTime,1)
end

function M:GetTaskEncryptionDesc(idx)
    if idx == 1 then
        --标题
        return "□□□□□□□□□"
    end
    if self.mm_str == nil then
        local back_str = ""
        for i = 1,170 do
            back_str = back_str .."□"
        end
        self.mm_str = back_str
        return back_str
    end
    return self.mm_str
end

function M:OnClickSpineGo()
    self:ShowBubble()
end

function M:OnSgTaskProgress(data,req_data)
    local task_data = self.sgProwlerModel:GetTaskData()
    if task_data == nil then
        return
    end

    self.task_data = task_data
    self.task_list_view:UpdateListData(self.task_data)

    if self.action_id then
        --跳转
        local aim_idx = nil
        for idx,v in pairs(self.task_data or {}) do
            if v.progress.action == self.action_id then
                aim_idx = idx
                break
            end
        end
        if aim_idx then
            self.task_list_view:SmoothScrollTo(aim_idx)
        end
        self.action_id = nil
    else
        local finish_idx = nil
        local lock_idx = nil
        for idx,v in pairs(self.task_data or {}) do
            if v.progress.status == EnumDefine.TaskStatus.Finish then
                finish_idx = idx
                break
            end
            if (v.progress.status == EnumDefine.TaskStatus.Todo or v.progress.status == EnumDefine.TaskStatus.Lock) and lock_idx == nil then
                lock_idx = idx
            end
        end

        if finish_idx then
            self.task_idx = finish_idx
            self.task_list_view:SmoothScrollTo(finish_idx)
        else
            if lock_idx == nil then
                lock_idx = #self.task_data
            end
            self.task_idx = lock_idx
            self.task_list_view:SmoothScrollTo(lock_idx)
        end
    end
    self:ShowBubble()
end

function M:OnSgReceiveTaskAward(data,req_data,rewards)
    if req_data.category ~= 0 then
        return
    end
    if rewards then 
        CommonHelper.ShowReward(rewards)
    end
    self.task_list_view:ReloadDatas()
    --尝试刷新界面
    self.sgProwlerModel:sgInfo(self.activity_id)
end

function M:OnSgPartnerChange(role_id,bubble_cfg)
    self.bubble_config = bubble_cfg
    self.role_id = role_id
    self:ShowSpine()
    self:ShowBubble()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
