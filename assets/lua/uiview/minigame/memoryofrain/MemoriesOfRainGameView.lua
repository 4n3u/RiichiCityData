--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/01/02 10:48:42
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local MapMgr = require "UIView/MiniGame/MemoryOfRain/MapMgr"
local Player = require "UIView/MiniGame/MemoryOfRain/Player"
local MaxRole = 4
local MaxCount = 18
local MaxMemoryCount = 5
local act_bgm_name = "mini_game_main"
local delay_time = 3
local message_time = 2
local M = class(UIViewBase)

local TiledType = {
    Start      = 0, --开始
    Award      = 1, --道具奖励
    GoTo       = 2, --信的指引
    Shop       = 3, --小卖部
    Select     = 4, --选择事件
    Draw       = 5, --抽奖事件
    Memories   = 6, --记忆碎片
    End        = 7, --结束
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.moGameModel = GameModules.ModelMgr:GetModel(EModelType.MOGameModel)
    self.MemoryRainDiaryModel = GameModules.ModelMgr:GetModel(EModelType.MemoryRainModel)
    self.bagPackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.player = Player.new(uiElemsBinder.playerIns,self.uiResLoaderCmptCache,self)
    self.mapMgr = MapMgr.new(uiElemsBinder.mapNode,self.uiResLoaderCmptCache,self)
    self.select_role_idx = 1
    self.activityId = nil
    self.daley_timer = nil
    self.message_timer = nil
    self.call_back = nil
    self.play_change_eff = nil
    self.ready_change_to_roleId = nil
end

function M:OnShow(activityId,call_back)
    self.activityId = activityId
    self.timerTable = TimerTable.new()
    self.call_back = call_back
    self.moGameModel:CleanCollectNum()
    self:OnRainMemGameInfo()
    self.moGameModel:CleanResultData()
    self.moGameModel:rainMemGameInfo(self.activityId)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome)
    UITools.AddSelfClickHandle(self,uiElemsBinder.rwardBtn,self.OnClickReward)
    UITools.AddSelfClickHandle(self,uiElemsBinder.watchBtn,self.OnClickWatch)
    UITools.AddSelfClickHandle(self,uiElemsBinder.switchBtn,self.OnClickSwitch)
    UITools.AddSelfClickHandle(self,uiElemsBinder.diceBtn,self.OnClickDice)

    if uiElemsBinder.ignoreEvent then
        uiElemsBinder.ignoreEvent.onPointEvent = function()
            self:CloseChatBox()
        end
    end
    --网络
    Event.AddSelfListener(self, InternalEvt.rainMemGameInfo,self.OnRainMemGameInfo)
    Event.AddSelfListener(self, InternalEvt.rainMemGameRollDice, self.OnRainMemGameRollDice)
    Event.AddSelfListener(self, InternalEvt.rainMemGameSwitchRole, self.OnRainMemGameSwitchRole)
    Event.AddSelfListener(self, InternalEvt.rainMemGameGoto,self.OnRainMemGameGoto)
    Event.AddSelfListener(self, InternalEvt.rainMemGameDoneGrid,self.OnRainMemGameDoneGrid)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency,self.OnCmdRefreshCurrency)
    Event.AddSelfListener(self, InternalEvt.rainMemGameEventSelect, self.OnRainMemGameEventSelect)
    --其他
    Event.AddSelfListener(self, InternalEvt.rainMemGetOne,self.OnRainMemGetOne)
    Event.AddSelfListener(self, InternalEvt.refreshMemRedPoint,self.OnRefreshMemRedPoint)
    Event.AddSelfListener(self, InternalEvt.refreshDiceRedPoint,self.OnRefreshDiceRedPoint)
    Event.AddSelfListener(self, InternalEvt.collectionMemDone,self.OnCollectionMemDone)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:PlayActBgMusic(bg_name)
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath("storyBgm", bg_name, SoundType.back, true)
    end
end

--界面销毁
function M:OnDestroy()
    self.mapMgr:Destroy()
    self.player:Destroy()
    self:StopDelayTimer()
    self:StopMessageTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:StopDelayTimer()
    if self.daley_timer then
        self.daley_timer:Stop()
        self.daley_timer = nil
    end
end

function M:StopMessageTimer()
    if self.message_timer then
        self.message_timer:Stop()
        self.message_timer = nil
    end
end

function M:OnClickClose()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    if self.call_back then
        self.call_back()
    end
    self:Close()

    if UIHelper.IsViewShow(UIViewDef.MemoryRainDiary) then
        self:PlayActBgMusic("bgm_mo_Chloe_I_Senior")
    else
        self:PlayActBgMusic("bgm_mo_Palpitation_AfterRain")
    end
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.MemoryRainRule)
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
end

function M:OnClickHome()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    if self.call_back then
        self.call_back()
    end
    self.moGameModel:ComeHome()
end

function M:OnClickReward()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    local game_data = self.moGameModel:GetGameData()
    if game_data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.MemoriesOfRainReward,self.activityId)
end

function M:OnClickWatch()

    CommonHelper.GameFlowLog("activity_mo_replay_click")

    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    local game_data = self.moGameModel:GetGameData()
    if game_data == nil then
        return
    end
    local use_role_id = self.moGameModel:GetUseRoleId()
    UIHelper.ShowView(UIViewDef.MemoriesOfRainStory,use_role_id)

end

function M:OnClickSwitch()
    --当前是否在idle状态
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    local state = self.player:GetCurActionState()
    if state ~= 1 then
        return 
    end
    self.select_role_idx = self.select_role_idx + 1
    if self.select_role_idx > MaxRole then
        self.select_role_idx = 1
    end
    
    local role_data = self.moGameModel:GetRoleCfgByIdx(self.select_role_idx)
    self.moGameModel:rainMemGameSwitchRole(self.activityId,role_data.roleId)
    self:TryPopChatBubble()
end

function M:TryPopChatBubble()
    local need_tip = self.moGameModel:GetNeedPopSwitchTip()
    if need_tip then
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.chatBubble:SetActive(true)
        self.moGameModel:SetNeedPopSwitchDone()
    end
end


function M:PlayRoleBGM(role_id)
    if role_id == nil then
        return
    end
    local role_cfg = self.moGameModel:GetRoleCfgByRoleId(role_id)
    if role_cfg == nil then
        return
    end
    local bg_name = role_cfg.bgm
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath("storyBgm", bg_name, SoundType.back, true)
    end
end

function M:OnClickDice()
    CommonHelper.GameFlowLog("activity_mo_start_click")
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    --各种信息
    local game_data = self.moGameModel:GetGameData()
    if game_data == nil then
        return 
    end
    --玩家的当前状态
    local cur_state = self.player:GetCurActionState()
    if cur_state ~= 1 then
        return
    end
    --播转场的时候阻断
    if self.play_change_eff then
        return
    end
    --免费次数
    if game_data.rollDiceFreeTimes > 0 then
        --判断商店格子是否完成
        local is_done_shop = self.moGameModel:GetDoneShop()
        if is_done_shop then
            self.moGameModel:rainMemGameRollDice(self.activityId,3)
        else
            self.moGameModel:rainMemGameDoneGrid(self.activityId,true,true,3)
        end
        return
    end

    --行动力是否足够
    local cur_strength = game_data.strength
    local once_strength = game_data.rollDiceCostStrength
    if cur_strength < once_strength then
        local cur_llp = self.bagPackModel:GetItemNum(EnumDefine.ItemID.LoveValue)
        local once_llp = game_data.rollDiceCostPower
        if cur_llp >= once_llp then
            UIHelper.ShowView(UIViewDef.MemoriesOfRainConvert,function ()

                local is_done_shop = self.moGameModel:GetDoneShop()
                if is_done_shop then
                    self.moGameModel:rainMemGameRollDice(self.activityId,2)
                else
                    self.moGameModel:rainMemGameDoneGrid(self.activityId,true,true,2)
                end
            end)
        else
            UIHelper.ShowView(UIViewDef.MemoriesOfRainConvert)
        end
        return
    end
    --普通消耗
    local is_done_shop = self.moGameModel:GetDoneShop()
    if is_done_shop then
        self.moGameModel:rainMemGameRollDice(self.activityId,1)
    else
        --如果没有完成的话，先完成格子，再摇色子
        self.moGameModel:rainMemGameDoneGrid(self.activityId,true,true,1)
    end
end

function M:CloseChatBox()
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.chatBox.activeSelf then
        uiElemsBinder.chatBox:SetActive(false)
    end  
end

function M:PlayerMove(result_data)

    if result_data == nil then
        return
    end
    local dice_num = result_data.points
    if dice_num == nil or dice_num == 0 then
        return
    end
    if self.player == nil then
        return
    end
    -- 点数
    local path = {}
    local ids = {}
    local cur_idx = self.player:GetIdx()
    local max_num = math.min(cur_idx + dice_num ,MaxCount)
    local idx = 0
    local is_trigger_end = false
    for i = cur_idx + 1,max_num do
        idx = idx + 1
        local tiled = self.mapMgr:GetTiled(i) 
        local pos = tiled:GetPos()
        path[idx] = pos
        ids[idx] = i
    end
    self.player:Move(path,idx * 0.5,ids,function (move_idx,idx)
        local old_idx = self.player:GetIdx()
        self.mapMgr:SetNormalTiledDisplay(old_idx)
        self.player:SetIdx(idx)
        self.mapMgr:SetHoldTiledDisplay(idx)
        if move_idx == #path and is_trigger_end == false then
            self:TriggerEnd(result_data.gridId,result_data)
            is_trigger_end = true
            --只触发一次
        else
            self:TriggerPass(idx,result_data)
        end
    end)
end

function M:TriggerEnd(idx,reward_data)

    local tool = self.mapMgr:GetTool(idx)
    if tool then
        local data = tool:GetData()
        if data then
            if data.convert and (not tool:GetDone()) then
                local awardList = reward_data.awardList
                self:PopPlayerAward(awardList,reward_data.mementoAdd)
            else
                if not tool:GetDone() then
                    if data.type == TiledType.Award then
                        self:PopPlayerAward(reward_data.awardList,reward_data.mementoAdd)
                    end
                    if data.type == TiledType.GoTo then
                        self:PopToSelect(true)
                    end
                    if data.type == TiledType.Shop then
                        self.player:ShowGetMemoryEff()
                       self:PopShop(reward_data.shopList,reward_data.mementoAdd)
                    end
                    if data.type == TiledType.Draw then
                        self:PopLucky(reward_data.drawResult[1],reward_data.mementoAdd)
                    end
                    if data.type == TiledType.Select then
                        self:PopQuestion(reward_data.eventInfo[1],reward_data.mementoAdd)
                    end
                    if data.type == TiledType.End then
                        self:PopEnd(reward_data.sunnyDollAdd,reward_data.mapId,reward_data.mementoAdd)
                    end
                    if data.type == TiledType.Memories then
                        local role_id = self.moGameModel:GetUseRoleId()
                        self.moGameModel:PushMemoryCollect(role_id)
                        self.player:ShowGetMemoryEff()
                        self:StopDelayTimer()
                        self.daley_timer = self.timerTable:Append(function()
                            self:PopMemorisGet(reward_data.mementoAdd)
                        end,0.5,1)
                    end
                end
            end
        end
        if data.type ~= TiledType.End then
            tool:SetDone(true)
            self.mapMgr:SetHoldTiledDisplay(idx)
        end
    end
end

--触发记忆
function M:TriggerPass(idx,reward_data)
    local tool = self.mapMgr:GetTool(idx)
    if tool then
        local data = tool:GetData()
        if data then
            if data.type == TiledType.Memories and not data.convert and tool:GetDone() == false then
                --记忆碎片，获得效果
                local role_id = self.moGameModel:GetUseRoleId()
                self.moGameModel:PushMemoryCollect(role_id)
                tool:SetDone(idx)
                self.player:ShowGetMemoryEff()
            end
        end
    end
end

--获得奖励
function M:PopPlayerAward(data,mementoAdd)
    mementoAdd = mementoAdd or 0
    self.player:ShowReward(data)
    if mementoAdd > 0 then
        --播放剧情
        self:PlayStory(mementoAdd)
    end
end

--小卖部
function M:PopShop(data,mementoAdd)
    mementoAdd = mementoAdd or 0
    UIHelper.ShowView(UIViewDef.MemoriesOfRainShop,self.activityId,data,function ()
        if mementoAdd > 0 then
            --播放剧情
            self:PlayStory(mementoAdd)
        end
    end)
end

--抽奖
function M:PopLucky(data,mementoAdd)
    mementoAdd = mementoAdd or 0
    UIHelper.ShowView(UIViewDef.MemoriesOfRainLucky,self.activityId,data,function ()
        if mementoAdd > 0 then
            --播放剧情
            self:PlayStory(mementoAdd)
        end
    end)
end

--事件选择
function M:PopQuestion(data,mementoAdd)
    mementoAdd = mementoAdd or 0
    UIHelper.ShowView(UIViewDef.MemoriesOfRainQuestion,self.activityId,data,function ()
        if mementoAdd > 0 then
            --播放剧情
            self:PlayStory(mementoAdd)
        end
    end)
end

--信的指引
function M:PopToSelect(flag)
    local uiElemsBinder = self.uiElemsBinder
    local pop_node = uiElemsBinder.selectMask
    if flag then
        pop_node:SetActive(true)
        uiElemsBinder.gameNode.transform.parent = pop_node.transform
        self.mapMgr:SetModel(2)
        self.mapMgr:SetDisableSelect(true)
    else
        local origin_node = uiElemsBinder.center
        uiElemsBinder.gameNode.transform.parent = origin_node.transform
        pop_node:SetActive(false)
        self.mapMgr:SetModel(1)
        self.mapMgr:SetDisableSelect(false)
    end
end

--传送门
function M:PopEnd(sunnyDollAdd,mapId,mementoAdd)
    mementoAdd = mementoAdd or 0
    local game_data = self.moGameModel:GetGameData()
    if game_data == nil then
        return
    end
    local cur_map_id = game_data.mapId
    local end_tool = self.mapMgr:GetEndTool()
    if sunnyDollAdd > 0 then
        --捡晴天娃娃
        if end_tool then
           end_tool:SetSunnyDollDisplay(false)
        end
        UIHelper.ShowView(UIViewDef.MemoriesOfRainSunnyDoll,self.activityId,function ()
            if mementoAdd > 0 then
                self:PlayStory(mementoAdd,function (change_to_roleId)
                    self:PlayTransmit(end_tool,change_to_roleId)
                end,true)
            else
                self:PlayTransmit(end_tool)
            end
        end)
    elseif mementoAdd > 0 then
        --播放剧情
        self:PlayStory(mementoAdd,function (change_to_roleId)
            self:PlayTransmit(end_tool,change_to_roleId)
        end,true)
    elseif mapId ~= cur_map_id then
        --跳到新地图
        self:PlayTransmit(end_tool)
    end
end

function M:PopMemorisGet(mementoAdd)
    --播放剧情
    self:PlayStory(mementoAdd)
end

function M:PlayTransmit(end_tool,change_to_roleId)
    local root = end_tool:GetTranRoot()
    if root then
        self.player:SetParent(root)
    end
    end_tool:PlayCloseEff()
    self.play_change_eff = true
    self.timerTable:Append(function ()
        self.moGameModel:rainMemGameInfo(self.activityId)
    end,0.5,1)
    self.ready_change_to_roleId = change_to_roleId
end

function M:PlayStory(mementoAdd,call_back,in_end)
    local use_role_id = self.moGameModel:GetUseRoleId()
    if mementoAdd > 0 then
        local file_name = self.moGameModel:GetRoleStoryNameFromCollect(use_role_id,mementoAdd)
        if file_name then
            CommonHelper.PlayStoryByFileName(file_name,function ()
                self.timerTable:Append(function ()
                    self:PlayActBgm()
                    self:PlayStory(mementoAdd - 1,call_back,in_end)
                end,0.2,1)
            end)
        end
    else
        self:PlayActBgm()
        self.moGameModel:CleanCollectStory()
        UIHelper.ShowView(UIViewDef.MemoriesOfRainFragment,use_role_id,function ()
            
            local is_pass = self.moGameModel:GetIsPass()
            --通关剧情
            if is_pass then
                CommonHelper.PlayStoryByFileName("story_800422",function ()
                    self:PlayActBgm()
                    self.MemoryRainDiaryModel:rainMemDoneStory(2)
                    if call_back then
                        call_back(nil)
                    end
                end)
            else
                --是否需要切换角色
                local need_tip = true  --self.moGameModel:GetFouceTipPop()
                local change_to_roleId = nil
                if need_tip then
                    local use_role_id = self.moGameModel:GetUseRoleId()
                    local collect_num = self.moGameModel:GetRoleMemoryNum(use_role_id)
                    if collect_num >= 5 then
                        --下一个没有收集完的角色id 
                        local cfgs = self.moGameModel:GetRoleCfg()
                        for k,v in ipairs(cfgs or {}) do
                            if v.roleId ~= use_role_id then
                                local count = self.moGameModel:GetRoleMemoryNum(v.roleId)
                                if count < 5 then
                                    change_to_roleId = v.roleId
                                    break
                                end
                            end
                        end               
                    end
                    if not in_end then
                        --切换角色
                        if change_to_roleId then
                            self.moGameModel:rainMemGameSwitchRole(self.activityId,change_to_roleId,true)
                        end
                    end
                end
                
                if call_back then
                    call_back(change_to_roleId) 
                end
            end
          
        end)
    end
end

--播放BGM
function M:PlayActBgm()
    local use_role_id = self.moGameModel:GetUseRoleId()
    if use_role_id == nil then
        return
    end
    self:PlayRoleBGM(use_role_id)
end

function M:RefreshRoleDisplay(role_id)
    local role_cfg = self.moGameModel:GetRoleCfgByRoleId(role_id)
    if role_cfg == nil then
        return
    end
    local game_data = self.moGameModel:GetGameData()
    if game_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    local max_num = game_data.roleMementoMaxCount
    local cur_num = self.moGameModel:GetRoleMemoryNum(role_id)
    uiElemsBinder.roleName.text = i18NStr[role_cfg.name]
    uiElemsBinder.roleCollect.text = string.format(i18NStr.act_mor_sugoroku_story_progress,cur_num)
    uiElemsBinder.roleHead.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MiniGameMemoriesOfRain",role_cfg.head)
end

function M:JumpToTiled(tiled)
    self.mapMgr:SetModel(1)
    self:PopToSelect(false)
    local pos = tiled:GetPos()
    local idx = tiled:GetDynamicIdx()
    self.moGameModel:rainMemGameGoto(self.activityId,idx)
end

function M:OnRainMemGameInfo(data,req_data)

    local game_data = self.moGameModel:GetGameData()
    if game_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    self:RefreshBaseInfo()
    local _,select_idx = self.moGameModel:GetRoleCfgByRoleId(game_data.roleId)
    self.select_role_idx = select_idx
    self:RefreshRoleDisplay(game_data.roleId)
    --把玩家放出来
    self.player:ReSetParent()
    --刷新地图
    local map_data = game_data.mapList[game_data.mapId]
    self.mapMgr:SetTheme(game_data.mapId)
    self.mapMgr:CleanAllTools()
    self.mapMgr:InitMaps(map_data.gridList)
    --那些块是完成的
    for k,id in pairs(game_data.doneGrids or {}) do
        local tool = self.mapMgr:GetTool(id)
        if tool then
            tool:SetDone(true)
        end
    end
    --晴天娃娃显示
    local show_sunny_doll = game_data.sunnyDollCount < game_data.sunnyDollMaxCount
    local end_tool = self.mapMgr:GetEndTool()
    if end_tool then
       end_tool:SetSunnyDollDisplay(show_sunny_doll)
           --播放传送门特效
        if self.play_change_eff then
            end_tool:PlayOpenEff()
        end
    end
  
    --玩家当前的位置
    local tiled = self.mapMgr:GetTiled(game_data.gridId)
    if tiled then
       local pos = tiled:GetPos()
       self.player:SetPos(pos)
       self.player:SetDir(game_data.gridId)
       self.player:SetIdx(game_data.gridId)
       self.player:SetRoleId(game_data.roleId)
       self.player:PlayAppear(self.play_change_eff)
       self.mapMgr:SetHoldTiledDisplay(game_data.gridId)
    end

    --关于地图
    if req_data then
        if game_data.mapId == 2 then
            local first_enter = self.moGameModel:GetFirstEnterSpace()
            if first_enter then
                uiElemsBinder.chatBox:SetActive(true)
                self.moGameModel:SetFirstEnterSpaceDone()
                -- self:StopMessageTimer()
                -- self.message_timer = self.timerTable:Append(function ()
                --     uiElemsBinder.chatBox:SetActive(false)
                -- end,message_time,1)
            end
        end
    end
    ---地图中的记忆碎片处理
    local collect_num = self.moGameModel:GetRoleMemoryNum(game_data.roleId)
    local is_change_memo = collect_num >= game_data.roleMementoMaxCount
    self.mapMgr:RefreshToolDisplay(game_data.roleId,is_change_memo)
    local role_cfg = self.moGameModel:GetRoleCfgByRoleId(game_data.roleId)
    if role_cfg then
        self.mapMgr:SetMemoryToolShow(role_cfg.fragment)
    end

    --有未完成的选择事件?
    if req_data then
        --问题   
        local event_info = game_data.eventInfo
        if event_info and #event_info > 0 then
            self:PopQuestion(event_info[1])
        end
        --抽奖事件
        local draw_res = game_data.drawResult
        if draw_res and #draw_res > 0  then
            self:PopLucky(draw_res[1])
        end
        --小卖部事件
        local shop_list = game_data.shopList
        if shop_list and #shop_list > 0 then
            self:PopShop(shop_list)
        end
        --信的指引
        local cur_idx = game_data.gridId
        local tool = self.mapMgr:GetTool(cur_idx)
        if tool and not tool:GetDone() then
            local data = tool:GetData()
            if data.type == TiledType.GoTo then
                self:PopToSelect(true)
            end
        end
    end

    --玩家脚下的块也是完成的
    local player_hold_tool = self.mapMgr:GetTool(game_data.gridId)
    if player_hold_tool then
        player_hold_tool:SetDone(true)
    end

    self.play_change_eff = nil
    if self.ready_change_to_roleId and req_data then
        --切换角色
        self.moGameModel:rainMemGameSwitchRole(self.activityId,self.ready_change_to_roleId,true)
        self.ready_change_to_roleId = nil
    end
    self:PlayRoleBGM(game_data.roleId)
    self:OnRefreshDiceRedPoint()
    --是否收集完所有的记忆碎片，如果是，不在播放下雨特效
    local is_collection_all = self.moGameModel:GetAllCollectNum() < 20
    self.mapMgr:TryPlayRainEff(is_collection_all)
end

function M:OnRainMemGameRollDice(data,req_data)
    local result_data = self.moGameModel:GetResultData()
    if result_data == nil then
        return
    end
    if result_data.points > 0 then
        UIHelper.ShowView(UIViewDef.MemoriesOfRainDice,data.points,function (dice)
            self:PlayerMove(result_data)
        end)
    end
    --刷新基本数据
    self:RefreshBaseInfo()
end

function M:RefreshBaseInfo()
    local game_data = self.moGameModel:GetGameData()
    if game_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.lessPower.text = string.format("%s%s/%s",i18NStr.act_mor_sugoroku_stamina_current,game_data.strength,game_data.strengthMax)
    --本次免费
    if game_data.rollDiceFreeTimes > 0 then
        uiElemsBinder.costPower.text = string.format("%s%s",i18NStr.act_mor_sugoroku_stamina_cost,0)
    else
        uiElemsBinder.costPower.text = string.format("%s%s",i18NStr.act_mor_sugoroku_stamina_cost,game_data.rollDiceCostStrength)
    end
    uiElemsBinder.powerFill.fillAmount = game_data.strength / game_data.strengthMax
    --记忆奖励红点
    uiElemsBinder.rewardRedPoint:SetActive(game_data.redPointMem)
    self:OnCmdRefreshCurrency()
end

function M:OnRainMemGameSwitchRole(data,req_data)
    local use_role_id = self.moGameModel:GetUseRoleId()
    if use_role_id == nil then
        return
    end
    self.player:SetRoleId(use_role_id)
    self:RefreshRoleDisplay(use_role_id)
    --这里需要处理，如果当前的角色碎片全部收集完了(显示的道具需要处理下)
    local memory_count = self.moGameModel:GetRoleMemoryNum(use_role_id)
    local finish = memory_count >= MaxMemoryCount
    self.mapMgr:RefreshToolDisplay(use_role_id,finish)
    local role_cfg = self.moGameModel:GetRoleCfgByRoleId(use_role_id)
    if role_cfg then
        self.mapMgr:SetMemoryToolShow(role_cfg.fragment)
    end
    self:PlayRoleBGM(use_role_id)
    self:TryPopChatBubble()
    --重新计算idx
    local role_cfg = self.moGameModel:GetRoleCfg()
    local aim_idx = nil 
    for idx,v in pairs(role_cfg or {} ) do
        if v.roleId == use_role_id then
            aim_idx = idx
            break
        end
    end
    if aim_idx then 
        self.select_role_idx = aim_idx
    end
end

function M:OnRainMemGameGoto(data,req_data)

    local result_data = self.moGameModel:GetResultData()
    if result_data == nil then
        return
    end
    --这里需要加上，之前获取的剧情
    local use_role_id = self.moGameModel:GetUseRoleId()
    local not_play_num = self.moGameModel:GetUnReadStoryNum(use_role_id)
    result_data.mementoAdd = result_data.mementoAdd + not_play_num
    local gridId = result_data.gridId
    if gridId then
        local tiled = self.mapMgr:GetTiled(gridId)
        if tiled then
            local pos = tiled:GetPos()
            local old_idx = self.player:GetIdx()
            self.mapMgr:SetNormalTiledDisplay(old_idx)
            self.player:SetPos(pos)
            self.player:SetIdx(gridId)
            self.player:SetDir(gridId)
        end
        --触发这个事件
        self:TriggerEnd(gridId,result_data)
    end
end

function M:OnRainMemGameDoneGrid(data,req_data)
    local game_data = self.moGameModel:GetGameData()
    if game_data == nil then
        return
    end
    for k,id in pairs(game_data.doneGrids or {}) do
        local tool = self.mapMgr:GetTool(id)
        if tool then
            tool:SetDone(true)
        end
    end

    if req_data and req_data.done_shop then
        self.moGameModel:SetShopState(true)
    end

    --摇色子
    if req_data and req_data.to_dice and req_data.dice_type then
        self.moGameModel:rainMemGameRollDice(self.activityId,req_data.dice_type)
    end
end

function M:OnCmdRefreshCurrency()
    local uiElemsBinder = self.uiElemsBinder
    local currencyNum = self.bagPackModel:GetItemNum(EnumDefine.ItemID.LoveValue)
    uiElemsBinder.currencyNum.text = currencyNum
    self:OnRefreshDiceRedPoint()
end

function M:OnRainMemGameEventSelect()
    self:RefreshBaseInfo()
end

function M:OnRainMemGetOne(role_id,count)
    local use_role_id = self.moGameModel:GetUseRoleId()
    local game_data = self.moGameModel:GetGameData()
    self:RefreshRoleDisplay(use_role_id)
    if role_id == use_role_id then
        self.mapMgr:RefreshToolDisplay(use_role_id,count == game_data.roleMementoMaxCount) 
    end
    --bubble 气泡是否开启
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.chatBubble.activeSelf then
        uiElemsBinder.chatBubble:SetActive(false)
    end
    --刷新任务列表
    self.moGameModel:rainMemRewardProgress(self.activityId,1)
end

function M:OnRefreshMemRedPoint()
    local has_red_point = self.moGameModel:GetHasRewardRedPoint()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.rewardRedPoint:SetActive(has_red_point)
end

function M:OnRefreshDiceRedPoint()
    local game_data = self.moGameModel:GetGameData()
    if game_data == nil then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.diceRedPoint then
        
        local has_red_point = false
        if game_data.rollDiceFreeTimes > 0 then
            has_red_point = true
        end
        if not has_red_point then
            local cur_strength = game_data.strength
            local once_strength = game_data.rollDiceCostStrength
            if cur_strength >= once_strength then
                has_red_point = true
            end
        end
        --llp
        if not has_red_point then
            local cur_llp = self.bagPackModel:GetItemNum(EnumDefine.ItemID.LoveValue)
            local once_llp = game_data.rollDiceCostPower
            if cur_llp >= once_llp then
                has_red_point = true
            end
        end
        uiElemsBinder.diceRedPoint:SetActive(has_red_point)
    end
end

function M:OnCollectionMemDone()
    self.mapMgr:TryPlayRainEff(false)
    --尝试关闭雨特效
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.watchTxt.text    = i18NStr.act_mor_sugoroku_story_replay
    uiElemsBinder.chatContent.text = i18NStr.act_mor_sugoroku_doradora_1
    uiElemsBinder.roleContent.text = i18NStr.act_mor_sugoroku_doradora_2
    uiElemsBinder.selectTxt.text   = i18NStr.act_mor_sugoroku_e4_text1
    if uiElemsBinder.rewardTxt then
        uiElemsBinder.rewardTxt.text = i18NStr.act_mor_sugoroku_story_bonus
    end
end

return M
