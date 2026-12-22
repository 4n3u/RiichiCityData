--[[
    %@des
]]
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

local notGetButtleStrMap = {
    [1] = "DR_ACTIVITY_BULLET_NOTGET_10064_10065",
    [2] = "DR_ACTIVITY_BULLET_NOTGET_10064_10065",
    [3] = "DR_ACTIVITY_BULLET_NOTGET_10066",
    [4] = "DR_ACTIVITY_BULLET_NOTGET_10067",
    [5] = "DR_ACTIVITY_BULLET_NOTGET_10068",
    [6] = "DR_ACTIVITY_BULLET_NOTGET_10069",
}

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DRLinkageButtleBagViewBinder
---@field mask UnityEngine.GameObject
---@field noneGetFlag UnityEngine.GameObject
---@field buttleName UnityEngine.UI.Text
---@field buttleDes UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type DRLinkageButtleBagViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)


    ---@type DRLinkageModel
    self.DRLinkageModel = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.selectIdx = 1
    self.tab_comp = MultiToggleComp.new(self.uiElemsBinder.tabList, self.selectIdx, nil, self.OnTabChange, self)

    self.tabBinderList = {}
    for i,go in pairs(self.uiElemsBinder.tabList) do
        local binder = CommonHelper.GetUIElemBinder(go)
        table.insert(self.tabBinderList,binder)
    end
    self.call_back = nil
end

function M:OnShow(chapterId,call_back)
    self.selectIdx = chapterId or 1
    self.call_back = call_back
    self.tab_comp:SetSelect(self.selectIdx)
    self:OnRefershView()
end

function M:OnRefershView()
    self:RefershTabState()
    local isHave = self.DRLinkageModel:IsBulletLockedByChapterId(self.selectIdx)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.noneGetFlag:SetActive(not isHave)
    uiElemsBinder.buttleShow:SetActive(isHave)
    if isHave then
        local buttleId = self.DRLinkageModel:GetBulletItemId(self.selectIdx)
        uiElemsBinder.buttleName.text = i18NStr["item_name_"..buttleId]
        uiElemsBinder.buttleDes.text = i18NStr["DR_ACTIVITY_BULLET_GET_"..buttleId]
        for i,go in pairs(uiElemsBinder.buttleIconList) do
            go:SetActive(i == self.selectIdx)
        end
    else
        uiElemsBinder.buttleName.text = "? ? ?"
        uiElemsBinder.buttleDes.text = i18NStr[notGetButtleStrMap[self.selectIdx]]
    end
end



function M:RefershTabState()
    for chapterId,tabBinder in pairs(self.tabBinderList) do
        local isHave = self.DRLinkageModel:IsBulletLockedByChapterId(chapterId)
        if chapterId == self.selectIdx then
            tabBinder.normalLocked:SetActive(false)
            tabBinder.normalNotLocked:SetActive(false)
            tabBinder.notLock:SetActive(not isHave)
            tabBinder.notLocked:SetActive(isHave)
        else
            tabBinder.notLock:SetActive(false)
            tabBinder.notLocked:SetActive(false)
            tabBinder.normalLocked:SetActive(not isHave)
            tabBinder.normalNotLocked:SetActive(isHave)
        end
    end
end


function M:OnTabChange(idx)
    if not self.uiElemsBinder then
        return
    end
    self.selectIdx = idx
    self:OnRefershView()
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    if self.call_back then
        self.call_back()
    end
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
