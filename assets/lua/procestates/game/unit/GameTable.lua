--[[
    桌子
    chair_id:是服务器的postion
    chair_id分配哪个node是根据当前的look_chair_id来决定的
]]
local Player = require("ProceStates.Game.Unit.Player")
local Card = require "ProceStates/Game/Unit/Card"
local SpriteLoader = require "Modules/Resource/SpriteLoader"
local TimerTable = require "Common/TimerTable"
local EGameCmptType = require "ProceStates/Game/EGameCmptType"
local EPlayerType = EPlayerType
local EMjSeatType = EMjSeatType
local EPlayerState = EPlayerState
local EMjActionType = EMjActionType
local GameParam = GameParam
local GameHelper = GameHelper
local cache_vec3 = Vector3.New(0, 0, 0)
local PurgatoryTableHelper = require "ProceStates/Game/PurgatoryTableHelper"
local M = class()

local YiManEffectConfig = {
    [1] = {
        effect_name = "ShouPaiFX_1",
        private_count = 1,
        effect_pos = {x = 0,y = 0,z = 0},
    },
    [4] = {
        effect_name = "ShouPaiFX_4",
        private_count = 4,
        effect_pos = {x = 0.063,y = 0,z = -0.0057},
    },
    [7] = {
        effect_name = "ShouPaiFX_7",
        private_count = 7,
        effect_pos = {x = 0.13,y = 0,z = -0.0049},
    },
    [10] = {
        effect_name = "ShouPaiFX_10",
        private_count = 10,
        effect_pos = {x = 0.2,y = 0,z = -0.0058},
    },
    [13] = {
        effect_name = "ShouPaiFX_13",
        private_count = 13,
        effect_pos = {x = 0.26,y = 0,z = -0.0079},
    },
}

local gang_card_num_to_idx = {
    [1] = 1,
    [2] = 2,
    [3] = 4,
    [4] = 3,
    [5] = 6,
    [6] = 5,
    [7] = 8,
    [8] = 7,
}

function M:ctor(elemsBinder, sceneElemsBinder)
    self.uiElemsBinder = elemsBinder
    self.sceneElemsBinder = sceneElemsBinder
    self.playerChairList = {}
    self.spriteLoader = SpriteLoader.new()
    self.timerTable = TimerTable.new()
    self.isPlaceWangPai = false
    self.arrowTips = sceneElemsBinder.arrowTips
    self.cardTips = sceneElemsBinder.cardTips
    self.huCardEffect = sceneElemsBinder.rongheEffect
    self:ShowArrowTips(false)
    self:ShowTileTips(false)
    self.dong_pos = 0
    self.init_score = 25000
    self.chair_id_to_scores = {}
    self.chair_id_to_shao_ji = {}
    self.user_id_to_manguan = {}
    self.chair_id_to_initpoints = {}
    self.chair_id_directive_states = {}
    self.is_hide_lizhi = false
    self.is_pc = not csharp.Application.isMobilePlatform
    self.sceneElemsBinder.middle_top_face.onPointerClick = function()
        self:OnClickDesk()
    end


    if self.is_pc then
        for k,cmp in pairs(self.sceneElemsBinder.lizhiBoxs or {}) do
            cmp.onPointerEnter = function()
                self:OnEnterOwnerLizhiBox(k)
            end
        end
    end
 

    if self.is_pc then
        for k,cmp in pairs(self.sceneElemsBinder.lizhiBoxs or {}) do
            cmp.onPointerExit = function()
                self:OnExitOwnerLizhiBox(k)
            end
        end

    end
  
 
    self.seat_indicate_binder = CommonHelper.GetUIElemBinder(sceneElemsBinder.seat_indicate_root.gameObject)

    self.yiman_display = {
        private_count = 0,
        effect_go  = nil,
        effect_name = ""
    }

    self.lastNoLizhiOutCardPlayer = nil --上一个未立直的出牌玩家
    self.youyou_sign_flag = -1
    self.sort_card_times = 0
    self.bleed_exchange_card = false
    self.is_look_fall_down = false
    self.wait_exchane_card = false
    self.is_playing_exchange_card = false
end

function M:OnEnterOwnerLizhiBox(pos)
    if self.is_hide_lizhi then
        return
    end
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local actionCmp = game:GetComponent(EGameCmptType.ShowAction)
    local lizhi_list = actionCmp:GetAllLizhiBang()
    local look_chair_id = self:GetLookChairID()
    local player_count = self.options.player_count
    for k,item in pairs(lizhi_list or {}) do
        local idx = GameHelper.ChairIDToPosIdx(look_chair_id, item.chair_id, player_count)
        if idx == pos then
            item.obj:SetActive(false)
            break
        end
    end
end

function M:OnExitOwnerLizhiBox(pos)
    if self.is_hide_lizhi then
        return
    end
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local actionCmp = game:GetComponent(EGameCmptType.ShowAction)
    local lizhi_list = actionCmp:GetAllLizhiBang()
    local look_chair_id = self:GetLookChairID()
    local player_count = self.options.player_count

    for k,item in pairs(lizhi_list or {}) do
        local idx = GameHelper.ChairIDToPosIdx(look_chair_id, item.chair_id, player_count)
        if idx == pos then
            item.obj:SetActive(true)
            break
        end
    end
end



function M:OnClickDesk()
    if self.show_score_diff_timer == nil then
        self.show_score_diff_timer = self.timerTable:Append(self.ResetScoreAndLizhi, 5, 1, self)
        self:ShowScoreDiff(self.init_score)
        self:HideAllLizhiBang()
    else
        self.show_score_diff_timer:Stop()
        self.show_score_diff_timer = nil
        self:RestoreScore()
        self:ShowAllLizhiBang()
    end
    local eventStr = UIHelper.CreateEventKey("disparity_click");
    CommonHelper.GameFlowLog(eventStr);
end

function M:SetInitPoints(init_points)
    if init_points ~= nil then
        self.init_score = init_points
    end
end

function M:DisableBaoPaiLight(b)
    self.disable_bao_light = b
end

function M:IsExistShaoJi(chair_id)
    return self.chair_id_to_shao_ji[chair_id]
end

function M:SetExistShaoJi(chair_id, b)
    self.chair_id_to_shao_ji[chair_id] = b
end

function M:SetIsManGuan(user_id,b)
    self.user_id_to_manguan[user_id] = b
end

function M:GetIsManGuan(user_id)
    return self.user_id_to_manguan[user_id]
end

--[[
    一些房间设置，服务器下发
    is_not_pull_north
]]

function M:SetGameOptions(options, look_chair_id)
    self.options = options
    self.look_chair_id = look_chair_id
    local game_play = options.game_play
    self.game_play = game_play
    self.game_mode = options.game_mode
    if   self.game_mode  == EnumDefine.GameModeType.TaiWan then
        if LocalizationUtil.GetLanguage() == LanguageType.English then
            self.sceneElemsBinder.roundTxt.fontSize = 18
        else
            self.sceneElemsBinder.roundTxt.fontSize = 24
        end
    end
    
end

function M:HideAllHeap()
    for _, seatNode in ipairs(self.uiElemsBinder.playerNodes) do
        local elemsBinder = CommonHelper.GetUIElemBinder(seatNode)
        elemsBinder.heapNode.gameObject:SetActive(false)
        elemsBinder.heapNode3.gameObject:SetActive(false)
    end
    self.uiElemsBinder.noPaiShan:SetActive(true)
    self.uiElemsBinder.noPaiShan2:SetActive(true)
    self.uiElemsBinder.zhuomianA:SetActive(false)
    self.uiElemsBinder.zhuomianB:SetActive(false)
    self.uiElemsBinder.zhuomianA2:SetActive(false)
    self.uiElemsBinder.zhuomianB2:SetActive(false)
end

function M:ShowAllHeap()
    for _, seatNode in ipairs(self.uiElemsBinder.playerNodes) do
        local elemsBinder = CommonHelper.GetUIElemBinder(seatNode)
        elemsBinder.heapNode.gameObject:SetActive(true)
        elemsBinder.heapNode3.gameObject:SetActive(true)
    end
    self.uiElemsBinder.noPaiShan:SetActive(false)
    self.uiElemsBinder.noPaiShan2:SetActive(false)
    self.uiElemsBinder.zhuomianA:SetActive(true)
    self.uiElemsBinder.zhuomianB:SetActive(true)
    self.uiElemsBinder.zhuomianA2:SetActive(true)
    self.uiElemsBinder.zhuomianB2:SetActive(true)
end

function M:InitPlayers(look_chair_id)

    local playerNodes = self.uiElemsBinder.playerNodes
    if self.options.player_count == 3 then
        for chair_id = 1, 3 do
            local idx = GameHelper.ChairIDToPosIdx(look_chair_id, chair_id, self.options.player_count)
            self.playerChairList[chair_id] = Player.new(playerNodes[idx], chair_id, self.options.player_count, idx)
        end
    elseif self.options.player_count == 2 then
        for chair_id = 1, 2 do
            local idx = GameHelper.ChairIDToPosIdx(look_chair_id, chair_id, self.options.player_count)
            self.playerChairList[chair_id] = Player.new(playerNodes[idx], chair_id, self.options.player_count, idx)
        end
    else
        for chair_id, node in ipairs(playerNodes) do
            local idx = GameHelper.ChairIDToPosIdx(look_chair_id, chair_id)
            self.playerChairList[chair_id] = Player.new(playerNodes[idx], chair_id, self.options.player_count, idx)
        end
    end

    local default_sortmap = GameHelper.GetSortTable(1)
    for _, player in ipairs(self.playerChairList) do
        player:SetSortMap(default_sortmap)
        player:SetGamePlay(self.game_play)
        player:SetGameMode(self.game_mode)
    end
    self:SetIsShiTi(self.is_shi_ti)
    self:SetIsJinShiTi(self.is_jin_chi_ti)
end

--[[
    本地玩家的id,如果是自己玩才会有
]]
function M:SetLocalChairId(chair_id)
    self.local_chair_id = chair_id
    local player = self.playerChairList[chair_id]
    player:SetIsOper(true)
end

--[[
    观看视角的座位id
]]

function M:SetLookChairId(chair_id)
    if self.look_chair_id ~= nil then
        local prePlayer = self.playerChairList[self.look_chair_id]
        prePlayer:SetCameraLock(false)
    end
    self.look_chair_id = chair_id
    local player = self.playerChairList[chair_id]
    player:SetShowHandCard(true)
    player:SetCameraLock(true, self.uiElemsBinder.lookPrivateNode)
    self.sceneElemsBinder.arrow.localEulerAngles =  GameParam.chair_id_to_indicate_rot[chair_id]
end

function M:SetIsShareHands(b)
    self.isShareHands = b
    for _, player in ipairs(self.playerChairList) do
        player:SetIsShareHands(b)
    end
end

function M:GetIsShareHands()
    return self.isShareHands
end

function M:SetIsShiTi(b)
    self.is_shi_ti = b
    for _, player in ipairs(self.playerChairList) do
        player:SetIsShiTi(b)
    end
end

function M:SetIsJinShiTi(b)
    if b == nil then
        b = false;
    end
    self.is_jin_chi_ti = b
    for _, player in ipairs(self.playerChairList) do
        player:SetIsJinShiTi(b)
    end
end

function M:GetLocalPlayer()
    if self.local_chair_id == nil then
        logError("GetLocalPlayer local_chair_id is nil")
        return nil
    end
    return self.playerChairList[self.local_chair_id]
end

function M:GetLookPlayer()
    return self.playerChairList[self.look_chair_id]
end

--[[
    庄家
]]
function M:GetBanker()
    return self.playerChairList[self.banker]
end

function M:GetLookChairID()
    return self.look_chair_id
end

function M:GetCurOperPlayer()
    return self.curOperPlayer
end

function M:GetPlayer(chair_id)
    return self.playerChairList[chair_id]
end

function M:GetLiZhiNum()
    return self.liZhiNum
end

function M:GetPullNorthNum()
    local pull_north_num = 0
    for _, player in ipairs(self.playerChairList) do
        pull_north_num = pull_north_num + #player.northList
    end

    return pull_north_num
end

function M:GetPullYouNum()
    local pull_you_num = 0
    for _,player in ipairs(self.playerChairList) do
        pull_you_num = pull_you_num + #player.youList
    end
    return pull_you_num
end


function M:GetPlayerPullNorthNum(chair_id)
    local player = self.playerChairList[chair_id]
    return #player.northList
end

function M:GetPlayerPullYouNum(chair_id)
    local player = self.playerChairList[chair_id]
    return #player.youList
end


--[[
    本地玩家请求出牌操作后，等待服务器返回， 玩家禁止再操作
]]
function M:OnLocalPlayerReqOutCard()
    if self.curOperPlayer ~= self:GetLocalPlayer() and
     self.options.game_play ~= EnumDefine.GamePlayType.YouYou and 
     self.options.game_play ~= EnumDefine.GamePlayType.BleedMahjong 
     then
        logError("OnLocalPlayerReqOutCard")
    end
end

function M:UpdateLeftCardNum()
    self.sceneElemsBinder.leftNumTxt.text = tostring(self.leftCardNum)
end

function M:UpdateCurOper(chairID)
    for i = 1, self.options.player_count do
        local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, i, self.options.player_count)
        local lightAnimator = self.sceneElemsBinder.lightAnimators[idx]
        if i == chairID then
            self.sceneElemsBinder.lightTips[idx]:SetActive(true)
            lightAnimator.enabled = true
            lightAnimator:Play("desk_light_anim")
            lightAnimator:Update(0)
        else
            lightAnimator.enabled = false
            self.sceneElemsBinder.lightTips[idx]:SetActive(false)
        end
    end
end

function M:UpdateCurOperPlayer(chairID)
    self.curOperPlayer = self.playerChairList[chairID]
    self.curOperPlayer:UpdateYouYouZhenTingState()

end

function M:HideLightTips()
    for _, tip in ipairs(self.sceneElemsBinder.lightTips) do
        tip.gameObject:SetActive(false)
    end
end

--[[
    生成牌堆
]]
function M:SpawnHeap()
    self.sort_card_times = 0
    --牌堆(待发牌的列表)
    self.uniList = {} --万能牌列表
    self.heapList = {}
    self.baoPaiEvents = {}
    local count = GameParam.MTCount

    --血流玩法，创建万能牌4张
    if self.options.game_play == EnumDefine.GamePlayType.BleedMahjong then
        for i = 1 ,4 do
            local card = Card.new()
            card:Init(GameHelper.GetUni())
            card.disable_bao_light = self.disable_bao_light
            cache_vec3:Set(1000,1000,1000)
            card:SetPos(cache_vec3)
            table.insert(self.uniList, card)
        end
    end

    local MTSeatCount = GameParam.MTSeatCount
    local start_chair_id = self.banker
    for i = 1, count do
        local card = Card.new()
        card:Init(0)
        card.disable_bao_light = self.disable_bao_light
        local cur_chair_id = start_chair_id - math.floor(i / MTSeatCount)
        if cur_chair_id <= 0 then
            cur_chair_id = cur_chair_id + self.options.player_count 
        end

        if self.options.player_count == 2 then
            cur_chair_id = start_chair_id
        end

        local player = self.playerChairList[cur_chair_id]
        local heapNode = player:GetHeapNode()
        card:SetParent(heapNode)
        local tmpIdx = i % MTSeatCount
        cache_vec3.x = -math.floor(tmpIdx / 2) * (GameParam.MjCardW+0.001)
        
        if tmpIdx % 2 == 0 then
            cache_vec3.y = GameParam.MjCardTH
            card:UpdateCardNode(EMjTileNode.Heap, true)
        else
            cache_vec3.y = 0
            card:UpdateCardNode(EMjTileNode.Heap)
        end
        cache_vec3.z = 0
        card:SetPos(cache_vec3)
        table.insert(self.heapList, card)
    end
end

--[[
    回看時顯示牌堆
    paiShan服務器下發的牌山數組
]]
function M:UpdateHeapFlags(hand_record)
    
    local paiShan = hand_record.paiShan
    local tmp_head_idx = self.headIndex
    local wangpai_start_idx = #paiShan - GameParam.WangPaiIdx + 1
    local wangpai_end_idx = #paiShan -  2
    local is_change = true
    for _, flag in ipairs(paiShan) do
        local tmpIdx = self:Indexer(tmp_head_idx)
        local card = self.heapList[tmpIdx]
        card.netIdx = _
        tmp_head_idx = tmp_head_idx + 1
        local to_flag = flag
        --服务器是从最后一张牌开始计算的,最后7张牌，上下顺序交换
        if _ >= wangpai_start_idx and _ <= wangpai_end_idx then
            if is_change then
                to_flag = paiShan[_ + 1]
                card.netIdx = _ + 1
            else
                to_flag = paiShan[_ - 1]
                card.netIdx = _ - 1
            end
            is_change = not is_change
        end
        if card:GetFlag() == 0 then
            card:ChangeFlag(to_flag)
            card:SetIsHeapCardLoad(true)
            card:ChangeToSmallTex()
        end
    end

    tmp_head_idx = self.headIndex
    local gang_bao_idx = 1
    local gang_bao_cards
    for _, event_data in ipairs(hand_record.handEventRecord) do
        if event_data.eventType == EMjReplayEventType.SendCurrentAction then
            if event_data.data.in_card ~= 0 then
                local chair_id = hand_record.user_id_to_chair_id[event_data.userId]
                local tmpIdx
                 --需要考虑杠牌摸牌 是从后面拿
                if event_data.data.is_gang_incard then
                    local gangInCardIdx = self.dealIndex - gang_card_num_to_idx[gang_bao_idx]
                    if gangInCardIdx <= 0 then
                        gangInCardIdx = gangInCardIdx + GameParam.MTCount
                    end
                    tmpIdx = self:Indexer(gangInCardIdx)
                    gang_bao_idx = gang_bao_idx + 1
                else
                    tmpIdx = self:Indexer(tmp_head_idx)
                    tmp_head_idx = tmp_head_idx + 1
                end
                local card = self.heapList[tmpIdx]
                card:SetHeapCardChairID(chair_id)
                card.userId = event_data.userId
            end
        elseif event_data.eventType == EMjReplayEventType.GangBaoBrc then
            table.insert(self.baoPaiEvents, {index=_, cards=event_data.data.cards})
        end
    end

    --宝牌和里宝牌需要分颜色显示
    local game_start_data = hand_record.game_start_data

    local bao_num = 1
    if gang_bao_cards ~= nil then
        bao_num = bao_num + #gang_bao_cards
    end
    --寶牌顯示位置
    local bao_idx = EMjConst.BaoPaiIdx - 1--5
    if self.options.player_count == 3 and self.options.game_play ~= EnumDefine.GamePlayType.OneRoundFightLobby and  self.options.game_play ~= EnumDefine.GamePlayType.HiddenWar  then
        bao_idx = EMjConst.BaoPaiIdx_PullNorth - 1--9
    end

    --二麻没有宝牌
    if self.options.player_count == 2 then
        return
    end
    
    for i = 1, bao_num do
        local tmpIdx = self.dealIndex - bao_idx
        tmpIdx = self:Indexer(tmpIdx)
        local bao_card = self.heapList[tmpIdx]

        if i == 1 then
            bao_card:SetBaoCardType(EMjBaoCardType.BaoPaiIndicate)
        else
            bao_card:SetBaoCardType(EMjBaoCardType.GangBaoIndicate)
        end
        
        bao_idx = bao_idx + 1

        tmpIdx = self.dealIndex - bao_idx
        tmpIdx = self:Indexer(tmpIdx)
        local bao_card = self.heapList[tmpIdx]
        if i == 1 then
            bao_card:SetBaoCardType(EMjBaoCardType.BaoPai)
        else
            bao_card:SetBaoCardType(EMjBaoCardType.LiBao)
        end
        bao_idx = bao_idx + 1
    end
end

function M:RefreshGangBao(eventIndex)
    if self.is_show_heap_cards then
        local gang_bao_cards;
        for i, v in pairs(self.baoPaiEvents) do
            if eventIndex >= v.index then
                gang_bao_cards = v.cards;
            end
        end
        local bao_num = 1
        if gang_bao_cards ~= nil then
            bao_num = bao_num + #gang_bao_cards
        end
        --寶牌顯示位置
        local bao_idx = EMjConst.BaoPaiIdx - 1--5
        if self.options.player_count == 3 and self.options.game_play ~= EnumDefine.GamePlayType.OneRoundFightLobby and  self.options.game_play ~= EnumDefine.GamePlayType.HiddenWar then
            bao_idx = EMjConst.BaoPaiIdx_PullNorth - 1--9
        end
        
        if self.options.player_count == EnumDefine.PlayerCount.Two then
            return 
        end

        for i = 1, bao_num do
            local tmpIdx = self.dealIndex - bao_idx
            tmpIdx = self:Indexer(tmpIdx)
            local bao_card = self.heapList[tmpIdx]
            if i == 1 then
                bao_card:SetBaoCardType(EMjBaoCardType.BaoPaiIndicate)
            else
                bao_card:SetBaoCardType(EMjBaoCardType.GangBaoIndicate)
            end
            bao_card:ShowBaoCard(true)
            bao_idx = bao_idx + 1

            tmpIdx = self.dealIndex - bao_idx
            tmpIdx = self:Indexer(tmpIdx)
            local bao_card = self.heapList[tmpIdx]
            if i == 1 then
                bao_card:SetBaoCardType(EMjBaoCardType.BaoPai)
            else
                bao_card:SetBaoCardType(EMjBaoCardType.LiBao)
            end
            bao_card:ShowBaoCard(true)
            bao_idx = bao_idx + 1
        end
    end
end

function M:ShowHeapCards(b)
    self.is_show_heap_cards = b
    local offset_z = -0.04
    for _, card in pairs(self.heapList) do
        if b then
            local pos = card:GetPos()
            if pos.y ~= 0 then
                --需要移動到前面
                cache_vec3:Set(pos.x, 0, 0.07 + offset_z)
            else
                cache_vec3:Set(pos.x, 0, offset_z)
            end
            card.cardTrans.localPosition = cache_vec3
            card.cardTrans.localEulerAngles = cache_vec3:Set(180, 0, 0)
            local chair_id = card:GetHeapCardChairID()
            if chair_id ~= nil and self.look_chair_id == chair_id then
                card:ShowHeapInCard(true)
            else
                card:ShowHeapInCard(false)
            end
            card:ShowShadowBack()
            local bao_card_type = card:GetBaoCardType()
            if bao_card_type ~= nil then
                card:ShowBaoCard(true)
            end
        else
            local pos = card:GetPos()
            card.cardTrans.localPosition = cache_vec3:Set(pos.x, pos.y, pos.z)
            if card:GetIsBaoIndicate() then
                card.cardTrans.localEulerAngles = cache_vec3:Set(-180, 0, 0)
            else
                card.cardTrans.localEulerAngles = cache_vec3:Set(0, 0, 0)
            end
            card:ShowHeapInCard(false)
            if card.isHeapUp then
                card:ShowShadow(false)
            else
                card:ShowShadowFront()
            end
            local bao_card_type = card:GetBaoCardType()
            if bao_card_type ~= nil then
                card:ShowBaoCard(false)
            end
        end
    end 
end

--[[
    王牌与牌堆之间有间隔
]]
function M:PositionWanPai()

    local dealIndex = self.dealIndex
    local wanpai_space = GameParam.MjCardW / 2
    for i = 1, GameParam.WangPaiIdx do
        local wanpai_idx = dealIndex + GameParam.MTCount -  i
        local tmpIdx = self:Indexer(wanpai_idx)
        local card = self.heapList[tmpIdx]
        if card ~= nil then
            local pos = card.pos
            pos.x = pos.x - wanpai_space
            card:SetPos(pos)
        end
    end
end

--[[
    摸走岭上牌后，调整王牌的间隙位置
    偶数才调整
]]
function M:AdjustWanPai(gang_in_card_num)

    if self.options.player_count == 2 then
        return 
    end
    if self.options.game_mode == EnumDefine.GameModeType.TaiWan then
        return
    end

    local dealIndex = self.dealIndex
    local wanpai_space = GameParam.MjCardW / 2
    for i = GameParam.WangPaiIdx + 1, (GameParam.WangPaiIdx + gang_in_card_num) do
        local wanpai_idx = dealIndex +  GameParam.MTCount -  i
        local tmpIdx = self:Indexer(wanpai_idx)
        local card = self.heapList[tmpIdx]
        if not card.is_move_wan_pai then
            local cur_pos = card.cardTrans.localPosition
            local pos = card.pos
            pos.x = pos.x - wanpai_space
            card:SetPos(pos)
            card.is_move_wan_pai = true
            --有可能已经展示牌堆了
            cur_pos.x = cur_pos.x -wanpai_space
            card.cardTrans.localPosition = cur_pos
        end
    end
end

--[[
    由于建模固定的原因，桌面上的东南西北只能使用旋转的方式，(东的位置是固定在模型上的)
]]
local banker_to_rot = 
{
    [1] = Vector3.New(0, 0, 0),
    [2] = Vector3.New(0, -90, 0),
    [3] = Vector3.New(0, -180, 0),
    [4] = Vector3.New(0, 90, 0),
}

local banker_to_trans_pos_tab = {
    [1] = {
        [1] = 1,
        [2] = 2,
        [3] = 3,
        [4] = 4,
    },
    [2] = {
        [1] = 2,
        [2] = 3,
        [3] = 4,
        [4] = 1,
    },
    [3] = {
        [1] = 3,
        [2] = 4,
        [3] = 1,
        [4] = 2,
    },
    [4] = {
        [1] = 4,
        [2] = 1,
        [3] = 2,
        [4] = 3,
    },
}

local banker_to_trans_tiawan = {

    [1] = {
        [1] = 1,
        [2] = 2,
        [3] = 3,
        [4] = 4,
    },
    [2] = {
        [1] = 4,
        [2] = 1,
        [3] = 2,
        [4] = 3,
    },
    [3] = {
        [1] = 3,
        [2] = 4,
        [3] = 1,
        [4] = 2,
    },
    [4] = {

        [1] = 2,
        [2] = 3,
        [3] = 4,
        [4] = 1,
    }
}

function M:UpdateChangFengImg()
    if self.banker == nil or self.banker_pos_idx == nil then
        return
    end
    local lan = ""
    if LocalizationUtil.GetLanguage() == LanguageType.Korean and LocalizationUtil.GetChangTag() == 1 then
        lan = "_ko"
    elseif LocalizationUtil.GetChangTag() == 2 then
        lan = "_en"
    end
    if self.options.player_count == 3 then
        local playerType = EPlayerType.East
        local pos_trans_tab = banker_to_trans_pos_tab[self.banker_pos_idx]
        for i = 1, 4 do
            local idx = pos_trans_tab[i]
            if self.pos_tab[idx] then
                local sprite_render = self.seat_indicate_binder.seat_list[i]
                sprite_render.gameObject:SetActive(true)
                sprite_render.sprite = self.spriteLoader:Load(EResType.Atlas_Desk, "gameroom_seatname_" .. playerType..lan)
                playerType = playerType + 1
            end
        end
    elseif self.options.game_mode == EnumDefine.GameModeType.QingYiSeTrial then
        local sprite_render = self.seat_indicate_binder.seat_list[1]
        sprite_render.gameObject:SetActive(true)
        sprite_render.sprite = self.spriteLoader:Load(EResType.Atlas_Desk, "gameroom_seatname_1"..lan)
    elseif self.options.game_mode == EnumDefine.GameModeType.AK2P then
        for i, v in ipairs({1, 3}) do
            local sprite_render = self.seat_indicate_binder.seat_list[v]
            sprite_render.gameObject:SetActive(true)
            sprite_render.sprite = self.spriteLoader:Load(EResType.Atlas_Desk, "gameroom_seatname_" .. v .. lan)
        end
    elseif self.options.game_mode == EnumDefine.GameModeType.TaiWan then
        --台麻
        if self.dong_pos == nil then
            return
        end
        --东南西北绕一圈
        local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, self.dong_pos + 1, self.options.player_count)
        local seat_idx = idx - 1
        local seat_to_idxs = banker_to_trans_tiawan[self.banker_pos_idx]
        for i = 1, 4 do
            seat_idx = seat_idx + 1
            if seat_idx > 4 then
                seat_idx = 1
            end
            local truly_idx = seat_to_idxs[seat_idx]
            local suffix = truly_idx == 1 and "_black" or "_white" 
            local sprite_render = self.seat_indicate_binder.seat_list[truly_idx]
            sprite_render.gameObject:SetActive(true)
            local spr_name = string.format("gameroom_seatname_%s%s%s",i,lan,suffix)
            sprite_render.sprite = self.spriteLoader:Load(EResType.TaiwanDesk, spr_name)
        end     
    else
        local playerType = EPlayerType.East
        for i = 1, 4 do
            local sprite_render = self.seat_indicate_binder.seat_list[i]
            sprite_render.gameObject:SetActive(true)
            sprite_render.sprite = self.spriteLoader:Load(EResType.Atlas_Desk, "gameroom_seatname_" .. i..lan)
        end
    end
end
--[[
    更新当前庄家 PlayerType
    庄家都是东
]]
function M:UpdateBanker(banker, look_chair_id,dong_pos)
    self.dong_pos = dong_pos
    self.banker = banker
    for i = 1, 4 do
        self.seat_indicate_binder.seat_list[i].gameObject:SetActive(false)
        self.sceneElemsBinder.scoreNormals[i].gameObject:SetActive(false)
    end
    self.banker_pos_idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, banker, self.options.player_count)
    self.sceneElemsBinder.seat_indicate_root.localEulerAngles = banker_to_rot[self.banker_pos_idx]
    --莊家確定位置

    self.pos_tab = {}
    for chair_id, player in ipairs(self.playerChairList) do
        local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, chair_id, self.options.player_count)
        local playerType = GameHelper.ChairIDToPlayerType(banker, chair_id, self.options.player_count)
        player:SetPlayerType(playerType)
        self.sceneElemsBinder.scoreNormals[idx].gameObject:SetActive(true)
        self.pos_tab[idx] = true
    end
    self:UpdateChangFengImg();

end

function M:UpdateGameInfo(data)
    local ben_chang_num = data.ben_chang_num or data.lian_zhuang_num
    self.ben_chang_num = ben_chang_num
    local idx = GameHelper.GetRoundIdx(data.quan_feng, data.chang_ci)
    self.round_idx = idx
    if self.options.game_mode == EnumDefine.GameModeType.QingYiSeTrial then
        self.sceneElemsBinder.roundTxt.gameObject:SetActive(false)
    elseif self.options.game_mode == EnumDefine.GameModeType.Bleed then
        --一局没有场风
        if self.options.round == 3 then
            self.sceneElemsBinder.roundTxt.gameObject:SetActive(false)
        else
            self.sceneElemsBinder.roundTxt.gameObject:SetActive(true)
        end
    else
        self.sceneElemsBinder.roundTxt.gameObject:SetActive(true)
    end
    
    if self.options.game_mode == EnumDefine.GameModeType.TaiWan then
        local key = string.format("TAI_MAHJONG_GAME_START_%s",data.chang_ci)
        self.round_idx = data.chang_ci
        self.sceneElemsBinder.roundTxt.text = i18NStr[key]
    elseif self.options.game_mode == EnumDefine.GameModeType.AK2P then
        self:UpdateAK2PRoundText(data.remain_out_card_round)
    else
        self.sceneElemsBinder.roundTxt.text = i18NStr["REPLAY_VIEW_GAME_IDX_"..idx]
    end

    self.liZhiNum = data.li_zhi_bang_num or 0
    self:UpdateLiZhiTxt()
    self:UpdateZhuyiNum(data)
    self:UpdateShaCode(data.hand_cards_sha_256)
    self:UpdateCardEncode(data)
    self:UpdateManGuanState(data)
end

function M:UpdateAK2PRoundText(remain_out_card_round)
    if remain_out_card_round > 0 then
        --local round = EMjConst.AK2PAStageMaxRound - remain_out_card_round + 1
        self.sceneElemsBinder.roundTxt.text = string.format(i18NStr.act_ak_2p_xun, remain_out_card_round)
    else
        self.sceneElemsBinder.roundTxt.text = ""
    end
end

function M:UpdateGameEndInfo(data)
    if data.is_reconnect then
        if not FunctionUtil.IsLuaNil(data.game_end_data) then--游戏已经结算 服务器立直棒数据已清零 需要额外算
            self.liZhiNum = 0;
            for _, player_info in ipairs(data.players) do
                if player_info.is_li_zhi then
                    self.liZhiNum = self.liZhiNum + 1;
                end
            end
            self:UpdateLiZhiTxt()
        end
    end
end

function M:UpdateCardEncode(data)

    Event.Brocast(InternalEvt.update_card_encode,data)
end

function M:UpdateZhuyiNum(data)

    Event.Brocast(InternalEvt.game_refresh_zhuyi,data.user_info_list)
end

function M:UpdateShaCode(code)

    Event.Brocast(InternalEvt.update_sha_code,code)
end

function M:UpdateLiZhiTxt()
    --self.sceneElemsBinder.liZhiTxt.text = "x" .. self.liZhiNum
    Event.Brocast(InternalEvt.update_game_info, self.ben_chang_num, self.liZhiNum)
end

function M:UpdateManGuanState(data)
    for k,v in pairs(data.user_info_list or {}) do 
        self.user_id_to_manguan[v.user_id] = v.room_exist_man_guan
    end
    Event.Brocast(InternalEvt.big_hu_special_display)
end

function M:UpdateScore(chair_id, score,init_points)
    local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, chair_id, self.options.player_count)
    if self.sceneElemsBinder.scoreNormals[idx] ~= nil then
        self.sceneElemsBinder.scoreNormals[idx].text = score
    end
    self.chair_id_to_scores[chair_id] = score

    if init_points and self.options.game_play == EnumDefine.GamePlayType.LeisureTaiWan then
        self.chair_id_to_initpoints[chair_id] = init_points 
        self.sceneElemsBinder.scoreNormals[idx].text = score - init_points 
    end
    Event.Brocast(InternalEvt.on_bleed_income_update)
    if self.options.game_play == EnumDefine.GamePlayType.Purgatory then
        Event.Brocast(InternalEvt.on_update_player_score,chair_id,score)
    end
end


function M:GetScoreByChairId(chair_id)
   local score = self.chair_id_to_scores[chair_id]  or 0
   return score
end

--更新台麻各个玩家的停牌状态
function M:UpdateTaiWanTingState(chair_id,ting_state)


end

function M:CleanLizhiNum()
    self.liZhiNum = 0
end

--更新指令状态
function M:UpdateDirectiveState(chair_id,data)
    if data == nil then
        return
    end
    local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, chair_id, self.options.player_count)
    self.chair_id_directive_states[chair_id] = data[1]
    local aim_data = data[1]

    if aim_data then
        
        if self.look_chair_id == chair_id then
            aim_data.is_master = true
        end

        --是否有补牌？（补牌数量先不增加，播放补牌动画再增加）
        if aim_data.supply_cards_num and aim_data.supply_cards_num > 0 then
            aim_data.hand_cards_num = aim_data.hand_cards_num - aim_data.supply_cards_num
        end
        --判断某些指令是否影响ui的表现
        local effect_ui_data = {}
        for k,v in pairs(aim_data.effect_cards or {}) do
            if v.card == 4001 then
                effect_ui_data.ting_tip = true
                break
            end
        end
        Event.Brocast(InternalEvt.update_directive_effect_ui,self.look_chair_id,chair_id,effect_ui_data)   
    end
    Event.Brocast(InternalEvt.update_directive_state,idx,data[1])
end

--获取指令状态
function M:GetDirectiveStateByChairId(chair_id)
    local data = self.chair_id_directive_states[chair_id]
    return data
end

--触发指令
function M:TriggerDirective(chair_id,trigger_data)
    if trigger_data == nil then
        return
    end
    local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, chair_id, self.options.player_count)
    local data = self.chair_id_directive_states[chair_id]
    local cfg = Configuration.directive_card_config[trigger_data.card]
    local trigger_type = 0
    --暗牌打出的牌，为不明意义的牌
    if cfg.out_show_type == 2 then
       if self.look_chair_id ~= chair_id then
            data.to_effect_unknown_cards_num = data.to_effect_unknown_cards_num - 1
       else
            local rm_idx = nil
            for idx2,v in ipairs(data.to_effect_unknown_cards or {}) do
                if v.card == trigger_data.card then
                    rm_idx = idx2
                    break
                end
            end
            if rm_idx then
                table.remove(data.to_effect_unknown_cards,rm_idx)
            end
       end
    else
        local rm_idx = nil
        for idx2,v in ipairs(data.to_effect_cards or {}) do
            if v.card == trigger_data.card then
                rm_idx = idx2
                break
            end
        end
        if rm_idx then
            table.remove(data.to_effect_cards,rm_idx)
        end
    end
    --这里做数据同步处理
    Event.Brocast(InternalEvt.trigger_directive_state,self.look_chair_id,chair_id,idx,trigger_data,data)
end

--响应出指令牌
function M:ActionDirective(chair_id,atk_chair_id,action_data)

    if action_data == nil then
        return
    end
    
    --是否是第六感这张牌
    local sixth_sense = false
    if not FunctionUtil.IsLuaNil(action_data.card_info) then
        if action_data.card_info.card == 4001 then
            sixth_sense = true 
        end
    end

    --使用者
    local player = self.playerChairList[chair_id]
    if action_data then
        player:ActionDirectiveOutCard(self.look_chair_id,chair_id,EMjActionType.ActionDirective,action_data)
        --如果使用的是查看听牌信息的卡，需要弹出听牌提示
        if sixth_sense and self.look_chair_id == chair_id then
            --只有使用者的视角才显示
            UIHelper.ShowView(UIViewDef.DirectiveTingTip)
        end
        local player_state = self.chair_id_directive_states[chair_id]
        if player_state then
            local trigger_effect_type = nil
            player_state.hand_cards_num = player_state.hand_cards_num - 1
            if action_data.category == EnumDefine.Card2CardEffectType.ToEffect then
                table.insert(player_state.to_effect_cards,action_data.card_info)
                local cfg = Configuration.directive_card_config[action_data.card_info.card]
                trigger_effect_type = cfg.player_tag
            end
            --未知的卡，但对于打出的人是已知的
            if action_data.category == EnumDefine.Card2CardEffectType.ToEffectUnknow then
                if not FunctionUtil.IsLuaNil(action_data.card_info) then
                    if player_state.to_effect_unknown_cards == nil then
                        player_state.to_effect_unknown_cards = {}
                    end    
                    table.insert(player_state.to_effect_unknown_cards,action_data.card_info)             
                    local cfg = Configuration.directive_card_config[action_data.card_info.card]
                    trigger_effect_type = cfg.player_tag
                else
                    player_state.to_effect_unknown_cards_num = player_state.to_effect_unknown_cards_num + 1
                    trigger_effect_type = 4
                end
            end
            local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, chair_id, self.options.player_count)
            Event.Brocast(InternalEvt.update_directive_state,idx,player_state,nil,trigger_effect_type)
        end
        local effect_ui_data = {}
        if sixth_sense then
            effect_ui_data.ting_tip = true
            Event.Brocast(InternalEvt.update_directive_effect_ui,self.look_chair_id,chair_id,effect_ui_data)
        end
    end
    --针对的玩家
    if atk_chair_id then

        local broken_data = nil
        local trigger_effect_type = nil
        local atk_player_state = self.chair_id_directive_states[atk_chair_id]
        if action_data.to_category == EnumDefine.Card2CardEffectType.ToEffect then
            local cfg = Configuration.directive_card_config[action_data.to_card_info.card]
            trigger_effect_type = cfg.player_tag
            for idx,card_data in ipairs(atk_player_state.to_effect_cards or {}) do
                if idx == action_data.to_card_index + 1 then
                    --移除这张卡
                    table.remove(atk_player_state.to_effect_cards,idx)
                    break
                end
            end
            broken_data = {type = EnumDefine.DirBrokenType.Normal,card_data = action_data.to_card_info}
        end

        if action_data.to_category == EnumDefine.Card2CardEffectType.ToEffectUnknow then
            if self.look_chair_id == atk_chair_id then
                local cfg = Configuration.directive_card_config[action_data.to_card_info.card]
                trigger_effect_type = cfg.player_tag
                for idx,card_data in ipairs(atk_player_state.to_effect_unknown_cards or {}) do
                    if idx == action_data.to_card_index + 1 then
                        --移除这张卡
                        table.remove(atk_player_state.to_effect_unknown_cards,idx)
                        break
                    end
                end
                broken_data = {type = EnumDefine.DirBrokenType.Normal,card_data = action_data.to_card_info}
            else
                trigger_effect_type = 4
                atk_player_state.to_effect_unknown_cards_num = atk_player_state.to_effect_unknown_cards_num - 1
                broken_data = {type = EnumDefine.DirBrokenType.Normal,card_data = action_data.to_card_info}
            end
        end

        local atk_idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, atk_chair_id, self.options.player_count)
        Event.Brocast(InternalEvt.update_directive_state,atk_idx,atk_player_state,sixth_sense,trigger_effect_type,broken_data)
    end
end

--一张一张的补
function M:ReplenishDirectiveCard(chair_id,add_card_data)

    local data = self.chair_id_directive_states[chair_id]
    if data == nil or data.supply_cards_num == nil or data.supply_cards_num <= 0 then
        return
    end
    --补一张，减一张
    data.supply_cards_num = data.supply_cards_num - 1
    data.hand_cards_num = data.hand_cards_num + 1
    if self.look_chair_id == chair_id then
        --玩家手上补上指令牌
        local player = self.playerChairList[chair_id]
        player:PushDirectiveCard(self.look_chair_id,chair_id,add_card_data.card_data)
    end
    local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, chair_id, self.options.player_count)
    self.chair_id_directive_states[chair_id] = data
    Event.Brocast(InternalEvt.update_directive_state,idx,data)
end

function M:UpdateScoreDir(chair_id, score)
    local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, chair_id, self.options.player_count)
    self.sceneElemsBinder.scoreNormals[idx].text = score
end

local normal_score_color = Color(1, 224 / 255, 82 / 255, 1)
local win_score_color = Color.New(1, 110 / 255, 82 / 255, 1)
local lose_score_color = Color.New(141 / 255, 144 / 255, 159 / 255, 1)
--[[
    init_score:初始分數
]]
function M:ShowScoreDiff(init_score)

    if self.options.game_play == EnumDefine.GamePlayType.LeisureTaiWan then

        local my_init_chip = self.chair_id_to_initpoints[self.look_chair_id]
        local my_diff_score = self.chair_id_to_scores[self.look_chair_id]
        local my_score = my_diff_score - my_init_chip 

        for i = 1, self.options.player_count do
            local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, i, self.options.player_count)
            local init_chip = self.chair_id_to_initpoints[i]
            local diff_score = self.chair_id_to_scores[i] - init_chip

            if i ~= self.look_chair_id then
                local offset = diff_score - my_score 
                if my_score > diff_score then
                    self.sceneElemsBinder.scoreNormals[idx].text = "+" ..math.abs(offset)
                    self.sceneElemsBinder.scoreNormals[idx].color = win_score_color
                else
                    self.sceneElemsBinder.scoreNormals[idx].text = - offset
                    self.sceneElemsBinder.scoreNormals[idx].color = lose_score_color
                end
            end
        end
    else
        local base_score = self.chair_id_to_scores[self.look_chair_id]
        for i = 1, self.options.player_count do
            if i ~= self.look_chair_id then
                local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, i, self.options.player_count)
                local diff_score = self.chair_id_to_scores[i] - base_score
                if diff_score > 0 then
                    self.sceneElemsBinder.scoreNormals[idx].text = "+" .. diff_score
                    self.sceneElemsBinder.scoreNormals[idx].color = win_score_color
                else
                    self.sceneElemsBinder.scoreNormals[idx].text = diff_score
                    self.sceneElemsBinder.scoreNormals[idx].color = lose_score_color
                end
            end
        end
    end
end

function M:HideAllLizhiBang()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local actionCmp = game:GetComponent(EGameCmptType.ShowAction)
    local lizhi_list = actionCmp:GetAllLizhiBang()
    for k,item in pairs(lizhi_list or {}) do
        item.obj:SetActive(false)
    end
    self.is_hide_lizhi = true
end

function M:ShowAllLizhiBang()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local actionCmp = game:GetComponent(EGameCmptType.ShowAction)
    local lizhi_list = actionCmp:GetAllLizhiBang()
    for k,item in pairs(lizhi_list or {}) do
        item.obj:SetActive(true)
    end
    self.is_hide_lizhi = false
end

function  M:ResetScoreAndLizhi()
    
    self:RestoreScore()
    self:ShowAllLizhiBang()
end

function M:RestoreScore()
    for i = 1, self.options.player_count do
        local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, i, self.options.player_count)
        if self.options.game_play == EnumDefine.GamePlayType.LeisureTaiWan then
            local init_score = self.chair_id_to_initpoints[i]
            local show_score = self.chair_id_to_scores[i] - init_score
            self.sceneElemsBinder.scoreNormals[idx].text = show_score
        else
            self.sceneElemsBinder.scoreNormals[idx].text = self.chair_id_to_scores[i]
        end


        self.sceneElemsBinder.scoreNormals[idx].color = normal_score_color
    end
    if self.show_score_diff_timer ~= nil then
        self.show_score_diff_timer:Stop()
        self.show_score_diff_timer = nil
    end
end



--[[
    初始化牌堆，flag都是为0的未知牌
    牌堆直接桌子管理比较方便， 牌堆其实是还未归属的
]]
function M:InitCardHeap()
    
    self:SpawnHeap()
    -- for _, player in ipairs(self.playerChairList) do
    --     player:InitHeap(GameParam.MTSeatCount)        
    -- end
end

--[[
    宝牌指示牌
]]
function M:GetBaoCard()
    local dealIndex = self.dealIndex
    if self.options.game_mode == EnumDefine.GameModeType.QingYiSeTrial then
        return nil

    elseif self.options.game_mode == EnumDefine.GameModeType.TaiWan then
        return nil
    else
        local baoIdx = dealIndex + GameParam.MTCount - GameParam.BaoPaiIdx
        local baoCard = self.heapList[self:Indexer(baoIdx)]
        if baoCard == nil then
            logError("baoCard is nil baoIdx = %s", baoIdx)
        end
        return baoCard
    end
end

--获取牌堆中的一张牌
function M:GetPaiDuiCard()
    local tmpIdx = self:Indexer(self.headIndex)
    local card = self.heapList[tmpIdx]
    return card
end

--[[
    杠宝牌指示牌,idx为1-4张
]]
function M:GetGangBaoPai(idx)
    if idx > 4 then
        logError("GameTable GetGangBaoPai error idx:%s", idx)
    end
    local dealIndex = self.dealIndex
    local baoIdx = dealIndex + GameParam.MTCount -  GameParam.BaoPaiIdx
    local gangBaoIdx = baoIdx - (idx * 2)
    --log("gangBaoIdx = %s", gangBaoIdx)
    local gangBaoCard = self.heapList[self:Indexer(gangBaoIdx)]
    if gangBaoCard == nil then
        logError("gangBaoCard is nil gangBaoIdx = %s", gangBaoIdx)
    end
    return gangBaoCard
end

--获取所有宝牌和杠宝牌
function M:GetAllBaoPai()
    local baoPaiList = {}
    local baoCard = self:GetBaoCard()
    if baoCard ~= nil then
        table.insert(baoPaiList,baoCard)
    end
    if self.gang_bao_card ~= nil then
        for i = 1, #self.gang_bao_card do
            local gangBaoCard = self:GetGangBaoPai(i)
            table.insert(baoPaiList,gangBaoCard)
        end
    end
    return baoPaiList
end

--更新牌堆上宝牌指示牌的光效
function M:UpdateBaoPaiLight()
    local baoCard = self:GetBaoCard()
    if baoCard == nil then
        return 
    end
    if self:IsBaoPai(baoCard:GetFlag()) then
        baoCard:ShowBaoPaiLight()
    end
    if self.gang_bao_card ~= nil then
        for i = 1, #self.gang_bao_card do
            local gangBaoCard = self:GetGangBaoPai(i)
            if self:IsBaoPai(gangBaoCard:GetFlag()) then
                gangBaoCard:ShowBaoPaiLight()
            end
        end
    end
end

--[[
    王牌的最后一剁的两张牌拆开来平放
]]
function M:PlaceWangPai()
 
    if self.isPlaceWangPai then
        logError("is already place wangpai!")
        return
    end

    if self.options.game_mode == EnumDefine.GameModeType.QingYiSeTrial then
        self.isPlaceWangPai = true
        return 
    end

    if self.options.game_mode == EnumDefine.GameModeType.TaiWan then
        self.isPlaceWangPai = true
        return
    end


    self.isPlaceWangPai = true
    local dealIndex = self:GetDealIndex()
    --最后一张平移出来
    local placeIdx = dealIndex - 1
    if placeIdx <= 0 then
        placeIdx = placeIdx + GameParam.MTCount
    end
    local placeCard = self.heapList[placeIdx]
    if placeCard == nil then
        logError("placeCard is nil %s", placeIdx)
    else
        local pos = placeCard:GetPos()
        placeCard:SetPos(cache_vec3:Set(pos.x - GameParam.MjCardW, 0, pos.z))
        placeCard:ShowShadowFront()
    end
    --倒数第二张平放
    local adjustIdx = dealIndex - 2
    if adjustIdx <= 0 then
        adjustIdx = adjustIdx + GameParam.MTCount
    end
    local adjustCard = self.heapList[adjustIdx]
    if adjustCard == nil then
        logError("adjustCard is nil %s", adjustIdx)
    else
        local pos = adjustCard:GetPos()
        adjustCard:SetPos(cache_vec3:Set(pos.x, 0, pos.z))
        adjustCard:ShowShadowFront()
    end
end

--[[
    确保索引循环
]]
function M:Indexer(index)
    if index >  GameParam.MTCount then
        index = index -  GameParam.MTCount
    end
    if index <= 0 then
        index = index +  GameParam.MTCount
    end
    return index
end


-- 创建逃杀快照中的牌对象；牌组不从牌山扣张，真实牌山另按服务端数量同步。
---@return Card
function M:CreatePurgatoryCard()
    local card = Card.new()
    card:Init(0)
    -- 初始无同牌标记，首次选牌时清除标记不会覆盖禁出牌的灰色。
    card.isSign = false
    card.disable_bao_light = self.disable_bao_light
    return card
end

-- 按权威剩余数同步可见牌山，既适用于开局，也适用于重连。
---@param left number
function M:SetPurgatoryWallLeft(left)
    local consumed = PurgatoryTableHelper.GetConsumedWallCount(GameParam.MTCount, GameParam.WangPaiIdx, left)
    for index = self.purgatoryWallConsumed + 1, consumed do
        local card = self:DealFromHeap()
        card:Release()
    end
    self.purgatoryWallConsumed = consumed
    self.leftCardNum = left
    self:UpdateLeftCardNum()
end

--[[
    --发牌,从牌堆中发一张牌出来
]]
function M:DealFromHeap(is_gang_incard)
    local tmpIdx
    local is_qingyise = self.options.game_mode == EnumDefine.GameModeType.QingYiSeTrial
    local is_taiwan = self.options.game_mode == EnumDefine.GameModeType.TaiWan
    local is_youyou = self.options.game_play == EnumDefine.GamePlayType.YouYou
    local is_bleed = self.options.game_play == EnumDefine.GamePlayType.BleedMahjong

    if is_bleed and #self.uniList > 0 and (not is_gang_incard) then
        --万能牌必须会被拿完
        local card = self.uniList[1]
        table.remove(self.uniList,1)
        return card
    end

    if is_gang_incard and (not is_qingyise) and (not is_taiwan) and (not is_youyou) then
        local dealIndex = self.dealIndex

        --local gangInCardIdx = dealIndex + GameParam.MTCount -  GameParam.WangPaiIdx - self.gangInCardIdx
        --杠牌从最后一张牌拿出来
        self.gangInCardIdx = self.gangInCardIdx + 1
        -- if not self.options.is_not_pull_north then
        --     --拔北翻宝牌 倒数第五张为首个宝牌指示牌
        -- else
        --     --倒数第三张为首个宝牌指示牌
        -- end
        local gangInCardIdx = dealIndex - gang_card_num_to_idx[self.gangInCardIdx]
        if gangInCardIdx <= 0 then
            gangInCardIdx = gangInCardIdx + GameParam.MTCount
        end
        tmpIdx = self:Indexer(gangInCardIdx)
        if self.gangInCardIdx % 2 == 0 then
            self:AdjustWanPai(self.gangInCardIdx)
        end
    else
        tmpIdx = self:Indexer(self.headIndex)
        self.headIndex = self.headIndex + 1
    end


    local card = self.heapList[tmpIdx]
    if card == nil then
        logError("card is nil tmpIdx = %s, headIndex = %s", tmpIdx, self.headIndex)
    end
    self.heapList[tmpIdx] = nil
    return card
end

--[[
    转换为牌堆，牌堆是顺时针方向放置的
]]
local chair_id_to_heap_4 = {
    [1] = 1,
    [2] = 4,
    [3] = 3,
    [4] = 2
}

local chair_id_to_heap_3 = {
    [1] = 1,
    [2] = 3,
    [3] = 2,
}

local chair_id_to_heap_2 = {
    [1] = 1,
    [2] = 2,
}


function M:GetDealIndex()
    if self.dealIndex ~= nil then
        return self.dealIndex
    end
    local player_count = self.options.player_count
    local chair_id_to_heap = chair_id_to_heap_4
    if player_count == 3 then
        chair_id_to_heap = chair_id_to_heap_3
    end
    if player_count == 2 then
        chair_id_to_heap = chair_id_to_heap_2
    end
    local dice = self.dice1 + self.dice2 + self.dice3
    dice = dice % player_count
    if dice == 0 then
        dice = player_count
    end
    local startHeap = chair_id_to_heap[dice]
    if player_count == 2 then
        self.dealIndex = 0 
    else
        --从第dice剁开始
        self.dealIndex = (startHeap - 1) * GameParam.MTSeatCount + ((self.dice1 + self.dice2 + self.dice3) * 2)
    end
    return self.dealIndex
end

--[[
    打骰子表示开始游戏
    banker:庄家
    dice:骰子
    handCards:手牌
]]
function M:InitGame(dice1, dice2,dice3, handCards)
    if self.options.game_play == EnumDefine.GamePlayType.Purgatory then
        ---@type number
        self.purgatoryWallConsumed = 0
    end
    self.handCards = handCards
    self.seventeenHandCards = {}
    --播放打色子动画
    dice3 = dice3 or 0  
    local banker = self.banker
    local dice = dice1 + dice2 + dice3 
    self.dice1 = dice1
    self.dice2 = dice2
    self.dice3 = dice3 

    --开始发牌的牌堆位置(从庄家开始数)
    --庄家开始逆时针数
    local startSeat = banker + (dice % (EMjSeatType.MAX + 1))
    if startSeat > EMjSeatType.MAX then
        startSeat = startSeat - EMjSeatType.MAX
    end
    local dealIndex = self:GetDealIndex()
    self.dealIndex = dealIndex
    self.headIndex = self:Indexer(dealIndex)

    --logWarn("start game startSeat = %s, dealInex:%s, headIndex:%s", startSeat, dealIndex, self.headIndex)
    --self.endIndex = self:Indexer(dealIndex - 1)

    --发牌动画
    self.leftCardNum = self:GetCurCardNum()
    self:UpdateLeftCardNum()
    self:ReSetBleedExchangeNode()
end

function M:GetCurCardNum()
    if self.options.game_play == EnumDefine.GamePlayType.Purgatory then
        return self.purgatoryInitialLeft
    end
    if self.options.game_mode == EnumDefine.GameModeType.QingYiSeTrial then
       return GameParam.MTCount - 13 * self.options.player_count - 1
    elseif self.options.game_mode == EnumDefine.GameModeType.TaiWan then
       return GameParam.MTCount - 16 * self.options.player_count - 1
    elseif self.options.game_mode == EnumDefine.GameModeType.Seventeen then
        return GameParam.MTSeventeenPlayCount * self.options.player_count
    elseif self.options.game_mode == EnumDefine.GameModeType.YouYou then
       return GameParam.MTCount - 22 - 14 - 13 * (self.options.player_count - 1)
    elseif self.options.game_mode == EnumDefine.GameModeType.Bleed then
        return GameParam.MTCount - 13 * self.options.player_count - 1 - 2 * 7 + 4
    elseif self.options.game_mode == EnumDefine.GameModeType.Hidden then
        return GameParam.MTCount - 12 * self.options.player_count - 1 - 2 * 7
    else
        return GameParam.MTCount - 13 * self.options.player_count - 1 - 2 * 7
    end
end

function M:OnDealEnd(start_data)
     --手牌上的宝牌启用刷光特效
     if start_data.bao_pai_card  then
        if self.options.game_mode == EnumDefine.GameModeType.QingYiSeTrial or self.options.game_mode == EnumDefine.GameModeType.TaiWan then
            self.bao_pai_card = -1
        else
            self.bao_pai_card = GameHelper.IndicateToBaoPai(start_data.bao_pai_card & 0xFF, self.options.player_count, self.options.game_mode)
        end
     end
    --发牌完毕
     for _, player in ipairs(self.playerChairList) do
        player:OnDealEnd(self.bao_pai_card) 
     end

    --指令战：刷新更多宝牌
    local command_game_info = GameHelper.GetCommandGameInfo(start_data)
    
    if command_game_info and command_game_info.show_gang_bao_card then
        for k,flag in ipairs(command_game_info.show_gang_bao_card or {}) do
            local bao_card = GameHelper.IndicateToBaoPai(flag & 0xFF, self.options.player_count, self.options.game_mode)
            if self.gang_bao_card == nil then
                self.gang_bao_card = {}
            end
            if self.gang_indicate_card == nil then
                self.gang_indicate_card = {}
            end
            self.gang_bao_card[k] = bao_card
            self.gang_indicate_card[k] = bao_card
            for _,player in ipairs(self.playerChairList or {}) do
                player:OnDealEnd(bao_card) 
            end
        end
    end

     --庄家开始出牌
    self.curOperPlayer = self.playerChairList[self.banker]
    self.curOperPlayer:SetPlayerState(EPlayerState.Thinking)
end

--[[
    赤宝牌，正常宝牌，里宝牌，杠宝牌，杠里宝牌
]]
function M:IsBaoPai(flag)
    --赤宝牌
    if GameHelper.IsChiBaoPai(flag) then
        return true
    end

    --悠牌宝牌是他本身
    if GameHelper.IsYouCard(self.bao_pai_card) then
        if self.bao_pai_card == flag then
            return true
        end
    end

    local realFlag = flag & 0xFF
    --正常宝牌
    if realFlag == self.bao_pai_card then
        return true
    end
    --杠宝牌
    if self.gang_bao_card == nil then
        return false
    end

    for _, card in ipairs(self.gang_bao_card) do
        if GameHelper.IsYouCard(card) then
            if card == flag then
                return true
            end
        else
            if realFlag == card then
                return true
            end
        end
    end
end

--[[
    是否是新张
]]
function M:IsNewCard(out_card)
    local realFlag = out_card:GetRealFlag()
    for _, player in ipairs(self.playerChairList) do
        for __, card in ipairs(player.outCardList) do
            if out_card ~= card and realFlag == card:GetRealFlag() then
                return false
            end
        end
    end

    return true
end

--[[
    强制同步下宝牌刷关同步
]]
function M:SyncBaoPaiLight()
    --更新下新的宝牌光效
    for _, player in ipairs(self.playerChairList) do
        for _, card in ipairs(player.privateList) do
            if self:IsBaoPai(card:GetFlag()) then
                if card.lightGo ~= nil then
                    GameModules.EffectMgr:SyncMJLightAnimatorTime(card.lightGo)
                end
            end
        end
        for _, card in ipairs(player.privateListSeventeen) do
            if self:IsBaoPai(card:GetFlag()) then
                if card.lightGo ~= nil then
                    GameModules.EffectMgr:SyncMJLightAnimatorTime(card.lightGo)
                end
            end
        end
        for _, card in ipairs(player.publicList) do
            if self:IsBaoPai(card:GetFlag()) then
                if card.lightGo ~= nil then
                    GameModules.EffectMgr:SyncMJLightAnimatorTime(card.lightGo)
                end
            end
        end
        for _, card in ipairs(player.discardList) do
            if self:IsBaoPai(card:GetFlag()) then
                if card.lightGo ~= nil then
                    GameModules.EffectMgr:SyncMJLightAnimatorTime(card.lightGo)
                end
            end
        end
    end
end

function M:SeventeenNextPlayer(chair_id)
    local player = self.playerChairList[chair_id]
    if self.curOperPlayer ~= nil and self.lastAction ~= nil then
        logWarn("Table Draw self.curOperPlayer is not nil")
    end
    self.curOperPlayer = self.playerChairList[chair_id]
    self.curOperPlayer:SetPlayerState(EPlayerState.Thinking)
    self.curOperPlayer:UpdateZhenTingOnAction(EMjActionType.ActionDrawCard)

    self:UpdateCurOper(chair_id)
    self:ShowTileTips(false)
    --self:CheckPlayerPrivateCount(player)
    --self:CheckPlayerHandCardHasAbnormal(player)
end

--[[
    服务器下发一张摸牌
    玩家
    牌
]]
function M:Draw(chair_id, flag, is_gang_incard)
    --从岭上摸牌
    local card = self:DealFromHeap(is_gang_incard)
    if flag ~= nil and flag ~= 0 then
        card:ChangeFlag(flag)
        if self:IsBaoPai(flag) then
            card:ShowBaoPaiLight()
            self:SyncBaoPaiLight()
        end
    end
    self.is_gang_incard = is_gang_incard
    local player = self.playerChairList[chair_id]
    player:Draw(card, is_gang_incard)
    --容错检测，服务器下发牌了，一定是当前以及没有操作人了(当前操作人出完牌后肯定就是waiting状态了) (断线重连状态下可能不为空)
    if self.curOperPlayer ~= nil and self.lastAction ~= nil then
        logWarn("Table Draw self.curOperPlayer is not nil")
    end
    
    self.curOperPlayer = self.playerChairList[chair_id]
    self.curOperPlayer:SetPlayerState(EPlayerState.Thinking)
    self.leftCardNum = self.leftCardNum - 1
    self:UpdateLeftCardNum()
    self:UpdateCurOper(chair_id)
    self:ShowTileTips(false)
    self:CheckPlayerPrivateCount(player)
    self:CheckPlayerHandCardHasAbnormal(player)
    
    return card
end

--补花摸牌
function M:BuHuaDraw(chair_id, flag, is_gang_incard,isOpeningBuHua)
    local card = self:DealFromHeap(is_gang_incard)
    if flag ~= nil and flag ~= 0 then
        card:ChangeFlag(flag)
        if self:IsBaoPai(flag) then
            card:ShowBaoPaiLight()
            self:SyncBaoPaiLight()
        end
    end
    self.is_gang_incard = is_gang_incard
    local player = self.playerChairList[chair_id]
    player:Draw(card, is_gang_incard,isOpeningBuHua)
    self.lastBuHuaPlayer = player
    self.leftCardNum = self.leftCardNum - 1
    self:UpdateLeftCardNum()
    self:CheckPlayerPrivateCount(player)
    return card
end

function M:CheckPlayerPrivateCount(player)
  --判断手牌是否异常，如果异常直接断线重连
    if not self.is_replay  then
        local privateCount = #player.privateList
        if privateCount > (GameParam.MTInitHandCount + 1) and
           self.game_mode ~= EnumDefine.GameModeType.TaiWan and
           self.game_play ~= EnumDefine.GamePlayType.YouYou and 
           self.game_play ~= EnumDefine.GamePlayType.Seventeen and 
           self.game_mode ~= EnumDefine.GameModeType.Hiddem 
           then
            logError("private count is error %s，the gameplay is %s", privateCount,tostring(self.game_play))
            ServerConnecter.StopConnect()
            ServerConnecter.ReconnectGame()
        end
    end
end


function M:CheckPlayerHandCardHasAbnormal(player)
    if self.isReplayMode then
        return
    end
    --game end--
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game and game.is_game_start == false then
        return
    end

   --判断手牌是否有异常
   local has_abnormal = player:GetHasAbnormalCard()
   if has_abnormal and (not player.is_kai_lizhi) and (not player.isShareHands) then
      logError("player hand cards has abnormal")
      ServerConnecter.StopConnect()
      ServerConnecter.ReconnectGame()
   end
end

--[[
    出牌,playertype, flag
    index:出牌的位置
    toIndex:出牌后把最后一张牌移动到的位置
]]
function M:Play(chair_id, flag, index, toIndex, data)
    
    local playerType = GameHelper.ChairIDToPlayerType(self.banker, chair_id, self.options.player_count)
    local player = self.playerChairList[chair_id]
    local card, is_li_zhi_tag = player:Play(flag, index, toIndex, data)

    --牌打出后切换成waiting状态
    if self.game_play == EnumDefine.GamePlayType.YouYou then
        if self.curOperPlayer == nil then
            self.curOperPlayer = self.playerChairList[chair_id]
        end
    end

    if self.game_mode == EnumDefine.GameModeType.Seventeen then
        self.leftCardNum = self.leftCardNum - 1
        self:UpdateLeftCardNum()
    end

    if self.curOperPlayer ~= nil then
        self.curOperPlayer:SetPlayerState(EPlayerState.Waiting)
    else
        if not self.isReplayMode then
            logError("GameTable Play curOperPlayer is nil")
        end
    end

    --等所有玩家 action(不包括自己)
    self.curOperPlayer = nil
    card.fromPlayer = playerType
    self.curOutCard = card
    self.outCardPlayer = player
    self.lastAction = EMjActionType.ActionOutCard

    if self.game_mode == EnumDefine.GameModeType.AK2P then
        if data.is_ak_xuan_gao_ting or data.is_li_zhi then
            self.ak2pXuanGaoTingCard = card
        end
        self:ShowArrowTips(true, self.ak2pXuanGaoTingCard or card)
    else
        --悠悠麻将立直或者宣告听之后，不再sign card
       if not (self.game_play == EnumDefine.GamePlayType.YouYou) then
           self:ShowArrowTips(true, card)
       end
    end

    --未展示手牌的玩家打出来的牌需要更新下宝牌信息
    if not player.isShowHandCard then
        if self:IsBaoPai(flag) then
            card:ShowBaoPaiLight()
            self:SyncBaoPaiLight()
        end
    end
    
    Event.Brocast(InternalEvt.show_action_outcard, player, card, data, is_li_zhi_tag)

    if data.is_li_zhi and data.li_zhi_operate == EMjLiZhiOperate.KaiLiZhi then
        --开立直，需要把手牌摊开
        player:ActionKaiLiZhi(data.hand_cards, self.is_replay, flag)
        Event.Brocast(InternalEvt.show_action_kai_li_zhi, player, data)
        ---这里要处理掉所有玩家的听牌信息
        if self.is_replay then
            self:RefreshTingList(player)
        end
    end

    if not player:GetIsRealLiZhi() then
        self.lastNoLizhiOutCardPlayer = player
    end

    self.lastOutCard = card 
    return card
end

function M:SetAK2PXuanGaoTingCard(card)
    self.ak2pXuanGaoTingCard = card
end

function M:GetLastActionPlayer()
    if self.lastAction == EMjActionType.ActionOutCard then
        return self.outCardPlayer
    elseif self.lastAction == EMjActionType.ActionAnGang then
        return self.lastAnGangplayer
    elseif self.lastAction == EMjActionType.ActionBuGang then
        return self.lastBuGangPlayer
    elseif self.lastAction == EMjActionType.ActionPullNorth then
        return self.lastPullNorthPlayer
    elseif self.lastAction == EMjActionType.ActionBuHua  then
        return self.lastBuHuaPlayer
    elseif self.lastAction == EMjActionType.ActionQiangHuaHu then
        return self.lastQiangHuaHuPlayer
    elseif self.lastAction == EMjActionType.ActionPullYou then
        return self.lastPullYouPlayer
    else
        logError("GetLastActionPlayer not handle action %s", self.lastAction)
    end
end

function M:GetLastBuHuaCardFlag()
    if self.lastBuHuaPlayer == nil then
        return
    end
    local card = self.lastBuHuaPlayer:GetLastBuHuaCard()
    if card == nil then
        return
    end
    return card:GetFlag(),card
end

--获取只有一个补花的flag
function M:GetLastOneBuHuaCardFlag()
    for _, player in ipairs(self.playerChairList) do
        local hu_ls = player:GetHuaListFlag()
        if #hu_ls == 1 then
            return hu_ls[1] 
        end
    end
    return nil
end


--获取只有一张花牌的player
function M:GetLastOneBuHuaPlayer()
    for _, player in ipairs(self.playerChairList) do
        local hu_ls = player:GetHuaListFlag()
        if #hu_ls == 1 then
            return player
        end
    end
    return nil
end


--[[
    吃、碰、杠
    此处是服务器下发的操作 一定是正确的，所以不用做安全性检测了
]]
function M:Action(chair_id, data)
    --隐藏操作UI
    Event.Brocast(InternalEvt.update_action_list, nil, false)
    local chairID = chair_id
    local player = self.playerChairList[chairID]
    local actionType = data.action

    if GameHelper.IsActionChi(actionType)  then
        local lastCard = self.outCardPlayer:RemoveLastDiscardCard()
        if lastCard ~= self.curOutCard then
            logError("Acion Chi card error? lastcard:%s, cur:%s", lastCard.flag, self.curOutCard.flag)
        end
        --local outSeatType = GameHelper.ChairIDToSeatType(chairID, self.outCardPlayer:GetChairID())
        local card_list = player:ActionChi(actionType, data.card, data.move_cards_pos, self.curOutCard, data.group_cards)
        self:ShowArrowTips(false)
        self:ShowTileTips(false)
        if self.curOutCard.is_moqie_tips then
            self.curOutCard:ShowMoQieTips(false)
        end

        if not player.isShowHandCard then
            for _, card in ipairs(card_list) do
                if self:IsBaoPai(card:GetFlag()) then
                    card:ShowBaoPaiLight()
                end
            end
        end
    elseif actionType == EMjActionType.ActionPeng then
        local lastCard = self.outCardPlayer:RemoveLastDiscardCard()
        if lastCard ~= self.curOutCard or lastCard.flag ~= data.card then
            logError("Acion peng card error? lastcard:%s, cur:%s, card:%s", lastCard.flag, self.curOutCard.flag, data.card)
        end
        --local cards = {data.card, data.card}
        local outSeatType = GameHelper.PosIdxToSeatType(player:GetPosIdx(), self.outCardPlayer:GetPosIdx())
        local card_list = player:ActionPeng(data.card, data.move_cards_pos, self.curOutCard, outSeatType, data.group_cards)
        self:ShowArrowTips(false)
        self:ShowTileTips(false)
        if self.curOutCard.is_moqie_tips then
            self.curOutCard:ShowMoQieTips(false)
        end
        if not player.isShowHandCard then
            for _, card in ipairs(card_list) do
                if self:IsBaoPai(card:GetFlag()) then
                    card:ShowBaoPaiLight()
                end
            end
        end
    elseif actionType == EMjActionType.ActionMingGang then
        local lastCard = self.outCardPlayer:RemoveLastDiscardCard()
        if lastCard ~= self.curOutCard then
            logError("Acion minggang card error? lastcard:%s, cur:%s", lastCard.flag, self.curOutCard.flag)
        end
        local outSeatType = GameHelper.PosIdxToSeatType(player:GetPosIdx(), self.outCardPlayer:GetPosIdx())
        local card_list = player:ActionMingGang(data.card, data.move_cards_pos, self.curOutCard, outSeatType, data.group_cards)
        self:ShowArrowTips(false)
        self:ShowTileTips(false)
        if self.curOutCard.is_moqie_tips then
            self.curOutCard:ShowMoQieTips(false)
        end

        if not player.isShowHandCard then
            for _, card in ipairs(card_list) do
                if self:IsBaoPai(card:GetFlag()) then
                    card:ShowBaoPaiLight()
                end
            end
        end
    elseif actionType == EMjActionType.ActionAnGang then
        local card_list = player:ActionAnGang(data.card, data.move_cards_pos, data.group_cards)
        self.lastAnGangplayer = player
        if not player.isShowHandCard then
            for _, card in ipairs(card_list) do
                if self:IsBaoPai(card:GetFlag()) then
                    card:ShowBaoPaiLight()
                end
            end
        end
    elseif actionType == EMjActionType.ActionBuGang then
        local card_list = player:ActionBuGang(data.card, data.move_cards_pos)
        self.lastBuGangPlayer = player

        if not player.isShowHandCard then
            for _, card in ipairs(card_list) do
                if self:IsBaoPai(card:GetFlag()) then
                    card:ShowBaoPaiLight()
                end
            end
        end
    elseif actionType == EMjActionType.ActionZiMo then
        --自摸
        --天胡card 为0
        if data.card == 0 then
            if data.hand_cards ~= nil then
                --data.card = data.hand_cards[#data.hand_cards]
                player.lastDrawCard = player.privateList[#player.privateList]
                if player.isShowHandCard then
                    data.card = player.lastDrawCard:GetFlag()
                else
                    data.card = data.hand_cards[#data.hand_cards]
                end
            end
        else
            player.lastDrawCard = player.privateList[#player.privateList]
        end
        player:ActionZiMo(data.hand_cards, data.card)
        self:UpdateBaoCards(player)
        Event.Brocast(InternalEvt.show_action_zimo, player, data)
    elseif actionType == EMjActionType.ActionChiHu then
        --荣胡(这个包含了7抢1)
        log("the datachihu is %s",TableUtil.ToString(data))
        if self.game_mode == EnumDefine.GameModeType.TaiWan then
            local lastActionPlayer = self:GetLastActionPlayer()
            local lastAction = lastActionPlayer:GetLastAction()
            if lastAction == EMjActionType.ActionOutCard or lastAction == EMjActionType.ActionBuGang then
                --正常的吃糊
                local lastActionPlayer = self:GetLastActionPlayer()
                local lastCard = lastActionPlayer:GetLastOutCard()
                self.fangchongPlayer = lastActionPlayer
                player:ActionChiHu(data.hand_cards, lastCard,data.card)
                self:UpdateBaoCards(player)
                Event.Brocast(InternalEvt.show_action_chihu, player, lastCard, data)
            else
                local onlyHuaPlayer = self:GetLastOneBuHuaPlayer()
                if onlyHuaPlayer then
                    local lastCard = lastActionPlayer.lastDrawCard
                    self.fangchongPlayer = onlyHuaPlayer
                    player:ActionChiHu(data.hand_cards, lastCard,data.card)
                    self:UpdateBaoCards(player)
                    Event.Brocast(InternalEvt.show_action_chihu, player, lastCard, data)
                end
            end
        else

            local lastActionPlayer = self:GetLastActionPlayer()
            local lastCard = lastActionPlayer:GetLastOutCard()
            self.fangchongPlayer = lastActionPlayer
            player:ActionChiHu(data.hand_cards, lastCard,data.card)
            self:UpdateBaoCards(player)
            Event.Brocast(InternalEvt.show_action_chihu, player, lastCard, data)
        end
      
    elseif actionType == EMjActionType.ActionCheck then
        logWarn("action check .... %s", chair_id)
    elseif actionType == EMjActionType.ActionLiZhi then
        --player:ActionLiZhi(data.card, data.move_cards_pos)
        logWarn("action ActionLiZhi .... %s", chair_id)
    elseif actionType == EMjActionType.ActionEndGame then
        player:ActionGameEnd(data.hand_cards)
        self:UpdateBaoCards(player)
        self.lastEndPlayer = player
        Event.Brocast(InternalEvt.show_action_game_end, player, data)
        return
    elseif actionType == EMjActionType.ActionPullNorth then
        self.lastPullNorthPlayer = player
        local removeList = player:ActionPullNorth()
        if self:IsBaoPai(removeList[1]:GetFlag()) then
            removeList[1]:ShowBaoPaiLight()
        end
    elseif actionType == EMjActionType.ActionBuHua then
        self.lastBuHuaPlayer = player
        player:ActionBuHua({data.card},data.move_cards_pos)
    elseif actionType == EMjActionType.ActionQiangHuaHu then
        self.lastQiangHuaHuPlayer = player
        local lastCard = self.lastBuHuaPlayer:GetLastBuHuaCard()
        player:ActionQiangHuaHu(data.hand_cards,lastCard)

    elseif actionType == EMjActionType.ActionPullYou then
        --拔悠
        self.lastPullYouPlayer = player
        local removeList = player:ActionPullYou()
        if self:IsBaoPai(removeList[1]:GetFlag()) then
            removeList[1]:ShowBaoPaiLight()
        end
    elseif actionType == EMjActionType.ActionHandDrawCard then
        --摸牌

    else
        logError("not impl actionType:%s", actionType)
    end

    --容错检测，服务器下发牌了，(当前操作人出完牌后肯定就是waiting状态了)(断线重连状态下可能会有不为空的情况)
    if self.curOperPlayer ~= nil and not GameHelper.IsActionGang(actionType) and actionType ~= EMjActionType.ActionZiMo  then
        logWarn("Table Draw self.curOperPlayer is not nil")
    end

    if actionType ~= EMjActionType.ActionChiHu and actionType ~= EMjActionType.ActionZiMo then
        self.lastAction = actionType
    end
    

    --操作后等待出牌(杠操作需要等到再摸一张牌后才是自己)
    if not GameHelper.IsActionGang(actionType) and actionType ~= EMjActionType.ActionChiHu then
        self.curOperPlayer = self.playerChairList[chairID]
        self.curOperPlayer:SetPlayerState(EPlayerState.Thinking)
        self:UpdateCurOper(chairID)
    else
        self.curOperPlayer = nil
    end
end

--[[
    最后牌局结束推送手牌信息后更新下手牌的宝牌信息
]]
function M:UpdateBaoCards(player)
    if not player.isShowHandCard then
        for _, card in ipairs(player.privateList) do
            if self:IsBaoPai(card:GetFlag()) then
                card:ShowBaoPaiLight()
            end
        end
    end
end

function M:OnGangBao(cards)
    local cur_card = cards[#cards]
    for _, player in ipairs(self.playerChairList) do
        player:OnGangBao(cur_card)
    end

    self:UpdateGangBaoCards(cards)
end

function M:UpdateGangBaoCards(cards)
    if self.gang_bao_card == nil then
        self.gang_bao_card = {}
    end
    if self.gang_indicate_card == nil then
        self.gang_indicate_card = {}
    end
    for _, card in ipairs(cards) do
        self.gang_indicate_card[_] = card
        self.gang_bao_card[_] = GameHelper.IndicateToBaoPai(card, self.options.player_count, self.options.game_mode)
    end

    --更新下新的宝牌光效
    for _, player in ipairs(self.playerChairList) do
        for _, card in ipairs(player.privateList) do
            if self:IsBaoPai(card:GetFlag()) then
                card:ShowBaoPaiLight()
            end
        end
        for _, card in ipairs(player.privateListSeventeen) do
            if self:IsBaoPai(card:GetFlag()) then
                card:ShowBaoPaiLight()
            end
        end
        for _, card in ipairs(player.publicList) do
            if self:IsBaoPai(card:GetFlag()) then
                card:ShowBaoPaiLight()
            end
        end
        for _, card in ipairs(player.discardList) do
            if self:IsBaoPai(card:GetFlag()) then
                card:ShowBaoPaiLight()
            end
        end
        for _, card in ipairs(player.northList) do
            if self:IsBaoPai(card:GetFlag()) then
                card:ShowBaoPaiLight()
            end
        end
    end

    self:UpdateBaoPaiLight()
end

function M:OnLiZhiBrc(chair_id, data)
    local player = self:GetPlayer(chair_id)
    player:SetIsLiZhi(true)
    player:UpdateTingInLiZhi()
    player:SetIsShowAutoGang(data.is_auto_gang)
    self.liZhiNum = self.liZhiNum + 1
    self:UpdateLiZhiTxt()
end

function M:XuanGaoTing(chair_id,flag)
    local player = self:GetPlayer(chair_id)
    player:SetIsXuanGaoTing(flag)
end

function M:GetLeftNumByCard(flag)
    local realFlag = flag & 0xFF
    local leftNum = 4
    --去掉public 和 discard里面的数量
    for _, player in ipairs(self.playerChairList) do
        for __, card in ipairs(player.publicList) do
            if realFlag == card:GetRealFlag() then
                leftNum = leftNum - 1
            end
        end
        for __, card in ipairs(player.discardList) do
            if realFlag == card:GetRealFlag() then
                leftNum = leftNum - 1
            end
        end
    end
    --再去掉自己手牌上的
    for _, card in ipairs(self:GetLookPlayer().privateList) do
        if realFlag == card:GetRealFlag() then
            leftNum = leftNum - 1
        end
    end

    if leftNum < 0 then
        logError("GetLeftNuMByCard left:%s, flag：%s", leftNum, flag)
    end

    return leftNum
end

--[[
    振听
    舍牌振听、立直振听和同巡振听
]]
function M:IsZhengTing()
end

--[[
    箭头提示(用于出牌后)
]]
function M:ShowArrowTips(isShow, card)
    self.arrowTips.gameObject:SetActive(isShow)
    --self.cardTips.gameObject:SetActive(isShow)
    self.isShowArrowTips = isShow
    if not isShow then
        return
    end
    local worldPos = card:GetWorldPos()
    self.arrowTips.position = worldPos

    --self.cardTips.position = worldPos
    --self.cardTips.eulerAngles = card.cardTrans.eulerAngles
end

--[[
    用于其他玩家出牌后，自己受到操作消息时
]]
function M:ShowTileTips(isShow,chihu)
    self.cardTips.gameObject:SetActive(isShow)
    self.isShowTileTips = isShow
    if not isShow then
        self:PlayCardHuEffect(isShow)
        return
    end
    local card = self.lastOutCard
    if self.lastAction == EMjActionType.ActionPullNorth and self.lastPullNorthPlayer ~= nil then
        card = self.lastPullNorthPlayer:GetLastOutCard()
    end
    local worldPos = card:GetWorldPos()
    worldPos.y = 0.0268
    self.cardTips.position = worldPos
    self.cardTips.eulerAngles = card.cardTrans.eulerAngles
    if chihu ~= nil then
        --吃糊
        self:PlayCardHuEffect(isShow)
    end
end

--别人打出胡的牌时 在牌上播放特效
function M:PlayCardHuEffect(isShow)
    self.huCardEffect.gameObject:SetActive(isShow)
    if not isShow then
        return
    end
    if self.lastOutCard == nil then
        return
    end
    local card = self.lastOutCard
    local worldPos = card:GetWorldPos()
    self.huCardEffect.position = worldPos
    self.huCardEffect.eulerAngles = card.cardTrans.eulerAngles
end

function M:OnChangeTileWG()
    for _, player in ipairs(self.playerChairList) do
        for __, card in ipairs(player.privateList) do
            card:UpdateTileWG()
        end
        for __, card in ipairs(player.publicList) do
            card:UpdateTileWG()
        end
        for __, card in ipairs(player.discardList) do
            card:UpdateTileWG()
        end
        for _,card in ipairs(player.northList) do
            card:UpdateTileWG()
        end
    end
    if self.heapList ~= nil then
        for _, card in pairs(self.heapList) do
            if card ~= nil then
                card:UpdateTileWG()
            end
        end
    end
end

function M:OnChangeLanguage()
    if self.options.game_mode == EnumDefine.GameModeType.TaiWan then
        if LocalizationUtil.GetLanguage() == LanguageType.English then
            self.sceneElemsBinder.roundTxt.fontSize = 18
        else
            self.sceneElemsBinder.roundTxt.fontSize = 24
        end
        self.sceneElemsBinder.roundTxt.text = i18NStr["TAI_MAHJONG_GAME_START_"..self.round_idx]
    else
        self.sceneElemsBinder.roundTxt.text = i18NStr["REPLAY_VIEW_GAME_IDX_"..self.round_idx]
    end
end

--[[
    牌山里面形同的牌
]]
function M:SignCardsByFlag(isSign, realFlag)
    --牌山
    for _, card in pairs(self.heapList) do
        local curSign = false
        if card ~= nil then
            if isSign then
                if card:GetRealFlag() == realFlag then
                    --翻过来的牌，才需要显示
                    local dir = card.cardTrans.up
                    if dir and dir.y < 0 then
                        curSign = true
                    end
                end
            end
            card:SetIsSign(curSign)
        end
    end
end

function M:UpdateMoQieTips(is_show)
    for _, player in ipairs(self.playerChairList) do
        for __, card in ipairs(player.discardList) do
            if card:GetIsMoQie() then
                if self.options.is_not_hand_fondle == true then
                    card:ShowMoQieTips(false)
                else
                    card:ShowMoQieTips(is_show)
                end
            end
        end
        --拔北牌，也需要区分模切
        for __, card in ipairs(player.northList) do
            if card:GetIsMoQie() then
                if self.options.is_not_hand_fondle == true then
                    card:ShowMoQieTips(false)
                else
                    card:ShowMoQieTips(is_show)
                end
            end
        end
    end
end

--[[
    获取已经出现的牌数量，包括自己后上的牌
    hand_chair_id:包括的手牌
]]
function M:GetShowCardNum(flag, hand_chair_id)
    local num = 0
    local realFlag = flag & 0xFF
    for _, player in ipairs(self.playerChairList) do
        for __, card in ipairs(player.discardList) do
            if card:GetRealFlag() == realFlag then
                num = num + 1
            end
        end

        for __, card in ipairs(player.publicList) do
            if card:GetRealFlag() == realFlag then
                num = num + 1
            end
        end

        for __, card in ipairs(player.northList) do
            if card:GetRealFlag() == realFlag then
                num = num + 1
            end
        end
        if hand_chair_id ~= nil and _ == hand_chair_id then
            --自己的手牌
            for __, card in ipairs(player.privateList) do
                if card:GetRealFlag() == realFlag then
                    num = num + 1
                end
            end
        end
    end

    local baoCard = self:GetBaoCard()
    if baoCard and baoCard:GetRealFlag() == realFlag then
        num = num + 1
    end
    if self.gang_indicate_card ~= nil then
        for _, card_flag in ipairs(self.gang_indicate_card) do
            if realFlag == (card_flag & 0xFF) then
                num = num + 1
            end
        end
    end
    return num
end

function M:Release()
    for _, player in ipairs(self.playerChairList) do
        player:Release() 
    end

    if self.heapList ~= nil then
        for _, card in pairs(self.heapList) do
            if card ~= nil then
                card:Release()
            end
        end
        self.heapList = nil
        --print("SeventeenLog ----------------->>> Release", debug.traceback())
    end

    self.playerChairList = nil
    if self.spriteLoader ~= nil then
        self.spriteLoader:UnLoadAll()
        self.spriteLoader = nil
    end
    self.timerTable:Clear()

    if self.yiman_display.effect_go then
        GameModules.EffectMgr:DestroyEffectByGo(self.yiman_display.effect_go,self.yiman_display.effect_name)
    end
    --重置役满表现
    self.yiman_display = {
        private_count = 0,
        effect_go  = nil,
        effect_name = ""
    }
    self.bleed_exchange_card = false
    self.wait_exchane_card = false
    self.is_playing_exchange_card = false
end

--[[
    重置桌子
]]
function M:Reset(look_chair_id)
    for _, player in ipairs(self.playerChairList) do
        player:Release() 
    end
    if self.heapList ~= nil then
        for _, card in pairs(self.heapList) do
            if card ~= nil then
                card:Release()
            end
        end
        self.heapList = nil
        --print("SeventeenLog ----------------->>> Reset", debug.traceback())
    end

    self.is_playing_exchange_card = false
    self.wait_exchane_card = false
    self.bleed_exchange_card = false
    self.is_look_fall_down = false
    self.local_chair_id = nil
    self.look_chair_id = look_chair_id --reset val ，若show_score_diff_timer 不为nil ,RestoreScore 调用报错
    self.curOutCard = nil
    self.curOperPlayer = nil
    self.isPlaceWangPai = false
    self.dealIndex = nil
    self.lastPullNorthPlayer = nil
    self.fangchongPlayer = nil
    self.lastBuHuaPlayer = nil
    self.lastEndPlayer = nil
    self.lastQiangHuaHuPlayer = nil
    self.lastPullYouPlayer = nil
    self.lastNoLizhiOutCardPlayer = nil
    --立直棒的数量
    self.liZhiNum = 0
    --杠后摸牌的数量
    self.gangInCardIdx = 0
    self.gang_bao_card = nil
    self.gang_indicate_card = nil
    self.bao_pai_card  = nil
    self.is_gang_incard = false
    self.ak2pXuanGaoTingCard = nil
    if self.show_score_diff_timer ~= nil then
        self:RestoreScore()
    end
    self.timerTable:Clear()
    self:InitPlayers(look_chair_id)
    self:ShowArrowTips(false)
    self:ShowTileTips(false)

    if self.yiman_display.effect_go then
        self.yiman_display.effect_go:SetActive(false)
    end
end

function M:GetHeapList()
    return self.heapList
end

function M:GetLookPrivateNode()
    local uiElemsBinder = self.uiElemsBinder
    return uiElemsBinder.lookPrivateNode
end

function M:GetYiManDisplay()
    return self.yiman_display
end

function M:PlayYiManEffect(flag)
    --获取当前的手牌数量
    local look_player = self:GetLookPlayer()
    if look_player == nil or self.game_mode == EnumDefine.GameModeType.Seventeen or look_player.is_kai_lizhi then
        return
    end

    if self.is_look_fall_down then
        return
    end

    if not flag then
        local lastAction = look_player:GetLastAction()
        if lastAction ~= EMjActionType.ActionDrawCard then
            if self.yiman_display.effect_go then
                self.yiman_display.effect_go:SetActive(false)
            end
        end
        return
    end
  
    local private_count = look_player:GetPrivateCount()
    local effect_cfg = nil
    for i = private_count,1,-1 do
        effect_cfg = YiManEffectConfig[i]
        if effect_cfg then
            break
        end
    end

    if effect_cfg then
        --重新加载特效
        if self.yiman_display.private_count ~= effect_cfg.private_count then
            if self.yiman_display.effect_go then
                csharp.GameObject.DestroyImmediate(self.yiman_display.effect_go)
            end
            local pos = effect_cfg.effect_pos
            local effect_go = GameModules.EffectMgr:GetEffect(effect_cfg.effect_name)
            local game = GameModules.ProceMgr:GetCurrProce():GetGame()
            local privateNode = game.gameTable:GetLookPrivateNode()
            effect_go.transform.parent = privateNode
            effect_go.transform.localPosition = cache_vec3:Set(pos.x,pos.y,pos.z)
            effect_go.transform.localRotation = Vector3.zero
            self.yiman_display.effect_name = effect_cfg.effect_name
            self.yiman_display.effect_go = effect_go
            self.yiman_display.private_count = effect_cfg.private_count
        end

        if self.yiman_display.effect_go then
            self.yiman_display.effect_go:SetActive(true)
        end
    end
end

function M:UpdateBaoPaiDisplay()

    if self.is_replay then    
        --牌谱
        local lookPlayer = self:GetLookPlayer()
        for _, player in ipairs(self.playerChairList) do
            for _,card in ipairs(player.publicList or {}) do
                card:RefreshBaoLightDisplay()
            end
            for _,card in ipairs(player.discardList or {}) do
                card:RefreshBaoLightDisplay()
            end
            for _,card in ipairs(player.northList or {}) do
                card:RefreshBaoLightDisplay()
            end
            --展示了手牌
            if player.isShowHandCard or lookPlayer == player then
                for _,card in ipairs(player.privateList or {}) do
                    card:RefreshBaoLightDisplay()
                end
                for _,card in ipairs(player.privateListSeventeen or {}) do
                    card:RefreshBaoLightDisplay()
                end
            end
        end

        --牌山
        if self.is_show_heap_cards then
            for _,card in ipairs(self.heapList or {}) do
                card:RefreshBaoLightDisplay()
            end
        end
    else
        --其他牌桌
        for _, player in ipairs(self.playerChairList) do
            for _,card in ipairs(player.publicList or {}) do
                card:RefreshBaoLightDisplay()
            end
            for _,card in ipairs(player.discardList or {}) do
                card:RefreshBaoLightDisplay()
            end
            for _,card in ipairs(player.northList or {}) do
                card:RefreshBaoLightDisplay()
            end
        end
        local lookPlayer = self:GetLookPlayer()
        for _,card in ipairs(lookPlayer.privateList or {}) do
            card:RefreshBaoLightDisplay()
        end
        for _,card in ipairs(lookPlayer.privateListSeventeen or {}) do
            card:RefreshBaoLightDisplay()
        end
    end
end

function M:RefreshYouYouSignCard(chair_id,card_flag)

    if chair_id == nil then
        self:ShowArrowTips(false)
    end

    local find_card = nil
    for _, player in ipairs(self.playerChairList) do
        if _ == chair_id then
            find_card = player:RefreshDisCardDisableBut(card_flag)
        else
            player:RefreshDisCardDisableBut(nil)
        end
    end
    self.youyou_sign_flag = card_flag

    if find_card then     

        self:ShowArrowTips(true,find_card)
    end
end

function M:RefreshYouYouPlayerCardAble(chair_id)
    for _, player in ipairs(self.playerChairList) do
        if _ == chair_id then
            player:SetDisableAllCardsAndDown(false)
            player:SortHandCardMandatory(true)
            self.sort_card_times = self.sort_card_times + 1
            if self.sort_card_times > 1 then
                player:RepositionHandCard(false)
            end
        end
    end
end

function M:GetLastNoLiZhiOutCardFlag()
    if self.lastNoLizhiOutCardPlayer == nil then
        return nil
    end
    local card = self.lastNoLizhiOutCardPlayer:GetLastOutCard()
    if card then
        return card.flag
    end
    return nil
end

function M:GetYouYouSignFlag()
    return self.youyou_sign_flag
end

function M:SetBleedExchangeCard(flag)
    self.bleed_exchange_card = flag
end

function M:IsBleedExchange()
    return self.bleed_exchange_card
end

function M:SetIsWaitExchangeCard(flag)
    self.wait_exchane_card = flag
end

function M:IsWaitExchangeCard()
    return self.wait_exchane_card
end

--各个玩家把准备要换的牌放到待放牌节点 
function M:PlayerPrepareToExChange(swap_out_cards)

    for k,player in pairs(self.playerChairList or {}) do
        player:ReSetExchangeNode()
        player:PrepareToExChangeCards(swap_out_cards[k])
    end
    self.is_playing_exchange_card = true
end

--放倒即将要交换的牌
function M:BringDownExchangeCards()
    for k,player in pairs(self.playerChairList or {}) do
        player:BringDownExchangeCards()
    end
end

--血流玩法 顺时针或者逆时针，交换牌的动作
function M:BleedAnimExchangeDisplay(display_type)
    local uiElemsBinder = self.uiElemsBinder
    local exchangeRoot = uiElemsBinder.exchangeRoot
    exchangeRoot:DOKill()
    exchangeRoot.localRotation = Quaternion.Euler(0,0,0)
    local lookPlayer = self:GetLookPlayer()
    local t = 0.3
    if display_type == 1  then
        --顺时针
        for k,player in pairs(self.playerChairList or {}) do
            player:SetExchangeNodeToParent(exchangeRoot)
        end
        exchangeRoot:DOLocalRotateQuaternion(Quaternion.Euler(0,90,0),t)
    end

    if display_type == 2 then
        --逆时针
        for k,player in pairs(self.playerChairList or {}) do
            player:SetExchangeNodeToParent(exchangeRoot)
        end
        exchangeRoot:DOLocalRotateQuaternion(Quaternion.Euler(0,-90,0),t)
    end

    if display_type == 3 then
        --对向
        local move_mapings = {
            [1] = 3,
            [3] = 1,
            [2] = 4,
            [4] = 2,
        }
        for k,v in pairs(move_mapings or {}) do
            local player = self.playerChairList[k]
            local toPlayer = self.playerChairList[v]
            local toWorldPos = toPlayer:GetExchangeNodeWorldPos()
            player:ExchangeNodeMoveTo(toWorldPos,t)
        end
    end
end

function M:BleedExchangeCardToHand(swap_in_cards)
    -- --动画表现玩，把换的牌放在玩家手牌里
    local lookPlayer = self:GetLookPlayer()
    for k,player in pairs(self.playerChairList or {}) do
        --玩家视角
        if player == lookPlayer then
            local cards = {}
            for _,flag in pairs(swap_in_cards[k] or {}) do
                local card = player:PopExchangeCard()
                if card then
                    if flag ~= nil then
                        card:ChangeFlag(flag)
                        if self:IsBaoPai(flag) then
                            card:ShowBaoPaiLight()
                            self:SyncBaoPaiLight()
                        else
                            card:HideBaoPaiLight()
                        end
                    end
                    table.insert(cards,card)
                end
            end
            player:BleedExCardFallReady(cards,true)
        else
            if swap_in_cards[k] then
                --牌谱就有值了
                local cards = {}
                for _,flag in pairs(swap_in_cards[k] or {}) do
                    local card = player:PopExchangeCard()
                    if card then
                        if flag ~= nil then
                            card:ChangeFlag(flag)
                            if self:IsBaoPai(flag) then
                                card:ShowBaoPaiLight()
                                self:SyncBaoPaiLight()
                            else
                                card:HideBaoPaiLight()
                            end
                        end
                        table.insert(cards,card)
                    end
                end
                player:BleedExCardFallReady(cards,true)
            else
                --其他视角
                local cards = {}
                for i = 1,3 do
                    local card = player:PopExchangeCard()
                    if card then
                        table.insert(cards,card)
                    end
                end
                player:BleedExCardFallReady(cards)
            end
        end
    end
end

--撤回立直
function M:RevokeLizhi(chair_id)
    local player = self.playerChairList[chair_id]
    player:RevokeLizhi()
end

--隐藏役满动画
function M:HideYiManEffect()
    if self.yiman_display then
        if self.yiman_display.effect_go then
            self.yiman_display.effect_go:SetActive(false)
        end
    end
    self.is_look_fall_down = true
end

--还原设置
function M:ReSetBleedExchangeNode()
    self.uiElemsBinder.exchangeRoot.localRotation = Quaternion.Euler(0,0,0)
    for k,player in pairs(self.playerChairList or {}) do
        player:ReSetExchangeNode()
    end
    self.is_playing_exchange_card = false
end

function M:GetIsPlayingExchangeCard()
    return self.is_playing_exchange_card
end

function M:RefreshTingList(kai_player)
    
    local kv_flags = kai_player:GetKvPraviteCardRealFlags()
    for k,player in pairs(self.playerChairList or {}) do
        if player:GetChairID() ~= kai_player:GetChairID() then
            player:RefreshReplayKaiLizhiTingList(kv_flags)
        end
    end
end



return M