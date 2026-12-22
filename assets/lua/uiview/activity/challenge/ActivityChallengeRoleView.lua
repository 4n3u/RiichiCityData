--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/8/31 16:18:57
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.challengeModel = GameModules.ModelMgr:GetModel(EModelType.ChallengeModel)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    local act_id = self.ParentView:GetActivityId()
    self:OnArenaUserInfo()
    self.challengeModel:arenaUserInfo(act_id)
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip) 
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.arenaUserInfo, self.OnArenaUserInfo)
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

function M:OnClickTip()

    UIHelper.ShowView(UIViewDef.ActivityChallengeTip,i18NStr.ACT_CL_ROLE_TIP_TITLE,i18NStr.ACT_CL_ROLE_TIP_CONTENT)
end

function M:OnArenaUserInfo(data,req_data)

    local uiElemsBinder = self.uiElemsBinder
    local role_data = self.challengeModel:GetRoleData()
    if role_data then
        --属性
        uiElemsBinder.hpVal.text = role_data.hitPoints
        uiElemsBinder.attackVal.text = role_data.atk
        uiElemsBinder.defVal.text = role_data.def
        uiElemsBinder.critVal.text = string.format("%s", self:PareNum(role_data.cri * 100)).."%"

        -- --技能
        local skill_data = role_data.skillConfigList
        for k,v in pairs(uiElemsBinder.skill_list) do
            if k <= #skill_data then
                v:SetActive(true)
                local ele = CommonHelper.GetUIElemBinder(v)
                local data = skill_data[k]
                ele.costVal.text = data.needActPoints
                ele.name.text = i18NStr["ACT_CL_SKILL_NAME_"..data.skill]
                local desc = ""
                if data.skill == 1 then
                    local arg1 = tostring(self:PareNum(data.damageCoefficient *100)) .."%"
                    desc = string.format(i18NStr.ACT_CL_SKILL_DESC_1,arg1)
                elseif data.skill == 2 then
                    local arg1 = tostring(self:PareNum(data.damageCoefficient *100)).."%"
                    local arg2 = tostring(self:PareNum(data.stunProb *100)).."%"
                    local arg3 = data.stunRound
                    desc = string.format(i18NStr.ACT_CL_SKILL_DESC_2,arg1,arg2,arg3)
                elseif data.skill == 3 then
                    
                    local arg1 = tostring(self:PareNum(data.damageCoefficient *100)).."%"
                    local arg2 = tostring(self:PareNum(data.reviveRatio * 100)).."%"
                    desc = string.format(i18NStr.ACT_CL_SKILL_DESC_3,arg1,arg2)
                end

                if LocalizationUtil.GetLanguage() == LanguageType.English then
                    ele.desc.fontSize = 26
                else
                    ele.desc.fontSize = 30
                end

                ele.desc.text = desc
            else
                v:SetActive(false)
            end
        end


        

    end
    self:RefreshRoleInfo()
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

function M:RefreshRoleInfo()

    local uiElemsBinder = self.uiElemsBinder
    local role_data = self.challengeModel:GetMainPageData()

    if role_data.level >= 50 then
        uiElemsBinder.lvProgress.fillAmount = 1
        uiElemsBinder.roleExp.text = i18NStr.ACT_ROLE_FULL_LV  
    else
        local bef = role_data.levelUpHasExp
        local aft =  role_data.levelUpNeedExp
        local val = bef / aft
        uiElemsBinder.lvProgress.fillAmount = val
        uiElemsBinder.roleExp.text = string.format("<color=#ff7f72>%s</color> / %s",bef,aft)   
    end
    uiElemsBinder.roleLv.text = role_data.level
    uiElemsBinder.arenaLv.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeArena","blazingsoul_text_"..role_data.duelPhase)
    uiElemsBinder.gloryLv.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeArena","blazingsoul_text_"..role_data.gloryPhase)

    local is_open = self.ParentView:IsGloryOpen()
    uiElemsBinder.gloryLv.gameObject:SetActive(is_open)
    uiElemsBinder.gloryNotOpen.gameObject:SetActive(not is_open)
end

function M:OnClickClose()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animRoot:Play("ActivityChallengeTalentPanel_Close")
    self.timerTable:Append(function()
        self:Close()
    end,0.8,1)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.hpName.text = i18NStr.ACT_CL_HP
    uiElemsBinder.attackName.text = i18NStr.ACT_CL_ATTACK
    uiElemsBinder.defName.text = i18NStr.ACT_CL_DEFENSE
    uiElemsBinder.critName.text = i18NStr.ACT_CL_CRI
    uiElemsBinder.roleTitle.text = i18NStr.ACT_CL_ROLE_INFO
    uiElemsBinder.skillTxt.text = i18NStr.ACT_CL_SKILL
    uiElemsBinder.arenaTxt.text = i18NStr.ACT_CL_STAGE_1
    uiElemsBinder.gloryTxt.text = i18NStr.ACT_CL_STAGE_2
    uiElemsBinder.roleName.text = i18NStr.role_name_20003
    uiElemsBinder.gloryNotOpen.text = i18NStr.ACT_ARENA_NOT_OPEN
end

return M
