--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/9/23 17:27:18
    Comment: ...
]]
local CoroutineTable     = require "Common.CoroutineTable"
local TimerTable         = require "Common/TimerTable"
local UIViewBase         = require "Modules/UIView/UIViewBase"
local SkillMahjongPlayer = require "UIView/MiniGame/SkillMahjong/SkillMahjongPlayer"
local SkillMahjongBuild  = require "UIView/MiniGame/SkillMahjong/SkillMahjongBuild"
local SkillMahjongTable  = require "UIView/MiniGame/SkillMahjong/SkillMahjongTable"
local BaoCard            = require "UIView/MiniGame/SkillMahjong/BaoCard"
local PkInfoCmp          = require "UIView/MiniGame/SkillMahjong/PkInfoCmp"
local M                  = class(UIViewBase)

local BalatroRoomEventType = {
    GameAction  = 1, -- 玩家行动
    GangBao 	= 2, -- 杠宝牌信息
    Settle 		= 3, -- 玩家胡牌结算
}

local BalatroRoomActionType = {
    Check  		= 1,  --模切
    InCard  	= 2,  --摸牌
    OutCard 	= 3,  --出牌
    AnGang  	= 4,  --暗杠
    ZiMo 		= 5,  --自摸
    ChiHu 		= 6,  --吃糊
}

local cache_vec2 = Vector2.New(0, 0)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,0)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.my_user_id           = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.image_user_id        = 0 --对手id
    self.bagPackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.playerComps          = {}
    self.buildComps           = {}
    self.mahjongTable         = nil
    self.cache_msg_data       = {}
    self.cardGos              = uiElemsBinder.cards
    self.card_bg_id           = 0
    self.card_face_id         = 0
    self.game_start_data      = nil
    self.baoCards             = {}
    self.pkInfoCmp            = nil
    self.room_id              = nil
    self.display_cor          = nil
    self.cur_action_data      = nil
    self.tile_texture_heap    = nil
    self.tile_texture_normal  = nil
    self.tile_texture_shadow  = nil
    self.step_time            = 1
    self.is_reconnect         = false --是否重连
    self.is_exit_game         = false
    self.card_group_left      = 0   
    self.disable_edit         = false
    self.set_auto_hu          = false
    self.is_pause             = false
    self.speed                = self.skillMahjongModel:GetCacheSpeed()
    --Players
    for k,go in pairs(uiElemsBinder.players or {}) do    
        self.playerComps[k] = SkillMahjongPlayer.new(go,self.uiResLoaderCmptCache,self)
    end
    --构造s
    for k,go in pairs(uiElemsBinder.builds or {}) do
        self.buildComps[k] = SkillMahjongBuild.new(go,self.uiResLoaderCmptCache,self)
        if k == 2 then
            self.buildComps[k]:SetIsMe(false)
        end
    end

    --宝牌
    for k,go in pairs(uiElemsBinder.cards or {}) do
        local baoCard = BaoCard.new(go,self.uiResLoaderCmptCache,self)
        baoCard:ShowFlag(false)
        table.insert(self.baoCards,baoCard)
    end

    --pk信息
    self.pkInfoCmp = PkInfoCmp.new(uiElemsBinder.playerInfoNode,self.uiResLoaderCmptCache,self)
end

function M:OnShow(is_reconnect)
    self.is_reconnect = is_reconnect
    self.room_id = self.skillMahjongModel:GetRoomId()
    self.game_start_data = self.skillMahjongModel:GetGameStartData()
    LoadingSceneHelper.LoadScene(SceneType.SkillMahjong)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.exitBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.settingBtn, self.OnClickSet)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRule)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg1, self.OnClickCurrencyBg,1)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg2, self.OnClickCurrencyBg,2)
    UITools.AddSelfClickHandle(self, uiElemsBinder.packBtn, self.OnClickPack)
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    Event.AddSelfListener(self, InternalEvt.on_skillmahjong_baoupdate, self.OnSkillMahjongBaoupdate)
    Event.AddSelfListener(self, InternalEvt.on_skillmahjong_skill_build_done,self.OnSkillMahjongSkillBuildDone)
    Event.AddSelfListener(self, InternalEvt.on_skillmahjong_result_close,self.OnSkillMahjongResultClose)
    Event.AddSelfListener(self, InternalEvt.on_skillmahjong_item_sort,self.OnSkillMahjongItemSort)
    Event.AddSelfListener(self, InternalEvt.skill_mahjong_set_speed,self.OnSkillMahjongSetSpeed)
    Event.AddSelfListener(self, InternalEvt.on_skill_mahjong_exit_login,self.OnSkillMahjongExitLogin)
    Event.AddSelfListener(self, InternalEvt.skill_mahjong_game_ctrl,self.OnSkillMahjongGameCtrl)
    Event.AddSelfListener(self,InternalEvt.skill_mahjong_req_time_out,self.OnSkillMahjongReqTimeOut) 
    Event.AddSelfListener(self, InternalEvt.ON_CHANGE_TILE_WG, self.OnChangeTileWG)
    Event.AddSelfListener(self, NetEvt.balatroRoomSortSkill,self.OnBalatroRoomSortSkill)
    Event.AddSelfListener(self, NetEvt.balatroBuildCards,self.OnBalatroBuildCards)
    Event.AddSelfListener(self, NetEvt.balatroRoomNext,self.OnBalatroRoomNext)
    Event.AddSelfListener(self, NetEvt.balatroRoomDoAction, self.OnBalatroRoomDoAction)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    
    if self.is_exit_game then
        self.mahjongTable:Release()
        GameModules.ProceMgr:ChangeProce(EProceStateType.Hall,nil, nil, nil,function()
            UIHelper.ShowView(UIViewDef.Anniversary4Main)
            UIHelper.ShowView(UIViewDef.SkillMahjongGameEnter)
        end)
    end
    SoundManager.StopBgMusic()
    if self.display_cor ~= nil then
        coroutine.stop(self.display_cor)
        self.display_cor = nil
    end
end


function M:OnResolutionChange()
    local is_match_with, screenRatio = DeviceManager.IsMatchWithWith()
    if  is_match_with then
        local pad_adapter_list = self.uiElemsBinder.pad_adapter_list 
        if pad_adapter_list ~= nil then
            for _, rect_trans in ipairs(pad_adapter_list) do
                local pos = rect_trans.anchoredPosition
                local height = screenRatio.y * 80
                rect_trans.anchoredPosition = cache_vec2:Set(pos.x, pos.y + height + 20)
            end
        end
    end
end


function M:OnClickClose()
    self.is_pause = true
    UIHelper.ShowView(UIViewDef.SkillMahjongPause,true)
end

function M:OnClickSet()
    UIHelper.ShowView(UIViewDef.GameSet, nil, nil, nil, EnumDefine.SettingFromType.Hall)
end

function M:OnClickRule()
    UIHelper.ShowView(UIViewDef.GameHelp,EnumDefine.HelpFromType.Room,false,true)
end

function M:OnClickCurrencyBg(go,idx)

    if idx == 2 then
        local pos = go.transform.position
        pos.y = pos.y - 0.05
        UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.act_4anniv_game_propst_001, pos)
    end
end

function M:OnClickPack()
    UIHelper.ShowView(UIViewDef.SkillMahjongPack,true)
end


function M:OnInnerEvtLevelLoaded(sceneName)

    if sceneName ~= "SkillMahjong" then
        return
    end


    self:InitMaterial()
    local uiElemsBinder   = self.uiElemsBinder
    local inbuilding      = false
    local imagePlayerData = self.game_start_data.imagePlayer
    local myPlayerData    = self.game_start_data.player
    local baoCardList     = self.game_start_data.baoCardList
    self.image_user_id    = imagePlayerData.userId
    self.card_group_left = myPlayerData.CardGroupLeft
    uiElemsBinder.allDrawCardNum.text = string.format("%s/%s",myPlayerData.InCardNum,self.card_group_left)
    GameModules.UIMgr:CloseAllBut(UIViewDef.SkillMahjongRoom.viewName)
    UIHelper.ShowView(UIViewDef.SkillMahjongOper)
    self:PlayBGM()
    if #self.game_start_data.buildCards > 0 then
        UIHelper.ShowView(UIViewDef.SkillMahjongHandBuild)
        inbuilding = true
    end
    UIHelper.ShowView(UIViewDef.SkillMahjongAnim)

    if inbuilding then
        --还在构筑环节
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,0)
    else
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,1)
    end
    
    --UI部分的显示
    self:OnResolutionChange()
    self.playerComps[1]:SetDisplay(myPlayerData)
    self.playerComps[2]:SetDisplay(imagePlayerData)
    self.mahjongTable = SkillMahjongTable.new(self.uiResLoaderCmptCache,self)
    self.mahjongTable:Init()
    self.skillMahjongModel:SetGameTable(self.mahjongTable)

    --刷新宝牌
    for k,card in pairs(self.baoCards or {}) do
        local flag = baoCardList[k]
        if flag then
            card:ShowFlag(true,flag)
        else
            card:ShowFlag(false)
        end
    end

    --货币显示
    local cur_hp = myPlayerData.hp or 0
    local max_hp = myPlayerData.maxHp or 1
    local coins  = myPlayerData.coins or 0
    uiElemsBinder.currencyNum1.text = string.format("%s/%s",cur_hp,max_hp)
    uiElemsBinder.currencyNum2.text = coins

    -----------------------------------------------------------------------    
    --刷新玩家的技能
    self.buildComps[1]:SetSkillItems(myPlayerData.skillList)
    self.buildComps[2]:SetSkillItems(imagePlayerData.skillList)
    self.buildComps[2]:SetCanEdit(false)

    local player_datas = {myPlayerData,imagePlayerData}
    
    for k,player_data in pairs(player_datas or {}) do
        --设置分数
        self.mahjongTable:UpdateScoreByUserId(player_data.userId,player_data.point)
        --设置pk信息
        self.pkInfoCmp:UpdateScoreByUserId(player_data.userId,player_data.point)
        self.pkInfoCmp:InitLeftDrawNumByUserId(player_data.userId,player_data.InCardNum)
        local player = self.mahjongTable:GetPlayerByUserId(player_data.userId)
        player:SetIsLizhi(player_data.isLiZhi)
        player:SetTingList(player_data.tingList)

        --处理铳牌信息
        local chong_list = {}
        for _,pos in pairs(player_data.chongCardPos or {}) do
            chong_list[pos + 1] = true
        end

        --还原牌河
        for k,item in pairs(player_data.paiHe or {}) do
            local card = self.mahjongTable:DealFromHeap()
            card:ChangeFlag(item.card)
            card:SetPoint(item.point)
            card:SetId(item.id)
            card:SetCurBindEffect(item.effect)
            --设置铳牌显示
            if chong_list[k] then
                card:SetBleedChongDisplay(true)    
            end
            local is_li_zhi_tag = k == (player_data.liZhiPos + 1)
            player:MoveToDiscard(card, is_li_zhi_tag)
        end

        self.pkInfoCmp:SetTopLimit(imagePlayerData.pointLimit)

        --还原手牌
        if self.is_reconnect and inbuilding == false then
            if player.isLook then
                for k,item in pairs(player_data.handCards or {}) do
                    local card = self.mahjongTable:DealFromHeap()
                    card:ChangeFlag(item.card)
                    card:SetPoint(item.point)
                    card:SetId(item.id)
                    card:SetCurBindEffect(item.effect)
                    player:Deal(card)
                end
            else
                for i = 1,player_data.handCardNum do
                    local card = self.mahjongTable:DealFromHeap()
                    card:ChangeFlag(0)
                    player:Deal(card)
                end
            end
        end

        --还原自摸牌
        for k,item in ipairs(player_data.ziMoCards or {}) do
            local card = self.mahjongTable:DealFromHeap()
            card:ChangeFlag(item.card)
            card:SetId(item.id)
            card:SetCurBindEffect(item.effect)
            card:SetPoint(item.point)
            player:MoveToZimoNode(card)
        end

        --还原附露
        for k,item in ipairs(player_data.folou or {}) do
            if item.actionType == BalatroRoomActionType.AnGang then
                local removeList = {}
                for k, info in ipairs(item.groupCards) do
                    local g_card = self.mahjongTable:DealFromHeap()
                    g_card:ChangeFlag(info.card)
                    g_card:SetId(info.id)
                    g_card:SetCurBindEffect(info.effect)
                    g_card:SetPoint(info.point)
                    table.insert(removeList, g_card)
                end
                local card = self.mahjongTable:DealFromHeap()
                card:ChangeFlag(item.card.card)
                card:SetId(item.id)
                card:SetCurBindEffect(item.effect)
                card:SetPoint(item.point)
                table.insert(removeList, card)
                player:MoveToPublic(removeList, EMjActionType.ActionAnGang)
            end
        end

      

        if self.is_reconnect then
            local bao_list = self.skillMahjongModel:GetBaoList()
            player:RefreshBaoPaiLight(bao_list)
        end
    end

    if self.is_reconnect then
        local has_any_action = #myPlayerData.ziMoCards > 0 or #myPlayerData.folou > 0
        if myPlayerData.isLiZhi or has_any_action then 
            self.disable_edit = true
            Event.Brocast(InternalEvt.on_show_tidy_item_tip,false)
            self.buildComps[1]:SetCanEdit(false)
        else
            Event.Brocast(InternalEvt.on_show_tidy_item_tip,true)
            self.buildComps[1]:SetCanEdit(true)
        end
    end

    if self.is_reconnect and inbuilding == false then
        local currentAction = self.game_start_data.currentAction
        local any_action = self:HasAnyAction(currentAction)
        if any_action == false then
            --没有任何行动
            Event.Brocast(InternalEvt.on_skillmahjong_oper,false)
            self.skillMahjongModel:balatroRoomNext(self.room_id)  
        else
            local card_data = currentAction.card
            local flag = card_data.card
            if flag ~= 0 and currentAction.isChiHu == false then
                local player = self.mahjongTable:GetPlayerByUserId(self.game_start_data.userId)
                local card = self.mahjongTable:DealFromHeap()
                card:ChangeFlag(flag)
                card:SetCurBindEffect(card_data.effect)
                card:SetPoint(card_data.point)
                card:SetId(card_data.id)
                player:Draw(card)
            end
            Event.Brocast(InternalEvt.on_skillmahjong_oper,true,currentAction)
        end
    end
end

function M:PlayBGM()
    GameHelper.PlayDefaultRankBGM()
end

function M:InitMaterial()

    local card_bg_id = self.bagPackModel:GetEquipID(EnumDefine.ItemType.CardBack)    
    self.tile_texture_heap = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_heap_" .. card_bg_id)
    self.tile_texture_normal = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_normal_" .. card_bg_id)
    self.tile_texture_shadow = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_shadow_" .. card_bg_id)

    local card_face_name = "MjTile"
    local card_face_id = self.bagPackModel:GetEquipID(EnumDefine.ItemType.CardFace)  
    if card_face_id == nil or card_face_id == 0 or card_face_id == 26002 then
        card_face_id = 26001
    end
    local item_config = Configuration.item_config[card_face_id]
    if item_config then
        card_face_name = item_config.res_name
    end
    GameParam.MjTileResName = card_face_name

    local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, "DeskMatConfig")
    local desk_mat_config = FunctionUtil.newObject(prefab)
    local change_tex_comp = desk_mat_config:GetComponent("MatChangeTexComp")
    --1为桌子
    if self.desk_texture ~= nil then
        change_tex_comp:ChangeTex(0, self.desk_texture)
    end
    --其他麻将子
    change_tex_comp:ChangeTex(1, self.tile_texture_heap)
    change_tex_comp:ChangeTex(2, self.tile_texture_heap)

    change_tex_comp:ChangeTex(3, self.tile_texture_normal)
    change_tex_comp:ChangeTex(4, self.tile_texture_normal)

    change_tex_comp:ChangeTex(5, self.tile_texture_shadow)
    change_tex_comp:ChangeTex(6, self.tile_texture_shadow)
    change_tex_comp:ChangeTex(7, self.tile_texture_normal)
end

--刷新宝牌
function M:OnSkillMahjongBaoupdate(baoList)
    for k,card in pairs(self.baoCards or {}) do
        local flag = baoList[k]
        if flag then
            card:ShowFlag(true,flag)
        else
            card:ShowFlag(false)
        end
    end
end

function M:UpdateBaoPai(idx,flag)
    local uiElemsBinder = self.uiElemsBinder
    local cardGo = self.cardGos[idx]
    UIHelper.ShowCardFlag(cardGo,flag,self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
end

function M:OnSkillMahjongSkillBuildDone() 

end

function M:OnSkillMahjongResultClose()
    if self.cur_action_data == nil then
        return
    end

    if self.cache_msg_data then 
        if #self.cache_msg_data.eventList >= 0 then
            if self.display_cor ~= nil then
                coroutine.stop(self.display_cor)
                self.display_cor = nil
            end
            local data = self.cache_msg_data
            self.cur_action_data = data
            self.display_cor = coroutine.start(self.PlayEventsCor, self,data,false)
            return
        end
    end

    if self.cur_action_data.isEnd then
        UIHelper.ShowView(UIViewDef.SkillMahjongSettlement,self.cur_action_data.endData)
    else
        self.skillMahjongModel:balatroRoomNext(self.room_id)
    end

    self.buildComps[1]:ShakeDone()
    self.buildComps[2]:ShakeDone()

end

function M:OnSkillMahjongItemSort()
    local skill_ids = self.buildComps[1]:GetBuildItemsNetIds()
    self.skillMahjongModel:balatroRoomSortSkill(self.room_id,skill_ids)
end

function M:OnSkillMahjongSetSpeed(speed)
    self.speed = speed
end

function M:OnSkillMahjongExitLogin()

    if self.display_cor ~= nil then
        coroutine.stop(self.display_cor)
        self.display_cor = nil
    end
    self.mahjongTable:Release()
end

function M:OnSkillMahjongGameCtrl(ctrl_type)
    
    if ctrl_type == 1 then
        --暂时离开游戏
        self.is_exit_game = true
        self:Close()
    end

    if ctrl_type == 3 then
        self.is_pause = false
        local has_any_action = false
        local oprView = UIHelper.FindView(UIViewDef.SkillMahjongOper)
        if oprView then
            has_any_action = oprView:CheckHasAnyActionActive()
        end
    
        if not has_any_action then
            self:OnSkillMahjongResultClose()
        end
    end
end

function M:OnSkillMahjongReqTimeOut(req_name,req_data)
    
    if req_name == "roomNext" then
        self.skillMahjongModel:balatroRoomNext(req_data.roomId)
    end
end

function M:OnChangeTileWG()
    
    local is_show_wg = GameParam.ShowMjTileWG
    for k,card in pairs(self.baoCards or {}) do
        card:SetWgActive(is_show_wg)    
    end
    self.mahjongTable:UpdateWg()
end


function M:OnBalatroRoomSortSkill(data,req_data)
    --重新刷新数据
    self.buildComps[1]:SetSkillItems(data)
    local player = self.mahjongTable:GetPlayer(1)
    if player:GetIsLizhi() then
        self.buildComps[1]:SetCanEdit(false)
        Event.Brocast(InternalEvt.on_show_tidy_item_tip,false)
    end
end

function M:OnBalatroBuildCards(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    if req_data and req_data.isConfirm then
        self.game_start_data = self.skillMahjongModel:GetGameStartData()
        local myPlayerData = self.game_start_data.player
        local imagePlayerData = self.game_start_data.imagePlayer
        --构筑提示
        if myPlayerData.isLiZhi then 
            Event.Brocast(InternalEvt.on_show_tidy_item_tip,false)
        else
            Event.Brocast(InternalEvt.on_show_tidy_item_tip,true)
        end

        local player_datas = {myPlayerData,imagePlayerData}
        for k,player_data in pairs(player_datas or {}) do
            --设置pk信息
            self.pkInfoCmp:UpdateScoreByUserId(player_data.userId,player_data.point)
            self.pkInfoCmp:InitLeftDrawNumByUserId(player_data.userId,player_data.InCardNum)
            if player_data.userId == self.my_user_id then
                self.card_group_left = player_data.CardGroupLeft    
                uiElemsBinder.allDrawCardNum.text = string.format("%s/%s",player_data.InCardNum,self.card_group_left)
            end
        end

        --触发的道具
        for k,v in pairs(data.triggerSkills or {}) do
            local skillItem = self.buildComps[1]:GetSkillItemByNetId(v.id)
            if skillItem then
                skillItem:Shake(self.speed)
            end
        end
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,1)
    end
end

--刷新数据
function M:RefreshPlayerUpdateInfo(playerUpdateInfo,imageUpdateInfo)
    local uiElemsBinder = self.uiElemsBinder
    if playerUpdateInfo then
        local InCardNum = playerUpdateInfo.InCardNum
        local CardGroupLeft = playerUpdateInfo.CardGroupLeft
        local skillList = playerUpdateInfo.skillList
        local coins = playerUpdateInfo.coins
        self.card_group_left = CardGroupLeft
        self.pkInfoCmp:InitLeftDrawNumByUserId(self.my_user_id,InCardNum)
        self.buildComps[1]:SetSkillItems(skillList)
        uiElemsBinder.allDrawCardNum.text = string.format("%s/%s",InCardNum,self.card_group_left)
        uiElemsBinder.currencyNum2.text = coins
    end

    --更新对手信息
    if imageUpdateInfo then
        local InCardNum = imageUpdateInfo.InCardNum
        local skillList = imageUpdateInfo.skillList
        self.pkInfoCmp:InitLeftDrawNumByUserId(self.image_user_id,InCardNum)
        self.buildComps[2]:SetSkillItems(skillList)
    end
end

function M:OnBalatroRoomNext(data,req_data)
    if self.display_cor ~= nil then
        coroutine.stop(self.display_cor)
        self.display_cor = nil
    end
    self.cur_action_data = data
    self.display_cor = coroutine.start(self.PlayEventsCor, self, data,false)
end

function M:PlayEventsCor(data,action_req)

    local eventList           = data.eventList
    local currentAction       = data.currentAction
    local has_single_end      = false
    local end_to_next         = false
    self.cache_msg_data = nil

    for k,event_data in ipairs(eventList or {}) do

        if event_data.eventType == BalatroRoomEventType.Settle then
            has_single_end = true

            local buildComp = self.buildComps[2]
            if event_data.actionUid == self.my_user_id then
                buildComp = self.buildComps[1]
            end

            self.mahjongTable:UpdateScoreByUserId(event_data.actionUid,event_data.settleInfo.userPoint)
            self.pkInfoCmp:UpdateScoreByUserId(event_data.actionUid,event_data.settleInfo.userPoint,true,0.5 / self.speed)
            self.cache_msg_data = TableUtil.CloneTable(data)
            local less_list = {}
            for _ = k + 1,#eventList do
                table.insert(less_list,eventList[_])
            end
            self.cache_msg_data.eventList = less_list

            UIHelper.ShowView(UIViewDef.SkillMahjongResult,event_data,self.speed)
            for _,info in pairs(event_data.triggerSkillList or {}) do
                local skillItem = buildComp:GetSkillItemByNetId(info.id)
                if skillItem then
                    skillItem:Shake(self.speed)
                    coroutine.wait(0.5 * (1 / self.speed))
                end
            end

            return
        elseif event_data.eventType == BalatroRoomEventType.GameAction then
            self.mahjongTable:DoAction(event_data,function (user_id)
                local left_draw_card = self.pkInfoCmp:PlayerDrawCard(user_id)
                if user_id == self.my_user_id then
                    self.card_group_left = self.card_group_left - 1
                    self.uiElemsBinder.allDrawCardNum.text = string.format("%s/%s",left_draw_card,self.card_group_left)
                end
            end)
        elseif event_data.eventType == BalatroRoomEventType.GangBao then
            --杠宝牌信息
            local baocards = self.skillMahjongModel:GetOriginBaoList()
            --刷新宝牌
            for k,card in pairs(self.baoCards or {}) do
                local flag = baocards[k]
                if flag then
                    card:ShowFlag(true,flag)
                else
                    card:ShowFlag(false)
                end
            end
            --刷新宝牌
            self.mahjongTable:OnSkillTableItemTrigger()
        end

        if self.is_pause then
            self.cache_msg_data = TableUtil.CloneTable(data)
            local less_list = {}
            for _ = k + 1,#eventList do
                table.insert(less_list,eventList[_])
            end
            self.cache_msg_data.eventList = less_list
            return
        end

        coroutine.wait(self.step_time * (1 / self.speed))
    end

    self:RefreshPlayerUpdateInfo(data.playerUpdateInfo,data.imageUpdateInfo)

    if data.isEnd then
        if has_single_end == false then
            --没有进入到单局结算但是结束了
            UIHelper.ShowView(UIViewDef.SkillMahjongSettlement,data.endData)
        end
        has_single_end = true
    end

    Event.Brocast(InternalEvt.on_skillmahjong_oper,true,currentAction)

    local has_any_action = self:HasAnyAction(currentAction)
    if has_any_action == false then
        --没有任何操作了
        Event.Brocast(InternalEvt.on_skillmahjong_oper,false)
        --是否有结算？
        if not has_single_end then
            self.skillMahjongModel:balatroRoomNext(self.room_id)  
        end
    end    
end

function M:OnBalatroRoomDoAction(data,req_data)
    Event.Brocast(InternalEvt.on_skillmahjong_oper,false)
    if self.display_cor ~= nil then
        coroutine.stop(self.display_cor)
        self.display_cor = nil
    end

    if self.disable_edit == false then
        self.buildComps[1]:SetCanEdit(false)
        Event.Brocast(InternalEvt.on_show_tidy_item_tip,false)
        self.disable_edit = true
    end

    --自摸 或者 吃糊
    if req_data.action == BalatroRoomActionType.ZiMo or  req_data.action ==  BalatroRoomActionType.ChiHu then
        if self.set_auto_hu == false then
            if not self.is_reconnect  then
                Event.Brocast(InternalEvt.skill_mahjong_auto_hu,true)
                self.set_auto_hu = true
            end
        end
    end
    --
    local player = self.mahjongTable:GetPlayerByUserId(self.my_user_id)
    player:SetTingList(data.tingList)

    self.cur_action_data = data
    self.display_cor = coroutine.start(self.PlayEventsCor, self, data,true)
   
end

function M:HasAnyAction(currentAction)
    local has_any_action = false
    if currentAction.isChiHu then
        has_any_action = true
    end
    if currentAction.isZiMo then
        has_any_action = true
    end

    if currentAction.isCanLiZhi then
        has_any_action = true
    end

    if currentAction.isCanOutCard then
        has_any_action = true
    end
    return has_any_action
end

--界面销毁
function M:OnDestroy()
    for k,ins in pairs(self.playerComps or {}) do
        ins:Destroy()
    end
    for k,ins in pairs(self.buildComps or {}) do
        ins:Destroy()
    end
    self.pkInfoCmp:Destroy()
    self.playerComps  = nil
    self.buildComps   = nil
    self.pkInfoCmp    = nil
    self.mahjongTable = nil
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder, self.uiResLoaderCmptCache)
    uiElemsBinder.gameNameTxt.text = i18NStr.act_4anniv_game_name
    self.pkInfoCmp:UpdateLanguage()
    self.buildComps[1]:UpdateLanguage()
    self.buildComps[2]:UpdateLanguage()
end

return M
