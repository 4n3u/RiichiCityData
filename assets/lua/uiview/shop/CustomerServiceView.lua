
--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/5/29 14:29:12
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local LinkType = {
    KaoKao   = 1,
    WhatsApp = 2,
    QQ       = 3,
    Discord  = 4,
    Line     = 5,
    Email    = 6,
    Customer = 7,
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.item_eles = {}
    for k,v in pairs(uiElemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(v)
        table.insert(self.item_eles,ele)
    end
end

function M:OnShow()
    self:InitBtnState()
    self:ShowBtnsByLan()
    local redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    --强制
    redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.SeniorAssistant})  
    CommonHelper.GameFlowLog("shop2_bank_voucher_VIPCS__display")
end

function M:InitBtnState()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.qQBtn:SetActive(false)
    uiElemsBinder.discordBtn:SetActive(false)
    uiElemsBinder.emailBtn:SetActive(false)
    uiElemsBinder.lineBtn:SetActive(false)
    uiElemsBinder.kakaoBtn:SetActive(false)
    uiElemsBinder.whatBtn:SetActive(false)
end

function M:ShowBtnsByLan()

    local uiElemsBinder = self.uiElemsBinder
    local lan_type = LocalizationUtil.GetLanguage()
    --简中
    if lan_type == LanguageType.ChineseSimplified then
        uiElemsBinder.qQBtn:SetActive(true)
        uiElemsBinder.emailBtn:SetActive(true)
        uiElemsBinder.customerBtn:SetActive(true)
    end

    --繁中
    if lan_type == LanguageType.ChineseTraditional then
        uiElemsBinder.discordBtn:SetActive(true)
        uiElemsBinder.emailBtn:SetActive(true)
        uiElemsBinder.customerBtn:SetActive(true)
    end

    --英语
    if lan_type == LanguageType.English then
        uiElemsBinder.discordBtn:SetActive(true)
        uiElemsBinder.emailBtn:SetActive(true)
        uiElemsBinder.customerBtn:SetActive(true)
    end

    --韩语
    if lan_type == LanguageType.Korean then
        uiElemsBinder.kakaoBtn:SetActive(true)
        uiElemsBinder.emailBtn:SetActive(true)
        uiElemsBinder.customerBtn:SetActive(true)
        uiElemsBinder.discordBtn:SetActive(true)
    end

    --日语
    if lan_type == LanguageType.Japanese then
        uiElemsBinder.discordBtn:SetActive(true)
        uiElemsBinder.emailBtn:SetActive(true)
        uiElemsBinder.customerBtn:SetActive(true)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.kakaoBtn, self.OnClickLink,LinkType.KaoKao)
    UITools.AddSelfClickHandle(self, uiElemsBinder.whatBtn, self.OnClickLink,LinkType.WhatsApp)
    UITools.AddSelfClickHandle(self, uiElemsBinder.qQBtn, self.OnClickLink,LinkType.QQ)
    UITools.AddSelfClickHandle(self, uiElemsBinder.discordBtn, self.OnClickLink,LinkType.Discord)
    UITools.AddSelfClickHandle(self, uiElemsBinder.lineBtn, self.OnClickLink,LinkType.Line)
    UITools.AddSelfClickHandle(self, uiElemsBinder.emailBtn, self.OnClickLink,LinkType.Email)
    UITools.AddSelfClickHandle(self, uiElemsBinder.customerBtn, self.OnClickLink,LinkType.Customer)


    for k,ele in pairs(self.item_eles or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickGoods,k)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickGoods(go,idx)
    if idx == 1 then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 30417, num = 1}, go.transform.position)
    else
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, 13012, go.transform.position)
    end
   
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickLink(go,link_type)
    local lan_type = LocalizationUtil.GetLanguage()
    if link_type == LinkType.KaoKao then
        local kaokao_url = "riichicitydora"
        csharp.NativeBridge.CopyTextToClipboard(kaokao_url)
        CommonHelper.ShowTips(i18NStr.VIP_CUSTOMER_SERVICE_PROMPT_2)
        CommonHelper.GameFlowLog("shop2_bank_voucher_VIPCS__Chatsoftware_click",4)
    end

    if link_type == LinkType.WhatsApp then
        local whatsapp_url = "https://wa.me/+85295196382"
        local what_code = "+852 95196382"
        csharp.NativeBridge.CopyTextToClipboard(what_code)
        csharp.Application.OpenURL(whatsapp_url)
        CommonHelper.GameFlowLog("shop2_bank_voucher_VIPCS__Chatsoftware_click",3)
    end

    if link_type == LinkType.QQ then
        local qq_url = "3802654531"
        csharp.NativeBridge.CopyTextToClipboard(qq_url)
        CommonHelper.ShowTips(i18NStr.VIP_CUSTOMER_SERVICE_PROMPT_1)
        CommonHelper.GameFlowLog("shop2_bank_voucher_VIPCS__Chatsoftware_click",0)
    end

    if link_type == LinkType.Discord then
        local discord_id = "doradoraassistant"
        local discord_url = "https://discordapp.com/users/1239843639144878103"
        if lan_type == LanguageType.Japanese then
            discord_id = "ashisutanto076"
            discord_url = "https://discordapp.com/users/1259696636687290461"
        end
        if lan_type == LanguageType.ChineseTraditional then
            discord_id = "doracn"
            discord_url = "https://discordapp.com/users/1466378070402535444"
        end
        csharp.NativeBridge.CopyTextToClipboard(discord_id)
        csharp.Application.OpenURL(discord_url)
        CommonHelper.ShowTips(i18NStr.VIP_CUSTOMER_SERVICE_PROMPT_3)
        CommonHelper.GameFlowLog("shop2_bank_voucher_VIPCS__Chatsoftware_click",2)
    end

    if link_type == LinkType.Line then
        local line_code = "john1965"
        local line_url = "https://line.me/ti/p/ksA2hlLPMn"
        csharp.NativeBridge.CopyTextToClipboard(line_code)
        csharp.Application.OpenURL(line_url)
        CommonHelper.GameFlowLog("shop2_bank_voucher_VIPCS__Chatsoftware_click",1)
    end

    if link_type == LinkType.Email then
        local email_url = "doradora@mahjong-jp.com"
        csharp.NativeBridge.CopyTextToClipboard(email_url)
        CommonHelper.ShowTips(i18NStr.NOTICE_COPY_EMAIL_TIPS)
        CommonHelper.GameFlowLog("shop2_bank_voucher_VIPCS__Chatsoftware_click",5)
    end

    if link_type == LinkType.Customer then
        self:Close()
        UIHelper.ShowView(UIViewDef.CustomerSystem)
        CommonHelper.GameFlowLog("common_online_assistant_icon_click",2)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.tipTxt.text = i18NStr.VIP_CUSTOMER_SERVICE_CONTENT_2
    uiElemsBinder.servesTxt.text = AppInfo.Channel == ChannelName.dmm and i18NStr.VIP_CUSTOMER_SERVICE_CONTENT_DMM or i18NStr.VIP_CUSTOMER_SERVICE_CONTENT_1
    uiElemsBinder.descTxt.text = i18NStr.VIP_CUSTOMER_SERVICE_CONTENT_0

    if LocalizationUtil.GetLanguage() == LanguageType.Korean then
        uiElemsBinder.servesTxt.fontSize = 28
        uiElemsBinder.descTxt.fontSize = 36
    else
        uiElemsBinder.servesTxt.fontSize = 30
        uiElemsBinder.descTxt.fontSize = 34
    end
    uiElemsBinder.customerName.text = i18NStr.ASSISTANT_ENTRANCE_1

    local names = {i18NStr.item_name_30417,i18NStr.title_name_13012}
    for k,ele in pairs(self.item_eles or {}) do
        ele.name.text = names[k]
    end
end

return M
