--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivitySgGameSkillViewBinder
---@field homeButton UnityEngine.GameObject
---@field ruleButton UnityEngine.GameObject
---@field backButton UnityEngine.GameObject
---@field radomBtn UnityEngine.GameObject
---@field sureBtn UnityEngine.GameObject
---@field skillItem UnityEngine.GameObject
---@field content UnityEngine.RectTransform
---@field curAllScoreRateText UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type ActivitySgGameSkillViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type SgProwlerModel
    self.SgProwlerModel = GameModules.ModelMgr:GetModel(EModelType.SgProwlerModel)

    local uiElemsBinder = self.uiElemsBinder
    self.skillItemList = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.skillItem, self.OnInitItem, self.OnUpdateItem, self)

    self.selectBuffIdMap = {}
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self:OnRefershView()
end

function M:OnRefershView()
    --local gameData = self.sgProwlerModel:GetGameData()
    self.BuffRateInfoMap = self.SgProwlerModel:GetBuffRateInfoMap()
    local buffIds = {}
    for buffId,rate in pairs(self.BuffRateInfoMap) do
        local isLock = self.SgProwlerModel:GetBuffLockState(buffId)
        if not isLock then
            table.insert(buffIds,buffId)
        end
    end
    self.allBuffIds = buffIds
    self:RadomRefershSkill()
    self:RefershButtonShow()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome)
    UITools.AddSelfClickHandle(self,uiElemsBinder.helpBtn,self.OnClickHelp)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.radomBtn,self.OnClickRadomBtn)
    UITools.AddSelfButtonClick(self,uiElemsBinder.startBtn,self.OnClickStart)


end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RadomRefershSkill()
    -- 假设长度m为10，随机取出个数为n=9
    local buffTable = TableUtil.DeepCopy(self.allBuffIds)
    local count = 9
    local length = #buffTable
    local radomBuffIdList = {}
    for i = 1, count do -- table中前3个元素就是要取出的三个元素
        local ri = math.random(i, length)
        table.insert(radomBuffIdList,buffTable[ri])
        local tmp = buffTable[i]
        buffTable[i] = buffTable[ri]
        buffTable[ri] = tmp
    end
    self.curRadomSkillList = radomBuffIdList
    self.skillItemList:UpdateListData(self.curRadomSkillList)
end

function M:RefershButtonShow()
    local curRateValue = 100
    local buffNum = 0
    for buffId,v in pairs(self.selectBuffIdMap) do
        local rate = self.BuffRateInfoMap[buffId]
        curRateValue = curRateValue + rate
        buffNum = buffNum + 1
    end
    local curRateValueStr = curRateValue .."%"
    local colorStr = curRateValue >= 100 and "<color=#C8ED36>%s</color>" or "<color=#DB1C72>%s</color>"
    self.uiElemsBinder.curAllScoreRateText.text = string.format(i18NStr.sg_activity_grab_text_rate_count .. colorStr,curRateValueStr)
    if buffNum >= 0 then
        self.uiElemsBinder.startBtn:SetState(EnumDefine.ButtonState.Normal)
    else
        self.uiElemsBinder.startBtn:SetState(EnumDefine.ButtonState.Gray)
    end
end

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.skillItemClick, self.OnClickSkillItemClick, item_info)
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local buffId = data
    local rate = self.BuffRateInfoMap[buffId].."%"
    elemsBinder.skillIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SgGameComm", "icon_entries_" .. buffId)
    elemsBinder.skillIcon:SetNativeSize()
    elemsBinder.skillNameText.text = i18NStr["sg_activity_grab_buff_name_" .. buffId]
    elemsBinder.skillDesText.text = i18NStr["sg_activity_grab_buff_desc_" .. buffId]
    local colorStr = self.BuffRateInfoMap[buffId] > 0 and "<color=#DB1C72>%s</color>" or "<color=#2B89AA>%s</color>"
    elemsBinder.skillRateText.text = string.format(i18NStr.sg_activity_grab_text_rate .. colorStr,rate)

    elemsBinder.selectFlag:SetActive(self.selectBuffIdMap[buffId])
end

function M:OnClickSkillItemClick(go,item_info)
    local buffId = item_info.data
    local buffNum = 0
    for i,v in pairs(self.selectBuffIdMap) do
        buffNum = buffNum + 1
    end

    if self.selectBuffIdMap[buffId] then
        self.selectBuffIdMap[buffId] = nil
        CommonHelper.GameFlowLog("activity_sg_game_bp_btn_entry_rev_select",buffId)
    else
        if buffNum >= 4 then
            CommonHelper.ShowTips(i18NStr.sg_activity_grab_tips_buff_choose_max)
            return
        else
            self.selectBuffIdMap[buffId] = true
            CommonHelper.GameFlowLog("activity_sg_game_bp_btn_entry_select",buffId)
        end
    end
    self.skillItemList:ReloadDatas()
    self:RefershButtonShow()
end

function M:OnClickHome()
    self.SgProwlerModel:ComeHome()
end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.ActivitySgGuide,3)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("ActivitySgGameSkillPanel_Close")
    self:DelayClose(0.5)
end

function M:OnClickRadomBtn()
    if self.isRadomCD then
        CommonHelper.ShowTips(i18NStr.activity_2_5anniv_tip_002)
        return
    else
        self.isRadomCD = true
        self.uiElemsBinder.mask.gameObject:SetActive(true)
        self.uiElemsBinder.mask.fillAmount = 1
        self.maskFillAmount = 1
        self.timerTable:Append(function()
            self.maskFillAmount = self.maskFillAmount - 0.0167
            self.uiElemsBinder.mask.fillAmount = self.maskFillAmount
            if self.maskFillAmount <= 0 then
                self.isRadomCD = false
                self.uiElemsBinder.mask.fillAmount = 0
                self.uiElemsBinder.mask.gameObject:SetActive(false)
                self.timerTable:Clear()
                return
            end
        end,0.05,-1)
    end

    self.selectBuffIdMap = {}
    self:RadomRefershSkill()
    self:RefershButtonShow()
end

function M:OnClickStart()
    CommonHelper.GameFlowLog("activity_sg_game_bp_btn_start_click")
    --进入游戏
    local buffNum = 0
    local buffIds = {}
    for buffId,v in pairs(self.selectBuffIdMap) do
        buffNum = buffNum + 1
        table.insert(buffIds,buffId)
    end
    --[[if buffNum < 1 then
        CommonHelper.ShowTips(i18NStr.sg_activity_grab_tips_buff_choose)
        return
    end]]
    self.SgProwlerModel:SetBuffIds(buffIds)
    UIHelper.ShowView(UIViewDef.SgGameMain)
    self:Close()
end

function M:OnClose()
    self.isRadomCD = false
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
