--[[
    操作提示组件
]]

local M = class()
local csharp = csharp
local GameModules = GameModules
local CommonHelper = CommonHelper
local LuaDataBinderComp = csharp.LuaDataBinderComp
local CoroutineTable = require "Common.CoroutineTable"
local TimerTable = require "Common.TimerTable"
local cache_vec3 = Vector3.New(0, 0, 0)

local hideViewDef = {
    UIViewDef.Room,
    UIViewDef.Replay,
    UIViewDef.ReplaySet,
    UIViewDef.OperateSet,
    UIViewDef.PlayerOper,
    UIViewDef.DirectiveCardOper,
    UIViewDef.AnalyzeInfo,
}

function M:Init(game)
    self.componentOwner = game
    self.gameTable = game:GetGameTable()
    local mainCameraGo =  csharp.GameObject.Find("MainCamera")
    self.cameraBinder = CommonHelper.GetUIElemBinder(mainCameraGo)
    self.delayCor = CoroutineTable.new()
    self.timerTable = TimerTable.new()

    local lockCameraGo = csharp.GameObject.Find("LockCamera")
    self.lockCamera = lockCameraGo:GetComponent("Camera")

    local yimanEffectRoot = csharp.GameObject.Find("YimanEffectRoot")
    self.yimanCineFX = yimanEffectRoot.transform:Find("YimanCineFX").gameObject
    self.yimanCineFXBinder = CommonHelper.GetUIElemBinder(self.yimanCineFX)
    self.yimanMahjongFX = yimanEffectRoot.transform:Find("YimanMahjongFX").gameObject
end

function M:OnInitEvent()

end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:StopDelayCor()
    if self.delayCor ~= nil then
        self.delayCor:Clear()
        self.delayCor = nil
    end
end




function M:PlaySpecialCameraEffect()
    if self.cameraBinder then
        if self.cameraBinder.cameraAnim then
            self.cameraBinder.cameraAnim:Update(0)
            self.cameraBinder.cameraAnim:Play("CameraShake")
        end
        local hu_effect_name = "e3d_camera_full"
        local hu_effect_go = GameModules.EffectMgr:GetEffect(hu_effect_name)
        if hu_effect_go then
            hu_effect_go.transform.parent = self.cameraBinder.root.transform
            hu_effect_go.transform.localPosition = cache_vec3:Set(0,0,0)
            hu_effect_go.transform.localEulerAngles = cache_vec3:Set(0, 0, 0)
        end
        self.timerTable:Append(function()
            if self.cameraBinder.cameraAnim then
                self.cameraBinder.cameraAnim:Play("CameraStatic")
            end
            if hu_effect_go then
                GameModules.EffectMgr:DestroyEffectByGo(hu_effect_go, hu_effect_name)
            end
        end, 4, 1)
    end
end

function M:PlayAnimation(anim_name)
    self.cameraBinder.cameraAnim:Play("")
    self.cameraBinder.cameraAnim:Play(anim_name)
end

function M:PlayYiManEffect(huCard)
    if not self.cameraBinder or not self.cameraBinder.mainCamera or not self.lockCamera
    or not self.yimanCineFX or not self.yimanMahjongFX or not self.yimanCineFXBinder or not self.yimanCineFXBinder.majiangs then
        return
    end

    Event.Brocast(InternalEvt.play_yiman_card_effect)

    SoundManager.Play(EnumDefine.SoundName.YiMan_Shot, SoundType.Extension)

    local effectPos = huCard.cardGo.transform.position
    local dataBinder = LuaDataBinderComp.GetOrAdd(huCard.cardGo)

    for i, v in ipairs(self.yimanCineFXBinder.majiangs) do
        v.sharedMaterial = dataBinder.meshRender.sharedMaterial
    end

    local hideViewCanvasGroup = {}
    for i = 1, #hideViewDef do
        local view = UIHelper.FindView(hideViewDef[i])
        if view ~= nil and view.ViewGo ~= nil then
            local canvasGroup = LuaUtil.GetOrAddComponent(view.ViewGo.transform, typeof("UnityEngine.CanvasGroup"))
            table.insert(hideViewCanvasGroup, canvasGroup)
        end
    end

    self.timerTable:Append(function()
        for i = 1, #hideViewCanvasGroup do
            FunctionUtil.SetCanvasGroupAlpha(hideViewCanvasGroup[i], 0)
            FunctionUtil.SetCanvasGroupBlocksRaycasts(hideViewCanvasGroup[i], false)
        end
    end, 0.35, 1)

    self.timerTable:Append(function()
        self.lockCamera.enabled = false
        Event.Brocast(InternalEvt.yiman_hide_view, true)
    end, Configuration.const_config.YiMan_HideHandCardTime.float_value, 1)

    self.cameraBinder.cameraAnim:Update(0)
    self.cameraBinder.cameraAnim:Play("MainCamera_Shot")

    self.yimanMahjongFX:SetActive(true)
    effectPos.y = 0
    self.yimanMahjongFX.transform.position = effectPos

    self.timerTable:Append(function()
        self.cameraBinder.mainCamera.enabled = false
        self.yimanMahjongFX:SetActive(false)
        self.yimanCineFX:SetActive(true)
        Event.Brocast(InternalEvt.yiman_camera_enabled_change,true)
    end, Configuration.const_config.YiMan_ShotTime.float_value, 1)

    self.timerTable:Append(function()
        self.cameraBinder.cameraAnim:Update(0)
        self.cameraBinder.cameraAnim:Play("MainCamera_Default")
        self.lockCamera.enabled = true

        for i = 1, #hideViewCanvasGroup do
            FunctionUtil.SetCanvasGroupAlpha(hideViewCanvasGroup[i], 1)
            FunctionUtil.SetCanvasGroupBlocksRaycasts(hideViewCanvasGroup[i], true)
        end
        Event.Brocast(InternalEvt.yiman_hide_view, false)
        self.cameraBinder.mainCamera.enabled = true
        self.yimanCineFX:SetActive(false)
        Event.Brocast(InternalEvt.yiman_camera_enabled_change,false)
    end, Configuration.const_config.YiMan_CineTime.float_value + 0.5, 1)
end

function M:Release()
   self:StopDelayCor()
   if self.timerTable ~= nil then
      self.timerTable:Clear()
      self.timerTable = nil
   end
end

function M:Reset()
    if self.delayCor ~= nil then
        self.delayCor:Clear()
        self.delayCor = CoroutineTable.new()
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
    end
end

return M