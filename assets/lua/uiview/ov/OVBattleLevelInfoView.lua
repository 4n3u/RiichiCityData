local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local LevelStatus = {
    Lock = 0,
    Unlock = 1,
    Done = 2,
}

local LevelType = {
    Normal = 0,
    Story = 1,
    EX = 2,
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.awardListView = SimpleListView.new(self.uiElemsBinder.awardListView, self.uiElemsBinder.awardItem, self.OnInitAwardItem, self.OnUpdateAwardItem, self)

    self.grayMat = self.uiElemsBinder.grayImg.material

    self.data = nil
end

function M:OnInitAwardItem(itemInfo, params, index)
    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnAwardItemClick, itemInfo)
end

function M:OnAwardItemClick(go, itemInfo)
    local data = itemInfo.data

    CommonHelper.ShowItemTips(go, data.itemId, data.category)
end

function M:OnUpdateAwardItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder

    if data.category == EnumDefine.Category.Item then
        local itemConfig = Configuration.item_config[data.itemId]
        if itemConfig then
            elemsBinder.itemIcon.sprite = self.uiResLoaderCmptCache:LoadItem(itemConfig.icon)
            elemsBinder.itemIcon:SetNativeSize()
        end
        elemsBinder.itemIcon.transform.localScale = Vector3.one * 0.75
    elseif data.category == EnumDefine.Category.Title then
        local titleConfig = Configuration.title_config[data.itemId]
        if titleConfig then
            elemsBinder.itemIcon.sprite = self.uiResLoaderCmptCache:LoadTitle(data.itemId)
            elemsBinder.itemIcon:SetNativeSize()
        end
        elemsBinder.itemIcon.transform.localScale = Vector3.one * 0.5
    end

    elemsBinder.itemCntText.text = data.count

    elemsBinder.done:SetActive(self.data.status == LevelStatus.Done)
end

function M:OnShow(data)
    self.data = data
    self:UpdateView()
end

function M:UpdateView()
    if not self.data then
        return
    end

    local data = self.data

    CommonHelper.GameFlowLog("activity_ov_challenge_level_click", data.id)
    local levelConfig = Configuration.ov_level_config[data.id]
    local monsterConfig = Configuration.ov_monster_config[data.bossId]

    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.levelText.text = i18NStr[levelConfig.levelName]
    uiElemsBinder.descText.text = i18NStr[levelConfig.levelDesc]

    uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadSingleSprite("OVBattleBg", levelConfig.levelCover)
    uiElemsBinder.monster.sprite = self.uiResLoaderCmptCache:LoadSingleSprite("OVBattleMonster", monsterConfig.monsterResources)
    uiElemsBinder.monster:SetNativeSize()

    uiElemsBinder.hpSlider.value = data.currentHp / data.bossHp

    local status = data.status

    if status == LevelStatus.Unlock then
        local serverTime = CommonHelper.GetCurrSrvTime()
        local remainTime = data.stratTime - serverTime
        if remainTime > 0 then
            status = LevelStatus.Lock
        end
    end

    uiElemsBinder.battleButton:SetActive(status == LevelStatus.Unlock)
    uiElemsBinder.lockButton:SetActive(status == LevelStatus.Lock)

    local isGray = status ~= LevelStatus.Unlock
    uiElemsBinder.bg.material = isGray and self.grayMat or nil
    uiElemsBinder.monster.material = isGray and self.grayMat or nil

    if data.type == LevelType.EX then
        uiElemsBinder.hpText.text = string.format(i18NStr.act_ov_test_break, data.count)
    else
        local hpStr = CommonHelper.SplitNumberByChar(data.currentHp,3,",")
        uiElemsBinder.hpText.text = string.format(i18NStr.act_ov_test_hp, hpStr)
    end
    uiElemsBinder.hpText.gameObject:SetActive(status ~= LevelStatus.Done)
    uiElemsBinder.clear:SetActive(status == LevelStatus.Done)

    self.awardListView:UpdateListData(data.award)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.mask, self.OnClickClose)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.battleButton, self.OnBattleButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.lockButton, self.OnLockButtonClick)
end

function M:OnClickClose()
    self:Close()
end

function M:OnBattleButtonClick()
    if not self.data then
        return
    end

    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.OVCoin)
    if cnt <= 0 then
        CommonHelper.ShowTips(i18NStr.ov_monster_tips_1)
        return
    end

    UIHelper.ShowView(UIViewDef.OVBattle, self.data)
    self:Close()
end

function M:OnLockButtonClick()

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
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