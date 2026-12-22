--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/21 14:31:59
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

local ColorNormal = Color.New(1,1,1,1)
local ColorLocked = Color.New(133/255,133/255,133/255,1)

local chapter_names = {
    
    [1] = "ai_study_academy_exercise_module1",
    [2] = "ai_study_academy_exercise_module2",
    [3] = "ai_study_academy_exercise_module3",
    [4] = "ai_study_academy_exercise_module4",
    [5] = "ai_study_academy_exercise_module5",
    [6] = "ai_study_academy_exercise_module6",
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.itemBinders = {}
    for idx,go in pairs(uiElemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.itemBinders,ele)
    end
    self.timerTable = nil
    self.call_back = nil
    self.data = nil
    self.unlockeds = {}
end

function M:OnShow(call_back)
    self.call_back = call_back
    self.mahjongStudyModel:getMjPracticeUser()
    SoundManager.PlayWithPath("mahjongstudy", "ts_res", SoundType.UI)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    Event.AddSelfListener(self,NetEvt.getMjPracticeUser,self.OnGetMjPracticeUser)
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
    Event.Brocast(InternalEvt.mahjong_check_end, true)
    Event.Brocast(InternalEvt.check_dora_jump,true,1,self.unlockeds)
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickOk()
    self:Close()
end

function M:OnGetMjPracticeUser(data,req_data)
    local uiElemsBinder  = self.uiElemsBinder
    local chapter_name = chapter_names[data.moduleID]
    local state_str = string.format(i18NStr.ai_study_academy_test_result_1,i18NStr[chapter_name])
    local pglist = data.moduleProgressList
    self.unlockeds = {}
    for idx,ele in pairs(self.itemBinders or {}) do
        local chapter_data = pglist[idx]
        local color = chapter_data.unlock and ColorNormal or ColorLocked
        ele.icon.color = color
        ele.locked:SetActive(not chapter_data.unlock)

        if chapter_data.unlock and idx ~= 1 then
            table.insert(self.unlockeds,idx)
        end
        ele.progressTxt.text = string.format("%s/%s",chapter_data.points,chapter_data.maxPoints)
        ele.fIll.fillAmount = chapter_data.points / chapter_data.maxPoints
    end
    uiElemsBinder.msgContent.text = state_str
end

function M:UpdateLanguage()
    local uiElemsBinder  = self.uiElemsBinder
    uiElemsBinder.infoName1.text = i18NStr.ai_study_academy_exercise_basic
    uiElemsBinder.infoName2.text = i18NStr.ai_study_academy_exercise_hard
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_OK
    uiElemsBinder.msgTitle.text = i18NStr.ai_study_academy_test_result_2
    for idx,ele in pairs(self.itemBinders or {}) do
        ele.name.text = i18NStr[chapter_names[idx]]
        ele.lockedTxt.text = i18NStr.NEW_PLAYER_PACK_BUTTON_2
    end
end

return M
