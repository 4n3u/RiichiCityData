--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/9/23 17:27:18
    Comment: ...
]]
local TimerTable   = require "Common/TimerTable"
local UIViewBase   = require "Modules/UIView/UIViewBase"
local UIToggleComp = require "UIView/Common/UIToggleComp"
local M            = class(UIViewBase)
local speed_step   = {1,2,4}

local selectColor = Color.New(169 / 255, 254 / 255, 83 / 255, 1)
local normalColor = Color.New(255 / 255, 255 / 255, 255 / 255, 1)

local BalatroRoomActionType = {
    Check  		= 1,  --跳过
    InCard  	= 2,  --摸牌
    OutCard 	= 3,  --出牌
    AnGang  	= 4,  --暗杠
    ZiMo 		= 5,  --自摸
    ChiHu 		= 6,  --吃糊
}

local BalatroRoomEventType = {
    GameAction  = 1, -- 玩家行动
    GangBao 	= 2, -- 杠宝牌信息
    Settle 		= 3, -- 玩家胡牌结算
}

local Speed2Idx = {

    [1] = 1,
    [2] = 2,
    [4] = 3
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.bagPackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.cdBinder             = CommonHelper.GetUIElemBinder(uiElemsBinder.cdGo)
    self.auto_gang_toggle     = UIToggleComp.new(uiElemsBinder.autoGangNode, false, nil, function(is_select, params)
        self:OnAutoGangToggle(is_select)
    end)
    self.set_eles             = {}
    self.autoGangBinder       = CommonHelper.GetUIElemBinder(uiElemsBinder.autoGangNode)

    for k,go in pairs(uiElemsBinder.sets or {}) do
        local ele =CommonHelper.GetUIElemBinder(go)
        self.set_eles[k] = ele
    end

    self.cur_speed_idx        = Speed2Idx[self.skillMahjongModel:GetCacheSpeed()]
    self.card_bg_id           = 0
    self.card_face_id         = 0
    self.room_id              = nil
    self.cardTempGo           = uiElemsBinder.tingCard
    self.cache_cards_list     = {}
    self.cur_action_data      = nil
    self.uiCamera             = GameModules.UIMgr:GetCamera()
    --关于牌的信息
    self.info_trigger_time    = 2
    self.cur_time             = 0
    self.start_hold           = false
    self.is_show_card_info    = false
    self.is_show_trigger_cd   = false
    self.ins_card             = nil
    self.trigger_pos          = nil
    self.is_auto_gang         = false
    self.is_auto_hu           = false
    self.is_auto_li           = true
    self.info_show_times      = 0
    self.has_an_gang          = false
    self.has_zi_mo            = false
    self.has_rong_he          = false
end

function M:OnShow()
    self.room_id = self.skillMahjongModel:GetRoomId()
    self.card_bg_id = self.bagPackModel:GetEquipID(EnumDefine.ItemType.CardBack)
    self.card_face_id = self.bagPackModel:GetEquipID(EnumDefine.ItemType.CardFace)
    UpdateBeat:Add(self.OnUpdate, self)
    self:RefreshSetDisplay()
    local speed = speed_step[self.cur_speed_idx]
    self.uiElemsBinder.speedTxt.text = string.format("x%s",speed)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.liZhiBtn, self.OnClickLiZhi)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rongBtn, self.OnClickRong)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ziMoBtn, self.OnClickZimo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.anGangBtn, self.OnClickAnGang)
    UITools.AddSelfClickHandle(self, uiElemsBinder.checkBtn, self.OnClickCheck)
    UITools.AddSelfClickHandle(self, uiElemsBinder.packBtn, self.OnClickPack)
    UITools.AddSelfClickHandle(self, uiElemsBinder.unPackBtn, self.OnClickUnPack)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeMask, self.OnClickUnPack)

    for k, text in pairs(uiElemsBinder.texts or {}) do
        UITools.AddSelfClickHandle(self, text.gameObject, self.OnClickSet,k)
    end

    for k, go in pairs(uiElemsBinder.sets or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickSet,k)
    end

    UITools.AddSelfPointHandle(self, uiElemsBinder.tingBtn, self.OnPointTing)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tstPlayBtn, self.OnClickTstPlay)
    UITools.AddSelfClickHandle(self, uiElemsBinder.addSpeedBtn, self.OnClickAddSpeed)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tstLizhi, self.OnClickTstLizhi)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tstResult, self.OnClickTstResult)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tstDraw, self.OnClickTstDraw)
    --Event
    Event.AddSelfListener(self, InternalEvt.on_show_tidy_item_tip, self.OnShowTidyItemsTip)
    Event.AddSelfListener(self, InternalEvt.on_skillmahjong_oper, self.OnSkillMahjongOper)
    Event.AddSelfListener(self, InternalEvt.on_skillmahjong_tinglist, self.OnSkillMahjongTingList)
    Event.AddSelfListener(self, InternalEvt.on_hold_card_info_trigger, self.OnHoldCardInfoTrigger)
    Event.AddSelfListener(self, InternalEvt.skill_mahjong_auto_hu, self.OnSkillMahjongAutoHu)
    
end


--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    UpdateBeat:Remove(self.OnUpdate, self)
end




function M:UpdateOperBtnsLanguage()
    local btns = self.uiElemsBinder.operBtns;
    local lan_name = string.format("_language_%s", "operBtns")
    local lan_keys = self.uiElemsBinder[lan_name]
    local enter_room_data = self.enter_room_data
    local langType = LocalizationUtil.GetLanguage() 
    for idx, lan_key in pairs(lan_keys) do
        --台麻英文需要转换
        UIHelper.LoadTableBtnsIcon(btns[idx],lan_key,self.uiResLoaderCmptCache,true)    
    end
end


function M:OnSkillMahjongAutoHu(auto_hu)
    self.is_auto_hu = auto_hu
    self:RefreshSetDisplay()
end


function M:OnHoldCardInfoTrigger(type,pos,card)
    
    if type == 1 then
        --按下
        if self.start_hold == false then
            pos.z = 0
            local world_pos = self.uiCamera:ScreenToWorldPoint(pos)
            world_pos.z = 0
            self.ins_card = card
            self.trigger_pos = world_pos
            if self.info_show_times >= 2 then
                --直接触发                
                UIHelper.ShowView(UIViewDef.SkillMahjongCardInfo,self.trigger_pos,self.ins_card)
            else
                -- cd
                self.cur_time = 0
                self.start_hold = true
                self.cdBinder.inner.fillAmount = 0
                self.cdBinder.go.transform.position = world_pos
            end
        end
    end

    if type == 2 or type == 3 then
        --抬起 --离开
        self.start_hold = false
        self.is_show_trigger_cd = false
        self.is_show_card_info = false
        self.ins_card = nil
        self.cdBinder.go:SetActive(false)
        UIHelper.HideView(UIViewDef.SkillMahjongCardInfo)
    end
end

function M:OnUpdate()
    if not self.start_hold then
        return 
    end
    if self.is_show_card_info then
        return
    end

    self.cur_time = self.cur_time + Time.deltaTime
    if not self.is_show_trigger_cd then
        if self.cur_time >= 0.5 then
            self.is_show_trigger_cd = true
            self.cdBinder.go:SetActive(true)
        end
    end

    if self.cur_time >= self.info_trigger_time then
        self.cur_time = 0
        self.info_show_times = self.info_show_times + 1
        self.cdBinder.go:SetActive(false)
        self.start_hold = false
        self.is_show_card_info = true
        UIHelper.ShowView(UIViewDef.SkillMahjongCardInfo,self.trigger_pos,self.ins_card)
    else
        local prcent = self.cur_time / self.info_trigger_time
        self.cdBinder.inner.fillAmount = prcent
    end
end

function M:OnAutoGangToggle(is_select)
    self.is_auto_gang = is_select
    if self.is_auto_gang then
        if self.has_an_gang and (not self.has_zi_mo) and (not self.has_rong_he) then
            self:OnClickAnGang()
        end
    end
end

function M:OnClickLiZhi()
    local card_data = self.cur_action_data.card
    self.skillMahjongModel:balatroRoomDoAction(self.room_id,BalatroRoomActionType.OutCard,card_data.card,true)
    Event.Brocast(InternalEvt.on_skillmahjong_skill_build_done)
end

function M:OnClickRong()
    local card_data = self.cur_action_data.card
    self.skillMahjongModel:balatroRoomDoAction(self.room_id,BalatroRoomActionType.ChiHu,card_data.card,false)
end

function M:OnClickZimo()
    local card_data = self.cur_action_data.card
    self.skillMahjongModel:balatroRoomDoAction(self.room_id,BalatroRoomActionType.ZiMo,card_data.card,false)
end

function M:OnClickAnGang()
    local card_data = self.cur_action_data.card
    self.skillMahjongModel:balatroRoomDoAction(self.room_id,BalatroRoomActionType.AnGang,card_data.card,false)
end

function M:OnClickCheck()
    local card_data = self.cur_action_data.card
    self.skillMahjongModel:balatroRoomDoAction(self.room_id,BalatroRoomActionType.OutCard,card_data.card,self.cur_action_data.isCanLiZhi)
    Event.Brocast(InternalEvt.on_skillmahjong_skill_build_done)
end

function M:OnClickSet(go,k)
    if k == 1 then
        --理牌
        self.is_auto_li = not self.is_auto_li
        local gameTable = self.skillMahjongModel:GetGameTable()
        gameTable:SetIsAutoLi(self.is_auto_li)
    end
    if k == 2 then
        --自动糊
        self.is_auto_hu = not self.is_auto_hu
        if self.is_auto_hu then
            if self.has_zi_mo then
                self:OnClickZimo()
            end
            if self.has_rong_he then
                self:OnClickRong()
            end
        end

    end
    self:RefreshSetDisplay()
end

function M:RefreshSetDisplay()
    local uiElemsBinder = self.uiElemsBinder
    if self.is_auto_li then
        uiElemsBinder.texts[1].color = selectColor
        self.set_eles[1].checkmark:SetActive(true)
        self.set_eles[1].label.color = selectColor
    else
        uiElemsBinder.texts[1].color = normalColor
        self.set_eles[1].checkmark:SetActive(false)
        self.set_eles[1].label.color = normalColor
    end

    if self.is_auto_hu then
        uiElemsBinder.texts[2].color = selectColor
        self.set_eles[2].checkmark:SetActive(true)
        self.set_eles[2].label.color = selectColor
    else
        uiElemsBinder.texts[2].color = normalColor
        self.set_eles[2].checkmark:SetActive(false)
        self.set_eles[2].label.color = normalColor
    end
end

function M:OnClickPack()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.closeMask:SetActive(true)
    uiElemsBinder.leftAnimator:Play("OperateSetPanel_Into")
end

function M:OnClickUnPack()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.closeMask:SetActive(false)
    uiElemsBinder.unPackBtn:SetActive(false)
    uiElemsBinder.packBtn:SetActive(true)
    uiElemsBinder.tip:SetActive(false)
    uiElemsBinder.leftAnimator:Play("OperateSetPanel_Close",0,0)
end

function M:OnPointTing(isDown)

    local uiElemsBinder = self.uiElemsBinder
    if isDown then
        local gameTable = self.skillMahjongModel:GetGameTable()
        local player = gameTable:GetPlayer(1)
        local ting_list = player:GetTingList()
        if #ting_list <= 0 then
            return
        end
        uiElemsBinder.tipsTing:SetActive(true)
        for _,go in pairs(self.cache_cards_list or {}) do
            go:SetActive(false)
        end

        --排序
        local sortMap = GameHelper.GetSortTable(1)
        table.sort(ting_list,function (a,b)
            local aValue = sortMap[a.tingCard]
            local bValue = sortMap[b.tingCard]
            if aValue > bValue then
                return false
            elseif aValue < bValue then
                return true
            else
                return false
            end
        end)


        for idx,tingInfo in pairs(ting_list or {}) do
            local go = self:GetOrCreateCardGo(idx)
            local ele = CommonHelper.GetUIElemBinder(go)
            UIHelper.ShowCardFlag(go, tingInfo.tingCard, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
            ele.zhenTing:SetActive(tingInfo.isZhenTing)
            ele.wuYi:SetActive(tingInfo.isWuYi)
            ele.cardNumTxt.text = tingInfo.leftNum .. i18NStr.GAME_COMMON_ZHANG
        end
    else
        uiElemsBinder.tipsTing:SetActive(false)
    end
end

function M:OnClickTstPlay()
    local gameTable = self.skillMahjongModel:GetGameTable()
    local player = gameTable:GetPlayer(1)
    player:Play(1,nil,false)
end

function M:OnClickTstLizhi()
    local gameTable = self.skillMahjongModel:GetGameTable()
    local player = gameTable:GetPlayer(1)
    player:FallLiZhiBang()
end

function M:OnClickTstResult()
    
    UIHelper.ShowView(UIViewDef.SkillMahjongResult)
end

function M:OnClickTstDraw()
    local gameTable = self.skillMahjongModel:GetGameTable()
    gameTable:Draw(1,1)
end

function M:OnClickAddSpeed()
    local uiElemsBinder = self.uiElemsBinder
    self.cur_speed_idx = self.cur_speed_idx + 1
    if self.cur_speed_idx > #speed_step then
        self.cur_speed_idx = 1
    end
    local speed = speed_step[self.cur_speed_idx]
    uiElemsBinder.speedTxt.text = string.format("x%s",speed)
    --这里发送速度
    self.skillMahjongModel:SetCacheSpeed(speed)
    Event.Brocast(InternalEvt.skill_mahjong_set_speed,speed)
end

function M:GetOrCreateCardGo(idx)
    local uiElemsBinder = self.uiElemsBinder
    local go = self.cache_cards_list[idx]
    if go == nil then
         go = FunctionUtil.newObject(self.cardTempGo,uiElemsBinder.tipsTingCards)
         self.cache_cards_list[idx] = go
    end
    go:SetActive(true)
    return go
end

function M:OnBalatroRoomDoAction(data,req_data)
    local eventList = data.eventList
    local currentAction = data.currentAction
end

function M:OnShowTidyItemsTip(flag)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.buildTipNode:SetActive(flag)
end

function M:OnSkillMahjongOper(show,data)
    local uiElemsBinder = self.uiElemsBinder
    if not show then
        uiElemsBinder.liZhiBtn:SetActive(false)
        uiElemsBinder.ziMoBtn:SetActive(false)
        uiElemsBinder.rongBtn:SetActive(false)
        uiElemsBinder.anGangBtn:SetActive(false)
        uiElemsBinder.checkBtn:SetActive(false)
        self:ResetAnyActionState()
        return
    end
    if data == nil then
        return
    end
    self.has_zi_mo = false
    self.has_rong_he = false
    self.has_an_gang = false
    self.cur_action_data = data
    uiElemsBinder.liZhiBtn:SetActive(data.isCanLiZhi)

    local is_active_check = false
    if data.isZiMo then
        uiElemsBinder.ziMoBtn:SetActive(true)
        is_active_check = false
        self.has_zi_mo = true
    else
       uiElemsBinder.ziMoBtn:SetActive(false)
    end

    if data.isChiHu then
        uiElemsBinder.rongBtn:SetActive(true)
        is_active_check = false
        self.has_rong_he = true
    else
        uiElemsBinder.rongBtn:SetActive(false)
    end

    if #data.anGangCards >= 1 then
        uiElemsBinder.anGangBtn:SetActive(true)
        is_active_check = true
        self.has_an_gang = true
    else
        uiElemsBinder.anGangBtn:SetActive(false)
    end
    
    if self.has_an_gang and self.has_zi_mo == false and self.has_rong_he == false and data.isCanLiZhi == false then
        uiElemsBinder.checkBtn:SetActive(true)
    end

    local gameTable = self.skillMahjongModel:GetGameTable()
    local player = gameTable:GetPlayer(1)
    


    if self.has_zi_mo and self.is_auto_hu then
        self:OnClickZimo()
        return
    end

    if self.has_rong_he and self.is_auto_hu then
        self:OnClickRong()
        return
    end

    if self.has_an_gang and self.is_auto_gang and (not self.has_zi_mo) and (not self.has_rong_he) then
        --执行自动杠
        self:OnClickAnGang()
    end
end

function M:ResetAnyActionState()
    self.has_an_gang = false
    self.has_rong_he = false
    self.has_zi_mo = false
end

function M:CheckHasAnyActionActive()
    local uiElemsBinder = self.uiElemsBinder
    local active1 = uiElemsBinder.liZhiBtn.activeSelf
    local active2 = uiElemsBinder.rongBtn.activeSelf
    local active3 = uiElemsBinder.ziMoBtn.activeSelf
    local active4 = uiElemsBinder.anGangBtn.activeSelf
    return active1 or active2 or active3 or active4
end

function M:OnSkillMahjongTingList(ting_list)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tingBtn:SetActive(#ting_list > 0)
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.autoGangBinder.name_txt.text = i18NStr.ROOM_AUTO_GANG_NAME
    uiElemsBinder.texts[1].text = i18NStr.OPER_SET_1
    uiElemsBinder.texts[2].text = i18NStr.OPER_SET_2
    uiElemsBinder.buildTipTxt.text = i18NStr.act_4anniv_game_tip_010
    self.set_eles[1].label.text = i18NStr.OPER_SET_TIP_1
    self.set_eles[2].label.text = i18NStr.OPER_SET_TIP_2
    self:UpdateOperBtnsLanguage()
end

return M
