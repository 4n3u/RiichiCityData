local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local AwardsConfig = {
    {
        category = EnumDefine.Category.Title,
        itemId = 13021,
    },
    {
        category = EnumDefine.Category.Item,
        itemId = 30117,
    },
    {
        category = EnumDefine.Category.Item,
        itemId = 32003,
    },
}

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(data)
    CommonHelper.GameFlowLog("activity_chill_mahjong_activity_display")
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.goButton, self.OnGoButtonClick)

    for i, v in ipairs(self.uiElemsBinder.items) do
        UITools.AddSelfClickHandleSafe(self, v, self.OnItemClick, AwardsConfig[i])
    end
end

function M:OnGoButtonClick()
    UIHelper.ShowView(UIViewDef.YouYouMahjongMain)
    CommonHelper.GameFlowLog("activity_chill_mahjong_activity_click")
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

    self.uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.CHILL_MAHJONG_TIME)
end

return M