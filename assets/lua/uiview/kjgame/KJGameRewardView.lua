local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView/Common/SimpleListView"
local KJGameConst = require "UIView/KJGame/KJGameConst"
local M = class(UIViewBase)

-- 绑定小局奖励预设。
function M:OnBindVariable()
    self.uiElemsBinder = self.uiElemsBinder
end

-- 初始化奖励列表和牌面资源加载器。
function M:OnInit()
    ---@type KJGameModel
    self.model = GameModules.ModelMgr:GetModel(EModelType.KJGameModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local ui = self.uiElemsBinder
    self.rewardList = SimpleListView.new(ui.content, ui.item, nil, self.OnUpdateReward, self)
end

-- 注册关闭按钮和背景点击。
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.mask, self.OnClickClose)
end

-- 移除界面事件。
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

-- 展示服务端下发的本轮奖励及击飞奖励。
---@param result PurgatoryTableResult
function M:OnShow(result, onClose)
    self.onCloseCallback = onClose
    local items = {}
    local tileItems = {}
    local function addTile(tile, count)
        local item = tileItems[tile]
        if not item then
            item = {tile = tile, count = 0}
            tileItems[tile] = item
            items[#items + 1] = item
        end
        item.count = item.count + count
    end
    -- Go 空切片可能为 JSON null，另一类奖励仍可能有值。
    if type(result.rewardTiles) == "table" then
        for _, tile in ipairs(result.rewardTiles) do
            addTile(tile, 1)
        end
    end
    if type(result.lootTiles) == "table" then
        for _, entry in ipairs(result.lootTiles) do
            addTile(entry.tile, entry.num)
        end
    end
    local chips = result.rewardChips + result.lootChips
    if chips > 0 then
        items[#items + 1] = {count = chips}
    end
    if result.roundType == KJGameConst.PurgatoryRoundType.PurgatoryRoundReal then
        self.uiElemsBinder.tipsText.text = string.format(i18NStr.Kj_Game_Result_Text_1, result.tableRank)
    elseif result.roundType == KJGameConst.PurgatoryRoundType.PurgatoryRoundMjCpu and result.huCount ~= nil then
        self.uiElemsBinder.tipsText.text = string.format(i18NStr.Kj_Game_Result_Text_3, result.huCount)
    elseif result.roundType == KJGameConst.PurgatoryRoundType.PurgatoryRoundChipCpu and result.huPoints ~= nil then
        self.uiElemsBinder.tipsText.text = string.format(i18NStr.Kj_Game_Result_Text_2, result.huPoints)
    else
        self.uiElemsBinder.tipsText.text = "上一轮对局获得以下奖励"
    end
    self.rewardList:UpdateListData(items)
end

-- 牌使用专用牌面；筹码使用预设中的普通奖励图标。
function M:OnUpdateReward(itemInfo, data)
    local binder = itemInfo.elemsBinder
    binder.cardReward:SetActive(data.tile ~= nil)
    binder.normalReward:SetActive(data.tile == nil)
    binder.numText.text = tostring(data.count)
    if data.tile then
        self.model:ShowCardFlag(itemInfo.itemGo, data.tile, self.uiResLoaderCmptCache)
    end
end

-- 刷新多语言资源。
function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

-- 关闭奖励后通知主界面继续处理可能已到达的最终结算。
function M:OnClickClose()
    local callback = self.onCloseCallback
    self.onCloseCallback = nil
    self:Close()
    if callback then
        callback()
    end
end

return M
