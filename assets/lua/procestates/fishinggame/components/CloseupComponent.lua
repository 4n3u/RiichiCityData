-- 震屏
InternalEvt.CMD_SHAKE_CAMERA = "CMD_SHAKE_CAMERA"
-- 特写组件
local CloseupComponent = class()

function CloseupComponent:Init(owner)
    self.componentOwner = owner
    self.shakeTweens = {}
end

function CloseupComponent:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.CMD_SHAKE_CAMERA, self.OnInnerEvtShakeCam)
end

function CloseupComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function CloseupComponent:Release()
    self:KillShakeTwwens()
    self.componentOwner = nil
end

function CloseupComponent:KillShakeTwwens()
    for _, v in pairs(self.shakeTweens) do
        v:Kill()
    end

    self.shakeTweens = {}
end

-- 震屏(时间,次数)
function CloseupComponent:OnInnerEvtShakeCam(time, num)
    self:KillShakeTwwens()

    local tmpRootNodeCmpt = self.componentOwner:GetComponent(EFishingGameCmptType.RootNode)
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

return CloseupComponent