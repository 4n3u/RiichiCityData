--[[
    %@des
]]
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class GHLycorisActCenterViewBinder
---@field goButton UnityEngine.GameObject
---@field roleTrans UnityEngine.RectTransform
---@field activityTimeText UnityEngine.UI.Text
---@field logo UnityEngine.UI.Image
---@field btnImg UnityEngine.UI.Image
---@field text2 UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type GHLycorisActCenterViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

local itemsMap = {10007,13023,15166}

function M:OnShow()
    local radomRoleIndex = math.random(1,5)
    self.uiElemsBinder.roleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("GHLycorisActCenter", "center_role_"..radomRoleIndex)
    self.uiElemsBinder.roleImg:SetNativeSize()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goButton, self.OnClickJoinBtn)
    for index,itemGo in pairs(uiElemsBinder.itemList) do
        UITools.AddSelfClickHandle(self, itemGo, self.OnClickItemGo,index)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end


function M:OnClickJoinBtn()
    local isActEnd = self.activityModel:CheckIsActivityEnd(EnumDefine.ActivityType.GHLycoris,2,true,true)
    if isActEnd then
        return
    end
    UIHelper.ShowView(UIViewDef.GHLycorisMain)
end

function M:OnClickItemGo(go,index)
    if index == 2 then
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, itemsMap[index], go.transform.position)
    else
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = itemsMap[index], num = 1}, go.transform.position)
    end
end

function M:OnClickClose()
    self:Close()
end


--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_gh_time)
end

return M
