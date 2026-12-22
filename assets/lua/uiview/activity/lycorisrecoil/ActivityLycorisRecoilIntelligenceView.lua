
--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"

local M = class(UIViewBase)

local get_time_desc = function(time_stamp)
    return DateUtil.Date("%m/%d %H:%M", time_stamp)
end

local Num2LvStr = {
    [1] = "C",
    [2] = "B",
    [3] = "A",
    [4] = "S"
}
local Lv2SpriteName = {
    [1] = "center_detection_level_detection_c",
    [2] = "center_detection_level_detection_b",
    [3] = "center_detection_level_detection_a",
    [4] = "center_detection_level_detection_s"
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.lycorisRecoilModel = GameModules.ModelMgr:GetModel(EModelType.LycorisRecoilModel)
    self.reward_eles = {}
    for _,go in ipairs(uiElemsBinder.rewards or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.reward_eles,ele)
    end
    self.activity_id = nil
    self.timerTable = nil
    self.count_down_timer = nil
    self.is_can_rec = false
end

function M:OnShow(activity_data)
    if activity_data == nil then
       self:Close()
       return
    end
    self.activity_id = activity_data.activityId
    self.timerTable = TimerTable.new()
    self.lycorisRecoilModel:tenHouDecodeTaskInfo(self.activity_id)
    -- self:ShowWelcomeBubble()
    self:OnTenHouDecodeTaskInfo()
    self:OnTenHouInfo()
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.homeBtn, self.OnClickHome)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)


    for idx,ele in ipairs(self.reward_eles or {}) do
        UITools.AddSelfClickHandle(self, ele.recBtn, self.OnClickRecItem,idx)
        UITools.AddSelfClickHandle(self, ele.icon.gameObject, self.OnClickGoodsItem,idx)
    end
    ---------------------NET_EVENT
    Event.AddSelfListener(self, InternalEvt.tenHouDecodeTaskInfo, self.OnTenHouDecodeTaskInfo)    
    Event.AddSelfListener(self, InternalEvt.tenHouReceiveTaskAward, self.OnTenHouReceiveTaskAward)
    Event.AddSelfListener(self, InternalEvt.tenHouInfo, self.OnTenHouInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopCountDownTimer()

    if self.is_can_rec and self.lycorisRecoilModel:GetIsActEnd() == false then
        self.lycorisRecoilModel:tenHouInfo(self.activity_id)
    end
end

--界面销毁
function M:OnDestroy()
  
end

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:ShowWelcomeBubble()
    
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.dialog:SetActive(true)
    uiElemsBinder.sayContent.text = "还差一把钥匙！"
    self:StopCountDownTimer()
    self.count_down_timer = self.timerTable:Append(function()
        uiElemsBinder.dialog:SetActive(false)
    end,5,1)
end

-------------------------------------------------------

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
    UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilTip,i18NStr.act_lycoris_help_002)
end

-------------------------------------------------------
function M:OnClickRecItem(go,idx)
    local ill_data = self.lycorisRecoilModel:GetIntelligenceData()
    if ill_data == nil then
        return 
    end
    local data = ill_data[idx]
    log("the data is %s",TableUtil.ToString(data))
    self.lycorisRecoilModel:tenHouReceiveTaskAward(self.activity_id,data.id,2)
end

function M:OnClickGoodsItem(go,idx)
    local ill_data = self.lycorisRecoilModel:GetIntelligenceData()
    if ill_data == nil then
        return 
    end
    local data = ill_data[idx]
    local id = data.award[1].itemId
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:OnTenHouDecodeTaskInfo(data,req_data)

    local ill_data = self.lycorisRecoilModel:GetIntelligenceData()
    if ill_data == nil then
        return 
    end

    local cur_time = 0
    local mainView = UIHelper.FindView(UIViewDef.ActivityLycorisRecoilMain)
    if mainView then
        cur_time = mainView:GetCurTime()
    end
    for idx,ele in ipairs(self.reward_eles or {}) do
        local data = ill_data[idx]
        if data.award and data.award[1] then
            local award = data.award[1]
            local item_cfg = Configuration.item_config[award.itemId]
            if item_cfg then
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            end
        end
        ele.go:SetActive(true)
        ele.name.text = string.format(i18NStr.act_lycoris_unlock,Num2LvStr[data.level])
        ele.recTxt.text = i18NStr.act_lycoris_btn_007
        local is_lock = data.unlockAt > 0 and cur_time < data.unlockAt
        ele.recBtn:SetActive(data.status == EnumDefine.TaskStatus.Finish and is_lock == false)
        ele.doneBtn:SetActive(data.status == EnumDefine.TaskStatus.Received and is_lock == false)
        ele.lockedBtn:SetActive(is_lock)
        local lock_str = get_time_desc(data.unlockAt)
        ele.lockTxt.text = string.format(i18NStr.act_lycoris_tip_010,lock_str)   
    end
end

function M:OnTenHouReceiveTaskAward(data,req_data,rewards) 
   if rewards and #rewards then
      CommonHelper.ShowReward(rewards)
   end
   self.is_can_rec = true
   self:OnTenHouDecodeTaskInfo()
end

function M:OnTenHouInfo()
    local main_page_data = self.lycorisRecoilModel:GetMainPageData()
    if main_page_data == nil then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
 
    uiElemsBinder.lvIcon.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityLycorisRecoilTask",Lv2SpriteName[main_page_data.level])
end

-------------------------------------------------------

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    for idx,ele in ipairs(self.reward_eles or {}) do
        ele.recTxt.text = i18NStr.act_lycoris_btn_007
        ele.doneTxt.text = i18NStr.act_lycoris_btn_006
    end
    uiElemsBinder.infoTxt.text = i18NStr.act_lycoris_btn_grade
end

return M
