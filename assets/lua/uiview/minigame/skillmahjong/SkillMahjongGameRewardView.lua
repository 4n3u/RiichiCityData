--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/05 14:31:59
    Comment: 
]]

local UIViewBase   = require "Modules/UIView/UIViewBase"
local SkillInfoCmp = require "UIView/MiniGame/SkillMahjong/SkillInfoCmp"
local EquipCmp     = require "UIView/MiniGame/SkillMahjong/EquipCmp"
local TemporaryCmp = require "UIView/MiniGame/SkillMahjong/TemporaryCmp"
local M            = class(UIViewBase)
local SkillHandleType   = {

    Pick = 0,--拾取
    Sell = 1,--出售
    Skip = 2,--跳过
}

local SkillItemCategory = {
    Skill		= 0, -- 技能
    PropItem 	= 1, -- 道具
    Gift 		= 2, -- 宝箱
    RoomAward   = 3, -- 对局奖励
}

function M:ctor()
    
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.equipCmp             = EquipCmp.new(uiElemsBinder.skillLayoutLeftGo,self.uiResLoaderCmptCache,self,true)
    self.temporaryCmp         = TemporaryCmp.new(uiElemsBinder.skillLayoutRightGo,self.uiResLoaderCmptCache,self,true)
    self.cmps                 = {}
    self.select_cmps          = {}
    for k,go in pairs(uiElemsBinder.goods or {}) do
        local cmp = SkillInfoCmp.new(go,self.uiResLoaderCmptCache,self)
        cmp:SetActive(false)
        table.insert(self.cmps,cmp)
    end
    self.rewward_list = nil
    self.all_pick_count = 1
    self.category = 0
end

function M:OnShow(reward_list,category)
    self.reward_list = reward_list 
    self.category = self.reward_list[1].type
    for k,v in pairs(self.reward_list or {}) do
        local cmp = self.cmps[k]
        if cmp then
            cmp:SetData(v.skill_id,v.id,v.type,v.dValue,v.coins)
            cmp:SetActive(true)
        end
    end
    
    if #self.reward_list == 1 then
        self.select_cmps[1] = self.cmps[1]
        self.cmps[1]:SetSelect(true)
    end

    self:RefreshSkillItems()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.skipBtn, self.OnClickSkip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.packBtn, self.OnClickPack)

    Event.AddSelfListener(self, NetEvt.balatroGameHandleRoomAward, self.OnBalatroGameHandleRoomAward)
    Event.AddSelfListener(self, NetEvt.balatroGameUsePropItem,self.OnBalatroGameUsePropItem)
    Event.AddSelfListener(self, NetEvt.balatroGameSell,self.OnBalatroGameSell) 
    Event.AddSelfListener(self, InternalEvt.skill_mahjong_select_skillcmp, self.OnSkillMahjongSelectSkillCmp)
    Event.AddSelfListener(self,InternalEvt.on_skillmahjong_shop_item,self.OnSkillMahjongShopItem)
    Event.AddSelfListener(self,InternalEvt.skill_item_ctrl_in_pop_page,self.OnSkillItemCtrlInPopPage)
    Event.AddSelfListener(self,InternalEvt.on_skillmahjong_use_item,self.OnSkillMahjongUseItem)
    Event.AddSelfListener(self,InternalEvt.skill_mahjong_req_time_out,self.OnSkillMahjongReqTimeOut) 
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickSkip()
    local saveId = self.skillMahjongModel:GetSaveId()
    self.skillMahjongModel:balatroGameHandleRoomAward(saveId,nil,SkillHandleType.Skip,self.category)
end

function M:OnClickClose()
    UIHelper.ShowView(UIViewDef.SkillMahjongPause)
end

function M:OnClickOk()
    if #self.select_cmps <= 0 then
        CommonHelper.ShowTips(i18NStr.act_4anniv_game_error_1)
        return 
    end
    local select_cmp = self.select_cmps[1]
    local skill_type = select_cmp:GetSkillType()
    local saveId = self.skillMahjongModel:GetSaveId()
    local id = select_cmp:GetNetId()
    self.skillMahjongModel:balatroGameHandleRoomAward(saveId,{id},SkillHandleType.Pick,skill_type)
end

function M:OnClickPack()
    UIHelper.ShowView(UIViewDef.SkillMahjongPack)
end

function M:OnSkillMahjongSelectSkillCmp(skill_cmp)
    local old_cmp = self.select_cmps[1]
    if old_cmp then
        old_cmp:SetSelect(false)
    end
    self.select_cmps[1] = skill_cmp
    skill_cmp:SetSelect(true)
end

function M:OnSkillMahjongShopItem(type,net_id,itemId,ctrl_type,pop_ctrl)
    if net_id < 0 then
        return
    end
    local saveId = self.skillMahjongModel:GetSaveId()
    if pop_ctrl then
        self.skillMahjongModel:balatroGameSell(saveId,net_id,type)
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
    if req_name == "handleRoomAward" then
        self.skillMahjongModel:balatroGameHandleRoomAward(req_data.saveId,req_data.id,req_data.handleType,req_data.category)
    end
end

function M:OnBalatroGameUsePropItem()
    self:RefreshSkillItems()
end

function M:OnBalatroGameSell()
    self:RefreshSkillItems()
end

function M:RefreshSkillItems()
    local skill_list = self.skillMahjongModel:GetSkillList()
    local skill_limit = self.skillMahjongModel:GetSkillLimit()
    local prop_list = self.skillMahjongModel:GetPropList()
    local prop_limit = self.skillMahjongModel:GetPropLimit()
    self.equipCmp:SetDatas(skill_list,skill_limit)
    self.temporaryCmp:SetDatas(prop_list,prop_limit)
end



function M:OnBalatroGameHandleRoomAward(data,req_data)

    local uiElemsBinder  = self.uiElemsBinder
    local game_award = self.skillMahjongModel:GetGameAward()
    if game_award == nil then
        return
    end
    local display_rewards = {}
    if game_award.coins > 0 then
        local item = { coins = true,type = 3,count = game_award.coins,icon = "center_item_1_lefttop_ziyuan_jinbi_icon",recived = game_award.coinsReceive}
        table.insert(display_rewards,item)
    end

    if #game_award.skillList > 0 then
        local list = {}
        for k,v in pairs(game_award.skillList or {}) do
            local item = { type = 0,id = v.id,data = v,skill_id = v.skillId,dValue = v.dValue,coins = v.coins,sellCoins = v.sellCoins}
            table.insert(list,item)
        end
        local item = { coins = false,type = 0,list = list,icon = "center_item_4_icon",recived = game_award.skillReceive}
        table.insert(display_rewards,item)
    end

    if #game_award.propItemList > 0 then
        local list = {}
        for k,v in pairs(game_award.propItemList or {}) do
            local item = { type = 1,id = v.id,data = v,skill_id = v.itemId,dValue = v.dValue,coins = v.coins,sellCoins = v.sellCoins}
            table.insert(list,item)
        end
        local item = { coins = false,type = 1,list = list,icon = "center_item_3_xiaohaoicon",recived = game_award.propItemReceive}
        table.insert(display_rewards,item)
    end
    
    local show_reward = false
    for k,v in pairs(display_rewards or {}) do
        if v.recived == false then
            show_reward = true
            break
        end
    end

    if show_reward then
        --有奖励待领取
        UIHelper.ShowView(UIViewDef.SkillMahjongGetReward,display_rewards,self.category)
    else
        Event.Brocast(InternalEvt.skill_mahjong_war_back_trigger)
    end

    if req_data.handleType == SkillHandleType.Pick then
        --拾取
        local list = {}
        local end_pos  =  uiElemsBinder.packBtn.transform.position
        for k,v in pairs(self.select_cmps or {}) do
            local item = {start_pos = v:GetWorldPos(),end_pos = end_pos}
            table.insert(list,item)
        end
        Event.Brocast(InternalEvt.skill_mahjong_effect_get,list)
    end
    self:Close()  
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
    for k,cmp in pairs(self.cmps or {}) do
       cmp:Destroy()
    end
    self.cmps = {}
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.okTxt.text = i18NStr.act_4anniv_game_btn_024
    uiElemsBinder.skipTxt.text = i18NStr.act_4anniv_game_btn_021   
end

return M