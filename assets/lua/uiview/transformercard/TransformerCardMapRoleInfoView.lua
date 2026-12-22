local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder

    local data = self.transformerCardModel:GetRoleInfo()

    uiElemsBinder.roleIcon.sprite = UIHelper.LoadBigHead(data.roleId, 0, nil, self.uiResLoaderCmptCache)

    local roleInfo = self.playerModel:GetRoleInfoById(data.roleId)
    uiElemsBinder.nameText.text = self.playerModel:GetRoleRealName(roleInfo)
    local des = self.transformerCardModel:GetLanguage("t_char_des_" .. data.talent)
    if data.talentEffectCardType and data.talentEffectCardType ~= EnumDefine.TransformerBattleCardType.Empty then
        local cardType = self.transformerCardModel:GetLanguage("t_card_type_name_" .. data.talentEffectCardType)
        des = string.format(des, cardType)
    end
    uiElemsBinder.desText.text = des
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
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
