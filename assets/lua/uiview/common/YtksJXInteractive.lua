
local M = class()

InternalEvt.on_ytksjx_spine_trigger = "on_ytksjx_spine_trigger"

function M:ctor(go,parent,preivew)
    self.go               = go
    self.parent           = parent
    self.elemsBinder      = CommonHelper.GetUIElemBinder(go)
    self.skeleton         = nil
    self.preivew          = preivew
    self.spineInteractive = nil
    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    self.skeleton = self.elemsBinder.skeleton
end

function M:OnInitEvent()

end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

--点击头部在IDLE/IDLE1之间来回切换(表里head配了when和cache_anim)，
--点击其他部位走表情语音，都由通用逻辑按interact_config驱动
function M:Trigger(body_part,part_configs)
    self.spineInteractive:PlayByBodyPart(body_part,part_configs)
end

function M:Destroy()
    self:OnUnInitEvent()
    if self.spineInteractive then
        self.spineInteractive:SetSkinGameState(false)
    end
end


return M
