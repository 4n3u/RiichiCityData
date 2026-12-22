--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/05 14:31:59
    Comment: 
]]
local UIViewBase      = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView  = require "UIView.Common.SimpleListView"
local M               = class(UIViewBase)

local tab_clolors = {
    [1] = Color.New(1,1,1,1),
    [2] = Color.New(1,1,1,1)
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)   
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.cardRootBinder       = CommonHelper.GetUIElemBinder(uiElemsBinder.cardRoot)
    self.checkBinder          = CommonHelper.GetUIElemBinder(uiElemsBinder.checkCard)
    self.tabs                 = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)   
    self.list_view            = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.gridItem, self.OnInitGridItem, self.OnUpdateGridItem, self)
    self.card_list_view       = SimpleListView.new(self.cardRootBinder.content, self.cardRootBinder.cardItem, self.OnInitCardItem, self.OnUpdateCardItem, self)
    self.select_tab_idx       = 0
    self.select_item          = nil
    self.select_card          = nil
    self.in_game              = false
    self.card_bg_id           = 14001
    self.card_face_id         = 26001
end

function M:OnShow(in_game)
    local uiElemsBinder = self.uiElemsBinder
    self.in_game  = in_game
    self.card_bg_id = self.bagpackModel:GetEquipID(EnumDefine.ItemType.CardBack)
    self.card_face_id =self.bagpackModel:GetEquipID(EnumDefine.ItemType.CardFace)
    self:OnBalatroGameSell()
    self:OnTabChange(1)
    if in_game then
        uiElemsBinder.shopBtn:SetActive(false)
    end
    local saveId = self.skillMahjongModel:GetSaveId()
    self.skillMahjongModel:balatroGameBackpackInfo(saveId)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn, self.OnClickShop)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg1, self.OnClickCurrencyBg1)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg2, self.OnClickCurrencyBg2)     
    Event.AddSelfListener(self,NetEvt.balatroGameSell,self.OnBalatroGameSell) 
    Event.AddSelfListener(self, NetEvt.balatroGameBackpackInfo,self.OnBalatroGameBackpackInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickCurrencyBg1(go)

end

function M:OnClickCurrencyBg2(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.act_4anniv_game_propst_001, pos)
end

function M:OnBalatroGameSell(data,req_data)    
    local uiElemsBinder = self.uiElemsBinder
    local root_data = self.skillMahjongModel:GetRootData()
    if root_data == nil  then
        return
    end
    local hp = self.skillMahjongModel:GetHp()
    local coin_count = self.skillMahjongModel:GetCoinCount()
    uiElemsBinder.currencyNum1.text = string.format("%s/%s",hp,root_data.maxHp)
    uiElemsBinder.currencyNum2.text = coin_count

    --刷新信息
    self.select_item = nil
    if self.select_tab_idx > 0 then
        local saveId = self.skillMahjongModel:GetSaveId()
        self.skillMahjongModel:balatroGameBackpackInfo(saveId)
    end
end

function M:OnTabChange(idx,pre_idx)
    local uiElemsBinder = self.uiElemsBinder
    self.select_tab_idx = idx
    if idx == 1 then
        local pack_data = self.skillMahjongModel:GetPackData()
        if pack_data == nil then
            return
        end
        self.select_card = pack_data.cardEffect[1]
        self.card_list_view:UpdateListData(pack_data.cardEffect)
        uiElemsBinder.cardRoot:SetActive(true)
        uiElemsBinder.itemRoot:SetActive(false)
        self.cardRootBinder.title.text = i18NStr.act_4anniv_game_prop3_name
        self:RefreshCardInfo()

    elseif idx == 2 then
        local pack_data = self.skillMahjongModel:GetPackData()
        if pack_data == nil then
            return
        end

        local list = {}
        for k,v in pairs(pack_data.skillList or {}) do
            local item = {type = 0,id = v.id,skill_id = v.skillId,dValue = v.dValue,coins = v.coins,sellCoins = v.sellCoins}
            table.insert(list,item)
        end
        uiElemsBinder.cardRoot:SetActive(false)
        uiElemsBinder.itemRoot:SetActive(true)
        self.select_item = list[1]
        self.list_view:UpdateListData(list)
        self:RefreshSelectInfo()
        uiElemsBinder.title.text = i18NStr.act_4anniv_game_prop1_name1
    else
        local pack_data = self.skillMahjongModel:GetPackData()
        if pack_data == nil then
            return
        end
        local list = {}
        for k,v in pairs(pack_data.propItemList or {}) do
            local item = {type = 1,id = v.id,skill_id = v.itemId,dValue = v.dValue,coins = v.coins,sellCoins = v.sellCoins}
            table.insert(list,item)
        end
        self.select_item = list[1]
        self.list_view:UpdateListData(list)
        self:RefreshSelectInfo()
        uiElemsBinder.itemRoot:SetActive(true)
        uiElemsBinder.cardRoot:SetActive(false)
        uiElemsBinder.title.text = i18NStr.act_4anniv_game_prop2_name1
    end
end

function M:OnInitCardItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickCardItem, item_info)
end

function M:OnInitGridItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickGridItem, item_info)    
end

function M:OnUpdateGridItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local is_empty = false
    if is_empty then
        elemsBinder.notEmpty:SetActive(false)
        elemsBinder.empty:SetActive(true)
    else
        elemsBinder.notEmpty:SetActive(true)
        elemsBinder.empty:SetActive(false)
        local cfg = Configuration.skill_mahjong_config[data.skill_id]
        if cfg then
            elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongSmallFrame(cfg.rarity)
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongIcon(data.skill_id)
            elemsBinder.name.text = i18NStr["act_4anniv_game_skill_name"..data.skill_id]
        end
        if self.select_item then
            if self.select_item.id == data.id then
                elemsBinder.select:SetActive(true)
            else
                elemsBinder.select:SetActive(false) 
            end
        else
            elemsBinder.select:SetActive(false)
        end
    end
end

function M:OnUpdateCardItem(item_info,data,data_idx)
    local elemsBinder = item_info.elemsBinder
    local flag = data.card
    elemsBinder.frame.gameObject:SetActive(false)
    if GameHelper.IsBaiBan(flag) then
        local path = EnumDefine.AtlasName.CardsBg
        elemsBinder.cardFlag.gameObject:SetActive(false)
        local card_bg_res = "back_white_" .. self.card_bg_id
        local cardBg = self.uiResLoaderCmptCache:LoadAtlasSpr(path, card_bg_res)
        elemsBinder.cardBg.sprite  = cardBg
    else
        elemsBinder.cardFlag.gameObject:SetActive(true)
        local path = EnumDefine.AtlasName.Cards.."/card_"..self.card_face_id
        local tex  = GameHelper.GetTexNameByFlag(flag)
        elemsBinder.cardFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path,tex)
        local card_bg_res = "back_white_" .. self.card_bg_id
        local path = EnumDefine.AtlasName.CardsBg
        local cardBg = self.uiResLoaderCmptCache:LoadAtlasSpr(path, card_bg_res)
        elemsBinder.cardBg.sprite  = cardBg
    end
    if GameParam.ShowMjTileWG then
        local sprite_name = GameHelper.GetTexWGNameByFlag(flag)
        if sprite_name then
            elemsBinder.cardWG.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CardsWG",sprite_name)
            elemsBinder.cardWG.gameObject:SetActive(true)
        end
    else
        elemsBinder.cardWG.gameObject:SetActive(false)
    end
    if self.select_card and self.select_card.card == flag then
        elemsBinder.selectBg:SetActive(true)
    else
        elemsBinder.selectBg:SetActive(false)
    end
    if self.in_game then
        elemsBinder.countBg:SetActive(true)
        elemsBinder.count.text = string.format("x%s",data.leftNum or 0)
    else
        elemsBinder.countBg:SetActive(false)
    end
end


function M:OnClickCardItem(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    self.select_card = data
    self.card_list_view:ReloadDatas()
    self:RefreshCardInfo()
end

function M:OnClickGridItem(go,item_info)
    
    local data = item_info.data
    if data == nil then
        return
    end
    self.select_item = data
    self.list_view:ReloadDatas()
    self:RefreshSelectInfo()
end

function M:OnBalatroGameBackpackInfo(data,req_data)

    local card_data = self.skillMahjongModel:GetPackData()
    if card_data == nil then
        return
    end
    self:OnTabChange(self.select_tab_idx)
end

function M:RefreshSelectInfo()
    local uiElemsBinder = self.uiElemsBinder
    if self.select_item == nil then
        uiElemsBinder.infoNode:SetActive(false)
        return
    end
    local data = self.select_item
    local cfg = Configuration.skill_mahjong_config[data.skill_id]
    if cfg then
        uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongIcon(data.skill_id)
        uiElemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongBigFrame(cfg.rarity)
        uiElemsBinder.name.text = i18NStr["act_4anniv_game_skill_name"..data.skill_id]
        uiElemsBinder.info.text = data.type == 0 and i18NStr.act_4anniv_game_prop1_name or i18NStr.act_4anniv_game_prop2_name
        uiElemsBinder.effectDesc.text = self.skillMahjongModel:GetSkillDes(data.skill_id,data.dValue)
        uiElemsBinder.cCount.text = data.sellCoins 
        uiElemsBinder.infoNode:SetActive(true)
    end
end

function M:RefreshCardInfo()
    local cardRootBinder  = self.cardRootBinder
    if self.select_card == nil then
       return  
    end

    local checkBinder = self.checkBinder
    local flag = self.select_card.card
    local point = self.select_card.points
    if GameHelper.IsBaiBan(flag) then
        checkBinder.cardFlag.gameObject:SetActive(false)
    else
        checkBinder.cardFlag.gameObject:SetActive(true)
        local path = EnumDefine.AtlasName.Cards.."/card_"..self.card_face_id
        local tex  = GameHelper.GetTexNameByFlag(flag)
        checkBinder.cardFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path,tex)
    end
    
    local path = EnumDefine.AtlasName.CardsBg
    local card_bg_res = "back_white_" .. self.card_bg_id
    local cardBg = self.uiResLoaderCmptCache:LoadAtlasSpr(path, card_bg_res)
    checkBinder.cardBg.sprite  = cardBg

    if GameParam.ShowMjTileWG then
        local sprite_name = GameHelper.GetTexWGNameByFlag(flag)
        if sprite_name then
            checkBinder.cardWG.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CardsWG",sprite_name)
            checkBinder.cardWG.gameObject:SetActive(true)
        end
    else
        checkBinder.cardWG.gameObject:SetActive(false)
    end
    cardRootBinder.diScore.text = string.format(i18NStr.act_4anniv_game_title_017,point)
    cardRootBinder.desc.text = ""
end

function M:OnClickShop()
    local data = self.select_item
    if data == nil then
        return
    end
    local saveId = self.skillMahjongModel:GetSaveId()
    local id = data.id
    local type = data.type
    self.skillMahjongModel:balatroGameSell(saveId,id,type)
end

function M:OnClose()


end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)  
    uiElemsBinder.effectTxt.text = i18NStr.act_4anniv_game_title_010
    uiElemsBinder.shopName.text = i18NStr.act_4anniv_game_shop_btn_002
end


return M