--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local lightColor = Color.New(59, 228, 230, 1)
local greyColor = Color.New(1,1, 1, 1)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class BartendingBackViewBinder
---@field mask UnityEngine.GameObject
---@field closeButton UnityEngine.GameObject
---@field item UnityEngine.GameObject
---@field animator UnityEngine.Animator
---@field content UnityEngine.RectTransform
---@field imageStory UnityEngine.UI.Image

function M:OnBindVariable()
    ---@type BartendingBackViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type BartendingModel
    self.BartendingModel = GameModules.ModelMgr:GetModel(EModelType.BartendingModel)

    self.item_listView = SimpleListView.new(self.uiElemsBinder.content,self.uiElemsBinder.item, self.OnInitItem, self.OnUpdateItem, self)
end

function M:OnShow()
    self.BartendingModel:bunnyGirlUserStories()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeButton, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.bunnyGirlUserStories, self.OnBunnyGirlUserStories)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnBunnyGirlUserStories()
    self:RefershView()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:RefershView()
    local bunnyGirlWineDatas = self.BartendingModel:GetBunnyGirlUserStories()
    self.item_listView:UpdateListData(bunnyGirlWineDatas)
end

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.backBtn, self.OnClickBackBtn,item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.lockedGo, self.OnClickLockedGo,item_info)
end

---@param itemData BunnyGirlWineData
function M:OnUpdateItem(item_info, itemData, data_idx)
    local elemsBinder = item_info.elemsBinder
    ---@type BunnyGirlWineData
    local data = itemData
    elemsBinder.watchText.text = i18NStr.activity_bunny_btn_013
    elemsBinder.unlockedText.text = i18NStr.ACT_SWEET_REVIEW_LOCK
    local itemNameStr = string.format("story_%s_title",data.storyId)
    elemsBinder.itemName.text = i18NStr[itemNameStr]
    if data.isUnlock then
        elemsBinder.bg2.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingBack", "center_item_1_dian")
        elemsBinder.lockedGo:SetActive(false)
        elemsBinder.backBtn:SetActive(true)
        elemsBinder.color = lightColor
    else
        elemsBinder.bg2.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingBack", "center_item_4_dian")
        elemsBinder.lockedGo:SetActive(true)
        elemsBinder.backBtn:SetActive(false)
        elemsBinder.color = greyColor
    end
end

function M:OnClickBackBtn(go,item_info)
    local data = item_info.data
    local storyName = self.BartendingModel:GetStroyNameById(data.storyId)
    if storyName then
        CommonHelper.PlayStoryByFileName(storyName,function(chapter_id, is_skip)
            local doneType = is_skip and 2 or 3
            self.BartendingModel:bunnyGirlViewStory(data.storyId, doneType)
        end,true)
    end
end

function M:OnClickLockedGo(go,item_info)
    CommonHelper.ShowTips(i18NStr.activity_bunny_tip_023)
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
