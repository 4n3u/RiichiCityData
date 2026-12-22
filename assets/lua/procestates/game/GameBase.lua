
local SimpleComponentEntity = require "Common/SimpleComponentEntity"
local EGameCmptType = require "ProceStates/Game/EGameCmptType"
local GameTable = require("ProceStates.Game.Unit.GameTable")
local M = class(SimpleComponentEntity)
local CommonHelper = CommonHelper
local csharp = csharp

local chair_id_to_camera_pos = GameParam.chair_id_to_camera_pos
local chair_id_to_camear_rot = GameParam.chair_id_to_camear_rot
local chair_id_to_rot = GameParam.chair_id_to_rot
local chair_id_to_mjtable_rot = GameParam.chair_id_to_mjtable_rot
local chair_id_to_player_rot = GameParam.chair_id_to_player_rot
local cache_vec3 = Vector3.New(0, 0, 0)


function M:SetGameQuality()
    local lv = DeviceManager.GetGameQualityLv();
    self.mainCamera.allowHDR = true;
    UnityEngine.Shader.globalMaximumLOD = 100000;
    if csharp.Application.platform == csharp.RuntimePlatform.IPhonePlayer then
        self.mainCamera.allowMSAA = true;
        if self.elemsBinder.postProcessLayer then
            self.elemsBinder.postProcessLayer.enabled = false;
        end
        if lv == EnumDefine.GameQuality.High then
            if self.elemsBinder.handLight_NoShadow then
                self.elemsBinder.handLight_NoShadow:SetActive(false);
                self.elemsBinder.handLight:SetActive(true);
            end
        elseif lv == EnumDefine.GameQuality.Medium then
            if self.elemsBinder.handLight_NoShadow then
                self.elemsBinder.handLight_NoShadow:SetActive(true);
                self.elemsBinder.handLight:SetActive(false);
            end
        else
            UnityEngine.Shader.globalMaximumLOD = 99999;
            self.mainCamera.allowMSAA = false;
            if self.elemsBinder.handLight_NoShadow then
                self.elemsBinder.handLight_NoShadow:SetActive(true);
                self.elemsBinder.handLight:SetActive(false);
            end
            if self.elemsBinder.postProcessLayer then
                self.elemsBinder.postProcessLayer.enabled = true;
                self.elemsBinder.postProcessLayer.antialiasingMode = UnityEngine.Rendering.PostProcessing.PostProcessLayer.Antialiasing.SubpixelMorphologicalAntialiasing;
                self.elemsBinder.postProcessLayer.subpixelMorphologicalAntialiasing.quality = UnityEngine.Rendering.PostProcessing.SubpixelMorphologicalAntialiasing.Quality.Low;
            end
        end
    elseif csharp.Application.platform == csharp.RuntimePlatform.Android then
        self.mainCamera.allowMSAA = true;
        UnityEngine.QualitySettings.antiAliasing = 4;
        if lv == EnumDefine.GameQuality.High then
            if self.elemsBinder.postProcessLayer then
                self.elemsBinder.postProcessLayer.enabled = false;
                self.elemsBinder.postProcessLayer.antialiasingMode = UnityEngine.Rendering.PostProcessing.PostProcessLayer.Antialiasing.FastApproximateAntialiasing;
                self.elemsBinder.postProcessLayer.fastApproximateAntialiasing.fastMode = false;
            end
            if self.elemsBinder.dynamicRays then
                self.elemsBinder.dynamicRays:SetActive(true);
            end
            if self.elemsBinder.handLight_NoShadow then
                self.elemsBinder.handLight_NoShadow:SetActive(false);
                self.elemsBinder.handLight:SetActive(true);
            end
            UnityEngine.Shader.globalMaximumLOD = 100000;
        elseif lv == EnumDefine.GameQuality.Medium then
            UnityEngine.Shader.globalMaximumLOD = 99999;
            if self.elemsBinder.postProcessLayer and FunctionUtil.IsNil(self.elemsBinder.mainCameraFXAA) then
                self.elemsBinder.postProcessLayer.enabled = false;
                self.elemsBinder.postProcessLayer.antialiasingMode = UnityEngine.Rendering.PostProcessing.PostProcessLayer.Antialiasing.FastApproximateAntialiasing;
                self.elemsBinder.postProcessLayer.fastApproximateAntialiasing.fastMode = true;
                self.elemsBinder.postProcessLayer.fastApproximateAntialiasing.keepAlpha = true;
            else
                if self.elemsBinder.mainCameraFXAA then
                    self.elemsBinder.postProcessLayer.enabled = false;
                    self.elemsBinder.mainCameraFXAA.enabled = false;
                    print("FXAA Enable");
                end
            end
            self.mainCamera.allowMSAA = true;
            UnityEngine.QualitySettings.antiAliasing = 4;
            if self.elemsBinder.handLight_NoShadow then
                self.elemsBinder.handLight_NoShadow:SetActive(false);
                self.elemsBinder.handLight:SetActive(true);
            end
            if self.elemsBinder.dynamicRays then
                self.elemsBinder.dynamicRays:SetActive(false);
            end
        else
            UnityEngine.Shader.globalMaximumLOD = 99999;
            self.mainCamera.allowMSAA = true;
            UnityEngine.QualitySettings.antiAliasing = 2;
            if self.elemsBinder.postProcessLayer then
                self.elemsBinder.postProcessLayer.enabled = false;
                self.elemsBinder.postProcessLayer.antialiasingMode = UnityEngine.Rendering.PostProcessing.PostProcessLayer.Antialiasing.FastApproximateAntialiasing;
                self.elemsBinder.postProcessLayer.fastApproximateAntialiasing.fastMode = true;
            end
            if self.elemsBinder.dynamicRays then
                self.elemsBinder.dynamicRays:SetActive(false);
            end
            if self.elemsBinder.handLight_NoShadow then
                self.elemsBinder.handLight_NoShadow:SetActive(true);
                self.elemsBinder.handLight:SetActive(false);
            end
        end
    else
        self.mainCamera.allowMSAA = true;
        if lv == EnumDefine.GameQuality.High then
            if self.elemsBinder.postProcessLayer then
                self.elemsBinder.postProcessLayer.enabled = false;
                --self.elemsBinder.postProcessLayer.antialiasingMode = UnityEngine.Rendering.PostProcessing.PostProcessLayer.Antialiasing.None;
            end
            if self.elemsBinder.handLight_NoShadow then
                self.elemsBinder.handLight_NoShadow:SetActive(false);
                self.elemsBinder.handLight:SetActive(true);
            end
        elseif lv == EnumDefine.GameQuality.Medium then
            UnityEngine.Shader.globalMaximumLOD = 99999;
            self.mainCamera.allowMSAA = false;
            if self.elemsBinder.postProcessLayer then
                self.elemsBinder.postProcessLayer.enabled = true;
                self.elemsBinder.postProcessLayer.antialiasingMode = UnityEngine.Rendering.PostProcessing.PostProcessLayer.Antialiasing.SubpixelMorphologicalAntialiasing;
                self.elemsBinder.postProcessLayer.subpixelMorphologicalAntialiasing.quality = UnityEngine.Rendering.PostProcessing.SubpixelMorphologicalAntialiasing.Quality.High;
            end
            if self.elemsBinder.handLight_NoShadow then
                self.elemsBinder.handLight_NoShadow:SetActive(true);
                self.elemsBinder.handLight:SetActive(false);
            end
        else
            UnityEngine.Shader.globalMaximumLOD = 99999;
            self.mainCamera.allowMSAA = false;
            if self.elemsBinder.postProcessLayer then
                self.elemsBinder.postProcessLayer.enabled = true;
                self.elemsBinder.postProcessLayer.antialiasingMode = UnityEngine.Rendering.PostProcessing.PostProcessLayer.Antialiasing.SubpixelMorphologicalAntialiasing;
                self.elemsBinder.postProcessLayer.subpixelMorphologicalAntialiasing.quality = UnityEngine.Rendering.PostProcessing.SubpixelMorphologicalAntialiasing.Quality.Medium;
            end
            if self.elemsBinder.handLight_NoShadow then
                self.elemsBinder.handLight_NoShadow:SetActive(true);
                self.elemsBinder.handLight:SetActive(false);
            end
        end
    end
end

function M:AdjustPerformance()
    self:SetGameQuality();
    print("SetQualityLevelallowMSAAkao ",UnityEngine.QualitySettings.antiAliasing,self.mainCamera.allowMSAA);
end

function M:SetMSAAState(enable)
    if csharp.Application.platform == csharp.RuntimePlatform.Android then
        print("SetMSAAState1 ",enable,UnityEngine.QualitySettings.antiAliasing);
        if UnityEngine.QualitySettings.antiAliasing == 4 and not FunctionUtil.IsNil(self.mainCamera)  and self.elemsBinder ~= nil  then
            print("SetMSAAState2 ",enable);
            if enable then
                self.mainCamera.allowMSAA = true;
                if self.elemsBinder.postProcessLayer then
                    self.elemsBinder.postProcessLayer.enabled = false;
                end
            else
                self.mainCamera.allowMSAA = false;
                if self.elemsBinder.postProcessLayer then
                    self.elemsBinder.postProcessLayer.enabled = true;
                    self.elemsBinder.postProcessLayer.antialiasingMode = UnityEngine.Rendering.PostProcessing.PostProcessLayer.Antialiasing.FastApproximateAntialiasing;
                    self.elemsBinder.postProcessLayer.fastApproximateAntialiasing.fastMode = true;
                end
            end
        end
    end
end

function M:Init()
    local mjTableGo = csharp.GameObject.Find("Mj_Table")
    local elemsBinder = CommonHelper.GetUIElemBinder(mjTableGo)
    local sceneRootGo = csharp.GameObject.Find("MjSceneRoot")
    local sceneElemsBinder = CommonHelper.GetUIElemBinder(sceneRootGo)
    self.elemsBinder = sceneElemsBinder
    self.mjTableGo = mjTableGo
    self.sceneRootGo = sceneRootGo
    self.mainCameraGo = csharp.GameObject.Find("MainCamera")
    self.mainCamera = self.mainCameraGo:GetComponent(typeof(csharp.Camera))
    self.mainCameraTrans = self.mainCameraGo.transform
    local LockCameraGo = csharp.GameObject.Find("LockCamera")
    self.lockCamera = LockCameraGo:GetComponent(typeof(csharp.Camera))
    self.lockCameraGo = LockCameraGo

    local BaoPaiCameraGo = csharp.GameObject.Find("BaoPaiCamera")
    self.baoPaiCamera = BaoPaiCameraGo:GetComponent(typeof(csharp.Camera))
    self.baoPaiCameraGo = BaoPaiCameraGo
    self.baoPaiCameraBinder = CommonHelper.GetUIElemBinder(BaoPaiCameraGo)
    self.baoPaiBinderList = {};


    local bao_trans_list = {}
    for idx = 1, 5 do
        local temp_go =  self.baoPaiCameraBinder.cardList[idx]
        temp_go.gameObject:SetActive(false)
        local pos = temp_go.transform.localPosition
        local rotate = temp_go.transform.rotation
        local scale = temp_go.transform.localScale
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, GameParam.MjTileResName) 
        if prefab == nil then
           return 
        end
        local cardGo = FunctionUtil.newObject(prefab, self.baoPaiCameraBinder.lookPrivateNode.transform)
        cardGo:SetActive(true)
        cardGo.transform.localPosition = pos
        cardGo.transform.localScale = scale
        cardGo.transform.rotation = rotate
        csharp.Util.SetLayer(cardGo, EMjLayer.LockMjTile)
        self.baoPaiBinderList[idx] = csharp.LuaDataBinderComp.GetOrAdd(cardGo.gameObject)
        table.insert(bao_trans_list,cardGo.transform)
    end
    self.baoPaiCameraBinder.cardList = bao_trans_list
    
    self.baoPaiCameraBinder.lookPrivateNode:SetActive(true);
    self.baoPaiCameraGo:SetActive(false);

    local MjSceneTableGo = csharp.GameObject.Find("MjTable")
    self.deskAnimator = MjSceneTableGo:GetComponent(typeof(csharp.Animator))
    self.deskAnimator.enabled = false
    self.isGameStart = false
    self.diceAnimators = {}
    self.diceAnimators[1] = sceneElemsBinder.dices[1]:GetComponent(typeof(csharp.Animator))
    self.diceAnimators[2] = sceneElemsBinder.dices[2]:GetComponent(typeof(csharp.Animator))
    self.diceAnimators[3] = sceneElemsBinder.dices[3]:GetComponent(typeof(csharp.Animator))
    self.diceAnimators[1].enabled = false
    self.diceAnimators[2].enabled = false
    self.diceAnimators[3].enabled = false
    self.is_show_all_last = false

    self.lookPrivateNode = elemsBinder.lookPrivateNode
    --平板适配下
    local is_match_with, screenRatio = DeviceManager.IsMatchWithWith()
    if is_match_with then
        --平板 以宽度适配，需要提高麻将子高度，让麻将子位于桌子上(在平台下 主相机也会调整可视化访问 让牌桌都能被看到)
        local ori_position = self.lookPrivateNode.position
        ori_position.y = ori_position.y / screenRatio.y * 1.05
    end

    sceneElemsBinder.middleGo:SetActive(false)
    for i = 1, 4 do
        sceneElemsBinder.lightAnimators[i].enabled = false
    end

    local room_data = self:GetEnterRoomData()
    self.room_game_play = room_data.options.game_play
    self.room_game_mode = room_data.options.game_mode

    self:InitLookCamera()
    self:InitGameComponents()
    self:OnResolutionChange();

    Event.AddSelfListener(self, InternalEvt.GAME_RESUME_FROM_BACKGROUND, self.OnInnerEvtGameResumeFromBg)
    Event.AddSelfListener(self, InternalEvt.on_update_select_card, self.OnUpdateSelectCard)
    Event.AddSelfListener(self, InternalEvt.on_ak_guess_card_select, self.OnAKGuessCardSelect)
    Event.AddSelfListener(self, InternalEvt.on_update_paishan_show, self.OnUpdatePaiShanShow)
    Event.AddSelfListener(self, InternalEvt.ON_CHANGE_TILE_WG, self.OnChangeTileWG)
    Event.AddSelfListener(self, InternalEvt.CHANGE_LANGUAGE, self.OnChangeLanguage)
    Event.AddSelfListener(self, InternalEvt.game_quality_change, self.OnChangeGameQuality)
    Event.AddSelfListener(self, InternalEvt.SET_TABLE_ACTIVE, self.OnSetTableActive)

    Event.AddSelfListener(self, InternalEvt.ON_RESOLUTION_CHANGE, self.OnResolutionChange)
    Event.AddSelfListener(self, InternalEvt.on_update_baopaidisplay_set, self.OnUpdateBaoPaiDisplaySet)


    self:OnUpdatePaiShanShow();
    self:AdjustPerformance()
end

function M:OnGameEndBefore()
    self:SetMSAAState(false)
end

function M:OnRoomEndBefore()
    self:SetMSAAState(false)
end

function M:OnGameStartBefore()
    self:SetMSAAState(true)
end

--初始化视角相机
function M:InitLookCamera()
        --台麻修改手牌相机视角
    if self.room_game_mode == EnumDefine.GameModeType.TaiWan or self.room_game_play == EnumDefine.GamePlayType.YouYou then
        self.lookPrivateNode.localPosition = cache_vec3:Set(-0.38,-0.23,1)
        self.lockCamera.orthographicSize = 0.28
    end  
end


function M:InitGameTable()
    
    
end

function M:InitGameComponents()


end

function M:GetRoomGamePlay()
    return self.room_game_play
end

function M:GetRoomGameMode()
    return self.room_game_mode
end

--播放可立直特效
function M:PlayCanLizhiEffect( ... )
    for _, player in ipairs(self.gameTable.playerChairList) do
        player:PlayCanLizhiEffect()
    end
end

--播放立直特效
function M:PlayCallLizhiEffect( ... )
    for _, player in ipairs(self.gameTable.playerChairList) do
        player:PlayCallLizhiEffect()
    end
end

function M:Release()
    Event.RemoveSelfListener(self)
    self:RemoveAllComponents()
    GameModules.EffectMgr:ClearAll()
    self.gameTable:Release()
end

function M:Update()
    if self.isStopUpdate then
        return
    end
    
    self:UpdateComponents()
end

function M:LateUpdate()
    if self.isStopUpdate then
        return
    end
    
    self:LateUpdateComponents()
end


function M:OnInnerEvtGameResumeFromBg(isPause)

end

function M:OnUpdatePaiShanShow()
    local proce = GameModules.ProceMgr:GetCurrProce()
    if proce == nil then
        return
    end
    local game = proce:GetGame()
    if game then
        if game.game_type == EGameType.PlayGuide then--引导
    
           if self.room_game_play == EnumDefine.GamePlayType.YouYou then
               self.gameTable:HideAllHeap()
           else
              self.gameTable:ShowAllHeap()
           end 
        elseif game.game_type == EGameType.Replay and CommonHelper.IsWatchingWindow() then--役满周榜
            self.gameTable:ShowAllHeap()
        elseif self.room_game_mode == EnumDefine.GameModeType.TaiWan 
               or self.room_game_mode == EnumDefine.GameModeType.AK2P 
               or self.room_game_play == EnumDefine.GamePlayType.YouYou
               or self.room_game_mode == EnumDefine.GameModeType.Seventeen
               then
            --台麻无牌山
            self.gameTable:HideAllHeap()
        else
            if GameParam.PaiShanShowType == EMjPaiShanType.Show then
                self.gameTable:ShowAllHeap()
            else
                self.gameTable:HideAllHeap()
            end
        end
    end
end

function M:OnUpdateSelectCard(card)
    --关闭便捷提示后 不显示同牌标记
    if not self.is_convenient_tips and self.game_type ~= EGameType.Replay then
        return
    end
    self.select_card = card
    local realFlag = card ~= nil and card:GetRealFlag() or nil
    self:UpdateSelectRealFlag(realFlag)
end

function M:OnAKGuessCardSelect(realFlag)
    self:UpdateSelectRealFlag(realFlag)
end

function M:UpdateSelectRealFlag(realFlag)
    for chair_id, player in ipairs(self.gameTable.playerChairList) do
        if realFlag ~= nil then
            local check_private = chair_id ~= self.look_chair_id and player.isShareHands
            player:SignCardsByFlag(true, realFlag,check_private)
        else
            player:SignCardsByFlag(false)
        end
    end

    if realFlag ~= nil then
        self.gameTable:SignCardsByFlag(true, realFlag)
        Event.Brocast(InternalEvt.sign_cards_inui,true,realFlag)
    else
        self.gameTable:SignCardsByFlag(false)
        Event.Brocast(InternalEvt.sign_cards_inui,false)
    end
end

function M:GetGameCamera()
    return self.mainCamera
end

function M:GetLockCamera()
    return self.lockCamera
end

function M:GetGameTable()
    return self.gameTable
end

function M:GetLookPlayer()
    return self.gameTable.playerChairList[self.look_chair_id]
end

function M:GetPlayerData(user_id)
    local curPlayer
    for _, player in ipairs(self.room_data.players) do
        if player.user.user_id == user_id then
            curPlayer = player
            break
        end
    end

    if curPlayer == nil then
        log("the user id is %s",user_id)
        logError("GetPlayerData is nil user_id:%s, room_data:%s", user_id, TableUtil.ToString({}))
    end
    return curPlayer
end

function M:GetPlayerDataByChairID(chair_id)
    local curPlayer
    for _, player in ipairs(self.room_data.players) do
        if (player.position_at + 1) == chair_id then
            curPlayer = player
            break
        end
    end
    if curPlayer == nil then
        logError("GetPlayerData is nil chair_id:%s, room_data:%s", chair_id, TableUtil.ToString(self.room_data))
    end
    return curPlayer
end

function M:GetPlayerByUserID(user_id)
    local player_data = self:GetPlayerData(user_id)
    if player_data == nil then
        return
    end
    return self.gameTable:GetPlayer(player_data.position_at + 1)
end

--[[
    根据第一局的东家 确定座位
]]
-- function M:InitFirstBanker(banker)
--     if not self.init_first_banker then
--         self.init_first_banker = true
--         GameParam.FirstBanker = banker
--         Event.Brocast(InternalEvt.on_update_first_banker)
--     end
-- end

function M:UpdateRoomData(room_data)
    local user_id = self.look_user_id
    local look_player
    for _, player in ipairs(room_data.players) do
        if player.user.user_id == user_id then
            look_player = player
            break
        end
    end

    if look_player == nil then
        logError("look_player is nil user_id:%s,data:%s", user_id, TableUtil.ToString(room_data))
    end
    
    local look_chair_id = look_player.position_at + 1
    self.look_chair_id = look_chair_id

    --:设置摄像头的位置
    --self.mainCameraTrans.localPosition = chair_id_to_camera_pos[look_chair_id]
    --self.mainCameraTrans.localEulerAngles = chair_id_to_camear_rot[look_chair_id]
    --self.elemsBinder.mjTable.localEulerAngles = chair_id_to_mjtable_rot[look_chair_id]
    if room_data.options.player_count == 3 then
        self.mjTableGo.transform.localEulerAngles = cache_vec3:Set(0, 0, 0)
    else
        --self.mjTableGo.transform.localEulerAngles = chair_id_to_player_rot[look_chair_id]
        self.mjTableGo.transform.localEulerAngles = cache_vec3:Set(0, 0, 0)
    end
    --self.elemsBinder.seat_indicate_root.localEulerAngles = chair_id_to_player_rot[look_chair_id]
    --自己视角的不需要变
    --self.lookPrivateNode.rotation = self.lookPrivateNdodeRot
    self.gameTable:SetGameOptions(room_data.options, self.look_chair_id)
    --更新分数
    for _, player in ipairs(room_data.players) do
        self.gameTable:UpdateScore(player.position_at + 1, player.hand_chips,player.init_points)
        --self.elemsBinder.scoreNormals[player.position_at + 1].text = player.hand_chips
        --self.elemsBinder.scoreLights[player.position_at + 1].text = player.hand_chips
        if self.room_data.options.is_shao_ji then
            self.gameTable:SetExistShaoJi(player.position_at + 1, true)
        end
    end

    if #room_data.players < 4 then
        self.gameTable:UpdateScore(4, 0)
    end

    --self.elemsBinder.middleGo.transform.localEulerAngles = chair_id_to_rot[look_chair_id]
    self.gameTable:SetInitPoints(room_data.options.init_points)
    --是否存在便捷提示(自建赛才有) 包括听牌的三角提示、叹号提示、宝牌的刷光效果
    local is_convenient_tips = room_data.options.is_convenient_tips
    self.is_convenient_tips = is_convenient_tips
    self.gameTable:DisableBaoPaiLight(not is_convenient_tips)
    self.gameTable:SetIsShiTi(room_data.options.is_chi_ti)
    self.gameTable:SetIsJinShiTi(room_data.options.is_jin_chi_ti)
    --self.gameTable:SetLocalChairId(self.look_chair_id)
    --self.gameTable:SetLookChairId(self.look_chair_id)
    
    --三人/四人用不同桌子
    --room_data.options.player_count = 3
    GameParam.MTCount = EMjConst.MTCount
    GameParam.MTSeatCount = EMjConst.MTSeatCount
    if room_data.options.player_count == 3 then
        self.elemsBinder.mjTable.gameObject:SetActive(false)
        self.elemsBinder.majiang_table2.gameObject:SetActive(true)
        --隐藏北
        --self.elemsBinder.setFormer:SetActive(false)
        GameParam.MTCount = EMjConst.MTCount3
        GameParam.MTSeatCount = EMjConst.MTSeatCount3
        if room_data.options.game_play == EnumDefine.GamePlayType.OneRoundFightLobby then
            GameParam.BaoPaiIdx = EMjConst.BaoPaiIdx
            GameParam.WangPaiIdx = EMjConst.WangPaiIdx

        elseif room_data.options.game_mode == EnumDefine.GameModeType.Hidden then
            --隐牌战
            GameParam.WangPaiIdx = EMjConst.WangPaiIdx
            GameParam.BaoPaiIdx = EMjConst.BaoPaiIdx
        elseif room_data.options.game_mode == EnumDefine.GameModeType.Seventeen then
            GameParam.MTCount = EMjConst.MTCount
            GameParam.BaoPaiIdx = EMjConst.BaoPaiIdx
            GameParam.WangPaiIdx = EMjConst.WangPaiIdx
        elseif room_data.options.game_mode == EnumDefine.GameModeType.YouYou then

            GameParam.MTCount = EMjConst.MTCountYouYou
            GameParam.BaoPaiIdx = EMjConst.BaoPaiIdxYouYou
            GameParam.WangPaiIdx = EMjConst.WangPaiYouYouIdx
            GameParam.MTSeatCount = EMjConst.MTSeatCountYouYou3

        else
            GameParam.BaoPaiIdx = EMjConst.BaoPaiIdx_PullNorth
            GameParam.WangPaiIdx = EMjConst.WangPaiIdx_PullNorth
        end

    elseif room_data.options.game_mode == EnumDefine.GameModeType.QingYiSeTrial then

        GameParam.MTCount = EMjConst.MTCount2
        GameParam.MTSeatCount = EMjConst.MTSeatCount2
        GameParam.BaoPaiIdx = 0
        GameParam.WangPaiIdx = 0
    elseif room_data.options.game_mode == EnumDefine.GameModeType.TaiWan then

        GameParam.MTCount = EMjConst.MTCountTaiWan
        GameParam.MTSeatCount = EMjConst.MTSeatCountTaiWan
        GameParam.BaoPaiIdx = 0
        GameParam.WangPaiIdx = 0
    elseif room_data.options.game_play == EnumDefine.GamePlayType.YouYou then
        --悠悠麻将
        GameParam.MTCount = EMjConst.MTCountYouYou
        GameParam.BaoPaiIdx = EMjConst.BaoPaiIdxYouYou
        GameParam.WangPaiIdx = EMjConst.WangPaiYouYouIdx
        GameParam.MTSeatCount = EMjConst.MTSeatCountYouYou
    else
        -- self.elemsBinder.setFormer:SetActive(true)
        GameParam.BaoPaiIdx = EMjConst.BaoPaiIdx
        GameParam.WangPaiIdx = EMjConst.WangPaiIdx
    end
    Event.Brocast(InternalEvt.on_update_shao_ji)
end

function M:UpdateLookChairId(look_chair_id)
    if self.look_chair_id == look_chair_id then
        return
    end
    for _, player_data in ipairs(self.room_data.players) do
        if (player_data.position_at + 1) == look_chair_id then
            self.look_user_id = player_data.user.user_id
        end
    end

    if self.look_chair_id ~= nil then
        local pre_player = self.gameTable.playerChairList[self.look_chair_id]
        local privateNode = pre_player:GetSrcPrivateNode()
        --需要将牌放到private节点
        local hand_count = #pre_player.privateList
        for _, card in ipairs(pre_player.privateList) do
            local pos = card:GetPos()
            card:ChangeToLockView(false)
            card:SetParent(privateNode)
            card:SetPos(cache_vec3:Set(pos.x, 0, 0))
            card:UpdateCardNode(EMjTileNode.Private)
            card:ChangeToSmallTex()
        end
        if pre_player.isShareHands then
            pre_player.isLook = false
            pre_player:SetIsShareHands(true)
        end
    end
    self.gameTable:SetLookChairId(look_chair_id)
    self.look_chair_id = look_chair_id
    local cur_player = self.gameTable.playerChairList[self.look_chair_id]
    local privateNode = cur_player.privateNode
    --需要将牌放到private节点
    local hand_count = #cur_player.privateList
    for _, card in ipairs(cur_player.privateList) do
        local pos = card:GetPos()
        card:ChangeToLockView(true)
        card:SetParent(privateNode)
        card:SetPos(cache_vec3:Set(pos.x, 0, 0))
        card:UpdateCardNode(EMjTileNode.LockNode)
        card:ChangeToNormalTex()
    end

    --self.mainCameraTrans.localPosition = chair_id_to_camera_pos[look_chair_id]
    --self.mainCameraTrans.localEulerAngles = chair_id_to_camear_rot[look_chair_id]
    --self.elemsBinder.middleGo.transform.localEulerAngles = chair_id_to_rot[look_chair_id]
    --self.elemsBinder.mjTable.localEulerAngles = chair_id_to_mjtable_rot[look_chair_id]
    self.mjTableGo.transform.localEulerAngles = chair_id_to_player_rot[look_chair_id]
    --self.elemsBinder.lightTipsRoot.localEulerAngles = chair_id_to_player_rot[look_chair_id]
    --self.elemsBinder.seat_indicate_root.localEulerAngles = chair_id_to_player_rot[look_chair_id]
    --自己视角的不需要变
    --self.lookPrivateNode.rotation = self.lookPrivateNdodeRot
end

function M:DoPlayCard(chair_id, flag, index, toIndex, data)
    return self.gameTable:Play(chair_id, flag, index, toIndex, data)
end

function M:DoAction(action_data, is_out_last_card)

    local curPlayer = self:GetPlayerData(action_data.user_id)
    if curPlayer == nil then
        logError("DoAction curPlayer is nil user_id = %s", action_data.user_id)
    end

    if action_data.move_cards_pos == Json.null then
        --log("action_data.move_cards_pos is null")
        --服务器自动摸切
        action_data.move_cards_pos = {}
    end

    if action_data.hand_cards == Json.null then
        action_data.hand_cards = nil
    end
    local room_data = self:GetEnterRoomData()
    if action_data.action == EMjActionType.ActionOutCard then
        local cur_chair_id = curPlayer.position_at + 1

        local out_card = self:DoPlayCard(cur_chair_id, action_data.card, action_data.move_cards_pos[1], action_data.move_cards_pos[2], action_data, is_out_last_card)
        if cur_chair_id == self.look_chair_id then
            Event.Brocast(InternalEvt.show_oper_cd_time, false)
        end

        self:SetIsSelectAction(false)
        --更新下其他玩家信息
       
        local last_draw_real_flag = nil
        if cur_chair_id == self.look_chair_id then
            local lookPlayer = self.gameTable:GetPlayer(self.look_chair_id)
            last_draw_real_flag = lookPlayer:GetLastDrawRealFlag()
        end

        local is_replay = self.game_type == EGameType.Replay
        for chair_id = 1, room_data.options.player_count do
            local otherPlayer = self.gameTable:GetPlayer(chair_id)
            if chair_id ~= cur_chair_id then
                --别人是否要减这张牌，需要判断摸牌是否等于出牌flag
                if is_replay then
                    otherPlayer:UpdateTingInOtherOutCard(action_data.card,true)
                else
                    if last_draw_real_flag == nil then
                        otherPlayer:UpdateTingInOtherOutCard(action_data.card,true)
                    else
                        otherPlayer:UpdateTingInOtherOutCard(action_data.card, last_draw_real_flag and last_draw_real_flag == (action_data.card & 0xFF),last_draw_real_flag) 
                    end
                end
            else
                otherPlayer:UpdateTingInOutCard(action_data.card, self.look_chair_id == chair_id)
                otherPlayer:UpdateXiangInOutCard(action_data.card)
            end
        end
        
        Event.Brocast(InternalEvt.on_out_card, cur_chair_id, action_data.card, action_data, out_card, self.look_chair_id)
        if self.select_card ~= nil then
            --看是否是当前选中的牌
            if self.select_card:GetRealFlag() == out_card:GetRealFlag() then
                out_card:SetIsSign(true)
            end
        end
    elseif action_data.action == EMjActionType.ActionAK2PGuess then
        local cur_chair_id = curPlayer.position_at + 1
        if cur_chair_id == self.look_chair_id then
            Event.Brocast(InternalEvt.show_oper_cd_time, false)
        end
        Event.Brocast(InternalEvt.on_end_guess_mahjong)
        UIHelper.ShowView(UIViewDef.AK2PGuessResult, action_data)
    else
        local cur_chair_id = curPlayer.position_at + 1
        self.gameTable:Action(cur_chair_id, action_data)
        
        for chair_id = 1, room_data.options.player_count do
            local otherPlayer = self.gameTable:GetPlayer(chair_id)
            if chair_id ~= cur_chair_id then
                otherPlayer:UpdateTingInOtherAction(action_data.action, action_data.card)
            end
        end
        Event.Brocast(InternalEvt.on_do_action_end, cur_chair_id, action_data)
        if cur_chair_id == self.look_chair_id then
            -- 连续和牌玩法在首次和牌后保留听牌提示。
            if  (self.room_data.options.game_play == EnumDefine.GamePlayType.BleedMahjong or
                self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory) then  
                local lookPlayer = self.gameTable:GetPlayer(self.look_chair_id)
                if  lookPlayer:GetHasHu() then
                    --糊过牌了，怎么都不刷新
                else
                    if action_data.action == EMjActionType.ActionChiHu or action_data.action == EMjActionType.ActionZiMo then
                        -- do something
                    else
                        Event.Brocast(InternalEvt.show_ting_tips_after_out_card, false)
                    end
                end
            else
                Event.Brocast(InternalEvt.show_ting_tips_after_out_card, false)
            end
            --隐藏操作按钮
            if action_data.action == EMjActionType.ActionChiHu or action_data.action == EMjActionType.ActionZiMo then
                Event.Brocast(InternalEvt.update_action_list, nil, false)
            end
        else
            Event.Brocast(InternalEvt.show_oper_cd_time, false)
        end
    end
    Event.Brocast(InternalEvt.on_update_recommend_out_cards,false)
end

function M:DoGameEnd(data)

    self.select_card = nil
    data.li_zhi_num = self.gameTable:GetLiZhiNum()
    data.look_chair_id = self.look_chair_id
    data.pull_north_num = self.gameTable:GetPullNorthNum()
    data.pull_you_num = self.gameTable:GetPullYouNum()

    local game_play = self.room_data.options.game_play
    local game_mode = self.room_data.options.game_mode
    local room_data = self:GetEnterRoomData()

    if data.end_type ~= EMjGameEndType.ChiHu and
       data.end_type ~= EMjGameEndType.ZiMo and 
       data.end_type ~= EMjGameEndType.QiQiangYiAndZiMoEnd and
       data.end_type ~= EMjGameEndType.QiQiangYiEnd and
       data.end_type ~= EMjGameEndType.QiQiangYiAndChiHuEnd and
       data.end_type ~= EMjGameEndType.BaXianGuoHaiEnd and
       data.end_type ~= EMjGameEndType.BaXianGuoHaiAndZiMoEnd and
       data.end_type ~= EMjGameEndType.AK2PGuessSuccess 
       then
        --流局信息
        for _, win_info in ipairs(data.win_info) do
            if FunctionUtil.IsLuaNil(win_info.fang_info) then
                win_info.fang_info = nil
            end
            if not FunctionUtil.IsLuaNil(win_info.user_cards) then
                GameHelper.SortHands(win_info.user_cards)
            else
                win_info.user_cards = nil
             end
             if not FunctionUtil.IsLuaNil(win_info.ting_card_list) and #win_info.ting_card_list > 0 then
                GameHelper.SortHands(win_info.ting_card_list)
             else
                win_info.ting_card_list = nil
             end

             --为流局满贯,需要显示手牌
             if win_info.fang_info ~= nil then
                local group_cards = {}
                local pull_north_num = 0
                local pull_you_num = 0
                if game_mode == EnumDefine.GameModeType.TaiWan then
                    for _,info in ipairs(win_info.fu_lou_list or {}) do
                        for k,flag in ipairs(info.group_cards or {}) do
                            local is_cover = info.action_type == EMjActionType.ActionAnGang
                            is_cover = is_cover and k == 1
                            table.insert(group_cards, {flag = flag, is_cover = is_cover})
                        end

                        if info.bu_gang_peng_card and info.bu_gang_peng_card ~= 0 then
                            table.insert(group_cards, {flag = info.bu_gang_peng_card, is_cover = false})
                        end
                        table.insert(group_cards, {flag = info.card, is_cover = info.action_type == EMjActionType.ActionAnGang})
                    end
                else
                    local playerData = self:GetPlayerData(win_info.user_id)
                    if playerData ~= nil then
                        local player = self.gameTable:GetPlayer(playerData.position_at + 1)
                        local player_groups = {}
                        for _, group_info in ipairs(player.groupList) do
                            if GameHelper.IsActionChi(group_info.action) then
                                GameHelper.SortCards(group_info.cards)
                            end
                            table.insert(player_groups, group_info)
                        end
                        GameHelper.SortPlayerFuLou(player_groups)
    
                        for _, group_info in ipairs(player_groups) do
                            if group_info.action == EMjActionType.ActionAnGang then
                                GameHelper.SortAnGangCards(group_info.cards)
                            end
                            for __, card in ipairs(group_info.cards) do
                                local is_cover = group_info.action == EMjActionType.ActionAnGang
                                is_cover = is_cover and (__ == 1 or __ == 4)
                                table.insert(group_cards, {flag = card:GetFlag(), is_cover = is_cover})
                            end
                        end
                        pull_north_num = self.gameTable:GetPlayerPullNorthNum(playerData.position_at + 1)
                        pull_you_num = self.gameTable:GetPlayerPullYouNum(playerData.position_at + 1)
                    end
                end
                win_info.group_cards = group_cards
                win_info.pull_north_num = pull_north_num
                win_info.pull_you_num = pull_you_num
             end
        end

        if self.room_data.options.player_count == 3 and (data.end_type == EMjGameEndType.SiFengLianDa or data.end_type == EMjGameEndType.SiJiaLiZhi) then
            --三麻需要转换下
            data.end_type = data.end_type + EMjGameEndType.SanMaStart
        end
    else
        if data.win_info ~= nil and #data.win_info >= 2 and self.gameTable.fangchongPlayer ~= nil then
            local chong_chair_id = self.gameTable.fangchongPlayer:GetChairID()
            --做一下排序
            for _, win_info in ipairs(data.win_info) do
                local playerData = self:GetPlayerData(win_info.user_id)
                local chair_id = playerData.position_at + 1
                if chong_chair_id < chair_id then
                    win_info.chong_distance = chair_id - chong_chair_id
                else
                    win_info.chong_distance = chair_id - chong_chair_id + 4
                end
            end
            table.sort(data.win_info, function(a, b)
                return a.chong_distance < b.chong_distance
            end)
        end

        for _, win_info in ipairs(data.win_info) do
            if FunctionUtil.IsLuaNil(win_info.fang_info) then
                win_info.fang_info = nil
            end
            local playerData = self:GetPlayerData(win_info.user_id)
            if playerData ~= nil then
                local player = self.gameTable:GetPlayer(playerData.position_at + 1)
                win_info.pull_north_num = self.gameTable:GetPlayerPullNorthNum(playerData.position_at + 1)
                win_info.pull_you_num =  self.gameTable:GetPlayerPullYouNum(playerData.position_at + 1)
                local group_cards = {}
                --是否是台麻
                if game_mode == EnumDefine.GameModeType.TaiWan then
                    for _,info in ipairs(win_info.fu_lou_list or {}) do
                        for k,flag in ipairs(info.group_cards or {}) do
                            local is_cover = info.action_type == EMjActionType.ActionAnGang
                            is_cover = is_cover and k == 1
                            table.insert(group_cards, {flag = flag, is_cover = is_cover})
                        end
                        if info.bu_gang_peng_card and info.bu_gang_peng_card ~= 0 then
                            table.insert(group_cards, {flag = info.bu_gang_peng_card, is_cover = false})
                        end
                        table.insert(group_cards, {flag = info.card, is_cover = info.action_type == EMjActionType.ActionAnGang})
                    end
                elseif game_mode == EnumDefine.GameModeType.AK2P then

                    local player_groups = {}

                    for _,info in ipairs(win_info.fu_lou_list or {}) do
                        local cards = {}

                        for k,flag in ipairs(info.group_cards or {}) do
                            table.insert(cards, flag)
                        end

                        if info.bu_gang_peng_card and info.bu_gang_peng_card ~= 0 then
                            table.insert(cards, info.bu_gang_peng_card)
                        end

                        table.insert(cards, info.card)

                        GameHelper.SortHands(cards)

                        table.insert(player_groups, {group_cards = cards, action = info.action_type})
                    end

                    GameHelper.SortFuLouList2(player_groups)

                    for _, group_info in ipairs(player_groups) do
                        if group_info.action == EMjActionType.ActionAnGang then
                            GameHelper.SortAnGangFlags(group_info.group_cards)
                        end
                        for __, flag in ipairs(group_info.group_cards) do
                            local is_cover = group_info.action == EMjActionType.ActionAnGang
                            is_cover = is_cover and (__ == 1 or __ == 4)
                            table.insert(group_cards, {flag = flag, is_cover = is_cover})
                        end
                    end
                else
                    local player_groups = {}
                    for _, group_info in ipairs(player.groupList) do
                        if GameHelper.IsActionChi(group_info.action) then
                            GameHelper.SortCards(group_info.cards)
                        end
    
                        table.insert(player_groups, group_info)
                    end
                    --排序
                    GameHelper.SortPlayerFuLou(player_groups)
                    for _, group_info in ipairs(player_groups) do
                        if group_info.action == EMjActionType.ActionAnGang then
                            GameHelper.SortAnGangCards(group_info.cards)
                        end
                        for __, card in ipairs(group_info.cards) do
                            local is_cover = group_info.action == EMjActionType.ActionAnGang
                            is_cover = is_cover and (__ == 1 or __ == 4)
                            table.insert(group_cards, {flag = card:GetFlag(), is_cover = is_cover})
                        end
                    end
                end

                win_info.group_cards = group_cards

                if not FunctionUtil.IsLuaNil(win_info.user_cards) then
                    GameHelper.SortHands(win_info.user_cards)
                else
                    win_info.user_cards = nil
                end

                if not CommonHelper.IsInGuide() then
                    if player.huCard == nil then
                        logError("in game end,the player hu card is nil!!!")
                        win_info.hu_card = GameHelper.GetBaiFlag()
                     else
                        win_info.hu_card = player.huCard:GetFlag()
                     end
                end

                 --番型排序
                 if not FunctionUtil.IsLuaNil(win_info.fang_info) then
                    GameHelper.SortFangInfos(win_info.fang_info)
                 else
                    win_info.fang_info = nil
                 end
                 --EPlayerType
                 win_info.playerType = GameHelper.ChairIDToPlayerType(self.banker, playerData.position_at + 1, room_data.options.player_count)

                if self.room_data.options.is_shao_ji then
                    self.gameTable:SetExistShaoJi(playerData.position_at + 1, false)
                end
                --判断有没有big hu
                local base_a = win_info.all_fu *  (2 ^ (win_info.all_fang_num + 2))
                if win_info.bash_points ~= nil then
                    base_a = win_info.bash_points
                end
                local is_big_hu = base_a >= GameParam.ManGuanNum or win_info.all_fang_num >= GameParam.YiManNum
                if is_big_hu then
                    self.gameTable:SetIsManGuan(playerData.user.user_id, true)
                end
            end
        end

        Event.Brocast(InternalEvt.big_hu_special_display)
        Event.Brocast(InternalEvt.on_update_shao_ji)
    end

    --指令战结束log
    if data then
        local command_game_info = GameHelper.GetCommandGameInfo(data)
        if command_game_info then
            local fang_list = {}
            local score_list = {}
            local effect_fang = command_game_info.affect_fang_cards
            for k,v in pairs(effect_fang or {}) do
                if v.user_id == 0 then
                    local item = {pre_card = true,data = v}
                    table.insert(score_list,item)
                else
                    local player_data = self:GetPlayerData(v.user_id)
                    if player_data then
                        local item = {origin_name = player_data.user.nickname,data = v}
                        table.insert(fang_list,item)
                    end
                end
            end
            local score_list = {}
            local effect_score = command_game_info.affect_fu_cards
            for k,v in pairs(effect_score or {}) do
                if v.user_id == 0 then
                    local item = {pre_card = true,data = v}
                    table.insert(score_list,item)
                else
                    local player_data = self:GetPlayerData(v.user_id)
                    if player_data then
                        local item = {origin_name = player_data.user.nickname,data = v}
                        table.insert(score_list,item)
                    end
                end
            end
        end
    end
end

function M:OnCMDGangBaoBrc(data)

    self.gameTable:OnGangBao(data.cards)
    self.gang_bao_cards = data
    local cards = data.cards
    local cardLen = #cards
    local lastBaoPai = cards[cardLen]
    local gangBaoCard = self.gameTable:GetGangBaoPai(cardLen)
    gangBaoCard:ChangeFlag(lastBaoPai)
    gangBaoCard:SetLocalAngles(cache_vec3:Set(-180, 0, 0))
    gangBaoCard:SetIsBaoIndicate(true)
    if self.gameTable:IsBaoPai(gangBaoCard:GetFlag()) then
        gangBaoCard:ShowBaoPaiLight()
        gangBaoCard:ChangeToSmallTex()
    end
    Event.Brocast(InternalEvt.action_gang_bao_pai_brc, data)
end

function M:IsAllLast()
    local game_start_data = self:GetGameStartData()
    local room_data = self:GetEnterRoomData()
    local cur_round = GameHelper.GetQuanFengIdx(game_start_data.quan_feng)
    
    local is_all_last = false
    if room_data.options.round == EnumDefine.RoundType.East then
        --东风战
        if cur_round == 1 and game_start_data.chang_ci == room_data.options.player_count then
            is_all_last = true
        end
    elseif room_data.options.round == EnumDefine.RoundType.South then
        --半庄
        if cur_round == 2 and game_start_data.chang_ci == room_data.options.player_count then
            is_all_last = true
        end
    end

    --段位战台麻有 all_last,后续补充
    if  room_data.options.game_play == EnumDefine.GamePlayType.TaiWanRank then
        local roundIdx = GameHelper.GetRoundIdx(game_start_data.quan_feng, game_start_data.chang_ci)
        if roundIdx >= 4 then
            is_all_last = true
        end
    else
        --非段位战台麻没有all last
        if room_data.options.game_mode == EnumDefine.GameModeType.TaiWan
        or room_data.options.game_mode == EnumDefine.GameModeType.AK2P then
            is_all_last = false
        elseif room_data.options.game_mode == EnumDefine.GameModeType.Seventeen then
            -- 十七步取服务器值
            is_all_last = game_start_data.is_all_last
        end
    end
    return is_all_last
end

function M:ShowAllLast()
    if self.is_show_all_last then
        return
    end
    local is_all_last = self:IsAllLast()
    if is_all_last then
        self.is_show_all_last = true
        Event.Brocast(InternalEvt.show_all_last)
    end
end

function M:NeedShowAllLast( ... )
    if self.is_show_all_last then
        return false
    end
    local is_all_last = self:IsAllLast()
    return is_all_last
end

function M:GetLookChairID()
    return self.look_chair_id
end

function M:HandleOfficeEnd()
    return false
end

function M:HandleGrandPrixEnd( ... )
    return false;
end

function M:HandleUserSalvage()
end

function M:HandleStageUpgrade(call_back)
    if call_back then
        call_back()
    end
end

function M:HandleLeisureStageUpgrade(call_back)
    if call_back then
        call_back()
    end
end


function M:HandleReward()


end

function M:OnChangeTileWG()
    self.gameTable:OnChangeTileWG()
end

function M:OnChangeLanguage()
    self.gameTable:OnChangeLanguage()
end

function M:IsTableHosting()
    return self.is_table_hosting
end

function M:SetTableHosting(b)
    self.is_table_hosting = b
end

function M:GetRoomEndData()
    return self.room_end_data
end

--[[
    收到cmd_game_start为true
    收到cmd_game_end设置为false
]]
function M:IsCMDGameStart()
    return self.is_game_start
end

function M:GetPlayerCount()
    return self.room_data.options.player_count
end

--[[
    在Replay切換視角的時候,不能中斷bgm播放
]]
function M:SetIsDisableBGM(b)
    self.is_disable_bgm = b
end

function M:GetIsDisableBGM()
    return self.is_disable_bgm
end

function M:ProcessPause(is_pause)
    self.is_pause = is_pause
    if is_pause then
        --弹框显示
        UIHelper.ShowView(UIViewDef.RoomPause)
    else
        UIHelper.HideView(UIViewDef.RoomPause)
    end
    Event.Brocast(InternalEvt.on_room_pause, is_pause)
end

--[[
    播放默认的游戏bgm(开局的时候)
]]
function M:PlayDefaultBGM(is_reconnect)
    if self.is_disable_bgm or is_reconnect then
        return
    end
    --local player_data = self:GetPlayerData(self.look_user_id)
    GameHelper.PlayDefaultRankBGM()
    --[[local sound_name = EnumDefine.SoundName.BGGame
    local options = self.room_data.options
    if player_data.user.game_music_id then
        sound_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.RankBGM,player_data.user.game_music_id)
    end
    if not SoundManager.IsPlayBgMusic(sound_name) then
        SoundManager.PlayBgMusic(sound_name)
    end]]
end

function M:IsLastOutCard(action_data)
    local is_out_last_card = false
    local cur_player_data = self:GetPlayerData(action_data.user_id)
    if cur_player_data == nil then
        logError("IsLastOutCard cur_player_data is nil user_id = %s", action_data.user_id)
    end
    if action_data.move_cards_pos == Json.null then
        --服务器自动摸切
        action_data.move_cards_pos = {}
    end
    local game_mode = self.room_data.options.game_mode
    if action_data.action == EMjActionType.ActionOutCard then
        if action_data.card == 0 then
            --指令战，可以这样
            if game_mode ~= EnumDefine.GameModeType.DirectiveWar
            and game_mode ~= EnumDefine.GameModeType.AK2P
            and game_mode ~= EnumDefine.GameModeType.Seventeen then
                logError("out card 0?")
            end
            if game_mode ~= EnumDefine.GameModeType.AK2P then
                return
            end
        end
        local cur_chair_id = cur_player_data.position_at + 1
        local player = self.gameTable:GetPlayer(cur_chair_id)
        is_out_last_card = false
        if player.lastAction == EMjActionType.ActionDrawCard or player.lastAction == EMjActionType.ActionNotOperate then
            is_out_last_card = true
            if action_data.move_cards_pos ~= nil and action_data.move_cards_pos[1] ~= nil then
                if action_data.move_cards_pos[1] ~= #player.privateList then
                    --不是最後一張 模切
                    is_out_last_card = false
                end
            end
        end
    end

    return is_out_last_card
end

--拔北模切
function M:IsLastPullNorth(action_data)
    local is_last_pullnorth = false
    local last_draw_card = nil
    local cur_player_data = self:GetPlayerData(action_data.user_id)
    if cur_player_data == nil then
        logError("IsLastOutCard cur_player_data is nil user_id = %s", action_data.user_id)
    end
    if action_data.action == EMjActionType.ActionPullNorth then
        if action_data.card == 0 then
            return 
        end
        local cur_chair_id = cur_player_data.position_at + 1
        local player = self.gameTable:GetPlayer(cur_chair_id)
        if player.lastAction == EMjActionType.ActionDrawCard or player.lastAction == EMjActionType.ActionNotOperate then
            is_last_pullnorth = true
            last_draw_card = player.lastDrawCard
            if action_data.move_cards_pos[1] ~= #player.privateList then
                --不是最後一張 模切
                is_last_pullnorth = false
                last_draw_card = nil
            end
        end
    end
    return is_last_pullnorth,last_draw_card
end

--[[
    只有PC下才会动态调整分辨率
]]
function M:OnResolutionChange()
    DeviceManager.CameraAdapter(self.lockCamera,true,self.room_game_play,self.room_game_mode)
    DeviceManager.CameraAdapter(self.mainCamera,false,self.room_game_play,self.room_game_mode)
end

--更新宝牌显示设置
function M:OnUpdateBaoPaiDisplaySet()
    if self.gameTable == nil then
        return
    end
    self.gameTable:UpdateBaoPaiDisplay()
end

function M:OnChangeGameQuality()
    self:AdjustPerformance();
end

function M:OnSetTableActive(bActive)
    self.sceneRootGo:SetActive(bActive)
    self.mjTableGo:SetActive(bActive)
    self.elemsBinder.table_middle:SetActive(bActive)
    if self.room_data.options.player_count == 3 then
        self.elemsBinder.mjTable.gameObject:SetActive(false)
        self.elemsBinder.majiang_table2.gameObject:SetActive(bActive)
    else
        self.elemsBinder.mjTable.gameObject:SetActive(bActive)
        self.elemsBinder.majiang_table2.gameObject:SetActive(false)
    end
end

function M:TryPopAbnormalNoAward()

end

function M:DoBleedHu(data)

    local chong_user_id = data.chong_user_id
    local hu_chair_ids = {}
    local chong_chair_id = nil
    local lookPlayer = self:GetLookPlayer()
    --胡牌信息&糊的牌的信息
    for k,hu_user in pairs(data.hu_users or {}) do
        local playerData = self:GetPlayerData(hu_user.user_id)
        if playerData ~= nil then
            local chair_id = playerData.position_at + 1
            local huPlayer = self.gameTable:GetPlayer(playerData.position_at + 1)
            table.insert(hu_chair_ids,chair_id)
            local item = {flag = hu_user.hu_card,num = 1}
            huPlayer:PushBleedHuCardData(item)
        end
    end
    
    local log_data = {
        users = {},
        round = 0,
        hu_type = 0,
    }
    --获取点数数据
    local get_user_point = function(user_id)
        for k,v in pairs(data.profit_list or {}) do
            if v.user_id == user_id then            
                return v.point_profit
            end
        end
        return 0
    end
    --处理胡牌的人
    local find_round = 0 
    for k,hu_user in pairs(data.hu_users or {}) do
        local point = get_user_point(hu_user.user_id)
        local item = {user_id = hu_user.user_id,point = point,win = true}
        table.insert(log_data.users,item)
        find_round = hu_user.round
    end
    log_data.hu_type = data.hu_type
    log_data.round = find_round
    if data.hu_type == 0 then
        local chong_user = { user_id = data.chong_user_id, point = get_user_point(data.chong_user_id),win = false}
        table.insert(log_data.users,chong_user)
    end
    
    lookPlayer:PushBleedHuData(log_data)

    --淘汰信息
    for k,out_user_id in pairs(data.out_list or {}) do
        local outData = self:GetPlayerData(out_user_id)
        local outPlayer = self.gameTable:GetPlayer(outData.position_at + 1)
        outPlayer:SetBleedOut(true)
    end
    self.gameTable:CleanLizhiNum()
    --胡牌表现
    Event.Brocast(InternalEvt.on_bleed_hu_display,data) 
end


return M