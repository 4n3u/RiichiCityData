--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/11/17 10:11:30
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local M = class(UIViewBase)

local colors = {
    Color.New(52 / 255, 114 / 255, 159 / 255, 1),
    Color.New(52 / 255, 114 / 255, 159 / 255, 1),
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    local uiElemsBinder = self.uiElemsBinder
    self.email_comp = MultiToggleComp.new(uiElemsBinder.toggles, 1,colors, self.OnClickEmail, self)
    self.types_comp = MultiToggleComp.new(uiElemsBinder.types, 1,colors, self.OnClickType, self)
    self.email_type = 1
    self.export_type = 1
    self.bind_email  = ""
    self.limit_num = 1
end

function M:OnShow(limit_num)

    self.export_type = csharp.PlayerPrefs.GetInt(PrefsKey.EXPORT_TB_TYPE_SET,1)

    self.limit_num = limit_num or 1
    local uiElemsBinder = self.uiElemsBinder
    local user_data =  self.playerModel:GetUserData()
    if user_data and user_data.email and user_data.email ~= "" then  
        self.email_type  = 1
        uiElemsBinder.myEmail:SetActive(true)
        self.bind_email = user_data.email
        local began = string.sub(self.bind_email,1,3)
        local atIdx = string.find(self.bind_email,"@")
        local endstr = string.sub(self.bind_email,atIdx,#self.bind_email)
        local show_mail = began.."***"..endstr
        uiElemsBinder.name_txt1.text = string.format(i18NStr.ACCOUNT_BIND_EMAIL,show_mail)
    else
        self.email_type = 2
        uiElemsBinder.myEmail:SetActive(false)
    end
    self.email_comp:SetSelect(self.email_type)
    self.types_comp:SetSelect(self.export_type)
    uiElemsBinder.name_txt2.text = i18NStr.OTHER_EMAIL
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.okBtn,self.OnClickOk)    
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.exportSelfRank, self.OnExportselfRank)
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

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickEmail(idx)
    self.email_type = idx
end

function M:OnClickType(idx)
    self.export_type = idx
    csharp.PlayerPrefs.SetInt(PrefsKey.EXPORT_TB_TYPE_SET,self.export_type)
end

function M:OnClickOk()
    local uiElemsBinder = self.uiElemsBinder
    local content = ""
    if self.email_type == 1 then
        content = self.bind_email
    else
        content = uiElemsBinder.inputField.text
    end

    local format = 0 --xlsx
    if self.export_type == 2 then
        format = 1 --csv
    end
    if string.match(content,"[A-Za-z0-9%.%%%+%-]+@[A-Za-z0-9%.%%%+%-]+%.%w%w%w?%w?") then
        local cur_enter_build_data = self.matchModel:GetCurBuildData()

        if cur_enter_build_data then
            local lang = LocalizationUtil.GetLanguageCode()
           if LocalizationUtil.GetLanguage() == LanguageType.Korean then
              lang = "ko"
           end
           self.matchModel:exportSelfRank(content,cur_enter_build_data.matchID,cur_enter_build_data.classifyID,lang,cur_enter_build_data.matchInfo.name,self.limit_num,format)
        end
    else
        CommonHelper.ShowTips(i18NStr.EMAIL_STYLE_ERROR)
    end
end


function M:OnExportselfRank(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.normal:SetActive(false)
    uiElemsBinder.done.gameObject:SetActive(true)
    local email = req_data.email
    local began = string.sub(email,1,3)
    local atIdx = string.find(email,"@")
    local endstr = string.sub(email,atIdx,#email)
    local show_mail = began.."***"..endstr
    local str1 = string.format(i18NStr.TABLE_EXPORT_CFG,show_mail)
    local str2 = i18NStr.EMAIL_MISS_CFG
    uiElemsBinder.done.text = str1.."\n"..str2
end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.askStyle.text = i18NStr.TABLE_SEND_WHERE_NEW_1
    uiElemsBinder.askTxt.text = i18NStr.TABLE_SEND_WHERE_NEW_2
    uiElemsBinder.okTxt.text = i18NStr.SEND_REQ_TXT
    uiElemsBinder.title.text = i18NStr.EXPORT_TABLE
end

return M
