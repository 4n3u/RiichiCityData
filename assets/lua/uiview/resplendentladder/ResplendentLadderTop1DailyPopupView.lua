-- 璀璨天梯每日第一名登录弹窗
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local M = class(UIViewBase)

local roleCardTable = {
    [10012] = "card_AU",
    [10016] = "card_jgl",
    [10024] = "card_yz",
    [10035] = "card_ruls",
    [10041] = "card_sz",
    [10048] = "card_vl",
    [10057] = "card_bpnx",
    [10066] = "card_lqy",
}

---@class ResplendentLadderTop1DailyPopupViewBinder
---@field image_title UnityEngine.UI.Image
---@field close UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field downTimeText UnityEngine.UI.Text
---@field roleNode UnityEngine.RectTransform
---@field roleCard UnityEngine.UI.Image
---@field nameText UnityEngine.UI.Text
---@field cvText UnityEngine.UI.Text
---@field ckButton UnityEngine.GameObject
---@field zmButton UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ResplendentLadderTop1DailyPopupViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.prefabLoader = PrefabLoader.new()
end

---@param popupData ResplendentLadderTop1DailyPopupData
function M:OnShow(popupData)
    self.popupData = popupData
    self.timerTable = TimerTable.new()
    self:RefreshRoleInfo()

    if self:RefreshCountDown() > 0 then
        self.countDownTimer = self.timerTable:Append(self.RefreshCountDown, 1, -1, self)
    end
end

function M:RefreshRoleInfo()
    local roleID = self.popupData.roleID
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.nameText.text = i18NStr["role_name_" .. roleID] or ""
    uiElemsBinder.cvText.text = "CV: " .. (i18NStr["role_cv_name_" .. roleID] or "")

    local cardName = roleCardTable[roleID]
    local cardSprite = cardName and self.uiResLoaderCmptCache:LoadAtlasSpr("ResplendentLadderTop1DailyPopup", cardName) or nil
    uiElemsBinder.roleCard.sprite = cardSprite
    uiElemsBinder.roleCard.gameObject:SetActive(cardSprite ~= nil)

    self:ClearRole()
    local skinID, model = 0, 0
    local resName = CommonHelper.GetSpineResName(roleID, skinID, model)
    local rolePrefab = self.prefabLoader:Load(EResType.Spine, resName, roleID, skinID, model, self.uiResLoaderCmptCache)
    if rolePrefab ~= nil then
        self.roleGo = FunctionUtil.newObject(rolePrefab, uiElemsBinder.roleNode)
    end

    uiElemsBinder.tipRole.text = string.format(i18NStr.DAZZLING_DREAMS_gacha_popup_text3, "<color=#FFE683>"..i18NStr["role_name_" .. roleID].."</color>")

    if roleID == 10012 then
        self.roleGo.transform.localScale = Vector3.New(0.4, 0.4, 0.4)
        self.roleGo.transform.anchoredPosition =  Vector2.New(-1008.8, -1537.7)
    elseif roleID == 10024 then
        self.roleGo.transform.anchoredPosition =  Vector2.New(-857, -1367.8)
    elseif roleID == 10035 then
        self.roleGo.transform.anchoredPosition =  Vector2.New(-894, -1867)
    elseif roleID == 10041 then
        self.roleGo.transform.localScale = Vector3.New(0.58, 0.58, 0.58)
        self.roleGo.transform.anchoredPosition =  Vector2.New(-623, -1178.4)
    elseif roleID == 10048 then
        self.roleGo.transform.anchoredPosition =  Vector2.New(-654.65, -1524)
    elseif roleID == 10057 then
        self.roleGo.transform.anchoredPosition =  Vector2.New(-32.4, -398.98)
    elseif roleID == 10066 then
        self.roleGo.transform.anchoredPosition =  Vector2.New(-39.7, -411)
    end
end

function M:ClearRole()
    if self.roleGo ~= nil then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
    end
end

function M:RefreshCountDown()
    local remainTime = CommonHelper.GetRemainTime(self.popupData.endTime)
    self.uiElemsBinder.downTimeText.text = i18NStr.DAZZLING_DREAMS_gacha_popup_text4.." "..DateUtil.FormateLeftTime3(remainTime)
    if remainTime <= 0 and self.countDownTimer then
        self.countDownTimer:Stop()
        self.countDownTimer = nil
    end
    return remainTime
end

function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.close, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.ckButton, self.OnClickCkButton)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.zmButton, self.OnClickZmButton)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickCkButton()
    ---@type ResplendentLadderModel
    local resplendentLadderModel = GameModules.ModelMgr:GetModel(EModelType.ResplendentLadderModel)
    if resplendentLadderModel:HasEnd() then
        GameModules.ModelMgr:GetModel(EModelType.Activity):activityList()
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.ResplendentLadderMain, true)
    self:Close()
end

function M:OnClickZmButton()
    UIHelper.ShowView(UIViewDef.Draw)
    self:Close()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)

    self.uiElemsBinder.image_title:SetNativeSize()
end

function M:OnClose()
    self:ClearRole()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.countDownTimer = nil
    self.popupData = nil
end

return M
