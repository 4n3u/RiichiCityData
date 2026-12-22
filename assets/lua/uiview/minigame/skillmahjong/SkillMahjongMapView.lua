--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/9/23 17:27:18
    Comment: ...
]]

local TimerTable   = require "Common/TimerTable"
local UIViewBase   = require "Modules/UIView/UIViewBase"
local TaskCmp      = require "UIView/MiniGame/SkillMahjong/TaskCmp"
local TimeProgress = require "UIView/MiniGame/SkillMahjong/TimeProgress"
local EquipCmp     = require "UIView/MiniGame/SkillMahjong/EquipCmp"
local TemporaryCmp = require "UIView/MiniGame/SkillMahjong/TemporaryCmp"
local MapCmp       = require "UIView/MiniGame/SkillMahjong/MapCmp"
local PlayerCmp    = require "UIView/MiniGame/SkillMahjong/PlayerCmp"
local Tile         = require "UIView/MiniGame/SkillMahjong/Tile"
local PathFinder   = require "UIView/MiniGame/SkillMahjong/PathFinder"
local LinePath     = require "UIView/MiniGame/SkillMahjong/LinePath"
local CameraCmp    = require "UIView/MiniGame/SkillMahjong/CameraCmp"

local WaitTime = 0.4
local EventStatus  = {
    Todo 	    = 0, -- 未进行
    Doing 	    = 1, -- 进行中
    Finish    	= 2, -- 已完成
}

local GameSound = {
        DangerComing = "sound_danger",
        EventTriger  = "sound_event",
        GameWin      = "sound_win",
        GameLost     = "sound_lose",
        GameMove     = "sound_move",
        GamePay      = "sound_spendmoney",
}

local BoxEventIds = {

    [14] = true,
    [15] = true,
    [16] = true,
    [17] = true
}

    
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,0)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.taskCmp              = TaskCmp.new(uiElemsBinder.taskNode,self.uiResLoaderCmptCache,self)
    self.equipCmp             = EquipCmp.new(uiElemsBinder.skillLayoutLeftGo,self.uiResLoaderCmptCache,self)
    self.temporaryCmp         = TemporaryCmp.new(uiElemsBinder.skillLayoutRightGo,self.uiResLoaderCmptCache,self)
    self.timeProgress         = TimeProgress.new(uiElemsBinder.timeBarNode,self.uiResLoaderCmptCache,self)
    self.pathFinder           = PathFinder.new()
    self.is_pc                = not csharp.Application.isMobilePlatform
    self.mapCamera            = nil
    self.player               = nil
    self.sceneBinder          = nil
    self.linePath             = nil
    self.cameraCmp            = nil
    self.tile_list            = {}
    self.load_scene_done      = false
    self.back_move_data       = nil
    self.is_keep_game         = false
    self.req_moveing          = false
    self.cache_tiles          = {}
    self.boss_go              = nil
    self.merchant_go          = nil
    self.wait_select_gird     = false
    self.wait_user_skill_id   = nil
    self.wait_select_tiles    = {}
    self.cur_trigger_event_id = nil
    self.timerTable           = nil
    self.tileContainer        = nil
    self.select_target_tile   = nil
    self.reload_map_id        = nil
    self.pass_gate_id         = nil
    self.war_back_event_data  = nil
    self.is_login_back        = false
    self.time_out_times       = 0
    self.del_out_times        = 0
    self.delay_timer          = nil
    self.move_error_times     = 0
    self.send_level_log       = false
    self.task_list_data       = {
        {id = 1,title = i18NStr.act_4anniv_game_quest_name_1,desc = i18NStr.act_4anniv_game_quest_description_1}
    }
end

function M:OnShow(is_keep_game)

    self.timerTable = TimerTable.new()
    self.is_keep_game = is_keep_game
    if self.is_keep_game then
        self.skillMahjongModel:balatroGetGame()
    else
        LoadingSceneHelper.LoadScene(SceneType.SkillMahjongMap)
    end
    self.taskCmp:SetData(self.task_list_data)
end


--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.packBtn, self.OnClickPack)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg1, self.OnClickCurrencyBg1)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg2, self.OnClickCurrencyBg2)
    UITools.AddSelfClickHandle(self, uiElemsBinder.triggerMask, self.OnClickTriggerMask)
    
    Event.AddSelfListener(self, NetEvt.balatroGameMoveOn,self.OnBalatroGameMoveOn)
    Event.AddSelfListener(self, NetEvt.balatroGameHandleEventItem,self.OnBalatroGameHandleEventItem)    
    Event.AddSelfListener(self, NetEvt.balatroGetRoomInfo, self.OnBalatroGetRoomInfo)
    Event.AddSelfListener(self, NetEvt.balatroGameSell,self.OnBalatroGameSell) 
    Event.AddSelfListener(self, NetEvt.balatroGameShopBuy,self.OnBalatroGameShopBuy)
    Event.AddSelfListener(self, NetEvt.balatroGameShopRefresh,self.OnBalatroGameShopRefresh)
    Event.AddSelfListener(self, NetEvt.balatroGameHandleRoomAward, self.OnBalatroGameHandleRoomAward)
    Event.AddSelfListener(self, NetEvt.balatroGameEventChoice, self.OnBalatroGameEventChoice)
    Event.AddSelfListener(self, NetEvt.balatroGetGame, self.OnBalatroGetGame)
    Event.AddSelfListener(self, NetEvt.balatroDelGame,self.OnBalatroDelGame)
    Event.AddSelfListener(self, NetEvt.balatroGameUsePropItem,self.OnBalatroGameUsePropItem)
    Event.AddSelfListener(self, NetEvt.balatroGameLeaveShop,self.OnBalatroGameLeaveShop)   
    Event.AddSelfListener(self,NetEvt.NET_CMD_LOGIN_BACK, self.OnLoginBack)
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    Event.AddSelfListener(self, InternalEvt.skill_mahjong_game_ctrl, self.OnSkillMahjongGameCtrl)
    Event.AddSelfListener(self, InternalEvt.skill_mahjong_enter_next_level, self.OnSkillMahjongEnterNextLevel)
    Event.AddSelfListener(self, InternalEvt.skill_mahjong_move_fail, self.OnSkillMahjongMoveFail)
    Event.AddSelfListener(self, InternalEvt.on_skillmahjong_shop_item,self.OnSkillMahjongShopItem)
    Event.AddSelfListener(self, InternalEvt.on_skillmahjong_use_item,self.OnSkillMahjongUseItem)
    Event.AddSelfListener(self, InternalEvt.skill_mahjong_war_back_trigger,self.OnSkillMahjongWarBackTrigger)
    Event.AddSelfListener(self, InternalEvt.skill_mahjong_task_trigger,self.OnSkillMahjongTaskTrigger)
    Event.AddSelfListener(self, InternalEvt.skill_mahjong_gate_preview_done,self.OnSkillMahjongGatePreviewDone)
    Event.AddSelfListener(self, InternalEvt.skill_mahjong_win_panel_close,self.OnSkillMahjongWinPanelClose)
    Event.AddSelfListener(self,InternalEvt.skill_mahjong_req_time_out,self.OnSkillMahjongReqTimeOut) 
    Event.AddSelfListener(self,InternalEvt.skill_mahjong_net_error,self.OnSkillMahjongNetError) 
    
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnLoginBack()
    --重登回来
    self.is_login_back = true
    UIHelper.HideView(UIViewDef.SkillMahjongShop)
    UIHelper.HideView(UIViewDef.SkillMahjongPack)
    UIHelper.HideView(UIViewDef.SkillMahjongSelectGoods)
    UIHelper.HideView(UIViewDef.SkillMahjongGameReward)
    UIHelper.HideView(UIViewDef.SkillMahjongGetReward)
    UIHelper.HideView(UIViewDef.SkillMahjongEventTrigger)
    UIHelper.HideView(UIViewDef.SkillMahjongItemInfo)
    UIHelper.HideView(UIViewDef.SkillMahjongSearch)
    self.move_error_times = 0
    self.skillMahjongModel:balatroGetGame()
end

function M:OnInnerEvtLevelLoaded(sceneName)
    if sceneName ~= "SkillMahjongMap" then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,1)
    self:RefreshBaseInfo()
    self:RefreshSkillItems()
    self:RefreshTimeEvents()
    self.load_scene_done = true
    GameModules.UIMgr:CloseAllBut(UIViewDef.SkillMahjongMap.viewName)
    UIHelper.ShowView(UIViewDef.SkillMahjongTrail)
    self:PlayActBgm()
    local sceneGo = csharp.GameObject.Find("SkillMahjongBinder")
    if sceneGo then
        local sceneBinder = CommonHelper.GetUIElemBinder(sceneGo)
        self.sceneBinder = sceneBinder
        local root_data = self.skillMahjongModel:GetRootData()
        self.tileContainer = sceneBinder.tileContainer
        self.boss_go = sceneBinder.boss
        self.merchant_go  = sceneBinder.merchant
        --创建地图看看
        self:LoadMap()
        self.mapCamera = sceneBinder.mapCamera
        --相机
        self.cameraCmp = CameraCmp.new(self.mapCamera,self.uiResLoaderCmptCache,self)
        self.cameraCmp:SetSeeRect(uiElemsBinder.seeRect)
        self.cameraCmp:SetCloudGoTemp(sceneBinder.cloud)
        self.cameraCmp:SetTileGoTemp(sceneBinder.tileTemp)
        self.cameraCmp:SetBossGo(sceneBinder.boss)
        self.cameraCmp:SetMerchantGo(sceneBinder.merchant)
        self.cameraCmp:SetTileContainer(sceneBinder.tileContainer)
        self.cameraCmp:InitCloudAndTilePool()

        --初始化角色
        self.player = PlayerCmp.new(sceneBinder.player,self.uiResLoaderCmptCache,self)
        --初始化路径显示
        self.linePath = LinePath.new(sceneBinder.linePath,self)
        --出事角色所在位置
        self:InitPlayerPos()
        self:InitTileEvents()
        --添加Update
        UpdateBeat:Add(self.OnUpdate, self)
        --血量为0，主动退出
        if self.skillMahjongModel:GetHp() <= 0 then
           self:OnSkillMahjongGameCtrl(2)
            return
        end
    end
end

function M:PlayActBgm()
    local bg_name = "bgm_event_4th_2"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath("skillmahjong", bg_name, SoundType.back, true)
    end  
end


function M:GetOrCreateTile(idx)
    local tile = self.cache_tiles[idx]
    if tile == nil then
        tile = Tile.new(self)   
        self.cache_tiles[idx] = tile
    else
        tile:Reset()
    end
    return tile
end

function M:InitPlayerPos()
    --重新刷新player 
    local cur_map_id = self.skillMahjongModel:GetMapId()
    local root_data = self.skillMahjongModel:GetRootData()
    local cur_grid_id = root_data.currentNodeID
    local player_tiled = self.pathFinder:GetTileById(cur_grid_id)
    local start_pos = player_tiled:GetWorldPos()
    self.player:SetWorldPos(start_pos)
    if self.reload_map_id ~= cur_map_id then
        self.player:SetActive(false)
    else
        if self.linePath then
            self.linePath:SetActive(false)
        end
        if self.select_target_tile then
            self.select_target_tile:SetReadySelect(false)
            self.select_target_tile = nil
        end
    end
    self.player:SetOcpId(cur_grid_id)
    self.cameraCmp:SetFollowPlayer(self.player) 

    self.player:SetTileList(self.tile_list)
    self.cameraCmp:SetMapTiles(self.tile_list)
    self.skillMahjongModel:PushPassId(cur_grid_id)
    self.cameraCmp:SetPassGateId(self.pass_gate_id)

    --浏览传送门
    local ids = self.skillMahjongModel:GetPassIds()
    local count = 0
    for k,v in pairs(ids or {}) do
        count = count + 1
        if count >= 2 then
            break
        end
    end       

    if count >= 2 then
        self.cameraCmp:SetIsFollowPlayer(true)
    end

    if self.reload_map_id ~= cur_map_id then --新进包括更新
        self.timerTable:Append(function ()
            self.player:SetActive(true)
            self.tileContainer.gameObject:SetActive(true)
            if count <= 1 and UIHelper.IsViewShow(UIViewDef.SkillMahjongWin) == false then --防止播放结算，看不到
                --引导传送门
                self.cameraCmp:DoPreivewGate(true,2,true)
            else
                self.taskCmp:SetActive(true)
                self.cameraCmp:UpdatePlayerVisable(ids)
            end
        end,0.2,1)
    else
        self.timerTable:Append(function ()
            self.tileContainer.gameObject:SetActive(true)
            self.taskCmp:SetActive(true)
            self.cameraCmp:UpdatePlayerVisable(ids)
        end,0.1,1)
    end

    self.reload_map_id = cur_map_id
end


function M:LoadMap()

    self.tileContainer.gameObject:SetActive(false)
    local cur_map_id = self.skillMahjongModel:GetMapId()
    self.pass_gate_id = nil
    if self.cameraCmp then
        self.cameraCmp:ReleaseAllCloud()
        self.cameraCmp:ReleaseAllObject()
    end
    self.tile_list = {}
    local cfg_name = string.format("skill_map_%s",cur_map_id)
    local map_cfg = Configuration[cfg_name]

    for k,v in pairs(map_cfg.nodes or {}) do
        local tile = self:GetOrCreateTile(k) 
        tile:Init()
        tile:InitEvent()  
        tile:InitCfg(v)
        tile:SetSortingOrder(-v.coord.y)
        tile:SetCoverSortingOrder(-v.coord.y + 2)
        tile:SetMeshTxtSortingOrder(-v.coord.y + 3)
        if self.pass_gate_id == nil and v.eventId == 1 then
            self.pass_gate_id = v.id
        end
        table.insert(self.tile_list,tile)      
    end
    --初始化 寻路
    self.pathFinder:InitTiles(self.tile_list)
end

function M:InitTileEvents()
    --mapNodeData地图事件数据
    self.war_back_event_data = nil --战斗回来的事件处理
    local root_data = self.skillMahjongModel:GetRootData()
    --处理对局回来的奖励
    local show_war_reward = false
    local roomAward = root_data.roomAward
    if roomAward then
        local display_rewards = {}
        if roomAward.coins > 0 then
            local item = { coins = true,type = 3,count = roomAward.coins,icon = "center_item_1_lefttop_ziyuan_jinbi_icon",recived = roomAward.coinsReceive }
            table.insert(display_rewards,item)
        end

        if #roomAward.skillList > 0 then
            local list = {}
            for k,v in pairs(roomAward.skillList or {}) do
                local item = { type = 0,id = v.id,data = v,skill_id = v.skillId,dValue = v.dValue,coins = v.coins,sellCoins = v.sellCoins}
                table.insert(list,item)
            end
            local item = {  coins = false,type = 0,list = list,icon = "center_item_4_icon",recived = roomAward.skillReceive}
            table.insert(display_rewards,item)
        end

        if #roomAward.propItemList > 0 then
            local list = {}
            for k,v in pairs(roomAward.propItemList or {}) do
                local item = { type = 1,id = v.id,data = v,skill_id = v.itemId,dValue = v.dValue,coins = v.coins,sellCoins = v.sellCoins}
                table.insert(list,item)
            end
            local item = { coins = false,type = 1,list = list,icon = "center_item_3_xiaohaoicon",recived = roomAward.propItemReceive}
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
            show_war_reward = true
            UIHelper.ShowView(UIViewDef.SkillMahjongGetReward,display_rewards)
        end  
    end

    if root_data.mapNodeData then
        --同步事件状态
        for k,v in pairs(root_data.mapNodeData or {}) do
            local tile = self.pathFinder:GetTileById(v.id)
            tile:SetEventListData(v.events)
        end
    end     
    --当前需要处理的事件
    local currentEvent = root_data.currentEvent
    if currentEvent and currentEvent.eventId ~= 0 then
        --有未完成的事件，需要重新触发一次
        if currentEvent.status == EventStatus.Todo then
            self.cur_trigger_event_id = currentEvent.eventId
            if show_war_reward then
                self.war_back_event_data = currentEvent
            else
                if currentEvent.eventId == 3 then
                    --固定时间轴对局时间
                    UIHelper.ShowView(UIViewDef.SkillMahjongAttack,function ()
                        UIHelper.ShowView(UIViewDef.SkillMahjongEventTrigger,currentEvent.eventId,currentEvent.searchCostTime)
                    end)
                else
                    UIHelper.ShowView(UIViewDef.SkillMahjongEventTrigger,currentEvent.eventId,currentEvent.searchCostTime)
                end
            end

        elseif currentEvent.status == EventStatus.Doing then
            self.cur_trigger_event_id = currentEvent.eventId
            --??这里处理未完成
            local try_select_items = {}
            local max_select_count = currentEvent.pickNum
            for k,v in pairs(currentEvent.skillList or {}) do
                local item = { id = v.id ,type = 0, skill_id = v.skillId,dValue = v.dValue,coins = v.coins,sellCoins = v.sellCoins}
                table.insert(try_select_items,item)
            end

            for k,v in pairs(currentEvent.propItemList or {}) do
                local item = { id = v.id ,type = 1, skill_id = v.itemId,dValue = v.dValue,coins = v.coins,sellCoins = v.sellCoins}
                table.insert(try_select_items,item)
            end

            local is_open_action = false
            if #try_select_items > 0 then
                UIHelper.ShowView(UIViewDef.SkillMahjongSelectGoods,try_select_items,max_select_count)
                is_open_action = true
            end

            if is_open_action == false then
                --打开搜索                    
                local left_gift_num = currentEvent.leftGiftNum
                local currentGift = currentEvent.currentGift
                local currentGiftNum = currentEvent.currentGiftNum
                if left_gift_num > 0 then
                    UIHelper.ShowView(UIViewDef.SkillMahjongSearch,currentGift,left_gift_num,currentGiftNum)
                end
            end
        end
    end


    local shop_items = root_data.shopItems
    if shop_items and #shop_items > 0 then
       UIHelper.ShowView(UIViewDef.SkillMahjongShop) 
    end
end

function M:OnSkillMahjongEnterNextLevel()
    --重新请求地图数据
    self.send_level_log = true
    self.skillMahjongModel:balatroGetGame()
end

function M:OnSkillMahjongMoveFail(is_time_out,code_trigger)
    self.req_moveing = false
    if is_time_out then
        self.skillMahjongModel:balatroGetGame()
    end

    if code_trigger then
        self.move_error_times = self.move_error_times + 1
        if self.move_error_times >= 5 then
           self.skillMahjongModel:balatroGetGame()
           self.move_error_times = 0
        end
    end
end

function M:OnSkillMahjongShopItem(type,netid,itemId)

    --判断是否哪里卖
    if UIHelper.IsViewShow(UIViewDef.SkillMahjongSearch) then
        return
    end
    if UIHelper.IsViewShow(UIViewDef.SkillMahjongPack) then
        return
    end
    if UIHelper.IsViewShow(UIViewDef.SkillMahjongSelectGoods) then
        return
    end
    if UIHelper.IsViewShow(UIViewDef.SkillMahjongGameReward) then
        return
    end

    local saveId = self.skillMahjongModel:GetSaveId()
    self.skillMahjongModel:balatroGameSell(saveId,netid,type)
end

function M:OnSkillMahjongUseItem(type,net_id,id)

    --判断是否哪里能用
    if UIHelper.IsViewShow(UIViewDef.SkillMahjongSearch) then
        return
    end
    if UIHelper.IsViewShow(UIViewDef.SkillMahjongPack) then
        return
    end
    if UIHelper.IsViewShow(UIViewDef.SkillMahjongSelectGoods) then
        return
    end
    if UIHelper.IsViewShow(UIViewDef.SkillMahjongGameReward) then
        return
    end

    if not self.player:IsCanWalk() then
        return
    end

    if self.cameraCmp:GetIsInPreviewCor() then
        return
    end

    local uiElemsBinder = self.uiElemsBinder
    local saveId = self.skillMahjongModel:GetSaveId()
    if id == 7003 then
        self.wait_user_skill_id =  net_id
        uiElemsBinder.triggerMask:SetActive(true)
        self.wait_select_gird = true
        local ids = self.player:GetCanJumpTiles()     
        for k,id in pairs(ids or {}) do
            local tile = self.pathFinder:GetTileById(id)
            if tile:GetWalkAble() then
                tile:SetCanJump(true)
                table.insert(self.wait_select_tiles,tile)
            end
        end
        self.linePath:SetActive(false)
        if self.select_target_tile then
            self.select_target_tile:SetReadySelect(false)
            self.select_target_tile = nil
        end
    else
        self.skillMahjongModel:balatroGameUsePropItem(saveId,net_id,0)
    end
end

function M:OnSkillMahjongWarBackTrigger()
    local currentEvent = self.war_back_event_data
    if currentEvent then
        if currentEvent.eventId == 3 then
            --固定时间轴对局时间
            UIHelper.ShowView(UIViewDef.SkillMahjongAttack,function ()
                UIHelper.ShowView(UIViewDef.SkillMahjongEventTrigger,currentEvent.eventId,currentEvent.searchCostTime)
            end)
        else
            UIHelper.ShowView(UIViewDef.SkillMahjongEventTrigger,currentEvent.eventId,currentEvent.searchCostTime)
        end
        self.war_back_event_data = nil
    end 
end

function M:OnSkillMahjongTaskTrigger(data)    

    if data == nil then
        return 
    end

    if data.id == 1 then
        if self.cameraCmp:GetIsInPreviewCor() then
            return
        end

        if not self.player:IsCanWalk() then
            return
        end
        --执行传送门预览
        self.cameraCmp:DoPreivewGate(true,2,false)
    end
end

function M:OnSkillMahjongGatePreviewDone()
    self.taskCmp:SetActive(true)
end

function M:OnSkillMahjongWinPanelClose(endless)
    if endless then
        self.cameraCmp:DoPreivewGate(true,2,true)
    end
end

function M:OnSkillMahjongReqTimeOut(req_name,req_data)
    
    if req_name == "getGame" then
        self.time_out_times = self.time_out_times + 1
        if self.time_out_times <= 10 then
            self.skillMahjongModel:balatroGetGame()
        end
    end

    if req_name == "delGame" then
        self.del_out_times = self.del_out_times + 1
        if self.del_out_times <= 10 then
            self.skillMahjongModel:balatroDelGame(req_data.saveId)
        end
    end
end

function M:OnSkillMahjongNetError()
    --执行重连
    UIHelper.HideView(UIViewDef.SkillMahjongShop)
    UIHelper.HideView(UIViewDef.SkillMahjongPack)
    UIHelper.HideView(UIViewDef.SkillMahjongSelectGoods)
    UIHelper.HideView(UIViewDef.SkillMahjongGameReward)
    UIHelper.HideView(UIViewDef.SkillMahjongGetReward)
    UIHelper.HideView(UIViewDef.SkillMahjongEventTrigger)
    UIHelper.HideView(UIViewDef.SkillMahjongItemInfo)
    UIHelper.HideView(UIViewDef.SkillMahjongSearch)
    self.skillMahjongModel:balatroGetGame()
end

function M:OnUpdate()
    --判断点击的地图块

    local mouse_pos = nil
    if self.is_pc then
        if csharp.Input.GetMouseButtonDown(0) then
            if not self.wait_select_gird then
                if csharp.Util.IsPointerOverUIObject() then
                    return
                end
            end
            mouse_pos = self.mapCamera:ScreenToWorldPoint(csharp.Input.mousePosition)
        end
    else
        --移动设备
        if csharp.Input.touchCount > 0 then
            if not self.wait_select_gird then
                if csharp.Util.IsPointerOverUIObject() then
                    return
                end
            end
            local touch = csharp.Input.GetTouch(0)
            if touch.phase == TouchPhase.Began then   
                mouse_pos = touch.position
                mouse_pos = self.mapCamera:ScreenToWorldPoint(mouse_pos)
            end
        end
    end

    if mouse_pos == nil then
        return
    end

    if self.player:IsCanWalk() == false then
        return
    end

    if self.player:GetBusy() then --表情展示过程
        return
    end

    if self.cameraCmp:GetIsInPreviewCor() then
        return
    end

    if self.req_moveing then
        return
    end

    local hit = UnityEngine.Physics2D.Raycast(mouse_pos, Vector2.zero,100, 1 << LayerMask.NameToLayer("Default"))
    if hit and hit.transform then

        local ele = CommonHelper.GetUIElemBinder(hit.transform.gameObject) 
        local id = ele.id
        local tile = self.pathFinder:GetTileById(id)
        if tile == nil then
            self:ReSetSelectTile()
            return
        end

        if not tile:GetPlayerIsVisiable() then
            self:ReSetSelectTile()
            return
        end

        if self.wait_select_gird then
            local can_jump = tile:GetCanJump()
            if can_jump then
                local saveId = self.skillMahjongModel:GetSaveId()
                self.skillMahjongModel:balatroGameUsePropItem(saveId,self.wait_user_skill_id,id) 
            else
                self:OnClickTriggerMask()
            end
            return
        end

        if tile:GetWalkAble() == false then
            self:ReSetSelectTile()
            return 
        end
        local start_id = self.player:GetOcpId()
        if id == start_id then
            --起点等于终点
            self:ReSetSelectTile()
            return
        end

        if tile == self.select_target_tile then
            --可以行动
            local coord1 = self.pathFinder:GetTileCoordById(start_id)
            local coord2 = tile:GetCoord()
            local find_path_ids,world_pos_list = self.pathFinder:FindPath(coord1,coord2)
            if find_path_ids then
                --发送行动请求
                self.skillMahjongModel:PlayAudioEffect("sound_move")
                local saveId = self.skillMahjongModel:GetSaveId()
                self.req_moveing = true
                self.skillMahjongModel:balatroGameMoveOn(saveId,find_path_ids)
            end
            self.select_target_tile:SetReadySelect(false)
            self.select_target_tile = nil
        else
            --预选做表现
            self:ReSetSelectTile()
            self.select_target_tile = tile
            local coord1 = self.pathFinder:GetTileCoordById(start_id)
            local coord2 = tile:GetCoord()
            local ids,world_pos_list = self.pathFinder:FindPath(coord1,coord2)
            if ids ~= nil then
                tile:SetReadySelect(true)
                self.linePath:SetPathLine(world_pos_list)
                self.linePath:SetActive(true)
            else
                tile:SetReadySelect(true)
            end
        end
    else
        self:OnClickTriggerMask()
        self:ReSetSelectTile()
    end
end

function M:ReSetSelectTile()
    self.linePath:SetActive(false)
    if self.select_target_tile then
        self.select_target_tile:SetReadySelect(false)
        self.select_target_tile = nil
    end
end


function M:RefreshBaseInfo()
    local uiElemsBinder = self.uiElemsBinder
    local root_data = self.skillMahjongModel:GetRootData()
    local hp = self.skillMahjongModel:GetHp()
    local coin_count = self.skillMahjongModel:GetCoinCount()
    uiElemsBinder.hpVal.text = string.format("%s/%s",hp,root_data.maxHp)
    uiElemsBinder.cionVal.text = coin_count

    local level = root_data.mapLevel or 1
    local is_ex = level > 4
    local level_str = ""
    if is_ex then
        level_str = string.format(i18NStr.act_4anniv_game_title_016,level - 4)
    else
        level_str = string.format(i18NStr.act_4anniv_game_title_015,level)
    end
    if uiElemsBinder.levelVal then
        uiElemsBinder.levelVal.text = level_str
    end
end

function M:RefreshSkillItems()
    local skill_list = self.skillMahjongModel:GetSkillList()
    local skill_limit = self.skillMahjongModel:GetSkillLimit()
    local prop_list = self.skillMahjongModel:GetPropList()
    local prop_limit = self.skillMahjongModel:GetPropLimit()
    self.equipCmp:SetDatas(skill_list,skill_limit)
    self.temporaryCmp:SetDatas(prop_list,prop_limit)
end


function M:RefreshTimeEvents()
    local root_data = self.skillMahjongModel:GetRootData()
    local game_time = self.skillMahjongModel:GetGameTime()
    self.timeProgress:SetTimeEvents(root_data.timeEventList)
    self.timeProgress:SetCurTime(game_time)
    self.timeProgress:UpdateCurPrcent()
end

function M:OnBalatroGameMoveOn(data,req_data)
    if data == nil then
        return
    end
    self.move_error_times = 0
    self.req_moveing = false
    self.back_move_data = data
    local find_path_ids = data.nodeIds
    local currentEvent = data.currentEvent
    --去掉起点
    local world_pos_list  = self.pathFinder:GetWolrdPosListByIds(find_path_ids)
    if world_pos_list then
        self.linePath:SetPathLine(world_pos_list)
        self.linePath:SetActive(true)
        local dirs = self:GetPointDirs(world_pos_list)
        table.remove(world_pos_list,1)
        table.remove(find_path_ids,1)
        self.player:SetActionState(1)
        self.player:SetDir(dirs[1])
        local min_val = math.min(#world_pos_list / 2,3)
        self.player:Move(world_pos_list,min_val,find_path_ids,function (idx,id,iscomplate)
            local next_dir = dirs[idx + 1] 
            if next_dir ~= nil then
                self.player:SetDir(next_dir)
            end


            if iscomplate then
                self.player:SetOcpId(id)
                self:PlayerMoveComplate()
                self.player:SetActionState(0)
                self.linePath:Clear()
                self.linePath:SetActive(false)
            end    

            self.skillMahjongModel:PushPassId(id)
            local pass_ids = self.skillMahjongModel:GetPassIds()
            self.cameraCmp:UpdatePlayerVisable(pass_ids)
        end)
    end
    --刷新时间轴事件
    self:RefreshTimeEvents()
end

function M:GetPointDirs(w_pos)
    local dirs = {}
    for k,v in ipairs(w_pos or {}) do
        local next_p = w_pos[k + 1]
        if next_p then
            if v.x > next_p.x then
                table.insert(dirs,-1)
            else
                table.insert(dirs,1)
            end
        end  
    end
    return dirs
end

function M:PlayerMoveComplate()
    local move_done_event = self.skillMahjongModel:GetMoveDoneEvent()
    if move_done_event and move_done_event.eventId > 0 then
        --执行事件    
        self.cur_trigger_event_id = move_done_event.eventId
        if move_done_event.eventId == 3 then
            --固定时间轴对局时间
            UIHelper.ShowView(UIViewDef.SkillMahjongAttack,function ()
                UIHelper.ShowView(UIViewDef.SkillMahjongEventTrigger,move_done_event.eventId,move_done_event.searchCostTime)
            end)
        else
            self:StopDelayTimer()
            local evt_id = move_done_event.eventId
            local face_name = nil  
            if BoxEventIds[evt_id] then
                if evt_id == 17 then
                    face_name = "daxiao"
                end
            else
                face_name = "jingya"
            end
            if face_name then
                self.player:SetFace(face_name)
                self.player:SetBusy(true)
                self.delay_timer = self.timerTable:Append(function ()
                    self.player:SetFace("Normal")
                    self.player:SetBusy(false)
                    UIHelper.ShowView(UIViewDef.SkillMahjongEventTrigger,move_done_event.eventId,move_done_event.searchCostTime)
                end,WaitTime,1)
            else
                UIHelper.ShowView(UIViewDef.SkillMahjongEventTrigger,move_done_event.eventId,move_done_event.searchCostTime)
            end
        end
    end
end

function M:OnBalatroGameHandleEventItem(data,req_data)
    local currentEvent = data.currentEvent
    if currentEvent.eventId > 0 then
        local opc_id = self.player:GetOcpId()
        local tile = self.pathFinder:GetTileById(opc_id)
        if tile then
            tile:UpdateEventStatus(currentEvent.eventId,currentEvent.status)
        end
        local old_id = tile:GetOneEventId()
        if old_id ~= nil and old_id ~= currentEvent.eventId then
            tile:UpdateEventStatus(old_id,EventStatus.Finish)
            self.cur_trigger_event_id = nil
        end

        if currentEvent.status == EventStatus.Finish then
            self.cur_trigger_event_id = nil
        end

        if (currentEvent.status == EventStatus.Todo or currentEvent.status == EventStatus.Doing) and self.cur_trigger_event_id ~= currentEvent.eventId then
            if currentEvent.eventId == 3 then
                --固定时间轴对局时间
                UIHelper.ShowView(UIViewDef.SkillMahjongAttack,function ()
                    self.cur_trigger_event_id = currentEvent.eventId
                    UIHelper.ShowView(UIViewDef.SkillMahjongEventTrigger,currentEvent.eventId,currentEvent.searchCostTime)
                end)
            else
                self.cur_trigger_event_id = currentEvent.eventId
                UIHelper.ShowView(UIViewDef.SkillMahjongEventTrigger,currentEvent.eventId,currentEvent.searchCostTime)
            end
        end 
    end
    self:RefreshTimeEvents()
    self:RefreshBaseInfo()
    self:RefreshSkillItems()
end

function M:OnBalatroGameSell()
    self.skillMahjongModel:PlayAudioEffect("sound_spendmoney")
    self:RefreshBaseInfo()
    self:RefreshSkillItems()
end

function M:OnBalatroGameShopBuy()
    self.skillMahjongModel:PlayAudioEffect("sound_spendmoney")
    self:RefreshBaseInfo()
    self:RefreshSkillItems()
end

function M:OnBalatroGameShopRefresh()
    self.skillMahjongModel:PlayAudioEffect("sound_spendmoney")
    self:RefreshBaseInfo()
    self:RefreshSkillItems()
end

function M:OnBalatroGameHandleRoomAward()
    self:RefreshBaseInfo()
    self:RefreshSkillItems()
end

function M:OnBalatroGameEventChoice(data,req_data)
    --刷新格子状态
    local currentEvent = data.currentEvent
    if currentEvent.eventId > 0 then
        local opc_id = self.player:GetOcpId()
        local tile = self.pathFinder:GetTileById(opc_id)
        if tile then
            tile:UpdateEventStatus(currentEvent.eventId,currentEvent.status)
        end
        if currentEvent.status == EventStatus.Finish then
            self.cur_trigger_event_id = nil
        end
    end
    self:RefreshBaseInfo()
    self:RefreshSkillItems()
    self:RefreshTimeEvents()
end

function M:OnBalatroGetGame(data)

    self.move_error_times = 0
    if data.currentRoomId ~= "" then
        self.skillMahjongModel:balatroGetRoomInfo(data.currentRoomId)
        return
    end

    if self.is_keep_game then
        LoadingSceneHelper.LoadScene(SceneType.SkillMahjongMap)
        self.is_keep_game = false
    else

        self:LoadMap()
        self:InitPlayerPos()
        self:InitTileEvents()
        self.linePath:Clear()
        self:RefreshTimeEvents()
        self:RefreshBaseInfo()
        if self.is_login_back then
            -- self:PauseGame()
            -- UIHelper.ShowView(UIViewDef.SkillMahjongPause)
        end
        self.is_login_back = false
    end
    self.time_out_times = 0
    if self.send_level_log then
        CommonHelper.GameFlowLog("activity_4rd_game_Level",data.mapLevel)
        self.send_level_log = false
    end
end

function M:OnBalatroGameUsePropItem(_,req_data)
    if req_data.nodeId == nil or req_data.nodeId == 0 then
        --不用做太多的处理
        self:RefreshSkillItems()
        self:RefreshBaseInfo()
    else
        self:OnClickTriggerMask()
        -- self:LoadMap() --不要重新load map
        self:InitPlayerPos()
        self:InitTileEvents()
        self.linePath:Clear()
        self:RefreshTimeEvents()
        self:RefreshBaseInfo()
        self:RefreshSkillItems()
    end 
end

function M:OnBalatroGameLeaveShop(_,req_data)
    local id = self.player:GetOcpId()
    local tile = self.pathFinder:GetTileById(id)
    if tile then
        tile:UpdateEventStatus(6,EventStatus.Finish)
    end
end

function M:OnBalatroDelGame(data,req_data)
    self.time_out_times = 0
    self.del_out_times = 0
    if data == nil then
        return
    end
    if data.isWin then
        UIHelper.ShowView(UIViewDef.SkillMahjongWin,data,true,false)
    else
        UIHelper.ShowView(UIViewDef.SkillMahjongFail,data,true,false)
    end
end

function M:OnBalatroGetRoomInfo(data,req_data)
    UIHelper.ShowView(UIViewDef.SkillMahjongRoom)
    self:Close()
end

function M:OnClickClose()

    self:PauseGame()
    UIHelper.ShowView(UIViewDef.SkillMahjongPause)
end

function M:OnSkillMahjongGameCtrl(ctrl_type)

    if ctrl_type == 1 then
        --暂时离开游戏
        GameModules.ProceMgr:ChangeProce(EProceStateType.Hall,nil, nil, nil,function()
            UIHelper.ShowView(UIViewDef.Anniversary4Main)
            UIHelper.ShowView(UIViewDef.SkillMahjongGameEnter)
        end)
    end

    if ctrl_type == 3 then
        --继续游戏
        self:KeepGame()
    end

    if ctrl_type == 2 then
       --立即结算 
       local saveId = self.skillMahjongModel:GetSaveId()
       self.skillMahjongModel:balatroDelGame(saveId)
    end
end

function M:PauseGame()
    self.player:Pause()
end

function M:KeepGame()
    self.player:Keep()
end

function M:GetBossGo()
    return self.boss_go
end

function M:GetMerchantGo()
    return self.merchant_go
end

function M:OnClickPack()
    UIHelper.ShowView(UIViewDef.SkillMahjongPack)
end

function M:OnClickCurrencyBg1(go)

end


function M:OnClickCurrencyBg2(go)
    
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.act_4anniv_game_propst_001, pos)
end

function M:OnClickTriggerMask()
    if self.wait_select_gird then
        self.wait_select_gird = false
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.triggerMask:SetActive(false)
    for k,v in pairs(self.wait_select_tiles or {}) do
        v:SetCanJump(false)
    end
    self.wait_select_tiles = {}
    self.wait_user_skill_id = nil
end

function M:StopDelayTimer()
    if self.delay_timer then
        self.delay_timer:Stop()
        self.delay_timer = nil
    end
end

function M:OnClose()
    UpdateBeat:Remove(self.OnUpdate, self)
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopDelayTimer()
end

--界面销毁
function M:OnDestroy()
    if self.cameraCmp then
        self.cameraCmp:Destroy()
        self.cameraCmp = nil
    end
    if self.linePath then
        self.linePath:Destroy()
        self.linePath = nil
    end
    
    if self.player then
        self.player:Destroy()
        self.player = nil 
    end

    if self.pathFinder then
        self.pathFinder:Destroy()
        self.pathFinder = nil
    end

    for k,v in pairs(self.tile_list or {}) do
        v:Destroy()
    end
    self.tile_list = {}
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)  
end

return M
