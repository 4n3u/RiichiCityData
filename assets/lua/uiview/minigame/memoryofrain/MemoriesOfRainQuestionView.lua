--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/01/02 10:48:42
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.moGameModel = GameModules.ModelMgr:GetModel(EModelType.MOGameModel)
    self.data = nil
    self.call_back = nil
    self.trigger_call = false
end

function M:OnShow(activityId,data,call_back)
    self.activityId = activityId
    self.call_back = call_back
    self:InitDisplay(data)
end

function M:OnRefresh(activityId,data)
    self.activityId = activityId
    self:InitDisplay(data)
end

function M:InitDisplay(data)
    self.data = data
    local uiElemsBinder = self.uiElemsBinder
    local event_config = Configuration.mo_game_config
    local target_cfg = event_config.Ask[self.data.eventId]
    local eff_cfg = event_config.Effect

    if data.hasNext then
        if target_cfg.optionA then
            uiElemsBinder.optionAName.text = i18NStr[target_cfg.optionA]
            uiElemsBinder.optionsA:SetActive(true)
        else
            uiElemsBinder.optionsA:SetActive(false)
        end

        if target_cfg.optionB then
            uiElemsBinder.optionBName.text = i18NStr[target_cfg.optionB]
            uiElemsBinder.optionsB:SetActive(true)
        else
            uiElemsBinder.optionsB:SetActive(false)
        end
        
        if target_cfg.question then
            uiElemsBinder.askContent.text = i18NStr[target_cfg.question]
        end
        uiElemsBinder.askNode:SetActive(true)
        uiElemsBinder.resNode:SetActive(false)
        uiElemsBinder.labelATag:SetActive(false)
        uiElemsBinder.labelBTag:SetActive(false)
        if target_cfg.emoji then
            uiElemsBinder.askIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MemoriesOfRainQuestion",target_cfg.emoji)
        end
    else
        --奖励显示
        local awardList = data.awardList[1]
        if awardList then
            if awardList.effectId and awardList.effectId ~= 0 then
                uiElemsBinder.effectNode:SetActive(true)
                local ele = CommonHelper.GetUIElemBinder(uiElemsBinder.effectNode)
                ele.cost.text = i18NStr[eff_cfg[awardList.effectId]]
            else
                uiElemsBinder.effectNode:SetActive(false)
            end
            local award = awardList.award[1]
            if award then
                local id = award.itemId
                local cfg = Configuration.item_config[id]
                if cfg then
                    local ele = CommonHelper.GetUIElemBinder(uiElemsBinder.getItem) 
                    if ele then
                        ele.cost.text = "+"..award.count
                        ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg.icon)
                    end
                end
                uiElemsBinder.getItem:SetActive(true)
            else
                uiElemsBinder.getItem:SetActive(false)
            end
        end
        local fm = i18NStr[target_cfg.format]
        local ct = i18NStr[target_cfg.question]
        local res = string.format(fm,ct)
        uiElemsBinder.getContent.text = res
        uiElemsBinder.askNode:SetActive(false)
        uiElemsBinder.resNode:SetActive(true)
        if target_cfg.emoji then
            uiElemsBinder.getIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MemoriesOfRainQuestion",target_cfg.emoji)
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.optionsA, self.OnClickOptionA)
    UITools.AddSelfClickHandle(self, uiElemsBinder.optionsB, self.OnClickOptionB)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leaveBtn, self.OnClickLeave)
    Event.AddSelfListener(self, InternalEvt.rainMemGameEventSelect, self.OnRainMemGameEventSelect)
    Event.AddSelfListener(self, InternalEvt.rainMemGameDoneGrid,self.OnRainMemGameDoneGrid)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.call_back and self.trigger_call then
        self.call_back() 
    end
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickOptionA()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    local data = self.data
    if data == nil then
        return  
    end
    local event_id = data.optionList[1]
    if event_id then
        self.moGameModel:rainMemGameEventSelect(self.activityId,event_id)
    end
end

function M:OnClickOptionB()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    local data = self.data
    if data == nil then
        return  
    end
    local event_id = data.optionList[2]
    if event_id then
        self.moGameModel:rainMemGameEventSelect(self.activityId,event_id)
    end
end

function M:OnClickLeave()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    self.moGameModel:rainMemGameDoneGrid(self.activityId)
end

function M:OnRainMemGameEventSelect(data,req_data)
    if data then
        self:InitDisplay(data)
    end
end

function M:OnRainMemGameDoneGrid()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    self.trigger_call = true
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.act_mor_sugoroku_e7
    uiElemsBinder.labelA.text = "上次选择"
    uiElemsBinder.lableB.text = "上次选择"
    uiElemsBinder.leaveTxt.text = i18NStr.COMMON_NAME_OK
end

return M
