--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/05 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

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
    Coins       = 4, --金币
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.item_eles = {}
    for k,go in pairs(uiElemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.go:SetActive(false)
        table.insert(self.item_eles,ele)
    end
    self.display_rewards = nil
end

function M:OnShow(display_rewards,player_effect_type)
    self.display_rewards = display_rewards
    for k,v in pairs(self.display_rewards or {}) do
        local ele = self.item_eles[k]
        ele.go:SetActive(true)
        ele.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SkillMahjongGetReward",v.icon)
        if v.coins then
            ele.name.text = string.format("%s +%s",i18NStr.act_4anniv_game_prop_name,v.count)
        elseif v.type == 0 then
            ele.name.text = i18NStr.act_4anniv_game_prop1_name
        elseif v.type == 1 then
            ele.name.text = i18NStr.act_4anniv_game_prop2_name
        end

        if player_effect_type == v.type and v.coins == false then
            ele.vFX:SetActive(false)
            ele.vFX:SetActive(true)
        end

        ele.mask:SetActive(v.recived)
    end
    self.skillMahjongModel:PlayAudioEffect("sound_reward")
end

function M:RefreshRecivedState()
    for k,v in pairs(self.display_rewards or {}) do
        local ele = self.item_eles[k]
        if v.recived then
            ele.mask:SetActive(true)
        else
            ele.mask:SetActive(false)
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.skipBtn, self.OnClickSkip)
    for k, ele in pairs(self.item_eles or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickItem,k)
    end
    Event.AddSelfListener(self, NetEvt.balatroGameHandleRoomAward, self.OnBalatroGameHandleRoomAward)
    Event.AddSelfListener(self,InternalEvt.skill_mahjong_req_time_out,self.OnSkillMahjongReqTimeOut) 
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    UIHelper.ShowView(UIViewDef.SkillMahjongPause)
end

function M:OnClickSkip()
    local saveId = self.skillMahjongModel:GetSaveId()
    self.skillMahjongModel:balatroGameHandleRoomAward(saveId,nil,SkillHandleType.Skip,SkillItemCategory.RoomAward)
end

function M:OnClickItem(go,idx)
    local data = self.display_rewards[idx]
    if data == nil then
        return
    end

    if data.recived then
        return
    end
    
    if data.coins then
        --这里展示井壁
        local saveId = self.skillMahjongModel:GetSaveId()
        self.skillMahjongModel:balatroGameHandleRoomAward(saveId,nil,SkillHandleType.Pick,SkillItemCategory.Coins)
        return 
    end
    UIHelper.ShowView(UIViewDef.SkillMahjongGameReward,data.list)
    self:Close()
end

function M:OnBalatroGameHandleRoomAward(data,req_data)
    if req_data.category == SkillItemCategory.Coins then
        self.display_rewards[1].recived = true
        self:RefreshRecivedState()
        local can_rec = false
        --是否全部领取完了
        for k,v in pairs(self.display_rewards or {}) do
            if not v.recived then
                can_rec = true
                break
            end
        end
        --播放金币获得动效
        self.item_eles[1].vFX:SetActive(false)
        self.item_eles[1].vFX:SetActive(true)
        self.skillMahjongModel:PlayAudioEffect("sound_spendmoney")
        if not can_rec then
            Event.Brocast(InternalEvt.skill_mahjong_war_back_trigger)
            self:Close()
        end
    end
end

function M:OnSkillMahjongReqTimeOut(req_name,req_data)
    if req_name == "handleRoomAward" then
        self.skillMahjongModel:balatroGameHandleRoomAward(req_data.saveId,req_data.id,req_data.handleType,req_data.category)
    end
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)  
    uiElemsBinder.skipTxt.text = i18NStr.act_4anniv_game_btn_021
end


return M