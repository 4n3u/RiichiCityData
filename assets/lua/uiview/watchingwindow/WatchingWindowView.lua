--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/7/13 16:46:09
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local LuaDataBinderComp = csharp.LuaDataBinderComp
local cache_vec3 = Vector3.New(0, 0, 0)

local M = class(UIViewBase)

function M:ctor()
end

function M:GetShowLayer()
    local model = GameModules.ModelMgr:GetModel(EModelType.RankWeekYimanModel)
    local video_data = model:GetCurVideoData()
    if video_data and video_data.isWeeklyReport and UIHelper.IsViewShow(UIViewDef.ReportWeeklyMain) then
        return UILAYER.MIDLE
    end
    return UIViewDef.WatchingWindow.viewLayer
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type RankWeekYimanModel
    self.rankWeekYimanModel = GameModules.ModelMgr:GetModel(EModelType.RankWeekYimanModel)
    self.is_playing = false
    self.prefabLoader = PrefabLoader.new()
    self.effect_go = nil
    self.effect_name = nil
    self.item_type = nil
    self.effect_id = nil
    self.avatar_frame_id = nil
    self.desk_mat_config = nil
    self.rt_table = nil
    self.rt_hand = nil
    self.rt_yiman = nil
    self.rt_hand_model = nil
    self.rt_eff = nil
    self.is_replay = nil
    self.effect_add_go = nil
    self.effect_add_name = nil
    self.saveView = {}
    self.curRadio = 1
    self.showVideoMemu = true
    self.isCurPlayingVideo = false
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
end

function M:OnShow(nextSceneType, on_pre_load_func, load_num)
    self.timerTable = TimerTable.new()
    self.waiterTable = TimerTable.new()
    self.otherTable = TimerTable.new()
    --self.uiElemsBinder.sceneMask:SetActive(false)
    self.uiElemsBinder.loading:SetActive(true)
    self.uiElemsBinder.inputRawImgHandCard.gameObject:SetActive(false)
    self.uiElemsBinder.inputRawImgTable.gameObject:SetActive(false)
    self.uiElemsBinder.inputRawImgHand.gameObject:SetActive(false)
    self.uiElemsBinder.effectRawImgTable.gameObject:SetActive(false)
    self.uiElemsBinder.yiManRawImg.gameObject:SetActive(false)
    self.curRadio = 1
    self:AdjustRT()
    self.loadingView:Show(nextSceneType, on_pre_load_func, load_num)
    self:SetPlayStopBtnState(false)
    self:RefershVideoData()

    self.isAllowClose = false
    --[[self.timerTable:Append(function()
        self.isAllowClose = true
        UIHelper.ShowView(UIViewDef.WatchingWindowOperation,self.uiElemsBinder.bg.sizeDelta)
        Event.Brocast(InternalEvt.getreplayview)
    end,2,1)]]
end

function M:OnInitChildView()
    local uiElemsBinder = self.uiElemsBinder
    self.loadingView = self:CreateChildView(nil, UISubViewDef.TinyWatchLoading, uiElemsBinder.loading)
    self.loadingView.callbackFunc = function ( ... )
        self:OnInnerEvtLevelLoaded()
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
   -- UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    --UITools.AddSelfClickHandle(self,uiElemsBinder.videoClickGo,self.OnClickVideo)

    UITools.AddSelfClickHandle(self,uiElemsBinder.playBtn,self.OnClickPlay)
    UITools.AddSelfClickHandle(self,uiElemsBinder.littlePlayBtn,self.OnClickPlay)
    UITools.AddSelfClickHandle(self,uiElemsBinder.littleStopBtn,self.OnClickStop)
    UITools.AddSelfClickHandle(self,uiElemsBinder.stopBtn,self.OnClickStop)
    UITools.AddSelfClickHandle(self,uiElemsBinder.restartBtn,self.OnRestartBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.forwardBtn1,self.OnClickNextStep)
    UITools.AddSelfClickHandle(self,uiElemsBinder.forwardBtn2,self.OnClickNextRound)
    UITools.AddSelfClickHandle(self,uiElemsBinder.backBtn1,self.OnClickPreStep)
    UITools.AddSelfClickHandle(self,uiElemsBinder.backBtn2,self.OnClickPreRound)
    UITools.AddSelfClickHandle(self,uiElemsBinder.paishanBtn,self.OnClickPaishanBtn)

    UITools.AddSelfClickHandle(self, uiElemsBinder.headClickGo, self.OnClickVideoHead)
    UITools.AddSelfClickHandle(self, uiElemsBinder.dianZanClickGo, self.OnClickDianZan)
    UITools.AddSelfClickHandle(self, uiElemsBinder.coinClickGo, self.OnClickSendCoin)
    UITools.AddSelfClickHandle(self,uiElemsBinder.collectBtn.gameObject, self.OnClickCollectBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.collectCancleBtn.gameObject, self.OnClickCollectCancleBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.shareBtn.gameObject, self.OnClickShareBtn)
    ---
    UITools.AddSelfClickHandle(self,uiElemsBinder.set,self.OnClickSet)
    --Scene Load Event RefershVideoData
    Event.AddSelfListener(self, InternalEvt.room_load_finish, self.OnRoomLoaded)
    Event.AddSelfListener(self, InternalEvt.yiman_load_finish, self.OnYiManLoaded)
    Event.AddSelfListener(self, InternalEvt.yiman_hide_view, self.OnYimanHideView)
    Event.AddSelfListener(self, InternalEvt.yiman_camera_enabled_change, self.OnYiManCameraEnabledChange)
    Event.AddSelfListener(self, InternalEvt.refershVideoData, self.RefershVideoData)
    Event.AddSelfListener(self, InternalEvt.forceCloseVideoPanel, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.collectPaiPu, self.OnCollectPaiPu)
    Event.AddSelfListener(self, NetEvt.cmd_timing_match_going_start, self.OnClickClose)
    Event.AddSelfListener(self, InternalEvt.ON_RESOLUTION_CHANGE, self.OnResolutionChange)
    Event.AddSelfListener(self, InternalEvt.playCoinEff,function()
        uiElemsBinder.effctGo:SetActive(false)
        uiElemsBinder.effctGo:SetActive(true)
    end)
end

function M:OnRoomLoaded( viewGo )
    local tran = viewGo.transform;
    tran.offsetMin = Vector2(0, 0);
    tran.offsetMax = Vector2(0, 0);
    table.insert(self.saveView,tran)
    tran.localScale = Vector3(self.curRadio,self.curRadio,1)
    print("OnRoomLoaded curRadio",self.curRadio)
    self.isAllowClose = true
    UIHelper.ShowView(UIViewDef.WatchingWindowOperation,self.uiElemsBinder.bg.sizeDelta)
end

function M:OnYiManLoaded(viewGo)
    local tran = viewGo.transform;
    tran.offsetMin = Vector2(0, 0);
    tran.offsetMax = Vector2(0, 0);
    table.insert(self.saveView,tran)
    tran.localScale = Vector3.one * self.curRadio
end

function M:OnYimanHideView(isHide)
    self.uiElemsBinder.inputRawImgHandCard.enabled = not isHide
end

function M:OnYiManCameraEnabledChange(enabled)
    self.uiElemsBinder.yiManRawImg.gameObject:SetActive(enabled)
end

--取消订阅时间
function M:OnUnInitEvent()
   Event.RemoveSelfListener(self)
end

function M:OnInnerEvtLevelLoaded()
    self:InitRT()
    local is_android = csharp.Application.platform == csharp.RuntimePlatform.Android
    if is_android then
        self:InitRT()
    end
    if self.saveView ~= nil then
        for k,tran in pairs(self.saveView) do
            if tran ~= nil and FunctionUtil.IsNil(tran) == false then 
                tran.localScale = Vector3(self.curRadio,self.curRadio,1)
            end
        end
    end
end

function M:OnClose()
    Event.Brocast(InternalEvt.window_exit_room)
    if self.is_weekly_report_video then self.rankWeekYimanModel:SetWeeklyReportVideoData(nil) end
    self.is_weekly_report_video = false
    self.saveView = nil
    --self.animaotor:Play("WatchingWindowOperationPanel_Close")
end

function M:OnClickSet()

end

function M:AdjustRT( ... )
    local uiElemsBinder = self.uiElemsBinder
    local screenRatio = DeviceManager.GetScreenRatio()
    local width = DeviceManager.GetScreenWidth()
    local height = DeviceManager.GetScreenHeight()
    if self.rt_table then
        csharp.GameObject.DestroyImmediate(self.rt_table)
        self.rt_table = nil
    end
    if self.rt_hand then
        csharp.GameObject.DestroyImmediate(self.rt_hand)
        self.rt_hand = nil
    end

    if self.rt_hand_model then
        csharp.GameObject.DestroyImmediate(self.rt_hand_model)
        self.rt_hand_model = nil
    end

    if self.rt_eff then
        csharp.GameObject.DestroyImmediate(self.rt_eff)
        self.rt_eff = nil
    end

    if self.rt_yiman then
        csharp.GameObject.DestroyImmediate(self.rt_yiman)
        self.rt_yiman = nil
    end

    require 'tolua.reflection'
    tolua.loadassembly('UnityEngine.CoreModule');
    local t = typeof("UnityEngine.RenderTextureFormat");
    local instance = tolua.createinstance( t )
    local enumField = tolua.getfield(t,"RGB565")
    local enum = enumField:Get(instance)

    self.rt_table = UnityEngine.RenderTexture.New(width, height, 24, enum)
    self.rt_hand = UnityEngine.RenderTexture.New(width, height, 24)
    self.rt_eff = UnityEngine.RenderTexture.New(width, height, 24)
    self.rt_yiman = UnityEngine.RenderTexture.New(width, height, 24, enum)
    -- self.rt_hand_model = UnityEngine.RenderTexture.New(width, height, 24)
    if Channel.current.ostype == const.os_type.win or Channel.current.ostype == const.os_type.mac or Channel.current.ostype == const.os_type.linux then
        self.rt_table.antiAliasing = 4
    else
        self.rt_table.antiAliasing = 2
    end
    uiElemsBinder.tableRtf.sizeDelta = Vector2.New(width,height)
    uiElemsBinder.handRtf.sizeDelta = Vector2(width, height)
    uiElemsBinder.effectRtf.sizeDelta = Vector2(width, height)
    uiElemsBinder.yimanRtf.sizeDelta = Vector2(width, height)
    -- uiElemsBinder.handModelRtf.sizeDelta = Vector2(width, height)

    --适配到相框内 1444 x 816
    local frame_width = uiElemsBinder.maskSize.transform.rect.width --1452
    local frame_height = uiElemsBinder.maskSize.transform.rect.height --816
    local radio = 1
    if screenRatio.x >= screenRatio.y then
        radio = frame_width / width
    else
        radio = frame_height / height
    end
    local scaleWidth = radio*width
    local scaleHeight = radio*height
    local canvasWid = self.uiElemsBinder.canvasGroupRect.rect.width;
    if scaleHeight > frame_height then
        radio = frame_height / height
        scaleWidth = radio*width-canvasWid
        local orinSize = uiElemsBinder.bg.sizeDelta
        uiElemsBinder.bg.sizeDelta = Vector2(scaleWidth,orinSize.y)
    elseif frame_width > scaleWidth then
        local orinSize = uiElemsBinder.bg.sizeDelta
        scaleWidth = scaleWidth-canvasWid
        uiElemsBinder.bg.sizeDelta = Vector2(scaleWidth,orinSize.y)
    else

    end
    self.curRadio = radio*(width/canvasWid)
    local realWid = radio*width
    local realHeight = radio*height
    uiElemsBinder.tableRtf.sizeDelta = Vector3(realWid, realHeight, 1)
    uiElemsBinder.handRtf.sizeDelta =  Vector3(realWid, realHeight, 1)
    uiElemsBinder.effectRtf.sizeDelta = Vector3(realWid, realHeight,1)
    uiElemsBinder.yimanRtf.sizeDelta = Vector3(realWid, realHeight,1)

    -- uiElemsBinder.handModelRtf.sizeDelta =  Vector3(realWid, realHeight, 1)

    
end

function M:OnResolutionChange( ... )
    self.timerTable:Append(function ( ... )
        local LockCameraGo = csharp.GameObject.Find("LockCamera")
        if LockCameraGo == nil then
            return
        end
        local lockCamera = LockCameraGo:GetComponent(typeof(csharp.Camera))
       
        local mainCameraGo = csharp.GameObject.Find("MainCamera")
        local mainCamera = mainCameraGo:GetComponent(typeof(csharp.Camera))

        local effectCameraGo = csharp.GameObject.Find("EffectCamera")
        local effectCamera = effectCameraGo:GetComponent(typeof(csharp.Camera))

        local yimanEffectRoot = csharp.GameObject.Find("YimanEffectRoot")
        local yimanCameraGo = yimanEffectRoot.transform:Find("YimanCineFX/YimanCamera")
        local yimanCamera = yimanCameraGo:GetComponent(typeof(csharp.Camera))

        -- local handModelCameraGo = csharp.GameObject.Find("HandCamera")
        -- local handModelCamera = handModelCameraGo:GetComponent(typeof(csharp.Camera))
        mainCamera.targetTexture = nil
        lockCamera.targetTexture = nil
        effectCamera.targetTexture = nil
        yimanCamera.targetTexture = nil
        -- handModelCamera.targetTexture = nil
        self:AdjustRT()
        lockCamera.targetTexture = self.rt_hand
        mainCamera.targetTexture = self.rt_table
        effectCamera.targetTexture = self.rt_eff
        yimanCamera.targetTexture = self.rt_yiman
        -- handModelCamera.targetTexture = self.rt_hand_model
        local uiElemsBinder =  self.uiElemsBinder
        uiElemsBinder.inputRawImgHandCard.texture = self.rt_hand
        uiElemsBinder.inputRawImgTable.texture = self.rt_table
        uiElemsBinder.effectRawImgTable.texture = self.rt_eff
        uiElemsBinder.yiManRawImg.texture = self.rt_yiman
        -- self.uiElemsBinder.inputRawImgHand.texture = self.rt_hand_model
        UIHelper.ShowView(UIViewDef.WatchingWindowOperation,self.uiElemsBinder.bg.sizeDelta)
        if self.saveView ~= nil then
            for k,tran in pairs(self.saveView) do
                if tran ~= nil and FunctionUtil.IsNil(tran) == false then 
                    tran.localScale = Vector3(self.curRadio,self.curRadio,1)
                end
            end
        end
    end,0.01,1)
    
end

function M:InitRT()

    local LockCameraGo = csharp.GameObject.Find("LockCamera")
    local lockCamera = LockCameraGo:GetComponent(typeof(csharp.Camera))
    local screenRatio = DeviceManager.GetScreenRatio()
    if screenRatio.x <= screenRatio.y then
        --ipad等以宽度适配手机
        lockCamera.orthographicSize = math.min(0.27, 0.24 * screenRatio.y)
    end
    local mainCameraGo = csharp.GameObject.Find("MainCamera")
    local mainCamera = mainCameraGo:GetComponent(typeof(csharp.Camera))

    local effectCameraGo = csharp.GameObject.Find("EffectCamera")
    local effectCamera = effectCameraGo:GetComponent(typeof(csharp.Camera))

    local yimanEffectRoot = csharp.GameObject.Find("YimanEffectRoot")
    local yimanCameraGo = yimanEffectRoot.transform:Find("YimanCineFX/YimanCamera")
    local yimanCamera = yimanCameraGo:GetComponent(typeof(csharp.Camera))

    -- local handModelCameraGo = csharp.GameObject.Find("HandCamera")
    -- local handModelCamera = handModelCameraGo:GetComponent(typeof(csharp.Camera))
    lockCamera.clearFlags = UnityEngine.CameraClearFlags.SolidColor
    -- handModelCamera.clearFlags = UnityEngine.CameraClearFlags.SolidColor
    mainCamera.clearFlags = UnityEngine.CameraClearFlags.SolidColor
    effectCamera.clearFlags = UnityEngine.CameraClearFlags.SolidColor

    local uiElemsBinder = self.uiElemsBinder
    mainCamera.targetTexture = nil
    lockCamera.targetTexture = nil
    effectCamera.targetTexture = nil
    yimanCamera.targetTexture = nil

    -- handModelCamera.targetTexture = nil

   
    lockCamera.targetTexture = self.rt_hand
    mainCamera.targetTexture = self.rt_table
    effectCamera.targetTexture = self.rt_eff
    yimanCamera.targetTexture = self.rt_yiman
    -- handModelCamera.targetTexture = self.rt_hand_model
 
    uiElemsBinder.inputRawImgHandCard.gameObject:SetActive(true)
    uiElemsBinder.inputRawImgTable.gameObject:SetActive(true)
    uiElemsBinder.effectRawImgTable.gameObject:SetActive(true)
    uiElemsBinder.yiManRawImg.gameObject:SetActive(false)
    -- uiElemsBinder.inputRawImgHand.gameObject:SetActive(true)
    --uiElemsBinder.sceneMask:SetActive(true)
    uiElemsBinder.inputRawImgHandCard.texture = self.rt_hand
    uiElemsBinder.inputRawImgTable.texture = self.rt_table
    uiElemsBinder.effectRawImgTable.texture = self.rt_eff
    uiElemsBinder.yiManRawImg.texture = self.rt_yiman
    -- uiElemsBinder.inputRawImgHand.texture = self.rt_hand_model
end

--界面销毁
function M:OnDestroy()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.waiterTable ~= nil then
        self.waiterTable:Clear()
        self.waiterTable = nil
    end

    if self.otherTable ~= nil then
        self.otherTable:Clear()
        self.otherTable = nil
    end

    SoundManager.StopAudioByType(SoundType.GameAct)

    local LockCameraGo = csharp.GameObject.Find("LockCamera")
    local lockCamera = LockCameraGo:GetComponent(typeof(csharp.Camera))

    local mainCameraGo = csharp.GameObject.Find("MainCamera")
    local mainCamera = mainCameraGo:GetComponent(typeof(csharp.Camera))


    local effectCameraGo = csharp.GameObject.Find("EffectCamera")
    local effectCamera = effectCameraGo:GetComponent(typeof(csharp.Camera))

    local yimanEffectRoot = csharp.GameObject.Find("YimanEffectRoot")
    local yimanCameraGo = yimanEffectRoot.transform:Find("YimanCineFX/YimanCamera")
    local yimanCamera = yimanCameraGo:GetComponent(typeof(csharp.Camera))
    
    lockCamera.targetTexture = nil 
    mainCamera.targetTexture = nil
    effectCamera.targetTexture = nil
    yimanCamera.targetTexture = nil

    effectCameraGo.gameObject:SetActive(false)

    if self.rt_table then
        csharp.GameObject.DestroyImmediate(self.rt_table)
        self.rt_table = nil
    end

    if self.rt_hand then
        csharp.GameObject.DestroyImmediate(self.rt_hand)
        self.rt_hand = nil
    end

    if self.rt_eff then
        csharp.GameObject.DestroyImmediate(self.rt_eff)
        self.rt_eff = nil
    end

    if self.rt_yiman then
        csharp.GameObject.DestroyImmediate(self.rt_yiman)
        self.rt_yiman = nil
    end

    if self.desk_mat_config then
        csharp.GameObject.DestroyImmediate(self.desk_mat_config)
        self.desk_mat_config = nil
    end

    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end

    if self.effect_go then
        csharp.GameObject.DestroyImmediate(self.effect_go)
        self.effect_go = nil
        self.effect_name = nil    
    end

    if self.effect_add_go then
        csharp.GameObject.DestroyImmediate(self.effect_add_go)
        self.effect_add_go = nil
        self.effect_add_name = nil  
    end

    local scene = csharp.SceneManager.GetSceneByName("NormalGame")
    if not FunctionUtil.IsNil(scene) then
        csharp.SceneManager.UnloadSceneAsync(scene)
    else
        logError("scene not found")
    end
end

function M:RefershVideoData()
    ---@type RankYiManInfo
    self.rankYiManInfo = self.rankWeekYimanModel:GetCurVideoData()
    self.is_weekly_report_video = self.rankYiManInfo.isWeeklyReport == true
    --显示名字
    local showFanType = self.rankWeekYimanModel:GetFanTypeByFanList(self.rankYiManInfo.fangList)
    local yimanNum = self.rankYiManInfo.yiManTimes
    local yimanName = self.is_weekly_report_video and yimanNum == 1 and i18NStr.PERSONAL_RENEWAL_HANDS_5 or i18NStr["PERSONAL_RENEWAL_HANDS_"..(yimanNum + 8)]
    local nameStr = "「"..yimanName.."」".."「".. i18NStr["GAME_FANG_NAME_"..showFanType].."」"
    self.uiElemsBinder.titleText.text = nameStr

    --刷新底部数据显示
    --刷新点赞
    local isSelfLiked = self.rankYiManInfo.likeContentID ~= 0
    local likeImgStr = isSelfLiked and "rankings_yiman_icon_dianzan2" or "rankings_yiman_icon_dianzan1"
    self.uiElemsBinder.dianZanBtn.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LeaderBoardWeekRank", likeImgStr)
    local textColor = isSelfLiked and "#ea8e3c" or "#539fdf"
    self.uiElemsBinder.dianZanText.text = string.format("<color="..textColor..">%s</color>",self.rankWeekYimanModel:GetVideoRealNum(self.rankYiManInfo.likeCnt))

    --刷新猫头鹰币
    local isCoined = self.rankYiManInfo.sendCoins > 0
    local coinedImgStr = isCoined and "rankings_yiman_icon_maobi" or "rankings_yiman_icon_maobi2"
    self.uiElemsBinder.coinBtn.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LeaderBoardWeekRank", coinedImgStr)
    local textColor = isCoined and "#ea8e3c" or "#539fdf"
    self.uiElemsBinder.coinText.text = string.format("<color="..textColor..">%s</color>",self.rankWeekYimanModel:GetVideoRealNum(self.rankYiManInfo.gainCoins))

    --刷新玩家头像
    self.uiElemsBinder.headImg.sprite = UIHelper.LoadCustomHead(self.rankYiManInfo.headID,self.rankYiManInfo.roleID, self.rankYiManInfo.skinID,self.rankYiManInfo.model, self.uiResLoaderCmptCache)
    local playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,self.rankYiManInfo)
    UIHelper.SetCommNameTagShow(self.uiElemsBinder.commNameShow,self.uiResLoaderCmptCache,playerName,self.rankYiManInfo.userTag,EnumDefine.NameTagLayoutType.Left)
    --self.uiElemsBinder.playerName.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,self.rankYiManInfo)
    --刷新视频显示时间
    self.uiElemsBinder.publishText.transform.parent.gameObject:SetActive(not self.is_weekly_report_video)
    if not self.is_weekly_report_video then
        local remainTimeStr = self.rankWeekYimanModel:GetSendRemainTime(self.rankWeekYimanModel:GetNowTimer() - self.rankYiManInfo.createAt)
        self.uiElemsBinder.publishText.text = remainTimeStr
    end
    --刷新收藏按钮
    self:SetCollectPaiPuBtnState(not self.rankYiManInfo.isCollect)
    self:RefreshVideoActions()

    --检测是否发送后端首次播放视频
    if not self.rankYiManInfo.hasPlayed then
        --周报快照不在实时榜单缓存中，播放回包不会更新此标记。
        if self.is_weekly_report_video then self.rankYiManInfo.hasPlayed = true end
        self.rankWeekYimanModel:rankYiManPlay(self.rankYiManInfo.id)
    end
end

function M:RefreshVideoActions()
    local ele = self.uiElemsBinder
    for _,go in ipairs({ele.dianZanClickGo,ele.coinClickGo,ele.collectBtn.gameObject,
        ele.collectCancleBtn.gameObject,ele.shareBtn.gameObject}) do
        if self.is_weekly_report_video then UITools.GrayGraphics(go) else UITools.DisableAllGrays(go) end
        local button = go:GetComponent("Button")
        if button then button.interactable = not self.is_weekly_report_video end
    end
end

function M:SetCollectPaiPuBtnState(isCancel)
    local elemsBinder = self.uiElemsBinder
    if isCancel then
        elemsBinder.collectBtn.gameObject:SetActive(true)
        elemsBinder.collectCancleBtn.gameObject:SetActive(false)
    else
        elemsBinder.collectBtn.gameObject:SetActive(false)
        elemsBinder.collectCancleBtn.gameObject:SetActive(true)
    end
end

function M:OnClickClose()
    if not self.isAllowClose then
        CommonHelper.ShowTips(i18NStr.RANK_YAKUMAN_LOADING_ERROR)
        return
    end
    self:Close()
    UIHelper.HideView(UIViewDef.Room)
    UIHelper.HideView(UIViewDef.OperateSet)
    UIHelper.HideView(UIViewDef.PlayerOper)
    UIHelper.HideView(UIViewDef.RoomAnim)
    UIHelper.HideAllSkillView()
    UIHelper.HideView(UIViewDef.GameResultLiuJu)
    UIHelper.HideView(UIViewDef.GameResultSingle)
    UIHelper.HideView(UIViewDef.GameResultScore)
    UIHelper.HideView(UIViewDef.GameResultFinal)
    UIHelper.HideView(UIViewDef.BleedResultSingle)
    UIHelper.HideView(UIViewDef.Replay)
    UIHelper.HideView(UIViewDef.ReplaySet)
    UIHelper.HideView(UIViewDef.WatchingWindowOperation)
    UIHelper.HideView(UIViewDef.YiMan)
    --self.uiElemsBinder.animator:Play("close_common")
    --self:DelayClose(GameParam.NormalPopDelayTime)
    
end

function M:SetPlayStopBtnState(isPlay)
    self.uiElemsBinder.stopBtn.gameObject:SetActive(false)
    self.uiElemsBinder.playBtn.gameObject:SetActive(not isPlay)
    self.uiElemsBinder.littlePlayBtn.gameObject:SetActive(not isPlay)
    self.uiElemsBinder.littleStopBtn.gameObject:SetActive(isPlay)
end

function M:OnClickVideoHead()
    --由于层级管理底层有bug，这里暂不允许打开头像
    --[[---@type RankYiManInfo
    local data = self.rankWeekYimanModel:GetCurVideoData()
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userID,nil,nil);]]
end

function M:OnClickDianZan()
    if self.is_weekly_report_video then return end
    ---@type RankYiManInfo
    local curData = self.rankWeekYimanModel:GetCurVideoData()
    UIHelper.ShowView(UIViewDef.RankWeekVideoLike, curData.likeInfoList,curData.id,self.rankWeekYimanModel:GetCurSelectPlayVideoIndex())
end

function M:OnClickSendCoin()
    if self.is_weekly_report_video then return end
    ---@type RankYiManInfo
    local rankYiManInfo = self.rankWeekYimanModel:GetCurVideoData()
    local curVideoSendCoins = rankYiManInfo.sendCoins
    if curVideoSendCoins >= 2 then
        CommonHelper.ShowTips(i18NStr.RANK_YAKUMAN_COIN_REWARD_LIMIT)
        return
    end
    UIHelper.ShowView(UIViewDef.RankWeekVideoCoin)
end

function M:OnClickCollectBtn()
    if self.is_weekly_report_video then return end
    ---@type RankYiManInfo
    local rankYiManInfo = self.rankWeekYimanModel:GetCurVideoData()
    UIHelper.ShowView(UIViewDef.CollectLog, rankYiManInfo.paiPuNotID)
end

function M:OnClickCollectCancleBtn()
    if self.is_weekly_report_video then return end
    ---@type RankYiManInfo
    local rankYiManInfo = self.rankWeekYimanModel:GetCurVideoData()
    UIHelper.ShowView(UIViewDef.CancleCollectLog, rankYiManInfo.paiPuNotID)
end

function M:OnClickShareBtn()
    if self.is_weekly_report_video then return end
    ---@type RankYiManInfo
    local rankYiManInfo = self.rankWeekYimanModel:GetCurVideoData()
    local add_suffix = ""
    if rankYiManInfo.userID == self.my_user_id and rankYiManInfo.initWindSite then
        add_suffix = string.format("@%s",rankYiManInfo.initWindSite)
    end
    local paipu_url = rankYiManInfo.paiPuNotID..add_suffix
    UIHelper.ShowView(UIViewDef.ShareLog, nil, paipu_url)
end

function M:OnCollectPaiPu(refresh_data)
    self.rankWeekYimanModel:ChangeCurPaipuCollectData(not refresh_data.isCancel)
    self:SetCollectPaiPuBtnState(refresh_data.isCancel)
end

function M:OnClickPlay()
    self:SetPlayStopBtnState(true)
    Event.Brocast(InternalEvt.replay_play)
end

function M:OnClickStop()
    self:SetPlayStopBtnState(false)
    Event.Brocast(InternalEvt.replay_stop)
end

function M:OnClickNextStep()
    self:SetPlayStopBtnState(false)
    Event.Brocast(InternalEvt.replay_next_step)
end

function M:OnClickNextRound()
    self:SetPlayStopBtnState(false)
    Event.Brocast(InternalEvt.replay_next_round)
end

function M:OnClickPreStep()
    self:SetPlayStopBtnState(false)
    Event.Brocast(InternalEvt.replay_pre_step)
end

function M:OnClickPreRound()
    self:SetPlayStopBtnState(false)
    Event.Brocast(InternalEvt.replay_pre_round)
end

--TODO
function M:OnRestartBtn()
    Event.Brocast(InternalEvt.replay_restart)
end

function M:OnClickPaishanBtn()
    Event.Brocast(InternalEvt.replay_paishan)
end

return M
