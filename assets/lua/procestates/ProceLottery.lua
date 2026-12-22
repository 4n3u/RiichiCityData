local SimpleComponentEntity = require "Common/SimpleComponentEntity"
local EHallCmptType = require "ProceStates/Hall/HallCmptType"
local TimerTable = require "Common/TimerTable"
local M = class(SimpleComponentEntity)
local csharp = csharp
local touch_open_distance

local DrawEffectType = {
    White = 1,  --白光
    Gold = 2,   --金光
    Colour = 3, --彩光
}

function M:Init()
end

function M:OnEnter(show_ui_view, call_back)
    log("M:OnEnter")
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnInnerEvtLoginBack)
    Event.AddSelfListener(self, InternalEvt.ON_TCP_CONNECT_GAME, self.OnTCPConnectGame)
    self.isLoading = true;
    --在抽卡中 一般是继续抽
    Event.AddSelfListener(self, NetEvt.userDraw, self.OnUserDraw)
    Event.AddSelfListener(self, InternalEvt.closeDrawPreviewView, self.PlayDrawResultCor)
    Event.AddSelfListener(self, InternalEvt.on_global_point_down, self.OnGlobalPointDown)

    --GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):LoadSceneAsync(SceneType.Hall)
    self.call_back = call_back
    self.is_scene_load = false
    self.is_wait_play_end = false
    LoadingSceneHelper.LoadScene(SceneType.LotteryScene)
    --self.show_view_def = show_view_def
    self.timerTable = TimerTable.new()
    --禁止点击事件
    GameModules.UIMgr:ShowMask(true)
    local rato = 1080 / csharp.Screen.height
    touch_open_distance = 200 / rato
    log("touch_open_distance = %s", touch_open_distance)
end

function M:OnExit()
    log("M:OnExit")
    --self:RemoveAllComponents()
    if self.elemsBinder.paomianRoot then
        self.elemsBinder.paomianRoot:SetActive(false)        
    end
    UIHelper.HideView(UIViewDef.DrawPaomian)
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.play_anim_end_timer ~= nil then
        self.play_anim_end_timer:Stop()
        self.play_anim_end_timer = nil
    end
    self.is_scene_load = false
    self.elemsBinder = nil
    self.start_mouse_pos = nil
    if self.play_draw_result_cor ~= nil then
        coroutine.stop(self.play_draw_result_cor)
        self.play_draw_result_cor = nil
    end
    Event.RemoveSelfListener(self)
end

function M:Release()
    self.elemsBinder = nil
end

function M:OnTouchDown(position)
    -- body
    self.is_touch_down = true
    self.start_mouse_pos = position
    if self.is_wait_play_end then
        log("OnTouchDown")
        local aniNames = {"lakaibufenWhite", "lakaibufen", "lakaibufenColour"}
        self.elemsBinder.noodles:Play(aniNames[self.fxType])
    end
end

function M:OnTouchUp()
    self.is_touch_down = false
    if self.is_wait_play_end then
        log("OnTouchUp")
        --self.elemsBinder.noodles:Play("lakaibufen")
        --开启定时器，3S后只有继续播放 xunhuan
        local aniNames = {"xunhuanWhite", "xunhuan", "xunhuanColour"}
        self.elemsBinder.noodles:Play(aniNames[self.fxType])
    end
end

function M:OnTouchMove(position, max_distance)
    if self.is_wait_play_end and self.is_touch_down and self.start_mouse_pos then
        local distance = Vector2.Distance(self.start_mouse_pos, position)
        local t = distance / max_distance --* 1.5
        self.touch_move_t = t
        if t >= 2 then
            self:PlayDrawAnimEnd()
        else
            if self.elemsBinder ~= nil then
                csharp.Util.UpdatePointCacheTime(self.elemsBinder.progress, t + 0.5)
            end
        end
    end
end

function M:Update()
    self:UpdateComponents()
    if csharp.Application.isMobilePlatform then
        if csharp.Input.touchCount > 0 then
            local touch = csharp.Input.GetTouch(0)
            if touch.phase == csharp.TouchPhase.Began then
                self:OnTouchDown(touch.position)
            elseif touch.phase == csharp.TouchPhase.Moved then
                self:OnTouchMove(touch.position, touch_open_distance)
            elseif touch.phase == csharp.TouchPhase.Stationary then
                if self.touch_move_t ~= nil and self.elemsBinder ~= nil then
                    csharp.Util.UpdatePointCacheTime(self.elemsBinder.progress, self.touch_move_t)
                end
            elseif touch.phase == csharp.TouchPhase.Canceled or touch.phase == csharp.TouchPhase.Ended then
                self:OnTouchUp()
            end
        end
    else
        if csharp.Input.GetMouseButtonDown(0) then
            self:OnTouchDown(csharp.Input.mousePosition)
        elseif csharp.Input.GetMouseButtonUp(0) then
            self:OnTouchUp()
        elseif csharp.Input.GetMouseButton(0) then
            self:OnTouchMove(csharp.Input.mousePosition, touch_open_distance)
        end
    end
end

function M:LateUpdate()
    self:LateUpdateComponents()
end

function M:InitGameComponents()
    --self:AddComponent(EHallCmptType.Popup)
end

function M:OnInnerEvtLevelLoaded(level)
    if level ~= SceneType.LotteryScene then
        return
    end
    self.is_scene_load = true
    --GameModules.UIMgr:CloseAllBut(UIViewDef.LiveModelTag.viewName)
    --UIHelper.ShowView(UIViewDef.Hall)
    self:InitGameComponents()
    --SoundManager.Play(AudioNameDef.VoiceLobbyStart, SoundType.Voice, false)
    --SoundManager.Play(AudioNameDef.BGLobby, SoundType.back, true)
    --UIHelper.HideView(UIViewDef.Hall)
    local varObj = csharp.GameObject.Find("VarBinder")
    local elemsBinder = CommonHelper.GetUIElemBinder(varObj)
    self.elemsBinder = elemsBinder
    elemsBinder.fanmaijiRoot:SetActive(false)
    elemsBinder.paomianRoot:SetActive(false)
    elemsBinder.sSR_Settings:SetActive(false)

    --防止资源未加载完成，动画播放不完整，做一帧的延迟
    self.timerTable:Append(function()
        GameModules.UIMgr:CloseAllBut(UIViewDef.LiveModelTag.viewName)
        UIHelper.ShowView(UIViewDef.DrawPaomian, self.PlayDrawResultCor, self.OnClickMask, self)
        self:PlayFanmaijiAnim()
        if elemsBinder.effectLod.curLevel > LODLevel.Low then
            elemsBinder.sSR_Settings:SetActive(false)
            elemsBinder.sSR_Settings:SetActive(true)
        end
    end, 0.04, 1)
    self.timerTable:Append(function()
        if elemsBinder.effectLod.curLevel > LODLevel.Low then
            elemsBinder.sSR_Settings:SetActive(false)
            elemsBinder.sSR_Settings:SetActive(true)
        end
    end, 0.03, 1)
    self.isLoading = false;
    GameModules.ProceMgr:LoadingComplete();
end

function M:PlayFanmaijiAnim()
    self.isPlayDrawResult = false
    local _, draw_req_data = GameModules.ModelMgr:GetModel(EModelType.Shop):GetUserDrawResult()
    local isOneDraw = draw_req_data.type == EnumDefine.DrawType.oneDraw
    self.elemsBinder.fanmaijiRoot:SetActive(true)    
    self.elemsBinder.fanmaijiAnimaor:Play(isOneDraw and "fanmaiji_danchou" or "fanmaiji_10chou")
    self.timerTable:Append(function()
        self:PlayDrawAnimStart()
    end, isOneDraw and 2 or 2.8, 1)
    self.timerTable:Append(function()
        SoundManager.Play(isOneDraw and 'draw_fanmaiji_1' or 'draw_fanmaiji_10', SoundType.UIBg)        
    end, 0.25, 1)
end

function M:OnClickMask()
    if not self.isPlayDrawResult and self.elemsBinder.fanmaijiRoot.activeSelf then
        self.timerTable:Clear()
        self:PlayDrawAnimStart()
    end
end

function M:PlayDrawAnimStart()
    local elemsBinder = self.elemsBinder
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    local draw_datas = shopModel:GetUserDrawResult()
    local roleNum = 0
    for _, draw_data in ipairs(draw_datas) do
        if draw_data.type == EnumDefine.DrawItemType.role then
            roleNum = roleNum + 1
        end
    end
    self.fxType = self:GetEffectType(roleNum)
    self.elemsBinder.fanmaijiRoot:SetActive(false)
    self.elemsBinder.paomianRoot:SetActive(true)
    elemsBinder.camera:Play("CAMERA")
    local aniNames = {"paomianWhite", "paomian", "paomianColour"}
    elemsBinder.noodles:Play(aniNames[self.fxType])
    
    UIHelper.HideView(UIViewDef.Draw)
    GameModules.UIMgr:ShowMask(false)
    self.is_wait_play_end = true
    SoundManager.Play(EnumDefine.SoundName.DrawDropDown, SoundType.UIBg)
end

function M:PlayDrawAnimEnd()
    if self.isPlayDrawResult then
        return
    end
    local elemsBinder = self.elemsBinder
    if self.play_anim_end_timer ~= nil then
        self.play_anim_end_timer:Stop()
        self.play_anim_end_timer = nil
    end

    elemsBinder.camera:Play("CAMERA2")    
    SoundManager.Play('draw_card_lakai', SoundType.UIBg)    
    local aniNames = {"lakai White", "lakai", "lakaiColour"}
    elemsBinder.noodles:Play(aniNames[self.fxType])
    self.is_wait_play_end = false    
    self.showPreviewTimer = Timer.New(function()
        if not self.isPlayDrawResult then
            UIHelper.ShowView(UIViewDef.DrawPreview)
        end
    end, 2.3, 1)
    self.showPreviewTimer:Start()
end

function M:PlayDrawResultCor()
    self.timerTable:Clear()
    self.isPlayDrawResult = true
    --是否抽中了角色
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    local args = shopModel:GetFilterUserDrawResult()
    if #args > 0 then
        UIHelper.ShowView(UIViewDef.DrawCard,args,function ()
            self.play_draw_result_cor = nil
            shopModel:SetAchCanPop(true)
            if self.call_back ~= nil then
                self.call_back()
            else
                UIHelper.HideView(UIViewDef.DrawCard)
                UIHelper.ShowView(UIViewDef.DrawResult)
            end
        end)  
    else
        self.play_draw_result_cor = nil
        shopModel:SetAchCanPop(true)
        if self.call_back ~= nil then
            self.call_back()
        else
            UIHelper.HideView(UIViewDef.DrawCard)
            UIHelper.ShowView(UIViewDef.DrawResult)
        end
    end
    self.elemsBinder.paomianRoot:SetActive(false)
    self.elemsBinder.fanmaijiRoot:SetActive(false)
end

function M:OnInnerEvtLoginBack()
    log("Hall LoginBack")
end

function M:OnTCPConnectGame(state)
    if state == EnumDefine.ServerConnectState.START then
        UIHelper.ShowView(UIViewDef.Reconnect)
    else
        UIHelper.HideView(UIViewDef.Reconnect)
    end
end

function M:OnUserDraw(data, req_data)
    if not self.is_scene_load then
        return
    end
    local elemsBinder = self.elemsBinder
    local cur_lod = GameModules.GraphicMgr:GetLODLevel()
    
    if cur_lod > LODLevel.Low then
        elemsBinder.effectLod:UpdateLod(cur_lod)
        elemsBinder.sSR_Settings:SetActive(false)
        elemsBinder.sSR_Settings:SetActive(true)
    end
    self:PlayFanmaijiAnim()
    self.timerTable:Append(function()
        UIHelper.HideView(UIViewDef.DrawResult)        
    end, 0.03, 1)
end

function M:OnGlobalPointDown()
    if self.is_wait_play_end then
        --self:PlayDrawAnimEnd()
    end
end

function M:GetEffectType(roleNum)
    if roleNum == 0 then
        return DrawEffectType.White
    elseif roleNum == 1 then
        local num = math.random()
        if num < 0.8 then
            return DrawEffectType.Gold
        else
            return DrawEffectType.White
        end
    else
        return DrawEffectType.Colour
    end    
end

return M
