local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local DifficultyTextColor = {
    Unlock = Color.New(1, 1, 1),
    Lock = Color.New(0.6509804, 0.6509804, 0.6509804),
}

local RoleImgColor = {
    Unlock = Color.New(1, 1, 1),
    Lock = Color.New(180/255, 180/255, 180/255),
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    self.roleListView = SimpleListView.new(self.uiElemsBinder.roleListViewContent, self.uiElemsBinder.roleItem, self.OnInitRoleItem, self.OnUpdateRoleItem, self)
    self.difficultyListView = SimpleListView.new(self.uiElemsBinder.difficultyListViewContent, self.uiElemsBinder.difficultyItem, self.OnInitDifficultyItem, self.OnUpdateDifficultyItem, self)
end

function M:OnInitRoleItem(itemInfo, params, index)
end

function M:OnUpdateRoleItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder

    local roleId = data.roleId
    local roleInfo = self.playerModel:GetRoleInfoById(roleId)
    local isLock = not data.isHas

    elemsBinder.roleIcon.sprite = UIHelper.LoadBigHead(roleId, 0, nil, self.uiResLoaderCmptCache)
    elemsBinder.selected:SetActive(self.selectRoleId == roleId)
    elemsBinder.lockRoot:SetActive(isLock)

    elemsBinder.freeTips:SetActive(data.isLimited)
    elemsBinder.nameText.text = self.playerModel:GetRoleRealName(roleInfo)

    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnRoleItemClick, roleId)
end

function M:OnRoleItemClick(go, roleId)
    self:SetShowDifficultyDropDown(false)
    self:SetRole(roleId)
end

function M:OnInitDifficultyItem(itemInfo, params, index)
end

function M:OnUpdateDifficultyItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder

    elemsBinder.selected:SetActive(data.difficulty == self.selectedDifficulty)
    elemsBinder.lock:SetActive(data.isLock)
    elemsBinder.difficultyText.color = data.isLock and DifficultyTextColor.Lock or DifficultyTextColor.Unlock
    elemsBinder.difficultyText.text = string.format(self.transformerCardModel:GetLanguage("t_general_difficulty"), data.difficulty)

    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnDifficultyItemClick, data)
end

function M:OnDifficultyItemClick(go, data)
    if data.isLock then
        CommonHelper.ShowTips(self.transformerCardModel:GetLanguage("t_general_difficulty_lock_tips2"))
    else
        self:SetDifficulty(data.difficulty)
    end
end

function M:OnShow()
    self.isWaitStart = false
    self.selectRoleId = nil
    self.selectedDifficulty = nil
    self.transformerCardModel:transformerGameConfig()
end

function M:SetShowDifficultyDropDown(isShow)
    local uiElemsBinder = self.uiElemsBinder
    if isShow == nil then
        isShow = not uiElemsBinder.difficultyListView.activeSelf
    end
    uiElemsBinder.difficultyListView:SetActive(isShow)
    uiElemsBinder.difficultyButtonArrow.localScale = Vector3(1, isShow and 1 or -1, 1)
end

function M:SetDifficulty(difficulty)
    if self.selectedDifficulty == difficulty then
        return
    end

    self.selectedDifficulty = difficulty
    self.uiElemsBinder.difficultyButtonText.text = string.format(self.transformerCardModel:GetLanguage("t_general_difficulty"), difficulty)
    self.difficultyListView:ReloadDatas()
    self:SetShowDifficultyDropDown(false)
end

function M:SetRole(roleId)
    if self.selectRoleId == roleId then
        return
    end

    self.selectRoleId = roleId
    self:UpdateRoleInfo()
    self.uiElemsBinder.roleAnimRoot:Play("RoleAnimRoot", 0, 0)
    self.roleListView:ReloadDatas()
end

function M:UpdateRoleInfo()
    local uiElemsBinder = self.uiElemsBinder

    local isSelected = self.selectRoleId ~= nil

    uiElemsBinder.noSelectedTips:SetActive(not isSelected)
    uiElemsBinder.roleInfo:SetActive(isSelected)

    if not isSelected then
        uiElemsBinder.noStartButton:SetActive(true)
        uiElemsBinder.startButton:SetActive(false)
        return
    end

    local data = self.roleDict[self.selectRoleId]
    local roleInfo = self.playerModel:GetRoleInfoById(data.roleId)
    local isLock = not data.isHas

    uiElemsBinder.roleText.text = self.playerModel:GetRoleRealName(roleInfo)

    local desKey = "t_char_des_" .. data.talent
    if self.transformerCardModel:IsTalentCanChangePushCardType(data.talent) then
        desKey = desKey .. "_1"
    end
    uiElemsBinder.roleDesText.text = self.transformerCardModel:GetLanguage(desKey)

    uiElemsBinder.notHaveTips:SetActive(isLock)
    uiElemsBinder.noStartButton:SetActive(isLock)
    uiElemsBinder.startButton:SetActive(not isLock)

    UIHelper.LoadRoleImg(self.selectRoleId, 0, nil, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Role)
    self.uiElemsBinder.roleImg.color = isLock and RoleImgColor.Lock or RoleImgColor.Unlock

    if isLock then
        if roleInfo.source == EnumDefine.RoleSource.Draw or roleInfo.isCanGet then
            uiElemsBinder.goGetButton:SetActive(true)
            uiElemsBinder.getStateText.text = nil
        else
            uiElemsBinder.getStateText.text = i18NStr["role_source_" .. roleInfo.source]
            uiElemsBinder.goGetButton:SetActive(false)
        end
    end
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.transformerGameConfig, self.OnTransformerGameConfig)
    Event.AddSelfListener(self, NetEvt.transformerGameCreate, self.OnTransformerGameCreate)
    Event.AddSelfListener(self, NetEvt.getRoleInfo, self.OnGetRoleInfo)

    Event.AddSelfListener(self, InternalEvt.transformer_init_game_data, self.OnTransformerInitGameData)

    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.backButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.difficultyButton, self.OnDifficultyButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.mask, self.OnMaskClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.noStartButton, self.OnNoStartButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.startButton, self.OnStartButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.goGetButton, self.OnGoGetButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.homeButton, self.OnHomeButtonClick)
end

function M:OnHomeButtonClick()
    self.transformerCardModel:BackToHome()
end

function M:OnDifficultyButtonClick()
    self:SetShowDifficultyDropDown()
end

function M:OnMaskClick()
    self:SetShowDifficultyDropDown(false)
end

function M:OnNoStartButtonClick()
    self:SetShowDifficultyDropDown(false)
end

function M:OnStartButtonClick()
    self.transformerCardModel:transformerGameCreate(self.selectRoleId, self.selectedDifficulty)
end

function M:OnGoGetButtonClick()
    if not self.selectRoleId then
        return
    end

    local roleInfo = self.playerModel:GetRoleInfoById(self.selectRoleId)

    if roleInfo.source == EnumDefine.RoleSource.Draw or roleInfo.isCanGet then
        ---@type ShopModel
        local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
        shopModel:JumpToHaveRolePool(roleInfo.roleID)
    end
end

function M:OnTransformerInitGameData()
    if not self.isWaitStart then
        return
    end

    if self.transformerCardModel:IsOnGame() then
        UIHelper.ShowView(UIViewDef.TransformerCardMain)
    end
    self:Close()
end

function M:OnTransformerGameCreate(data)
    self.isWaitStart = true
    self.transformerCardModel:InitGameData()
end

function M:OnGetRoleInfo(data)
    self.transformerCardModel:transformerGameConfig()
end

function M:OnTransformerGameConfig(data)
    self.roleDict = {}
    local roleList = {}
    for i, v in ipairs(data.roleList) do
        self.roleDict[v.roleId] = v
        table.insert(roleList, v)
    end

    table.sort(roleList, function(a, b)
        if a.canUseLimited ~= b.canUseLimited then
            return a.canUseLimited
        elseif a.isHas ~= b.isHas then
            return a.isHas
        else
            local confA = Configuration.role_config[a.roleId]
            local confB = Configuration.role_config[b.roleId]
            return confA.sort < confB.sort
        end
    end)

    --self.selectRoleId = nil
    self:UpdateRoleInfo()
    self.roleListView:UpdateListData(roleList)

    local difficultyList = {}
    for i = data.allMaxDifficulty or 1, 1, -1 do
        table.insert(difficultyList, {
            difficulty = i,
            isLock = i > data.maxDifficulty,
        })
    end
    if not self.selectedDifficulty then
        self:SetDifficulty(data.recentDifficulty)
    end

    self.difficultyListView:UpdateListData(difficultyList)

    self:SetShowDifficultyDropDown(false)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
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
