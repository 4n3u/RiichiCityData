local UIViewBase = require "Modules/UIView/UIViewBase"

local MAX_ROOM_ID_LEN = 6

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    ---@type AK2PModel
    self.ak2pModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)

    self.roomId = ""
end

function M:OnShow(data)
end

function M:AddNum(num)
    local len = #self.roomId
    if len >= MAX_ROOM_ID_LEN then
        return
    end
    self.roomId = self.roomId .. num
    self:RefreshInput()
end

function M:DelNum()
    local len = #self.roomId
    if len <= 0 then
        return
    end
    self.roomId = string.sub(self.roomId,1,len - 1)
    self:RefreshInput()
end

function M:ClearNum()
    self.roomId = ""
    self:RefreshInput()
end

function M:RefreshInput()
    local uiElemsBinder = self.uiElemsBinder
    local len = #self.roomId
    uiElemsBinder.inputTips:SetActive(len <= 0)
    uiElemsBinder.code:SetActive(len > 0)
    uiElemsBinder.codeText.text = self.roomId
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.backBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.createBtn, self.OnCreateBtnClick)

    for i, v in ipairs(uiElemsBinder.numBtns) do
        local num = i - 1
        UITools.AddSelfClickHandleSafe(self, v, self.OnNumBtnClick, num)
    end

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.clearBtn, self.OnClearBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.deleteBtn, self.OnDeleteBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.joinBtn, self.OnJoinBtnClick)

    Event.AddSelfListener(self, NetEvt.createAkFriendRoom, self.OnCreateAkFriendRoom)
end

function M:OnClickClose()
    self:Close()
end

function M:OnCreateBtnClick()
    UIHelper.ShowView(UIViewDef.AK2PRoomSetting, true)
end

function M:OnNumBtnClick(go, num)
    self:AddNum(num)
end

function M:OnClearBtnClick()
    self:ClearNum()
end

function M:OnDeleteBtnClick()
    self:DelNum()
end

function M:OnJoinBtnClick()
    local len = #self.roomId
    if len < MAX_ROOM_ID_LEN then
        return
    end

    self.ak2pModel:enterAkFriendRoom(self.roomId)
end

function M:OnCreateAkFriendRoom(data)
    self.ak2pModel:enterAkFriendRoom(data)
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