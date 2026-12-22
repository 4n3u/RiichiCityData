--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/21 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.prefabLoader = PrefabLoader.new()
    self.sign_data            = nil
    self.sign_cfg             = nil
end

function M:OnShow(cfg,sign_data)
    self.sign_data = sign_data
    self.sign_cfg  = cfg 
    self:RefreshDisplay()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
   
end

--界面销毁
function M:OnDestroy()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:RefreshDisplay()

    local uiElemsBinder = self.uiElemsBinder
    local sign_data = self.sign_data
    local title = ""
    local desc = ""
    local color = Color.New(1,1,1)
    if sign_data.isSigned then
        title = i18NStr.ai_study_academy_clockin_popup_btn_yes
        desc = i18NStr.ai_study_academy_clockin_popup_yes_text
        color = Color.New(255 / 255,121 / 255,28 / 255)
    else
        title = i18NStr.ai_study_academy_clockin_popup_btn_no
        desc = i18NStr.ai_study_academy_clockin_popup_no_text
        color = Color.New(170 / 255,166 / 255,158 / 255)
    end


    uiElemsBinder.dayTxt.color = color
    uiElemsBinder.okTxt.text = title
    uiElemsBinder.stateContent.text = desc

    uiElemsBinder.dayNumberStyle1.text = ""
    uiElemsBinder.dayNumberStyle2.text = ""
    uiElemsBinder.dayNumberStyle3.text = ""

    if sign_data.isSigned then
        local is_ten = false
        if is_ten then
            uiElemsBinder.dayNumberStyle3.text = sign_data.count
        else
            uiElemsBinder.dayNumberStyle2.text = sign_data.count
        end
        uiElemsBinder.fireIconSigned:SetActive(true)
        uiElemsBinder.fireIconUnSigned:SetActive(false)
    else
        uiElemsBinder.dayNumberStyle1.text = sign_data.count
        uiElemsBinder.fireIconSigned:SetActive(false)
        uiElemsBinder.fireIconUnSigned:SetActive(true)
    end
    local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyState",self.sign_cfg.bigicon)
    local show_ct = i18NStr[self.sign_cfg.content]
    uiElemsBinder.stateIcon.sprite = spr
    uiElemsBinder.stateIcon:SetNativeSize()
    uiElemsBinder.msg.text = show_ct

    --local spine
    local role_prfab = self.prefabLoader:Load(EResType.NormalSpine, self.sign_cfg.spine_name)
    local go  = FunctionUtil.newObject(role_prfab, uiElemsBinder.stateNode.transform)
    go.transform.localPosition = Vector3.New(self.sign_cfg.pos.x,self.sign_cfg.pos.y,self.sign_cfg.pos.z)
end

function M:OnClickOk()
    local sign_data = self.sign_data
    if sign_data.isSigned then
        Event.Brocast(InternalEvt.mahjong_study_tosign)
    end
    self:OnClickClose()
end



function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.keepTxt.text = i18NStr.ai_study_academy_clockin_popup_total
    uiElemsBinder.dayTxt.text = i18NStr.ai_study_academy_clockin_popup_days
end

return M
