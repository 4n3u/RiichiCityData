--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/9/26 10:53:58
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.friendModel = GameModules.ModelMgr:GetModel(EModelType.Friend)
    self.friend_data = nil
    self.remark_type = nil
end

function M:OnShow(friend_data,remark_type)
    self.friend_data = friend_data
    self.remark_type = remark_type
    if self.friend_data then
        local uiElemsBinder = self.uiElemsBinder
        -- FF984D
        local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,self.friend_data)
        local str = string.format(i18NStr.FRIEND_REMARK_FOR,show_nick_name)
        uiElemsBinder.content.text = str
        if self.friend_data.remark ~= nil and self.friend_data.remark ~= "" then
            uiElemsBinder.inputField.text = self.friend_data.remark
        end
    end
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.okBtn,self.OnClickOK)
    Event.AddSelfListener(self, InternalEvt.addFriendRemark, self.OnAddFriendRemark) 
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

--界面销毁
function M:OnDestroy()
end


function M:OnClose()
end

function M:OnClickClose()
    
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOK()
    local uiElemsBinder = self.uiElemsBinder
    local nickname_str = uiElemsBinder.inputField.text
    if nickname_str == "" then
        self.friendModel:addFriendRemark(self.friend_data.userID,nickname_str,self.remark_type)
    else
        -- 前後去空格
        if nickname_str ~= nil then
            nickname_str = FormatUtil.Trim(nickname_str)
        end

        if nickname_str == nil or nickname_str == "" then
            uiElemsBinder.inputField.text = ""
            return
        end
        local byte_count = self:GetStrByte(nickname_str)
        if byte_count > 16 then
            CommonHelper.ShowTips(i18NStr.FRIEND_REMARK_LIMIT)
            return
        end
        self.friendModel:addFriendRemark(self.friend_data.userID,nickname_str,self.remark_type)
    end
end

--计算实际上Byte是错误的
function M:GetStrByte(str1) 

    local count = 0
    local i = 1 
    while true do 
      local c = string.sub(str1,i,i)
      local b = string.byte(c)
     if b > 128 then
        i = i + 3
        count = count + 2
     else
         i = i + 1
         count = count + 1
     end
     if i > #str1 then
         break
     end
     end
     return count
 end

function M:OnAddFriendRemark(data,req_data)
    self:Close()
end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.FRIEND_REMARK_TIT
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_OK
    uiElemsBinder.placeholder.text = i18NStr.FRIEND_REMARK_HOLDER
end

return M
