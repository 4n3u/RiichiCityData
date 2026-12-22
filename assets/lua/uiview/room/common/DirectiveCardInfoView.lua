--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/3/12 14:47:37
    Comment     : 补牌
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local DirectiveCardBase = require "UIView/Room/Common/DirectiveCardBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:OnInit(viewGo)

    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.origin_card = DirectiveCardBase.new(uiElemsBinder.originCardGo,self.uiResLoaderCmptCache,self)
    self.atk_card = DirectiveCardBase.new(uiElemsBinder.atkCardGo,self.uiResLoaderCmptCache,self)
    self.directiveMiddleModel = GameModules.ModelMgr:GetModel(EModelType.DirectiveMiddleModel)
    self.look_data = nil
    self.atk_data = nil
    self.iscenter_pos = nil
end

function M:OnShow(look_data,atk_data,iscenter_pos)
    self.look_data = look_data
    self.atk_data = atk_data
    self.iscenter_pos = iscenter_pos
    if self.look_data == nil then
        self:Close()
        return
    end
    self:SetCenter()
    self:RefreshBaseInfo()
end

function M:SetCenter()
    if self.iscenter_pos then
        self.uiElemsBinder.originNode.transform:SetParent(self.uiElemsBinder.centerLayout.transform)
        self.uiElemsBinder.exNodeOrgin.transform:SetParent(self.uiElemsBinder.centerLayout.transform)
        self.uiElemsBinder.maskRay.gameObject:SetActive(false)
        self.uiElemsBinder.maskBlack:SetActive(true)
    else
        self.uiElemsBinder.exNodeOrginRtf.anchoredPosition = cache_vec3:Set(50,-228,0)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.maskRay.onPointEvent = function()
        self:OnClickClose()
    end
    UITools.AddSelfClickHandle(self, uiElemsBinder.maskBlack, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.origin_card then
        self.origin_card:Destroy()
    end
    if self.atk_card then
        self.atk_card:Destroy()
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

function M:RefreshBaseInfo()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.atkArrow:SetActive(false)
    self.origin_card:SetActive(true)
    self.origin_card:PlayAnim(EnumDefine.DirCardAnimType.CardInfo)
    if self.look_data.trap then
        self.origin_card:SetTrapDisplay()
    else
        self.origin_card:SetCardDisplay(self.look_data)
    end
    --origin卡牌的扩展信息
    local ex_origin_list = self.origin_card:GetExInfoCfg()
    if ex_origin_list and #ex_origin_list > 0 and self.atk_data == nil then
        uiElemsBinder.exNodeOrgin:SetActive(true)
        self:RefreshExInfo(uiElemsBinder.ext_list,ex_origin_list)
    end

    if self.atk_data then
        self.atk_card:SetActive(true)
        self.atk_card:PlayAnim(EnumDefine.DirCardAnimType.CardInfo)
        if self.atk_data.trap then
            self.atk_card:SetTrapDisplay()
        else
            self.atk_card:SetCardDisplay(self.atk_data)
        end
        uiElemsBinder.atkArrow:SetActive(true)
    end
end

function M:RefreshExInfo(go_list,ex_list)
    for idx,go in ipairs(go_list or {}) do
        local data = ex_list[idx]
        if data then
            go:SetActive(true)
            local elemsbinder = CommonHelper.GetUIElemBinder(go)
            elemsbinder.title.text = i18NStr[data.title]
            elemsbinder.content.text = i18NStr[data.content]
        else
            go:SetActive(false)
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
