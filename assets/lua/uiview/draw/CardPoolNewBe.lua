local CardPoolBase = require "UIView/Draw/CardPoolBase"
local M = class(CardPoolBase)


function M:InitEvent()
    self.super.InitEvent(self)
    local elemsBinder = self.elemsBinder
    UITools.AddSelfButtonClick(self, elemsBinder.newPoolDrawBtn, self.OnClickNewPoolDrawBtn)
    UITools.AddSelfButtonClick(self, elemsBinder.newPoolSkinBtn, self.OnClickNewPoolSkinBtn)
end

function M:SetActive(flag)

    if not flag then
        local elemsBinder = self.elemsBinder
        if elemsBinder.rootAnim then
            elemsBinder.rootAnim:Update(9)
        end
    end
    
    if flag then
        self.go:SetActive(true)
        GameHelper.PlayPoolDefaultBGM()
    else
        self.go:SetActive(false)
    end
end

function M:OnClickNewPoolDrawBtn()
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    if shopModel:IsNewPoolDrawed() then
        CommonHelper.ShowTips(i18NStr.DRAW_RECOMMENDED_TEN_DRAW_BTN_LIMIT)
        return
    end
    local draw_info = self.parent.draw_info
    if draw_info.newerPoolCoupon <= 0 then
        CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10027, function()
            if self.parent.ten_draw_shop_data then
                UIHelper.ShowView(UIViewDef.GiftExchange, self.parent.ten_draw_shop_data, EnumDefine.storeFirst.giftBag)
            end
        end)
        return
    end
    self:OnDrawPoolMatch(EnumDefine.DrawType.tenDraw,self.config.pool_type)
end


function M:OnDrawPoolMatch(drawType,cur_select_pool)
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    local isNeedPopCancleMatch = lobbyModel:IsMatchingAll()
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    if isNeedPopCancleMatch then
        CommonHelper.ShowMessageBoxBtn2(i18NStr.Interrupt_Match_Tips,nil,function()
            lobbyModel:CancleAllStage()
            shopModel:userDraw(drawType,cur_select_pool)
        end)
    else
        shopModel:userDraw(drawType,cur_select_pool)
    end
end

function M:OnClickNewPoolSkinBtn()
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    local  newerPoolDrawRoleId=shopModel.newerPoolDrawRoleId
    if newerPoolDrawRoleId and newerPoolDrawRoleId>0 then
        shopModel:SetJumpToPack(nil)
    else
        shopModel:SetJumpToPack(3)
    end
    shopModel:SetNewPoolSkinOpended(1)
    UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.NewPoolGift)
    Event.Brocast(NetEvt.drawRed)
end


return M
