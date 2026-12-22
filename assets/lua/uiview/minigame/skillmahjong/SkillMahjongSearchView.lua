--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/05 14:31:59
    Comment: 
]]

local UIViewBase     = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local TimerTable     = require "Common/TimerTable"
local EquipCmp       = require "UIView/MiniGame/SkillMahjong/EquipCmp"
local TemporaryCmp   = require "UIView/MiniGame/SkillMahjong/TemporaryCmp"
local M              = class(UIViewBase)

local BoxName = {

    [0] = "act_4anniv_game_chest_001",
    [1] = "act_4anniv_game_chest_002",
    [2] = "act_4anniv_game_chest_003",
    [3] = "act_4anniv_game_chest_004"
}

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
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.search_list_view     = SimpleListView.new(uiElemsBinder.content,uiElemsBinder.gridItem,self.OnInitGridItem,self.OnUpdateGridItem,self)
    self.equipCmp             = EquipCmp.new(uiElemsBinder.skillLayoutLeftGo,self.uiResLoaderCmptCache,self,true)
    self.temporaryCmp         = TemporaryCmp.new(uiElemsBinder.skillLayoutRightGo,self.uiResLoaderCmptCache,self,true)
    self.select_id            = nil
    self.leftGiftNum          = 0
    self.currentGift          = nil
    self.timerTable           = TimerTable.new()
    self.cur_search_cor       = nil
    self.slot_list            = {}
    self.search_done          = false
    self.max_left_num         = 0
end

function M:OnShow(currentGift,leftGiftNum,currentGiftNum)
    self.currentGift = currentGift
    self.leftGiftNum = leftGiftNum
    self.currentGiftNum = currentGiftNum or 0
    self.max_left_num = leftGiftNum
    self:InitSearch()
    self:RefreshSkillItems()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn, self.OnClickShop)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.packBtn, self.OnClickPack)
    Event.AddSelfListener(self, NetEvt.balatroGameHandleEventItem, self.OnBalatroGameHandleEventItem)
    Event.AddSelfListener(self, NetEvt.balatroGameUsePropItem,self.OnBalatroGameUsePropItem)
    Event.AddSelfListener(self, NetEvt.balatroGameSell,self.OnBalatroGameSell) 
    Event.AddSelfListener(self, InternalEvt.skill_mahjong_iteminfo_close, self.OnSkillMahjongItemInfoClose)
    Event.AddSelfListener(self,InternalEvt.on_skillmahjong_pick_item,self.OnSkillMahjongPickItem)
    Event.AddSelfListener(self,InternalEvt.on_skillmahjong_shop_item,self.OnSkillMahjongShopItem)
    Event.AddSelfListener(self,InternalEvt.skill_item_ctrl_in_pop_page,self.OnSkillItemCtrlInPopPage)
    Event.AddSelfListener(self,InternalEvt.on_skillmahjong_use_item,self.OnSkillMahjongUseItem)
    Event.AddSelfListener(self,InternalEvt.skill_mahjong_req_time_out,self.OnSkillMahjongReqTimeOut) 
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:InitSearch()
    local uiElemsBinder = self.uiElemsBinder
    self.select_id   = 0
    self.slot_list   = {}
    self.search_done = false

    local count  = 0
    for k,v in pairs(self.currentGift.skillList or {}) do
        count = count + 1
    end
   --物资
    for k,v in pairs(self.currentGift.propItemList or {}) do
        count = count + 1
    end
    
    if count <= 0 then 
        --什么都没有
        self:OnClickClose()
        return
    end

    self.search_cor  = coroutine.start(self.StartSearchCor, self)
    local box_key = BoxName[self.currentGift.priority] or ""
    local box_name = i18NStr[box_key] or ""
    if self.currentGiftNum >=  1 then
        uiElemsBinder.title.text = string.format(i18NStr.act_4anniv_game_title_003,self.currentGiftNum,box_name)
    else
        uiElemsBinder.title.text = string.format(i18NStr.act_4anniv_game_title_002, box_name) 
    end
    self:ShowBtns(false)
    self.skillMahjongModel:PlayAudioEffect("sound_search")
end

function M:StartSearchCor()

    local rarity_list = {}
    local skill_list = {}
    -- --藏品
    for k,v in pairs(self.currentGift.skillList or {}) do
        local cfg = Configuration.skill_mahjong_config[v.skillId]
        if cfg then
            local item = {id = v.id,skill_id = v.skillId ,type = 0,rarity = cfg.rarity,dValue = v.dValue,coins = v.coins,sellCoins = v.sellCoins}
            table.insert(skill_list,item)
            rarity_list[cfg.rarity] = true
        end
    end
   --物资
    for k,v in pairs(self.currentGift.propItemList or {}) do
        local cfg = Configuration.skill_mahjong_config[v.itemId]
        if cfg then
            local item = {id = v.id,skill_id = v.itemId ,type = 1,rarity = cfg.rarity,dValue = v.dValue,coins = v.coins,sellCoins = v.sellCoins}
            table.insert(skill_list,item)
            rarity_list[cfg.rarity] = true
        end
    end


    for i = 1,16 do
        local item = { empty = true,id = 0,skill_id = 0,type = 0,search = false,dValue = "",coins = 0,sellCoins = 0}
        if i <= #skill_list then
            item.search = true
        end
        table.insert(self.slot_list,item)
    end

    self.search_list_view:UpdateListData(self.slot_list)

    local offset = 1
    coroutine.wait(1)
    for i = 1,16 do
        local origin_item = self.slot_list[i]
        local item_data = skill_list[i]
        if item_data then
            if item_data.rarity == 1 then
                origin_item.search    = false
                origin_item.id        = item_data.id
                origin_item.type      = item_data.type
                origin_item.skill_id  = item_data.skill_id
                origin_item.dValue    = item_data.dValue
                origin_item.coins     = item_data.coins
                origin_item.sellCoins = item_data.sellCoins
            end
        end
    end

    self.search_list_view:UpdateListData(self.slot_list)


    if rarity_list[2] then
        coroutine.wait(2 - offset)
        offset = offset + 1
        for i = 1,16 do
            local origin_item = self.slot_list[i]
            local item_data = skill_list[i]
            if item_data then
                if item_data.rarity == 2 then
                    origin_item.search    = false
                    origin_item.id        = item_data.id
                    origin_item.type      = item_data.type
                    origin_item.skill_id  = item_data.skill_id
                    origin_item.dValue    = item_data.dValue
                    origin_item.coins     = item_data.coins
                    origin_item.sellCoins = item_data.sellCoins
                end
            end
        end
        self.search_list_view:UpdateListData(self.slot_list)
    end


    if rarity_list[3] then
        coroutine.wait(3 - offset)
        offset = offset + 1
        for i = 1,16 do
            local origin_item = self.slot_list[i]
            local item_data = skill_list[i]
            if item_data then
                if item_data.rarity == 3 then
                    origin_item.search    = false
                    origin_item.id        = item_data.id
                    origin_item.type      = item_data.type
                    origin_item.skill_id  = item_data.skill_id
                    origin_item.dValue    = item_data.dValue
                    origin_item.coins     = item_data.coins
                    origin_item.sellCoins = item_data.sellCoins
                end
            end
        end
        self.search_list_view:UpdateListData(self.slot_list)
    end


    if rarity_list[4] then
        coroutine.wait(5 - offset)
        offset = offset + 2
        for i = 1,16 do
            local origin_item = self.slot_list[i]
            local item_data = skill_list[i]
            if item_data then
                if item_data.rarity == 4 then
                    origin_item.search    = false
                    origin_item.id        = item_data.id
                    origin_item.type      = item_data.type
                    origin_item.skill_id  = item_data.skill_id
                    origin_item.dValue    = item_data.dValue
                    origin_item.coins     = item_data.coins
                    origin_item.sellCoins = item_data.sellCoins
                end
            end
        end
        self.search_list_view:UpdateListData(self.slot_list)
    end

    self.search_done = true
    self:ShowBtns(true)
end


function M:ShowBtns(flag)    
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.okBtn:SetActive(flag)
    uiElemsBinder.shopBtn:SetActive(flag)
end

function M:GetIsCtrlDone()
    local flag = true
    for k, v in pairs(self.slot_list or {}) do
        if v.id > 0 then
           flag = false
           break
        end
    end
    return flag
end

function M:OnInitGridItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickGridItem, item_info)
end

function M:OnUpdateGridItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if data.search then
        elemsBinder.empty:SetActive(false)
        elemsBinder.notEmpty:SetActive(false)
        elemsBinder.searchNode:SetActive(true)
        elemsBinder.select:SetActive(false)
    elseif data.skill_id > 0 then
        elemsBinder.empty:SetActive(false)
        elemsBinder.notEmpty:SetActive(true)
        elemsBinder.searchNode:SetActive(false)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongIcon(data.skill_id)
        local cfg = Configuration.skill_mahjong_config[data.skill_id]
        if cfg then
            elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongSmallFrame(cfg.rarity)  
        end
        elemsBinder.select:SetActive(self.select_id == data.id)
    else
        elemsBinder.empty:SetActive(true)
        elemsBinder.notEmpty:SetActive(false)
        elemsBinder.searchNode:SetActive(false)
        elemsBinder.select:SetActive(false)
    end
end

function M:OnBalatroGameHandleEventItem(data,req_data)
    
    local uiElemsBinder = self.uiElemsBinder
    UIHelper.HideView(UIViewDef.SkillMahjongItemInfo)
    --移移slot
    local currentEvent = data.currentEvent
    self.currentGift = currentEvent.currentGift
    self.leftGiftNum = currentEvent.leftGiftNum
    self.currentGiftNum = currentEvent.currentGiftNum

    --刷新数据
    self:RefreshSkillItems()

    local ids = req_data.id
    local remove_count = 0
    local find_idx = nil
    for k,id in ipairs(ids or {}) do
        for _,v in ipairs(self.slot_list or {}) do
            if v.id == id then
                v.id = 0
                v.skill_id = 0
                v.type = 0
                find_idx = _
                break
            end
        end
    end

    if req_data.handleType == HandleType.Pick then
        --拾取，播放动效
        local end_pos = uiElemsBinder.packBtn.transform.position
        if ids == nil then
            --全部获取
            local list = {}
            for _,v in ipairs(self.slot_list or {}) do
                if v.id > 0 and v.search == false then
                    local item_info = self.search_list_view:GetItemInfoByIdx(_)
                    local go  = item_info.elemsBinder.notEmpty
                    local item = {start_pos = go.transform.position ,end_pos = end_pos}
                    table.insert(list,item)
                end
            end
            Event.Brocast(InternalEvt.skill_mahjong_effect_get,list)
        else
            --获取某一个
            if find_idx then
                local list = {}
                local item_info = self.search_list_view:GetItemInfoByIdx(find_idx)
                local go = item_info.elemsBinder.notEmpty
                local item = {start_pos = go.transform.position ,end_pos = end_pos}
                table.insert(list,item)
                Event.Brocast(InternalEvt.skill_mahjong_effect_get,list)
            end
        end
    end

    if req_data.handleType == HandleType.Skip or req_data.id == nil  then
        if self.leftGiftNum <= 0 then
            self:OnClickClose()
        else
            self:InitSearch()
        end
        return 
    end

    self.search_list_view:UpdateListData(self.slot_list)

    --是否搜索下一个
    local ctrl_done = self:GetIsCtrlDone() --全部操作完成了
    if ctrl_done then
        if self.leftGiftNum >= 1 then
            self:InitSearch()
        else
            self:OnClickClose()
        end
    end
 
end

function M:OnBalatroGameUsePropItem()
    self:RefreshSkillItems()
end

function M:OnBalatroGameSell()
    self:RefreshSkillItems()
end

function M:OnSkillMahjongItemInfoClose()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.arrow:SetActive(false)
    self.select_id = nil
    self.search_list_view:ReloadDatas()
end

function M:OnSkillMahjongPickItem(type,net_id,itemId)
    if net_id < 0 then
        return
    end
    local saveId = self.skillMahjongModel:GetSaveId()
    local id = {net_id}
    local is_full = self.skillMahjongModel:GetIsFull(type)
    if is_full then
        CommonHelper.ShowTips(i18NStr.error_code_372)
        return
    end

    if type == 0 then
        local flag = self.skillMahjongModel:GetSuchSkill(itemId)
        if flag then
           CommonHelper.ShowTips(i18NStr.act_4anniv_game_error_3)
            return
        end
    end
    self.skillMahjongModel:balatroGameHandleEventItem(saveId,id,HandleType.Pick,GiftItemCategory.Gift)
end

function M:OnSkillMahjongShopItem(type,net_id,itemId,ctrl_type,pop_ctrl)
    if net_id < 0 then
        return
    end
    local saveId = self.skillMahjongModel:GetSaveId()
    if pop_ctrl then
        self.skillMahjongModel:balatroGameSell(saveId,net_id,type)
    else
        local id = {net_id}
        self.skillMahjongModel:balatroGameHandleEventItem(saveId,id,HandleType.Sell,GiftItemCategory.Gift)
    end
end

function M:OnSkillItemCtrlInPopPage(type,id,skill_id,dValue,coins,sellCoins)

    if skill_id == 6003 or skill_id == 6004 then
        --能用能卖
        UIHelper.ShowView(UIViewDef.SkillMahjongItemInfo,type,id,skill_id,2,nil,dValue,sellCoins,true)
    else
        --只能卖
        UIHelper.ShowView(UIViewDef.SkillMahjongItemInfo,type,id,skill_id,3,nil,dValue,sellCoins,true)
    end
end

function M:OnSkillMahjongUseItem(type,net_id,id)
    local uiElemsBinder = self.uiElemsBinder
    local saveId = self.skillMahjongModel:GetSaveId()
    self.skillMahjongModel:balatroGameUsePropItem(saveId,net_id,0)
end

function M:OnSkillMahjongReqTimeOut(req_name,req_data)
    
    if req_name == "handleEventItem" then
        self.skillMahjongModel:balatroGameHandleEventItem(req_data.saveId,req_data.id,req_data.handleType,req_data.category) 
    end
end

function M:OnClickGridItem(go,item_info)
    local uiElemsBinder = self.uiElemsBinder
    local data = item_info.data
    if data == nil then
        return
    end

    if data.search then
        return
    end

    if data.skill_id > 0 then
        self.select_id = data.id
        self.search_list_view:ReloadDatas()
        uiElemsBinder.arrow:SetActive(true)
        local pos = uiElemsBinder.aimGo.transform.position
        UIHelper.ShowView(UIViewDef.SkillMahjongItemInfo,data.type,data.id,data.skill_id,1,pos,data.dValue,data.coins)
    end
end

function M:StopSearchCor()
    if self.cur_search_cor ~= nil then
        coroutine.stop(self.cur_search_cor)
        self.cur_search_cor = nil
    end
end

function M:OnClickClose()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickShop()
    --全部出售
    local saveId = self.skillMahjongModel:GetSaveId()
    self.skillMahjongModel:balatroGameHandleEventItem(saveId,nil,HandleType.Sell,GiftItemCategory.Gift)
    self.skillMahjongModel:PlayAudioEffect("sound_spendmoney")
end

function M:RefreshSkillItems()
    local skill_list = self.skillMahjongModel:GetSkillList()
    local skill_limit = self.skillMahjongModel:GetSkillLimit()
    local prop_list = self.skillMahjongModel:GetPropList()
    local prop_limit = self.skillMahjongModel:GetPropLimit()
    self.equipCmp:SetDatas(skill_list,skill_limit)
    self.temporaryCmp:SetDatas(prop_list,prop_limit)
end


function M:OnClickOk()
    local saveId = self.skillMahjongModel:GetSaveId()
    self.skillMahjongModel:balatroGameHandleEventItem(saveId,nil,HandleType.Pick,GiftItemCategory.Gift)
end

function M:OnClickPack()
    UIHelper.ShowView(UIViewDef.SkillMahjongPack)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopSearchCor()
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.okTxt.text = i18NStr.act_4anniv_game_btn_008
    uiElemsBinder.shopTxt.text = i18NStr.act_4anniv_game_btn_022
end

return M