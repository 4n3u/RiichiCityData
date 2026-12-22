--[[
    %@des
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()

end

--------------------------------------------------------------------
function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.info_list = {}
    self.node_list = {}
    for k, go in pairs(uiElemsBinder.info_list or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.info_list,ele)
    end

    for k, go in pairs(uiElemsBinder.pg_list or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.node_list,ele)
    end
end


function M:OnShow()
    self:OnGuideTriggerEnd()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.root, self.OnClickRoot)
    Event.AddSelfListener(self,InternalEvt.on_guide_start,self.OnGuideTriggerEnd)
    Event.AddSelfListener(self, InternalEvt.on_guide_trigger_end, self.OnGuideTriggerEnd)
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


function M:OnGuideTriggerEnd()
    local stage = self.guideModel:GetGuideStage()
    local root_select = self.guideModel:GetGuideSelect()
    local sub_select = self.guideModel:GetGuideSubSelect()
    local is_re_view = self.guideModel:GetIsReview()
    local nodeId = self.guideModel:GetNodeId()

    local indx = 1
    if nodeId >= 6 then
        indx = 1
    end

    if nodeId >= 10 then
        indx = 2
    end

    if nodeId >= 11 then
        indx = 3
    end

    if nodeId >= 12 then
        indx = 4
    end

    if nodeId >= 14 then
        indx = 5
    end

    for k,ele in pairs(self.node_list or {}) do
        if k == indx then
            ele.select:SetActive(true)
        else
            ele.select:SetActive(false)
        end
    end

    for k,ele in pairs(self.info_list or {}) do
        if k == indx then
            ele.select:SetActive(true)
            ele.pgName.color = Color.New(255 / 255,240 / 255,137 / 255,1)
        else
            ele.select:SetActive(false)
            ele.pgName.color = Color.New(87 / 255,170 / 255,215 / 255,1)
        end
    end

end

function M:OnClickRoot()
    local uiElemsBinder = self.uiElemsBinder
    local view = UIHelper.FindView(UIViewDef.GuideGame)
    if view then
        if view:IsActiveStyle(8) then
            return
        end
    end
    local is_active = uiElemsBinder.infoBg.activeSelf
    uiElemsBinder.infoBg:SetActive(not is_active)
    if is_active == false then
        CommonHelper.GameFlowLog("guide_welcome_tutorial2_progress")
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)

    local names = {
        [1] = i18NStr.GUIDE2026_TUTORIAL_TABLE_CH1,
        [2] = i18NStr.GUIDE2026_TUTORIAL_TABLE_CH2,
        [3] = i18NStr.GUIDE2026_TUTORIAL_TABLE_CH3,
        [4] = i18NStr.GUIDE2026_TUTORIAL_TABLE_CH4,
        [5] = i18NStr.GUIDE2026_TUTORIAL_TABLE_CH5
    }
    for k, ele in pairs(self.info_list or {}) do
        ele.pgName.text = names[k]
    end
end


function M:SetShow(flag)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.root:SetActive(flag)
end

return M
