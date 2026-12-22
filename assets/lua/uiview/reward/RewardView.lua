--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/5 11:07:33
    Comment: 通用获得奖励界面
]]

local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.rewards = nil
    uiElemsBinder.goodsItem:SetActive(false);
    self.item_list_view = SimpleListView.new(uiElemsBinder.goodsGridTrans, uiElemsBinder.goodsItem, self.OnInitGoods, self.OnUpdateGoods, self)
    uiElemsBinder.animator:Update(0)
    ---@type BagpackModel
    self.bagModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow(rewards, call_back, title_res)

    self.timerTable = TimerTable.new()
    self.call_back = call_back
    
    local is_role_skin = false
    for k,v in pairs(rewards or {}) do
        local itemType = v.category or v.itemModule
        v.category = itemType
        v.itemModule = itemType
        if v and (itemType == EnumDefine.Category.Skin or itemType == EnumDefine.Category.Emotion) then
            is_role_skin = true
            break
        end
    end

    if not is_role_skin then
        Configuration.filter_item_list(rewards,true)
    end

    if #rewards <= 0 then
        self:Close()
        if self.call_back ~= nil then
            self.call_back()
        end
        return
    end

    rewards = self:CheckTransReward(rewards)
    self.bagModel:CleanCheckList()
    self.rewards = rewards
    self.item_list_view:UpdateListData(rewards)

    SoundManager.Play(EnumDefine.SoundName.Reward, SoundType.UIBg, false)
    local title_res_name = "rewarded_title"
    if title_res ~= nil then
        title_res_name = title_res
    end
    self.uiElemsBinder.title.sprite = LocalizationUtil.GetLanSprite(title_res_name, EnumDefine.AtlasName.Reward, self.uiResLoaderCmptCache)
    self.uiElemsBinder.title:SetNativeSize()
    self:CheckNewSkinReward(rewards)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.maskGo, self.OnClickClose)
end

function M:CheckTransReward(rewards)
    local changeRewardMap = {}
    for i,rewardData in pairs(rewards) do
        local num = rewardData.num
        if num == nil then
            num = rewardData.count
        end
        if num == nil then
            num = rewardData.itemNum
        end
        local itemID = rewardData.itemID
        if itemID == nil then
            itemID = rewardData.itemId
        end

        local item_cfg = Configuration.item_config[itemID]
        --目前仅支持装扮转换 30206月头像框不转换 联动画廊不需要转换
        if item_cfg and item_cfg.is_can_equip == 1 and itemID ~= 30206  and itemID ~= 38013 then
            if self.bagModel:GetItemOwnTimes(itemID) == false then --判断是否已经拥有
                --第一次获得不需要转化 不清楚需不需要额外首次获得特效
                if num > 1 then
                    local tansReward = TableUtil.DeepCopy(rewardData)
                    tansReward.num = num - 1
                    tansReward.isPlayTransAnimator = true
                    table.insert(changeRewardMap,tansReward)
                    rewardData.num = 1
                end
            else
                --此物品已经确认是重复获得的装扮
                rewardData.isPlayTransAnimator = true
            end

            if self.bagModel.rewardGetItemMap[itemID] == nil then
                local config = Configuration.item_config[itemID]
                if config then
                    local data = self.bagModel:CreateNotHaveItemTemp(config)
                    data.num = num;
                    self.bagModel.rewardGetItemMap[itemID] = data
                end
            end
        end
        if rewardData.isTrans then
            rewardData.isPlayTransAnimator = true
        end
    end

    for i,v in pairs(changeRewardMap) do
        table.insert(rewards,v)
    end
    return rewards
end

--检测是否有新的皮肤，如果有则打开新皮肤获得界面
function M:CheckNewSkinReward(rewards)
    for i,rewardData in pairs(rewards) do
        if rewardData.category == EnumDefine.Category.Skin then
            self.newGetSkinId = rewardData.itemID or rewardData.itemId
            return
        end
    end
end

function M:PopNewSkinGet()
    if self.newGetSkinId then
        local skin_cfg_item = Configuration.role_skin_config[self.newGetSkinId]
        UIHelper.ShowView(UIViewDef.SkinUnLock,skin_cfg_item.role_id,skin_cfg_item.skin_id,0)
        self.newGetSkinId = nil
    end

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby);
    lobbyModel:ConsumeRewardsList();
    Event.Brocast(InternalEvt.receive_normal_reward_list);
end

--界面销毁
function M:OnDestroy()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnClickClose()
    --判断是否有牌面
    self:Close()
    self:PopNewSkinGet()
    if self.call_back ~= nil then
        self.call_back()
    end
end

function M:OnClickGoods(go, item_info)
    local category = item_info.data.category
    if category == nil or category == EnumDefine.Category.Item then
        UIHelper.ShowView(UIViewDef.ItemTips, item_info.data, go.transform.position,false,false)
    end
end

function M:OnInitGoods(item_info)
    local elemsBinder = item_info.elemsBinder
    if elemsBinder.animator ~= nil then
        elemsBinder.animator:Update(0)
    end
    UITools.RemoveSelfClickHandle(self, item_info.itemGo)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickGoods, item_info)
end

function M:OnUpdateGoods(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local category = data.category
    local itemID = data.itemID
    if itemID == nil then
        itemID = data.itemId
    end
    if elemsBinder.avatarFrame ~= nil then
        elemsBinder.avatarFrame:SetActive(false)
    end

    if category == nil or category == EnumDefine.Category.Item then
        local cfg_item = Configuration.item_config[itemID]
        if cfg_item == nil then
            logError("cfg_item not exist %s", itemID)
            return
        end
        local item_type = cfg_item.type
        if item_type == EnumDefine.ItemType.AvatarFrame then
            elemsBinder.icon.gameObject:SetActive(false)
            if elemsBinder.avatarFrame ~= nil then
                elemsBinder.avatarFrame:SetActive(true)
                elemsBinder.avatarFrame.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
                local frame_id = itemID
                CommonHelper.SetAvatarFrame(frame_id,elemsBinder.avatarFrame.transform)
            end
        else
            elemsBinder.icon.gameObject:SetActive(true)
            if elemsBinder.avatarFrame ~= nil then
                elemsBinder.avatarFrame:SetActive(false)
            end
            if item_type == EnumDefine.ItemType.PersonalHead then
                elemsBinder.icon.sprite = UIHelper.LoadCustomHead(itemID,nil,nil,nil,self.uiResLoaderCmptCache)
            else
                elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
            end
        end
        elemsBinder.lockRoot:SetActive(cfg_item.is_lock == 1)
        if item_type == EnumDefine.ItemType.Tablecloth then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect or item_type == EnumDefine.ItemType.Emoji  then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg or item_type == EnumDefine.ItemType.ClickEff or item_type == EnumDefine.ItemType.MingpaiEff then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.PersonalHead then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
        else
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        end
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg_item.frame)
    elseif category == EnumDefine.Category.Skin then
        elemsBinder.icon.gameObject:SetActive(true)
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        local skin_cfg_item = Configuration.role_skin_config[itemID]
        elemsBinder.icon.sprite = UIHelper.LoadHeadSimple(skin_cfg_item.role_id, skin_cfg_item.skin_id,0, self.uiResLoaderCmptCache) --self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Head, itemID)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_light")
    elseif category == EnumDefine.Category.Role then
        elemsBinder.icon.gameObject:SetActive(true)
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elemsBinder.icon.sprite = UIHelper.LoadHeadSimple(itemID, 0,0, self.uiResLoaderCmptCache) --self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Head, itemID)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_light")
    elseif category == EnumDefine.Category.Emotion then
        elemsBinder.icon.gameObject:SetActive(true)
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Emoji, itemID)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_light")
    elseif category == EnumDefine.Category.Title then
        elemsBinder.icon.gameObject:SetActive(false)
        if elemsBinder.avatarFrame ~= nil then
            elemsBinder.avatarFrame:SetActive(true)
            elemsBinder.avatarFrame.transform.localScale = cache_vec3:Set(0.46, 0.46, 0.46)
            CommonHelper.LoadTitle(elemsBinder.avatarFrame.transform,itemID,self.uiResLoaderCmptCache)
        end
    end
    local num = data.num
    if num == nil then
        num = data.count
    end
    if num == nil then
        num = data.itemNum
    end
    elemsBinder.numTxt.text = num
    elemsBinder.icon:SetNativeSize()
    elemsBinder.transIcon.gameObject:SetActive(false)
    if data.isPlayTransAnimator then
        self.timerTable:Append(function()
            elemsBinder.transIcon.gameObject:SetActive(true)
            elemsBinder.transAnimator:Play("GoodsItemLoop_vfx_anima",0,0)
        end,1,1)
    end
end

function M:UpdateLanguage()
    --local uiElemsBinder = self.uiElemsBinder
    --LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    --uiElemsBinder.title.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Reward, "rewarded_title")
end

return M
