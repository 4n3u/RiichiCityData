local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local DOTween = csharp.DOTween
local Ease = csharp.Ease

--instane:DR 相机

--相机事件类型
local CameraEventType = {
    Focus = 1,  --聚焦
    Leave = 2   --离开
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent = parent
    self.cmNode = nil
    self.elemBinder = nil
    self.bind_focus_call = nil
    self.bind_ready_call = nil
    self.bind_tip_call = nil
    self.hander = nil
    self.hander2 = nil
    self.hander3 = nil
    self.cMAnimator = nil
    self.ctrlAnimator = nil
    self.speed = 1
end

function M:BinderCameraFocusEvent(call_back,hander)
    self.bind_focus_call = call_back
    self.hander = hander
end

function M:BinderCameraReadyEvent(call_back,handler)
    self.bind_ready_call = call_back
    self.hander2 = handler
end

function M:BinderTipEvent(call_back,hander)
    self.bind_tip_call = call_back
    self.hander3 = hander
end

function M:InitCamera()
    self.elemBinder = CommonHelper.GetUIElemBinder(self.go)
    self.cmNode = self.elemBinder.cMNode
    self.cMAnimator = self.elemBinder.cMAnimator
    self.ctrlAnimator = self.elemBinder.ctrlAnimator
    --监听动画事件
    self.elemBinder.cMEvent.luaFunc = function(event_idx)
        if event_idx >= 6 then
            if self.bind_ready_call then
                self.bind_ready_call(self.hander2,event_idx)
            end
        elseif event_idx >= 5 then
            if self.bind_tip_call then
                self.bind_tip_call(self.hander3,event_idx)
            end
        else
            if self.bind_focus_call then
                self.bind_focus_call(self.hander,event_idx)
            end
        end
    end
end

function M:KeepCameraMove()
    self.cMAnimator.speed = 1
    self.ctrlAnimator.speed = 1
    self.speed = 1
end

function M:SetAccelerate(speed)
    self.cMAnimator.speed = speed or 0
    self.ctrlAnimator.speed = speed or 0
    self.speed = speed
end

function M:PlayAnimation(anim_name,anim_name2)
    self.cMAnimator:Play(anim_name)
    self.ctrlAnimator:Play(anim_name2)
end

--播放开场动画
function M:PlayChapterAnim()
    self.cMAnimator:Play("DiscussGame_CameraMove_Right")
end

function M:Reset()

end

function M:Destroy()

end

return M