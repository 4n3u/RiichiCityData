--[[
    %@des
]]
local cache_vec3 = Vector3.New(0, 0, 0)
local UIListView = require "UIView/Common/UIListView"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

local maxLevel = 40

local lightColor = Color.New(1, 1, 1, 1)
local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1)

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class PassRewardUpLevelViewBinder
---@field closeBtn UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field buyBtn UnityEngine.GameObject
---@field reducebtn UnityEngine.GameObject
---@field addBtn UnityEngine.GameObject
---@field addTenBtn UnityEngine.GameObject
---@field animator UnityEngine.Animator
---@field rewardShowListView1 UnityEngine.UI.ListView
---@field rewardShowListView2 UnityEngine.UI.ListView
---@field buyText UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type PassRewardUpLevelViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.rewardShowListView1 = UIListView.new(self.uiElemsBinder.rewardShowListView1, self.OnInitRewardItem, self.OnUpdateNormalRewardItem, self)
    self.rewardShowListView2 = UIListView.new(self.uiElemsBinder.rewardShowListView2, self.OnInitRewardItem, self.OnUpdateAdvanceRewardItem, self)
    self.curAddLvNum = 1
    ---@type PassRewardModel
    self.PassRewardModel = GameModules.ModelMgr:GetModel(EModelType.PassRewardModel)
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.curAddLvNum = 1
    self:RefershView()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.buyBtn, self.OnClickBuyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.reducebtn, self.OnClickReducebtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.addBtn, self.OnClickAddBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.addTenBtn, self.OnClickAddTenBtn)

    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnBuyProduct()
    --打开等级提升界面
    if self.curAddLvNum + self.curLv  <= maxLevel then
        UIHelper.ShowView(UIViewDef.PassRewardUpPop,self.curAddLvNum + self.curLv,self.finalRewards)
    else
        if self.finalRewards then
            self.PassRewardModel:battlePassReceiveLevelAward()
        end
    end
    --刷新主界面数据
    self.PassRewardModel:battlePassActivityInfo()

    --关闭界面
    self:OnClickClose()
end


function M:RefershView()
    --计算升级后的奖励
    local data = self.PassRewardModel:GetBattlePassActivityInfo()
    local curLv = data.level
    local normalRewardData,advanceRewardData,toLv,normalTotleNum,advanceTotleNum = self:GetLevelUpData()
    local isLock = self.PassRewardModel:IsAdvancePassRewardLock()
    self.rewardShowListView1:UpdateListData(normalRewardData)
    self.rewardShowListView2:UpdateListData(advanceRewardData)
    if curLv >= maxLevel then
        self.uiElemsBinder.titleText2.text = i18NStr.MANUSCRIPT_Loop_Reward
        self.uiElemsBinder.buyDes.text = ""
    else
        self.uiElemsBinder.titleText2.text = string.format(i18NStr.MANUSCRIPT_REACH_LEVEL,toLv)
        self.uiElemsBinder.buyDes.text = string.format(i18NStr.MANUSCRIPT_PURCHASE_LEVEL,self.curAddLvNum,toLv)
    end

    self.uiElemsBinder.buyText.text = 80 * self.curAddLvNum
    self.uiElemsBinder.addNum.text = self.curAddLvNum
    self.uiElemsBinder.locked:SetActive(isLock)

    self.finalRewards = {}
    for i,v in pairs(normalRewardData) do
        table.insert(self.finalRewards,v)
    end
    for i,v in pairs(advanceRewardData) do
        table.insert(self.finalRewards,v)
    end

    --达到上下限按钮要置灰
    local data = self.PassRewardModel:GetBattlePassActivityInfo()
    local curLv = data.level
    if self.curAddLvNum <= 1 then
        self.uiElemsBinder.reducebtnImg.color = greyColor
    else
        self.uiElemsBinder.reducebtnImg.color = lightColor
    end
    --无上限
    self.uiElemsBinder.addBtnImg.color = lightColor
    self.uiElemsBinder.addTenBtnImg.color = lightColor
end

function M:GetLevelUpData()
    --当前的等级
    local data = self.PassRewardModel:GetBattlePassActivityInfo()
    local curLv = data.level
    self.curLv = curLv
    if curLv >= maxLevel then
        self.curAddLvNum = math.min(self.curAddLvNum,20)
    else
        if self.curAddLvNum + curLv >= data.maxLevel then
            self.curAddLvNum = data.maxLevel - data.level
        end
    end
 
    if self.curAddLvNum <= 1 then
        self.curAddLvNum = 1
    end

    local toLv = math.min(curLv + self.curAddLvNum,data.maxLevel)
    local normalRewardMap = {}
    local advanceRewardMap = {}
    local normalTotleNum = 0
    local advanceTotleNum = 0
    local pass_reward_config = Configuration.pass_reward_config
    for i,cfg in pairs(pass_reward_config) do
        if (cfg.lv > curLv and cfg.lv <= self.curAddLvNum + curLv)  then
            for k,reward in pairs(cfg.normalRewards) do
                local rewardNum = 0
                if reward.itemID == EnumDefine.VirtualItemID.Coin then
                    rewardNum = 1
                else
                    rewardNum = reward.num
                end
                if curLv >= maxLevel then
                    if normalRewardMap[reward.itemID] then
                        normalRewardMap[reward.itemID].num = normalRewardMap[reward.itemID].num + reward.num * self.curAddLvNum
                    else
                        normalRewardMap[reward.itemID] = TableUtil.DeepCopy(reward)
                        normalRewardMap[reward.itemID].num = normalRewardMap[reward.itemID].num * self.curAddLvNum
                    end
                    normalTotleNum = normalTotleNum + rewardNum * self.curAddLvNum
                else
                    if normalRewardMap[reward.itemID] then
                        normalRewardMap[reward.itemID].num = normalRewardMap[reward.itemID].num + reward.num
                    else
                        normalRewardMap[reward.itemID] = TableUtil.DeepCopy(reward)
                    end
                    normalTotleNum = normalTotleNum + rewardNum
                end
            end
            for k,reward in pairs(cfg.advanceRewards) do
                local rewardNum = 0
                if reward.itemID == EnumDefine.VirtualItemID.Coin then
                    rewardNum = 1
                else
                    rewardNum = reward.num
                end
                if curLv >= maxLevel then
                    if advanceRewardMap[reward.itemID] then
                        advanceRewardMap[reward.itemID].num = advanceRewardMap[reward.itemID].num + reward.num * self.curAddLvNum
                    else
                        advanceRewardMap[reward.itemID] = TableUtil.DeepCopy(reward)
                        advanceRewardMap[reward.itemID].num = advanceRewardMap[reward.itemID].num * self.curAddLvNum
                    end
                    advanceTotleNum = advanceTotleNum + rewardNum * self.curAddLvNum
 
                else
                    if advanceRewardMap[reward.itemID] then
                        advanceRewardMap[reward.itemID].num = advanceRewardMap[reward.itemID].num + reward.num
                    else
                        advanceRewardMap[reward.itemID] = TableUtil.DeepCopy(reward)
                    end
                    advanceTotleNum = advanceTotleNum + rewardNum
                end
           
            end
        end
    end
    local normalRewardData = {}
    local advanceRewardData = {}
    for i,v in pairs(normalRewardMap) do
        table.insert(normalRewardData,v)
    end
    for i,v in pairs(advanceRewardMap) do
        table.insert(advanceRewardData,v)
    end
    return normalRewardData,advanceRewardData,toLv,normalTotleNum,advanceTotleNum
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
            --logError("cfg_item not exist %s", itemID)
            return
        end
        local item_type = cfg_item.type
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
        elemsBinder.itemLock:SetActive(cfg_item.is_lock == 1)
        if item_type == EnumDefine.ItemType.Tablecloth then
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
        if not skin_cfg_item then
            return
        end
        elemsBinder.icon.sprite = UIHelper.LoadHeadSimple(skin_cfg_item.role_id, skin_cfg_item.skin_id,nil, self.uiResLoaderCmptCache) --self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Head, itemID)
        --elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_prop")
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

    end
end

function M:OnClickBuyBtn()
    if self.PassRewardModel:CheckSelfActivityEnd() then
        return
    end
    local has_ticket_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.VirtualItemID.Ticket)
    local needTicket =  80 * self.curAddLvNum
    if needTicket > has_ticket_num  then
        CommonHelper.ShowConfirm(i18NStr.DRAW_CONFIRM_BUY_TICKET, function()
            UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
        end)
        return
    end
    ---@type BattlePassProductInfo
    local product_info = self.PassRewardModel:GetPassRewardLockData(EnumDefine.BattlePassProductType.Levelup)
    if product_info then
        self.shopModel:buyProduct(product_info.productID, self.curAddLvNum)
    end
end

function M:OnClickReducebtn()
    self.curAddLvNum = self.curAddLvNum - 1
    self:RefershView()
end

function M:OnClickAddBtn()
    self.curAddLvNum = self.curAddLvNum + 1
    self:RefershView()
end

function M:OnClickAddTenBtn()
    self.curAddLvNum = self.curAddLvNum + 10
    self:RefershView()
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
end

return M
