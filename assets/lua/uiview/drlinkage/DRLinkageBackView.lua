--[[
    %@des
]]
local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DRLinkageBackViewBinder
---@field mask UnityEngine.GameObject
---@field listView UnityEngine.UI.ListView

function M:OnBindVariable()
    ---@type DRLinkageBackViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type DRLinkageModel
    self.DRLinkageModel = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)

    self.listView = UIListView.new(self.uiElemsBinder.listView, self.OnInitItem, self.OnUpdateItem, self)
end

function M:OnShow()
    self.DRLinkageModel:drStoryList()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.drStoryList, self.OndrStoryList)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OndrStoryList()
    local drStoryListDatas = self.DRLinkageModel:GetDrStoryList()
    for i,v in pairs(drStoryListDatas) do
        v.index = i
    end
    self.listView:UpdateListData(drStoryListDatas)
end


function M:OnInitItem(itemGo, data)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.backBtn, self.OnClickBackBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.lockedGo, self.OnClickLockedGo, item_info)
    return item_info
end

---@param data drStoryItem
function M:OnUpdateItem(item_info, data, data_idx)
    ---@type TaskProgress
    local taskData = data
    local elemsBinder = item_info.elemsBinder
    if data.unlock then
        elemsBinder.lockedGo:SetActive(false)
        elemsBinder.backBtn:SetActive(true)
        elemsBinder.itemName.text = i18NStr["DR_ACTIVITY_STORY"..data_idx]
    else
        elemsBinder.lockedGo:SetActive(true)
        elemsBinder.backBtn:SetActive(false)
        elemsBinder.itemName.text = "? ? ?"
    end
    LocalizationUtil.UpdateUILanguage(elemsBinder)
end

function M:OnClickBackBtn(go,item_info)
    ---@type drStoryItem
    local data = item_info.data
    local storyName = self.DRLinkageModel:GetStroyNameById(data.id)
    if storyName then
        CommonHelper.PlayStoryByFileName(storyName,function()
            --4.重新打开界面
            --self.uiElemsBinder.animator:Play("打开动效", 0, 0)
        end,true)
    end
end

function M:OnClickLockedGo(go,item_info)
    ---@type drStoryItem
    local data = item_info.data
    CommonHelper.ShowTips(i18NStr["DR_ACTIVITY_UNLOCK_TOAST_STORY"..data.index])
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
