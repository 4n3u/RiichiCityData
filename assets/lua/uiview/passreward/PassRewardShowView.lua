--[[
    %@des
]]
local UIListView = require "UIView/Common/UIListView"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

local cache_vec3 = Vector3.New(0, 0, 0)

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class PassRewardShowViewBinder
---@field lockBtn UnityEngine.GameObject
---@field rewardShowListView1 UnityEngine.UI.ListView
---@field rewardShowListView2 UnityEngine.UI.ListView
---@field rewardShowListView3 UnityEngine.UI.ListView

function M:OnBindVariable()
    ---@type PassRewardShowViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.rewardShowListView1 = UIListView.new(self.uiElemsBinder.rewardShowListView1, self.OnInitRewardItem, self.OnUpdateCollectionRewardItem, self)
    self.rewardShowListView2 = UIListView.new(self.uiElemsBinder.rewardShowListView2, self.OnInitRewardItem, self.OnUpdateAdvanceRewardItem, self)
    self.rewardShowListView3 = UIListView.new(self.uiElemsBinder.rewardShowListView3, self.OnInitRewardItem, self.OnUpdateNormalRewardItem, self)
    ---@type PayModel
    self.payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    ---@type PassRewardModel
    self.PassRewardModel = GameModules.ModelMgr:GetModel(EModelType.PassRewardModel)
end

function M:OnShow()
    self:OnRefershView()
end

function M:OnRefershView()
    local isAdvanceLock = self.PassRewardModel:IsAdvancePassRewardLock()
    local isCollectLock = self.PassRewardModel:IsCollectionPassRewardLock()
    local isShowBtn,btnType
    if isAdvanceLock then
        isShowBtn = true
        btnType = EnumDefine.BattlePassProductType.Advanced
    elseif isCollectLock then
        isShowBtn = true
        btnType = EnumDefine.BattlePassProductType.Collection
    else
        isShowBtn = false
    end
    self.btnType = btnType
    self.uiElemsBinder.lockBtn:SetActive(isShowBtn)
    self.uiElemsBinder.lockBtnDesc.text = btnType == EnumDefine.BattlePassProductType.Advanced and i18NStr.MANUSCRIPT_POLISHED_MANUSCRIPT or i18NStr.MANUSCRIPT_POLISHED_COLLECT

    local normalRewardMap = {}
    local advanceRewardMap = {}
    local pass_reward_config = TableUtil.DeepCopy(Configuration.pass_reward_config)
    for i,cfg in pairs(pass_reward_config) do
        for k,reward in pairs(cfg.normalRewards) do
            if normalRewardMap[reward.itemID] then
                normalRewardMap[reward.itemID].num = normalRewardMap[reward.itemID].num + reward.num
            else
                normalRewardMap[reward.itemID] = reward
            end
        end
        for k,reward in pairs(cfg.advanceRewards) do
            if advanceRewardMap[reward.itemID] then
                advanceRewardMap[reward.itemID].num = advanceRewardMap[reward.itemID].num + reward.num
            else
                advanceRewardMap[reward.itemID] = reward
            end
        end
    end
    local normalRewardData = {}
    local advanceRewardData = {}
    for i,v in pairs(normalRewardMap) do
        v.rewardState = 1
        table.insert(normalRewardData,v)
    end
    for i,v in pairs(advanceRewardMap) do
        v.rewardState = 2
        table.insert(advanceRewardData,v)
    end
    local collectionRewardData = self.PassRewardModel:GetCollectionPassRewardShowData()
    for i,v in pairs(collectionRewardData) do
        v.rewardState = 3
    end
    local sortNormalData = {}
    table.insert(sortNormalData,collectionRewardData[3])
    table.insert(sortNormalData,collectionRewardData[2])
    table.insert(sortNormalData,collectionRewardData[1])

   --[[ for i,v in pairs(advanceRewardData) do
        table.insert(sortNormalData,v)
    end]]

    self:SortItem(normalRewardData)
    self:SortItem(advanceRewardData)
    self:SortItem(sortNormalData)

    self.rewardShowListView3:UpdateListData(normalRewardData)
    self.rewardShowListView2:UpdateListData(advanceRewardData)
    self.rewardShowListView1:UpdateListData(sortNormalData)
end


function M:SortItem(tb)

    --快速处理
    --头像-立直特效-造型，桌布，牌背
    for k,v in pairs(tb or {}) do
        if v.category == EnumDefine.Category.PersonalHead then
            v.sort_idx = 100
        end
        if v.category == EnumDefine.Category.Skin then
            v.sort_idx = 85
        end
        if v.category == EnumDefine.Category.Item then
            local cfg_item = Configuration.item_config[v.itemID]
            if cfg_item then
                local item_type = cfg_item.type
                if item_type == EnumDefine.ItemType.LiZhiEffect then
                    v.sort_idx = 90
                end
                if item_type == EnumDefine.ItemType.Tablecloth then
                    v.sort_idx = 80
                end
                if item_type == EnumDefine.ItemType.CardBack then
                    v.sort_idx = 70
                end
                if cfg_item.id == 10058 then
                    v.sort_idx = 60
                end
                if cfg_item.id == EnumDefine.ItemID.DrawCoupon then
                    v.sort_idx = 50
                end

               
            end

            
        end

    end

    table.sort(tb,function(a,b)
        local sort_a = a.sort_idx or 0
        local sort_b = b.sort_idx or 0
        return sort_a > sort_b
    end)




end


--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.lockBtn, self.OnClickLockBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.help, self.OnClickHelpBtn)
    --Event.AddSelfListener(self, NetEvt.payCallback, self.OnPayCallback)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickHelpBtn()
    UIHelper.ShowView(UIViewDef.PassRewardRule)
end

function M:OnInitRewardItem(itemGo,item_info)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.rewardItem)
    UITools.AddSelfClickHandle(self, elemsBinder.rewardItem, self.OnClickGoodsItem, item_info)
    return item_info
end

function M:OnUpdateNormalRewardItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    self:SetRewardItemData(elemsBinder,data)
end

function M:OnUpdateAdvanceRewardItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local isLock = self.PassRewardModel:IsAdvancePassRewardLock()
    self:SetRewardItemData(elemsBinder,data,isLock)
end

function M:OnUpdateCollectionRewardItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local isLock = self.PassRewardModel:IsCollectionPassRewardLock()
    self:SetRewardItemData(elemsBinder,data,isLock)
end

function M:SetRewardItemData(elemsBinder,data,islock)
    local category = data.category
    local itemID = data.itemID
    if itemID == nil then
        itemID = data.itemId
    end
    if elemsBinder.locked then
        elemsBinder.locked:SetActive(islock)
    end
    if category == nil or category == EnumDefine.Category.Item then
        local cfg_item = Configuration.item_config[itemID]
        if cfg_item == nil then
            logError("cfg_item not exist %s", itemID)
            return
        end
        local item_type = cfg_item.type
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
        elemsBinder.itemLock:SetActive(cfg_item.is_lock == 1)
        if item_type == EnumDefine.ItemType.Tablecloth or item_type == EnumDefine.ItemType.LiZhiEffect then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SpecialEffect then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg or item_type == EnumDefine.ItemType.ClickEff then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        else
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        end
        --elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg_item.frame)
    elseif category == EnumDefine.Category.Skin then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        local skin_cfg_item = Configuration.role_skin_config[itemID]
        elemsBinder.icon.sprite = UIHelper.LoadHeadSimple(skin_cfg_item.role_id, skin_cfg_item.skin_id,nil, self.uiResLoaderCmptCache) --self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Head, itemID)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_prop")
    elseif category == EnumDefine.Category.Role then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elemsBinder.icon.sprite = UIHelper.LoadHeadSimple(itemID, 0,nil, self.uiResLoaderCmptCache) --self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Head, itemID)
        --elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_prop")
    elseif category == EnumDefine.Category.Emotion then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Emoji, itemID)
        --elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_prop")
    elseif category == EnumDefine.Category.Title then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.46, 0.46, 0.46)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(itemID)
    elseif category == EnumDefine.Category.PersonalHead then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elemsBinder.icon.sprite = UIHelper.LoadCustomHead(itemID,nil,nil,nil,self.uiResLoaderCmptCache)
    end
    local num = data.num
    if num == nil then
        num = data.count
    end
    elemsBinder.numTxt.text = num
    elemsBinder.icon:SetNativeSize()
    if data.rewardState then
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("PassRewardMain", "center_zhong_jiangli_icon"..data.rewardState)
        --elemsBinder.frame:SetNativeSize()
    end
end

function M:OnClickGoodsItem(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    if data.category == EnumDefine.Category.Item then
        local id = data.itemID
        local num = data.num
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
    elseif data.category == EnumDefine.Category.PersonalHead then

    elseif data.category == EnumDefine.Category.Skin then
        UIHelper.ShowView(UIViewDef.RoleSkin, data.itemID,10007,6)
    end
end

function M:OnClickLockBtn()
    UIHelper.ShowView(UIViewDef.PassRewardUnlock)
    self:OnClickClose()
end

function M:OnClickClose()

    self:Close()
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
