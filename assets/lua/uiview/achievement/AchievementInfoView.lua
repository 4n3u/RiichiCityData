--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/11/1 10:26:33
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
function M:ctor()

end

function M:OnInit(viewGo)
    self.achievementModel =  GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.achievement_data = nil
end

function M:OnShow(achievement_data,user_id)
    self.achievement_data = achievement_data
    if user_id == nil then
        user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    end
    self.achievementModel:achievePublicInfo(achievement_data.achieveId,user_id)
    self:RefreshInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.recBtn,self.OnClcikRec)
    Event.AddSelfListener(self, InternalEvt.achieveReceiveAward, self.OnAchieveReceiveAward)
    Event.AddSelfListener(self, InternalEvt.achievePublicInfo, self.OnAchievePublicInfo)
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

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:RefreshInfo()
    local ach_data = self.achievement_data
    if ach_data == nil then
        return 
    end

    local is_done = ach_data.status == EnumDefine.TaskStatus.Finish or ach_data.status == EnumDefine.TaskStatus.Received 
    local spr_name = is_done and "Act_badge_frame_bg_Small" or "Act_badge_frame_bg_Small_0"
    local color_format = is_done and "%s" or "<color=#5a82a5>%s</color>"
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.desc.text = i18NStr["ACHIEVE_SHOW_"..ach_data.achieveId]
    uiElemsBinder.nameBig.text = i18NStr["ACHIEVE_NAME_"..ach_data.achieveId]
    uiElemsBinder.name.text = string.format(color_format,i18NStr["ACHIEVE_NAME_"..ach_data.achieveId]) 
    uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAchievementIcon(ach_data.achieveId)
    local rewards = ach_data.award
    
    uiElemsBinder.reward:SetActive(#rewards > 0)
    for idx,go in pairs(uiElemsBinder.rewards or {}) do
        if idx > #rewards then
            go:SetActive(false)
        else
            go:SetActive(true)
            local ele = CommonHelper.GetUIElemBinder(go)
            local data = rewards[idx]
            local item_cfg = Configuration.item_config[data.itemId]
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        end
    end
    uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Achievement",spr_name)
    uiElemsBinder.getWayDes.text = i18NStr["ACHIEVE_CON_"..ach_data.achieveId]
    uiElemsBinder.getTime.text = DateUtil.FormatServerTime3(ach_data.finishAt)
    uiElemsBinder.getTimeNode:SetActive(ach_data.finishAt ~= 0)
    uiElemsBinder.recBtn:SetActive(ach_data.status == EnumDefine.TaskStatus.Finish)
    uiElemsBinder.times.text = (ach_data.finishAt == 0 and is_done == false )and string.format("<color=#ffa610>%s</color>/%s",ach_data.times,ach_data.awardTimes) or ""
end

function M:OnAchieveReceiveAward()
    self:OnClickClose()
end

function M:OnAchievePublicInfo(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    if data then
        uiElemsBinder.getTime.text = DateUtil.FormatServerTime3(data.finishAt)
        uiElemsBinder.getTimeNode:SetActive(data.finishAt ~= 0)
        local pre_c = (data.finishRatio or "0").."%"
        uiElemsBinder.finishPer.text = pre_c
    end
end

function M:OnClcikRec()
    local data = self.achievement_data
    self.achievementModel:achieveReceiveAward(data.achieveId)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.ACHIEVE_TIP_NAME
    uiElemsBinder.recTxt.text = i18NStr.ACHIEVE_BAT_004
    uiElemsBinder.getWayTxt.text = i18NStr.ACHIEVE_EXP_002
    uiElemsBinder.getTxt.text = i18NStr.ACHIEVE_TIME_001
    uiElemsBinder.rewardTxt.text = i18NStr.ACHIEVE_EXP_003
    uiElemsBinder.finishPerTxt.text = string.format(i18NStr.ACHIEVE_TIP_FULL,"")
end
return M
