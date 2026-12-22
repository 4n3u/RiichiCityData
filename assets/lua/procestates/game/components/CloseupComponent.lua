
-- 特写组件
local M = class()
local TimerTable = require "Common.TimerTable"

function M:Init(owner)
    self.componentOwner = owner
    self.shakeTweens = {}
    self.timerTable = TimerTable.new()
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.CMD_SHAKE_CAMERA, self.OnInnerEvtShakeCam)
    Event.AddSelfListener(self, InternalEvt.on_show_baopai_camera_anim, self.OnShowBaoPaiCameraAnim)
    ---引导事件
    Event.AddSelfListener(self, InternalEvt.on_guide_show_baopai_camera_anim, self.OnGuideShowBaoPaiCameraAnim)
    Event.AddSelfListener(self, InternalEvt.on_guide_show_paishan_camera_anim, self.OnGuideShowPaiSanCameraAnim)
    --Event.AddSelfListener(self, InternalEvt.fan_bao_pai, self.OnFanBaoPai)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Release()
    self:KillShakeTwwens()
    self.componentOwner = nil
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

end

function M:KillShakeTwwens()
    for _, v in pairs(self.shakeTweens) do
        v:Kill()
    end

    self.shakeTweens = {}
end

-- 震屏(时间,次数)
function M:OnInnerEvtShakeCam(time, num)
    self:KillShakeTwwens()

    local tmpRootNodeCmpt = self.componentOwner:GetComponent(EGameCmptType.RootNode)
    local tmpBg2DRootTrans = tmpRootNodeCmpt:GetBg2DRootTrans()
    --local tmpBg2DRootTrans = tmpRootNodeCmpt:GetBg2DCamera().transform
    local bg2dShake = tmpBg2DRootTrans:DOShakePosition(time, Vector3.New(20, 20, 0))
    bg2dShake:SetEase(csharp.Ease.Linear):SetLoops(num, csharp.LoopType.Yoyo)
    bg2dShake:SetAutoKill(true)
    bg2dShake:OnComplete(
        function()
            tmpBg2DRootTrans.localPosition = Vector3.zero
        end
    )
    table.insert(self.shakeTweens, bg2dShake)
    
    --local tmpFishRoot = tmpRootNodeCmpt:GetFish3DRootTrans()
    local tmpFishRoot = tmpRootNodeCmpt:GetFish3dCamera().transform
    local fishShake = tmpFishRoot.transform:DOShakePosition(time, Vector3.New(0.3, 0.3, 0))
    fishShake:SetEase(csharp.Ease.Linear):SetLoops(num, csharp.LoopType.Yoyo)
    fishShake:SetAutoKill(true)
    fishShake:OnComplete(
        function()
            tmpFishRoot.transform.localPosition = Vector3.zero
        end
    )
    table.insert(self.shakeTweens, fishShake)
end

local src_camera_rot = Vector3.New(42.5, 0, 0)
local src_camera_pos = Vector3.New(0, 2.085, -2.374)

function M:OnShowBaoPaiCameraAnim(flags)
    self.gameTable = self.componentOwner:GetGameTable()
    local baoPaiCameraGo = self.componentOwner.baoPaiCameraGo
    local baoPaiCameraBinder = self.componentOwner.baoPaiCameraBinder;
    local baoPaiBinderList = self.componentOwner.baoPaiBinderList;
   -- local baoCard = self.gameTable:GetBaoCard()
    for k,v in ipairs(baoPaiCameraBinder.cardList) do
        v.localRotation = Quaternion.Euler(180, 0, 0);
        local flag = flags[k]
        if flag then
            self.timerTable:Append(function()
                SoundManager.Play(EnumDefine.SoundName.RotateBaoPai, SoundType.GameAct)
                local tween = v:DORotate(Vector3(-180, 0, 0), 0.6,csharp.RotateMode.LocalAxisAdd)
                tween:SetEase(csharp.Ease.OutBounce)
            end, 0.3, 1)
            -- tween:OnStart(function()
            -- end)
            -- tween:OnComplete(function()
                
            -- end)
            local dataBinder = baoPaiBinderList[k];
            if flag== 0 or flag == GameHelper.GetBaiFlag() then
                --白板不需要贴图
                dataBinder.textureCmp.gameObject:SetActive(false)
            else
                dataBinder.textureCmp.gameObject:SetActive(true)
                dataBinder.textureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(flag))
            end
            if not GameParam.ShowMjTileWG then
                dataBinder.titleTexWG.gameObject:SetActive(false)
            else
                if flag == 0 or GameHelper.IsYouCard(flag) then
                    dataBinder.titleTexWG.gameObject:SetActive(false)
                else
                    dataBinder.titleTexWG.gameObject:SetActive(true)
                    dataBinder.titleTexWG:SetTexSpriteName(GameHelper.GetTexWGNameByFlag(flag))
                end
            end
        end
    end
    
    baoPaiCameraGo:SetActive(true);
    baoPaiCameraBinder.lookPrivateNode:SetActive(true);

    self.timerTable:Append(function()
        baoPaiCameraGo:SetActive(false);
    end,1.3, 1)
end

function M:OnGuideShowBaoPaiCameraAnim(data)

    local gameCamera = self.componentOwner:GetGameCamera()
    local camearaLookAt = csharp.CameraLookAt.GetOrAdd(gameCamera.gameObject)
    self.gameTable = self.componentOwner:GetGameTable()

    local animator = gameCamera.gameObject:GetComponent("Animator")
    if animator then
        animator.enabled = false
    end

     camearaLookAt.toFOV = 5
     camearaLookAt.FlowSpeed = 10
     local baoCard = self.gameTable:GetBaoCard()
     camearaLookAt.TargetTrans = baoCard.cardTrans
     camearaLookAt.srcRot = src_camera_rot
     camearaLookAt.srcPos = src_camera_pos
     camearaLookAt.onlyLookAt = true
     camearaLookAt.endTime = 2
     camearaLookAt.onEndFun = function()

     end

     if data.flag == true then
         camearaLookAt:StartLookAt()
     else
          camearaLookAt:ResetPos()
     end    
end

function M:OnGuideShowPaiSanCameraAnim(data)

    local gameCamera = self.componentOwner:GetGameCamera()
    local camearaLookAt = csharp.CameraLookAt.GetOrAdd(gameCamera.gameObject)

    local animator = gameCamera.gameObject:GetComponent("Animator")
    if animator then
        animator.enabled = false
    end
  

    self.gameTable = self.componentOwner:GetGameTable()
     camearaLookAt.toFOV = 5
     camearaLookAt.FlowSpeed = 10
     local baoCard = self.gameTable:GetPaiDuiCard()
     camearaLookAt.TargetTrans = baoCard.cardTrans
     camearaLookAt.srcRot = src_camera_rot
     camearaLookAt.srcPos = src_camera_pos
     camearaLookAt.onlyLookAt = true
     camearaLookAt.endTime = 2
     camearaLookAt.onEndFun = function()
        
     end
     if data.flag == true then
         camearaLookAt:StartLookAt()
     else
          camearaLookAt:ResetPos()
     end    
end

return M