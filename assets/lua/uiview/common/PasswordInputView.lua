--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/26 16:59:44
    Comment: 6位密码输入框
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local needReturnKeyInput = csharp.Application.platform == csharp.RuntimePlatform.WindowsPlayer or csharp.Application.isEditor or csharp.Application.platform == csharp.RuntimePlatform.OSXPlayer or csharp.Application.platform == csharp.RuntimePlatform.LinuxPlayer


function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(cb_fun, cancle_cb_fun)
    self.timerTable = TimerTable.new()
    self.cb_fun = cb_fun
    self.cancle_cb_fun = cancle_cb_fun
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
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self,uiElemsBinder.btnDel,self.OnClickDele)
    UITools.AddSelfClickHandle(self,uiElemsBinder.btnClean,self.OnClickClean)

    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local numBtns = uiElemsBinder.numBtn
    for idx,ele in pairs(numBtns) do
        UITools.AddSelfClickHandle(self,ele,self.OnClickNum,idx)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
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

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickOk()
    local roomNum = self.uiElemsBinder.numInput.text
    if roomNum == "" or #roomNum < 6 then
        CommonHelper.ShowTips(i18NStr.PASSWORD_INPUT_ERR)
        return
    end

    if self.cb_fun ~= nil then
        self.cb_fun(roomNum)
        self.uiElemsBinder.numInput.text = ""
    end
    --self:Close()
end

function M:OnClickClose()
    local cancle_cb_fun = self.cancle_cb_fun
    if cancle_cb_fun ~= nil then
        cancle_cb_fun()
    end
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title_txt.text = i18NStr.PASSWORD_INPUT_TITLE
    uiElemsBinder.ok_text.text = i18NStr.COMMON_NAME_QUEREN
    uiElemsBinder.cleanTxt.text = i18NStr.FRIEND_ROOM_BTN_CLEAR
    uiElemsBinder.placeholder.text= i18NStr.TOURNAMENT_LOBBY_CODE_TIP
end

return M
