--[[
    %@des
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local num_color_normal = Color.New(57 / 255, 121 / 255, 165 / 255)
local num_color_gray = Color.New(162 / 255, 172 / 255, 202 / 255)


local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class TitleGiftSelectViewBinder
---@field titleTxt UnityEngine.UI.Text
---@field okTxt UnityEngine.UI.Text
---@field okbtn ButtonAnimation
---@field content UnityEngine.RectTransform
---@field item UnityEngine.GameObject
---@field selectName UnityEngine.UI.Text
---@field selectNum UnityEngine.UI.Text
---@field animator UnityEngine.Animator
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
function M:OnBindVariable()
    ---@type TitleGiftSelectViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitItem, self.OnUpdateItem, self)
end

function M:OnShow(item_data)
    self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    self.item_data = item_data
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.bagpackModel = bagpackModel
    self.titleSelectNum = 0
    self.fragmentsNum = 0
    self.selectTitleIdMap = {}
    self.maxSelectNum = self.item_data.num
    self:OnInitData()
    uiElemsBinder.selectNum.text = string.format("%s / %s", self:GetTotleNum(), self.maxSelectNum)
    --uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Normal)
    local item_cfg = Configuration.item_config[item_data.itemID]
    uiElemsBinder.titleTxt.text = string.format(i18NStr.GIFT_PACK_SELECT_TITLE, item_cfg.name)
    self.list_view:UpdateListData(item_data.giftContent)
end

function M:OnInitData()
    --给玩家自动选择能选择的所有称号
    --[[local frameIndex = 1
    for i,v in pairs(self.item_data.giftContent) do
        if not v.isHas and v.itemModule == 4 and self:GetTotleNum() < self.maxSelectNum then
            self.selectTitleIdMap[v.itemID] = true
            self.titleSelectNum = self.titleSelectNum + 1
        end
        if v.itemModule ~= 4 then
            frameIndex = i
        end
    end

    local remainNum = self.maxSelectNum - self.titleSelectNum
    if remainNum > 0 then
        self.fragmentsNum = remainNum
    end]]
    self:UpdateSelectNum()
end

function M:GetTotleNum()
    return self.titleSelectNum + self.fragmentsNum
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okbtn, self.OnClickOk)
    Event.AddSelfListener(self, NetEvt.openGiftBag, self.OnOpenGiftBag)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.numInputDelayTimer ~= nil then
        self.numInputDelayTimer:Stop()
        self.numInputDelayTimer = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()

    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    if self:GetTotleNum() <= 0 then
        self:OnClickClose()
        return
    end
    local selectIds = {}
    for i,v in pairs(self.selectTitleIdMap) do
        table.insert(selectIds,i)
    end
    for i=1,self.fragmentsNum do
        table.insert(selectIds,EnumDefine.VirtualItemID.ItemGold)
    end

    self.bagpackModel:openGiftBag(selectIds, self:GetTotleNum(), self.item_data.itemID)
end

function M:OnClickReduce(go, item_info)
    if self.fragmentsNum <= 0 then
        --CommonHelper.ShowTips("不能再减少了（等多语言）")
        return
    end
    self.fragmentsNum = self.fragmentsNum - 1
    self:UpdateSelectNum()
end

function M:OnClickAdd(go, item_info)
    if self:GetTotleNum() >= self.maxSelectNum then
        --CommonHelper.ShowTips("不能再增加了（等多语言）")
        return
    end
    self.fragmentsNum = self.fragmentsNum + 1
    self:UpdateSelectNum()
end

function M:UpdateSelectNum()
    local uiElemsBinder = self.uiElemsBinder
    self.list_view:ReloadDatas()
    uiElemsBinder.selectNum.text = string.format("%s / %s", self:GetTotleNum(), self.item_data.num)
    if self:GetTotleNum() <= 0 then
        uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Gray)
    else
        uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Normal)
    end
end

function M:OnClickItem(go, item_info)
    local data = item_info.data
    if data.itemModule ~= 4 or data.isHas then
        if data.isHas then
            CommonHelper.ShowTips(i18NStr.wishes_giftbox_title_toast_own_1)
        end
        return
    end
    if self.selectTitleIdMap[data.itemID] then
        self.selectTitleIdMap[data.itemID] = nil
        self.titleSelectNum = self.titleSelectNum - 1
        self:UpdateSelectNum()
        return
    end
    if self:GetTotleNum() >= self.maxSelectNum then
        --CommonHelper.ShowTips("不能再选择了（等多语言）")
        return
    end
    self.selectTitleIdMap[data.itemID] = true
    self.titleSelectNum = self.titleSelectNum + 1
    self:UpdateSelectNum()
end


--[[function M:OnInputChange(input)
    if self.numInputDelayTimer ~= nil then
        self.numInputDelayTimer:Stop()
        self.numInputDelayTimer = nil
    end

    self.numInputDelayTimer = self.timerTable:Append(function()
        local frameNum = tonumber(input.text)
        if frameNum <= 0 then
            frameNum = 0
        end
        if frameNum + self.titleSelectNum > self.maxSelectNum then
            frameNum = self.maxSelectNum - self.titleSelectNum
        end
        self.fragmentsNum = frameNum
        self:UpdateSelectNum()
    end,0.8,1)
end]]


function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.bg, self.OnClickItem, item_info)
    UITools.AddSelfButtonClick(self, elemsBinder.reducebtn, self.OnClickReduce, item_info)
    UITools.AddSelfButtonClick(self, elemsBinder.addBtn, self.OnClickAdd, item_info)

   --[[ UITools.AddInputValueChange(elemsBinder.numInputField.gameObject,function(value)
        self:OnInputChange(elemsBinder.numInputField)
    end)]]
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.titleState:SetActive(not data.isSpecial)
    elemsBinder.skinState:SetActive(data.isSpecial)
    if data.itemModule ~= 4 then
        elemsBinder.skinState:SetActive(true)
        elemsBinder.titleState:SetActive(false)
        elemsBinder.numInputField.text = self.fragmentsNum
        elemsBinder.reducebtn:SetState(self.fragmentsNum <= 0 and EnumDefine.ButtonState.Gray or EnumDefine.ButtonState.Normal)
        elemsBinder.addBtn:SetState(self:GetTotleNum() >= self.maxSelectNum and EnumDefine.ButtonState.Gray or EnumDefine.ButtonState.Normal)
    else
        elemsBinder.titleState:SetActive(true)
        elemsBinder.skinState:SetActive(false)
        elemsBinder.havedFlag:SetActive(data.isHas)
        elemsBinder.sureSelect:SetActive(not data.isHas)
        elemsBinder.selected:SetActive(self.selectTitleIdMap[data.itemID])
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(data.itemID)
        elemsBinder.icon:SetNativeSize()
    end
end

function M:OnOpenGiftBag(data, req_data)
    local selectIDs = req_data.selectIDs
    local item_id_2_num = {}
    for _, id in ipairs(selectIDs) do
        if id == EnumDefine.VirtualItemID.ItemGold then
            local num = item_id_2_num[id]
            if num == nil then
                num = 0
                item_id_2_num[id] = num
            end
            num = num + 1
            item_id_2_num[id] = num
        end
    end
    local awards = {}
    for id, num in pairs(item_id_2_num) do
        table.insert(awards, {itemID = id, num = num})
    end
    CommonHelper.ShowReward(awards)
    self:OnClickClose()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    if self.IsShow and self.item_data ~= nil then
        local item_cfg = Configuration.item_config[self.item_data.itemID]
        uiElemsBinder.titleTxt.text = string.format(i18NStr.GIFT_PACK_SELECT_TITLE, item_cfg.name)
    end
    uiElemsBinder.selectName.text = i18NStr.GIFT_PACK_SELECT_NAME
    uiElemsBinder.okTxt.text = i18NStr.GIFT_PACK_SELECT_OK
end


return M
