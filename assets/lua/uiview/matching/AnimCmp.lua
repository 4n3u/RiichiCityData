--匹配界面 AnimCmp 
local M = class()

function M:ctor(animator,vsAnimator,vSRoot,parent)
    self.animator = animator
    self.vsAnimator = vsAnimator
    self.parent   = parent
    self.vSRoot = vSRoot
end

function M:Init()


end


function M:PlayEnterAnim()
    local animator = self.animator 
    animator:Play("MatchingLoading_DirectComplete",0,0)
    SoundManager.Play(EnumDefine.SoundName.MatchSuccess,  SoundType.UIBg)
    self.vSRoot:SetActive(true)
end

function M:PlayWaitAnim()
    local animator = self.animator 
    animator:Play("MatchingLoading_Waiting",0,0)
end

function M:PlayExitAnim()
    local animator = self.animator 
    animator:Play("MatchingLoading_Ending",0,0)
    SoundManager.Play(EnumDefine.SoundName.MatchSuccess,  SoundType.UIBg)
    self.vSRoot:SetActive(true)
end

function M:Destroy()

end

return M