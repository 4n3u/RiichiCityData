--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/05 14:31:59
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)
local ColorWhite = Color.New(1,1,1,1)

local ClipColor = {
    Pink   = Color.New(248 / 255,193 / 255,218 / 255,1),
    Red    = Color.New(219 / 255,153 / 255,153 / 255,1),
    Grey   = Color.New(197 / 255,197 / 255,197 / 255,1),
    Green  = Color.New(185 / 255,245 / 255,211 / 255,1),
    Yellow = Color.New(255 / 255,248 / 255,190 / 255,1),
    Gold   = Color.New(255 / 255,213 / 255,153 / 255,1),
    Purple = Color.New(212 / 255,195 / 255,245 / 255,1),
    Blue   = Color.New(175 / 255,222 / 255,240 / 255,1),
}

local ClipSprite = {
    Pink   = "center_majiang_bianse_1",
    Red    = "center_majiang_bianse_2",
    Grey   = "center_majiang_bianse_3",
    Green  = "center_majiang_bianse_4",
    Yellow = "center_majiang_bianse_5",
    Gold   = "center_majiang_bianse_6",
    Purple = "center_majiang_bianse_7",
    Blue   = "center_majiang_bianse_8"
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.card_eles            = {}
    self.skill_eles           = {}
    self.select_card_idx      = nil
    self.select_skill_idx     = nil
    for k, go in pairs(uiElemsBinder.cards or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.selectBg:SetActive(false)
        ele.frame.color = ColorWhite
        table.insert(self.card_eles,ele)
    end
    for k, go in pairs(uiElemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.select:SetActive(false)
        table.insert(self.skill_eles,ele)
    end
end

function M:OnShow()

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.reDrawBtn, self.OnClickReDraw)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg, self.OnClickCurrencyBg)
    for k,ele in pairs(self.card_eles or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickCardItem,k)
    end
    for k,ele in pairs(self.skill_eles or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickSkillItem,k)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickCardItem(go,idx)
    if self.select_card_idx then
        local old_ele = self.card_eles[self.select_card_idx]
        old_ele.selectBg:SetActive(false)
    end
    local new_ele = self.card_eles[idx]
    new_ele.selectBg:SetActive(true)
    self.select_card_idx = idx
end

function M:OnClickSkillItem(go,idx)

    if self.select_skill_idx then
        local old_ele = self.skill_eles[self.select_skill_idx]
        old_ele.select:SetActive(false)
    end
    local new_ele = self.skill_eles[idx]
    new_ele.select:SetActive(true)
    self.select_skill_idx = idx
end

function M:OnClickClose()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    if self.select_card_idx == nil then
        return
    end
    if self.select_skill_idx == nil then
        return
    end

end

function M:OnClickReDraw()

end

function M:OnClickCurrencyBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..10001], pos)
end

function M:SetFrameSprite(frame,spr_name)
    frame.gameObject:SetActive(true)
    
end


function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.okTxt.text = "确认"
    uiElemsBinder.reDrawTxt.text = "重抽麻将"
    uiElemsBinder.desc.text = "选定一种牌，为其附上1个特定的牌灵（所有该种类的牌都会得到强化）"       
end


return M