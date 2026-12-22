--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/6/8 10:26:33
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local per_show_time = 3.5
function M:ctor()

end

function M:OnInit(viewGo)
    self.achievementModel =  GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.timerTable = nil
    self.count_down_timer = nil
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    local ach_data = self.achievementModel:PopNextAchData() 
    if ach_data then
        self:PlayNoticeOneByOne(ach_data)
    else
        self:OnClickClose()
    end
    SoundManager.Play(EnumDefine.SoundName.AchPop, SoundType.UI,false)
end

function M:PlayNoticeOneByOne(ach_data)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animator:Update(0)
    uiElemsBinder.achName.text ='"'..i18NStr["ACHIEVE_NAME_"..ach_data.achieveId]..'"'
    uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAchievementIcon(ach_data.achieveId)
    uiElemsBinder.other:SetActive(ach_data.otherNum > 0)
    local color_num = string.format("<color=#ffd200>%s</color>",ach_data.otherNum)
    uiElemsBinder.otherTxt.text = string.format(i18NStr.ACHIEVE_TIP_GET_02,color_num) 
    uiElemsBinder.animRoot:SetActive(true)
    self.timerTable:Append(function()
        local new_ach_data = self.achievementModel:PopNextAchData()
        if new_ach_data then
            uiElemsBinder.animRoot:SetActive(false)
            self:PlayNoticeOneByOne(new_ach_data)
        else
            self:OnClickClose()
        end
    end,per_show_time,1)
end

--订阅事件
function M:OnInitEvent()

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnClickClose()
    self:Close()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.getTxt.text = i18NStr.ACHIEVE_TIP_GET_01
end

return M
