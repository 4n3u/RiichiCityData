local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
end

function M:OnShow(activity_data)
    self.activity_data = activity_data
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.joinBtn, self.OnClickJoinBtn)
    for index,itemGo in pairs(uiElemsBinder.itemList) do
        UITools.AddSelfClickHandle(self, itemGo, self.OnClickItemGo,index)
    end
end

function M:OnClickJoinBtn()
    UIHelper.ShowView(UIViewDef.ActivityFuriousSprint, self.activity_data)
end

function M:OnClickItemGo(go,index)
    local itemIdMap = {10007,14177,10902}
    local itemId = itemIdMap[index]
    if itemId then
        if index == 3 then
            UIHelper.ShowView(UIViewDef.TitleTipsPanel, itemId, go.transform.position)
        else
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = itemId, num = 1}, go.transform.position)
        end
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
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)

    uiElemsBinder.timeDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.act_speed_time_rerun)
end

return M
