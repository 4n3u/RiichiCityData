--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/3/29 11:33:09
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)
local needReturnKeyInput = csharp.Application.platform == csharp.RuntimePlatform.WindowsPlayer or csharp.Application.isEditor or csharp.Application.platform == csharp.RuntimePlatform.OSXPlayer or csharp.Application.platform == csharp.RuntimePlatform.LinuxPlayer


function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnInitChildView()
    local tmpUIElemsBinder = self.uiElemsBinder
    self.topCurrencyView = self:CreateChildView(nil, UISubViewDef.TopCurrency, tmpUIElemsBinder.rTPanel)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.friendRoomModel = GameModules.ModelMgr:GetModel(EModelType.FriendRoom)
    --是否是第一次进入
    local isFirstEnter = self.friendRoomModel:CheckIsFirstEnter()
    if isFirstEnter then
       self:OnClickCreateTip()
       self.friendRoomModel:SetNotFirstEnter()
    end
    self.topCurrencyView:Show()

    --pc 支持enter
    if needReturnKeyInput then
        self.timerTable:Append(function()
            local show1 = GameModules.UIMgr:IsViewShow(UIViewDef.FriendRoomCreate.viewName)
            local show2 = GameModules.UIMgr:IsViewShow(UIViewDef.GameSet.viewName)
            if csharp.Input.GetKeyUp(csharp.KeyCode.Return) and show2 == false and show1 == false then
                self:OnClickOK()
            end
         end, 0,-1)
    end

    --移动端隐藏输入
    local is_android = csharp.Application.platform == csharp.RuntimePlatform.Android
    local is_ios = csharp.Application.platform == csharp.RuntimePlatform.IPhonePlayer
    if is_android or is_ios then
        self.uiElemsBinder.numInput.interactable = false
    else
        self.uiElemsBinder.numInput.interactable = true
    end   
    --请求规则
    self.friendRoomModel:getFriendMatchRule()

    --请求默认规则
    local default_rules = self.friendRoomModel:GetDefaultRules()
    if default_rules == nil then
        self.friendRoomModel:getFriendMatchDefaultRule()
    end
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.ruleTipsBtn, self.OnClickRuleTipsBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.createBtn,self.OnClickCreate)
    UITools.AddSelfClickHandle(self,uiElemsBinder.createTipBtn,self.OnClickCreateTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.roomTipBtn,self.OnClickRoomTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.btnDel,self.OnClickDele)
    UITools.AddSelfClickHandle(self,uiElemsBinder.btnClean,self.OnClickClean)
    UITools.AddSelfClickHandle(self,uiElemsBinder.okBtn,self.OnClickOK)
    UITools.AddSelfClickHandle(self,uiElemsBinder.publicRoomBtn,self.OnClickPublickRoom)
    UITools.AddSelfClickHandle(self,uiElemsBinder.btn_lobby,self.OnBackLobby)


    local numBtns = uiElemsBinder.numBtn 
    for idx,ele in pairs(numBtns) do
        UITools.AddSelfClickHandle(self,ele,self.OnClickNum,idx)
    end

    Event.AddSelfListener(self,InternalEvt.getFriendMatchRule,self.OnGetFriendMatchRule)
end

function M:OnBackLobby()
    self:Close();
    UIHelper.HideView(UIViewDef.SelfBuildMain);
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    GameModules.ModelMgr:GetModel(EModelType.NewCaptainTaskModel):SetCPUGuide(false);
    UIHelper.ShowView(UIViewDef.SelfBuildMain);
    self:Close()
end

function M:OnClickRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.Friend)
end

function M:OnClickCreate()
    local default_rules = self.friendRoomModel:GetDefaultRules()
    if default_rules == nil then
        return
    end
    local aim_rule = self.friendRoomModel:GetLastCreateRule()
    UIHelper.ShowView(UIViewDef.FriendRoomCreate,aim_rule)
end

function M:OnClickRoomTip()
    CommonHelper.ShowNormalTips(i18NStr.FREIND_ROOM_JOIN_TIP)
end

function M:OnClickCreateTip()
    CommonHelper.ShowNormalTips(i18NStr.FREND_ROOM_CREATE_TIP)
end

function M:OnClickNum(go,idx)
    local num = idx - 1
    local txt = self.uiElemsBinder.numInput.text
    txt = txt..num
    self.uiElemsBinder.numInput.text = tostring(txt)
end

function M:OnClickDele()

    local txt = self.uiElemsBinder.numInput.text
    if txt == "" then
        return 
    end
    local endstr = string.sub(txt,1,#txt - 1)
    self.uiElemsBinder.numInput.text = endstr
end

function M:OnClickClean()

  self.uiElemsBinder.numInput.text = ""
end

function M:OnClickOK()

    local roomNum = self.uiElemsBinder.numInput.text
    if roomNum == "" or #roomNum < 6 then
        CommonHelper.ShowTips(i18NStr.PLEASE_INPUT_TRUE_NUM)
        return 
    end
    self.friendRoomModel:enterFriendMatch(roomNum)
end

function M:OnClickPublickRoom()
 
    UIHelper.ShowView(UIViewDef.FriendRoomPublic)
end

function M:OnClose()

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnGetFriendMatchRule(rules,req_data)

end


--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder,self.uiResLoaderCmptCache)
    uiElemsBinder.ok_text.text = i18NStr.FRIEND_ROOM_JOIN_TITLE
    uiElemsBinder.placeholder.text= i18NStr.INPUT_ROOM_NUM_ADN_JOIN
    uiElemsBinder.title.text = i18NStr.FRIEND_ROOM_TITLE
    uiElemsBinder.cleanTxt.text = i18NStr.FRIEND_ROOM_BTN_CLEAR
    uiElemsBinder.publicRoomTxt.text = i18NStr.FRIEND_ROOM_PUBLIC_BUTTON
end

return M
