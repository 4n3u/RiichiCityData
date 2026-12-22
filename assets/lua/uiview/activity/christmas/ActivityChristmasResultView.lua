--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/12/14 14:38:32
    Comment: 通关结算界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.item_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.awardItem, self.OnInitGoods, self.OnUpdateGoods, self)
end

function M:OnShow(floor_info, rewards, cb_fun)
    --self.timerTable = TimerTable.new()
    self.cb_fun = cb_fun
    self.rewards = rewards
    self.item_list_view:UpdateListData(rewards)
    if floor_info.floor < floor_info.highestFloor then
        self.uiElemsBinder.nextName.text = i18NStr.AC_CHRISTMAS_RESULT_2
    else
        self.uiElemsBinder.nextName.text = i18NStr.AC_CHRISTMAS_RESULT_3
    end
    SoundManager.PlayWithPath(EResType.Audios_christmas, "jiesuan", SoundType.Chat)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.mask, self.OnClickClose)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    if self.cb_fun ~= nil then
        self.cb_fun()
    end
    self:Close()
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
                local frame_id = itemID
                CommonHelper.SetAvatarFrame(frame_id,elemsBinder.avatarFrame.transform)
            end
        else
            elemsBinder.icon.gameObject:SetActive(true)
            if elemsBinder.avatarFrame ~= nil then
                elemsBinder.avatarFrame:SetActive(false)
            end
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
        end
        elemsBinder.lockRoot:SetActive(cfg_item.is_lock == 1)
        if item_type == EnumDefine.ItemType.Tablecloth then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SpecialEffect then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        else
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        end
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg_item.frame)
    elseif category == EnumDefine.Category.Skin then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        local skin_cfg_item = Configuration.role_skin_config[itemID]
        elemsBinder.icon.sprite = UIHelper.LoadHeadSimple(skin_cfg_item.role_id, skin_cfg_item.skin_id,nil, self.uiResLoaderCmptCache) --self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Head, itemID)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_prop")
    elseif category == EnumDefine.Category.Role then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elemsBinder.icon.sprite = UIHelper.LoadHeadSimple(itemID, 0,nil, self.uiResLoaderCmptCache) --self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Head, itemID)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_prop")
    elseif category == EnumDefine.Category.Emotion then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Emoji, itemID)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_prop")
    elseif category == EnumDefine.Category.Title then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.46, 0.46, 0.46)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(itemID)
    end
    local num = data.num
    if num == nil then
        num = data.count
    end
    elemsBinder.numTxt.text = num
    elemsBinder.icon:SetNativeSize()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
