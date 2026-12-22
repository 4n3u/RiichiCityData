--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/23 16:40:38
    Comment: 新手起名
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
end

function M:OnShow()
    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.guideModel = guideModel
    CommonHelper.GameFlowLog("guide_welcome_name_popup_display")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    Event.AddSelfListener(self, NetEvt.updateNickname, self.OnUpdateNickname)

    uiElemsBinder.inputFieldEvent.luaFunc = function()
        CommonHelper.GameFlowLog("guide_welcome_name_click")
    end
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

function M:OnClickOk()

    CommonHelper.GameFlowLog("guide_welcome_name_ok_click")
    local nickname_str = self.uiElemsBinder.inputField.text
    -- 前後去空格
    if nickname_str ~= nil then
        nickname_str = FormatUtil.Trim(nickname_str)
    end
    
    if nickname_str == nil or nickname_str == "" then
        CommonHelper.ShowTips(i18NStr.CHANGENAME_TIPS_INPUT_ERR)
        return
    end

    local byte_count = self:GetStrByte(nickname_str)
    if byte_count > 16 then
        CommonHelper.ShowTips(i18NStr.CHANGENAME_INPUT_DEFAULT)
        return
    end

    -- self.guideModel:GoToNextStep()
    GameModules.ModelMgr:GetModel(EModelType.Player):updateNickname(nickname_str, true)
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
 
function M:OnUpdateNickname(success, data, req_data)
    if success then
        self:OnClickClose()
        self.guideModel:GoToNextStep()
    else
        if data and data.code then
            self.uiElemsBinder.errorTips.text = i18NStr["error_code_"..data.code] 
            CommonHelper.GameFlowLog("guide_welcome_name_error_code",data.code)
        end
        self.uiElemsBinder.errorTips.gameObject:SetActive(true)
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.inputField.placeholder.text = i18NStr.CHANGENAME_INPUT_DEFAULT
    uiElemsBinder.subTxt.text = i18NStr.guide_new_naming_desc
    uiElemsBinder.makeConfigTxt.text = i18NStr.guide_new_naming_tips


end

return M
