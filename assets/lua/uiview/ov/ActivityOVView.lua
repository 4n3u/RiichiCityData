local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local AwardsConfig = {
    {
        category = EnumDefine.Category.Item,
        itemId = 10007,
    },
    {
        category = EnumDefine.Category.Item,
        itemId = 13057,
    },
    {
        category = EnumDefine.Category.Title,
        itemId = 10913,
    },
}

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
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
    UIHelper.ShowView(UIViewDef.OVActivityMain)
    CommonHelper.GameFlowLog("activity_ov_activity_click")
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

    self.uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_ov_time)
end

return M