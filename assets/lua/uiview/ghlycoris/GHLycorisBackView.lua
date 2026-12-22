--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class GHLycorisBackViewBinder
---@field mask UnityEngine.GameObject
---@field closeButton UnityEngine.GameObject
---@field listView UnityEngine.Component

function M:OnBindVariable()
    ---@type GHLycorisBackViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type GHLycorisModel
    self.GHLycorisModel = GameModules.ModelMgr:GetModel(EModelType.GHLycorisModel)
end

function M:OnShow()
    self:RefershView()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeButton, self.OnClickClose)

    for i,v in pairs(self.uiElemsBinder.itemList) do
        local binder = CommonHelper.GetUIElemBinder(v)
        UITools.AddSelfClickHandle(self, binder.backBtn, self.OnClickBackBtn,i)
        UITools.AddSelfClickHandle(self, binder.lockedGo, self.OnClickLockedGo,i)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:RefershView()
    local mainInfo = self.GHLycorisModel:GetMainInfo()
    local storyListDatas = mainInfo.levelList
    for i,v in pairs(self.uiElemsBinder.itemList) do
        local elemsBinder = CommonHelper.GetUIElemBinder(v)
        local data = storyListDatas[i]
        if data.status == 1 then
            elemsBinder.lockedGo:SetActive(false)
            elemsBinder.backBtn:SetActive(true)
            local nameKey = self:GetStoryName(data.id)
            elemsBinder.itemName.text = i18NStr[nameKey]
        else
            elemsBinder.lockedGo:SetActive(true)
            elemsBinder.backBtn:SetActive(false)
            local nameKey = self:GetUnLockStoryName(data.id)
            elemsBinder.itemName.text = ""
            elemsBinder.unlockedText.text = i18NStr[nameKey]
        end
    end
end

function M:GetStoryName(index)
    local storyName
    if index == 1 then
        storyName = "story_801501_title"
    elseif index == 2 then
        storyName = "story_801502_title"
    end
    return storyName
end

function M:GetUnLockStoryName(index)
    local storyUnLockName
    if index == 1 then
        storyUnLockName = ""
    elseif index == 2 then
        storyUnLockName = "GH_ACTIVITY_UNLOCK_STORY2"
    end
    return storyUnLockName
end

function M:OnClickBackBtn(go,index)
    local mainInfo = self.GHLycorisModel:GetMainInfo()
    local storyListDatas = mainInfo.levelList
    local data = storyListDatas[index]
    local storyName = self.GHLycorisModel:GetStroyNameById(data.id)
    if storyName then
        CommonHelper.PlayStoryByFileName(storyName,function()
            --4.重新打开界面
            --self.uiElemsBinder.animator:Play("打开动效", 0, 0)
        end,true)
    end
end

function M:OnClickLockedGo(go,index)
    CommonHelper.ShowTips(i18NStr["GH_ACTIVITY_UNLOCK_STORY"..index])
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