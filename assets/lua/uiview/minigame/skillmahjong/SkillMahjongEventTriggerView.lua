--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/05 14:31:59
    Comment: 
]]
local UIViewBase      = require "Modules/UIView/UIViewBase"
local TimerTable      = require "Common.TimerTable"
local M               = class(UIViewBase)


local poster_2_spr = {
    [1] = "center_tu_1",
    [2] = "center_tu_2",
    [3] = "center_tu_3",
    [4] = "center_tu_4"
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.timerTable           = nil
    self.option_eles          = {}
    for k, go in pairs(uiElemsBinder.options or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.option_eles,ele)
    end
    self.cur_option_data = nil
    self.event_id        = nil
    self.net_data        = nil
    self.set_poster      = false
    self.search_time     = 0
    self.select_times    = 0
    self.send_net_idx    = nil
end

function M:OnShow(event_id,search_time)
    self.search_time = search_time or 0
    self.timerTable = TimerTable.new()
    self.event_id = event_id
    local cfg = Configuration.skill_mahjong_event_config[event_id]
    if cfg == nil then
        self:Close()
        return
    end
    self:RefreshDisplay(cfg)
    self.skillMahjongModel:PlayAudioEffect("sound_event")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    -- UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    for idx, go in pairs(uiElemsBinder.options or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickOption,idx)
    end
    UITools.AddSelfClickHandle(self, uiElemsBinder.packBtn, self.OnClickPack)
    Event.AddSelfListener(self,NetEvt.balatroGameEventChoice,self.OnBalatroGameEventChoice)
    Event.AddSelfListener(self, NetEvt.balatroGetRoomInfo, self.OnBalatroGetRoomInfo)
    Event.AddSelfListener(self,NetEvt.balatroGameHandleEventItem,self.OnBalatroGameHandleEventItem) 
    Event.AddSelfListener(self,InternalEvt.skill_mahjong_effect_close,self.OnSkillMahjongEffectClose) 
    Event.AddSelfListener(self,InternalEvt.skill_mahjong_req_time_out,self.OnSkillMahjongReqTimeOut) 
end
--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefreshDisplay(cfg,ignore_call)
    
    local uiElemsBinder = self.uiElemsBinder
    if cfg.title then
        uiElemsBinder.contentTitle.text = i18NStr[cfg.title]
    end
 
    if cfg.desc then
        uiElemsBinder.contentDesc.text = i18NStr[cfg.desc]
    end

    if self.set_poster == false then
        local map_id = self.skillMahjongModel:GetMapId()
        local spr_name = poster_2_spr[map_id]
        self.set_poster = true
        uiElemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SkillMahjongEventTrigger",spr_name)
    end

    for k, ele in pairs(self.option_eles or {}) do
        ele.go:SetActive(false)
    end

    for k,item in pairs(cfg.options or {}) do
        local ele = self.option_eles[k]
        ele.go:SetActive(true)
        if item.count and item.itemId then
            local ct = i18NStr[item.text] or ""
            local item_name = i18NStr["act_4anniv_game_skill_name"..item.itemId]
            local res = string.format(ct,item.count,item_name)
            ele.optionTxt.text = res
        elseif item.count and item.count2 then
            local ct = i18NStr[item.text] or ""
            local res = string.format(ct,item.count,item.count2)
            ele.optionTxt.text = res
        elseif item.itemId then
            local ct = i18NStr[item.text] or ""
            local item_name = i18NStr["act_4anniv_game_skill_name"..item.itemId]
            local res = string.format(ct,item_name)
            ele.optionTxt.text = res

        elseif item.count then
            local ct = i18NStr[item.text] or ""
            local res = string.format(ct,item.count)
            ele.optionTxt.text = res
        elseif item.time then
            --取服务器值
            local ct = i18NStr[item.text] or ""
            local res = string.format(ct,self.search_time)
            ele.optionTxt.text = res
        else
            local ct = i18NStr[item.text]
            ele.optionTxt.text = ct
        end
    end

    if cfg.call and (not ignore_call)  then
        --选中既有的效果
        self:CallFunc(nil,nil,cfg.call)
    end
    self.cur_option_data = cfg
end

function M:GetBackOptionCfg(eventId,selectIdx)
    local cfg = Configuration.skill_mahjong_event_config[eventId]
    if cfg then
        local options_data = cfg.options
        if options_data and options_data[selectIdx] then
            local op_data = options_data[selectIdx]
            return op_data.back
        end
    end
end

function M:OnBalatroGameEventChoice(_data,req_data)
    self.net_data = _data
    local data = _data
    self:DoOptionCallBack(data.currentEvent,data,req_data.choice)
end

function M:OnBalatroGetRoomInfo()
    self:OnClickClose()
end

function M:OnBalatroGameHandleEventItem(data,req_data)

end

function M:OnSkillMahjongEffectClose()
    if self.event_id ~= 19 then
        self:Close()    
    end
end

function M:OnSkillMahjongReqTimeOut(req_name,req_data)
    if req_name == "choice" then
        self.skillMahjongModel:balatroGameEventChoice(req_data.saveId,req_data.choice)
    end

    if req_name == "getRoom" then
        self.skillMahjongModel:balatroGetRoomInfo(req_data.roomId)
    end
end

function M:OnClickClose()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOption(_,idx)
    local options_data = self.cur_option_data.options
    local data = options_data[idx]
    if data == nil then
        return
    end

    if self.event_id == 18 or self.event_id == 8 or self.event_id == 12 or self.event_id == 28 or self.event_id == 29 or self.event_id == 30 then
        self.select_times = self.select_times + 1
        if self.select_times >= 2 then
            --请求协议
            local saveId = self.skillMahjongModel:GetSaveId()
            self.skillMahjongModel:balatroGameEventChoice(saveId,self.send_net_idx)
        else
            --自动下一步,这里从新回到1 
            self:RefreshDisplay(data.after,true)
            local cfg = Configuration.skill_mahjong_event_config[self.event_id]
            self.cur_option_data = cfg
            self.send_net_idx = idx
        end
    else
        if self.net_data == nil then
            local saveId = self.skillMahjongModel:GetSaveId()
            self.skillMahjongModel:balatroGameEventChoice(saveId,idx)
        else
            --直接执行
            self:OnBalatroGameEventChoice(self.net_data,{choice = idx})
        end
    end
end

function M:OnClickPack()
    UIHelper.ShowView(UIViewDef.SkillMahjongPack,false)
end

function M:DoOptionCallBack(event_data,root_data,idx)
    local is_success = root_data.probEventSuccess
    local options_data = self.cur_option_data.options
    local data = options_data[idx]

    if self.event_id == 18 or self.event_id == 8 or self.event_id == 12 or self.event_id == 28 or self.event_id == 29 or self.event_id == 30 then
        if self.select_times >= 2 then
            data = data.after.options[1] --写死1 
        end
    end

    if data.call and data.call ~= "" then
        self:CallFunc(event_data,root_data,data.call)
    end

    if is_success and data.success then
        self:RefreshDisplay(data.success)
        return
    end

    if (not is_success) and data.fail then
        self:RefreshDisplay(data.fail)
        return
    end

    if data.after then
        self:RefreshDisplay(data.after)
    end
end

function M:CallFunc(event_data,root_data,fun_name)
    --进入搜索
    if fun_name == "EnterSearch" then
        self:OnClickClose()
        UIHelper.ShowView(UIViewDef.SkillMahjongSearch,event_data.currentGift,event_data.leftGiftNum,event_data.currentGiftNum)
    end

    if fun_name == "Exit" then
        --退出
        self:OnClickClose()
    end

    if fun_name == "EnterWar" then
        --战斗
        local room_id = root_data.roomId
        if room_id ~= "" then
            self.skillMahjongModel:balatroGetRoomInfo(room_id)
        end
    end

    if fun_name == "GameOver" then
        local map_id = self.skillMahjongModel:GetMapId()
        local end_info  = root_data.endInfo
        if end_info.isWin then
            UIHelper.ShowView(UIViewDef.SkillMahjongWin,end_info,false,false)
        else
            UIHelper.ShowView(UIViewDef.SkillMahjongFail,end_info,false,false)
        end
    end

    if fun_name == "AllGameOver" then
        --ex关获得胜利
        local end_info  = root_data.endInfo
        if end_info.isWin then
            UIHelper.ShowView(UIViewDef.SkillMahjongWin,end_info,false,false)
        else
            UIHelper.ShowView(UIViewDef.SkillMahjongFail,end_info,false,false)
        end
        self:OnClickClose()
    end

    if fun_name == "SelectGoods" then
        --3选1界面
        local wait_select_list = {}
        for k, v in pairs(event_data.skillList or {}) do
            local item = {type = 0,id = v.id,skill_id = v.skillId,dValue = v.dValue,coins = v.coins,sellCoins = v.sellCoins}
            table.insert(wait_select_list,item)
        end
        for k, v in pairs(event_data.propItemList or {}) do
            local item = {type = 1,id = v.id,skill_id = v.itemId,dValue = v.dValue,coins = v.coins,sellCoins = v.sellCoins}
            table.insert(wait_select_list,item)
        end
        local all_pick_count = event_data.pickNum
        UIHelper.ShowView(UIViewDef.SkillMahjongSelectGoods,wait_select_list,all_pick_count)
        self:OnClickClose()
    end

    if fun_name == "PlayLostHpEffectAndPackEffect" then
        --播放失去生命，同时指向背包
        UIHelper.ShowView(UIViewDef.SkillMahjongEffect,fun_name)
    end

    if fun_name == "PackageEffect" then
        --指向背包特效
        UIHelper.ShowView(UIViewDef.SkillMahjongEffect,fun_name)
    end

 
    if fun_name == "PlayCoinEffect" then
        --播放获得金币特效
        UIHelper.ShowView(UIViewDef.SkillMahjongEffect,fun_name)
    end

    if fun_name == "GoAhead" then
        --进入ex关，回到地图1（到达第五关）
        local end_info  = root_data.endInfo
        if end_info.isWin then
            UIHelper.ShowView(UIViewDef.SkillMahjongWin,end_info,false,true)
        else
            UIHelper.ShowView(UIViewDef.SkillMahjongFail,end_info,false,false)
        end
        Event.Brocast(InternalEvt.skill_mahjong_enter_next_level)
        self:OnClickClose()
    end

    if fun_name == "PlayCoinAndLostItemEffect" then
        --播放获得金币和失去物品动效，动效结束后关闭事
        UIHelper.ShowView(UIViewDef.SkillMahjongEffect,fun_name)
    end

    if fun_name == "OpenNext" then
        --进入传送门
        Event.Brocast(InternalEvt.skill_mahjong_enter_next_level)
        self:OnClickClose()
    end

    if fun_name == "EnterShop" then
        --商店事件
        UIHelper.ShowView(UIViewDef.SkillMahjongShop)
        self:OnClickClose()
    end
end

--外部调用
function M:GetPackPos()
    local uiElemsBinder = self.uiElemsBinder
    return uiElemsBinder.packBtn.transform.position
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M