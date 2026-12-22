local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type OVModel
    self.ovModel = GameModules.ModelMgr:GetModel(EModelType.OVModel)

    self.storyItemsElemsBinder = {}
    for i, v in ipairs(self.uiElemsBinder.storyItems) do
        self.storyItemsElemsBinder[i] = CommonHelper.GetUIElemBinder(v)
    end

    self.data = nil
end

function M:OnShow(data)
    self.ovModel:ovStory()
    CommonHelper.GameFlowLog("activity_ov_home_btn_story_click")
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.mask, self.OnClickClose)

    for i, v in ipairs(self.storyItemsElemsBinder) do
        UITools.AddSelfClickHandleSafe(self, v.playButton, self.OnPlayButtonClick, i)
    end

    Event.AddSelfListener(self, NetEvt.ovStory, self.OnOVStory)
end

function M:OnClickClose()
    self:Close()
end

function M:OnPlayButtonClick(go, index)
    local data = self.data[index]
    if data.status == 0 then
        return
    end
    self.ovModel:PlayStory(index, data.status == 1)
end

function M:OnOVStory(data)
    self.data = data
    for i, v in ipairs(self.storyItemsElemsBinder) do
        local storyData = data[i]
        v.lock:SetActive(storyData.status == 0)
    end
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

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M