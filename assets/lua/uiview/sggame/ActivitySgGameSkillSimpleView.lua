--[[
    %@des
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivitySgGameSkillSimpleViewBinder
---@field tipsText UnityEngine.Component
---@field roleNameTxt UnityEngine.Component
---@field playerNameText UnityEngine.Component
---@field rankListView UnityEngine.Component
---@field closeButton ButtonAnimation
---@field avatarImg UnityEngine.Component
---@field frameRTran UnityEngine.Component
---@field scoreText UnityEngine.Component
---@field animRoot UnityEngine.Animator
---@field mask UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ActivitySgGameSkillSimpleViewBinder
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

end

function M:OnShow()
    self.BuffRateInfoMap = self.SgProwlerModel:GetBuffRateInfoMap()
    self.buffIds = {}
    for buffId,rate in pairs(self.BuffRateInfoMap) do
        table.insert(self.buffIds,buffId)
    end
    local sortBuffList = self:SortShopList(self.buffIds or {})
    self.skillItemList:UpdateListData(sortBuffList)
end

function M:SortShopList(shopList)
    table.sort(shopList,function(a, b)
        return a < b
    end)
    return shopList
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder

end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local buffId = data
    local rate = self.BuffRateInfoMap[buffId]
    elemsBinder.skillIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SgGameComm", "icon_entries_" .. buffId)
    elemsBinder.skillIcon:SetNativeSize()
    elemsBinder.skillNameText.text = i18NStr["sg_activity_grab_buff_name_" .. buffId]
    elemsBinder.skillDesText.text = i18NStr["sg_activity_grab_buff_desc_" .. buffId]
    local colorStr = rate > 0 and "<color=#DB1C72>%s</color>" or "<color=#2B89AA>%s</color>"
    elemsBinder.skillRateText.text = string.format(i18NStr.sg_activity_grab_text_rate .. colorStr,rate) .. "%"

    local isLock = self.SgProwlerModel:GetBuffLockState(buffId)
    local buffUseNum = self.SgProwlerModel:GetBuffUseNum(buffId)
    if isLock then
        local lockStr = self.SgProwlerModel:GetBuffLockI18(buffId)
        elemsBinder.skillLockText.text = lockStr
        elemsBinder.selectFlag:SetActive(true)
    else
        if buffUseNum <= 0 then
            elemsBinder.selectFlag:SetActive(true)
            elemsBinder.skillLockText.text = i18NStr.sg_activity_grab_illustrated_text_unchoose
        else
            elemsBinder.selectFlag:SetActive(false)
        end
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
