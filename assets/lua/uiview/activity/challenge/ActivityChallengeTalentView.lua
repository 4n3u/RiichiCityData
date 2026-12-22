--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/9/1 18:26:17
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local TimerTable = require "Common/TimerTable"
local TalentStatus = {
    Locked      = 0, -- 未解锁
    Unactivated = 1, -- 已解锁，未激活
    Activated   = 2, -- 已激活
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.challengeModel = GameModules.ModelMgr:GetModel(EModelType.ChallengeModel)
    self.activity_id = nil
    self.cur_select_talent = 1
    self.old_select_talent = 0
    self.talent_info_binder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.talentInfo)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self:OnArenaTalentInfo()
    self.activity_id = self.ParentView:GetActivityId()
    self.challengeModel:arenaTalentInfo(self.activity_id)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    local talent_info_binder = self.talent_info_binder 
    UITools.AddSelfClickHandle(self,talent_info_binder.activeBtn,self.OnClickActive)
 
    for k,v in pairs(uiElemsBinder.talents) do
        UITools.AddSelfClickHandle(self,v,self.OnClickTalentItem,k)
    end
    Event.AddSelfListener(self, NetEvt.arenaTalentInfo, self.OnArenaTalentInfo)
    Event.AddSelfListener(self, NetEvt.arenaActivateTalent, self.OnArenaActivateTalent)
    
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
end

function M:OnClickClose()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animRoot:Play("ActivityChallengeTalentPanel_Close")
    self.timerTable:Append(function()
        self:Close()
    end,0.8,1)
end

function M:OnClickTip()

    UIHelper.ShowView(UIViewDef.ActivityChallengeTip,i18NStr.ACT_CL_TALNET_TIP_TITLE,i18NStr.ACT_CL_TALENT_TIP_CONTENT)
end

function M:OnClickActive()
    local cur_data = self:GetSelectTalent()
    if cur_data then
        self.challengeModel:arenaActivateTalent(self.activity_id,cur_data.talent)
    end  
end

function M:OnClickTalentItem(go,idx)

    if self.old_select_talent > 0 then
        local bef_go = self.uiElemsBinder.talents[self.old_select_talent]
        local bef = CommonHelper.GetUIElemBinder(bef_go)
        bef.select:SetActive(false)
    end
    self.cur_select_talent = idx
    self.old_select_talent = idx
    local cur_go = self.uiElemsBinder.talents[self.cur_select_talent]
    local ele = CommonHelper.GetUIElemBinder(cur_go)
    ele.select:SetActive(true)
    self:RrefreshSelectInfo()    
end

local txt_colors = {
    "#439aec",
    "#9570ff",
    "#9570ff",
}
function M:RrefreshSelectInfo()
    local cur_data = self:GetSelectTalent()
    local uiElemsBinder = self.uiElemsBinder
    local talent_info_binder = self.talent_info_binder
    if cur_data then
        local desc = ""
        local color_idx = 1
        if cur_data.atk > 0 then
            desc = desc .. string.format("%s<color=%s>+%s</color>", i18NStr.ACT_CL_ATTACK, txt_colors[color_idx], cur_data.atk )
            color_idx = color_idx + 1
        end
        if cur_data.def > 0 then
            if cur_data.atk > 0 then
                desc = desc .. "，"
            end
            desc = desc..string.format("%s<color=%s>+%s</color>",i18NStr.ACT_CL_DEFENSE, txt_colors[color_idx], cur_data.def)
            color_idx = color_idx + 1
        end
        if cur_data.cri > 0 then
            if cur_data.def > 0 then
                desc = desc .. "，"
            end
            desc = desc ..string.format("%s<color=%s>+%s</color>",i18NStr.ACT_CL_CRI, txt_colors[color_idx],tostring(self:PareNum(cur_data.cri * 100)).."%")
        end
        talent_info_binder.talentName.text = i18NStr["ACT_TALENT_NAME_"..cur_data.talent]
        talent_info_binder.activeBtn:SetActive(cur_data.status == TalentStatus.Unactivated)
        talent_info_binder.unLock.gameObject:SetActive(cur_data.status == TalentStatus.Locked)
        talent_info_binder.unlockTxt.text = i18NStr["ACT_TALENT_CD_"..self.cur_select_talent]
        talent_info_binder.curTalent.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityChallengeHouse, "blazingsoul_icon_Talent_" .. self.cur_select_talent)
        talent_info_binder.resultTxt.text = desc
    end
end

function M:PareNum(num)
    if num < 0 then
         return num
    end
   local num1,num2 = math.modf(num)
   if num2 > 0 then
     return num
   else
     return num1
   end
 end
 

function M:GetSelectTalent()

    local talent_data = self.challengeModel:GetTalentData()
    if talent_data then
        local cur_data = talent_data[self.cur_select_talent]
        return cur_data
    end
    return nil
end

function M:OnArenaTalentInfo(data,req_data)

    local talent_data = self.challengeModel:GetTalentData()
    if talent_data then
        local can_active_id = nil
        local uiElemsBinder = self.uiElemsBinder
        for k,v in pairs(uiElemsBinder.talents) do
            if k<= #talent_data then
                v:SetActive(true)
                local ele = CommonHelper.GetUIElemBinder(v)
                local talent = talent_data[k]
                ele.noActive:SetActive(talent.status == TalentStatus.Locked or talent.status == TalentStatus.Unactivated)
                ele.active:SetActive(talent.status == TalentStatus.Activated)
                ele.lock:SetActive(talent.status == TalentStatus.Locked)
                ele.fx_ring_glow:SetActive(talent.status == TalentStatus.Unactivated)
                if talent.status == TalentStatus.Unactivated and can_active_id == nil then
                    can_active_id = k
                end
            else
                v:SetActive(false)
            end
        end
        local idx = self.cur_select_talent
        if can_active_id then
            idx = can_active_id
        end
        self:OnClickTalentItem(nil,idx)
    end
end

function M:OnArenaActivateTalent(data,req_data)
    self.challengeModel:arenaTalentInfo(self.activity_id)
    self.challengeModel:arenaMainPageInfo(self.activity_id)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.ACT_CL_TALNET_TIP_TITLE

    local talent_info_binder = self.talent_info_binder
    talent_info_binder.activeTxt.text = i18NStr.ACT_CL_TO_ACT
    talent_info_binder.unlockName.text = i18NStr.ACT_TALENT_UNLOCK_NAME
    talent_info_binder.resultName.text = i18NStr.ACT_TALENT_UNLOCK_RESULT_NAME
    talent_info_binder.unLock.text = i18NStr.ACT_TALENT_NOT_UNLOCK
end


return M
