--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/9/23 17:27:18
    Comment: ...手牌构筑
]]

local TimerTable         = require "Common/TimerTable"
local UIViewBase         = require "Modules/UIView/UIViewBase"
local SkillMahjongBuild  = require "UIView/MiniGame/SkillMahjong/SkillMahjongBuild"
local SelectCard         = require "UIView/MiniGame/SkillMahjong/SelectCard"
local HandCard           = require "UIView/MiniGame/SkillMahjong/HandCard"
local BaoCard            = require "UIView/MiniGame/SkillMahjong/BaoCard"
local PkInfoCmp          = require "UIView/MiniGame/SkillMahjong/PkInfoCmp"
local SkillMahjongPlayer = require "UIView/MiniGame/SkillMahjong/SkillMahjongPlayer"
local M                  = class(UIViewBase)
local CNT_WIDTH          = 1300
local PDL                = 20

local ItemCategory ={
    Skill		= 0, --技能
    PropItem 	= 1, --道具
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.grayMat              = uiElemsBinder.grayImg.material
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.buildCmp             = SkillMahjongBuild.new(uiElemsBinder.buildNode,self.uiResLoaderCmptCache,self)
    self.handContainer        = uiElemsBinder.selectedListView
    self.selectCardTmp        = uiElemsBinder.cardItem
    self.holdContainer        = uiElemsBinder.selectCardListView
    self.holdCmp              = uiElemsBinder.selectItem
    self.soltTmp              = uiElemsBinder.soltItem
    self.tingCardGo           = uiElemsBinder.tingCardItem
    self.ting_cards_list      = {}
    --pk信息
    self.pkInfoCmp            = PkInfoCmp.new(uiElemsBinder.playerInfoNode,self.uiResLoaderCmptCache,self)
    self.playerComps          = {}
    for k,go in pairs(uiElemsBinder.players or {}) do    
        self.playerComps[k] = SkillMahjongPlayer.new(go,self.uiResLoaderCmptCache,self)
    end
    self.normalMat            = nil
    self.handCards            = {}
    self.baoCards             = {}
    self.select_cards         = {}
    self.card_bg_id           = 14001
    self.card_face_id         = 26001
    self.bef_near_item        = nil
    self.room_id              = nil
    self.game_start_data      = nil
    self.readyTriggerItem     = nil
    self.readyFlags           = {}
    self.all_card_group_num   = 0
    self.left_in_card_num     = 0
    self.select_hold_item     = nil
    self.select_hand_item     = nil
    self.refresh_cost_num     = 0
    self.free_times           = 0
    self.slot_list            = {}
    self.fan_info_gos         = {}
    self.fan_go_temp          = uiElemsBinder.fanYiItem
    self.info_container       = uiElemsBinder.fanYiListRtf
    self.max_ting_info        = nil
end

function M:OnShow()
    self.card_bg_id = self.bagpackModel:GetEquipID(EnumDefine.ItemType.CardBack)
    self.card_face_id = self.bagpackModel:GetEquipID(EnumDefine.ItemType.CardFace)
    self.room_id = self.skillMahjongModel:GetRoomId()
    self.game_start_data = self.skillMahjongModel:GetGameStartData()
    local myPlayerData = self.game_start_data.player
    local imagePlayerData = self.game_start_data.imagePlayer
    self:CreateBaoCards()
    self:CreateSelectCards(self.game_start_data.buildCards)
    self:CreateBaseHandCard()
    self:RefreshBaoList(self.game_start_data.baoCardList)
    self.buildCmp:SetPosDir(2)
    self.buildCmp:SetCustomClickEvent(true)
    self.buildCmp:SetCtrlType(5)
    self.buildCmp:SetSkillItems(myPlayerData.propItemList)
    self.buildCmp:SetCanEdit(false)
    self.buildCmp:SetType(1)
    local flags = self:GetBuilHandCards()
    self.skillMahjongModel:balatroGetBuildTingInfo(self.room_id,flags,false)    
    self:RefreshInCardNum()
    self:RefreshRefreshCost(myPlayerData.freeRefreshTimes)
    local player_datas = {myPlayerData,imagePlayerData}
    for k,player_data in pairs(player_datas or {}) do
        --设置pk信息
        self.pkInfoCmp:UpdateScoreByUserId(player_data.userId,player_data.point)
        self.pkInfoCmp:InitLeftDrawNumByUserId(player_data.userId,player_data.InCardNum)
        self.playerComps[k]:SetDisplay(player_data)
    end
    self.pkInfoCmp:SetTopLimit(imagePlayerData.pointLimit)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
   
    uiElemsBinder.maskEv.onPointEvent = function()
        self:OnClickDetailMask()
    end
    UITools.AddSelfClickHandle(self, uiElemsBinder.hideDetailsButton, self.OnClickDetailMask)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickCancelUse)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.refreshBtn, self.OnClickRefresh)
    UITools.AddSelfClickHandle(self, uiElemsBinder.detailsBtn, self.OnClickDetails)
    UITools.AddSelfClickHandle(self, uiElemsBinder.helpBtn, self.OnClickHelp)
    UITools.AddSelfClickHandle(self, uiElemsBinder.skillGroupBtn, self.OnClickSkillGroup)
    Event.AddSelfListener(self, NetEvt.balatroRefreshBuild, self.OnBalatroRefreshBuild)
    Event.AddSelfListener(self, NetEvt.balatroBuildCards, self.OnBalatroBuildCards)
    Event.AddSelfListener(self, NetEvt.balatroGetBuildTingInfo, self.OnBalatroGetBuildTingInfo)
    Event.AddSelfListener(self, NetEvt.balatroUsePropItem,self.OnBalatroUsePropItem)
    Event.AddSelfListener(self, NetEvt.balatroRoomSell,self.OnBalatroRoomSell)
    Event.AddSelfListener(self,NetEvt.NET_CMD_LOGIN_BACK, self.OnLoginBack)
    --道具的使用
    Event.AddSelfListener(self,InternalEvt.on_skillmahjong_use_item,self.OnSkillMahjongUseItem)
    Event.AddSelfListener(self,InternalEvt.on_skillmahjong_item_ready,self.OnSkillMahjongItemReady)   
    Event.AddSelfListener(self,InternalEvt.on_skillmahjong_item_trigger,self.OnSkillMahjongItemTrigger)
    Event.AddSelfListener(self,InternalEvt.on_skillmahjong_shop_item,self.OnSkillMahjongShopItem)
    Event.AddSelfListener(self,InternalEvt.on_select_hand_build_item,self.OnSelectHandBuildItem)
    Event.AddSelfListener(self,InternalEvt.skill_mahjong_click_item,self.OnSkillMahjongClickItem)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

    
end

function M:CreateBaoCards()
    local uiElemsBinder = self.uiElemsBinder
    for k,go in pairs(uiElemsBinder.baoCards or {}) do
        local baoCard = BaoCard.new(go,self.uiResLoaderCmptCache,self)
        baoCard:ShowFlag(false)
        table.insert(self.baoCards,baoCard)
    end
end

function M:CreateBaseHandCard()
    local player = self.game_start_data.player
    local cards = player.handCards
    for k,item in ipairs(cards or {}) do
        local go = FunctionUtil.newObject(self.selectCardTmp,self.handContainer)
        local ele = CommonHelper.GetUIElemBinder(go)
        local handCard = HandCard.new(go,self.uiResLoaderCmptCache,self)
        handCard:SetFlag(item.card)
        handCard:SetOriginFlag(item.card)
        handCard:SetId(item.id)
        handCard:SetPoint(item.point)
        handCard:SetEffect(item.effect)
        table.insert(self.handCards,handCard)
    end
    self:SortHandCards()
    self.skillMahjongModel:SetUIHandCards(self.handCards)
end

function M:CreateSelectCards(_cards)
   local cards = self:SortSelectCardsByNetData(_cards)
   self.select_cards = {}
   for i = 1,24 do
        local solt = FunctionUtil.newObject(self.soltTmp,self.holdContainer)
        local go = FunctionUtil.newObject(self.holdCmp,self.holdContainer)
        local ele = CommonHelper.GetUIElemBinder(go)
        local item = cards[i] 
        local pos = self:CalcPos(i)
        local select_card = SelectCard.new(go,self.uiResLoaderCmptCache,self)
        solt.transform.localPosition = pos
        select_card:SetLocalPos(pos)
        select_card:SetOrginLocalPos(pos)
        table.insert(self.slot_list,solt)
        if item then
            local flag = item.flag --已经修改过了
            UIHelper.ShowCardFlag(go,flag,self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
            select_card:SetFlag(flag)
            select_card:SetId(item.id)
            select_card:SetPoint(item.point)
            select_card:SetEffect(item.effect)
            local is_bao_card = self:CheckIsBaoCard(flag)
            select_card:ShowBaoPaiLight(is_bao_card)
        else
            solt:SetActive(false)
            select_card:SetActive(false)
            select_card:SetFlag(0)
        end
        table.insert(self.select_cards,select_card)
   end
   self:SyncBaoPaiLight()
   --记录可选的牌
   self.skillMahjongModel:SetSelectCards(self.select_cards)
end

function M:RefreshSelectCards(cards)
    local cards = self:SortSelectCardsByNetData(cards)
    for k,card in pairs(self.select_cards or {}) do
        local data = cards[k]
        local solt = self.slot_list[k]
        if data then
            card:SetFlag(data.flag)
            card:SetId(data.id)
            card:SetPoint(data.point)
            card:SetEffect(data.effect)
            --更新
            card:SetActive(true)
            solt:SetActive(true)
        else
            card:SetActive(false)
            solt:SetActive(false)
            card:SetFlag(0)
        end
    end
end

function M:ReSortSelectCard()
    local list = {}
    for k,card in pairs(self.select_cards or {}) do
        local item = {card = card:GetFlag(),id = card:GetId(),point = card:GetPoint(),effect = card:GetEffect()}
        if card:GetFlag() ~= 0 then
            table.insert(list,item)
        end
    end

    list = self:SortSelectCardsByNetData(list)

    for k,card in pairs(self.select_cards or {}) do
        local data = list[k]
        local solt = self.slot_list[k]
        if data then
            local is_bao_card = self:CheckIsBaoCard(data.flag)
            card:SetFlag(data.flag)
            card:SetId(data.id)
            card:SetPoint(data.point)
            card:SetEffect(data.effect)
            card:ShowBaoPaiLight(is_bao_card)
            card:SetActive(true)
            solt:SetActive(true)
        else
            card:SetActive(false)
            card:SetFlag(0)
            solt:SetActive(false)
        end
    end
end

function M:CheckReplace(card,world_pos)
    world_pos.z = 0
    local first_card = self.handCards[1]
    local min_dis = Vector3.Distance(world_pos,first_card:GetWorldPos())
    local target = first_card
    for i = 2,#self.handCards do
        local card = self.handCards[i]
        local wpos = card:GetWorldPos()
        local dis = Vector3.Distance(world_pos,wpos)
       
        if min_dis >= dis then
           min_dis = dis 
           target = card
        end
    end
    --进入范围
    if min_dis <= 1.02 and target then
        target:SetSelect(true)
        if target ~= self.bef_near_item and self.bef_near_item then
            self.bef_near_item:SetSelect(false)
        end
        self.bef_near_item = target
        return target
    else
        if self.bef_near_item then
            self.bef_near_item:SetSelect(false)
            self.bef_near_item = nil
        end
    end
end

function M:TryReplace(ins,world_pos,_target)
    local target = _target
    if world_pos then
        target = self:CheckReplace(ins,world_pos)
    end

    if self.bef_near_item then
        self.bef_near_item:SetSelect(false)
        self.bef_near_item = nil
    end

    if target then
        local originFlag = target:GetFlag()
        local origin_id = target:GetId()
        local origin_point = target:GetPoint()
        local origin_effect = target:GetEffect()
        local flag = ins:GetFlag()
        local id = ins:GetId()
        local point = ins:GetPoint()
        local effect = ins:GetEffect()
        target:SetFlag(flag)
        target:SetId(id)
        target:SetPoint(point)
        target:SetEffect(effect)
        ins:SetFlag(originFlag)
        ins:SetId(origin_id)
        ins:SetPoint(origin_point)
        ins:SetEffect(origin_effect)

        self:ReSortSelectCard()
        self:SortHandCards()
        self:SyncBaoPaiLight()
        local flags = self:GetBuilHandCards()
        local ids = self:GetBuildHandIds()
        self.skillMahjongModel:balatroGetBuildTingInfo(self.room_id,flags,false)    
        self.skillMahjongModel:balatroBuildCards(self.room_id,ids,false)
        return true
    end
    return false
end

function M:OnClickClose()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animator:Play("SMHBP_Close")
    self:DelayClose(0.3)
end

function M:CalcPos(idx)
    local offset_y = 84
    local line = math.floor(idx / 13)
    local haltw = - CNT_WIDTH / 2
    local x = haltw + 96 + 100 * ((idx - 1) - line * 12)
    return Vector3.New(x, offset_y - ( 140 * line) ,0)
end

function M:SortHandCards()
    local flags = {}
    for k,v in ipairs(self.handCards or {}) do
        local flag = v:GetFlag()
        local id = v:GetId()
        local point = v:GetPoint()
        local effect = v:GetEffect()
        table.insert(flags,{flag = flag,indexOfSet = k,id = id,point = point,effect = effect})
    end

    local sortMap = GameHelper.GetSortTable(1)
    table.sort(flags,function (a,b)
        local aValue = sortMap[a.flag]
        local bValue = sortMap[b.flag]
        if aValue > bValue then
            return false
        elseif aValue < bValue then
            return true
        else
            --相同按照索引排序
            if a.indexOfSet < b.indexOfSet then
                return true
            elseif a.indexOfSet > b.indexOfSet then
                return false
            else
                return false
            end
        end
    end)
  
    for k,v in pairs(self.handCards or {}) do
        local cfg = flags[k]
        v:SetOriginFlag(cfg.flag)
        v:SetFlag(cfg.flag)
        v:SetId(cfg.id)
        v:SetPoint(cfg.point)
        v:SetEffect(cfg.effect)
        local is_bao_card = self:CheckIsBaoCard(cfg.flag)
        v:ShowBaoPaiLight(is_bao_card)
    end
    self:SyncBaoPaiLight()
end

function M:CheckIsBaoCard(flag)
    local is_bao_card = false
    local bao_list = self.skillMahjongModel:GetBaoList()

    if GameHelper.IsChiBaoPai(flag) then
        return true
    end

    local real_flag1 = flag & 0xFF
    for k,_flag in pairs(bao_list or {}) do
        if real_flag1 == (_flag  & 0xFF) then
            is_bao_card = true
            break
        end
    end
    return is_bao_card
end

function M:SortSelectCardsByNetData(tb)

    local flags = {}
    for k,v in ipairs(tb or {}) do
        table.insert(flags,{flag = v.card,indexOfSet = k,id = v.id,point = v.point,effect = v.effect})
    end

    local sortMap = GameHelper.GetSortTable(1)
    table.sort(flags,function (a,b)
        local aValue = sortMap[a.flag]
        local bValue = sortMap[b.flag]
        if aValue > bValue then
            return false
        elseif aValue < bValue then
            return true
        else
            --相同按照索引排序
            if a.indexOfSet < b.indexOfSet then
                return true
            elseif a.indexOfSet > b.indexOfSet then
                return false
            else
                return false
            end
        end
    end)
    return flags
end

function M:SyncBaoPaiLight()
    
    for k,v in pairs(self.handCards or {}) do
        v:SyncBaoPaiLight()
    end
    for k,v in pairs(self.select_cards or {}) do
        v:SyncBaoPaiLight()
    end
end

function M:GetBuilHandCards()
    local flags = {}
    for k,v in ipairs(self.handCards or {}) do
        local flag = v:GetFlag()
        table.insert(flags,flag)
    end
    return flags
end

function M:GetBuildHandCardsOver()
    local list = {}
    for k,v in ipairs(self.handCards or {}) do
        local item = { card = v:GetFlag(),id = v:GetId(),point = v:GetPoint(),effect = v:GetEffect()}
        table.insert(list,item)
    end
    return list
end

function M:GetBuildHandIds()
    local ids = {}
    for k,v in ipairs(self.handCards or {}) do
        local id = v:GetId()
        table.insert(ids,id)
    end
    return ids
end

function M:OnClickDetailMask()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.detailsRoot:SetActive(false)
end

function M:OnClickCancelUse()
    if self.readyTriggerItem then
        self.readyTriggerItem:ExitTrigger()
        self.readyTriggerItem = nil
    end

    if self.select_hand_item then
        self.select_hand_item:SetSelect(false)
    end

    if self.select_hold_item then
        self.select_hold_item:SetSelect(false)
    end
    self.select_hold_item = nil
    self.select_hand_item = nil
end

function M:RefreshInCardNum()
    
    local uiElemsBinder = self.uiElemsBinder
    local myPlayerData = self.game_start_data.player
    self.all_card_group_num  = myPlayerData.CardGroupLeft
    self.left_in_card_num = myPlayerData.InCardNum
    uiElemsBinder.allDrawCardNum.text = string.format("%s/%s",myPlayerData.InCardNum,self.all_card_group_num)
    self.pkInfoCmp:UpdateMyDrawNum(myPlayerData.inCardNum)
end


function M:OnClickOk()

    if self.readyTriggerItem then
        return
    end
    local gameTable = self.skillMahjongModel:GetGameTable()

    if gameTable == nil then
        return
    end

    local player = gameTable:GetPlayer(1)
    if player == nil then
        return
    end
    local tingList = player:GetTingList()
    local has_ting = #tingList > 0

    local is_not_tip = false
    local curLevel = self.skillMahjongModel:GetMapLevel()
    local ignore_tip,ignore_level = self.skillMahjongModel:GetIsIgnoreBuildTip()

    if ignore_tip == 1 and ignore_level == curLevel then
        is_not_tip = true
    end

    if has_ting then

        if is_not_tip then
            local ids = self:GetBuildHandIds()
            self.skillMahjongModel:balatroBuildCards(self.room_id,ids,true)
        else
            local tip = i18NStr.act_4anniv_game_tip_008
            UIHelper.ShowView(UIViewDef.CommonConfirm,tip,function()
                --确认构筑
                local ids = self:GetBuildHandIds()
                self.skillMahjongModel:balatroBuildCards(self.room_id,ids,true)
            end, nil, nil, nil, nil, nil, nil, nil, {
                name = i18NStr.Seventeen_Steps_Hand_Select_Tips_3,
                default_val = false,
                call_back = function(isSelected)
                    self.skillMahjongModel:SetIgnoreBuildTip(isSelected,curLevel)
                end
            })
        end        
    else
        local tip = i18NStr.act_4anniv_game_tip_009
        UIHelper.ShowView(UIViewDef.CommonConfirm,tip,function()
            --确认构筑
            local ids = self:GetBuildHandIds()
            self.skillMahjongModel:balatroBuildCards(self.room_id,ids,true)
        end, nil, nil, nil, nil, nil, nil, nil)    
    end
end

function M:OnClickRefresh()
    if self.readyTriggerItem then
        return
    end
    if self.free_times > 0 then
        self.skillMahjongModel:balatroRefreshBuild(self.room_id)
    else
        if self.left_in_card_num <= self.refresh_cost_num then
            CommonHelper.ShowTips(i18NStr.act_4anniv_game_error_2) 
            return
        end
        self.skillMahjongModel:balatroRefreshBuild(self.room_id)
    end  
end

function M:OnClickDetails()

    if self.readyTriggerItem then
        return
    end
    local uiElemsBinder = self.uiElemsBinder

    if self.max_ting_info == nil or #self.max_ting_info <= 0 then
        return
    end

    for k,go in pairs( self.fan_info_gos or {}) do
        go:SetActive(false)
    end


    uiElemsBinder.fanYiListGrid.constraintCount = math.min(#self.max_ting_info, 3)
    uiElemsBinder.detailsRoot:SetActive(true)
    for k,item in pairs(self.max_ting_info or {}) do
        local go  = self:GetOrCreateFanInfoGo(k)
        local ele = CommonHelper.GetUIElemBinder(go)
        go:SetActive(true)
        ele.fanNameTxt.text = i18NStr["GAME_FANG_NAME_" .. item.fan_type]
        ele.fanNumTxt.text = item.fan_num
        local bgName = item.isConfirm and "center_details_seventeenlist_item1_seventeen_yizhong_di" or "center_details_seventeenlist_item1_seventeen_yizhong2_di"
        ele.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SeventeenSelectCard", bgName)
    end
end

function M:GetOrCreateFanInfoGo(idx)
    local go = self.fan_info_gos[idx]
    if go == nil then
        go = FunctionUtil.newObject(self.fan_go_temp,self.info_container)
        self.fan_info_gos[idx] = go
    end
    return go
end

function M:GetOrCreateTingGo(idx)
    local uiElemsBinder = self.uiElemsBinder
    local go  =self.ting_cards_list[idx]
    if go == nil then
        go = FunctionUtil.newObject(self.tingCardGo,uiElemsBinder.tingListView)
        self.ting_cards_list[idx] = go
    end
    go:SetActive(true)
    return go
end

function M:OnClickHelp()
    if self.readyTriggerItem then
        return
    end
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.FanType)
end

function M:OnClickSkillGroup()
    if self.readyTriggerItem then
        return
    end
    UIHelper.ShowView(UIViewDef.SkillMahjongPack,true)
end

--刷新
function M:OnBalatroRefreshBuild(data,req_data)
    
    local uiElemsBinder = self.uiElemsBinder
    local _buildCards = data.buildCards
    if _buildCards == nil then
        return
    end

    if self.select_hold_item  then
        self.select_hold_item:SetSelect(false)
        self.select_hold_item = nil
    end
  
    if self.select_hand_item then
        self.select_hand_item:SetSelect(false)
        self.select_hand_item = nil
    end

    --原本的18个
    local buildCards = self:SortSelectCardsByNetData(_buildCards)
    for k,card in ipairs(self.select_cards or {}) do
        local flag = 0
        local id = 0
        local point = 0
        local effect = 0
        local solt = self.slot_list[k]
        if buildCards[k] then
            flag = buildCards[k].flag
            id = buildCards[k].id
            point = buildCards[k].point
            effect = buildCards[k].effect
            local is_bao = self:CheckIsBaoCard(flag)
            card:SetFlag(flag)
            card:SetActive(true) 
            card:SetId(id)
            card:SetPoint(point)
            card:SetEffect(effect)
            card:ShowBaoPaiLight(is_bao)
            solt:SetActive(true)
        else
            card:SetActive(false)
            card:SetFlag(0) 
            solt:SetActive(false)
        end       
    end  

    local less_refresh_time = data.freeRefreshTimes
    self:RefreshRefreshCost(less_refresh_time)
    self.left_in_card_num = data.inCardNum
    uiElemsBinder.allDrawCardNum.text = string.format("%s/%s",data.inCardNum,self.all_card_group_num)
    self.pkInfoCmp:UpdateMyDrawNum(data.inCardNum)

   self:SyncBaoPaiLight()
end

function M:RefreshRefreshCost(less_refresh_time)
    local uiElemsBinder = self.uiElemsBinder
    self.free_times = less_refresh_time
    if less_refresh_time > 0 then
        --do someting
        uiElemsBinder.refreshTimes.text = "0"    
        self.refresh_cost_num = 0
    else
        local myPlayerData = self.game_start_data.player
        uiElemsBinder.refreshTimes.text = myPlayerData.buildRefreshCost
        self.refresh_cost_num = myPlayerData.buildRefreshCost
    end
end

function M:OnBalatroBuildCards(data,req_data)
    if req_data and req_data.isConfirm then
        local items = self:GetBuildHandCardsOver()
        local baoList = self.skillMahjongModel:GetBaoList()
        Event.Brocast(InternalEvt.on_handcard_build_complate,items,baoList)
        self.skillMahjongModel:balatroRoomNext(self.room_id)
        self:OnClickClose()   
    end
end

function M:OnBalatroGetBuildTingInfo(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    local tingList = data.tingList or {}
    local maxInfo = data.maxInfo
    local fangInfoTemp = {}
    local tingCards = {}
    for i, v in ipairs(tingList) do
        for fangType, fan in pairs(v.fangInfo) do
            fangType = tonumber(fangType)
            if not fangInfoTemp[fangType] then
                fangInfoTemp[fangType] = {}
            end
            local cnt = fangInfoTemp[fangType][fan]
            if not cnt then
                cnt = 0
            end
            fangInfoTemp[fangType][fan] = cnt + 1
        end
        table.insert(tingCards, v.tingCard)
    end

    local maxFangInfos = maxInfo.fangInfo
    local fangInfos = {}
    local tingCnt = #tingCards
    for k, v in pairs(maxFangInfos) do
        local fan_type = tonumber(k)
        local cnt = fangInfoTemp[fan_type] and fangInfoTemp[fan_type][v] or 0
        table.insert(fangInfos, {
            fan_type = fan_type,
            fan_num = v,
            isConfirm = tingCnt == cnt,
        })
    end

    self.max_ting_info = fangInfos

    table.sort(self.max_ting_info,function (a,b)
        return a.fan_num > b.fan_num
    end)

    local gameTable = self.skillMahjongModel:GetGameTable()
    local player = gameTable:GetPlayer(1)
    if player == nil then
        return
    end
    player:SetTingList(tingList)
    local ting_count = #tingList
    uiElemsBinder.specialTitle.gameObject:SetActive(ting_count <= 0)
    uiElemsBinder.fanNumTxt.text = maxInfo.totalFangNum
    uiElemsBinder.fuNumTxt.text = maxInfo.fuNum or 0
    --添加听什么牌

    if ting_count <= 0 then
        uiElemsBinder.tingRoot:SetActive(false)
    else
        for k,go in pairs(self.ting_cards_list or {}) do
            go:SetActive(false) 
        end

        uiElemsBinder.tingRoot:SetActive(true)

        --排序听牌列表
        local sortMap = GameHelper.GetSortTable(1)
        table.sort(tingList,function (a,b)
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
        
        for i, v in ipairs(tingList) do
            local go = self:GetOrCreateTingGo(i)
            local ele = CommonHelper.GetUIElemBinder(go)

            if v.tingCard ~= 0 then
                UIHelper.ShowCardFlag(go,v.tingCard,self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id) 
            end
            table.insert(tingCards, v.tingCard)
        end
    end
end

function M:OnBalatroUsePropItem(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    local buildCards    = data.buildCards
    local baoCardList   = data.baoCardList
    local propItemList  = data.propItemList
    local CardGroupLeft = data.CardGroupLeft
    self.all_card_group_num = CardGroupLeft
    self.readyTriggerItem = nil
    self:RefreshSelectCards(buildCards)
    self.buildCmp:SetSkillItems(propItemList)
    Event.Brocast(InternalEvt.on_skillmahjong_baoupdate,baoCardList)
    self:RefreshBaoList(baoCardList)

    for k,card in pairs(self.handCards or {}) do
        local is_bao = self:CheckIsBaoCard(card:GetFlag())
        card:ShowBaoPaiLight(is_bao)
    end

    for k,card in pairs(self.select_cards or {}) do
        local is_bao = self:CheckIsBaoCard(card:GetFlag())
        card:ShowBaoPaiLight(is_bao)
    end
    self:SyncBaoPaiLight()
    self.left_in_card_num = data.inCardNum
    uiElemsBinder.allDrawCardNum.text = string.format("%s/%s",data.inCardNum,self.all_card_group_num)
    self.pkInfoCmp:UpdateMyDrawNum(data.inCardNum)
end

function M:RefreshBaoList(baoCardList)

    --刷新宝牌
    for k,card in pairs(self.baoCards or {}) do
        local flag = baoCardList[k]
        if flag then
            card:ShowFlag(true,flag)
        else
            card:ShowFlag(false)
        end
    end
end

function M:OnBalatroRoomSell(data,req_data)
    local propItemList = data.propItemList
    self.buildCmp:SetSkillItems(propItemList)
end

function M:OnLoginBack()
    
    

end

--临时道具的使用
function M:OnSkillMahjongUseItem(type,net_id)
    local cardId = 0  --作用在某张牌上，这里暂时是0
    local item = self.buildCmp:GetItemByNetId(net_id)
    self.readyTriggerItem = item
    --是否是直接触发，还是有其他操作
    local is_direct_trigger = item:ReadyTrigger()
    if is_direct_trigger then
        item:Trigger()
        self.readyTriggerItem = nil
    end
end

function M:OnSkillMahjongItemReady(id)
    if self.readyTriggerItem then
        self.readyTriggerItem:Trigger(id)
        self.readyTriggerItem:ExitTrigger()
        self.readyTriggerItem = nil
    end
end

function M:OnSkillMahjongItemTrigger(netid,cardId)
    self.skillMahjongModel:balatroUsePropItem(self.room_id,netid,cardId)
end

function M:OnSkillMahjongShopItem(type,netid,id)
    self.skillMahjongModel:balatroRoomSell(self.room_id,netid,ItemCategory.Skill)
end

function M:OnSkillMahjongClickItem(item)
    if item == nil then
        return
    end
    local id = item.id
    local ctrl_type = item.ctrl_type
    if id == 6003 or id == 6004 or id == 7003 then
        ctrl_type = 6
    end
    local dValue = item:GetdValue()
    local coins = item:GetCoins()
    UIHelper.ShowView(UIViewDef.SkillMahjongItemInfo,item.type,item.data.id,item.id,ctrl_type,nil,dValue,coins)
end


function M:OnSelectHandBuildItem(idx,item)

    if self.readyTriggerItem then
        return
    end
    if idx == 1 then

        if self.select_hold_item then
            self.select_hold_item:SetSelect(false)
        end

        if item then
            item:SetSelect(true)
        end
        self.select_hold_item = item
        -- 交换
        if self.select_hand_item then
            self:TryReplace(self.select_hold_item,nil,self.select_hand_item)
            self.select_hand_item:SetSelect(false)
            self.select_hold_item:SetSelect(false)
            self.select_hand_item = nil
            self.select_hold_item = nil 
        end
    end

    if idx == 2 then
        if self.select_hand_item then
            self.select_hand_item:SetSelect(false)
        end
        if item then
            item:SetSelect(true)
        end
        self.select_hand_item = item
        if self.select_hold_item then
            self:TryReplace(self.select_hold_item,nil,self.select_hand_item)
            self.select_hand_item:SetSelect(false)
            self.select_hold_item:SetSelect(false)
            self.select_hand_item = nil
            self.select_hold_item = nil  
        end
    end

    if idx == 0 then
        if self.select_hand_item then
            self.select_hand_item:SetSelect(false)
        end
        if self.select_hold_item then
            self.select_hold_item:SetSelect(false)
        end
        self.select_hand_item = nil
        self.select_hold_item = nil
    end
end
--界面销毁
function M:OnDestroy()
    self.pkInfoCmp:Destroy()
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.gameNameTxt.text = i18NStr.act_4anniv_game_name
    uiElemsBinder.refreshText.text = i18NStr.act_4anniv_game_btn_017
    uiElemsBinder.doneText.text = i18NStr.Seventeen_Steps_Hand_Select_Finish
    uiElemsBinder.titleText.text = i18NStr.Seventeen_Steps_Hand_Select
    uiElemsBinder.detailTxt.text = i18NStr.Seventeen_Steps_Detail
    uiElemsBinder.tingText.text = i18NStr.t_tenpai
    
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    self.pkInfoCmp:UpdateLanguage()
end

return M
