local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local AwardsConfig = {
    {
        category = EnumDefine.Category.Title,
        itemId = 10912,
    },
    {
        category = EnumDefine.Category.Item,
        itemId = 13052,
    },
    {
        category = EnumDefine.Category.Item,
        itemId = 15129,
    },
}

function M:ctor()
end

function M:OnInit(viewGo)
    -- self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(data)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.goButton, self.OnGoButtonClick)

    for i, v in ipairs(self.uiElemsBinder.items) do
        UITools.AddSelfClickHandleSafe(self, v, self.OnItemClick, AwardsConfig[i])
    end
end

function M:OnGoButtonClick()
    UIHelper.ShowView(UIViewDef.AK2PActivityMain)
    CommonHelper.GameFlowLog("activity_ak_event_click")
end

function M:OnItemClick(go, data)
    CommonHelper.ShowItemTips(go, data.itemId, data.category)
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

    self.uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_ak_main_time)
end

return M