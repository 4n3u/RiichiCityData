--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/05 14:31:59
    Comment: 
]]

local UIViewBase   = require "Modules/UIView/UIViewBase"
local M            = class(UIViewBase)
local PackRootCmp  = require "UIView/MiniGame/SkillMahjong/PackRootCmp"
local ShopRootCmp  = require "UIView/MiniGame/SkillMahjong/ShopRootCmp"
local SkillInfoCmp = require "UIView/MiniGame/SkillMahjong/SkillInfoCmp"

local HandleType = {
    Pick = 0, -- 拾取
    Sell = 1, -- 出售
    Skip = 2, -- 跳过/下一个
}

local GiftItemCategory = {
    Skill		= 0, -- 技能
    PropItem 	= 1, -- 道具
    Gift 		= 2, -- 宝箱
}


function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)    
    self.packRootCmp          = PackRootCmp.new(uiElemsBinder.leftNode,self.uiResLoaderCmptCache,self)
    self.shopRootCmp          = ShopRootCmp.new(uiElemsBinder.rightNode,self.uiResLoaderCmptCache,self)
    self.skillCmp             = SkillInfoCmp.new(uiElemsBinder.goodsItem,self.uiResLoaderCmptCache,self)
    self.select_data          = nil
end

function M:OnShow()
    self.packRootCmp:Refresh()
    self.shopRootCmp:Refresh()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn, self.OnClickShop)
    UITools.AddSelfClickHandle(self, uiElemsBinder.buyBtn, self.OnClickBuy)
    Event.AddSelfListener(self,NetEvt.balatroGameShopRefresh,self.OnBalatroGameShopRefresh)
    Event.AddSelfListener(self,NetEvt.balatroGameShopBuy,self.OnBalatroGameShopBuy)
    Event.AddSelfListener(self,NetEvt.balatroGameSell,self.OnBalatroGameSell)    
    Event.AddSelfListener(self,NetEvt.balatroGameLeaveShop,self.OnBalatroGameLeaveShop)   
    Event.AddSelfListener(self,InternalEvt.skill_mahjong_shop_select,self.OnSkillMahjongShopSelect) 
    Event.AddSelfListener(self,InternalEvt.skill_mahjong_req_time_out,self.OnSkillMahjongReqTimeOut)    
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    local saveId = self.skillMahjongModel:GetSaveId()
    self.skillMahjongModel:balatroGameLeaveShop(saveId)
end

function M:OnClose()

end

function M:OnBalatroGameShopRefresh(data,req_data)

    self.select_data = nil
    self.shopRootCmp:SetSelect(nil)
    self.packRootCmp:SetSelect(nil,nil)
    self.packRootCmp:Refresh()
    self.shopRootCmp:Refresh()
    self.skillCmp:SetActive(false)
end

function M:OnClickShop()

    if self.select_data == nil then
        return
    end
    local saveId = self.skillMahjongModel:GetSaveId()
    local id = self.select_data.id
    local category = self.select_data.type
    self.skillMahjongModel:balatroGameSell(saveId,id,category)
end

function M:OnClickBuy()
    if self.select_data == nil then
        return
    end
    local saveId = self.skillMahjongModel:GetSaveId()
    local id = self.select_data.id
    self.skillMahjongModel:balatroGameShopBuy(saveId,id)
    
end

function M:OnBalatroGameLeaveShop()
    self:Close()
end

function M:OnSkillMahjongReqTimeOut(req_name,req_data)
    
    if req_name == "outshop" then
        self.skillMahjongModel:balatroGameLeaveShop(req_data.saveId)
    end
end

function M:OnSkillMahjongShopSelect(type,data)
    local uiElemsBinder = self.uiElemsBinder
    self.select_data = data
    if type == 1 then
        --背包选择
        uiElemsBinder.buyBtn:SetActive(false)
        uiElemsBinder.shopBtn:SetActive(true)
        self:RefreshSelectInfo(1)
    end
    if type == 2 then
        --商店选择
        uiElemsBinder.buyBtn:SetActive(true)
        uiElemsBinder.shopBtn:SetActive(false)
        self:RefreshSelectInfo(2)
    end    
end

function M:RefreshSelectInfo(select_type)
    if self.select_data == nil then
       self.skillCmp:SetActive(false)
        return
    end
    local id = self.select_data.skill_id
    local net_id = self.select_data.id
    local type = self.select_data.type
    local dValue = self.select_data.dValue
    local coins = self.select_data.coins
    if select_type == 1 then
        coins = self.select_data.sellCoins
    end
    self.skillCmp:SetData(id,net_id,type,dValue,coins)
    self.skillCmp:SetActive(true)

    if select_type == 1 then
        self.shopRootCmp:SetSelect(nil)
    else
        self.packRootCmp:SetSelect(nil,nil)
    end
end

function M:OnBalatroGameShopBuy(data,req_data)
    --重新刷
    self.packRootCmp:Init()
    self.select_data = nil
    self.shopRootCmp:SetSelect(nil)
    self.packRootCmp:SetSelect(nil,nil)
    self.packRootCmp:Refresh()
    self.shopRootCmp:Refresh()
    self.skillCmp:SetActive(false)

end

function M:OnBalatroGameSell(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    --重新刷
    self.packRootCmp:Init()
    self.select_data = nil
    self.shopRootCmp:SetSelect(nil)
    self.packRootCmp:SetSelect(nil,nil)
    self.shopRootCmp:Refresh()
    self.packRootCmp:Refresh()
    self.skillCmp:SetActive(false)
end

--界面销毁
function M:OnDestroy()
    if self.skillCmp then
        self.skillCmp:Destroy()
        self.skillCmp = nil
    end
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)  
    uiElemsBinder.contentTxt.text = i18NStr.act_4anniv_game_shop_tip_001
    uiElemsBinder.buyTxt.text = i18NStr.act_4anniv_game_shop_btn_001
    uiElemsBinder.shopTxt.text = i18NStr.act_4anniv_game_shop_btn_002
end

return M