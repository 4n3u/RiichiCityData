--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/12/8 11:14:49
    Comment: 楼层奖励界面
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
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.award_list = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitAwardItem, self.OnUpdateAwardItem, self)
    uiElemsBinder.title.text = i18NStr.AC_CHRISTMAS_FLOORAWARD_TITLE
end

function M:OnShow(activity_data)
    self.activity_data = activity_data
    local christmasModel = GameModules.ModelMgr:GetModel(EModelType.ChristmasModel)
    self.christmasModel = christmasModel
    self.is_init_data = false
    christmasModel:xmasFloorAwardInfo(activity_data.activityId)
    self:UpdateFloorAward()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.mask, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.xmasFloorAwardInfo, self.OnxmasFloorAwardInfo)
    Event.AddSelfListener(self, NetEvt.xmasReceiveFloorAward , self.OnxmasReceiveFloorAward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.delay_timer  ~= nil then
        self.delay_timer:Stop()
        self.delay_timer = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickTaskReceive(go, item_info)
    self.christmasModel:xmasReceiveFloorAward(self.activity_data.activityId, item_info.data.floor)
end

function M:OnClickGoods(go, item_info,idx)
    local data = item_info.data
    local id = data.award[idx].itemId
    local num = data.award[idx].count
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:OnInitAwardItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.receiveBtn, self.OnClickTaskReceive, item_info)
    for idx, item in pairs(elemsBinder.rewards or {}) do
        UITools.AddSelfClickHandle(self, item, self.OnClickGoods, item_info,idx)
    end
    elemsBinder.receiveTxt.text = i18NStr.AC_CHRISTMAS_FLOORAWARD_RECEIVE
    LocalizationUtil.UpdateUILanguage(elemsBinder, self.uiResLoaderCmptCache)
end

local TaskStatus = EnumDefine.TaskStatus
function M:OnUpdateAwardItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local mask = elemsBinder.mask
    elemsBinder.mask:SetActive(false)
    elemsBinder.received:SetActive(false)
    elemsBinder.receiveBtn:SetActive(false)
    elemsBinder.lock:SetActive(false)
    elemsBinder.title.text = i18NStr["AC_CHRISTMAS_FLOORAWARD_"..data.floor]
    if data.status == TaskStatus.Finish then
        elemsBinder.receiveBtn:SetActive(true)
    elseif data.status == TaskStatus.Received then
        elemsBinder.received:SetActive(true)
        mask:SetActive(true)
    elseif data.status == TaskStatus.Todo or data.status == TaskStatus.Lock then
        elemsBinder.lock:SetActive(true)
    end
    local awards = data.award
    for idx,item in pairs(elemsBinder.rewards) do
        if idx > #awards then
            item:SetActive(false)
        else
            item:SetActive(true)
            local ele = CommonHelper.GetUIElemBinder(item)
            local award = awards[idx]
            local itemId = award.itemId
            local icon_scale = 0.8472222
            local item_cfg = Configuration.item_config[itemId]
            if item_cfg then
                ele.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                ele.lockRoot.gameObject:SetActive(false)
                ele.use.gameObject:SetActive(false)
                ele.numTxt.text = award.count
                ele.icon:SetNativeSize()
                ele.avatarFrame:SetActive(false)
                ele.icon.gameObject:SetActive(true)
                local item_type = item_cfg.type
                if item_type == EnumDefine.ItemType.Tablecloth then
                    ele.icon.transform.localScale = cache_vec3:Set(0.96 * icon_scale, 0.96 * icon_scale, 0.96 * icon_scale)
                elseif item_type == EnumDefine.ItemType.SpecialEffect then
                    ele.icon.transform.localScale = cache_vec3:Set(0.96 * icon_scale, 0.96 * icon_scale, 0.96 * icon_scale)
                elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
                    ele.icon.transform.localScale = cache_vec3:Set(0.96 * icon_scale, 0.96 * icon_scale, 0.96 * icon_scale)
                elseif item_type == EnumDefine.ItemType.AvatarFrame then
                    --头像框
                    ele.avatarFrame:SetActive(true)
                    ele.icon.gameObject:SetActive(false)
                    CommonHelper.SetAvatarFrame(itemId,ele.avatarFrame.transform)
                else
                    ele.icon.transform.localScale = cache_vec3:Set(0.7 * icon_scale, 0.7 * icon_scale, 0.7 * icon_scale)
                end
            end
        end
    end
end

function M:UpdateFloorAward()
    local award_info = self.christmasModel:GetFloorAwardInfo()
    if award_info == nil then
        return
    end
    self.award_list:UpdateListData(award_info)
    local uiElemsBinder = self.uiElemsBinder
    --重新激活下 确保事件能得到正确的注册
    uiElemsBinder.content.gameObject:SetActive(false)
    uiElemsBinder.content.gameObject:SetActive(true)
    --定位到当前可领取奖励
    local scorll_to_idx
    for _, floor_awad in ipairs(award_info) do
        if floor_awad.status == TaskStatus.Finish then
            scorll_to_idx = _
            break
        end
    end
    if not self.is_init_data then
        if scorll_to_idx ~= nil and scorll_to_idx > 1  then
            --首次初始化需要激活下动态布局组件
            uiElemsBinder.scrollView.gameObject:SetActive(false)
            uiElemsBinder.scrollView.gameObject:SetActive(true)
            FunctionsHelper.ScrollRectScrollTo(uiElemsBinder.scrollView, scorll_to_idx, #award_info)
        end
    else
        if self.delay_timer  ~= nil then
            self.delay_timer:Stop()
            self.delay_timer = nil
        end
        if scorll_to_idx ~= nil and scorll_to_idx > 1 then
            FunctionsHelper.ScrollRectScrollTo(uiElemsBinder.scrollView, scorll_to_idx, #award_info)
        end
        
    end
    
    self.is_init_data = true
end

function M:OnxmasFloorAwardInfo(data, req_data)
    self:UpdateFloorAward()
end

function M:OnxmasReceiveFloorAward(data, req_data)
    local award_info = self.christmasModel:GetFloorAwardInfo()
    for _, info in ipairs(award_info) do
        if info.floor == req_data.floor then
            CommonHelper.ShowReward(info.award)
            break
        end
    end
    self.christmasModel:xmasFloorAwardInfo(self.activity_data.activityId)
end

return M
