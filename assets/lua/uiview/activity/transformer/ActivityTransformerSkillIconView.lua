--[[
    %@des
]]
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

local tab_clolors = {
    Color.New(1,1,1, 1),
    Color.New(207/255,217/255,228/255,1),
}

local EnSkillDescType = {}
EnSkillDescType.Normal = 0
EnSkillDescType.Strong = 1

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityTransformerSkillIconViewBinder
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field skillIconListShow UnityEngine.GameObject
---@field enemyShow UnityEngine.GameObject
---@field skillIconItem UnityEngine.GameObject
---@field enemyIconItem UnityEngine.GameObject
---@field skillIconShow UnityEngine.GameObject
---@field enemyIconShow UnityEngine.GameObject
---@field skillIconGridView UnityEngine.UI.GridView
---@field enemyGridView UnityEngine.UI.GridView
---@field progeressValueText UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type ActivityTransformerSkillIconViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ActivityTransformerModel
    self.activityTransformerModel = GameModules.ModelMgr:GetModel(EModelType.ActivityTransformerModel)

    self.skillIconList = UIListView.new(self.uiElemsBinder.skillIconGridView, self.OnInitSkillIconItem, self.OnUpdateSkillIconItem, self)
    self.enemyIconList = UIListView.new(self.uiElemsBinder.enemyGridView, self.OnInitEnemyItem, self.OnUpdateEnemyItem, self)
    self.tabs = MultiToggleComp.new(self.uiElemsBinder.tabList, 1, tab_clolors, self.OnTabChange, self)
    local names = {i18NStr.t_Mindex_Category_1,i18NStr.t_Mindex_Category_2,i18NStr.t_Mindex_Category_3,i18NStr.t_Mindex_Category_4}
    self.tabs:UpdateName(names)

    self.skillIconShowBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.skillIconShow)
    self.enemyIconShowBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.enemyIconShow)
end

function M:OnShow(HandbookType)
    self.curSelectTab = HandbookType and HandbookType or EnumDefine.TransformerHandbookType.Skill
    self:OnTabChange(self.curSelectTab)
    self.tabs:SetSelect(self.curSelectTab)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)

    UITools.AddSelfClickHandle(self, self.skillIconShowBinder.normalFlag, self.OnClickNormalFlag)
    UITools.AddSelfClickHandle(self, self.skillIconShowBinder.strongFlag, self.OnClickStrongFlag)

    Event.AddSelfListener(self, NetEvt.transformerUserHandbook, self.OnTransformerUserHandbook)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnTransformerUserHandbook()
    self:RefershData()
    self:RefershView()
end

function M:RefershData()
    ---@type TransformerHandbookInfoData[]
    self.transformerHandbookInfoDatas = self.activityTransformerModel:GetTransformerHandbookInfoData()
    self.typeHandbookInfoDatas = self.typeHandbookInfoDatas or {}
    for i,data in pairs(self.transformerHandbookInfoDatas) do
        if self.typeHandbookInfoDatas[data.type] == nil then
            self.typeHandbookInfoDatas[data.type] = {}
        end
        table.insert(self.typeHandbookInfoDatas[data.type],data)
    end
end

function M:RefershView()
    local uiElemsBinder = self.uiElemsBinder
    local isSkill = self.curSelectTab ~= EnumDefine.TransformerHandbookType.ModeEffect
    uiElemsBinder.skillIconShow:SetActive(isSkill)
    uiElemsBinder.enemyIconShow:SetActive(not isSkill)
    uiElemsBinder.skillIconListShow:SetActive(isSkill)
    uiElemsBinder.enemyListShow:SetActive(not isSkill)
    ---@type TransformerHandbookInfoData[]
    local itemDatas = self.typeHandbookInfoDatas[self.curSelectTab]
    local maxProgressCount = #itemDatas
    local lockCount = 0
    for i,data in pairs(itemDatas) do
        if data.unlock then
            lockCount = lockCount + 1
        end
    end
    self.uiElemsBinder.progeressValueText.text = lockCount .. "/" .. maxProgressCount

    --[[require 'tolua.reflection';
    tolua.loadassembly('UnityEngine.CoreModule');
    local t = typeof("UnityEngine.Scrollbar");
    local Size = tolua.getproperty(t, 'Size')
    local field = tolua.getfield(t, 'm_Size')
    field:Set(obj, 5)]]


    --m_Size
    if isSkill then
        --[[local skillScrollbar = self.uiElemsBinder.skillScrollbar:GetComponent("Scrollbar")
        skillScrollbar.size = 16 / #itemDatas]]
        self.skillIconList:UpdateListData(itemDatas,self.isResetLayout)
    else
       --[[ local enemyScrollbar = self.uiElemsBinder.enemyScrollbar:GetComponent("Scrollbar")
        enemyScrollbar.size = 18 / #itemDatas]]
        self.enemyIconList:UpdateListData(itemDatas,self.isResetLayout)
    end
    self.isResetLayout = false
    self:RefershDetailInfoView()
end

function M:RefershDetailInfoView()
    local curSelectInfo = self:GetCurSelectIconInfo()
    local isSkill = self.curSelectTab ~= EnumDefine.TransformerHandbookType.ModeEffect
    if isSkill then
        self.skillIconShowBinder.lockText.gameObject:SetActive(not curSelectInfo.unlock)
        self.skillIconShowBinder.skillIconGray.gameObject:SetActive(not curSelectInfo.unlock)
        local atlasName,iconName,iconTitle,iconDesc = self:GetAtlasNames()
        if curSelectInfo.unlock then
            local isSkillType = self.curSelectTab == EnumDefine.TransformerHandbookType.Skill
            self.skillIconShowBinder.skillIconDesGo:SetActive(isSkillType)
            self.skillIconShowBinder.otherDesGo:SetActive(not isSkillType)
            if isSkillType then
                self.skillIconShowBinder.skillIconFlag.gameObject:SetActive(false)
                self.curSkillIconType = EnSkillDescType.Normal
                self:RefershSkillIconDesc(EnSkillDescType.Normal)
            else
                self.skillIconShowBinder.skillIconFlag.gameObject:SetActive(false)
                self.skillIconShowBinder.otherIconDesText.text = i18NStr[iconDesc .. curSelectInfo.id]
            end
        else
            self.skillIconShowBinder.skillIconDesGo:SetActive(false)
            self.skillIconShowBinder.otherDesGo:SetActive(true)
            self.skillIconShowBinder.lockText.text = i18NStr.NEW_PLAYER_PACK_BUTTON_2
            self.skillIconShowBinder.otherIconDesText.text = ""
        end
        self.skillIconShowBinder.skillIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(atlasName, iconName..curSelectInfo.id)
        self.skillIconShowBinder.skillIconGray.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(atlasName, iconName..curSelectInfo.id)
        self.skillIconShowBinder.skillIcon:SetNativeSize()
        self.skillIconShowBinder.skillIconGray:SetNativeSize()
        self.skillIconShowBinder.skillIconText.text = i18NStr[iconTitle .. curSelectInfo.id]
    else
        self.enemyIconShowBinder.lockText.gameObject:SetActive(not curSelectInfo.unlock)
        self.enemyIconShowBinder.grayMask:SetActive(not curSelectInfo.unlock)
        if curSelectInfo.unlock then
            self.enemyIconShowBinder.enemyIconText.text = i18NStr["t_enemy_des_" .. curSelectInfo.id]
        else
            self.enemyIconShowBinder.lockText.text = i18NStr.NEW_PLAYER_PACK_BUTTON_2
            self.enemyIconShowBinder.enemyIconText.text = ""
        end
        self.enemyIconShowBinder.enemyText.text = i18NStr["t_enemy_name_" .. curSelectInfo.id]
        self.enemyIconShowBinder.enemyIconTitleText.text = i18NStr["t_enemy_name_" .. curSelectInfo.id]
    end
end

function M:RefershSkillIconDesc(curSkillIconType)
    curSkillIconType = curSkillIconType and curSkillIconType or 0
    local curSelectInfo = self:GetCurSelectIconInfo()
    local strName = "t_chip_des_%s_%s"
    local i18StrName = string.format(strName,curSelectInfo.id,curSkillIconType)
    self.skillIconShowBinder.skillIconTitleText.text = i18NStr[i18StrName]
end

---@return TransformerHandbookInfoData
function M:GetCurSelectIconInfo()
    if self.curSelectIdMap == nil then
        self.curSelectIdMap = {}
    end
    if self.curSelectIdMap[self.curSelectTab] == nil then
        local datas = self.typeHandbookInfoDatas[self.curSelectTab]
        self.curSelectIdMap[self.curSelectTab] = datas[1]
    end
    return self.curSelectIdMap[self.curSelectTab]
end

function M:SetCurSelectIconInfo(info)
    if self.curSelectIdMap == nil then
        self.curSelectIdMap = {}
    end
    self.curSelectIdMap[self.curSelectTab] = info
end

function M:OnTabChange(idx, pre_select_idx)
    self.isResetLayout = true
    self.curSelectTab = idx
    if self.typeHandbookInfoDatas and self.typeHandbookInfoDatas[self.curSelectTab] and #self.typeHandbookInfoDatas[self.curSelectTab] > 0 then
        self:RefershView()
    else
        self.activityTransformerModel:transformerUserHandbook(self.curSelectTab)
    end
end

function M:OnClickSkillIconItem(itemGo,item_info)
    self:SetCurSelectIconInfo(item_info.data)
    self:RefershView()
end

function M:OnInitSkillIconItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.itemGo = itemGo
    UITools.AddSelfClickHandle(self, elemsBinder.clickGo, self.OnClickSkillIconItem, item_info)
    return item_info
end

function M:GetAtlasNames()
    local atlasName,iconName,iconTitle,iconDesc
    if self.curSelectTab == EnumDefine.TransformerHandbookType.Skill then
        atlasName = "TransformerCardSkill"
        iconName = "skill_"
        iconTitle = "t_chip_name_"
        iconDesc = "t_chip_des_"
    elseif self.curSelectTab == EnumDefine.TransformerHandbookType.Buff then
        atlasName = "TransformerCardBuff"
        iconName = "icon_"
        iconTitle = "t_nano_name_"
        iconDesc = "t_nano_des_"
    elseif self.curSelectTab == EnumDefine.TransformerHandbookType.Effect then
        atlasName = "TransformerCardEffect"
        iconName = "card_"
        iconTitle = "t_effect_name_"
        iconDesc = "t_effect_des_"
    end
    return atlasName,iconName,iconTitle,iconDesc
end

function M:OnUpdateSkillIconItem(item_info, data, data_idx)
    local atlasName,iconName = self:GetAtlasNames()
    local elemsBinder  = item_info.elemsBinder
    local selectInfo = self:GetCurSelectIconInfo()
    elemsBinder.skillIconSelect:SetActive(selectInfo.id == data.id)
    elemsBinder.grayMask:SetActive(not data.unlock)
    elemsBinder.skillIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(atlasName, iconName..data.id)
    elemsBinder.skillIconGray.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(atlasName, iconName..data.id)
    elemsBinder.skillIcon:SetNativeSize()
    elemsBinder.skillIconGray:SetNativeSize()
end


function M:OnClickEnemyItem(itemGo,item_info)
    self:SetCurSelectIconInfo(item_info.data)
    self:RefershView()
end

function M:OnInitEnemyItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.itemGo = itemGo
    UITools.AddSelfClickHandle(self, elemsBinder.clickGo, self.OnClickEnemyItem, item_info)
    return item_info
end


function M:OnUpdateEnemyItem(item_info, data, data_idx)
    local elemsBinder  = item_info.elemsBinder
    local selectInfo = self:GetCurSelectIconInfo()
    elemsBinder.enemySelect:SetActive(selectInfo.id == data.id)
    elemsBinder.enemyGrayMask:SetActive(not data.unlock)
    elemsBinder.enemyText.text = i18NStr["t_enemy_name_"..data.id]
end

function M:OnClickNormalFlag()
    self.curSkillIconType = EnSkillDescType.Normal
    self:RefershSkillIconDesc(EnSkillDescType.Normal)
end

function M:OnClickStrongFlag()
    self.curSkillIconType = EnSkillDescType.Strong
    self:RefershSkillIconDesc(EnSkillDescType.Strong)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    local names = {i18NStr.t_Mindex_Category_1,i18NStr.t_Mindex_Category_2,i18NStr.t_Mindex_Category_3,i18NStr.t_Mindex_Category_4}
    self.tabs:UpdateName(names)
end

return M
