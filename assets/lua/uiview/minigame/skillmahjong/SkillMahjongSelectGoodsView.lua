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

    self.category = 0
    self.wait_select_list = nil
    self.all_pick_count = 2
end

function M:OnShow(wait_select_list,all_pick_count)

    self.wait_select_list = wait_select_list
    self.all_pick_count = all_pick_count
    self.category = wait_select_list[1].type
    for k,v in pairs(wait_select_list or {}) do
        local cmp = self.cmps[k]
        if cmp then
            cmp:SetData(v.skill_id,v.id,v.type,v.dValue,v.coins)
            cmp:SetActive(true)
        end
    end

    --只选一个，且只有一个
    if self.all_pick_count == 1 and #wait_select_list == 1  then 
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
    Event.AddSelfListener(self, NetEvt.balatroGameHandleEventItem, self.OnBalatroGameHandleEventItem)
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
    self.skillMahjongModel:balatroGameHandleEventItem(saveId,nil,SkillHandleType.Skip,self.category)
end

function M:OnClickOk()
    if #self.select_cmps <= 0 then
        CommonHelper.ShowTips(i18NStr.act_4anniv_game_error_1)
        return 
    end
    local saveId = self.skillMahjongModel:GetSaveId()
    local ids = {}
    local types = {}
    local select_type = self.select_cmps[1]:GetSkillType()
    for k,v in pairs(self.select_cmps or {}) do
        local id = v:GetNetId()
        local skill_id = v:GetId()
        table.insert(ids,id)
        local type = v:GetSkillType()
        if types[type] == nil then
            types[type] = {}
        end
        table.insert(types[type],skill_id)
    end
    
    self.skillMahjongModel:balatroGameHandleEventItem(saveId,ids,SkillHandleType.Pick,select_type)
end

function M:OnClickClose()
    UIHelper.ShowView(UIViewDef.SkillMahjongPause)
end

function M:OnClickPack()
    UIHelper.ShowView(UIViewDef.SkillMahjongPack)
end

function M:OnSkillMahjongSelectSkillCmp(skill_cmp)
    
    if self.all_pick_count == 1 then
        --只能选一个
        local old_cmp = self.select_cmps[1]
        if old_cmp then
            old_cmp:SetSelect(false)
        end
        self.select_cmps[1] = skill_cmp
        skill_cmp:SetSelect(true)
    elseif self.all_pick_count == 2 then
        local find_cmp = nil
        for k,cmp in ipairs(self.select_cmps or {}) do
            if cmp == skill_cmp then
                find_cmp = cmp
                table.remove(self.select_cmps,k)
                break
            end
        end

        if find_cmp then
            find_cmp:SetSelect(false)    
        else
            if #self.select_cmps >= self.all_pick_count then
               --放不下 
            else
                table.insert(self.select_cmps,skill_cmp)
                skill_cmp:SetSelect(true)
            end
        end
    else
        ---没法
    end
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
    if req_name == "handleEventItem" then
        self.skillMahjongModel:balatroGameHandleEventItem(req_data.saveId,req_data.id,req_data.handleType,req_data.category) 
    end
end

function M:OnBalatroGameUsePropItem()
    self:RefreshSkillItems()
end

function M:OnBalatroGameSell()
    self:RefreshSkillItems()
end

function M:OnBalatroGameHandleEventItem(data,req_data)
    --播放动画
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animator:Play("SMSGP_Close")
    self:DelayClose(0.3)
    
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
end

function M:OnClose()

end

function M:RefreshSkillItems()
    local skill_list = self.skillMahjongModel:GetSkillList()
    local skill_limit = self.skillMahjongModel:GetSkillLimit()
    local prop_list = self.skillMahjongModel:GetPropList()
    local prop_limit = self.skillMahjongModel:GetPropLimit()
    self.equipCmp:SetDatas(skill_list,skill_limit)
    self.temporaryCmp:SetDatas(prop_list,prop_limit)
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